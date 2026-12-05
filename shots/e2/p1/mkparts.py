# Cut the silhouette (masks/sil.png) into arm, far leg (drawn in front), near leg (drawn behind), body.
import cv2, numpy as np
a = cv2.imread('ref/gen/e2a.png'); sil = cv2.imread('shots/e2/p1/masks/sil.png', 0) > 127
def poly(pts):
    m = np.zeros(sil.shape, np.uint8); cv2.fillPoly(m, [np.array(pts, np.int32)], 1); return (m > 0) & sil
arm = poly([(955,235),(1045,235),(1045,400),(1085,540),(1100,600),(1085,660),(1024,660),(1016,600),(992,500),(960,400)])
legA = poly([(925,606),(1012,600),(1019,640),(1030,700),(1060,860),(1100,950),(1210,960),(1210,1070),(1010,1070),(925,692)]) & ~arm
legB = poly([(790,555),(856,588),(925,606),(925,692),(880,1070),(650,1070),(650,880)]) & ~arm & ~legA
body = sil & ~arm & ~legA & ~legB
for n, m in (('arm', arm), ('legA', legA), ('legB', legB), ('body', body)):
    cv2.imwrite(f'shots/e2/p1/masks/{n}.png', m.astype(np.uint8) * 255)
ov = a.copy() // 2
for m, c in ((arm, (0,255,0)), (legA, (255,0,0)), (legB, (0,0,255)), (body, (0,200,200))):
    ov[m] = ov[m] // 2 + np.array(c, np.uint8) // 2 + a[m] // 2
cv2.imwrite('shots/e2/p1/masks/_parts.jpg', cv2.resize(ov[20:1070, 640:1240], None, fx=0.75, fy=0.75))
