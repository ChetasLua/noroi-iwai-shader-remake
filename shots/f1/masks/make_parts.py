# Cuts the f1 parts from the two older masks. Run from the project root: python3 shots/f1/masks/make_parts.py
import cv2, numpy as np
D = 'shots/f1/masks/'
whole = cv2.imread(D + 'sukuna.png', 0) > 127
hands = cv2.imread(D + 'hands.png', 0) > 127
H, W = whole.shape
xx = np.arange(W)[None, :].repeat(H, 0)
# the right index finger's outer ink line and highlight were left on the face by the old mask: give them to the hand
pr = np.zeros((H, W), np.uint8)
cv2.fillPoly(pr, [np.array([(548,1222),(569,1226),(582,1258),(596,1298),(601,1312),(585,1312),(560,1240),(548,1235)], np.int32)], 255)
hands = hands | ((pr > 0) & whole)
arml = hands & (xx < 545)
armr = hands & (xx >= 545)
poly = np.array([(340,880),(750,880),(750,1215),(700,1232),(668,1240),(652,1247),(646,1268),(606,1299),(578,1318),
                 (545,1325),(512,1318),(492,1296),(452,1258),(448,1244),(420,1240),(385,1236),(340,1215)], np.int32)
pm = np.zeros((H, W), np.uint8); cv2.fillPoly(pm, [poly], 255)
head = (pm > 0) & whole & ~hands
body = whole & ~head & ~hands
for n, m in [('arml', arml), ('armr', armr), ('head', head), ('body', body)]:
    cv2.imwrite(D + n + '.png', m.astype(np.uint8) * 255)
im = cv2.imread('shots/f1/src_clean.png')
o = im.copy()
for m, c in [(body, (0,160,0)), (head, (0,160,200)), (arml, (200,60,0)), (armr, (160,0,200))]:
    o[m] = (o[m] * 0.55 + np.array(c) * 0.45).astype(np.uint8)
cv2.imwrite(D + 'parts_overlay.jpg', o[880:1920:1, :])
