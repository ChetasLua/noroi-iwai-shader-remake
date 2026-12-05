# d3 p1 prep: cuts Todo into rig parts and builds a 4-tile canvas (1920 x 4320) for the tracer:
#   tile 0 (y 0)     background plate: figure and sparkles removed, rows extended behind him
#   tile 1 (y 1080)  head, forearm+hand L, forearm+hand R   (original pixels)
#   tile 2 (y 2160)  torso, continued under arms / hands / chin with its own nearest colours
#   tile 3 (y 3240)  upper arm L, upper arm R, continued under the forearms
# run: python3 shots/d3/p1/prep.py
import cv2, numpy as np
from scipy import ndimage
D = 'shots/d3/p1/'
im = cv2.imread('ref/gen/d3a.png'); H, W = im.shape[:2]
body = cv2.imread(D + 'masks/body0.png', 0) > 127
hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
yy, xx = np.mgrid[0:H, 0:W]

# ---------- background plate (as before: sparkles out, rows run on behind the figure) ----------
yel = (hsv[..., 0] > 22) & (hsv[..., 0] < 36) & (hsv[..., 1] > 60) & (hsv[..., 2] > 200) & ~body
yel = cv2.morphologyEx(yel.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
n, lab, st, cen = cv2.connectedComponentsWithStats(yel)
keep = np.zeros_like(yel)
for i in range(1, n):
    x, y, w, h, a = st[i]
    if a > 250 and h > 30: keep[lab == i] = 1
def rowfill(img, mask):
    out = img.astype(np.float32).copy()
    for y in range(H):
        m = mask[y]
        if not m.any(): continue
        d = np.diff(np.concatenate([[0], m.astype(np.int8), [0]]))
        for a, b in zip(np.where(d == 1)[0], np.where(d == -1)[0]):
            l = out[y, max(a - 4, 0):a].mean(0) if a > 0 else None
            r = out[y, b:b + 4].mean(0) if b < W else None
            if l is None: l = r
            if r is None: r = l
            t = np.linspace(0, 1, b - a)[:, None]
            out[y, a:b] = l * (1 - t) + r * t
    return np.clip(out, 0, 255).astype(np.uint8)
yl = ((hsv[..., 0] > 18) & (hsv[..., 0] < 40) & (hsv[..., 1] > 35) & (hsv[..., 2] > 170) & (cv2.dilate(keep, np.ones((41, 41), np.uint8)) > 0)).astype(np.uint8)
plate = rowfill(im, (cv2.dilate(yl, np.ones((11, 11), np.uint8)) > 0) & ~body)
bm = cv2.dilate(body.astype(np.uint8), np.ones((9, 9), np.uint8)) > 0
plate = rowfill(plate, bm)
blur = cv2.GaussianBlur(plate, (0, 0), 2.0); plate[bm] = blur[bm]

# ---------- parts ----------
def poly(P, grow=0):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array(P, np.int32)], 1)
    if grow: m = cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (grow, grow)))
    return (m > 0) & body
FL = [(812,374),(798,378),(770,436),(747,469),(737,492),(732,527),(721,553),(722,577),(725,593),(719,627),(714,650),(714,661),(690,671),
      (660,685),(620,696),(585,685),(525,665),(450,675),(400,705),(340,730),(340,925),(648,925),(648,900),(655,868),(672,846),(700,815),(750,763),(800,736),(820,711),(849,674),
      (857,650),(859,603),(855,577),(856,551),(866,527),(866,492),(858,480),(848,478),(838,484),(827,512),(820,520),(817,493),(825,450),(829,420),(825,393),(818,378)]
FR = [(1118,374),(1105,380),(1096,410),(1098,443),(1101,487),(1100,512),(1094,492),(1085,480),(1076,478),(1066,483),(1059,493),(1060,520),(1066,553),(1065,577),(1058,600),(1057,643),(1065,671),
      (1075,694),(1085,707),(1120,752),(1170,802),(1196,828),(1235,868),(1262,895),(1262,925),(1580,925),(1580,740),(1500,712),(1470,688),(1420,668),(1350,680),(1330,689),(1285,702),(1230,679),(1192,662),
      (1190,627),(1189,600),(1192,577),(1194,550),(1182,520),(1179,483),(1162,449),(1149,419),(1132,381)]
UL = [(340,360),(672,392),(712,436),(690,462),(645,492),(608,522),(630,542),(664,580),(682,640),(676,696),(640,720),(340,780)]
UR = [(1580,360),(1245,392),(1205,436),(1215,455),(1270,500),(1300,535),(1272,548),(1240,580),(1228,625),(1234,680),(1262,700),(1580,780)]
HD = [(800,0),(1120,0),(1120,283),(1062,288),(1057,305),(1032,345),(988,374),(934,374),(898,356),(870,330),(859,300),(856,288),(800,283)]
fl, fr = poly(FL, 5), poly(FR, 5)
ul, ur = poly(UL) & ~fl, poly(UR) & ~fr
hd = poly(HD)
torso = body & ~(fl | fr | ul | ur | hd)
# keep the biggest piece of each, hand stray specks to the torso
def biggest(m):
    n, lab, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8))
    return lab == (1 + np.argmax(st[1:, cv2.CC_STAT_AREA]))
for nm in ('fl', 'fr', 'ul', 'ur', 'hd'):
    m = locals()[nm]; b = biggest(m); torso |= m & ~b; locals()[nm][:] = b
torso = cv2.morphologyEx(torso.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)) > 0
torso &= body & ~(fl | fr | ul | ur | hd)

def extend(own, into, px, avoid):
    """own area + `px` pixels into `into`, filled with own's nearest colours (ink edges of the covering part kept out)."""
    k = 2 * px + 1
    hid = into & (cv2.dilate(own.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))) > 0) & ~own
    near = cv2.dilate(avoid.astype(np.uint8), np.ones((9, 9), np.uint8)) > 0
    valid = (cv2.erode(own.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0) & ~near
    idx = ndimage.distance_transform_edt(~valid, return_distances=False, return_indices=True)
    fill = cv2.medianBlur(np.ascontiguousarray(im[idx[0], idx[1]]), 11)
    img = im.copy(); z = hid | (own & near & ~valid); img[z] = fill[z]
    return own | hid, img

arms = fl | fr | ul | ur
# torso: under the hands and wrists where they cross the chest, but only as far out as his real flank (a line from
# the armpit to the belt each side): beyond it there is air, so a lifted forearm shows the river, not a slab.
flankL = np.where(yy < 650, 600, 650 + (yy - 650) * 0.23)
flankR = np.where(yy < 650, 1320, 1262 - (yy - 650) * 0.32)
inflank = (xx > flankL) & (xx < flankR)
tm1, timg = extend(torso, (fl | fr) & inflank, 400, arms | hd)
tm2, _ = extend(torso, (ul | ur) & ((yy < 650) | inflank), 70, arms | hd)
tm3, _ = extend(torso, hd, 46, arms | hd)
tmask = tm1 | tm2 | tm3
tmask = biggest(cv2.morphologyEx(tmask.astype(np.uint8), cv2.MORPH_OPEN, np.ones((5, 5), np.uint8)) > 0) | torso
_, timg = extend(torso, tmask & ~torso, 400, arms | hd)
# the painted-over chest: drop ink smears, keep flat skin and shadow
hole = tmask & ~torso
g0 = cv2.cvtColor(im, cv2.COLOR_BGR2GRAY); gt = cv2.cvtColor(timg, cv2.COLOR_BGR2GRAY)
shadow = np.median(im[body & (g0 > 105) & (g0 < 150) & (yy > 400) & (yy < 900)], 0)
skin = np.median(im[body & (g0 > 170) & (yy > 400) & (yy < 900)], 0)
timg[hole & (gt < 118)] = shadow
# the flank under the forearms: lit skin with a band of shade along its outer edge
fz = hole & (fl | fr) & (yy > 662)
edge = np.minimum(xx - flankL, flankR - xx)
timg[fz] = skin
timg[fz & (edge < 30 + 12 * np.sin(yy * 0.05))] = shadow
um_l, uimg_l = extend(ul, fl, 80, fl | fr | hd)
um_r, uimg_r = extend(ur, fr, 80, fl | fr | hd)
uimg = uimg_l.copy(); uimg[um_r] = uimg_r[um_r]

# stray ink of the covering parts left along the cut edges: flatten to shadow skin
def clean(img, mask, cover):
    g = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    nearc = cv2.dilate(cover.astype(np.uint8), np.ones((21, 21), np.uint8)) > 0
    z = mask & nearc & (g < 114)
    z = cv2.dilate(z.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    img[z & mask] = shadow
    return img
timg = clean(timg, tmask, arms | hd)
uimg = clean(uimg, um_l | um_r, fl | fr)
grey = np.full_like(im, 128)
def tile(mask, img): return np.where(mask[..., None], img, grey)
canvas = np.vstack([plate, tile(hd | fl | fr, im), tile(tmask, timg), tile(um_l | um_r, uimg)])
canvas = cv2.pyrMeanShiftFiltering(canvas, 5, 11, maxLevel=0)       # flatten paper texture, keep edges
cv2.imwrite(D + 'canvas.png', canvas)
Z = np.zeros((H, W), np.uint8)
def put(name, m, t):
    stack = [Z, Z, Z, Z]; stack[t] = m.astype(np.uint8) * 255
    cv2.imwrite(D + 'masks/%s.png' % name, np.vstack(stack))
put('head', hd, 1); put('farml', fl, 1); put('farmr', fr, 1); put('torso', tmask, 2); put('uarml', um_l, 3); put('uarmr', um_r, 3)
ov = im.copy()
for m, c in ((fl, (0, 0, 200)), (fr, (200, 0, 0)), (ul, (0, 200, 0)), (ur, (0, 200, 200)), (hd, (200, 0, 200))):
    ov[m] = (ov[m] * 0.55 + np.array(c) * 0.45).astype(np.uint8)
cv2.imwrite('shots/d3/tmp/parts_ov.jpg', ov[0:940, 320:1600])
cv2.imwrite('shots/d3/tmp/canvas.jpg', cv2.resize(canvas, None, fx=0.5, fy=0.5))
