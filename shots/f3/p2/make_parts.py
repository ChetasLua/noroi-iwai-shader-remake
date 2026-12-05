# cuts the body mask (masks/mahoraga.png, made by make_masks.py) into rig parts: legf, legb, cloth, arml, torso
import cv2, numpy as np, sys
b = cv2.imread('ref/gen/f3b.png'); H, W = b.shape[:2]
M = 'shots/f3/p2/masks/'
fig = cv2.imread(M + 'mahoraga.png', 0) > 127
yy, xx = np.mgrid[0:H, 0:W]
mn = b.min(2).astype(int); R = b[:, :, 2].astype(int); G = b[:, :, 1].astype(int)
bright = (mn > 95) & fig
dark = (b.max(2) < 90)
k = lambda n: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (n, n))
def comp(mask, seeds):
    n, lab = cv2.connectedComponents(mask.astype(np.uint8))
    out = np.zeros_like(mask)
    for (x, y) in seeds:
        if lab[y, x] > 0: out |= lab == lab[y, x]
    return out
def inked(m, n=5, lim=None):
    g = cv2.dilate(m.astype(np.uint8), k(2 * n + 1)) > 0
    return m | (g & fig & ~bright)
low = yy > 600
br = cv2.morphologyEx(bright.astype(np.uint8), cv2.MORPH_CLOSE, k(7)) > 0
# front leg / rear leg: bright skin below the cloth, split by the front leg's right outline
split = 962 + (yy - 760) * 0.02
legf_s = comp(br & low & (xx < split) & (xx > 760), [(880, 900), (900, 700), (860, 1040)])
legb_s = comp(br & (yy > 740) & (xx >= split) & (xx < 1075), [(1000, 950), (1000, 1040), (1010, 860)])
legf = inked(legf_s, 4) & low & (xx < split + 4)
legb = inked(legb_s, 4) & (yy > 735) & (xx > split - 3) & ~legf
# cloth: red or dark-red pixels of the figure below the ribs, plus enclosed black shadow
red = fig & (yy > 545) & ((R - G) > 28) & (mn < 95)
cl = cv2.morphologyEx(red.astype(np.uint8), cv2.MORPH_CLOSE, k(13)) > 0
ring = (np.hypot(xx - 1041, yy - 612) < 30)
cl = (cl | (ring & fig)) & fig & ~legf & ~legb
cl = inked(cl, 4) & ~legf_s & ~legb_s & (yy > 540)
# black shadow of the figure below the hips that belongs to nobody yet -> cloth
rest_low = fig & (yy > 610) & ~legf & ~legb & ~bright & (xx > 600) & (xx < 1215) & ~((xx > 1180) & (yy < 640))
cl |= rest_low
arm_poly = np.array([[1088, 392], [1420, 392], [1420, 840], [1200, 840], [1150, 660], [1130, 590], [1112, 540], [1096, 505], [1094, 470], [1100, 440]], np.int32)
pm = np.zeros((H, W), np.uint8); cv2.fillPoly(pm, [arm_poly], 255)
arml = fig & (pm > 0) & ~cl
arml = comp(arml, [(1180, 520), (1270, 720)])
cl &= ~arml
legf &= ~cl & fig; legb &= ~cl & fig
torso = fig & ~cl & ~legf & ~legb & ~arml
stray = torso & (yy > 625)
legf |= stray & (xx < split); legb |= stray & (xx >= split); torso &= ~stray
parts = {'legf': legf, 'legb': legb, 'cloth': cl, 'arml': arml, 'torso': torso}
ov = (b // 3).copy()
cols = {'legf': (0, 200, 255), 'legb': (255, 120, 0), 'cloth': (0, 255, 0), 'arml': (255, 0, 255), 'torso': (255, 255, 0)}
for n, m in parts.items():
    cv2.imwrite(M + n + '.png', m.astype(np.uint8) * 255)
    ov[m] = (b[m] * 0.6 + np.array(cols[n]) * 0.4)
    print(n, int(m.sum()))
# dust clouds of the background: flat grey fill + the ink between puffs
B = b[:, :, 0].astype(int)
figall = cv2.dilate((fig | (cv2.imread(M + 'arm.png', 0) > 127)).astype(np.uint8), k(9)) > 0
dg = (abs(R - G) < 14) & (abs(G - B) < 12) & (G > 100) & (G < 152) & (yy > 470) & ~figall & (xx > 310 + (yy - 230) * 0.2) & (xx < 1750 - (yy - 100) * 0.41)
dg = cv2.morphologyEx(dg.astype(np.uint8), cv2.MORPH_CLOSE, k(7))
dg = cv2.morphologyEx(dg, cv2.MORPH_OPEN, k(5))
n, lab, st, _ = cv2.connectedComponentsWithStats(dg)
dust = np.zeros_like(fig)
for i in range(1, n):
    if st[i, cv2.CC_STAT_AREA] > 6000: dust |= lab == i
cv2.imwrite(M + 'dust.png', dust.astype(np.uint8) * 255); print('dust', int(dust.sum()))
ov2 = (b // 3).copy(); ov2[dust] = b[dust]; cv2.imwrite(sys.argv[2], ov2[400:])
cv2.imwrite(sys.argv[1], ov[:, 420:1440])
