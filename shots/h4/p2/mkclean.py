# Removes the drawn impact ring and crack rays from ref/gen/h4b.png (they are redrawn procedurally in shot.glsl so
# they can be hidden before the hit and animated after it). Needs masks/larm.png, masks/rarm.png. Writes clean.png.
import cv2, numpy as np
im = cv2.imread('ref/gen/h4b.png'); H, W = im.shape[:2]
L = cv2.imread('shots/h4/p2/masks/larm.png', 0) > 127
Rm = cv2.imread('shots/h4/p2/masks/rarm.png', 0) > 127
yy, xx = np.mgrid[0:H, 0:W]
armsD = cv2.dilate((L | Rm).astype(np.uint8), np.ones((7, 7), np.uint8)) > 0
armsE = cv2.erode((L | Rm).astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
mn = im.min(2)
C = (952.0, 537.0); RC = (955.0, 547.0); RR = 329.0
ANG = [19.6, 38.4, 63.0, 89.6, 117.0, 141.1, 159.4, 197.0, 216.0, 243.6, 271.3, 297.4, 324.0, 343.0]
dx, dy = xx - C[0], yy - C[1]
wide = np.zeros((H, W), bool)
for a in ANG:
    ca, sa = np.cos(np.radians(a)), np.sin(np.radians(a))
    wide |= ((dx * ca + dy * sa) > -4) & (np.abs(-dx * sa + dy * ca) < 15)
wide |= np.abs(np.hypot(xx - RC[0], yy - RC[1]) - RR) < 30
# white marks = min channel well above its neighbourhood (white top-hat)
th = cv2.morphologyEx(mn, cv2.MORPH_TOPHAT, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (19, 19))).astype(int)
skyhat = cv2.dilate((th > 9).astype(np.uint8), np.ones((7, 7), np.uint8)) > 0
fist = (xx > 540) & (xx < 1535)
armhat = cv2.dilate(((th > 14) & (mn > 190)).astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
m_sky = (wide | skyhat) & ~armsD
m_arm = armhat & armsD & fist & (wide | (np.hypot(dx, dy) < 90))
m = (m_sky | m_arm).astype(np.uint8) * 255
rep = cv2.inpaint(im, (m_arm.astype(np.uint8)) * 255, 4, cv2.INPAINT_TELEA)       # arms with the rays lifted off
big = cv2.dilate((L | Rm).astype(np.uint8), np.ones((13, 13), np.uint8)) > 0
ring = np.abs(np.hypot(xx - RC[0], yy - RC[1]) - RR) < 40
hole = m_sky | big | ring
# arm-free sky plate: fill the holes by normalised blurs, fine to coarse (no streaks, soft clouds)
sky = im.astype(np.float32); known = (~hole).astype(np.float32)
for sg in (2, 4, 8, 16, 32, 64, 128):
    num = cv2.GaussianBlur(sky * known[..., None], (0, 0), sg); den = cv2.GaussianBlur(known, (0, 0), sg)
    fill = (known < 0.5) & (den > 0.08)
    sky[fill] = (num / np.maximum(den, 1e-6)[..., None])[fill]; known[fill] = 1.0
soft = cv2.GaussianBlur(sky, (0, 0), 5)
w = cv2.GaussianBlur(hole.astype(np.float32), (0, 0), 3)[..., None]
sky = np.clip(sky * (1 - w) + soft * w, 0, 255).astype(np.uint8)
keep = cv2.dilate((L | Rm).astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
out = np.where(keep[..., None], rep, sky)
# re-join ink lines the rays cut: close the dark mask across the repaired pixels
g = cv2.cvtColor(out, cv2.COLOR_BGR2GRAY)
dark = (g < 75).astype(np.uint8)
closed = cv2.morphologyEx(dark, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (11, 11))) > 0
fix = closed & (dark == 0) & cv2.dilate(m_arm.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
out[fix] = (22, 14, 18)
out = np.where(cv2.GaussianBlur(fix.astype(np.float32), (0, 0), 0.7)[..., None] > 0.02, cv2.GaussianBlur(out, (0, 0), 0.6), out)
# stacked key: top half = arms picture, bottom half = sky plate (bg layer is sampled at y + 1080)
cv2.imwrite('shots/h4/p2/clean.png', np.vstack([out, sky]))
z = np.zeros((H, W), np.uint8)
cv2.imwrite('shots/h4/p2/masks/larm2.png', np.vstack([L.astype(np.uint8) * 255, z]))
cv2.imwrite('shots/h4/p2/masks/rarm2.png', np.vstack([Rm.astype(np.uint8) * 255, z]))
cv2.imwrite('shots/h4/p2/clean_view.jpg', cv2.resize(sky, None, fx=0.6, fy=0.6))
