# p1 part masks: cut the whole-figure mask (masks/yuji.png, from mk.py) into head, two arms, two legs, body.
import cv2, numpy as np, sys
D = 'shots/h2/p1/'
key = cv2.imread(D + 'key.png'); H2, W = key.shape[:2]; H = H2 // 2
im = key[:H]
fig = cv2.imread(D + 'masks/yuji.png', 0)[:H] > 0
b, g, r = [im[..., i].astype(int) for i in range(3)]
yy, xx = np.mgrid[0:H, 0:W]
def poly(pts):
    m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.array(pts, np.int32)], 1); return m > 0
red = (r > 105) & (g < 75) & (b < 90)
head = poly([(1196,125),(1425,125),(1425,300),(1388,318),(1352,352),(1330,354),(1290,340),(1262,334),(1250,331),(1243,300),(1236,270),(1222,262),(1205,225)]) & fig & ~(red & (xx < 1262))
head = cv2.morphologyEx(head.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)) > 0
narm = poly([(585,300),(640,285),(700,250),(780,205),(880,180),(960,186),(1010,200),(1060,222),(1086,270),(1080,320),(1068,343),(1040,339),(900,313),(820,338),(740,342),(705,430),(590,430)]) & fig
farm = poly([(1262,425),(1300,432),(1330,440),(1360,330),(1465,330),(1465,460),(1340,548),(1300,566),(1255,556),(1225,524),(1214,480),(1235,445)]) & fig & ~head
nleg = poly([(735,705),(800,640),(850,580),(905,548),(1040,540),(1100,558),(1200,588),(1330,640),(1530,900),(1530,1040),(1240,1040),(1120,832),(940,792),(760,717)]) & fig
fleg = poly([(735,705),(800,640),(850,580),(800,566),(740,562),(690,580),(480,625),(190,590),(190,850),(520,840),(730,790),(760,717)]) & fig & ~nleg
body = fig & ~head & ~narm & ~farm & ~nleg & ~fleg
parts = dict(head=head, narm=narm, farm=farm, nleg=nleg, fleg=fleg, body=body)
cols = dict(head=(0,255,255), narm=(0,255,0), farm=(255,0,255), nleg=(255,128,0), fleg=(0,128,255), body=(255,255,255))
ov = im.copy()
for n, m in parts.items():
    cv2.imwrite(D + f'masks/{n}.png', np.vstack([m, np.zeros_like(m)]).astype(np.uint8) * 255)
    c = np.array(cols[n]); ov[m] = (ov[m] * 0.55 + c * 0.45).astype(np.uint8)
    print(n, int(m.sum()))
ov[~fig] = ov[~fig] // 3
if len(sys.argv) > 1: cv2.imwrite(sys.argv[1], ov[100:1040, 180:1560])
