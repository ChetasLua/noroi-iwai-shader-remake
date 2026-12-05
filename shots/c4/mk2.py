#!/usr/bin/env python3
"""c4 rig masks: p1 fist + arcs, p2 iris + eye opening, p3 hammer / nail / flame / burst / sparks. Overlays in scratch dir (argv[1])."""
import sys, json, pathlib, cv2, numpy as np
root = pathlib.Path(__file__).resolve().parent
ref = root.parents[1] / 'ref/gen'
S = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else root / 'qa'
def ov(img, masks, name, crop=None, size=(1200, 675)):
    o = img.copy().astype(np.float32)
    cols = [(0, 0, 255), (0, 255, 0), (255, 0, 0), (0, 255, 255), (255, 0, 255)]
    for m, c in zip(masks, cols):
        o[m > 0] = 0.5 * o[m > 0] + 0.5 * np.array(c)
        cs, _ = cv2.findContours(m, cv2.RETR_LIST, cv2.CHAIN_APPROX_NONE); cv2.drawContours(o, cs, -1, c, 2)
    o = o.astype(np.uint8)
    if crop: x, y, w, h = crop; o = o[y:y + h, x:x + w]
    cv2.imwrite(str(S / name), cv2.resize(o, size), [1, 82])
def fill(m):
    cs, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE); o = np.zeros_like(m); cv2.drawContours(o, cs, -1, 255, -1); return o
def comp(binm, seeds):
    n, lab = cv2.connectedComponents(binm); o = np.zeros(binm.shape, np.uint8)
    for (x, y) in seeds:
        if lab[y, x] > 0: o[lab == lab[y, x]] = 255
        else: print('  seed missed', x, y)
    return o
K = lambda r: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))

# ---------------- p1: fist (skin, wraps, sleeve) and the lightning ----------------
img = cv2.imread(str(root / 'p1/src.png')); hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV); H, W = img.shape[:2]
arc = ((hsv[..., 0] > 84) & (hsv[..., 0] < 108) & (hsv[..., 1] > 110) & (hsv[..., 2] > 170)).astype(np.uint8) * 255
arc = cv2.dilate(cv2.morphologyEx(arc, cv2.MORPH_OPEN, K(1)), K(5))
gc = np.full((H, W), cv2.GC_PR_BGD, np.uint8)
warm = ((hsv[..., 0] < 30) | (hsv[..., 0] > 160)) & (hsv[..., 2] > 90)            # skin
pale = (hsv[..., 1] < 45) & (hsv[..., 2] > 150)                                 # wraps
navy = (hsv[..., 0] > 112) & (hsv[..., 0] < 135) & (hsv[..., 1] > 110) & (hsv[..., 2] < 120)   # sleeve
roi = np.zeros((H, W), bool); roi[20:, 300:1420] = True
gc[(warm | pale) & roi] = cv2.GC_PR_FGD
sl = np.zeros((H, W), bool); sl[830:, 300:1080] = True
gc[navy & sl] = cv2.GC_PR_FGD
gc[cv2.erode(((warm | pale) & roi).astype(np.uint8), K(6)) > 0] = cv2.GC_FGD
gc[:, :280] = cv2.GC_BGD; gc[:, 1440:] = cv2.GC_BGD; gc[:14] = cv2.GC_BGD
cv2.grabCut(img, gc, None, np.zeros((1, 65)), np.zeros((1, 65)), 4, cv2.GC_INIT_WITH_MASK)
fist = ((gc == cv2.GC_FGD) | (gc == cv2.GC_PR_FGD)).astype(np.uint8) * 255
fist = cv2.morphologyEx(fist, cv2.MORPH_CLOSE, K(4)); fist = cv2.morphologyEx(fist, cv2.MORPH_OPEN, K(3))
n, lab, st, _ = cv2.connectedComponentsWithStats(fist); fist = ((lab == 1 + np.argmax(st[1:, 4])).astype(np.uint8) * 255); fist = fill(fist)
fist[arc > 0] = np.where(cv2.erode(fist, K(9))[arc > 0] > 0, 255, 0)             # lightning keeps its own pixels outside the hand
arc[fist > 0] = 0
(root / 'p1/masks').mkdir(exist_ok=True)
cv2.imwrite(str(root / 'p1/masks/fist.png'), fist); cv2.imwrite(str(root / 'p1/masks/arc.png'), arc)
ov(img, [fist, arc], 'ov_p1.jpg')

# ---------------- p2: iris (brown disc under the lid) and the eye opening ----------------
img = cv2.imread(str(root / 'p2/src.png')); hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV); g = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
brown = ((hsv[..., 0] > 5) & (hsv[..., 0] < 24) & (hsv[..., 1] > 150) & (hsv[..., 2] > 70) & (hsv[..., 2] < 235)).astype(np.uint8) * 255
brown[:, :840] = 0; brown[:, 1320:] = 0; brown[:380] = 0; brown[720:] = 0
brown = comp(cv2.morphologyEx(brown, cv2.MORPH_OPEN, K(2)), [(1000, 640)])
ys, xs = np.nonzero(brown)
cs, _ = cv2.findContours(brown, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE); pts = max(cs, key=len)[:, 0, :].astype(np.float64)
pts = pts[pts[:, 1] > ys.min() + 0.55 * (ys.max() - ys.min())]
A = np.c_[2 * pts, np.ones(len(pts))]; sol = np.linalg.lstsq(A, (pts ** 2).sum(1), rcond=None)[0]
cx, cy = sol[:2]; r = float(np.sqrt(sol[2] + cx * cx + cy * cy)); print('p2 iris circle', round(cx, 1), round(cy, 1), round(r, 1))
yl = lambda x: 550.0 + (x - 877.0) * (442.0 - 550.0) / (1252.0 - 877.0)
cand = (~((hsv[..., 1] < 60) & (hsv[..., 2] > 150))).astype(np.uint8) * 255
YY, XX = np.mgrid[0:H, 0:W]
cand[(XX < 860) | (XX > 1312) | (YY > 712) | (YY < yl(XX) + 3)] = 0
cand = comp(cv2.morphologyEx(cand, cv2.MORPH_OPEN, K(1)), [(1000, 640)])
ys, xs = np.nonzero(cand)
hull = cv2.convexHull(np.c_[xs, ys].astype(np.int32)); iris = np.zeros_like(g); cv2.fillConvexPoly(iris, hull, 255); iris = cv2.dilate(iris, K(4))
print('p2 iris bbox', xs.min(), xs.max(), ys.min(), ys.max())
white = ((hsv[..., 1] < 60) & (hsv[..., 2] > 170)).astype(np.uint8) * 255
white[:, :600] = 0; white[:, 1640:] = 0; white[:300] = 0; white[800:] = 0
white = comp(cv2.morphologyEx(white, cv2.MORPH_OPEN, K(2)), [(760, 690), (1400, 600)])
white = cv2.dilate(white, K(2)); white[iris > 0] = 0
(root / 'p2/masks').mkdir(exist_ok=True)
cv2.imwrite(str(root / 'p2/masks/iris.png'), iris); cv2.imwrite(str(root / 'p2/masks/eye.png'), white)
ov(img, [iris, white], 'ov_p2.jpg', crop=(560, 300, 1120, 630), size=(1120, 630))
for (x, y) in ((760, 690), (1380, 420), (1000, 640), (1100, 600), (700, 300), (500, 420), (900, 80)): print('p2 colour', x, y, img[y, x][::-1])

# ---------------- p3: hammer, nail, flame, burst, sparks ----------------
img = cv2.imread(str(ref / 'c4b.png')); hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV); g = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
flame = ((hsv[..., 0] > 95) & (hsv[..., 0] < 125) & (hsv[..., 1] > 120) & (hsv[..., 2] > 100)).astype(np.uint8) * 255
flame = cv2.dilate(cv2.morphologyEx(flame, cv2.MORPH_OPEN, K(1)), K(3))
lit = ((g > 70) & (flame == 0)).astype(np.uint8) * 255
core = cv2.erode(lit, K(2))
ham = comp(core, [(900, 300), (1500, 200), (1150, 250), (900, 600)])
nail = comp(core, [(930, 715), (930, 900), (1010, 722)])
burst = comp(core, [(700, 650), (1200, 650), (560, 560), (1400, 600)])
print('p3 overlaps ham/nail, ham/burst, nail/burst', int(((ham > 0) & (nail > 0)).sum()), int(((ham > 0) & (burst > 0)).sum()), int(((nail > 0) & (burst > 0)).sum()))
cv2.fillPoly(ham, [np.array([[1100, 250], [1250, 300], [1420, 330], [1428, 415], [1300, 405], [1180, 445], [1118, 485], [1100, 470]])], 255)
ham = cv2.dilate(fill(cv2.morphologyEx(ham, cv2.MORPH_CLOSE, K(6))), K(4)); cv2.ellipse(ham, (932, 638), (184, 50), 0, 0, 360, 255, -1)
nail = cv2.dilate(fill(cv2.morphologyEx(nail, cv2.MORPH_CLOSE, K(4))), K(4)); cv2.ellipse(nail, (930, 722), (138, 32), 0, 0, 360, 255, -1); cv2.fillConvexPoly(nail, np.array([[848, 740], [1012, 740], [988, 805], [878, 805]]), 255); nail[ham > 0] = 0; nail[flame > 0] = 0
burst = cv2.dilate(burst, K(2)); burst[(ham > 0) | (nail > 0) | (flame > 0)] = 0
sp = comp(core, [(645, 215), (545, 340), (268, 478), (430, 698), (540, 868), (1272, 868), (1470, 700), (1350, 490), (1262, 570)])
sp = cv2.dilate(sp, K(2)); sp[(ham > 0) | (nail > 0) | (flame > 0) | (burst > 0)] = 0
(root / 'p3/masks').mkdir(exist_ok=True)
for nme, m in (('hammer', ham), ('nail', nail), ('flame', flame), ('burst', burst), ('spark', sp)): cv2.imwrite(str(root / f'p3/masks/{nme}.png'), m)
ov(img, [ham, nail, flame, burst, sp], 'ov_p3.jpg')
for (x, y) in ((930, 800), (860, 950), (1000, 300), (300, 300)): print('p3 colour', x, y, img[y, x][::-1])

# ---------------- p5: measure the lid lines of both eyes ----------------
img = cv2.imread(str(ref / 'c4d.png')); g = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY).astype(int); b_, g_, r_ = [img[..., i].astype(int) for i in range(3)]
skin = (r_ - b_ > 28) & (r_ > 150)
for (cx, cy, R) in ((469.6, 659.1, 126.0), (1469.8, 660.2, 125.0)):
    up, dn, xsl = [], [], []
    for dx in range(-280, 281, 40):
        x = int(cx + dx); y0 = int(cy - (np.sqrt(R * R - dx * dx) + 8 if abs(dx) < R else 0)); y1 = int(cy + (np.sqrt(R * R - dx * dx) + 8 if abs(dx) < R else 0))
        y = y0
        while y > 300 and not (g[y, x] < 110 or skin[y, x]): y -= 1
        yy = y1
        while yy < 1000 and not (g[yy, x] < 110 or skin[yy, x]): yy += 1
        xsl.append(dx); up.append(y); dn.append(yy)
    print('p5 eye', cx, 'dx', xsl); print('   upper', up); print('   lower', dn)
for (x, y) in ((960, 800), (700, 420), (300, 100), (960, 60), (560, 120), (600, 560), (760, 900), (1100, 250)): print('p5 colour', x, y, img[y, x][::-1])
