import cv2, numpy as np, sys
img = cv2.imread('ref/gen/f2.png'); H, W = img.shape[:2]
YW = int(sys.argv[1]) if len(sys.argv) > 1 else 768
b, g, r = [img[..., i].astype(int) for i in range(3)]
bone = (g > 120) & (b > 100) & (r > 150)          # cream bone / highlights
def fill(m):
    ff = np.pad(m.astype(np.uint8), 1); h, w = ff.shape
    inv = (1 - ff).copy(); cv2.floodFill(inv, None, (0, 0), 0)
    return (ff | inv)[1:-1, 1:-1] > 0
def largest(m):
    n, lab, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8))
    return lab == (1 + np.argmax(st[1:, cv2.CC_STAT_AREA]))
def build(sel, close, er):
    m = bone & sel
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (close, close)))
    m = largest(fill(m > 0))
    m = cv2.erode(m.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (er, er))) > 0
    m = cv2.dilate(m.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (er + 4, er + 4))) > 0
    return m & sel
yy = np.arange(H)[:, None] * np.ones((1, W), int)
top = build(yy < YW, 41, 3)
P1 = [(960,5),(950,12),(945,70),(930,90),(870,126),(820,128),(790,110),(776,88),(771,62),(767,90),(778,125),(800,152),(825,168),(845,200),(690,190),(645,203),(615,180),(604,157),(602,185),(615,210),(640,235),(665,262),(700,290),(740,305),(760,345),(960,345)]
P2 = [(357,305),(372,322),(395,332),(430,345),(520,330),(560,320),(560,470),(450,470),(440,420),(455,380),(410,365),(375,345),(360,325)]
add = np.zeros((H, W), np.uint8)
for P in (P1, P2):
    cv2.fillPoly(add, [np.array(P, np.int32)], 1)
    cv2.fillPoly(add, [np.array([(1920 - x, y) for x, y in P], np.int32)], 1)
cv2.ellipse(add, (366, 600), (32, 48), 0, 0, 360, 1, -1); cv2.ellipse(add, (1554, 600), (32, 48), 0, 0, 360, 1, -1)
top = fill(top | (add > 0)) & (yy < YW)
m = (bone & (yy >= YW)).astype(np.uint8)
m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (61, 61)))
m = fill(m > 0)
n, lab, st, _ = cv2.connectedComponentsWithStats(m.astype(np.uint8))
bot = np.isin(lab, [i for i in range(1, n) if st[i, cv2.CC_STAT_AREA] > 3000])
bot[YW:, 330:1590] = True
bot = fill(bot)
bot = (cv2.dilate(bot.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0) & (yy >= YW)
cv2.imwrite('shots/f2/masks/shrine.png', top.astype(np.uint8) * 255)
cv2.imwrite('shots/f2/masks/refl.png', bot.astype(np.uint8) * 255)
ov = img.copy()
ov[top] = (ov[top] * 0.5 + np.array([0, 255, 0]) * 0.5).astype(np.uint8)
ov[bot] = (ov[bot] * 0.5 + np.array([255, 128, 0]) * 0.5).astype(np.uint8)
cv2.imwrite('shots/f2/masks/_overlay.jpg', cv2.resize(ov, (1600, 900)), [cv2.IMWRITE_JPEG_QUALITY, 82])
#, img[700:840, 0:1920:1][:, 200:1100], [cv2.IMWRITE_JPEG_QUALITY, 90])
