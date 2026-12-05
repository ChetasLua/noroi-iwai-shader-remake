# Key art copy with the figure's thin ink lines reinforced so the tracer keeps them (source art is untouched).
import cv2, numpy as np
im = cv2.imread('ref/gen/h1.png'); m = cv2.imread('shots/h1/masks/yuji.png', 0) > 0
L = cv2.cvtColor(im, cv2.COLOR_BGR2LAB)[..., 0]
k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))
bh = cv2.morphologyEx(L, cv2.MORPH_BLACKHAT, k).astype(np.float32)
er = cv2.erode(im, np.ones((2, 2), np.uint8))                # grow dark by ~half a pixel each side
line = (bh > 28) & m & (L < 105)
near = cv2.dilate(line.astype(np.uint8), np.ones((2, 2), np.uint8)) > 0
out = im.copy(); out[near & m] = er[near & m]
# push true line pixels toward ink black
w = np.clip((bh - 28) / 50.0, 0, 1)[..., None] * (line[..., None])
out = (out * (1 - 0.75 * w) + np.array([30, 22, 24]) * 0.75 * w).astype(np.uint8)
cv2.imwrite('shots/h1/key.png', out)
