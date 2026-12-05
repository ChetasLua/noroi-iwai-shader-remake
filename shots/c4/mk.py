#!/usr/bin/env python3
"""Writes the four flash-cut parts (p1..p4: one traced layer, one shared shot.glsl pattern) and the iris mask of p5."""
import json, pathlib, cv2, numpy as np
root = pathlib.Path(__file__).resolve().parent
TEMPLATE = r'''// c4 %(part)s  flash cut on %(img)s: white frame at f0, hard zoom settling over 4 frames, slight shake, hold.
#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE %(vig)s

const vec2 FOCUS = vec2(%(cx)s, %(cy)s);     // where the cut lands
const float VH = %(vh)s;                      // settled view height
const float ZOOM0 = %(z0)s;                   // view-height factor on the first frame (hard zoom from here)
const float CONTRAST = %(con)s;
const vec2 DRIFT = vec2(%(dx)s, %(dy)s);

vec3 shot(vec2 fragCoord, float t, float f) {
    float settle = 1.0 - ramp(f, 0.0, 4.0);                       // 1 at the cut, 0 from frame 4
    float vh = VH * mix(1.0, ZOOM0, settle * settle) * (1.0 - 0.025 * f / 9.0);
    float shake = (0.35 + 2.2 * exp(-f / 2.0)) * VH / 300.0;
    vec2 c = FOCUS + DRIFT * (f / 9.0) + shake * (hash32(vec2(floor(f), %(seed)s)).xy * 2.0 - 1.0) * vec2(4.0, 3.0);
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 1.0, REF_SIZE - half_ - 1.0);            // never look past the picture
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);
    vec3 lin = paintLayer(L_BG, q, e).rgb;

    // punch the tones: contrast about mid grey, done on the encoded value so ink stays ink
    vec3 s = pow(clamp(lin, 0.0, 1.0), vec3(1.0 / 2.2));
    s = clamp((s - 0.5) * CONTRAST + 0.5, 0.0, 1.0);
    lin = pow(s, vec3(2.2));

    // impact lines racing in from the frame edge for the first frames
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
    float ang = atan(uv.y, uv.x + 1e-5);
    float ray = step(0.80, hash11(floor(ang * 46.0) + %(seed)s + floor(f) * 7.0));
    float edge = smoothstep(0.42 + 0.10 * f, 0.95 + 0.10 * f, length(uv));
    lin = mix(lin, vec3(1.0), ray * edge * exp(-f / 2.5) * 0.9);

    // the cut lands on a white frame, gone in two
    float flash = f < 0.5 ? 0.72 : 0.34 * exp(-(f - 1.0) / 0.9);
    lin = mix(lin, vec3(1.0), flash);
    return lin;
}
'''
PARTS = {
 'p1': dict(img='c3c.png', cx='950.0', cy='420.0', vh='700.0', z0='1.45', con='1.38', dx='4.0', dy='-10.0', seed='3.0', vig='0.35',
            layer=dict(k=36, eps=0.35, min_area=1.0, merge=3)),
 'p2': dict(img='c4a.png', cx='1010.0', cy='560.0', vh='860.0', z0='1.22', con='1.10', dx='12.0', dy='4.0', seed='11.0', vig='0.25',
            layer=dict(k=18, eps=0.3, min_area=0.8, merge=4)),
 'p3': dict(img='c4b.png', cx='950.0', cy='580.0', vh='880.0', z0='0.72', con='1.05', dx='0.0', dy='10.0', seed='23.0', vig='0.2',
            layer=dict(k=12, eps=0.3, min_area=0.8, merge=4)),
 'p4': dict(img='c4c.png', cx='990.0', cy='540.0', vh='860.0', z0='1.24', con='1.08', dx='-10.0', dy='6.0', seed='37.0', vig='0.25',
            layer=dict(k=14, eps=0.45, min_area=1.5, merge=5)),
}
for part, P in PARTS.items():
    d = root / part; d.mkdir(exist_ok=True)
    json.dump({"image": "ref/gen/" + P['img'], "frames": 9, "layers": [dict(name="bg", inpaint=False, **P['layer'])]}, open(d / 'shot.json', 'w'), indent=1)
    (d / 'shot.glsl').write_text(TEMPLATE % dict(P, part=part))

# p5: the two irises as one masked layer (so the blues get their own colour classes and can pulse about their centres)
img = cv2.imread(str(root.parents[1] / 'ref/gen/c4d.png'))
hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
grey = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
mask = np.zeros(grey.shape, np.uint8)
for (x0, y0) in ((468, 657), (1470, 660)):                      # rough pupil positions; refine on the dark pupil blob
    win = (grey[y0 - 40:y0 + 40, x0 - 40:x0 + 40] < 70).astype(np.uint8)
    m = cv2.moments(win); cx, cy = x0 - 40 + m['m10'] / m['m00'], y0 - 40 + m['m01'] / m['m00']
    # iris radius: the ink ring is the darkest radius between 100 and 150 px (mean grey around the circle)
    prof = []
    for r in range(100, 150):
        an = np.linspace(0.15 * np.pi, 0.85 * np.pi, 80)        # lower arc: clear of lashes and hair
        prof.append(grey[(cy + r * np.sin(an)).astype(int), (cx + r * np.cos(an)).astype(int)].mean())
    r = 100.0 + int(np.argmin(prof)) + 2.0
    print('iris', round(cx, 1), round(cy, 1), round(r, 1))
    cv2.circle(mask, (int(round(cx)), int(round(cy))), int(round(r)), 255, -1, cv2.LINE_AA)
mask = (mask > 127).astype(np.uint8) * 255
(root / 'p5/masks').mkdir(parents=True, exist_ok=True)
cv2.imwrite(str(root / 'p5/masks/iris.png'), mask)
ov = img.copy(); ov[mask > 0] = (0.5 * ov[mask > 0] + np.array([0, 0, 127])).astype(np.uint8)
cv2.imwrite(str(root / 'p5/masks/iris_overlay.jpg'), cv2.resize(ov, (960, 540)))

# p5: the soft cyan halo on the eye-white around each iris gets its own soft-edged layer (flat classes band it otherwise)
halo = np.zeros(grey.shape, np.uint8)
for (cx, cy, r) in ((469.6, 659.1, 126.0), (1469.8, 660.2, 125.0)):
    cv2.circle(halo, (int(round(cx)), int(round(cy))), int(r + 70), 255, -1)
light = cv2.morphologyEx(((grey > 175) & (hsv[..., 0] > 70) & (hsv[..., 0] < 135)).astype(np.uint8) * 255, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
halo = cv2.bitwise_and(halo, light)
halo[mask > 0] = 0
cv2.imwrite(str(root / 'p5/masks/halo.png'), halo)
ov = img.copy(); ov[halo > 0] = (0.5 * ov[halo > 0] + np.array([0, 127, 0])).astype(np.uint8)
cv2.imwrite(str(root / 'p5/masks/halo_overlay.jpg'), cv2.resize(ov[400:920], (1920, 520)))

# Ink hardening: the key art's hairlines are 1-2 px and anti-aliased, so colour classes break them into dashes.
# A black-hat finds thin dark strokes; those pixels are pushed to solid ink before tracing (src.png per part).
def harden(src, dst, thr=28.0, full=80.0):
    im = cv2.imread(str(src)).astype(np.float32)
    g = cv2.cvtColor(im.astype(np.uint8), cv2.COLOR_BGR2GRAY)
    bh = cv2.morphologyEx(g, cv2.MORPH_BLACKHAT, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (7, 7))).astype(np.float32)
    a = np.clip((bh - thr) / (full - thr), 0.0, 1.0)[..., None]
    ink = np.minimum(im, np.array([34.0, 22.0, 24.0], np.float32))
    cv2.imwrite(str(dst), (im * (1 - a) + ink * a).astype(np.uint8))
ref = root.parents[1] / 'ref/gen'
for part, name in (('p1', 'c3c.png'), ('p2', 'c4a.png'), ('p5', 'c4d.png')):
    harden(ref / name, root / part / 'src.png')
    js = json.load(open(root / part / 'shot.json')); js['image'] = f'shots/c4/{part}/src.png'
    json.dump(js, open(root / part / 'shot.json', 'w'), indent=1)
