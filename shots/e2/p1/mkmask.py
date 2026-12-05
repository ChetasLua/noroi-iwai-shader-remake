import cv2, numpy as np
a = cv2.imread('ref/gen/e2a.png'); H, W = a.shape[:2]
mx = a.max(2)
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
dark = (mx < 15).astype(np.uint8)
shoe = np.zeros_like(dark); shoe[1005:1046, 675:840] = 1; shoe[1005:1046, 1030:1190] = 1
dark[1005:, :] *= shoe[1005:, :]       # the ground is as dark as he is: below the ankles keep only the shoe boxes
n, lab, st, _ = cv2.connectedComponentsWithStats(dark)
fig = (lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])).astype(np.uint8)
fig = cv2.morphologyEx(fig, cv2.MORPH_CLOSE, E(9))
# head: shaded face is as bright as the night behind it, so GrabCut the head box
tri = np.full((H, W), cv2.GC_BGD, np.uint8)
tri[25:215, 940:1110] = cv2.GC_PR_BGD
tri[40:200, 962:1095] = cv2.GC_PR_FGD
cv2.circle(tri, (1022, 110), 42, cv2.GC_FGD, -1); tri[(fig > 0) & (tri != cv2.GC_BGD)] = cv2.GC_FGD
bgm, fgm = np.zeros((1, 65)), np.zeros((1, 65))
cv2.grabCut(a, tri, None, bgm, fgm, 6, cv2.GC_INIT_WITH_MASK)
head = ((tri == cv2.GC_FGD) | (tri == cv2.GC_PR_FGD)).astype(np.uint8)
head = cv2.morphologyEx(head, cv2.MORPH_OPEN, E(5))
fig = fig | head
fig = cv2.dilate(fig, E(9))            # take the orange rim light with him
fig = cv2.drawContours(np.zeros_like(fig), cv2.findContours(fig, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], -1, 1, -1)
n, lab, st, _ = cv2.connectedComponentsWithStats(fig)
fig = (lab == 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])).astype(np.uint8)
cv2.imwrite('shots/e2/p1/masks/sil.png', fig * 255)
r = a[:, :, 2].astype(np.float32)
base = cv2.medianBlur(a, 41)[:, :, 2].astype(np.float32)
emb = (((r - base) > 45) & (r > 120)).astype(np.uint8)
emb[cv2.dilate(fig, E(7)) > 0] = 0
emb[1010:, :] = 0
emb = cv2.dilate(emb, E(9))
emb[cv2.dilate(fig, E(3)) > 0] = 0
cv2.imwrite('shots/e2/p1/masks/embers.png', emb * 255)
ov = a.copy(); ov[fig == 0] = ov[fig == 0] // 3 + 60
cv2.imwrite('shots/e2/p1/masks/_ov.jpg', np.hstack([ov[0:260, 880:1180], cv2.resize(ov[940:1070, 640:1240], (600, 130))[:, :300], cv2.resize(ov[940:1070, 640:1240], (600, 130))[:, 300:]][:1]))
cv2.imwrite('shots/e2/p1/masks/_ov2.jpg', ov[930:1075, 640:1240])
