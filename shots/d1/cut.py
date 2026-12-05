#!/usr/bin/env python3
"""d1 part masks. Run from the project root: python3 shots/d1/cut.py"""
import cv2, numpy as np, sys
def poly(shape, pts, sc=1):
    m = np.zeros(shape, np.uint8); cv2.fillPoly(m, [(np.array(pts, np.float32) * sc).astype(np.int32)], 255); return m > 0
def save(p, m): cv2.imwrite(p, m.astype(np.uint8) * 255)
def sheet(img, parts, out, rect, sc):
    cols = [(255,0,255),(0,255,255),(0,255,0),(0,128,255),(255,128,0),(255,255,0),(128,0,255)]
    ov = (img * 0.45).astype(np.uint8)
    for i, m in enumerate(parts): ov[m] = (0.5 * img[m] + 0.5 * np.array(cols[i % 7])).astype(np.uint8)
    x, y, w, h = rect; cv2.imwrite(out, cv2.resize(ov[y:y+h, x:x+w], None, fx=sc, fy=sc), [cv2.IMWRITE_JPEG_QUALITY, 88])

# ---------------- p1: Megumi (2x image) ----------------
d = 'shots/d1/p1/'
img = cv2.imread(d + 'src2x.png'); sh = img.shape[:2]
meg = cv2.imread(d + 'masks/megumi2.png', 0) > 127
head = poly(sh, [(770,30),(1140,30),(1140,168),(1012,170),(990,168),(976,172),(965,181),(937,190),(909,181),(898,172),(884,168),(862,170),(770,168)], 2) & meg
arms = poly(sh, [(850,211),(884,217),(914,238),(914,196),(922,184),(972,184),(976,222),(1040,211),(1090,255),(1108,330),(1099,358),(1050,343),(1000,318),(986,305),(958,308),(920,303),(906,320),(850,346),(800,356),(780,335),(788,298),(801,253)], 2) & meg
tail = poly(sh, [(1006,398),(1060,442),(1180,392),(1225,398),(1300,488),(1300,515),(1190,562),(1125,628),(1040,616),(1002,548)], 2) & meg & ~arms
legs = poly(sh, [(740,540),(1002,546),(1040,616),(1130,640),(1130,1070),(730,1070)], 2) & meg & ~tail
body = meg & ~head & ~arms & ~tail & ~legs
for n, m in (('head', head), ('arms', arms), ('tail', tail), ('legs', legs), ('body', body)): save(d + 'masks/m_%s.png' % n, m)
sheet(img, [head, arms, tail, legs, body], sys.argv[1] + '/cut_p1.jpg', (1440, 40, 1260, 2100), 0.62)

# ---------------- p2: the Divine Dog ----------------
d = 'shots/d1/p2/'
img = cv2.imread('ref/gen/d1b.png'); sh = img.shape[:2]
wolf = cv2.imread(d + 'masks/wolf.png', 0) > 127
M = poly(sh, [(748,300),(1225,300),(1232,560),(1218,640),(1210,700),(1203,800),(1228,850),(1218,1080),(778,1080),(770,840),(775,800),(770,700),(760,640),(742,560)])
yy, xx = np.mgrid[0:sh[0], 0:sh[1]]
low = (yy > 640) | ((xx > 885) & (xx < 1118) & (yy > 545))
den = cv2.bilateralFilter(img, 7, 40, 5); fm = np.zeros((sh[0] + 2, sh[1] + 2), np.uint8)
cv2.floodFill(den, fm, (1000, 470), 0, (24,) * 3, (24,) * 3, 4 | cv2.FLOODFILL_MASK_ONLY | cv2.FLOODFILL_FIXED_RANGE | (255 << 8))
cav = cv2.morphologyEx((fm[1:-1, 1:-1] > 0).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)) > 0
jaw = M & wolf & (low | cav)
hole = M & wolf & cav & ~low
headp = poly(sh, [(600,0),(480,120),(430,300),(560,420),(620,560),(640,700),(700,860),(770,900),(778,1080),(1218,1080),(1228,880),(1290,760),(1330,560),(1400,430),(1440,300),(1440,0)])
head = headp & wolf & ~jaw
rpaw = poly(sh, [(1345,600),(1400,520),(1540,470),(1640,560),(1760,600),(1920,640),(1920,1080),(1370,1080),(1380,880),(1330,700)]) & wolf & ~head & ~jaw
body = wolf & ~head & ~jaw & ~rpaw
for n, m in (('head', head), ('jaw', jaw), ('rpaw', rpaw), ('body', body)): save(d + 'masks/w_%s.png' % n, m)
sheet(img, [head, jaw, rpaw, body, cv2.imread(d + 'masks/lpaw.png', 0) > 127], sys.argv[1] + '/cut_p2.jpg', (0, 0, 1920, 1080), 0.75)
print('cavity', img[470, 1000][::-1] / 255.0, 'fur', img[250, 600][::-1] / 255.0, 'furshade', img[690, 1290][::-1] / 255.0, 'navy', img[60, 100][::-1] / 255.0)
a = cv2.imread('ref/gen/d1a.png')
print('skin', a[160, 925][::-1] / 255.0, 'mouthline', a[174, 937][::-1] / 255.0, 'hair', a[100, 940][::-1] / 255.0, 'coat', a[450, 900][::-1] / 255.0, 'coatHi', a[240, 870][::-1]/255.0)
