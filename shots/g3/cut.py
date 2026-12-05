# Cuts the heap and Nanami into per-figure part masks (polygons inside the old whole masks, front figure first).
import cv2, numpy as np
D = 'shots/g3/masks/'
heap = cv2.imread(D + 'heap.png', 0) > 127
nan = cv2.imread(D + 'nanami.png', 0) > 127
def poly(pts):
    m = np.zeros(heap.shape, np.uint8)
    cv2.fillPoly(m, [np.array(pts, np.int32)], 255)
    return m > 0
P = {}
P['nobara'] = [(700,572),(760,546),(840,543),(902,570),(938,610),(945,660),(905,690),(950,705),(985,718),(1005,714),(1045,745),(1085,795),(1124,830),(1112,850),(1178,868),(1184,952),(1140,968),(1088,948),(1040,918),(935,908),(932,866),(900,848),(872,828),(850,805),(790,794),(745,779),(730,773),(722,751),(695,759),(672,736),(659,700),(659,650),(672,608)]
P['ihand'] = [(586,556),(600,541),(622,534),(635,537),(667,520),(700,510),(735,506),(775,515),(800,530),(800,548),(760,562),(700,602),(668,632),(641,623),(628,608),(612,594),(596,586),(587,571)]
P['tfist'] = [(699,340),(730,331),(764,330),(790,352),(793,386),(771,413),(742,418),(711,405),(699,381)]
P['megumi'] = [(752,420),(772,405),(790,370),(830,385),(868,338),(888,385),(922,340),(945,392),(985,372),(1014,358),(1006,395),(1031,400),(1009,418),(1031,438),(1001,452),(1004,490),(986,500),(1010,518),(1040,530),(1070,545),(1082,580),(1087,630),(1110,650),(1135,680),(1146,712),(1165,715),(1208,737),(1213,800),(1197,836),(1150,840),(1120,814),(1100,776),(1000,776),(900,722),(820,548),(800,542),(783,517),(760,470)]
P['gojo'] = [(340,525),(400,508),(455,510),(461,478),(470,473),(484,500),(510,517),(543,527),(567,540),(580,557),(592,571),(641,624),(668,633),(700,641),(800,700),(1000,820),(1012,1010),(700,1040),(380,910),(238,820),(245,640),(280,540)]
P['itadori'] = [(400,470),(440,440),(470,400),(520,370),(600,352),(700,352),(770,360),(810,420),(815,548),(700,640),(560,600),(400,520)]
P['nobara'][0:7] = [(667,627),(720,573),(767,550),(840,541),(910,580),(930,628),(938,660),(922,688)]
P['megumi'][-9:-5] = [(1197,836),(1150,842),(1118,850),(1090,790)]
P['itadori'] = [(400,470),(440,440),(470,400),(520,358),(600,342),(700,345),(770,360),(810,420),(815,548),(700,640),(560,600),(400,520)]
src0 = cv2.imread('shots/g3/src.png')
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
left = heap.copy(); rough = {}
for n in ['nobara', 'ihand', 'tfist', 'megumi', 'gojo', 'itadori']:
    m = poly(P[n]) & left
    rough[n] = m; left &= ~m
rough['todo'] = left
names = ['todo', 'itadori', 'tfist', 'megumi', 'gojo', 'ihand', 'nobara']
# seeds: the rough parts shrunk well inside; the ink lines between figures are found by watershed
Lum = cv2.cvtColor(src0, cv2.COLOR_BGR2LAB)[..., 0]
dark = cv2.morphologyEx((Lum < 95).astype(np.uint8), cv2.MORPH_OPEN, E(7)) > 0
box = np.zeros_like(heap); box[335:450, 770:1040] = True
mk = np.zeros(heap.shape, np.int32)
for i, n in enumerate(names):
    sd = cv2.erode(rough[n].astype(np.uint8), E(25 if n not in ('tfist', 'ihand') else 15)) > 0
    if n == 'megumi': sd = (sd & ~box) | (box & dark & cv2.dilate(rough[n].astype(np.uint8), E(31)).astype(bool))
    else: sd = sd & ~(box & dark)
    if n == 'todo': sd = sd & ~(box & ~dark & False)
    mk[sd] = i + 2
mk[~heap] = 1
sm = cv2.bilateralFilter(src0, 7, 30, 5)
cv2.watershed(sm, mk)
out = {}
lab = mk.copy()
for _ in range(4):
    un = (lab <= 0) & heap
    if not un.any(): break
    d = cv2.dilate(np.where(lab > 1, lab, 0).astype(np.uint8), np.ones((3, 3), np.uint8))
    lab[un] = d[un]
for i, n in enumerate(names):
    out[n] = (lab == i + 2) & heap
rest = heap.copy()
for n in names: rest &= ~out[n]
out['todo'] |= rest
for n, m in out.items():
    k, cl, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8), connectivity=8)
    for j in range(1, k):
        if st[j, cv2.CC_STAT_AREA] < 220:
            isl = cl == j
            ring = cv2.dilate(isl.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
            best, bc = None, 0
            for o, om in out.items():
                if o == n: continue
                c = int((ring & om).sum())
                if c > bc: best, bc = o, c
            if best:
                out[best] = out[best] | isl; m[isl] = False
    out[n] = m
for n, m in out.items():
    cv2.imwrite(D + n + '.png', m.astype(np.uint8) * 255)
hp = poly([(1290,265),(1565,265),(1565,440),(1532,468),(1509,494),(1466,509),(1395,501),(1357,491),(1340,476),(1290,442)]) & nan
mk = np.zeros(heap.shape, np.int32)
mk[cv2.erode(hp.astype(np.uint8), E(13)) > 0] = 2
mk[cv2.erode((nan & ~hp).astype(np.uint8), E(13)) > 0] = 3
mk[~nan] = 1
cv2.watershed(sm, mk)
head = ((mk == 2) | ((mk <= 0) & hp)) & nan
cv2.imwrite(D + 'nhead.png', head.astype(np.uint8) * 255)
cv2.imwrite(D + 'nbody.png', (nan & ~head).astype(np.uint8) * 255)
# overlay for checking
src = cv2.imread('shots/g3/src.png').astype(np.float32)
cols = {'nobara': (0,160,255), 'ihand': (255,0,255), 'tfist': (0,255,255), 'megumi': (255,120,0), 'gojo': (255,255,255), 'itadori': (0,0,255), 'todo': (0,255,0)}
o = src.copy()
for n, c in cols.items():
    o[out[n]] = o[out[n]] * 0.6 + np.array(c) * 0.4
o[head] = o[head] * 0.6 + np.array((255, 0, 0)) * 0.4
cv2.imwrite('shots/g3/qa/v/cut_heap.jpg', o[140:1040, 240:1340].astype(np.uint8))
z = o[300:660, 400:1100].astype(np.uint8)
cv2.imwrite('shots/g3/qa/v/cut_zoom.jpg', cv2.resize(z, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC))
cv2.imwrite('shots/g3/qa/v/cut_nan.jpg', o[260:560, 1280:1680].astype(np.uint8))
z = o[520:980, 640:1240].astype(np.uint8)
cv2.imwrite('shots/g3/qa/v/cut_zoom2.jpg', cv2.resize(z, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC))
