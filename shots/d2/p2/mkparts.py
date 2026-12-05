# d2 p2: Nobara (body, hammer arm, head) and the curse (body, two arms, spikes).  python3 shots/d2/p2/mkparts.py
import cv2, numpy as np
D = 'shots/d2/p2/masks/'
im = cv2.imread('ref/gen/d2b.png'); H, W = im.shape[:2]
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
bgc = im[60, 60].astype(int)
teal = np.abs(im.astype(int) - bgc).sum(2) < 40
black = v < 38
blue = (h >= 98) & (h <= 115) & (s > 150) & (v > 110)
# ---- Nobara, whole ----
nb = (~teal) & (~blue) & (~black); nb[:, 760:] = False
nb = cv2.morphologyEx(nb.astype(np.uint8), cv2.MORPH_OPEN, E(3)); nb = cv2.morphologyEx(nb, cv2.MORPH_CLOSE, E(9))
nb = fillholes(largest(nb)).astype(np.uint8)
grow = cv2.dilate(nb, E(9)) & (black & (X < 760)).astype(np.uint8)
nb = cv2.dilate(cv2.morphologyEx(nb | grow, cv2.MORPH_CLOSE, E(3)), E(3))
nbfull = nb > 0
whole = cv2.morphologyEx((nbfull & ~teal).astype(np.uint8), cv2.MORPH_OPEN, E(3)) > 0
# her black belt and deepest shadows are the curse's colour: take the black that lies inside her own outline
mine = poly([(20, 330), (560, 330), (745, 640), (690, 1079), (0, 1079)]) & black & ~(cv2.dilate(blue.astype(np.uint8), E(13)) > 0)
mine = cv2.morphologyEx(mine.astype(np.uint8), cv2.MORPH_OPEN, E(5)) > 0
whole = fillholes(largest(cv2.morphologyEx((whole | mine).astype(np.uint8), cv2.MORPH_CLOSE, E(5))))
whole &= ~(cv2.erode(teal.astype(np.uint8), E(3)) > 0)
nbfull = nbfull | whole
dark = v < 95
def ink(m, n, lim):
    for _ in range(n): m = m | ((cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0) & dark & lim)
    return m
hp = poly([(140, 15), (565, 15), (565, 300), (470, 322), (440, 338), (402, 352), (350, 356), (318, 350), (300, 338), (232, 348), (140, 335)])
skin = (rgb[..., 0] > 0.72) & (rgb[..., 1] > 0.55) & (rgb[..., 2] > 0.45) & (rgb[..., 0] - rgb[..., 2] > 0.12)
hair = (h <= 25) & (s > 40) & (v > 50)
hd = (skin | hair) & hp & whole
hd = cv2.morphologyEx(hd.astype(np.uint8), cv2.MORPH_CLOSE, E(9)) > 0
hd = fillholes(largest(hd))
head = ink(hd, 4, hp & whole) & whole
ham = poly([(75, 362), (345, 358), (382, 370), (382, 404), (345, 417), (262, 442), (255, 472), (215, 516), (182, 522), (182, 560), (167, 640), (152, 700), (114, 794), (26, 794), (26, 540), (68, 505), (93, 470), (73, 440)])
ham |= poly([(498, 328), (503, 374), (560, 374), (585, 398), (662, 402), (662, 248), (598, 243), (560, 300), (520, 318)])
ham = ham & whole & ~head
body = whole & ~head & ~ham
body = largest(body)
# ---- curse ----
cu = ((~teal) & ~nbfull).astype(np.uint8); cu[:, :540] = 0
cu = cv2.morphologyEx(cu, cv2.MORPH_CLOSE, E(5)); cu = largest(cu).astype(np.uint8)
bk = (black & (cu > 0)).astype(np.uint8)
cb = cv2.dilate(cv2.morphologyEx(bk, cv2.MORPH_OPEN, E(41)), E(11)) & cu
n, lab, st, _ = cv2.connectedComponentsWithStats(cb)
b2 = np.zeros_like(cb)
for i in range(1, n):
    if st[i, cv2.CC_STAT_AREA] > 4000: b2[lab == i] = 1
cb = b2; spikes = cu & (1 - cb)
n, lab, st, _ = cv2.connectedComponentsWithStats(spikes)
bl = cv2.dilate(blue.astype(np.uint8), E(5))
for i in range(1, n):
    c = lab == i
    if bl[c].mean() < 0.03 or st[i, cv2.CC_STAT_AREA] < 40: cb[c] = 1; spikes[c] = 0
cb = cb > 0
armL = poly([(850, 415), (955, 425), (985, 500), (975, 560), (905, 650), (862, 740), (850, 830), (850, 1012), (615, 1012), (615, 780), (700, 600), (790, 470)]) & cb
armR = poly([(1575, 560), (1660, 560), (1790, 640), (1850, 800), (1912, 880), (1912, 1078), (1640, 1078), (1650, 900), (1700, 820), (1690, 740), (1600, 690), (1545, 650)]) & cb
cbody = cb & ~armL & ~armR
# the blue rim of the body is not a spike: keep only the needles (what reaches away from the body, plus its own root)
spikes = spikes > 0
band = cv2.dilate(cb.astype(np.uint8), E(17)) > 0
far = spikes & ~band
far = cv2.morphologyEx(far.astype(np.uint8), cv2.MORPH_OPEN, E(3)) > 0
spikes = far | (spikes & (cv2.dilate(far.astype(np.uint8), E(27)) > 0))
for nm, m in (('n_whole', whole), ('head', head), ('ham', ham), ('nbody', body), ('cbody', cbody), ('carml', armL), ('carmr', armR), ('spikes', spikes)):
    cv2.imwrite(D + nm + '.png', m.astype(np.uint8) * 255)
col = {'head': (0, 255, 255), 'ham': (0, 128, 255), 'nbody': (255, 255, 255), 'cbody': (0, 0, 255), 'carml': (0, 255, 0), 'carmr': (255, 0, 255), 'spikes': (255, 255, 0)}
ov = im.copy().astype(np.float32) * 0.45
for nm, c in col.items():
    m = cv2.imread(D + nm + '.png', 0) > 127
    ov[m] = ov[m] + 0.45 * np.array(c)
cv2.imwrite(D + 'parts_overlay.jpg', np.clip(ov, 0, 255).astype(np.uint8)[:, :800])
