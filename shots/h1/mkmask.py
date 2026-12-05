import cv2, numpy as np
im = cv2.imread('ref/gen/h1.png'); hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
S = hsv[...,1].astype(int); V = hsv[...,2].astype(int)
m = ((S > 45) & (V > 30)) | (V < 70)
roi = np.zeros(m.shape, bool); roi[0:1060, 530:1380] = True
m = (m & roi).astype(np.uint8) * 255
raw = m.copy()
m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((5,5),np.uint8))
m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((9,9),np.uint8))
n, lab, st, _ = cv2.connectedComponentsWithStats(m)
k = 1 + np.argmax(st[1:, cv2.CC_STAT_AREA]); m = (lab == k).astype(np.uint8) * 255
# fill holes except the big arm/torso gap (true background)
inv = 255 - m; n, lab, st, _ = cv2.connectedComponentsWithStats(inv)
for i in range(1, n):
    x,y,w,h,a = st[i]
    if x == 0 or y == 0: continue
    print('hole', x,y,w,h,a)
    if a < 2500 and not (1050 < x < 1200 and 350 < y < 500): m[lab == i] = 255
# give back the thin hair and cloth tips the opening removed (raw pixels close to the body, above the ground contact)
nearb = cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (25,25)))
yy = np.arange(m.shape[0])[:, None]
m[(raw > 0) & (nearb > 0) & (yy < 860)] = 255
m = cv2.dilate(m, np.ones((3,3),np.uint8))
cv2.imwrite('shots/h1/masks/yuji.png', m)
ring = cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (17,17))); ring[m > 0] = 0
cv2.imwrite('shots/h1/masks/pad.png', ring)   # never painted: only widens the background inpaint
ov = im.copy(); ov[m == 0] = ov[m == 0] // 4
cv2.imwrite('shots/h1/masks/yuji_overlay.jpg', ov)
