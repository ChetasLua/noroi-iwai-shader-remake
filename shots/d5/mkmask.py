import cv2, numpy as np
im = cv2.imread('ref/gen/d5.png'); H, W = im.shape[:2]
b, g, r = [im[..., i].astype(int) for i in range(3)]
yy, xx = np.mgrid[0:H, 0:W]
RC, BC = (189, 475), (1735, 500)
dR = np.hypot(xx - RC[0], yy - RC[1]); dB = np.hypot(xx - BC[0], yy - BC[1])
cyan = (b > 170) & (g > 110) & (r < 150)
skin = ((r > 185) & (g > 130) & (b > 100) & (g < r - 15)).astype(np.uint8)
skin = cv2.dilate(skin, np.ones((9, 9), np.uint8)) > 0
bg = ((g - r >= 6) & ~cyan)
bg |= (dR < 150) & ~skin
bg |= (yy > 900) & (r > 110) & (g > 90) & (r > b)
bg &= ~(np.hypot(xx - 832, yy - 262) < 16)
bg |= (dB < 150) & ~skin
fig = (~bg).astype(np.uint8)
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
fig = cv2.morphologyEx(fig, cv2.MORPH_OPEN, E(5))
n, lab = cv2.connectedComponents(fig)
fig = (lab == lab[700, 960]).astype(np.uint8)
fig = cv2.morphologyEx(fig, cv2.MORPH_CLOSE, E(5))
cs = cv2.findContours(fig, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0]
fig = cv2.drawContours(np.zeros_like(fig), cs, -1, 1, -1)
fig[((dR < 150) | (dB < 150)) & ~skin] = 0
n, lab = cv2.connectedComponents(fig); fig = (lab == lab[700, 960]).astype(np.uint8)
cv2.imwrite('shots/d5/masks/gojo.png', fig * 255)
for name, d in (('red', dR), ('blue', dB)):
    m = ((d < 112) & (fig == 0)).astype(np.uint8)
    cv2.imwrite('shots/d5/masks/%s.png' % name, m * 255)
ov = im.copy(); ov[fig == 0] = (ov[fig == 0] * 0.3 + np.array([0, 60, 0])).astype(np.uint8)
cv2.imwrite('shots/d5/masks/gojo_overlay.jpg', ov)
print(fig.mean())
