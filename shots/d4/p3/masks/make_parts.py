#!/usr/bin/env python3
"""Cut Yuji (ref/gen/d4b.png) into body / punching arm / head. Run from the project root."""
import cv2, numpy as np, os
D = os.path.dirname(os.path.abspath(__file__))
img = cv2.imread('ref/gen/d4b.png'); H, W = img.shape[:2]
whole = cv2.imread(f'{D}/yuji.png', 0) > 127
def poly(s):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array([[float(v) for v in p.split(',')] for p in s.split()], np.int32)], 1); return m > 0
E_ = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
b, g, r = [img[..., i].astype(int) for i in range(3)]
pink = (r - g > 30) & (g > 120)
dark = img.max(-1) < 90
hairBox = poly('225,225 660,225 665,500 225,500')
hair = cv2.morphologyEx((pink & hairBox).astype(np.uint8), cv2.MORPH_CLOSE, E_(9)) > 0
for _ in range(6): hair |= (cv2.dilate(hair.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0) & dark & hairBox & ~((r > 150) & (g < 90))
hp = poly('235,330 330,240 520,235 650,400 640,470 600,520 572,560 565,610 530,660 500,702 468,702 430,650 395,600 340,560 300,520 285,460 250,420')
head = (whole & hp) | hair
head = cv2.morphologyEx(head.astype(np.uint8), cv2.MORPH_CLOSE, E_(5)) > 0
arm = whole & poly('585,525 700,482 830,488 1045,498 1080,520 1100,530 1180,535 1255,560 1265,640 1245,700 1190,705 1090,670 1040,688 900,642 820,652 700,690 610,700 575,640') & ~head
body = (whole | hair) & ~head & ~arm
for n, m in dict(head=head, arm=arm, body=body).items(): cv2.imwrite(f'{D}/{n}.png', m.astype(np.uint8) * 255); print(n, int(m.sum()))
ov = (img * 0.4).astype(np.uint8)
for m, c in ((head, (80, 200, 255)), (arm, (60, 255, 120)), (body, (255, 120, 60))): ov[m] = (0.5 * ov[m] + 0.5 * np.array(c)).astype(np.uint8)
cv2.imwrite(f'{D}/_parts.jpg', ov[200:1080, 0:1300], [cv2.IMWRITE_JPEG_QUALITY, 88])
