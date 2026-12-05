import cv2, numpy as np
a = cv2.imread('ref/gen/e1a.png'); lab = cv2.cvtColor(a, cv2.COLOR_BGR2LAB).astype(np.float32)
bgc = np.median(lab[20:200, 20:300].reshape(-1,3), axis=0); print('bg lab', bgc, a[100,100])
d = np.linalg.norm(lab - bgc, axis=2)
bg = (d < 9).astype(np.uint8)
# background = bg-coloured pixels connected to the border regions
n, cc, st, _ = cv2.connectedComponentsWithStats(bg, 8)
keep = np.zeros_like(bg)
for i in range(1, n):
    if st[i, cv2.CC_STAT_AREA] > 3000: keep[cc == i] = 1
fig = (1 - keep) * 255
fig = cv2.morphologyEx(fig.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3,3), np.uint8))
cv2.imwrite('shots/e1/p1/masks/gojo.png', fig)
ov = a.copy(); ov[fig == 0] = ov[fig == 0] // 3
cv2.imwrite('shots/e1/p1/masks/gojo_overlay.jpg', cv2.resize(ov, (960, 540)))

b = cv2.imread('ref/gen/e1b.png')
m = np.zeros(b.shape[:2], np.uint8); rect = (815, 730, 300, 300)
bgd = np.zeros((1,65), np.float64); fgd = np.zeros((1,65), np.float64)
cv2.grabCut(b, m, rect, bgd, fgd, 6, cv2.GC_INIT_WITH_RECT)
cube = np.where((m == 1) | (m == 3), 255, 0).astype(np.uint8)
hsv = cv2.cvtColor(b, cv2.COLOR_BGR2HSV)
print('cube px', b[900, 900], hsv[900, 900], 'floor', b[900, 760], hsv[900, 760], 'shadow', b[965, 1115], hsv[965,1115])
cv2.imwrite('shots/e1/p2/masks/cube_gc.png', cube)
crop = b[700:1050, 780:1180].copy(); cm = cube[700:1050, 780:1180]
crop[cm == 0] = crop[cm == 0] // 3
cv2.imwrite('shots/e1/p2/masks/cube_overlay.jpg', cv2.resize(crop, None, fx=2, fy=2))
# shadow of the cube: dark floor pixels next to it
V = hsv[:, :, 2]
sh = np.zeros_like(cube); roi = np.zeros_like(cube); roi[925:1008, 828:1170] = 1
sh[(V < 45) & (roi == 1) & (cv2.dilate(cube, np.ones((5,5), np.uint8)) == 0)] = 255
sh = cv2.morphologyEx(sh, cv2.MORPH_OPEN, np.ones((3,3), np.uint8))
sh = cv2.dilate(sh, np.ones((7,7), np.uint8))
cube = cv2.morphologyEx(cube, cv2.MORPH_CLOSE, np.ones((5,5), np.uint8))
xx = np.arange(cube.shape[1])[None, :].repeat(cube.shape[0], 0)
cube[(V < 45) & (xx > 1086)] = 0                      # the cast shadow is not the cube
cube = cv2.morphologyEx(cube, cv2.MORPH_OPEN, np.ones((5,5), np.uint8))
n2, cc2, st2, _ = cv2.connectedComponentsWithStats(cube, 8)
cube = np.where(cc2 == 1 + int(np.argmax(st2[1:, cv2.CC_STAT_AREA])), 255, 0).astype(np.uint8)
sh = np.zeros_like(cube)
sh[(V < 45) & (roi == 1) & (cube == 0) & (xx > 1060)] = 255
sh = cv2.dilate(cv2.morphologyEx(sh, cv2.MORPH_OPEN, np.ones((3,3), np.uint8)), np.ones((7,7), np.uint8))
sh[cube > 0] = 0
cv2.imwrite('shots/e1/p2/masks/cube.png', cube); cv2.imwrite('shots/e1/p2/masks/shadow.png', sh)
ys, xs = np.nonzero(cube); print('cube bbox', xs.min(), xs.max(), ys.min(), ys.max())
ys, xs = np.nonzero(sh); print('shadow bbox', xs.min(), xs.max(), ys.min(), ys.max(), len(xs))
# p1 extra layers: face (skin + eyes) and ink (thin dark lines) so they keep their own classes
g = cv2.cvtColor(a, cv2.COLOR_BGR2GRAY)
L, A, B = lab[:, :, 0], lab[:, :, 1], lab[:, :, 2]
skin = ((A > 136) & (B > 134) & (L > 110)).astype(np.uint8) * 255
skin[:, :520] = 0; skin[:, 1400:] = 0; skin[860:, :] = 0
skin = cv2.morphologyEx(skin, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
face = skin.copy()
cv2.ellipse(face, (800, 440), (120, 62), 0, 0, 360, 255, -1)
cv2.ellipse(face, (1130, 425), (120, 62), 0, 0, 360, 255, -1)
face[fig == 0] = 0
cv2.imwrite('shots/e1/p1/masks/face.png', face)
dark = (g < 172).astype(np.uint8) * 255
fat = cv2.morphologyEx(dark, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8))
fat = cv2.dilate(fat, np.ones((5, 5), np.uint8))
ink = dark.copy(); ink[fat > 0] = 0; ink[fig == 0] = 0
cv2.imwrite('shots/e1/p1/masks/ink.png', ink)
print('face px', int((face > 0).sum()), 'ink px', int((ink > 0).sum()))
cv2.imwrite('shots/e1/p1/masks/chk.jpg', np.hstack([face[150:800, 500:1450], ink[150:800, 500:1450]]))
# p2 ink lines of the room (tile joints, beams): thin dark lines the colour classes drop
gb = cv2.cvtColor(b, cv2.COLOR_BGR2GRAY)
bh = cv2.morphologyEx(gb, cv2.MORPH_BLACKHAT, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9)))
ln = ((bh > 16) & (gb < 150)).astype(np.uint8) * 255
ln[cv2.dilate(cv2.max(cube, sh), np.ones((25, 25), np.uint8)) > 0] = 0
cv2.imwrite('shots/e1/p2/masks/lines.png', ln); print('lines px', int((ln > 0).sum()))
