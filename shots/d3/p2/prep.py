# d3 p2 prep: cut Yuji and Todo into rig parts on the 2x canvas (3840 x 2160).  run: python3 shots/d3/p2/prep.py
# Uses the earlier whole-figure masks (masks/yuji.png, masks/todo.png, masks/leaves.png at 1x).
import cv2, numpy as np
D = 'shots/d3/p2/'
im = cv2.imread('ref/gen/d3b.png'); H, W = im.shape[:2]
yu = cv2.imread(D + 'masks/yuji.png', 0) > 127; to = cv2.imread(D + 'masks/todo.png', 0) > 127
def poly(P, within):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array(P, np.int32)], 1)
    m = (m > 0) & within
    n, lab, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8))
    return lab == (1 + np.argmax(st[1:, cv2.CC_STAT_AREA]))
YARM = [(500,140),(668,140),(668,236),(646,252),(668,262),(700,258),(722,292),(700,350),(640,376),(560,376),(512,330),(516,250)]
YHEAD = [(670,60),(885,60),(885,170),(858,186),(838,200),(815,212),(790,222),(765,226),(745,212),(722,186),(700,160),(670,150)]
TARM = [(1240,228),(1264,222),(1264,40),(1450,40),(1450,390),(1330,390),(1270,352),(1246,318),(1240,270)]
THEAD = [(1020,0),(1178,0),(1178,112),(1152,166),(1126,163),(1096,142),(1070,128),(1052,118),(1040,100),(1020,90)]
parts = dict(yarm=poly(YARM, yu), yhead=poly(YHEAD, yu), tarm=poly(TARM, to), thead=poly(THEAD, to))
parts['ybody'] = yu & ~parts['yarm'] & ~parts['yhead']
parts['tbody'] = to & ~parts['tarm'] & ~parts['thead']
for k, m in parts.items():
    m2 = (cv2.resize(m.astype(np.uint8) * 255, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC) > 127).astype(np.uint8) * 255
    cv2.imwrite(D + 'masks/%s2.png' % k, m2)
ov = im.copy()
for k, c in (('yarm', (0, 0, 220)), ('yhead', (220, 0, 220)), ('tarm', (220, 0, 0)), ('thead', (0, 220, 0)), ('ybody', (0, 160, 160)), ('tbody', (160, 160, 0))):
    ov[parts[k]] = (ov[parts[k]] * 0.6 + np.array(c) * 0.4).astype(np.uint8)
cv2.imwrite('shots/d3/tmp/duo_parts.jpg', ov[0:560, 460:1500])
# 2x canvas so the small faces keep their ink lines through the trace
if not __import__('os').path.exists(D + 'canvas.png'):
    up = cv2.resize(im, None, fx=2, fy=2, interpolation=cv2.INTER_LANCZOS4)
    cv2.imwrite(D + 'canvas.png', cv2.pyrMeanShiftFiltering(up, 5, 9, maxLevel=0))
