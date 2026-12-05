# Split the figure mask into head (hair, face, neck down to the collar line) and body.
import cv2, numpy as np
a = cv2.imread('ref/gen/e2b.png'); fig = cv2.imread('shots/e2/p2/masks/nanami.png', 0) > 127
m = np.zeros(fig.shape, np.uint8)
cv2.fillPoly(m, [np.array([(1180,20),(1480,20),(1480,255),(1400,266),(1340,277),(1300,286),(1272,294),(1255,290),(1180,290)], np.int32)], 1)
head = (m > 0) & fig; body = fig & ~head
cv2.imwrite('shots/e2/p2/masks/head.png', head.astype(np.uint8) * 255)
cv2.imwrite('shots/e2/p2/masks/body.png', body.astype(np.uint8) * 255)
ov = a.copy(); ov[head] = ov[head] // 2 + np.array((0, 0, 120), np.uint8); ov[~fig] //= 2
cv2.imwrite('shots/e2/p2/masks/_parts.jpg', ov[30:420, 1150:1600])
