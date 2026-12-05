# p1 part masks: head (hair, face, neck), torso (jacket and collar), rib (loose bands), head-only face and ink overlays
import cv2, numpy as np
M = 'shots/e1/p1/masks/'
a = cv2.imread('ref/gen/e1a.png'); g = cv2.cvtColor(a, cv2.COLOR_BGR2GRAY)
fig = cv2.imread(M + 'gojo.png', 0)
yy, xx = np.mgrid[0:1080, 0:1920]
dark = ((g < 112) & (fig > 0) & (yy > 690)).astype(np.uint8) * 255
dark = cv2.morphologyEx(dark, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8))
n, cc, st, _ = cv2.connectedComponentsWithStats(dark, 8)
torso = np.zeros_like(dark)
for i in range(1, n):
    if st[i, cv2.CC_STAT_AREA] > 1500: torso[cc == i] = 255
torso = cv2.dilate(torso, np.ones((9, 9), np.uint8))
torso = cv2.morphologyEx(torso, cv2.MORPH_CLOSE, np.ones((7, 7), np.uint8))
torso[fig == 0] = 0
rest = fig.copy(); rest[torso > 0] = 0
er = cv2.erode(rest, np.ones((5, 5), np.uint8))
n, cc, st, _ = cv2.connectedComponentsWithStats(er, 8)
hid = cc[450, 960]
head = cv2.dilate((cc == hid).astype(np.uint8) * 255, np.ones((7, 7), np.uint8)); head[rest == 0] = 0
rib = rest.copy(); rib[head > 0] = 0
rib = cv2.morphologyEx(rib, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
# whatever is left of the figure goes to the nearest of torso / rib so no pixel is lost
left = fig.copy(); left[(torso > 0) | (head > 0) | (rib > 0)] = 0
torso[(left > 0) & (yy > 700)] = 255; head[(left > 0) & (yy <= 700)] = 255
for nm, m in (('head', head), ('torso', torso), ('rib', rib)):
    cv2.imwrite(M + nm + '.png', m); print(nm, int((m > 0).sum()))
face = cv2.imread(M + 'face.png', 0); ink = cv2.imread(M + 'ink.png', 0)
face[head == 0] = 0; ink[cv2.erode(head, np.ones((7, 7), np.uint8)) == 0] = 0
cv2.imwrite(M + 'face_h.png', face); cv2.imwrite(M + 'ink_h.png', ink)
ov = a.copy()
ov[head > 0] = (0.5 * ov[head > 0] + 0.5 * np.array([0, 200, 0])).astype(np.uint8)
ov[torso > 0] = (0.5 * ov[torso > 0] + 0.5 * np.array([0, 0, 230])).astype(np.uint8)
ov[rib > 0] = (0.5 * ov[rib > 0] + 0.5 * np.array([230, 160, 0])).astype(np.uint8)
cv2.imwrite('/tmp/parts_overlay.jpg', cv2.resize(ov, (1280, 720)))
