# Adds the flakes baked into the sky of the key art to the pad mask, so the background inpaint removes them
# (they traced as hollow outlines). The shader draws all the ash itself. Run after mkmask.py.
import cv2, numpy as np
im = cv2.imread('shots/h1/key.png')
m = cv2.imread('shots/h1/masks/yuji.png', 0)
ring = cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (17, 17))); ring[m > 0] = 0
white = (im.min(axis=2) >= 249).astype(np.uint8)
n, lab, st, _ = cv2.connectedComponentsWithStats(white)
fl = np.zeros(m.shape, np.uint8)
for i in range(1, n):
    x, y, w, h, a = st[i]
    if 12 <= a <= 2600 and max(w, h) <= 90 and y + h < 600:
        fl[lab == i] = 255
fl = cv2.dilate(fl, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (13, 13)))
near = cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (31, 31)))
fl[near > 0] = 0
ring[fl > 0] = 255
cv2.imwrite('shots/h1/masks/pad.png', ring)
ov = im.copy(); ov[fl > 0] = (0, 0, 255)
cv2.imwrite('shots/h1/masks/flakes_overlay.jpg', cv2.resize(ov, None, fx=0.5, fy=0.5))
