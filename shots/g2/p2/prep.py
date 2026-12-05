#!/usr/bin/env python3
"""g2 p2: masks for the three faces.   python3 shots/g2/p2/prep.py   (from the project root)
GrabCut (half size, seeded discs) separates the figures from sky and mountains; two hand-placed polylines along the
shoulder seams split the union into megumi | yuji | nobara."""
import cv2, numpy as np, os
D = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread('ref/gen/g2b.png'); H, W = im.shape[:2]
sm = cv2.resize(im, (W // 2, H // 2), interpolation=cv2.INTER_AREA)
tri = np.full(sm.shape[:2], cv2.GC_PR_BGD, np.uint8)
tri[380:, :] = cv2.GC_PR_FGD; tri[100:380, 80:300] = cv2.GC_PR_FGD; tri[60:380, 370:610] = cv2.GC_PR_FGD; tri[120:400, 660:930] = cv2.GC_PR_FGD
FG = [(350,450,90),(300,200,70),(200,900,120),(120,800,60),(980,450,120),(950,180,70),(950,800,90),(900,1000,70),(1600,520,90),(1500,400,40),
      (1780,420,40),(1650,950,100),(450,300,60),(1100,250,50),(820,250,40),(1560,280,50),(1400,1000,60),(600,1000,60),(1850,1000,50),(40,1000,40),
      (1350,600,30),(1820,600,25),(1160,520,18),(760,520,15),(170,470,15),(1790,530,15),
      (740,250,35),(730,380,30),(765,170,18),(860,580,24),(50,700,22),(790,685,18),(585,845,22),(1215,690,22),(1360,892,18),(1430,905,16),
      (1830,925,22),(1880,850,16),(320,130,14),(180,150,10),(555,210,10),(910,150,10),(1015,140,10),(1065,180,10),(490,712,10),(640,835,14),(1480,215,12),(1560,205,10),(735,300,22),(740,400,20),(775,140,12)]
BG = [(60,60,40),(700,60,40),(1300,100,40),(1850,100,50),(1255,520,16),(650,540,40),(40,600,25),(1895,720,18),(665,632,30),(1440,830,26),
      (610,720,25),(30,330,25),(1880,330,30),(1270,330,14),(690,420,12),(1100,40,25),(250,30,18),(1690,150,30)]
for x, y, r in FG: cv2.circle(tri, (x // 2, y // 2), r // 2, cv2.GC_FGD, -1)
for x, y, r in BG: cv2.circle(tri, (x // 2, y // 2), r // 2, cv2.GC_BGD, -1)
bgm, fgm = np.zeros((1, 65)), np.zeros((1, 65))
cv2.grabCut(sm, tri, None, bgm, fgm, 5, cv2.GC_INIT_WITH_MASK)
m = ((tri == cv2.GC_FGD) | (tri == cv2.GC_PR_FGD)).astype(np.uint8)
m = cv2.resize(m, (W, H), interpolation=cv2.INTER_NEAREST)
# refine at full size in a band around the half-size edge
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
t2 = np.where(m > 0, cv2.GC_PR_FGD, cv2.GC_PR_BGD).astype(np.uint8)
t2[cv2.erode(m, E(15)) > 0] = cv2.GC_FGD; t2[cv2.dilate(m, E(15)) == 0] = cv2.GC_BGD
cv2.grabCut(im, t2, None, bgm, fgm, 2, cv2.GC_INIT_WITH_MASK)
m = ((t2 == cv2.GC_FGD) | (t2 == cv2.GC_PR_FGD)).astype(np.uint8)
m = cv2.morphologyEx(cv2.morphologyEx(m, cv2.MORPH_OPEN, E(5)), cv2.MORPH_CLOSE, E(5))
n, lab, st, _ = cv2.connectedComponentsWithStats(m)
m = np.isin(lab, [i for i in range(1, n) if st[i, 4] > 30000]).astype(np.uint8)
inv = 1 - m; n, lab, st, _ = cv2.connectedComponentsWithStats(inv)      # fill small holes
for i in range(1, n):
    if st[i, 4] < 1500: m[lab == i] = 1
fg = cv2.dilate(m, E(9)) > 0
xx, yy = np.meshgrid(np.arange(W), np.arange(H))
def right_of(poly):
    out = np.zeros((H, W), bool)
    for a, c in zip(poly[:-1], poly[1:]):
        band = (yy >= a[1]) & (yy < c[1])
        xs = a[0] + (c[0] - a[0]) * (yy - a[1]) / max(c[1] - a[1], 1)
        out |= band & (xx > xs)
    return out
A = [(678, 0), (678, 340), (640, 420), (620, 640), (575, 790), (525, 850), (470, 870), (420, 910), (400, 970), (360, 1050), (350, 1081)]
B = [(1265, 0), (1265, 400), (1282, 560), (1282, 745), (1345, 790), (1350, 850), (1300, 955), (1250, 1081)]
meg = fg & ~right_of(A); nob = fg & right_of(B); yuj = fg & ~meg & ~nob
os.makedirs(f'{D}/masks', exist_ok=True)
for nm, mm in (('megumi', meg), ('yuji', yuj), ('nobara', nob)): cv2.imwrite(f'{D}/masks/{nm}.png', mm.astype(np.uint8) * 255)
ov = im.copy(); ov[~fg] = (ov[~fg] * 0.25).astype(np.uint8)
ov[meg] = (ov[meg] * 0.8 + np.array([60, 0, 0])).clip(0, 255).astype(np.uint8); ov[nob] = (ov[nob] * 0.8 + np.array([0, 50, 0])).clip(0, 255).astype(np.uint8)
cv2.imwrite(f'{D}/masks/_overlay.jpg', ov, [cv2.IMWRITE_JPEG_QUALITY, 85])
S='/tmp/'
cv2.imwrite(S+'p2ov_a.jpg', ov[0:560,0:1000]); cv2.imwrite(S+'p2ov_b.jpg', ov[0:560,920:1920]); cv2.imwrite(S+'p2ov_c.jpg', cv2.resize(ov[540:1080], (1422, 400)))
print('fg', fg.mean())


def ink(src, m):
    """Thin soft ink lines trace pale and dashed: inside mask m push line pixels (black-hat on lightness) to the local dark."""
    Lc = cv2.cvtColor(src, cv2.COLOR_BGR2LAB)[..., 0]
    bh = cv2.morphologyEx(Lc, cv2.MORPH_BLACKHAT, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))).astype(np.float32)
    w = np.clip((bh - 14.0) / 26.0, 0, 1)
    w = np.maximum(w, 0.55 * cv2.dilate(w, np.ones((2, 2), np.uint8)))
    w = cv2.GaussianBlur(w, (0, 0), 0.5) * m.astype(np.float32)
    dark = cv2.erode(src, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))).astype(np.float32) * 0.82
    return np.clip(src.astype(np.float32) * (1 - w[..., None]) + dark * w[..., None], 0, 255).astype(np.uint8)

# ---- faces: skin regions (holes filled: eyes, mouths, plasters, tears) get a layer of their own with more classes ----
b, g, r = [im[..., i].astype(int) for i in range(3)]
skin = fg & (r > 175) & (r - b > 38) & (r - b < 112) & (r - g > 18) & (r - g < 72) & (g > 125)
skin = cv2.morphologyEx(skin.astype(np.uint8), cv2.MORPH_CLOSE, E(7))
n, lab, st, _ = cv2.connectedComponentsWithStats(skin)
seeds = [(360, 520), (980, 560), (1600, 560), (330, 640), (1000, 700), (1650, 720)]
ids = {int(lab[y, x]) for x, y in seeds if lab[y, x] > 0}
faces = np.isin(lab, list(ids)).astype(np.uint8)
faces = cv2.morphologyEx(faces, cv2.MORPH_CLOSE, E(31))
faces = cv2.drawContours(np.zeros_like(faces), cv2.findContours(faces, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], -1, 1, -1)
faces = cv2.morphologyEx(faces, cv2.MORPH_OPEN, E(9))
mxc = im.max(axis=2)
patch = nob & (xx > 1390) & (xx < 1650) & (yy > 290) & (yy < 610) & (mxc > 165) & (r - b < 42)
patch = cv2.morphologyEx(cv2.morphologyEx(patch.astype(np.uint8), cv2.MORPH_OPEN, E(5)), cv2.MORPH_CLOSE, E(21))
faces = ((cv2.dilate(faces, E(7)) > 0) | (cv2.dilate(patch, E(5)) > 0)) & fg
cv2.imwrite(f'{D}/masks/faces.png', faces.astype(np.uint8) * 255)
ov = im.copy(); ov[~faces] = (ov[~faces] * 0.3).astype(np.uint8)
cv2.imwrite(f'{D}/masks/_faces.jpg', cv2.resize(ov, (1280, 720)), [cv2.IMWRITE_JPEG_QUALITY, 85])
print('faces', faces.mean(), ids)

# ---- traced source: inked lines everywhere on the figures; the three plasters pushed a step darker so they keep a class ----
lab3 = cv2.cvtColor(im, cv2.COLOR_BGR2LAB).astype(int)
pl = faces & (abs(lab3[..., 0] - 203) < 8) & (lab3[..., 1] >= 131) & (lab3[..., 1] <= 137) & (lab3[..., 2] >= 140) & (lab3[..., 2] <= 150)
pl = cv2.morphologyEx(pl.astype(np.uint8), cv2.MORPH_OPEN, E(7))
n, lb, st, _ = cv2.connectedComponentsWithStats(pl)
pl = np.isin(lb, [i for i in range(1, n) if 900 < st[i, 4] < 9000]).astype(np.uint8)
pl = cv2.morphologyEx(pl, cv2.MORPH_CLOSE, E(9)) > 0
out = im.copy().astype(np.float32); out[pl] = out[pl] * np.array([0.86, 0.90, 0.93])
out = ink(out.astype(np.uint8), fg)
cv2.imwrite(f'{D}/src.png', out)
print('plaster px', pl.sum(), [tuple(st[i, :2]) for i in range(1, n) if 900 < st[i, 4] < 9000])
