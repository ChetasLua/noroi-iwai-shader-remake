# a2 masks + rig measurements. Eye bodies (lids, iris, attached drips) per eye; detached splatter dots in one layer.
# Also samples each eye's aperture (upper / lower lid edge) in its own tilted frame and lists the drawn drips.
import cv2, numpy as np, json
im = cv2.imread('ref/gen/a2.png'); H, W = im.shape[:2]
b, g, r = [im[..., i].astype(int) for i in range(3)]
red = ((r > 70) & (r - np.maximum(g, b) > 35)).astype(np.uint8)
ink = (np.maximum(np.maximum(r, g), b) < 14).astype(np.uint8)
E = lambda n: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (n, n))
regs = dict(tl=(0, 0, 960, 660), tr=(960, 0, 1920, 660), bl=(0, 660, 960, 1080), br=(960, 660, 1920, 1080))
cent = dict(tl=(444, 352), tr=(1470, 347), bl=(613, 827), br=(1307, 822))
redd = cv2.dilate(red, E(7))
n, lab, stt, _ = cv2.connectedComponentsWithStats(redd)
bigc = np.isin(lab, [k for k in range(1, n) if stt[k, 4] > 2600]).astype(np.uint8)
inkc = cv2.morphologyEx(ink, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
bodies = {}; ov = im.copy(); rig = {}; K = 13
for nme, (x0, y0, x1, y1) in regs.items():
    body = np.zeros((H, W), np.uint8); body[y0:y1, x0:x1] = bigc[y0:y1, x0:x1]
    n2, lab2 = cv2.connectedComponents((body | inkc).astype(np.uint8))
    keep = np.unique(lab2[body > 0]); m = np.isin(lab2, keep[keep > 0]).astype(np.uint8)
    m = cv2.dilate(cv2.morphologyEx(m, cv2.MORPH_CLOSE, E(15)), E(9))
    q = np.zeros((H, W), np.uint8); q[y0:y1, x0:x1] = m[y0:y1, x0:x1]; bodies[nme] = q
allb = np.clip(sum(bodies.values()), 0, 1).astype(np.uint8)
spl = cv2.dilate(red & (1 - allb), E(9)) & (1 - allb)
cv2.imwrite('shots/a2/masks/spl.png', spl * 255)
def cr(tb, t):
    x = np.clip(t, 0, 1) * (K - 1); i = int(min(np.floor(x), K - 2)); fr = x - i
    p0, p1, p2, p3 = tb[max(i - 1, 0)], tb[i], tb[i + 1], tb[min(i + 2, K - 1)]
    return max(0.5 * (2 * p1 + (-p0 + p2) * fr + (2 * p0 - 5 * p1 + 4 * p2 - p3) * fr * fr + (-p0 + 3 * p1 - 3 * p2 + p3) * fr ** 3), 0)
for nme, q in bodies.items():
    cv2.imwrite(f'shots/a2/masks/{nme}.png', q * 255)
    ys, xs = np.nonzero(q); print(nme, 'bbox', xs.min(), ys.min(), xs.max(), ys.max())
    big = nme in ('tl', 'tr'); cx, cy = cent[nme]
    ir = ((r > 105) & (r - np.maximum(g, b) > 55)).astype(np.uint8) * q
    cv2.ellipse(ir, (cx, cy), (18, 84) if big else (11, 46), 0, 0, 360, 1, -1)
    ir = cv2.morphologyEx(ir, cv2.MORPH_CLOSE, E(7 if big else 5))
    ir = cv2.morphologyEx(ir, cv2.MORPH_OPEN, E(61 if big else 33))
    n3, lab3 = cv2.connectedComponents(ir); ir = (lab3 == lab3[cy, cx + (30 if big else 18)]).astype(np.uint8)
    ys, xs = np.nonzero(ir); pts = np.stack([xs, ys], 1).astype(np.float32)
    mean, vec = cv2.PCACompute(pts, mean=None)[:2]
    ax = vec[0]; ax = ax if ax[0] > 0 else -ax; ang = float(np.arctan2(ax[1], ax[0])); nrm = np.array([-ax[1], ax[0]])
    u = (pts - mean) @ ax; u0, u1 = u.min(), u.max(); C = mean[0] + ax * (u0 + u1) / 2; Lh = (u1 - u0) / 2
    u = (pts - C) @ ax; v = (pts - C) @ nrm
    nn = (u + Lh) / (2 * Lh); bins = np.clip((nn * 60).astype(int), 0, 59)
    mU = 7 if big else 4; mL = 3 if big else 2; nb, hU, hL = [], [], []
    for k in range(60):
        s = bins == k
        if s.sum() < 3: continue
        nb.append((k + 0.5) / 60); hU.append(-v[s].min() + mU); hL.append(v[s].max() + mL)
    nb, hU, hL = map(np.array, (nb, hU, hL))
    def tab(h):
        t = np.interp(np.linspace(0, 1, K), 0.04 + 0.92 * nb, np.convolve(np.pad(h, 2, mode='edge'), np.ones(5) / 5, mode='valid'))
        t[0] = 0; t[-1] = 0; return t
    Lh = Lh / 0.92; tU = tab(hU); tL = tab(hL)
    rig[nme] = dict(C=[round(float(C[0]), 1), round(float(C[1]), 1)], ang=round(ang, 4), Lh=round(float(Lh), 1), hU=[round(float(x), 1) for x in tU], hL=[round(float(x), 1) for x in tL])
    for t in np.linspace(0, 1, 300):
        base = C + ax * (2 * t - 1) * Lh
        for hh, colr in ((-cr(tU, t), (255, 255, 0)), (cr(tL, t), (0, 255, 0))):
            P = base + nrm * hh; cv2.circle(ov, (int(P[0]), int(P[1])), 1, colr, -1)
    rr = red * q
    tall = cv2.morphologyEx(rr, cv2.MORPH_OPEN, np.ones((45, 1), np.uint8)); wide = cv2.morphologyEx(rr, cv2.MORPH_OPEN, np.ones((1, 27), np.uint8))
    dr = tall & (1 - cv2.dilate(wide, E(5)))
    n5, lab5, st5, ce5 = cv2.connectedComponentsWithStats(dr); dl = []
    for k in range(1, n5):
        x, y, w, h, a = st5[k]
        if h < 45 or w > 26 or y < cy + 40: continue
        dl.append([round(float(ce5[k][0]), 1), int(y), int(y + h), int(w)]); cv2.rectangle(ov, (x - 3, y), (x + w + 3, y + h), (255, 200, 0), 1)
    rig[nme]['drips'] = dl
ov[(allb == 0) & (spl == 0)] = ov[(allb == 0) & (spl == 0)] // 2 + np.array([50, 50, 0], np.uint8)
ov[spl > 0] = ov[spl > 0] // 2 + np.array([90, 0, 90], np.uint8)
cv2.imwrite('shots/a2/masks/_overlay.jpg', ov, [cv2.IMWRITE_JPEG_QUALITY, 88])
json.dump(rig, open('shots/a2/masks/rig.json', 'w'), indent=1)
for k, v in rig.items(): print(k, json.dumps(v))
