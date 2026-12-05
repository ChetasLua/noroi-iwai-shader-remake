# Key-art prep for tracing: the ink lines of the chibis are ~1.5 px and soft, so the tracer's colour classes turn
# them pale. Inside the character masks, push line pixels (black-hat on lightness) down to the local darkest colour.
# Writes shots/g3/src.png (same size as ref/gen/g3.png; the reference itself is untouched).
import cv2, numpy as np
src = cv2.imread('ref/gen/g3.png')
m = (cv2.imread('shots/g3/masks/heap.png', 0) > 127) | (cv2.imread('shots/g3/masks/nanami.png', 0) > 127)
L = cv2.cvtColor(src, cv2.COLOR_BGR2LAB)[..., 0]
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
bh = cv2.morphologyEx(L, cv2.MORPH_BLACKHAT, E(9)).astype(np.float32)
w = np.clip((bh - 14.0) / 26.0, 0, 1)
w = np.maximum(w, 0.55 * cv2.dilate(w, np.ones((2, 2), np.uint8)))
w = cv2.GaussianBlur(w, (0, 0), 0.5) * m
dark = cv2.erode(src, E(5)).astype(np.float32) * 0.82
out = src.astype(np.float32) * (1 - w[..., None]) + dark * w[..., None]
cv2.imwrite('shots/g3/src.png', np.clip(out, 0, 255).astype(np.uint8))
