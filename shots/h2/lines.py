# Shared by the parts' mk.py: reinforce thin ink lines inside a mask so the tracer keeps them; cut a skin/hair sub-mask.
import cv2, numpy as np
def reinforce(im, m):
    L = cv2.cvtColor(im, cv2.COLOR_BGR2LAB)[..., 0]
    bh = cv2.morphologyEx(L, cv2.MORPH_BLACKHAT, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))).astype(np.float32)
    er = cv2.erode(im, cv2.getStructuringElement(cv2.MORPH_CROSS, (3, 3)))
    line = (bh > 26) & m & (L < 125)
    near = cv2.dilate(line.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_CROSS, (3, 3))) > 0
    out = im.copy(); out[near & m] = er[near & m]
    w = np.clip((bh - 26) / 45.0, 0, 1)[..., None] * line[..., None]
    return (out * (1 - 0.8 * w) + np.array([28, 22, 26]) * 0.8 * w).astype(np.uint8)
def skin(im, fig):
    b, g, r = [im[..., i].astype(int) for i in range(3)]
    E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
    s = ((r > 150) & (r - b > 34) & (g > 95) & (fig > 0)).astype(np.uint8)
    s = cv2.morphologyEx(s, cv2.MORPH_OPEN, E(5))
    s = cv2.morphologyEx(s, cv2.MORPH_CLOSE, E(9))
    n, lab, st, _ = cv2.connectedComponentsWithStats(1 - s)
    for i in range(1, n):
        if st[i, 4] < 6000: s[lab == i] = 1
    n, lab, st, _ = cv2.connectedComponentsWithStats(s)
    for i in range(1, n):
        if st[i, 4] < 1500: s[lab == i] = 0
    return cv2.dilate(s, E(9)) & (fig > 0).astype(np.uint8)
