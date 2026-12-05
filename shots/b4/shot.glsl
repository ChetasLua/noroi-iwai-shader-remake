// b4  [さいきょうだって うそぶいて]  GOJO over a manga page (provided image 3).
// 0, 9, 18: three hard cuts across the manga wall, his figure a solid black shape (the arm rises into the sign in
// cut 2). 27: the power lights at the fingertips and travels out, colour follows it, the fingers flick straight
// (28-30), the camera tilts up him. 54: the surge, Six Eyes through the blindfold. Beats are 9 frames. RIG.md.

#define SHOT_GRAIN 0.022
#define SHOT_VIGNETTE 0.32

const vec2 PELVIS = vec2(368.0, 1250.0);
const vec2 NECK = vec2(372.0, 588.0);
const vec2 HEADC = vec2(368.0, 500.0);
const vec2 CROWN = vec2(368.0, 452.0);
const vec2 MOUTH = vec2(372.0, 553.0);
const vec2 EYE_L = vec2(337.0, 489.0);
const vec2 EYE_R = vec2(403.0, 490.0);
const vec2 SHTIP = vec2(120.0, 672.0);
const vec2 ELBOW = vec2(140.0, 932.0);
const vec2 WRIST = vec2(168.0, 705.0);
const vec2 KNUCK = vec2(152.0, 566.0);
const vec2 THUMB = vec2(192.0, 600.0);
const vec2 BURST = vec2(368.0, 560.0);
const vec2 HC = vec2(165.0, 600.0);                       // the hand: the ignition starts here
const vec3 INK = vec3(0.045, 0.04, 0.085);

// Measured from the illustration: lit paper and ink-under-glow colour by distance from the figure (4 px steps).
const int NRAMP = 16;
const vec3 RAMP[NRAMP] = vec3[NRAMP](vec3(0.376,0.737,0.859),vec3(0.380,0.745,0.961),vec3(0.498,0.678,0.965),vec3(0.580,0.643,0.949),
    vec3(0.631,0.631,0.922),vec3(0.663,0.635,0.886),vec3(0.682,0.647,0.855),vec3(0.698,0.663,0.827),vec3(0.706,0.675,0.804),vec3(0.710,0.686,0.784),
    vec3(0.714,0.694,0.769),vec3(0.714,0.702,0.757),vec3(0.718,0.706,0.749),vec3(0.718,0.710,0.741),vec3(0.718,0.714,0.737),vec3(0.722,0.718,0.733));
const vec3 RAMP_HI[NRAMP] = vec3[NRAMP](vec3(0.133,0.631,0.867),vec3(0.067,0.596,0.918),vec3(0.071,0.663,0.925),vec3(0.098,0.275,0.753),
    vec3(0.118,0.106,0.541),vec3(0.133,0.098,0.490),vec3(0.278,0.243,0.545),vec3(0.365,0.325,0.569),vec3(0.40,0.36,0.58),vec3(0.42,0.39,0.58),
    vec3(0.44,0.41,0.58),vec3(0.45,0.43,0.57),vec3(0.46,0.44,0.56),vec3(0.46,0.45,0.55),vec3(0.46,0.45,0.54),vec3(0.46,0.46,0.53));

vec3 rampAt(float d, bool hi) {
    float x = clamp(d / 4.0, 0.0, float(NRAMP - 1) - 0.001);
    int i = int(floor(x));
    vec3 a = hi ? RAMP_HI[i] : RAMP[i];
    vec3 b = hi ? RAMP_HI[i + 1] : RAMP[i + 1];
    return srgbToLinear(mix(a, b, fract(x)));
}
vec3 auraColor(float d) {
    vec3 c = mix(srgbToLinear(vec3(0.30, 0.93, 1.00)), srgbToLinear(vec3(0.08, 0.62, 1.00)), smoothstep(1.0, 10.0, d));
    c = mix(c, srgbToLinear(vec3(0.16, 0.30, 1.00)), smoothstep(8.0, 22.0, d));
    return mix(c, srgbToLinear(vec3(0.56, 0.47, 0.97)), smoothstep(20.0, 42.0, d));
}

// ---- rig helpers: inverse maps with a known sense (positive angle = the part turns CLOCKWISE on screen) ----
vec2 spin(vec2 p, vec2 c, float a, float w) {
    float s = sin(a), co = cos(a);
    vec2 d = p - c;
    return mix(p, c + vec2(d.x * co + d.y * s, -d.x * s + d.y * co), w);
}
vec2 bendS(vec2 q, vec2 joint, vec2 dir, float ang, float soft) {
    vec2 n = normalize(dir);
    vec2 p = q;
    for (int i = 0; i < 4; i++) {
        float w = smoothstep(-0.5 * soft, 0.5 * soft, dot(p - joint, n));
        p = spin(q, joint, ang * w, 1.0);
    }
    return p;
}
// an impulse that starts at a, peaks (1) tau frames later and dies away
float hit(float f, float a, float tau) { float x = max(f - a, 0.0) / tau; return x * exp(1.0 - x); }
// the gathering before the surge: in over 45..53, released at the beat
float antic(float f) { return ramp(f, 45.0, 53.0) * (1.0 - ramp(f, 53.5, 55.5)); }
// the finger flick: 0 (half curled) -> 1 (straight) from frame 28, 12% past straight at 29.3, settled by 32
float flick(float f) { float x = max(f - 28.0, 0.0); return 1.0 - exp(-1.6 * x) * cos(2.4 * x); }
// how hard the aura's updraft pulls on hair and cloth: small at the ignition, building to the surge, easing after
float updraft(float f) {
    return step(27.0, f) * (0.45 + 0.6 * ramp(f, 30.0, 53.0) + 1.0 * exp(-max(f - 28.0, 0.0) / 5.0))
         + step(54.0, f) * 1.8 * exp(-max(f - 54.0, 0.0) / 7.0);
}
float breath(float f) { return sin(f * 0.165 + 0.8) + 0.3 * sin(f * 0.33 + 2.0); }

// ---- body tracks ----
float leanT(float f) {
    return 0.012 * (1.0 - ramp(f, 20.0, 27.0)) * sin(f * 0.21) - 0.014 * hit(f, 27.0, 3.0)
         + 0.018 * ramp(f, 31.0, 44.0) * (1.0 - ramp(f, 45.0, 53.0)) - 0.012 * hit(f, 54.0, 3.0) - 0.012 * ramp(f, 58.0, 70.0);
}
float riseT(float f) {
    return 2.6 * breath(f) - 5.0 * (1.0 - ramp(f, 17.0, 25.0)) - 3.5 * bump(f, 23.0, 4.0) + 6.0 * hit(f, 27.0, 2.5)
         - 5.5 * antic(f) + 8.0 * hit(f, 54.0, 2.5) + 2.5 * ramp(f, 54.0, 60.0);
}
float tiltT(float f) {
    return 3.5 * sin(f * 0.11 + 2.0) + 6.0 * bump(f, 9.5, 9.0) + 7.0 * hit(f, 27.5, 3.0) - 4.0 * antic(f) + 9.0 * hit(f, 54.5, 3.0) + 2.0 * ramp(f, 58.0, 68.0);
}
float headTiltT(float f) {
    return 0.06 * (1.0 - ramp(f, 15.0, 23.0)) - 0.045 * hit(f, 27.0, 3.0) + 0.06 * ramp(f, 30.0, 40.0) * (1.0 - ramp(f, 44.0, 51.0))
         - 0.035 * hit(f, 54.0, 3.0) - 0.07 * ramp(f, 58.0, 68.0) + 0.006 * sin(f * 0.23);
}

vec2 bodyRoot(vec2 q, float f, float side) {            // the rigid part of the body pose, as felt at neck or shoulder
    vec2 p = spin(q, PELVIS, leanT(f), 1.0);
    p.y += riseT(f) + side * tiltT(f);
    return p;
}
vec2 bodyPose(vec2 q, float f) {
    vec2 p = spin(q, PELVIS, leanT(f), 1.0);
    float wC = 1.0 - smoothstep(700.0, 1050.0, p.y);
    p.y += (riseT(f) + tiltT(f) * clamp((368.0 - p.x) / 250.0, -1.0, 1.0)) * wC;
    p.x = 368.0 + (p.x - 368.0) / (1.0 + (0.007 * breath(f) + 0.035 * hit(f, 54.0, 2.5) + 0.018 * hit(f, 28.0, 2.5)) * wC);
    // shoulders follow the chest two frames late
    float wSh = (1.0 - smoothstep(650.0, 770.0, p.y)) * smoothstep(80.0, 190.0, abs(p.x - 368.0));
    p.y += (7.0 * hit(f - 2.0, 54.0, 3.0) + 4.0 * hit(f - 2.0, 28.0, 3.0)) * wSh;
    // the coat flutters in the updraft: a wave runs up the folds and the shoulder line
    float upA = updraft(f);
    float wF = smoothstep(590.0, 670.0, p.y) * (0.45 + 0.55 * smoothstep(60.0, 200.0, abs(p.x - 368.0)));
    float wv = sin(p.y * 0.040 + p.x * 0.012 - f * 1.15 + 2.5 * gradientNoise(vec2(p.x * 0.012, f * 0.17)));
    p += vec2(1.0, -0.35) * 1.3 * upA * wF * wv;
    float pocket = 0.012 * sin(f * 0.13) + 0.03 * hit(f, 28.0, 3.0) + 0.03 * hit(f, 55.0, 3.0);
    p = spin(p, vec2(600.0, 690.0), -pocket, smoothstep(540.0, 590.0, p.x) * smoothstep(700.0, 780.0, p.y));
    float col = 0.05 * jiggle(f, 27.5, 2.5, 4.0) + 0.07 * jiggle(f, 54.5, 2.5, 4.0);
    float ans = 0.6 * headTiltT(f - 3.5);                // the collar answers the head
    float colL = col + 0.035 * upA * gradientNoise(vec2(f * 0.47, 3.0));
    float colR = col + 0.035 * upA * gradientNoise(vec2(f * 0.41, 11.0));
    p = spin(p, vec2(300.0, 612.0), -colL - ans, ellipseMask(p, vec2(283.0, 572.0), vec2(34.0, 40.0), 16.0));
    p = spin(p, vec2(445.0, 612.0), colR - ans, ellipseMask(p, vec2(462.0, 572.0), vec2(34.0, 40.0), 16.0));
    return p;
}
vec2 headPose(vec2 q, float f) {
    float fh = f - 2.5;
    float nod = 8.0 * (1.0 - ramp(fh, 15.0, 23.0)) - 6.0 * hit(fh, 27.0, 3.0) + 1.2 * sin(fh * 0.19) + 8.0 * antic(fh)
              - 13.0 * hit(fh, 54.0, 3.0) - 2.0 * ramp(fh, 58.0, 66.0);
    float bow = 1.0 - ramp(fh, 15.0, 23.0);
    float tx = -7.0 * ramp(fh, 32.0, 40.0) * (1.0 - ramp(fh, 46.0, 53.0)) + 5.0 * ramp(fh, 58.0, 68.0);
    float smirk = 0.5 * ramp(f, 36.0, 42.0) * (1.0 - ramp(f, 45.0, 50.0)) + ramp(f, 53.0, 57.5);
    vec2 p = bodyRoot(q, f, 0.0);
    p = spin(p, NECK, headTiltT(fh), 1.0);
    p.y -= 0.5 * nod + 10.0 * bow;
    p = stretch(p, NECK, vec2(1.0, 1.0 - 0.06 * bow - 0.004 * nod), 1.0);
    p = slide(p, HEADC, vec2(100.0, 90.0), vec2(tx, 0.6 * nod));
    p = stretch(p, MOUTH, vec2(1.0 + 0.24 * smirk, 1.0), ellipseMask(p, MOUTH, vec2(36.0, 11.0), 8.0));
    p = slide(p, vec2(396.0, 551.0), vec2(16.0, 9.0), vec2(2.2, -3.2) * smirk);
    // hair: every spike on its own phase, late, dragged by the head, blown out by the ignition and the surge
    float fr = f - 5.5;
    vec2 hr = p - CROWN;
    float hl = max(length(hr), 1e-3);
    float wHair = smoothstep(60.0, 140.0, hl) * (1.0 - smoothstep(436.0, 458.0, p.y));
    float ang = atan(hr.x, -hr.y + 1e-4);
    float ph = 6.2832 * gradientNoise(vec2(ang * 2.3 + 10.0, 1.7));
    float gust = hit(fr, 27.0, 4.0) + hit(fr, 54.0, 4.0);
    vec2 root = CROWN + hr / hl * 55.0;
    float k = clamp(length(p - root) / 120.0, 0.0, 1.0);
    // stirring in the dark; from the ignition the updraft wakes it, small at first, building into the surge; tips trail the roots
    float base = mix(0.085, 0.035 + 0.085 * ramp(f, 29.0, 53.0), ramp(f, 25.0, 30.0)) * (1.0 - 0.5 * ramp(f, 57.0, 65.0));
    float sw = (base + 0.14 * gust) * (sin(f * 0.55 + ph - 1.4 * k) + 0.5 * sin(f * 0.93 + 1.7 * ph - 2.0 * k)) - 1.5 * (headTiltT(fh - 0.5) - headTiltT(fh - 4.5));
    p = spin(p, root, sw * k * k, wHair);
    float lift = step(27.0, f) * (0.3 + 0.7 * ramp(f, 30.0, 53.0));
    float puff = 0.15 * hit(fr, 27.0, 3.5) + 0.21 * hit(fr, 54.0, 3.5) - 0.05 * antic(fr) + 0.012 * sin(f * 0.31)
               + lift * (0.035 + 0.03 * sin(f * 0.8 + 2.0 * ph));
    p = stretch(p, CROWN, vec2(1.0 + puff), wHair);
    return p;
}
vec2 upperArmPose(vec2 q, float f) {
    float fa = f - 1.0;
    float sh = 0.015 * sin(f * 0.14 + 1.0) + 0.04 * hit(fa, 27.0, 3.0) - 0.03 * antic(fa) + 0.05 * hit(fa, 54.0, 3.0) + 0.02 * ramp(fa, 58.0, 66.0);
    return spin(bodyRoot(q, f, 0.95), SHTIP, sh, 1.0);
}
vec2 foreArmPose(vec2 q, float f) {
    float fa = f - 1.0;
    // cut 2: the forearm comes up from behind the shoulder line (unfolding at the elbow, seen from the front as a
    // rise), tilted out, and settles with a small bounce
    float low = 1.0 - ramp(fa, 9.5, 15.0);
    float el = -0.30 * low + 0.07 * jiggle(fa, 15.0, 2.2, 6.0) + 0.05 * hit(f, 28.2, 2.5) + 0.05 * antic(fa)
             - 0.07 * hit(fa, 54.0, 2.5) + 0.012 * sin(f * 0.21 + 1.0) - 0.02 * ramp(fa, 58.0, 68.0);
    vec2 p = upperArmPose(q, f);
    p.y -= 275.0 * low - 9.0 * jiggle(fa, 15.0, 2.2, 6.0);
    return spin(p, ELBOW, el, 1.0);
}
vec2 handPose(vec2 q, float f) {
    float fd = f - 2.5;
    float ff = f - 3.5;
    float cu = 1.0 - flick(f);                 // 1 half curled .. 0 straight, below 0 = past straight
    float cuW = 1.0 - flick(f - 0.5);          // the wrist turns into it
    float cuT = 1.0 - flick(f - 1.2);          // thumb, late
    float cuR = 1.0 - flick(f - 1.8);          // ring and little finger, later
    float wr = -0.30 * bump(fd, 9.8, 6.5) + 0.10 * jiggle(fd, 15.5, 2.5, 5.0) + 0.14 * cuW + 0.05 * sin(f * 0.17)
             - 0.10 * bump(fd, 33.5, 4.0) - 0.08 * bump(fd, 38.5, 4.0) + 0.12 * antic(fd) - 0.16 * hit(fd, 54.0, 2.5) + 0.04 * ramp(fd, 58.0, 66.0);
    float lift = -6.0 * antic(fd) + 12.0 * hit(fd, 54.0, 2.5) + 4.0 * ramp(fd, 54.0, 58.0) + 4.0 * hit(f, 28.3, 2.0);
    float hs = 1.0 + 0.07 * hit(fd, 54.0, 2.5) + 0.04 * hit(f, 28.3, 2.0) - 0.02 * antic(fd);
    float fs = 1.0 - 0.58 * max(cu, 0.0) + 0.5 * max(-cu, 0.0) - 0.14 * antic(ff) + 0.06 * hit(ff, 53.0, 2.5);
    float fc = 0.60 * max(cu, 0.0) + 1.7 * min(cu, 0.0) + 0.42 * bump(ff, 33.0, 4.0) + 0.36 * bump(ff, 38.0, 4.0) + 0.25 * antic(ff) - 0.10 * hit(ff, 53.0, 2.5) + 0.03 * sin(f * 0.26 + 2.0);
    float th = 0.34 * cuT + 0.12 * bump(ff, 34.0, 8.0) + 0.15 * antic(ff) - 0.12 * hit(ff, 53.0, 3.0) + 0.04 * sin(f * 0.2);
    vec2 p = spin(foreArmPose(q, f), WRIST, wr, 1.0);
    p += vec2(-0.08, 1.0) * lift;
    p = WRIST + (p - WRIST) / hs;
    // forward order: foreshorten the two fingers, curl them at the knuckle, then the wrist. A point belongs to the
    // fingers if un-curling it lands on them, otherwise to the thumb side.
    vec2 pf = bendS(p, KNUCK, vec2(-0.04, -1.0), fc, 26.0);
    vec2 pt = bendS(p, THUMB, vec2(0.3, -1.0), -th, 16.0);
    p = pf.x < 172.0 ? pf : pt;
    p = stretch(p, KNUCK, vec2(1.0, fs), boxMask(p, vec2(105.0, 430.0), vec2(172.0, 570.0), 6.0));
    p = stretch(p, vec2(172.0, 618.0), vec2(1.0 - 0.07 * cuR), ellipseMask(p, vec2(170.0, 600.0), vec2(34.0, 38.0), 14.0));
    return p;
}
float distAt(int L, vec2 p) {
    if (p.x < 1.0 || p.y < 1.0 || p.x > REF_SIZE.x - 1.0 || p.y > REF_SIZE.y - 1.0) return 60.0;
    return layerDist(L, p);
}
// the silhouette distance, evened out over a small ring: the pixel stair of the mask no longer shows in the line
float sdist(int L, vec2 p) {
    return 0.25 * (distAt(L, p + vec2(1.3, 0.5)) + distAt(L, p + vec2(-0.5, 1.3)) + distAt(L, p + vec2(-1.3, -0.5)) + distAt(L, p + vec2(0.5, -1.3)));
}
// one clean ink line of even weight on a part's silhouette (w = 0 where the edge is a cut that another part covers)
vec4 inked(vec4 col, float ds, float w, float e) {
    float line = fillAA(abs(ds + 0.5) - 1.05, e) * w;
    col.rgb = mix(col.rgb, srgbToLinear(INK), line);
    col.a = max(col.a, fillAA(ds - 0.55, e) * w);
    return col;
}
// speed lines: ink wedges flying outward from a centre (v = position from it), redrawn on twos
float speedLines(vec2 v, float prog, float seed) {
    float r = max(length(v), 1e-3);
    float u = (atan(v.y, v.x + 1e-4) / 6.2831853 + 0.5) * 90.0;
    float id = floor(u);
    float h1 = hash11(id + seed), h2 = hash11(id + seed + 200.0);
    float thick = 0.10 + 0.25 * h2;
    float line = (1.0 - smoothstep(0.5 * thick, thick, abs(fract(u) - 0.5))) * step(0.45, h1);
    float r0 = 90.0 + 200.0 * h2 + prog;
    float len = 120.0 + 260.0 * h1;
    return line * smoothstep(r0, r0 + 30.0, r) * (1.0 - smoothstep(r0 + 0.6 * len, r0 + len, r));
}
// one of the Six Eyes, seen through the cloth (emissive colour in rgb, soft halo in a). tilt lifts the outer corner.
vec4 sixEye(vec2 p, vec2 c, float open, float tilt) {
    vec2 v = rot2(tilt) * (p - c);
    vec2 u = v / vec2(15.0, max(7.5 * open, 0.3));
    float lidD = abs(u.y) - (1.0 - u.x * u.x);
    float lid = (1.0 - smoothstep(-0.12, 0.06, lidD)) * step(abs(u.x), 1.0);
    float lash = exp(-pow(lidD / 0.14, 2.0)) * step(abs(u.x), 1.0) * (u.y < 0.0 ? 1.0 : 0.45);
    float r = length(v) / 6.8;
    float a = atan(v.y, v.x + 1e-4);
    vec3 col = vec3(0.45, 0.80, 1.00) * 0.50;                                              // the white of the eye, lit from inside
    col = mix(col, vec3(0.16, 0.66, 1.00) * (1.25 + 0.25 * sin(a * 9.0)), 1.0 - smoothstep(0.90, 1.02, r));   // iris
    col = mix(col, vec3(0.02, 0.20, 0.85) * 0.7, exp(-pow((r - 0.95) / 0.09, 2.0)));       // its dark rim
    col = mix(col, vec3(0.85, 0.97, 1.00) * 1.7, exp(-pow((r - 0.55) / 0.10, 2.0)));       // the bright inner ring
    col = mix(col, vec3(0.00, 0.08, 0.50) * 0.35, 1.0 - smoothstep(0.24, 0.36, r));        // pupil
    vec2 g = (p - c) * vec2(1.0, 1.9);
    return vec4(srgbToLinear(min(col, vec3(1.0))) * max(col.b, 1.0) * lid + srgbToLinear(vec3(0.55, 0.92, 1.00)) * 0.9 * lash, exp(-dot(g, g) / 170.0));
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- beats ----
    float lit = step(27.0, f);
    float ignite = lit * exp(-(f - 27.0) / 5.0);
    float surge = step(54.0, f) * exp(-(f - 54.0) / 7.0);
    float gather = antic(f);
    float pulse = 0.92 + 0.08 * sin(t * 5.0) + 0.9 * surge + 0.6 * ignite;

    // ---- camera: three cuts on the wall, each a push with the wall sliding behind him at its own rate; then the
    // tilt up him from the hand, a slow push, and the punch at the surge ----
    vec2 c; float vh; float punch; float roll; float cutT; vec2 wallOff;
    if (f < 9.0)       { cutT = f;        c = vec2(300.0 - 1.2 * cutT, 205.0 + 4.5 * cutT); vh = 300.0 - 3.2 * cutT; roll = 0.020 * (1.0 - ramp(cutT, 0.0, 9.0)); punch = exp(-cutT / 2.5); wallOff = vec2(1.5, -1.0) * cutT; }
    else if (f < 18.0) { cutT = f - 9.0;  c = vec2(300.0 + 1.0 * cutT, 622.0 - 4.0 * cutT); vh = 348.0 - 3.2 * cutT; roll = -0.016 + 0.002 * cutT; punch = exp(-cutT / 2.5); wallOff = vec2(-1.6, 0.8) * cutT; }
    else if (f < 27.0) { cutT = f - 18.0; c = vec2(520.0 - 2.4 * cutT, 345.0 + 2.0 * cutT); vh = 334.0 - 3.6 * cutT; roll = 0.012 - 0.001 * cutT; punch = exp(-cutT / 2.5); wallOff = vec2(1.3, 0.9) * cutT; }
    else {
        cutT = f - 27.0;
        float u = ramp(f, 28.5, 42.0);
        float v = ramp(f, 40.0, 54.0);
        float pz = step(54.0, f) * (1.0 - exp(-max(f - 54.0, 0.0) / 1.6));
        c = vec2(368.0 + 180.0 * leanT(f - 3.0), mix(655.0, 520.0, u) - 10.0 * v - 14.0 * pz);
        vh = mix(412.0, 402.0, u) - 20.0 * v + 9.0 * gather - 42.0 * pz + 14.0 * ramp(f, 57.0, 72.0);
        roll = 0.006 * sin(f * 0.1) + 0.012 * jiggle(f, 54.0, 4.0, 6.0);
        punch = 0.0;
        wallOff = vec2(0.0);
    }
    vh *= 1.0 + 0.10 * punch;
    c += 2.0 * vec2(gradientNoise(vec2(f * 0.07, 1.0)), gradientNoise(vec2(f * 0.07, 9.0)));     // hand-held breath
    c += 3.5 * surge * vec2(sin(f * 2.1), cos(f * 2.7));
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    // ---- the ignition travels: the power lights at the hand and runs outward, colour follows a frame behind ----
    float hd = length(q - HC);
    float litA = lit * (1.0 - smoothstep(150.0 * (f - 27.0) - 110.0, 150.0 * (f - 27.0), hd));
    float flood = lit * (1.0 - smoothstep(150.0 * (f - 28.0) - 70.0, 150.0 * (f - 28.0), hd));

    // ---- the figure, part by part, each through its own pose; one even ink line on every silhouette ----
    vec2 pH = headPose(q, f);
    vec2 pB = bodyPose(q, f);
    vec2 pU = upperArmPose(q, f);
    vec2 pA = foreArmPose(q, f);
    vec2 pD = handPose(q, f);
    float dH = sdist(L_HEAD, pH), dB = sdist(L_BODY, pB), dU = sdist(L_ARM, pU), dA = sdist(L_ARM, pA), dD = sdist(L_HAND, pD);
    vec4 head = inked(paintLayer(L_HEAD, pH, e), dH, 1.0 - smoothstep(526.0, 538.0, pH.y), e);
    vec4 body = inked(paintLayer(L_BODY, pB, e), dB, 1.0, e);
    vec4 upper = paintLayer(L_ARM, pU, e);
    upper.rgb = mix(srgbToLinear(vec3(0.063, 0.063, 0.094)), upper.rgb, 0.15);      // the upper arm, in the forearm's shade
    upper = inked(upper, dU, 1.0, e);
    vec4 hand = inked(paintLayer(L_HAND, pD, e), dD, 1.0 - smoothstep(676.0, 690.0, pD.y), e);
    vec4 arm = inked(paintLayer(L_ARM, pA, e), dA, 1.0, e);
    float d = min(min(dH, dB), min(min(dU, dA), dD));
    // drawn: the cuff, a rounded two-tone lip that wraps the wrist (the trace ends the sleeve in a straight cut)
    float dCuff = min(sdSegment(pA, vec2(139.0, 687.0), vec2(163.0, 707.5)), sdSegment(pA, vec2(163.0, 707.5), vec2(190.0, 699.0))) - 3.4;
    dCuff += 1.2 * sin(pA.x * 0.21);
    vec4 cuff = celShape(dCuff, mix(vec3(0.22, 0.169, 0.376), vec3(0.075, 0.063, 0.106), smoothstep(158.0, 176.0, pA.x)), INK, 1.5, e);

    // ---- shock rings from the ignition (at the hand) and the surge (at his chest): they ripple the wall as they pass ----
    vec2 bq = q - BURST;
    float bl = max(length(bq), 1e-3);
    float ring1 = lit * exp(-pow((hd - 30.0 - 60.0 * (f - 27.5)) / 20.0, 2.0)) * exp(-max(f - 27.5, 0.0) / 4.5) * step(27.5, f);
    float ring2 = step(54.0, f) * exp(-pow((bl - 40.0 - 60.0 * (f - 54.0)) / 20.0, 2.0)) * exp(-max(f - 54.0, 0.0) / 4.5);
    float ring = ring1 + ring2;

    // ---- the wall: slides behind him, line boil on twos, the aura's pressure runs out through the ink, the surge
    // shakes the page; beyond the page's own width its mirror, dimmer ----
    vec2 qw = q + wallOff;
    float press = litA * (0.45 + 1.2 * surge + 0.8 * ignite);
    vec2 qb = qw + bq / bl * (7.0 * ring + 1.5 * press * sin(bl * 0.05 - f * 0.95) * exp(-bl / 600.0));
    qb += 2.6 * surge * vec2(sin(f * 3.1 + 1.0), cos(f * 2.3));
    float nb = floor(f / 2.0);
    qb += 0.55 * vec2(gradientNoise(q * 0.045 + nb * 7.3), gradientNoise(q * 0.045 + nb * 3.1 + 40.0));
    float beyond = max(max(-qb.x, qb.x - REF_SIZE.x), 0.0);
    qb.x = REF_SIZE.x - abs(mod(qb.x, 2.0 * REF_SIZE.x) - REF_SIZE.x);
    qb.x = clamp(qb.x, 0.5, REF_SIZE.x - 0.5);
    qb.y = clamp(qb.y, 0.5, REF_SIZE.y - 0.5);
    vec3 lin = paintLayer(L_BG, qb, e).rgb * mix(1.0, 0.55, smoothstep(0.0, 40.0, beyond));
    // the trace turned the art's deep-blue glow beside the hand and sleeve into ink blobs: that zone is redrawn as a
    // hatched panel corner, so it is page and not a hole while the arm is still down
    vec3 paper = srgbToLinear(vec3(0.722, 0.718, 0.714));
    float dRest = min(distAt(L_HAND, qw), distAt(L_ARM, qw));
    float hatch = smoothstep(0.5, 0.9, sin((qw.x + qw.y) * 0.95 + 3.0 * gradientNoise(qw * 0.03)))
                * smoothstep(-0.25, 0.25, gradientNoise(qw * 0.017 + 5.0) + 0.35 * (qw.y - 600.0) / 150.0);
    vec2 pb = abs(qw - vec2(170.0, 580.0)) - vec2(67.0, 133.0);          // a small inset panel with its own ink frame
    float dPanel = length(max(pb, 0.0)) + min(max(pb.x, pb.y), 0.0);
    float wPatch = max(fillAA(dPanel, e), (1.0 - smoothstep(22.0, 34.0, distAt(L_ARM, qw))) * (1.0 - smoothstep(250.0, 270.0, qw.x)) * step(700.0, qw.y));
    wPatch = max(wPatch, (1.0 - smoothstep(22.0, 34.0, dRest)) * (1.0 - smoothstep(250.0, 270.0, qw.x)) * step(0.0, dPanel));
    lin = mix(lin, paper * (1.0 - 0.72 * hatch), wPatch);
    lin = mix(lin, srgbToLinear(vec3(0.07)), fillAA(abs(dPanel) - 0.9, e));
    // before the ignition the wall is dim and a band of light crosses each cut
    float sBand = (q.x + 0.6 * q.y) - (c.x + 0.6 * c.y) + 260.0 - 62.0 * cutT;
    lin *= mix(0.78 + 0.34 * exp(-pow(sBand / 95.0, 2.0)), 1.0, litA);
    // each dark cut lands on a white frame: on the wall only, the figure stays a solid black shape
    lin += vec3(0.85) * exp(-cutT / 0.7) * (1.0 - lit);

    // ---- Six Eyes through the blindfold (drawn; they ride the head) ----
    vec3 cyan = srgbToLinear(vec3(0.42, 0.92, 1.00));
    float eOpen = ramp(f, 52.5, 56.0);
    float eAmt = 0.22 * ramp(f, 46.0, 53.0) * (0.6 + 0.4 * sin(f * 2.3)) + 1.9 * surge + 0.85 * ramp(f, 54.0, 57.0) * (0.9 + 0.1 * sin(t * 9.0));
    vec4 e1 = sixEye(pH, EYE_L, eOpen, 0.10);
    vec4 e2 = sixEye(pH, EYE_R, eOpen, -0.10);
    vec4 ey = e1 + e2;
    float streak = exp(-pow((pH.y - 489.5) / 1.1, 2.0)) * (exp(-abs(pH.x - EYE_L.x) / 20.0) + exp(-abs(pH.x - EYE_R.x) / 20.0));
    vec3 eyeLin = ey.rgb + srgbToLinear(vec3(0.10, 0.42, 1.00)) * 0.22 * ey.a + cyan * 0.30 * streak * eOpen;
    head.rgb += lit * eAmt * eyeLin + lit * (0.015 + 0.01 * sin(t * 5.0)) * cyan * ey.a;

    vec4 fig = head;
    fig = vec4(mix(fig.rgb, body.rgb, body.a), 1.0 - (1.0 - fig.a) * (1.0 - body.a));
    fig = vec4(mix(fig.rgb, upper.rgb, upper.a), 1.0 - (1.0 - fig.a) * (1.0 - upper.a));
    fig = vec4(mix(fig.rgb, hand.rgb, hand.a), 1.0 - (1.0 - fig.a) * (1.0 - hand.a));
    fig = vec4(mix(fig.rgb, arm.rgb, arm.a), 1.0 - (1.0 - fig.a) * (1.0 - arm.a));
    fig = vec4(mix(fig.rgb, cuff.rgb, cuff.a), 1.0 - (1.0 - fig.a) * (1.0 - cuff.a));

    // ---- aura on the posed silhouette ----
    float rush = 0.95 + 1.6 * surge + 0.8 * ignite;
    vec2 fq = vec2(q.x * 0.030, q.y * 0.022 + t * rush * 2.0);
    float lick = 0.5 * fbm(fq + 0.6 * vec2(fbm(fq * 0.6 + 7.0, 3), 0.0), 4);
    float fine = 0.5 * fbm(vec2(q.x * 0.09, q.y * 0.06 + t * 3.6), 3);
    float S = clamp((0.75 + 0.2 * sin(t * 3.4 + q.y * 0.01)) * (1.0 - 0.35 * gather) + 0.8 * surge + 0.6 * ignite, 0.0, 1.5);
    float out_ = max(d, 0.0);
    float reach = smoothstep(0.0, 14.0, out_);
    float dn = out_ - reach * (9.0 * lick + 3.5 * fine) * (0.4 + S) - 16.0 * max(surge, ignite) * reach;
    dn = max(dn, 0.0) / (0.85 + 0.95 * S);
    vec3 litPaper = mix(rampAt(dn, false), auraColor(dn) * 1.05, 0.88 * min(S, 1.0) * (1.0 - smoothstep(24.0, 50.0, dn)));
    // the glow spills over the nearest panels and its edge breathes with the aura (no fixed ring around him)
    float spillD = max(out_ - reach * 26.0 * (lick + 0.4 * fine), 0.0) / (0.55 + 0.75 * S);
    float k = litA * clamp(0.50 + 0.80 * S, 0.0, 1.0) * min(pulse, 1.25) * (1.0 - smoothstep(34.0, 66.0, spillD));
    float darkness = 1.0 - smoothstep(0.0, 0.35, luminance(lin) / luminance(paper));
    lin *= mix(vec3(1.0), litPaper / paper, clamp(k, 0.0, 1.0));
    lin += rampAt(min(dn, 17.0), true) * darkness * k * (1.0 - smoothstep(6.0, 44.0, dn)) * 0.9;     // ink under the glow: one smooth fall-off
    lin += cyan * litA * pulse * (0.12 + 0.50 * S) * exp(-dn / 5.0);
    lin += cyan * ring * 0.45;
    // in the dark a glint of the wall's light climbs his outline in every cut; from 20 the power crawls on it
    float yb = c.y + vh * (0.75 - 0.17 * cutT);
    float glint = (1.0 - lit) * exp(-pow((q.y + 0.35 * (q.x - c.x) - yb) / (0.13 * vh), 2.0));
    vec3 rimCol = mix(vec3(0.55), cyan, 0.45);
    float crawl = (1.0 - lit) * ramp(f, 20.0, 27.0) * (0.55 + 0.45 * sin(f * 2.6 + q.y * 0.05));
    lin += cyan * crawl * 0.5 * exp(-out_ / (3.0 + 4.0 * lick + 2.0)) + rimCol * glint * 0.30 * exp(-out_ / 3.0);

    // speed lines: ink and light thrown outward on the surge, a shorter burst from the hand at the ignition
    float nl = 17.0 * floor(f / 2.0);
    float sAmp = step(54.0, f) * exp(-max(f - 54.0, 0.0) / 4.5);
    float iAmp = step(27.5, f) * exp(-max(f - 27.5, 0.0) / 2.5);
    float slDark = sAmp * speedLines(bq, 70.0 * max(f - 54.0, 0.0), nl) + 0.8 * iAmp * speedLines(q - HC, 110.0 * max(f - 27.5, 0.0) - 60.0, nl + 5.0);
    float slLite = sAmp * speedLines(bq, 70.0 * max(f - 54.0, 0.0), nl + 400.0) + 0.6 * iAmp * speedLines(q - HC, 110.0 * max(f - 27.5, 0.0) - 60.0, nl + 405.0);
    lin = mix(lin, srgbToLinear(INK), clamp(0.9 * slDark, 0.0, 1.0));
    lin += cyan * 1.3 * slLite;

    // motes: rise past him, rush at the surge
    vec2 mp = vec2(q.x, q.y + t * 52.0 + 70.0 * (1.0 - exp(-max(f - 54.0, 0.0) / 6.0))) / 46.0;
    vec2 cid = floor(mp);
    vec3 rnd = hash32(cid + 17.0);
    vec2 mo = mp - cid - 0.2 - 0.6 * rnd.xy;
    mo.y /= 1.0 + 2.5 * surge;
    float moteR = 0.018 + 0.035 * rnd.z;
    lin += cyan * litA * 0.9 * exp(-dot(mo, mo) / (moteR * moteR)) * step(0.55, rnd.x) * exp(-out_ / 34.0) * (0.5 + 0.5 * sin(t * 6.0 + 6.0 * rnd.y));
    // the spark at his fingers, behind the black hand
    lin += cyan * 1.5 * lit * exp(-max(f - 27.0, 0.0) / 1.5) * exp(-hd * hd / (2.0 * 95.0 * 95.0));

    // ---- the figure: a solid black shape until the colour reaches each part ----
    vec3 figLin = mix(fig.rgb * 0.004 + srgbToLinear(vec3(0.0, 0.004, 0.02)), fig.rgb, flood);
    figLin += cyan * crawl * 0.6 * exp(-abs(d) / 2.2) + rimCol * glint * 0.55 * exp(-abs(d) / 1.8);
    figLin += cyan * 0.10 * (surge + 0.7 * ignite) * exp(-abs(d) / 5.0) * flood;            // the burst rims him
    lin = over(lin, vec4(figLin, fig.a));

    // the surge lands on a cyan frame
    lin += cyan * 0.55 * step(54.0, f) * exp(-max(f - 54.0, 0.0) / 1.3);
    return lin;
}
