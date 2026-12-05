# c1 parts: crowd on the carriageway (4 interleaved groups), trees, the signal, the static plate and what it hides,
# plus the walk-direction field printed as GLSL constants.   python3 shots/c1/make_parts.py
import cv2, numpy as np
D = 'shots/c1/masks/'
img = cv2.imread('ref/gen/c1.png'); H, W = img.shape[:2]
f = img.astype(np.float32)
b, g, r = [img[..., i].astype(int) for i in range(3)]
yy, xx = np.mgrid[0:H, 0:W]
ink = cv2.imread(D + 'ink.png', 0) > 127
lights = cv2.imread(D + 'lights.png', 0) > 127

def poly(pts):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array(pts, np.int32)], 255); return m > 0

# ---- signal: pole, collars, arm, end bracket, housing, lower bracket ----
sig = poly([(1826,690),(1899,690),(1899,762),(1909,766),(1909,796),(1899,800),(1899,920),(1909,924),(1909,975),(1899,978),(1899,1080),
            (1826,1080),(1826,978),(1814,975),(1814,924),(1826,920),(1826,800),(1814,796),(1814,766),(1826,762)])
sig |= poly([(1817,781),(1503,838),(1508,857),(1817,805)])
sig |= poly([(1471,839),(1511,836),(1511,873),(1471,875)])
sig |= poly([(1416,900),(1420,880),(1440,872),(1680,859),(1698,865),(1704,885),(1704,960),(1695,971),(1450,984),(1432,982),(1418,966)])
sig |= poly([(1700,897),(1818,909),(1818,951),(1700,934)])
sig = cv2.dilate(sig.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
# keep only the signal's own dark paint (+ lamp) inside the loose polygons; foliage behind is teal, windows are cream
mx = img.max(2).astype(int)
teal = (g - r >= 18) & (b - g <= 26) & (b < 135) & (g < 125)
lamp = (xx - 1626) ** 2 + (yy - 925.6) ** 2 < 40 ** 2
own = ((mx < 140) & ~((g - r >= 30) & (b - g <= 22))) | lamp
core = cv2.erode(sig.astype(np.uint8), np.ones((9, 9), np.uint8)) > 0
sig = (sig & own) | core
sig = cv2.morphologyEx(sig.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8)) > 0
cv2.imwrite(D + 'signal.png', sig.astype(np.uint8) * 255)

# ---- trees ----
tr = teal & (yy > 585) & ~sig & ~lights
tr = cv2.morphologyEx(tr.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
tr = cv2.morphologyEx(tr, cv2.MORPH_CLOSE, np.ones((7, 7), np.uint8))
n, lab, st, _ = cv2.connectedComponentsWithStats(tr, connectivity=8)
tr = np.isin(lab, [i for i in range(1, n) if st[i, 4] >= 260]) & ~sig
cv2.imwrite(D + 'trees.png', tr.astype(np.uint8) * 255)

# ---- crowd on the carriageway: whatever is not asphalt, stripe paint or a blend of the two ----
R = poly([(425,848),(600,814),(800,808),(880,838),(1160,838),(1300,822),(1470,810),(1560,822),(1415,868),(1412,1000),(1470,1000),
          (1470,1080),(440,1080),(432,975),(425,935)]) & ~sig & ~tr
A = np.array([112.0, 70.0, 58.0]); Wt = np.array([233.0, 219.0, 216.0])        # BGR asphalt, stripe
ab = Wt - A; tt = np.clip(((f - A) @ ab) / (ab @ ab), 0.0, 1.0)
dseg = np.linalg.norm(f - (A + tt[..., None] * ab), axis=2)
ppl = R & (dseg > 24)
ppl = cv2.morphologyEx(ppl.astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (3, 5)))
inv = (1 - ppl).astype(np.uint8)                                                  # fill enclosed holes (white shirts)
n, lab, st, _ = cv2.connectedComponentsWithStats(inv, connectivity=4)
for i in range(1, n):
    if st[i, 4] < 160: ppl[lab == i] = 1
ppl = cv2.morphologyEx(ppl, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
n, lab, st, cen = cv2.connectedComponentsWithStats(ppl, connectivity=8)
rng = np.random.RandomState(7)
# One blob = one walker (or a knot of friends). Each is moved rigidly in the shader, so blobs whose boxes touch must
# sit in different layers: greedy 4-colouring of the box-overlap graph.
blobs = [i for i in range(1, n) if st[i, 4] >= 40]
box = {i: (st[i, 0] - 3, st[i, 1] - 3, st[i, 0] + st[i, 2] + 3, st[i, 1] + st[i, 3] + 3) for i in blobs}
col = {}; clash = 0
for i in sorted(blobs, key=lambda i: -st[i, 4]):
    used = [0, 0, 0, 0]
    for j, c in col.items():
        A_, B_ = box[i], box[j]
        if A_[0] < B_[2] and B_[0] < A_[2] and A_[1] < B_[3] and B_[1] < A_[3]: used[c] += 1
    free = [c for c in range(4) if used[c] == 0]
    if not free: clash += 1; free = [int(np.argmin(used))]
    col[i] = int(free[rng.randint(len(free))])
grp = np.zeros((H, W), np.uint8); cnt = [0, 0, 0, 0]
for i in blobs: grp[lab == i] = col[i] + 1; cnt[col[i]] += 1
print('box clashes', clash)
for k in range(4):                                                   # take the 1 px ink rim the colour test missed
    add = (cv2.dilate((grp == k + 1).astype(np.uint8), np.ones((3, 3), np.uint8)) > 0) & (grp == 0) & R
    grp[add] = k + 1
crowd = grp > 0
for k in range(4): cv2.imwrite(D + 'crowd%d.png' % k, (grp == k + 1).astype(np.uint8) * 255)
print('people blobs per group', cnt, 'crowd px', crowd.mean(), 'trees', tr.mean(), 'signal', sig.mean())

# ---- plate: everything that never moves (holes where the movers were drawn). "back" lies under it around the trees
# and the signal and continues under them (nearest colours), so their sway uncovers paint. The crowd's holes are
# filled in the shader along the stripe direction (the tracer's own fill blurs the zebra paint).
movers = crowd | tr | sig
corner = (xx < 64) & (yy >= 1016)                                    # left to the bg layer so it is not empty
ts = tr | sig
ring = (cv2.dilate(ts.astype(np.uint8), np.ones((25, 25), np.uint8)) > 0) & ~ts & ~ink & ~lights & ~crowd & ~corner
cv2.imwrite(D + 'back.png', ring.astype(np.uint8) * 255)
cv2.imwrite(D + 'back_hidden.png', (ts & ~corner).astype(np.uint8) * 255)
cv2.imwrite(D + 'plate.png', (~(ink | movers | lights | corner)).astype(np.uint8) * 255)

ov = img.copy()
for k, c in enumerate([(0, 0, 255), (0, 255, 0), (255, 0, 0), (0, 255, 255)]): ov[grp == k + 1] = c
ov[tr] = (255, 0, 255); ov[sig] = (255, 255, 0)
cv2.imwrite(D + '_parts_overlay.jpg', cv2.addWeighted(img, 0.35, ov, 0.65, 0)[640:1080])

# ---- walk field: across the stripes (structure tensor of the road paint), pulled toward horizontal ----
gray = cv2.GaussianBlur(cv2.cvtColor(img, cv2.COLOR_BGR2GRAY).astype(np.float32), (0, 0), 1.5)
gx = cv2.Sobel(gray, cv2.CV_32F, 1, 0); gy = cv2.Sobel(gray, cv2.CV_32F, 0, 1)
road = (R & ~crowd).astype(np.float32)
road = cv2.erode(road, np.ones((5, 5), np.uint8))
S = 26
Jxx = cv2.GaussianBlur(gx * gx * road, (0, 0), S); Jyy = cv2.GaussianBlur(gy * gy * road, (0, 0), S); Jxy = cv2.GaussianBlur(gx * gy * road, (0, 0), S)
Rw = cv2.GaussianBlur(R.astype(np.float32), (0, 0), 30)
NX, NY, Y0 = 25, 9, 780.0
rows = []
for j in range(NY):
    for i in range(NX):
        x = min(int(i * 1920 / (NX - 1)), W - 1); y = min(int(Y0 + j * (1080 - Y0) / (NY - 1)), H - 1)
        a, c_, d = Jxx[y, x], Jxy[y, x], Jyy[y, x]
        th = 0.5 * np.arctan2(2 * c_, a - d)                     # dominant gradient direction = across the stripes
        coh = np.hypot(a - d, 2 * c_) / (a + d + 1e-3)
        w = np.array([np.cos(th), np.sin(th)])
        if w[0] < 0: w = -w
        if coh < 0.25 or Rw[y, x] < 0.2: w = np.array([1.0, 0.0])
        rows.append('vec3(%.2f,%.2f,%.2f)' % (w[0], w[1], float(np.clip(Rw[y, x] * 1.3, 0.0, 1.0))))
txt = 'const int FNX = %d; const int FNY = %d; const float FY0 = %.1f;\n' % (NX, NY, Y0)
txt += 'const vec3 FIELD[%d] = vec3[%d](\n' % (NX * NY, NX * NY) + ',\n'.join(', '.join(rows[j * NX:(j + 1) * NX]) for j in range(NY)) + ');\n'
# walkers: box (centre, half size; the layer is packed into the half width) and direction, speed, seed
S2 = 60
Kxx = cv2.GaussianBlur(gx * gx * road, (0, 0), S2); Kyy = cv2.GaussianBlur(gy * gy * road, (0, 0), S2); Kxy = cv2.GaussianBlur(gx * gy * road, (0, 0), S2)
bl, bp = [], []
for i in sorted(blobs, key=lambda i: st[i, 1] + st[i, 3]):          # far first, near last (painted in this order)
    x0, y0, w_, h_ = st[i, 0], st[i, 1], st[i, 2], st[i, 3]
    cx, cy = x0 + w_ / 2.0, y0 + h_ / 2.0
    xi, yi = int(cx), int(min(y0 + h_, H - 1))
    th = 0.5 * np.arctan2(2 * Kxy[yi, xi], Kxx[yi, xi] - Kyy[yi, xi])
    w = np.array([np.cos(th), np.sin(th)])
    if w[0] < 0: w = -w
    w = 0.7 * w + 0.3 * np.array([1.0, 0.0])
    ang = np.arctan2(w[1], w[0]) + rng.uniform(-0.3, 0.3) + (np.pi if rng.rand() < 0.5 else 0.0)
    bl.append('vec4(%.1f,%.1f,%.1f,%.1f)' % (cx, cy, w_ / 2.0 + 1000.0 * col[i], h_ / 2.0))
    bp.append('vec4(%.3f,%.3f,%.2f,%.3f)' % (np.cos(ang), np.sin(ang), rng.uniform(0.75, 1.35), rng.rand()))
N = len(bl)
txt += 'const int NBLOB = %d;\nconst vec4 BLOB[%d] = vec4[%d](\n' % (N, N, N) + ',\n'.join(', '.join(bl[k:k + 6]) for k in range(0, N, 6)) + ');\n'
txt += 'const vec4 BPAR[%d] = vec4[%d](\n' % (N, N) + ',\n'.join(', '.join(bp[k:k + 6]) for k in range(0, N, 6)) + ');\n'
sh = open('shots/c1/shot.glsl').read()
a_, b_ = sh.index('// <gen>'), sh.index('// </gen>')
open('shots/c1/shot.glsl', 'w').write(sh[:a_] + '// <gen>  (written by make_parts.py)\n' + txt + sh[b_:])
