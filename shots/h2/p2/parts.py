# p2 part masks: cut masks/yuji.png and masks/sukuna.png (from mk.py) into heads, arms, hands, bodies.
import cv2, numpy as np, sys
D = 'shots/h2/p2/'
im = cv2.imread(D + 'key.png'); H, W = im.shape[:2]
yu = cv2.imread(D + 'masks/yuji.png', 0) > 0; su = cv2.imread(D + 'masks/sukuna.png', 0) > 0
b, g, r = [im[..., i].astype(int) for i in range(3)]
yy, xx = np.mgrid[0:H, 0:W]
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
def poly(pts):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array(pts, np.int32)], 1); return m > 0
def largest(m):
    n, lab, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8))
    return lab == 1 + np.argmax(st[1:, 4])
red = (r > 105) & (g < 80) & (b < 95)
skin = (r > 185) & (g > 135) & (r - b > 45) & (g - b > 15)
yhead = poly([(255,90),(665,90),(668,418),(604,432),(590,462),(562,502),(520,508),(480,494),(440,482),(400,474),(378,452),(350,412),(318,382),(288,335)]) & yu & ~(red & (xx < 420))
yhead = largest(cv2.morphologyEx(yhead.astype(np.uint8), cv2.MORPH_OPEN, E(3)))
yarm = poly([(512,482),(600,446),(900,428),(1060,436),(1065,590),(905,620),(700,664),(540,734),(488,724),(476,668),(498,600),(510,550)]) & yu & ~yhead
yfist = poly([(126,772),(172,728),(260,706),(342,728),(348,884),(240,904),(150,898),(124,872)]) & yu
ybody = yu & ~yhead & ~yarm & ~yfist
sk = skin & su
sarm = sk & (xx > 1060) & (xx < 1330) & (yy > 120) & (yy < 720) & ~((xx > 1290) & (yy > 300))
sarm = largest(cv2.morphologyEx(sarm.astype(np.uint8), cv2.MORPH_CLOSE, E(9)))
sarm = (cv2.dilate(sarm.astype(np.uint8), E(9)) > 0) & su & ~((r > 215) & (r - b < 40))
sarm = largest(sarm)
pc = poly([(1612,560),(1760,552),(1920,620),(1920,900),(1840,880),(1700,850),(1612,800)])
dark = (np.maximum(np.maximum(r, g), b) < 125)
cl = sk & pc
cl = cv2.morphologyEx(cl.astype(np.uint8), cv2.MORPH_CLOSE, E(7)) > 0
nail = dark & pc & (cv2.dilate(cl.astype(np.uint8), E(31)) > 0) & (b > r + 6)
sclaw = largest((cl | (cv2.dilate((cl | nail).astype(np.uint8), E(7)) > 0)) & su & pc & ~((r > 215) & (r - b < 40) & ~nail))
scarf = (b > r + 10) & (np.maximum(r, b) < 130)
shead = poly([(1300,50),(1800,50),(1800,250),(1745,300),(1700,350),(1650,395),(1600,428),(1540,446),(1490,450),(1440,424),(1400,372),(1300,330)]) & su & ~sarm
shead &= ~(cv2.morphologyEx((scarf & (yy > 330)).astype(np.uint8), cv2.MORPH_CLOSE, E(7)) > 0)
shead = largest(cv2.morphologyEx(shead.astype(np.uint8), cv2.MORPH_OPEN, E(3)))
sbody = su & ~shead & ~sarm & ~sclaw
parts = dict(yhead=yhead, yarm=yarm, yfist=yfist, ybody=ybody, shead=shead, sarm=sarm, sclaw=sclaw, sbody=sbody)
cols = dict(yhead=(0,255,255), yarm=(0,255,0), yfist=(255,0,255), ybody=(255,255,255), shead=(0,255,255), sarm=(0,255,0), sclaw=(255,0,255), sbody=(255,128,0))
ov = im.copy()
for n, m in parts.items():
    cv2.imwrite(D + f'masks/{n}.png', m.astype(np.uint8) * 255)
    c = np.array(cols[n]); ov[m] = (ov[m] * 0.55 + c * 0.45).astype(np.uint8)
    print(n, int(m.sum()))
ov[~(yu | su)] = ov[~(yu | su)] // 3
for x in range(0, W, 100): cv2.line(ov, (x, 0), (x, H), (255, 255, 0), 1); cv2.putText(ov, str(x), (x + 3, 14), 0, 0.5, (255, 255, 0), 1)
for y in range(0, H, 100): cv2.line(ov, (0, y), (W, y), (255, 255, 0), 1); cv2.putText(ov, str(y), (3, y + 14), 0, 0.5, (255, 255, 0), 1)
if len(sys.argv) > 1: cv2.imwrite(sys.argv[1], ov)
