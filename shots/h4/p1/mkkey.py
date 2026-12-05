# h4 p1: patch small mask holes, write skin sub-masks, and a key copy with thin ink lines reinforced so the tracer
# keeps them (ref art untouched; same recipe as shots/h1/mkkey.py).
import cv2, numpy as np
im = cv2.imread('ref/gen/h4a.png')
el = lambda n: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (n, n))
ms = {}
for name, discs, poly, rect in (
    ('yuji', [(222, 302, 18), (297, 222, 6), (287, 307, 6)], [(270,130),(670,130),(670,570),(520,570),(400,480),(330,380),(270,330)], (20,180,265,350)),
    ('sukuna', [(1265, 303, 13)], [(1220,120),(1660,120),(1660,330),(1570,420),(1500,530),(1420,590),(1220,590)], (1665,185,1905,355))):
    m = cv2.imread(f'shots/h4/p1/masks/{name}.png', 0)
    for x, y, r in discs: cv2.circle(m, (x, y), r, 255, -1)
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, el(9))
    cv2.imwrite(f'shots/h4/p1/masks/{name}.png', m)
    z = np.zeros_like(m); cv2.fillPoly(z, [np.array(poly, np.int32)], 255); cv2.rectangle(z, rect[:2], rect[2:], 255, -1)
    cv2.imwrite(f'shots/h4/p1/masks/{name}_skin.png', cv2.bitwise_and(m, z))
    ms[name] = m > 0
m = ms['yuji'] | ms['sukuna']
L = cv2.cvtColor(im, cv2.COLOR_BGR2LAB)[..., 0]
bh = cv2.morphologyEx(L, cv2.MORPH_BLACKHAT, el(9)).astype(np.float32)
er = cv2.erode(im, np.ones((2, 2), np.uint8))
line = (bh > 24) & m & (L < 125)
near = cv2.dilate(line.astype(np.uint8), np.ones((2, 2), np.uint8)) > 0
out = im.copy(); out[near & m] = er[near & m]
w = np.clip((bh - 24) / 45.0, 0, 1)[..., None] * (line[..., None])
out = (out * (1 - 0.8 * w) + np.array([30, 22, 24]) * 0.8 * w).astype(np.uint8)
cv2.imwrite('shots/h4/p1/key.png', out)
cv2.imwrite('shots/h4/p1/masks/view.jpg', np.hstack([out[150:600, 250:700], out[150:600, 1220:1670]]))
