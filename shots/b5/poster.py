"""Make a clean flat-colour plate for engine/trace.py, at UP x the source size.
usage: python3 shots/b5/poster.py src.png mask.png out_plate.png out_mask.png UP K_fig K_bg ["x0,y0,x1,y1;..."]
Why: trace.py classifies every pixel of a cubic-upscaled image, so a thin anti-aliased ink line splits into
one-pixel threads of in-between classes and is dropped. Here the image is enlarged, and every pixel is snapped to a
small palette: flat areas take their nearest colour, edge pixels choose between ink and the flat colours beside
them. Lines come out hard-edged and several pixels wide, which trace.py keeps. Rects (source pixels) mark small
detail (glasses, watch) that gets its own colours. The mask is enlarged too and grown over the ink outline."""
import cv2, numpy as np, sys
src0 = cv2.imread(sys.argv[1]); m0 = cv2.imread(sys.argv[2], 0)
UP = int(sys.argv[5]); KF = int(sys.argv[6]); KB = int(sys.argv[7])
rects = [tuple(int(v) * UP for v in r.split(',')) for r in sys.argv[8].split(';')] if len(sys.argv) > 8 else []
src = cv2.resize(src0, None, fx=UP, fy=UP, interpolation=cv2.INTER_CUBIC) if UP > 1 else src0
m = cv2.resize(m0, None, fx=UP, fy=UP, interpolation=cv2.INTER_LINEAR) > 127
H, W = m.shape
lab = cv2.cvtColor(src, cv2.COLOR_BGR2LAB).astype(np.float32)
k3 = np.ones((3, 3), np.uint8)
rng = (cv2.dilate(src, k3).astype(int) - cv2.erode(src, k3).astype(int)).max(-1)
flat_all = rng < (26 if UP == 1 else 16)
crit = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 60, 0.1)
wgt = np.array([1.0, 1.4, 1.4])

def snap(reg, K, rects, merge):
    """labels + palette (BGR) for region reg."""
    cv2.setRNGSeed(3)
    flat = flat_all & reg
    px = lab[flat]
    if len(px) > 300000: px = px[np.random.default_rng(1).choice(len(px), 300000, replace=False)]
    _, _, cen = cv2.kmeans(px, K, None, crit, 5, cv2.KMEANS_PP_CENTERS)
    keep = []
    for c in cen[np.argsort(-cen[:, 0])]:
        if all(np.linalg.norm((c - q) * wgt) > merge for q in keep): keep.append(c)
    dark = lab[reg & (lab[..., 0] < 45)]
    ink = np.median(dark, axis=0) if len(dark) > 50 else np.array([18, 128, 128], np.float32)
    keep = [c for c in keep if np.linalg.norm(c - ink) > 14] + [ink]
    NBASE = len(keep) - 1
    for (x0, y0, x1, y1) in rects:
        _, _, c2 = cv2.kmeans(lab[y0:y1, x0:x1].reshape(-1, 3), 7, None, crit, 5, cv2.KMEANS_PP_CENTERS)
        for c in c2:
            if c[0] < 80: continue                                   # dark detail is ink
            if all(np.linalg.norm((c - q) * wgt) > 12 for q in keep): keep.insert(len(keep) - 1, c)
    cen = np.array(keep, np.float32); INK = len(cen) - 1
    near = np.zeros((H, W), np.int32)
    for y in range(0, H, 128):
        d = ((lab[y:y + 128, :, None, :] - cen[None, None]) ** 2).sum(-1)
        near[y:y + 128] = d.argmin(-1)
    inr = np.zeros((H, W), bool)
    for (x0, y0, x1, y1) in rects: inr[y0:y1, x0:x1] = True
    ks = np.ones((1 + 4 * UP, 1 + 4 * UP), np.uint8)
    allowed = np.zeros((H, W, len(cen)), bool)
    for c in range(NBASE): allowed[..., c] = cv2.dilate(((near == c) & flat).astype(np.uint8), ks) > 0
    allowed[inr] = True
    allowed[..., INK] = True
    labels = np.zeros((H, W), np.int32)
    for y in range(0, H, 128):
        d = ((lab[y:y + 128, :, None, :] - cen[None, None]) ** 2).sum(-1)
        d[..., INK] *= 2.4                                           # lines keep their drawn weight
        labels[y:y + 128] = np.where(allowed[y:y + 128], d, 1e12).argmin(-1)
    ok = flat & ~inr & (near < NBASE)
    labels = np.where(ok, near, labels)
    pal = cv2.cvtColor(cen.reshape(-1, 1, 3).astype(np.uint8), cv2.COLOR_LAB2BGR).reshape(-1, 3)
    print('palette', len(cen))
    return labels, pal, INK

out = src.copy()
band = cv2.dilate(m.astype(np.uint8), np.ones((1 + 6 * UP, 1 + 6 * UP), np.uint8)) > 0
if KB > 0:
    lb, pb, _ = snap(~cv2.erode(m.astype(np.uint8), np.ones((1 + 4 * UP, 1 + 4 * UP), np.uint8)).astype(bool), KB, [], 6)
    out[~m] = pb[lb][~m]
lf, pf, INK = snap(band, KF, rects, 9)
neutral = (np.abs(lab[..., 1] - 128) + np.abs(lab[..., 2] - 128) < 16) & (lab[..., 0] < 70)   # ink, not navy cloud
grow = band & (lf == INK) & neutral                                  # the ink outline belongs to the figure
m2 = m | grow
n, cc, st, _ = cv2.connectedComponentsWithStats(m2.astype(np.uint8))
m2 = cc == (1 + np.argmax(st[1:, 4]))
m2 = cv2.morphologyEx(m2.astype(np.uint8), cv2.MORPH_CLOSE, k3) > 0
out[m2] = pf[lf][m2]
cv2.imwrite(sys.argv[3], out); cv2.imwrite(sys.argv[4], m2.astype(np.uint8) * 255)
