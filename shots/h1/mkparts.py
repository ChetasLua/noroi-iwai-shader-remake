# Cut the kneeling figure into parts: knee arm, ground arm, front leg, body (rest minus head).
import cv2, numpy as np
im = cv2.imread('ref/gen/h1.png')
whole = cv2.imread('shots/h1/masks/yuji.png', 0) > 0
head = cv2.imread('shots/h1/masks/head.png', 0) > 0
def poly(pts):
    m = np.zeros(whole.shape, np.uint8)
    cv2.fillPoly(m, [np.array(pts, np.int32)], 255)
    return (m > 0) & whole
armk = poly([(1125,148),(1182,148),(1218,215),(1232,300),(1278,328),(1302,400),(1335,440),(1345,520),(1385,610),(1380,700),
             (1295,705),(1250,640),(1250,590),(1268,548),(1250,470),(1228,470),(1212,494),(1200,472),(1188,480),(1172,458),
             (1150,420),(1122,387),(1117,360),(1135,300),(1150,230)]) & ~head
armg = poly([(742,203),(700,215),(630,225),(600,480),(650,700),(690,660),(695,716),(728,735),(752,967),(742,1000),(745,1058),
             (892,1058),(892,985),(880,958),(826,953),(822,740),(843,700),(836,617),(826,533),(822,433),(802,380),(790,327),(776,233)]) & ~head
legf = poly([(1058,505),(1090,468),(1150,458),(1205,472),(1250,530),(1300,760),(1295,795),(1232,832),(1232,860),(1250,870),
             (1310,1000),(1320,1062),(1128,1062),(1128,886),(1140,872),(1138,836),(1088,824),(1083,740),(1066,650),(1058,560)]) & ~armk
body = whole & ~head & ~armk & ~armg & ~legf
for n, m in (('armk', armk), ('armg', armg), ('legf', legf), ('body', body)):
    cv2.imwrite('shots/h1/masks/%s.png' % n, m.astype(np.uint8) * 255)
ov = im.copy() // 3
for m, c in ((body, (255, 120, 60)), (legf, (60, 220, 60)), (armk, (60, 60, 255)), (armg, (0, 220, 255)), (head, (255, 60, 255))):
    ov[m] = (0.55 * im[m] + 0.45 * np.array(c)).astype(np.uint8)
cv2.imwrite('shots/h1/masks/parts_overlay.jpg', ov[0:1080, 520:1420])
