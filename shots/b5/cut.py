"""Cut Nanami into rig parts.   python3 shots/b5/cut.py   (from the project root)
b5a (p1 and p3 share shots/b5/p1/rig_plate.png): body, left arm + bag, head, watch arm.
  The watch arm is lifted out of the picture into an atlas strip below the art (DY reference pixels down), and the
  chest it hid is drawn in here (jacket, the tie with its dots, the lapel edge) so the arm can swing away from it.
  The arm's baked cast shadow is removed from the jacket; the shader casts it again from the posed arm.
b5b (p2): the hand + watch + cuff + sleeve is cut from the torso behind it.
Everything is in key-art pixels (1920x1080); plates and masks are R = 2 times that."""
import cv2, numpy as np, os
R = 2
DY = 800                                   # atlas offset of the watch arm, key-art pixels
b5 = 'shots/b5'

def fill_holes(m):
    ff = np.zeros((m.shape[0] + 2, m.shape[1] + 2), np.uint8); inv = (~m).astype(np.uint8) * 255
    pad = cv2.copyMakeBorder(inv, 1, 1, 1, 1, cv2.BORDER_CONSTANT, value=255)
    cv2.floodFill(pad, None, (0, 0), 0)
    return m | (pad[1:-1, 1:-1] > 0)
def largest(m):
    n, lab, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8), connectivity=8)
    return m if n < 2 else lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])
def ell(px): k = 2 * int(px * R) + 1; return cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
def dil(m, px): return cv2.dilate(m.astype(np.uint8), ell(px)) > 0
def ero(m, px): return cv2.erode(m.astype(np.uint8), ell(px)) > 0
def clo(m, px): return cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, ell(px)) > 0
def is_col(img, rgb, tol=6): return (np.abs(img.astype(int) - np.array(rgb[::-1])).max(-1) <= tol)
def save(m, path): cv2.imwrite(path, m.astype(np.uint8) * 255)

# ------------------------------------------------------------------ b5a
P = cv2.imread(f'{b5}/p1/plate.png'); H, W = P.shape[:2]
whole = cv2.imread(f'{b5}/p1/masks/nanami2.png', 0) > 127
yy, xx = np.mgrid[0:H, 0:W]; xr = xx / R; yr = yy / R
def poly(pts):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [(np.array(pts, np.float32) * R).astype(np.int32)], 255); return m > 0
JACK = (195, 175, 163); SHAD = (98, 93, 93); TIE = (167, 148, 76); SHIRT = (37, 88, 139); INK = (23, 24, 27)
torsoCol = is_col(P, JACK) | is_col(P, TIE) | is_col(P, SHIRT) | is_col(P, SHAD)

# watch arm
AP = [(1588,296),(1580,330),(1570,370),(1562,396),(1550,390),(1520,386),(1500,392),(1460,393),(1440,397),(1426,412),
      (1420,438),(1408,458),(1416,480),(1420,497),(1447,497),(1466,494),(1474,488),(1500,481),(1522,476),(1536,479),
      (1548,474),(1552,497),(1562,505),(1586,503),(1602,508),(1700,552),(1740,560),(1812,540),(1812,300)]
ap = poly(AP) & whole
band = ap & ~ero(poly(AP), 9) & (xr < 1566) & (yr > 380)
armr = fill_holes(largest(clo(ap & ~(band & torsoCol), 2.5)))
# left arm + hand + bag
LP = [(1228,318),(1250,400),(1270,470),(1280,560),(1278,592),(1266,700),(1262,800),(1257,846),(1252,862),(1254,945),
      (1100,945),(1100,300)]
warm = (P[..., 2].astype(int) - P[..., 0].astype(int) > 45) & (xr > 1092) & (xr < 1284) & (yr > 925)
bag = dil(fill_holes(largest(clo(warm, 4))), 1.5) & (xr < 1287)
arml = fill_holes(clo((poly(LP) & whole) | bag, 2))
# head (hair, face, ear, neck)
HP = [(1320,20),(1600,20),(1600,225),(1526,226),(1503,258),(1482,290),(1470,297),(1442,306),(1410,296),(1396,270),
      (1390,246),(1376,236),(1330,236)]
hp = poly(HP) & whole
blue = (P[..., 0].astype(int) - P[..., 2].astype(int) > 40)
head = fill_holes(largest(clo(hp & ~((blue | is_col(P, JACK)) & (yr > 228)), 1.5)))

# the chest under the watch arm, drawn
foot = dil(armr, 4.0)
T = foot & (xr < 1580 + (yr - 384) * 0.088) & (yr > 384)
M = P.copy()
bgpart = (foot & ~T).astype(np.uint8) * 255
M = cv2.inpaint(M, cv2.dilate(bgpart, ell(1.5)), 6, cv2.INPAINT_TELEA)
chest = np.zeros_like(P); chest[:] = JACK[::-1]
tieR = 1447 + (yr - 400) * -0.09
chest[(xr < tieR) & (xr > 1396 + (yr - 400) * 0.14)] = TIE[::-1]
dark = P[2 * 340:2 * 400, 2 * 1400:2 * 1445].reshape(-1, 3); dark = dark[dark.sum(1) > 3 * 34]      # dot colour: darkest non-ink
dotc = dark[np.argmin(dark.sum(1))].tolist() if len(dark) else [70, 45, 40]
for (cx, cy) in [(1435, 430), (1423, 454), (1437, 477)]:
    cv2.circle(chest, (cx * R, cy * R), int(6.5 * R), dotc, -1, cv2.LINE_AA)
chest[xr >= tieR] = JACK[::-1]
chest[(xr >= tieR) & (xr < 1475 - (yr - 340) * 0.347) & (yr < 414)] = SHIRT[::-1]
def line(pts, w): cv2.polylines(chest, [(np.array(pts, np.float32) * R).astype(np.int32)], False, INK[::-1], w, cv2.LINE_AA)
line([(1448.5, 384), (1437, 512)], 5)                                   # tie edge = lapel fold
line([(1503, 398), (1493, 445), (1483, 484), (1474, 505)], 5)           # lapel outer edge
line([(1464, 376), (1449.5, 414)], 4)                                     # lapel fold over the shirt
line([(1578, 380), (1590, 522)], 5)                                       # the side of the chest the arm hid
M[T] = chest[T]
# baked cast shadow of the forearm -> lit jacket (cast again in the shader)
mx = M.max(-1).astype(int); mn = M.min(-1).astype(int); lum = M.mean(-1)
sh = (xr > 1466) & (xr < 1600) & (yr > 478) & (yr < 720) & (mx - mn < 40) & (lum > 60) & (lum < 170) & (M[..., 2].astype(int) >= M[..., 0].astype(int) - 5) & (whole | T)
M[dil(sh, 1.0) & ~is_col(M, INK, 30) & (whole | T)] = JACK[::-1]

HH = H + 600
plate = np.zeros((HH, W, 3), np.uint8); plate[:] = (95, 54, 21)
plate[:H] = M
y0, y1, x0, x1 = 280 * R, 570 * R, 1396 * R, 1816 * R
plate[y0 + DY * R:y1 + DY * R, x0:x1] = P[y0:y1, x0:x1]
os.makedirs(f'{b5}/p1/masks', exist_ok=True)
cv2.imwrite(f'{b5}/p1/rig_plate.png', plate)
def ext(m, shift=0):
    o = np.zeros((HH, W), bool)
    if shift: o[shift * R:shift * R + H][:HH - shift * R] = m[:HH - shift * R]
    else: o[:H] = m
    return o
body = (whole & ~armr & ~head & ~arml) | T
hidden = (armr & dil(body, 14) & ~T & (yr < 384)) | (arml & dil(body, 22) & (yr < 586))
for name, m in [('body', ext(body)), ('arml', ext(arml)), ('head', ext(head)), ('armr', ext(armr, DY)), ('body_hidden', ext(hidden))]:
    save(m, f'{b5}/p1/masks/r_{name}.png')
ov = M.copy()
for m, c in [(body, (0, 255, 0)), (arml, (255, 0, 255)), (head, (0, 255, 255)), (armr, (0, 0, 255))]:
    cs, _ = cv2.findContours(m.astype(np.uint8), cv2.RETR_LIST, cv2.CHAIN_APPROX_NONE); cv2.drawContours(ov, cs, -1, c, 2)
cv2.imwrite(f'{b5}/qa/cut_a.jpg', cv2.resize(ov[0:H, 1080 * R:1830 * R], None, fx=0.62, fy=0.62, interpolation=cv2.INTER_AREA))
cv2.imwrite(f'{b5}/qa/cut_chest.jpg', M[380 * R:600 * R, 1380 * R:1640 * R])

# ------------------------------------------------------------------ b5b
Q = cv2.imread(f'{b5}/p2/plate.png'); fig = cv2.imread(f'{b5}/p2/masks/arm2.png', 0) > 127
H, W = Q.shape[:2]; yy, xx = np.mgrid[0:H, 0:W]; xr = xx / R; yr = yy / R
skin = (is_col(Q, (229, 171, 135)) | is_col(Q, (166, 113, 90))) & ~((yr < 345) & (xr > 880))
n, lab, st, _ = cv2.connectedComponentsWithStats(skin.astype(np.uint8))
keep = np.zeros_like(skin)
for i in range(1, n):
    if st[i, cv2.CC_STAT_AREA] > 4000: keep |= lab == i
skin = dil(fill_holes(clo(keep, 6)), 2.0)
tors = is_col(Q, (178, 154, 130)) | is_col(Q, (131, 111, 93)) | is_col(Q, (123, 150, 206)) | (Q[..., 0].astype(int) - Q[..., 2].astype(int) > 50)
wq = poly([(972, 444), (1128, 446), (1112, 936), (958, 936)]) | ((xr - 1040) ** 2 + (yr - 657) ** 2 < 168 ** 2) | poly([(1188, 622), (1220, 622), (1220, 690), (1188, 690)])
watch = fill_holes(clo(wq & ~tors, 3))
SP = [(1128,466),(1205,456),(1300,438),(1318,426),(1400,440),(1560,474),(1620,480),(1760,478),(1920,496),(1920,1080),
      (1262,1080),(1245,1048),(1150,1016),(1132,945)]
arm = fill_holes(clo(skin | watch | poly(SP), 2)) & fig
arm = largest(dil(arm, 1.5) & fig)
save(arm, f'{b5}/p2/masks/r_arm.png'); save(fig & ~arm, f'{b5}/p2/masks/r_torso.png')
ov = Q.copy()
for m, c in [(arm, (0, 0, 255)), (fig & ~arm, (0, 255, 0))]:
    cs, _ = cv2.findContours(m.astype(np.uint8), cv2.RETR_LIST, cv2.CHAIN_APPROX_NONE); cv2.drawContours(ov, cs, -1, c, 3)
cv2.imwrite(f'{b5}/qa/cut_b.jpg', cv2.resize(ov, None, fx=0.34, fy=0.34, interpolation=cv2.INTER_AREA))
print('ok', dotc)
