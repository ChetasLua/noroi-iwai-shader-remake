# The figure's ink lines are ~1.5 px and antialiased, so k-means shatters them into sub-min_area crumbs.
# Give the line work (and the dark lenses) its own layer: thin dark structures found with a black-hat filter.
import cv2, numpy as np
img = cv2.imread('ref/gen/e2b.png'); fig = cv2.imread('shots/e2/p2/masks/nanami.png', 0) > 127
L = cv2.cvtColor(img, cv2.COLOR_BGR2LAB)[..., 0]
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
bh = cv2.morphologyEx(L, cv2.MORPH_BLACKHAT, E(9))
ink = bh > 24
head = np.zeros_like(fig); head[100:230, 1195:1330] = True
bh2 = cv2.morphologyEx(L, cv2.MORPH_BLACKHAT, E(41))
ink |= head & (bh2 > 60) & (L < 150)                 # goggles: lenses, rims, side shield
ink &= cv2.erode(fig.astype(np.uint8), E(3)) > 0
n, lab, st, _ = cv2.connectedComponentsWithStats(ink.astype(np.uint8), connectivity=8)
keep = np.isin(lab, 1 + np.where(st[1:, cv2.CC_STAT_AREA] >= 6)[0])
cv2.imwrite('shots/e2/p2/masks/ink.png', keep.astype(np.uint8) * 255)
ov = np.full_like(img, 255); ov[keep] = img[keep]
cv2.imwrite('shots/e2/p2/masks/_ink.jpg', np.hstack([ov[40:420, 1150:1600], img[40:420, 1150:1600]]))
print(keep.mean())
