# p2 key (impact star painted out; the shader draws its own) + masks from colour flood. Source art untouched.
import cv2, numpy as np
im = cv2.imread('ref/gen/h2b.png'); H, W = im.shape[:2]
b, g, r = [im[..., i].astype(int) for i in range(3)]
# --- paint out the star
star = np.zeros((H, W), np.uint8)
box = np.zeros((H, W), bool); box[240:720, 850:1200] = True
star[(im.min(2) > 236) & box] = 1
n, lab, st, _ = cv2.connectedComponentsWithStats(star)
star = (lab == 1 + np.argmax(st[1:, 4])).astype(np.uint8)
star = cv2.dilate(star, np.ones((7, 7), np.uint8))
edge = np.array([(1081, 296), (1055, 447), (1036, 570), (997, 632), (978, 800), (962, 960), (962, 1080)], np.float32)
yy, xx = np.mgrid[0:H, 0:W]
ex = np.interp(yy[:, 0], edge[:, 1], edge[:, 0])[:, None]
right = (xx >= ex) & ~((xx > 1138) & (yy < 420))
key = im.copy()
a = cv2.inpaint(im, ((star > 0) | (~right & box)).astype(np.uint8) * 255, 4, cv2.INPAINT_TELEA)
bgc = ((r > 185) & (g > 70) & (b < 100)) | ((np.maximum(np.maximum(r, g), b) < 110) & (r >= b - 4))
bgc = cv2.erode(bgc.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
c = cv2.inpaint(im, ((star > 0) | (box & ~bgc)).astype(np.uint8) * 255, 4, cv2.INPAINT_TELEA)
s = star > 0
key[s & right] = a[s & right]; key[s & ~right] = c[s & ~right]
ys = np.arange(300, 640)
pts = np.stack([np.interp(ys, edge[:, 1], edge[:, 0]), ys], 1).astype(np.int32)
inkm = np.zeros((H, W), np.uint8); cv2.polylines(inkm, [pts], False, 255, 4, cv2.LINE_AA)
inkm = (inkm.astype(np.float32) / 255 * cv2.dilate(star, np.ones((5, 5), np.uint8)))[..., None]
key = (key * (1 - inkm) + np.array([24, 20, 26]) * inkm).astype(np.uint8)
cv2.imwrite('shots/h2/p2/key.png', key)
# --- masks
im = key; b, g, r = [im[..., i].astype(int) for i in range(3)]
fire = (r > 185) & (g > 70) & (b < 100) & (r - b > 120)
zone = (yy < 290) | ((xx > 850) & (xx < 1090) & (yy < 480))
dark = (np.maximum(np.maximum(r, g), b) < 110) & (r >= b - 4) & zone
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
pas = (fire | dark).astype(np.uint8)
core = cv2.erode(pas, E(11))
n, lab, st, _ = cv2.connectedComponentsWithStats(core)
keep = np.zeros_like(core)
for i in range(1, n):
    if st[i, 4] > 80: keep[lab == i] = 1
bgm = cv2.dilate(keep, E(13)) & pas
fig = (1 - bgm).astype(np.uint8)
fig = cv2.morphologyEx(fig, cv2.MORPH_OPEN, E(5))
n, lab, st, _ = cv2.connectedComponentsWithStats(fig)
fig = (lab == 1 + np.argmax(st[1:, 4])).astype(np.uint8)
# fill small holes
inv = 1 - fig
n, lab, st, _ = cv2.connectedComponentsWithStats(inv)
for i in range(1, n):
    if st[i, 4] < 2500: fig[lab == i] = 1
ex2 = np.where(yy >= 296, ex, 1040.0)
fig[s & ~right] = 0; fig[s & right] = 1
left = xx < ex2
for name, m in (('yuji', fig & left), ('sukuna', fig & ~left)):
    m = m.astype(np.uint8)
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    m = (lab == 1 + np.argmax(st[1:, 4])).astype(np.uint8)
    cv2.imwrite(f'shots/h2/p2/masks/{name}.png', m * 255)
import sys; sys.path.insert(0, 'shots/h2'); from lines import reinforce, skin
yu = cv2.imread('shots/h2/p2/masks/yuji.png', 0) > 0; su = cv2.imread('shots/h2/p2/masks/sukuna.png', 0) > 0
cv2.imwrite('shots/h2/p2/masks/yskin.png', skin(key, yu.astype(np.uint8)) * 255)
cv2.imwrite('shots/h2/p2/masks/sskin.png', skin(key, su.astype(np.uint8)) * 255)
cv2.imwrite('shots/h2/p2/key.png', reinforce(key, yu | su))
