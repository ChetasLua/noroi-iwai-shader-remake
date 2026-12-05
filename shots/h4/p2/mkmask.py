# Arm masks for h4 p2 from colour (skin is the only G>B area in the fist band) + the GrabCut sleeve / robe.
import cv2, numpy as np
im = cv2.imread('ref/gen/h4b.png'); H, W = im.shape[:2]
B, G, R = [im[..., i].astype(int) for i in range(3)]
gl = cv2.imread('shots/h4/p2/masks/larm.png', 0) > 127
gr = cv2.imread('shots/h4/p2/masks/rarm.png', 0) > 127
skin = ((G - B > 4) & (R > 150)) | (im.max(2) < 85)
band = np.zeros((H, W), bool); band[385:750, 470:1600] = True
skin &= band
skin = cv2.morphologyEx(skin.astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (17, 17)))
skin = cv2.morphologyEx(skin, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (7, 7))) > 0
# seam between the fists: darkest column near x=948 on each row, smoothed
seam = np.full(H, 948.0)
g = cv2.GaussianBlur(cv2.cvtColor(im, cv2.COLOR_BGR2GRAY), (0, 0), 1.2)
for y in range(430, 720):
    seam[y] = 928 + int(np.argmin(g[y, 928:972]))
seam = cv2.GaussianBlur(seam.reshape(-1, 1).astype(np.float32), (1, 0), 4).ravel() if False else np.convolve(np.pad(seam, 6, mode='edge'), np.ones(13) / 13, 'valid')
xx = np.arange(W)[None, :].repeat(H, 0)
leftside = xx < seam[:, None]
def clean(m):
    m = m.astype(np.uint8)
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    m = (lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])).astype(np.uint8)
    inv = 1 - m; ff = np.pad(inv, 1, constant_values=1).copy()
    cv2.floodFill(ff, None, (0, 0), 0)
    return ((m | ff[1:-1, 1:-1]) > 0)
L = clean((gl & (xx < 520)) | (skin & leftside & (xx > 480)))
Rm = clean(((gr & (xx > 1500)) | (skin & ~leftside) | (gr & ~leftside & ~band)) & ~L)
cv2.imwrite('shots/h4/p2/masks/larm.png', L.astype(np.uint8) * 255)
cv2.imwrite('shots/h4/p2/masks/rarm.png', Rm.astype(np.uint8) * 255)
v = im.copy(); v[L] = v[L] // 2 + np.array([0, 0, 120], np.uint8); v[Rm] = v[Rm] // 2 + np.array([0, 120, 0], np.uint8)
cv2.imwrite('shots/h4/p2/masks/view.jpg', v[300:1080, :][::1, ::1][:, :, :] if False else cv2.resize(v, None, fx=0.7, fy=0.7))
print(seam[430:720:30])
