#!/usr/bin/env python3
"""g1 part masks, built by colour from ref/gen/g1.png. Run from the project root: python3 shots/g1/masks/make_masks.py"""
import cv2, numpy as np, os
D = os.path.dirname(os.path.abspath(__file__))
img = cv2.imread('ref/gen/g1.png'); H, W = img.shape[:2]
b, g, r = [img[..., i].astype(int) for i in range(3)]
box = np.zeros((H, W), bool); box[628:858, 918:996] = True
dark = (np.maximum(np.maximum(r, g), b) < 118)
pink = (r > 120) & (r - g > 38) & (b > g) & (r - b > 5)
fig = (dark | pink) & box
fig[856:, :] = False
fig = cv2.morphologyEx(fig.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
n, lab, st, _ = cv2.connectedComponentsWithStats(fig)
fig = lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])
# holes: keep the gaps (arm/torso, between the legs) open, fill everything small or pale (hands, cuff buttons, vent)
n, lab, st, _ = cv2.connectedComponentsWithStats((~fig).astype(np.uint8), connectivity=4)
for i in range(1, n):
    x, y, w, h, a = st[i]
    if a < 400:
        m = lab == i
        gap = (h > 10) and (b[m].mean() > 180) and (r[m].mean() < 215)
        if not gap: fig |= m
fig = cv2.dilate(fig.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0     # take the anti-aliased ink edge
# the gaps must stay open after the dilate
gapm = np.zeros((H, W), bool)
yy, xx = np.mgrid[0:H, 0:W]
def poly(pts):
    t = np.zeros((H, W), np.uint8); cv2.fillPoly(t, [np.array(pts, np.int32)], 1); return t > 0
save = lambda name, m: cv2.imwrite(f'{D}/{name}.png', m.astype(np.uint8) * 255)
head = fig & (yy < 672)
hem = poly([(915, 748), (934, 750), (941, 753), (951, 759), (955, 753), (958, 749), (961, 753), (964, 759), (974, 753), (982, 750), (1000, 748), (1000, 870), (915, 870)])
legs = fig & hem
# hands (pale wrists at the pockets) belong to the arms
legl = legs & (xx < 958.5)
legr = legs & (xx >= 958.5)
arml = fig & poly([(940, 682), (928, 686), (922, 705), (918, 730), (922, 752), (930, 757), (939, 757), (941, 749), (941, 716), (939.5, 700), (940, 690)]) & ~head
armr = fig & poly([(976, 682), (988, 686), (994, 705), (997, 730), (994, 752), (986, 757), (977, 757), (975, 749), (975.5, 716), (977.5, 700), (977, 690)]) & ~head
legl &= ~arml; legr &= ~armr
body = fig & ~head & ~legl & ~legr & ~arml & ~armr
for nm, m in [('yuji', fig), ('head', head), ('legl', legl), ('legr', legr), ('arml', arml), ('armr', armr), ('body', body)]: save(nm, m)
# baked snowflakes of the painting: pale compact blobs. Masked as an unused layer so the background is filled under
# them and every flake on screen is one that falls.
pale = (b > 240) & (g > 222) & (r > 205) & (b - r > 4)
pale[790:, :] = False
n, lab, st, cen = cv2.connectedComponentsWithStats(pale.astype(np.uint8))
fl = np.zeros((H, W), bool); cnt = 0
for i in range(1, n):
    x, y, w, h, a = st[i]
    if a < 3 or a > 2200: continue
    if max(w, h) / max(min(w, h), 1) > 2.3: continue
    if a / (w * h) < 0.60: continue
    fl |= lab == i; cnt += 1
fl = cv2.dilate(fl.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))) > 0
fl &= ~cv2.dilate(fig.astype(np.uint8), np.ones((25, 25), np.uint8)).astype(bool)
reb = cv2.imread(f'{D}/rebar.png', 0) > 127
fl &= ~cv2.dilate(reb.astype(np.uint8), np.ones((9, 9), np.uint8)).astype(bool)
save('flakes', fl); print('flakes', cnt)
ov = img.copy()
for m, c in [(head, (255, 0, 255)), (body, (0, 255, 0)), (legl, (0, 200, 255)), (legr, (255, 128, 0)), (arml, (0, 0, 255)), (armr, (255, 255, 0))]:
    ov[m] = (0.5 * ov[m] + 0.5 * np.array(c)).astype(np.uint8)
cv2.imwrite(f'{D}/parts_overlay.png', cv2.resize(ov[620:865, 905:1010], None, fx=6, fy=6, interpolation=cv2.INTER_NEAREST))
o2 = img.copy(); o2[fl] = (0, 0, 255); cv2.imwrite(f'{D}/flakes_overlay.jpg', cv2.resize(o2, (1600, 900)))
