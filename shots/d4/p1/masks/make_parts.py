#!/usr/bin/env python3
"""Cut Yuji (ref/gen/d4a.png) into rig parts. Run from the project root: python3 shots/d4/p1/masks/make_parts.py"""
import cv2, numpy as np, os
D = os.path.dirname(os.path.abspath(__file__))
img = cv2.imread('ref/gen/d4a.png'); H, W = img.shape[:2]
rd = lambda n: cv2.imread(f'{D}/{n}.png', 0) > 127
whole, aura = rd('yuji'), rd('aura')
def poly(s):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array([[float(v) for v in p.split(',')] for p in s.split()], np.int32)], 1); return m > 0
E_ = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
close = lambda m, k: cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, E_(k)) > 0
opn = lambda m, k: cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, E_(k)) > 0
def fill(m):
    c = cv2.findContours(m.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0]
    return cv2.drawContours(np.zeros((H, W), np.uint8), c, -1, 1, -1) > 0
def largest(m):
    n, lab, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8))
    return lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA]) if n > 1 else m
b, g, r = [img[..., i].astype(int) for i in range(3)]
warm = (r > 105) & (g > 68) & (r > g + 22)            # pink hair, its shade, skin (not hood red, not navy, not sky)
dark = img.max(-1) < 70
body = whole & ~aura

# head: hair + face (+ their ink), hood stays on the torso
hp = poly('890,15 1180,15 1180,170 1152,230 1122,290 1062,335 1010,335 960,290 925,220 890,170')
face = poly('938,158 930,195 945,230 965,262 990,292 1025,321 1050,319 1085,300 1112,268 1128,225 1136,185 1150,158 1100,140 980,140')
head = (warm & hp) | face
head = largest(opn(close(head, 7), 5))
for _ in range(4): head |= (cv2.dilate(head.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0) & dark & hp
head = fill(close(head, 5)) & hp

armL_p = poly('822,105 760,112 700,150 640,280 600,360 600,490 740,490 760,400 750,345 775,300 800,265 812,180')
armL = body & armL_p
armL_hid = close(armL, 23) & aura & armL_p & ~armL & (poly('628,300 700,300 706,345 716,385 716,420 704,442 640,446 628,430') | poly('600,100 830,100 830,345 600,345'))               # the lightning's bites out of the sleeve and fist
armR = body & poly('1190,148 1250,130 1410,200 1420,420 1300,520 1170,520 1165,400 1198,300') & ~head
legF_p = poly('757,412 800,392 880,370 928,383 960,408 974,470 983,525 990,565 990,620 975,660 960,720 960,800 1000,1000 1000,1079 760,1079 760,800 740,600 735,480')
legF = largest(opn(body & legF_p, 5))
legB = body & poly('962,455 1105,455 1105,730 955,730 965,640 990,600 990,565 983,525 974,470') & ~legF
torso = body & ~(head | armL | armR | legF | legB)
torso = largest(torso)
# a working copy of the art with the lightning's bites out of the sleeve and fist painted back in (nearest paint)
hidD = cv2.dilate(armL_hid.astype(np.uint8), E_(7))
clean = cv2.inpaint(img, hidD * 255, 4, cv2.INPAINT_TELEA)
cv2.imwrite(os.path.join(D, '..', 'd4a_clean.png'), clean)
cv2.imwrite(f'{D}/aura2.png', (aura & ~(hidD > 0)).astype(np.uint8) * 255)
armL = armL | armL_hid
parts = dict(head=head, arml=armL, arml_hid=armL_hid, armr=armR, legf=legF, legb=legB, torso=torso)
ov = (img * 0.35).astype(np.uint8)
cols = dict(head=(80, 200, 255), arml=(255, 120, 60), armr=(60, 255, 120), legf=(255, 60, 200), legb=(60, 220, 255), torso=(200, 200, 60), arml_hid=(255, 255, 255))
for n, m in parts.items():
    cv2.imwrite(f'{D}/{n}.png', m.astype(np.uint8) * 255)
    ov[m] = (0.5 * ov[m] + 0.5 * np.array(cols[n])).astype(np.uint8) if n != 'arml_hid' else (255, 255, 255)
    print(n, int(m.sum()))
cv2.imwrite(f'{D}/_parts.jpg', ov[0:1080, 480:1440], [cv2.IMWRITE_JPEG_QUALITY, 88])
