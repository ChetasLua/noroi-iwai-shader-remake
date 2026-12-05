# d2 p1: cut Nobara into parts (run from the project root).  python3 shots/d2/p1/mkparts.py
import cv2, numpy as np
D = 'shots/d2/p1/masks/'
im = cv2.imread('ref/gen/d2a.png'); H, W = im.shape[:2]
rgb = im[..., ::-1].astype(np.float32) / 255
hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV).astype(int); h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
X, Y = np.meshgrid(np.arange(W), np.arange(H))
def poly(pts):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array(pts, np.int32)], 1); return m > 0
def fillholes(m):
    m = m.astype(np.uint8)
    return cv2.drawContours(np.zeros_like(m), cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], -1, 1, -1) > 0
def largest(m):
    n, lab, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8))
    return lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])
teal = (h > 80) & (h < 102) & (s > 60)
flame = (h >= 95) & (h <= 112) & (s > 120) & (v > 150); flame[:, :940] = False
nb = (~teal) & (~flame); nb[:, 1078:] = False
nb[(X > 1010) & (Y < 900)] = False
nb = cv2.morphologyEx(nb.astype(np.uint8), cv2.MORPH_OPEN, E(3)); nb = cv2.morphologyEx(nb, cv2.MORPH_CLOSE, E(7))
whole = fillholes(largest(nb))
# the baked ground shadow touches the shoes: keep only what is above the soles
whole &= ~((Y > 1062))
dark = v < 95
def ink(m, n, lim):
    for _ in range(n): m = m | ((cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0) & dark & lim)
    return m
# ---- head: hair + skin colours inside a loose polygon, holes filled, ink grown ----
hp = poly([(345, 92), (665, 92), (665, 300), (612, 300), (570, 322), (500, 316), (452, 308), (440, 292), (345, 292)])
skin = (rgb[..., 0] > 0.72) & (rgb[..., 1] > 0.55) & (rgb[..., 2] > 0.45) & (rgb[..., 0] - rgb[..., 2] > 0.12)
hair = (h >= 5) & (h <= 20) & (s > 90) & (v > 70)
white_collar = (rgb.min(2) > 0.62) & (rgb[..., 0] - rgb[..., 2] < 0.08)
hd = (skin | hair) & hp & whole
hd = cv2.morphologyEx(hd.astype(np.uint8), cv2.MORPH_CLOSE, E(9)) > 0
hd = fillholes(largest(hd))
hd &= ~(white_collar & (Y > 290) & (X < 505))
hd = ink(hd, 4, hp & whole)
head = hd & whole
# ---- hammer forearm (fist, hammer, sleeve to the elbow) and upper arm ----
farm = poly([(215, 15), (505, 15), (505, 110), (400, 140), (352, 160), (348, 197), (232, 224), (215, 222)]) & whole & ~head
uarm = poly([(222, 228), (232, 224), (348, 197), (424, 232), (418, 252), (374, 378), (300, 335), (218, 262)]) & whole & ~head & ~farm
# ---- front arm ----
armf = poly([(552, 293), (544, 330), (551, 376), (574, 404), (600, 409), (700, 430), (860, 425), (900, 440), (1010, 440), (1010, 225), (880, 225), (700, 292), (600, 288)]) & whole & ~head
# ---- legs: tights and shoes (not navy) below the skirt ----
navy = (rgb[..., 2] - rgb[..., 0] > 0.035)
low = whole & (Y > 690) & ~navy
low = cv2.morphologyEx(low.astype(np.uint8), cv2.MORPH_OPEN, E(5)) > 0
low = cv2.morphologyEx(low.astype(np.uint8), cv2.MORPH_CLOSE, E(5)) > 0
n, lab, st, _ = cv2.connectedComponentsWithStats(low.astype(np.uint8))
legs = np.zeros_like(low)
for i in range(1, n):
    if st[i, cv2.CC_STAT_AREA] > 3000: legs |= lab == i
legs = ink(legs, 3, whole & (Y > 700) & ~navy | (whole & (Y > 870)))
legs |= whole & (Y > 870)
legb = legs & (X < 470); legf = legs & (X >= 470)
# ---- pelvis: belt + skirt ----
pel = poly([(398, 528), (470, 513), (545, 497), (563, 500), (566, 545), (820, 700), (820, 900), (120, 900), (120, 680), (398, 572)]) & whole & ~legs
torso = whole & ~head & ~farm & ~uarm & ~armf & ~legs & ~pel
torso = largest(torso)
for nm, m in (('whole', whole), ('head', head), ('farm', farm), ('uarm', uarm), ('armf', armf), ('legb', legb), ('legf', legf), ('pelvis', pel), ('torso', torso)):
    cv2.imwrite(D + nm + '.png', m.astype(np.uint8) * 255)
col = {'head': (0, 255, 255), 'farm': (0, 128, 255), 'uarm': (0, 255, 0), 'armf': (255, 0, 255), 'legb': (255, 255, 0), 'legf': (0, 0, 255), 'pelvis': (255, 128, 0), 'torso': (255, 255, 255)}
ov = im.copy().astype(np.float32) * 0.45
for nm, c in col.items():
    m = cv2.imread(D + nm + '.png', 0) > 127
    ov[m] = ov[m] + 0.45 * np.array(c)
left = (whole & ~(head | farm | uarm | armf | legs | pel | torso))
ov[left] = (0, 0, 0)
print('unassigned px', left.sum())
cv2.imwrite(D + 'parts_overlay.jpg', np.clip(ov, 0, 255).astype(np.uint8)[:, :1100])
# ---- nails: tight mask (flame + steel), and a wider "glowfill" mask so the background is inpainted under the glow ----
fl = cv2.morphologyEx(flame.astype(np.uint8), cv2.MORPH_CLOSE, E(9))
near = cv2.dilate(fl, E(61)) > 0
nail = (~teal) & near & (X > 1000)
m = ((fl > 0) | nail).astype(np.uint8)
m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, E(9)); m = cv2.morphologyEx(m, cv2.MORPH_OPEN, E(3))
n, lab, st, cen = cv2.connectedComponentsWithStats(m)
keep = np.zeros_like(m); ids = []
for i in range(1, n):
    if st[i, cv2.CC_STAT_AREA] > 1500: keep[lab == i] = 1; ids.append(i)
keep[whole] = 0
cv2.imwrite(D + 'nails.png', keep * 255)
gf = (cv2.dilate(keep, E(91)) > 0) & ~(keep > 0) & ~whole
cv2.imwrite(D + 'glowfill.png', gf.astype(np.uint8) * 255)
ids.sort(key=lambda i: st[i, cv2.CC_STAT_TOP])
print('nail components', len(ids))
prev = None
for i in ids:
    ys, xs = np.nonzero(lab == i)
    print('nail', 'x', xs.min(), xs.max(), 'y', ys.min(), ys.max(), 'area', len(xs))
    cols = {}
    for x in range(1000, 1800, 20):
        yy = ys[xs == x]
        if len(yy): cols[x] = (yy.min(), yy.max())
    if prev is not None:
        pts = [(x, 0.5 * (prev[x][1] + cols[x][0])) for x in cols if x in prev]
        if pts:
            a = np.polyfit([p[0] for p in pts], [p[1] for p in pts], 1); gap = min(cols[x][0] - prev[x][1] for x in cols if x in prev)
            print('  split line above this nail: y = %.4f * x + %.1f   min gap %d' % (a[0], a[1], gap))
    prev = cols
ov = im.copy(); ov[keep == 0] = (ov[keep == 0] * 0.3).astype(np.uint8); ov[gf] = ov[gf] + np.array([60, 0, 60], np.uint8)
cv2.imwrite(D + 'nails_overlay.jpg', ov[:, 900:])
# ---- plate: the same art with the nails and their glow painted out smoothly (the engine's own fill facets over so wide a hole) ----
hole = (cv2.dilate(keep, E(91)) > 0) & ~cv2.dilate(whole.astype(np.uint8), E(9)).astype(bool)
sm = cv2.resize(im, (W // 6, H // 6), interpolation=cv2.INTER_AREA)
hs = cv2.resize((hole | (cv2.dilate(whole.astype(np.uint8), E(41)) > 0)).astype(np.uint8), (W // 6, H // 6), interpolation=cv2.INTER_NEAREST)
fill = cv2.inpaint(sm, cv2.dilate(hs, np.ones((3, 3), np.uint8)) * 255, 8, cv2.INPAINT_NS)
fill = cv2.GaussianBlur(cv2.resize(fill, (W, H), interpolation=cv2.INTER_CUBIC), (0, 0), 14)
a = cv2.GaussianBlur(hole.astype(np.float32), (0, 0), 5)[..., None]
a[keep > 0] = 0                                    # the nails and flames themselves stay: their layer is traced from this plate
plate = (im * (1 - a) + fill * a).astype(np.uint8)
cv2.imwrite('shots/d2/p1/plate.png', plate)
