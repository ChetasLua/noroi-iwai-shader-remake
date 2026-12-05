# p1 mask: Yuji = everything the fire/ground flood cannot reach. Source art untouched.
import cv2, numpy as np
im = cv2.imread('ref/gen/h2a.png'); H, W = im.shape[:2]
b, g, r = [im[..., i].astype(int) for i in range(3)]
yy, xx = np.mgrid[0:H, 0:W]
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
fire = (r > 150) & (b < 90) & (r - b > 110) & ((g > 70) | ((g < 32) & (b < 34)))     # orange/yellow, or the deep red (not shoe red)
white = im.min(2) > 225
ground = (yy > 905) & ~((r > 120) & (r - g > 60))
boxm = (xx > 1255) & (xx < 1495) & (yy > 880) & (yy < 1014)
red = ((r > 110) & (g < 65) & boxm).astype(np.uint8)
shoe = (cv2.dilate(red, E(11)) > 0) | (boxm & (im.max(2) < 70) & (xx < 1335) & (yy < 940))
pas = ((fire | white | ground) & ~shoe).astype(np.uint8)
core = cv2.erode(pas, E(9))
n, lab, st, _ = cv2.connectedComponentsWithStats(core)
keep = np.zeros_like(core)
for i in range(1, n):
    if st[i, 4] > 60: keep[lab == i] = 1
bgm = cv2.dilate(keep, E(11)) & pas
fig = cv2.morphologyEx((1 - bgm).astype(np.uint8), cv2.MORPH_OPEN, E(7))
n, lab, st, _ = cv2.connectedComponentsWithStats(fig)
fig = (lab == lab[500, 1000]).astype(np.uint8)
inv = 1 - fig
n, lab, st, _ = cv2.connectedComponentsWithStats(inv)
for i in range(1, n):
    if st[i, 4] < 4000: fig[lab == i] = 1
cv2.imwrite('shots/h2/p1/masks/yuji.png', fig * 255)
ov = im.copy(); ov[fig == 0] = ov[fig == 0] // 4
cv2.imwrite('/tmp/ov1.jpg', ov)
print(im[700,330], im[100,300], im[960,1380], im[280,1150])
# --- key: top half = the art, bottom half = the same art with Yuji replaced by mirrored fire (clean scrolling plate)
m = cv2.dilate(fig, E(9)) > 0
plate = im.copy()
for y in range(H):
    row = m[y]
    if not row.any(): continue
    d = np.diff(np.concatenate([[0], row.astype(np.int8), [0]]))
    for a, b_ in zip(np.where(d == 1)[0], np.where(d == -1)[0]):          # run [a, b_)
        xs = np.arange(a, b_)
        mid = (a + b_) // 2 if (a > 0 and b_ < W) else (b_ if a == 0 else a)
        srcx = np.where(xs < mid, 2 * a - 1 - xs, 2 * b_ - xs)
        srcx = np.clip(srcx, 0, W - 1)
        bad = row[srcx]
        alt = np.clip(np.where(xs < mid, 2 * b_ - xs, 2 * a - 1 - xs), 0, W - 1)
        srcx = np.where(bad, alt, srcx)
        plate[y, xs] = im[y, srcx]
plate = np.where(m[..., None], cv2.medianBlur(plate, 5), plate)
import sys; sys.path.insert(0, 'shots/h2'); from lines import reinforce, skin
sk = skin(im, fig)
cv2.imwrite('shots/h2/p1/key.png', np.vstack([reinforce(im, fig > 0), plate]))
cv2.imwrite('shots/h2/p1/masks/skin.png', np.vstack([sk, np.zeros_like(sk)]) * 255)
cv2.imwrite('shots/h2/p1/masks/yuji.png', np.vstack([fig, np.zeros_like(fig)]) * 255)
cv2.imwrite('/tmp/plate.jpg', plate)
