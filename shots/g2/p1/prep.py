#!/usr/bin/env python3
"""g2 p1: build the 3-panel atlas (snow plate | original | clean open arm) and the four layer masks.
   python3 shots/g2/p1/prep.py     (from the project root)
Panel 0 (y 0..1080): the snow field with every hand removed (background).
Panel 1 (y 1080..2160): the original picture: left hand, right hand and snowflake are traced from here.
Panel 2 (y 2160..3240): the open hand and forearm with the two holding hands and the flake painted out."""
import cv2, numpy as np, os
D = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread('ref/gen/g2a.png'); H, W = im.shape[:2]
b, g, r = [im[..., i].astype(int) for i in range(3)]
mx = im.max(axis=2)
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
u8 = lambda m: m.astype(np.uint8)


def ink(src, m):
    """Thin soft ink lines trace pale and dashed: inside mask m push line pixels (black-hat on lightness) to the local dark."""
    Lc = cv2.cvtColor(src, cv2.COLOR_BGR2LAB)[..., 0]
    bh = cv2.morphologyEx(Lc, cv2.MORPH_BLACKHAT, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))).astype(np.float32)
    w = np.clip((bh - 14.0) / 26.0, 0, 1)
    w = np.maximum(w, 0.55 * cv2.dilate(w, np.ones((2, 2), np.uint8)))
    w = cv2.GaussianBlur(w, (0, 0), 0.5) * m.astype(np.float32)
    dark = cv2.erode(src, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))).astype(np.float32) * 0.82
    return np.clip(src.astype(np.float32) * (1 - w[..., None]) + dark * w[..., None], 0, 255).astype(np.uint8)

# ---- everything that is not snow ----
fg = u8(~((b > r + 12) & (b > 150)))
fg = cv2.morphologyEx(fg, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
n, lab, st, _ = cv2.connectedComponentsWithStats(fg)
fg = u8(np.isin(lab, [i for i in range(1, n) if st[i, 4] > 20000]))
fg = cv2.morphologyEx(fg, cv2.MORPH_CLOSE, np.ones((7, 7), np.uint8))
fg = cv2.drawContours(np.zeros_like(fg), cv2.findContours(fg, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], -1, 1, -1) > 0

# ---- the two holding hands: skin + sleeve components, grown over their own ink ----
skin = (r - g > 30) & (r - b > 30) & (r > 140) & fg
navy = (mx < 125) & (b - r > 14) & fg
def comp(m, seeds, er=5):
    n, lab = cv2.connectedComponents(cv2.erode(u8(m), np.ones((er, er), np.uint8)))
    out = np.zeros(m.shape, bool)
    for x, y in seeds:
        if lab[y, x] > 0: out |= lab == lab[y, x]
    return cv2.dilate(u8(out), np.ones((er, er), np.uint8)) > 0
def grow(core, region):
    ink = (mx < 110) & ~navy
    out = core | (cv2.dilate(u8(core), E(15)) > 0) & ink & fg
    out |= region & fg
    out = cv2.morphologyEx(u8(out), cv2.MORPH_CLOSE, E(15))
    out = cv2.drawContours(np.zeros_like(out), cv2.findContours(out, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], -1, 1, -1)
    return (out > 0) & fg
xx, yy = np.meshgrid(np.arange(W), np.arange(H))
Lm = grow(comp(skin, [(550, 750), (800, 640), (450, 820), (880, 640), (870, 655)]) | comp(navy, [(200, 600), (60, 500)]), xx < 472)
Rm = grow(comp(skin, [(1250, 880), (1380, 1040), (973, 827), (950, 900), (977, 950), (965, 835), (945, 910), (970, 955)]) | comp(navy, [(1700, 800)]), xx > 1412)
openm = cv2.morphologyEx(u8(fg & ~Lm & ~Rm), cv2.MORPH_OPEN, E(9))
n, lab, st, _ = cv2.connectedComponentsWithStats(openm)
openm = lab == 1 + np.argmax(st[1:, 4])

# ---- snowflake on the palm ----
fl = ((xx - 995) ** 2 + (yy - 395) ** 2 < 62 ** 2) & (r - b < 45) & (mx > 150)
fl = cv2.dilate(u8(fl), E(3)) > 0

# ---- panel 2: the arm with the hands painted out ----
def side(p, a, c):   # > 0 when p is right of the directed line a -> c (y down)
    return (c[0] - a[0]) * (p[1] - a[1]) - (c[1] - a[1]) * (p[0] - a[0])
def right_of(poly):  # region to the right of a top-to-bottom polyline
    m = np.zeros((H, W), bool)
    for (a, c) in zip(poly[:-1], poly[1:]):
        band = (yy >= a[1]) & (yy < c[1])
        m |= band & (side((xx, yy), a, c) < 0)
    return m
wristL = [(772, 540), (762, 575), (742, 660), (716, 740), (700, 802), (640, 900), (560, 1000), (540, 1081)]
armR = [(1076, 600), (1076, 748), (1118, 800), (1188, 900), (1234, 1000), (1256, 1081)]
under = (Lm & right_of(wristL)) | (Rm & ~right_of(armR) & (yy >= 748))
arm = openm | under
arm = cv2.morphologyEx(u8(arm), cv2.MORPH_CLOSE, E(9)) > 0
src_ok = openm & ~(cv2.dilate(u8(Lm | Rm), E(7)) > 0)
_, idx = cv2.distanceTransformWithLabels(u8(~src_ok), cv2.DIST_L2, 5, labelType=cv2.DIST_LABEL_PIXEL)
ys, xs = np.where(src_ok)
lut = np.zeros((idx.max() + 1, 2), np.int32); lut[idx[ys, xs]] = np.stack([ys, xs], 1)
near = im[lut[idx, 0], lut[idx, 1]]
clean = im.copy(); clean[~src_ok] = near[~src_ok]
hole = cv2.dilate(u8(arm & ~src_ok), E(5))
# flatten the nearest-neighbour streaks into cel-like areas, keep it away from the visible art
sm = cv2.medianBlur(clean, 21); sm = cv2.bilateralFilter(sm, 9, 40, 9)
clean[hole > 0] = sm[hole > 0]
band = (hole > 0) & Lm & (yy < 742) & (xx > 700)
clean[band] = (198, 207, 221)
clean = cv2.inpaint(clean, cv2.dilate(u8(fl), E(13)), 4, cv2.INPAINT_TELEA)        # palm without the flake
# ink the new silhouette where the arm edge used to be hidden by a hand
edge = cv2.morphologyEx(u8(arm), cv2.MORPH_GRADIENT, E(3)) > 0
newedge = cv2.dilate(u8(edge & (Lm | Rm)), E(5)) > 0
clean[newedge & arm] = (26, 20, 20)
clean = ink(clean, arm)
panel2 = np.full_like(im, (250, 226, 205)); keep2 = cv2.dilate(u8(arm), E(13)) > 0
panel2[keep2] = clean[keep2]

# ---- panel 0: snow plate. Smooth fill + mid-frequency detail borrowed from visible snow ----
gone = cv2.dilate(u8(fg), E(27)) > 0
small = cv2.resize(im, (W // 8, H // 8), interpolation=cv2.INTER_AREA)
sg = cv2.resize(u8(gone), (W // 8, H // 8), interpolation=cv2.INTER_NEAREST)
base = cv2.inpaint(small, cv2.dilate(sg, np.ones((5, 5), np.uint8)), 6, cv2.INPAINT_TELEA)
base = cv2.GaussianBlur(cv2.resize(base, (W, H), interpolation=cv2.INTER_CUBIC), (0, 0), 14).astype(np.float32)
imf = im.astype(np.float32)
# detail = picture minus its own smooth version, computed only over snow (normalised blur)
wgt = (~gone).astype(np.float32)
blur = cv2.GaussianBlur(imf * wgt[..., None], (0, 0), 45) / np.maximum(cv2.GaussianBlur(wgt, (0, 0), 45), 1e-3)[..., None]
det = (imf - blur) * wgt[..., None]
valid = cv2.erode(u8(~gone), E(25)).astype(np.float32)
acc = np.zeros_like(imf); accw = np.zeros((H, W), np.float32)
for dx, dy in [(0, -560), (640, -330), (-640, -330), (980, 60), (-980, 60), (420, 330), (-420, 330), (1180, -420), (-1180, -420), (300, -760), (-300, -760), (0, 600)]:
    M = np.float32([[1, 0, -dx], [0, 1, -dy]])
    d2 = cv2.warpAffine(det, M, (W, H)); v2 = cv2.GaussianBlur(cv2.warpAffine(valid, M, (W, H)), (0, 0), 10)
    take = v2 * (1.0 - np.clip(accw, 0, 1))
    acc += d2 * take[..., None]; accw += take
plate = base + acc
m = cv2.GaussianBlur(gone.astype(np.float32), (0, 0), 4)[..., None]
panel0 = np.clip(imf * (1 - m) + plate * m, 0, 255).astype(np.uint8)

# ---- panel 1: original, flattened away from the traced parts ----
keep1 = cv2.dilate(u8(Lm | Rm | fl), E(13)) > 0
panel1 = np.full_like(im, (250, 226, 205)); panel1[keep1] = ink(im, Lm | Rm)[keep1]

cv2.imwrite(f'{D}/atlas.png', np.vstack([panel0, panel1, panel2]))
Z = np.zeros((H, W), np.uint8)
os.makedirs(f'{D}/masks', exist_ok=True)
cv2.imwrite(f'{D}/masks/lhand.png', np.vstack([Z, u8(Lm) * 255, Z]))
cv2.imwrite(f'{D}/masks/rhand.png', np.vstack([Z, u8(Rm) * 255, Z]))
cv2.imwrite(f'{D}/masks/flake.png', np.vstack([Z, u8(fl) * 255, Z]))
cv2.imwrite(f'{D}/masks/open.png', np.vstack([Z, Z, u8(arm) * 255]))
chk = np.hstack([cv2.resize(panel0, (960, 540)), cv2.resize(panel2, (960, 540))])
cv2.imwrite(f'{D}/masks/_check.jpg', chk, [cv2.IMWRITE_JPEG_QUALITY, 88])
cv2.imwrite(f'{D}/masks/_check2.jpg', panel2[480:1080, 480:1380], [cv2.IMWRITE_JPEG_QUALITY, 90])
print('L', Lm.mean(), 'R', Rm.mean(), 'open', arm.mean(), 'flake px', fl.sum())
