# Cuts the whole-figure mask (mkmask.py) into head / body / left arm / right arm, and widens the orb masks so the
# background fill also removes their glow halo. Run after mkmask.py.
import cv2, numpy as np, sys
D = 'shots/d5/masks/'
im = cv2.imread('ref/gen/d5.png'); H, W = im.shape[:2]
fig = cv2.imread(D + 'gojo.png', 0) > 0
def poly(pts):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array(pts, np.int32)], 1); return m > 0
head = fig & poly([(700,0),(1250,0),(1250,396),(1052,396),(1049,425),(1000,421),(962,420),(920,422),(888,426),(884,396),(700,396)])
arml = fig & poly([(0,430),(705,430),(712,545),(738,640),(750,740),(740,845),(722,872),(690,960),(690,1080),(0,1080)])
armr = fig & poly([(1920,430),(1222,430),(1215,545),(1190,640),(1172,740),(1190,862),(1203,895),(1235,960),(1235,1080),(1920,1080)])
body = fig & ~head & ~arml & ~armr
for n, m in (('head', head), ('body', body), ('arml', arml), ('armr', armr)):
    cv2.imwrite(D + n + '.png', m.astype(np.uint8) * 255)
yy, xx = np.mgrid[0:H, 0:W]
for n, c in (('red', (189, 475)), ('blue', (1735, 500))):
    m = (np.hypot(xx - c[0], yy - c[1]) < 165) & ~fig
    cv2.imwrite(D + n + '.png', m.astype(np.uint8) * 255)
if len(sys.argv) > 1:
    ov = im.copy()
    for m, col in ((head, (0,255,255)), (body, (0,255,0)), (arml, (255,0,255)), (armr, (255,128,0))):
        ov[m] = (ov[m] * 0.55 + np.array(col) * 0.45).astype(np.uint8)
    cv2.imwrite(sys.argv[1] + '/parts.jpg', cv2.resize(ov, None, fx=0.75, fy=0.75))
    union = fig.copy()
    for c in ((189, 475), (1735, 500)): union |= np.hypot(xx - c[0], yy - c[1]) < 165
    u8 = cv2.dilate(union.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (17, 17))) * 255
    cv2.imwrite(sys.argv[1] + '/inpaint.jpg', cv2.resize(cv2.inpaint(im, u8, 6, cv2.INPAINT_TELEA), None, fx=0.6, fy=0.6))
