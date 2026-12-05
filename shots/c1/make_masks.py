# c1 masks: ink (black connected to the top edge) and lights (screens, lit windows, headlights) by colour.
import cv2, numpy as np, json
img = cv2.imread('ref/gen/c1.png'); H, W = img.shape[:2]
b, g, r = [img[..., i].astype(int) for i in range(3)]
mx = img.max(2).astype(int); mn = img.min(2).astype(int)
# ink
dark = (mx < 22).astype(np.uint8)
n, lab = cv2.connectedComponents(dark)
top = np.unique(lab[0][lab[0] > 0])
ink = np.isin(lab, top).astype(np.uint8) * 255
ink = cv2.morphologyEx(ink, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
cv2.imwrite('shots/c1/masks/ink.png', ink)
# lights
white = (mn > 215)
cyan = (b > 200) & (g > 200) & (r < 120)
mag = (r > 200) & (b > 170) & (g < 110)
warm = (r > 225) & (g > 190) & (b > 110) & (b < 215) & (r - b > 35)
screens = (cyan | mag | white)
# white: keep only blobs that are not crosswalk paint (above the street, or headlights), by position
yy, xx = np.mgrid[0:H, 0:W]
street = (yy > 700) & (xx > 380) & (xx < 1560) | (yy > 990) & (xx < 1560)
headl = white & (yy > 660)
screens &= ~(white & street & (yy > 790))
lamps = ((xx - 262) ** 2 + (yy - 1058) ** 2 < 24 ** 2) | ((xx - 300) ** 2 + (yy - 1060) ** 2 < 22 ** 2)
lights = (screens | warm | (white & lamps)).astype(np.uint8) * 255
lights = cv2.morphologyEx(lights, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
lights[ink > 0] = 0
cv2.imwrite('shots/c1/masks/lights.png', lights)
ov = img.copy(); ov[lights > 0] = (0, 255, 0); ov[ink > 0] = (0, 0, 255)
cv2.imwrite('shots/c1/masks/_overlay.jpg', cv2.resize(cv2.addWeighted(img, 0.4, ov, 0.6, 0), (1600, 900)))
# biggest screens: bounding boxes for per-screen flicker
sc = ((cyan | mag | (white & (yy < 790))) & (ink == 0)).astype(np.uint8)
n, lab, st, _ = cv2.connectedComponentsWithStats(sc, connectivity=8)
big = sorted([s for s in st[1:] if s[4] > 2500], key=lambda s: -s[4])[:24]
print(len(big)); print(',\n'.join('vec4(%d.0,%d.0,%d.0,%d.0)' % (s[0], s[1], s[0] + s[2], s[1] + s[3]) for s in big))
print('ink px', (ink > 0).mean(), 'lights', (lights > 0).mean(), 'red lamp', np.argwhere((r > 220) & (g < 80) & (b < 80)).mean(0), ((r > 220) & (g < 80) & (b < 80)).sum())
