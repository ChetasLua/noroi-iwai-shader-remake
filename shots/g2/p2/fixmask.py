#!/usr/bin/env python3
"""g2 p2, after prep.py:  python3 shots/g2/p2/fixmask.py   (from the project root)
1. Megumi's right-hand hair spikes cross the straight megumi|yuji split line: give those dark spikes (and their gold
   rim) back to megumi, so they sway with his hair instead of hanging in the air beside Yuji.
2. masks/halo.png: a 40 px ring round the three figures above the shoulders. It is an unused layer: the background is
   inpainted under it, which removes the snow clumps and rim glow that stuck out past the figure masks."""
import cv2, numpy as np, os
D = os.path.dirname(os.path.abspath(__file__))
im = cv2.imread(f'{D}/src.png'); H, W = im.shape[:2]
M = {n: cv2.imread(f'{D}/masks/{n}.png', 0) > 0 for n in ('megumi', 'yuji', 'nobara')}
xx, yy = np.meshgrid(np.arange(W), np.arange(H))
b, g, r = [im[..., i].astype(int) for i in range(3)]
E = lambda k: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
zone = M['yuji'] & (xx < 745) & (yy < 480)
dark = zone & (im.max(axis=2) < 110) & (r - b < 25)
n, lab = cv2.connectedComponents(((M['megumi'] & (xx > 560) & (yy < 480)) | dark).astype(np.uint8))
keep = np.unique(lab[M['megumi'] & (xx > 560) & (yy < 480)])
spikes = dark & np.isin(lab, keep[keep > 0])
gold = zone & (r > 190) & (g > 140) & (b < 150) & (r - b > 70)
grow = (cv2.dilate(spikes.astype(np.uint8), E(15)) > 0) & (gold | dark | (zone & (im.max(axis=2) < 150)))
move = spikes | grow
move = cv2.morphologyEx(move.astype(np.uint8), cv2.MORPH_CLOSE, E(5)) > 0
move &= zone
M['megumi'] |= move; M['yuji'] &= ~move
for nme in ('megumi', 'yuji'): cv2.imwrite(f'{D}/masks/{nme}.png', M[nme].astype(np.uint8) * 255)
union = M['megumi'] | M['yuji'] | M['nobara']
halo = (cv2.dilate(union.astype(np.uint8), E(81)) > 0) & ~union & (yy < 820)
cv2.imwrite(f'{D}/masks/halo.png', halo.astype(np.uint8) * 255)
ov = im.copy(); ov[M['megumi']] = (ov[M['megumi']] * 0.6 + np.array([110, 0, 0])).clip(0, 255).astype(np.uint8)
ov[halo] = (ov[halo] * 0.6 + np.array([0, 90, 0])).clip(0, 255).astype(np.uint8)
cv2.imwrite(f'{D}/masks/_fix.jpg', ov[60:520, 480:900], [cv2.IMWRITE_JPEG_QUALITY, 88])
print('moved px', int(move.sum()), 'halo px', int(halo.sum()))
