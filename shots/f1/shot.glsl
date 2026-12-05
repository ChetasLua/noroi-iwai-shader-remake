// f1  [noroi]  SUKUNA praying, out of the ink (provided image 6).
// 0-18: the figure spreads out of black ink from the hands. 0, 9, 18, 27: the four eyes behind slit open, one a beat.
// 36: the fingers re-lock (snap + one white frame). 54: the head lifts, red blooms. Beats are 9 frames.
// Rig and acting plan: RIG.md. Parts: body, head, arml, armr (whole = silhouette for the rim light only).

#define SHOT_GRAIN 0.03
#define SHOT_VIGNETTE 0.38

const vec2 NECK = vec2(545.0, 1300.0);
const vec2 FACE_C = vec2(545.0, 1190.0);
const vec2 FACE_R = vec2(122.0, 138.0);
const vec2 HAIR_ROOT = vec2(545.0, 1085.0);
const vec2 HANDS = vec2(543.0, 1380.0);
const vec2 LEANC = vec2(540.0, 1700.0);
const vec2 ELB_L = vec2(240.0, 1970.0);
const vec2 ELB_R = vec2(752.0, 1940.0);
const vec2 WR_L = vec2(452.0, 1530.0);
const vec2 WR_R = vec2(642.0, 1530.0);
const vec2 KN_L = vec2(492.0, 1338.0);
const vec2 KN_R = vec2(598.0, 1338.0);
const vec2 TIP = vec2(543.0, 1208.0);
const vec2 EYE_L = vec2(485.0, 1180.5);
const vec2 EYE_R = vec2(607.5, 1175.0);

const vec3 SKIN = vec3(0.918, 0.835, 0.784);
const vec3 SHADE = vec3(0.772, 0.698, 0.702);
const vec3 DEEP = vec3(0.408, 0.325, 0.325);
const vec3 INK = vec3(0.024, 0.008, 0.012);

// The four eyes of the mass behind him: pupil, long axis, half length. Order = the beat they open on.
const vec2 EC[4] = vec2[4](vec2(255.0, 680.0), vec2(810.0, 740.0), vec2(255.0, 350.0), vec2(815.0, 390.0));
const vec2 EA[4] = vec2[4](vec2(0.67, 0.745), vec2(-0.74, 0.67), vec2(0.59, 0.81), vec2(-0.61, 0.79));
const float EL[4] = float[4](250.0, 250.0, 300.0, 300.0);

vec3 BLOOD() { return srgbToLinear(vec3(0.78, 0.05, 0.07)); }
vec3 BONE() { return srgbToLinear(vec3(0.93, 0.90, 0.82)); }

// Black, bone white, blood red only: skin and paper go to bone, every red goes to one blood hue.
vec3 grade(vec3 c) {
    float l = luminance(c);
    float s = (c.r - max(c.g, c.b)) / max(c.r, 1e-3);
    float k = smoothstep(0.42, 0.78, s);
    vec3 bone = BONE() * min(l / 0.80, 1.12);
    vec3 red = vec3(c.r, 0.055 * c.r, 0.075 * c.r) * 1.08;
    return mix(bone, red, k);
}

// ---- own deformers with a fixed sign: a > 0 turns the drawing clockwise on screen (a point above the pivot goes right)
vec2 rotA(vec2 p, vec2 c, float a) {
    float s = sin(a), k = cos(a);
    vec2 d = p - c;
    return c + vec2(k * d.x + s * d.y, -s * d.x + k * d.y);
}
vec2 bendA(vec2 q, vec2 joint, vec2 dir, float ang, float soft) {
    vec2 n = normalize(dir);
    vec2 p = q;
    for (int i = 0; i < 4; i++) {
        float w = smoothstep(-0.5 * soft, 0.5 * soft, dot(p - joint, n));
        p = rotA(q, joint, ang * w);
    }
    return p;
}
// the trace left a few red specks on him: the art is ink and paper, so they go grey
vec3 deRed(vec3 c) { float rs = (c.r - max(c.g, c.b)) / max(c.r, 1e-3); return mix(c, vec3(luminance(c)), smoothstep(0.25, 0.45, rs)); }
float stroke(vec2 p, vec2 a, vec2 b, float w, float e) { return fillAA(sdSegment(p, a, b) - 0.5 * w, e); }

// ---- timing curves, all functions of time so that what follows can call them LATE ----
float hit(float x, float rise, float decay) { return x <= 0.0 ? 0.0 : (1.0 - exp(-x / rise)) * exp(-x / decay); }
// wind off the opening eyes: the left ones blow right (+), the right ones blow left
float gust(float tt) {
    return hit(tt, 1.2, 5.0) - 0.9 * hit(tt - 9.0, 1.2, 5.5) + 1.1 * hit(tt - 18.0, 1.0, 6.0) - 1.25 * hit(tt - 27.0, 1.0, 5.0)
         + 0.8 * hit(tt - 54.0, 1.0, 7.0) * sin((tt - 54.0) * 0.55);
}
float deepIn(float tt) { return ramp(tt, 26.0, 34.0) * (1.0 - ramp(tt, 35.6, 41.0)); }
float breath(float tt) {
    float b = 0.5 - 0.5 * cos(6.2831853 * (tt / 29.0 + 0.05 * sin(tt * 0.13)) + 0.6);
    return 0.8 * b * sqrt(b) + 1.5 * deepIn(tt) - 0.5 * hit(tt - 36.5, 1.0, 6.0) + 0.9 * ramp(tt, 50.0, 58.0);
}
// hands: 0 locked .. 1 parted. They part on the inhale and are slammed shut exactly on 36.
float handOpen(float tt) {
    float o = ramp(tt, 28.0, 32.4) + 0.10 * ramp(tt, 32.4, 34.6);
    float c = clamp((tt - 34.6) / 1.4, 0.0, 1.0);
    float x = tt - 36.0;
    return tt < 36.0 ? o * (1.0 - c) : -0.30 * exp(-x / 1.6) * cos(x * 1.9);
}
float clapHit(float tt) { return hit(tt - 36.0, 0.5, 3.2); }
// head: +1 bowed (as he starts), 0 as drawn, negative lifted
float headBow(float tt) {
    float b = 1.0 - 0.45 * ramp(tt, 6.0, 30.0);
    b -= 0.30 * ramp(tt, 27.0, 34.0);
    b += 1.25 * hit(tt - 36.6, 0.8, 4.5);
    b += 0.15 * ramp(tt, 42.0, 47.0) + 0.55 * ramp(tt, 47.0, 49.4);
    b -= 3.05 * ramp(tt, 49.4, 55.0);
    b -= 0.70 * hit(tt - 54.2, 1.2, 3.5);
    b += 0.12 * sin(tt * 0.31) * ramp(tt, 58.0, 64.0);
    return b;
}
float headRoll(float tt) {
    return 0.028 * sin(tt * 0.21 + 1.0) + 0.010 * sin(tt * 0.53 + 2.0) + 0.012 * gust(tt - 2.5) - 0.016 * hit(tt - 37.2, 0.8, 4.0) + 0.050 * ramp(tt, 50.4, 56.0) - 0.030 * ramp(tt, 47.0, 49.4) * (1.0 - ramp(tt, 49.4, 53.0)) + 0.016 * jiggle(tt, 55.5, 1.6, 4.0);
}
float leanS(float tt) { return 1.0 + 0.010 * deepIn(tt) - 0.012 * hit(tt - 36.0, 0.6, 4.0) + 0.026 * ramp(tt, 51.5, 57.0) + 0.006 * jiggle(tt, 57.0, 1.4, 4.0); }
float eyeOpen(float tt) {
    float crack = 0.22 * ramp(tt, 49.5, 53.0);
    float o = spring(tt, 53.8, 2.2, 9.0);
    float bl = smoothstep(63.7, 64.5, tt) * (1.0 - smoothstep(65.2, 66.0, tt));
    return (mix(crack, 1.0, o) - 0.30 * snap(tt, 58.5, 3.0) * step(53.8, tt)) * (1.0 - bl);
}

// ---- poses (inverse maps) ----
vec2 bodyPose(vec2 q, float f, float t) {
    vec2 p = LEANC + (q - LEANC) / leanS(f - 1.5);
    float up = 1.0 - smoothstep(1300.0, 1900.0, q.y);
    p.y += 11.0 * breath(f - 1.0) * up;
    float sL = boxMask(q, vec2(-300.0, 1300.0), vec2(400.0, 1760.0), 280.0);
    float sR = boxMask(q, vec2(690.0, 1300.0), vec2(1400.0, 1760.0), 280.0);
    float shL = 7.0 * breath(f - 3.0) + 4.0 * deepIn(f - 0.8) - 13.0 * hit(f - 36.5, 0.7, 5.0) + 3.0 * jiggle(f, 38.0, 1.5, 4.0) + 7.0 * ramp(f, 52.0, 57.5) + 2.0 * jiggle(f, 57.5, 1.2, 4.0);
    float shR = 6.0 * breath(f - 4.2) + 3.0 * deepIn(f - 1.6) - 10.0 * hit(f - 37.1, 0.7, 6.0) - 2.5 * jiggle(f, 38.6, 1.3, 4.0) - 4.0 * ramp(f, 53.0, 58.5);
    p.y += shL * sL + shR * sR;
    // scarf: pushed by the gusts, slumps and rings after the clap
    float wS = ellipseMask(q, vec2(540.0, 1345.0), vec2(275.0, 128.0), 70.0);
    float nS = valueNoise(q * 0.018);
    p.y += 5.0 * breath(f - 2.2) * wS * (q.y - 1345.0) / 128.0;              // the scarf fills and rolls on the breath
    p.x -= 4.0 * breath(f - 2.8) * wS * clamp((q.x - 540.0) / 275.0, -1.0, 1.0);
    // lapels open on the inhale, close on the exhale (late)
    float wLp = smoothstep(1440.0, 1520.0, q.y) * (1.0 - smoothstep(120.0, 330.0, abs(q.x - 540.0)));
    p.x -= sign(q.x - 540.0) * (4.5 * breath(f - 3.5) + 3.0 * jiggle(f, 38.0, 1.8, 4.5)) * wLp;
    p.x -= 7.0 * gust(f - 4.5 - 2.0 * nS) * wS * (0.4 + 0.8 * nS);
    p.y -= 9.0 * jiggle(f, 37.4, 2.6, 5.0) * wS;
    // sleeves: late, bigger, puff outward after the clap
    float side = q.x < 540.0 ? -1.0 : 1.0;
    float wSl = smoothstep(150.0, 340.0, abs(q.x - 540.0)) * smoothstep(1380.0, 1540.0, q.y);
    p.x -= (9.0 * gust(f - 7.0 - side) + side * 7.0 * jiggle(f, 38.4 + 0.5 * side, 2.1, 4.5)) * wSl;
    p.y -= 4.0 * jiggle(f, 38.0, 1.9, 4.0) * wSl;
    // cloth never quite rests
    float robe = smoothstep(1330.0, 1450.0, q.y);
    p += 1.5 * robe * vec2(fbm(q * 0.007 + vec2(t * 0.5, 0.0), 2), fbm(q * 0.007 + vec2(3.0, -t * 0.4), 2)) * (0.6 + abs(gust(f - 6.0)));
    return p;
}

// everything riding on the chest starts from this
vec2 chest(vec2 q, float f, float k) {
    vec2 p = LEANC + (q - LEANC) / leanS(f - 1.5);
    p.y += 11.0 * breath(f - 1.0) * k;
    return p;
}

// head: returns the source position for the face (features slid); hair and brows are added by headFinish
vec2 headPose(vec2 q, float f) {
    vec2 p = chest(q, f, 0.95);
    float b = headBow(f);
    p.y -= 10.0 * b;
    p = rotA(p, NECK, headRoll(f));
    p.y = NECK.y + (p.y - NECK.y) / (1.0 - 0.022 * b);
    p = slide(p, FACE_C, FACE_R, vec2(80.0 * headRoll(f), 6.5 * b));
    return p;
}
vec2 headFinish(vec2 p, float f, float t) {
    // brows: twitch as each eye opens behind him, knit before the clap and before he looks, lift when he does
    float knit = 0.9 * hit(f - 0.5, 0.8, 3.0) + 0.7 * hit(f - 9.5, 0.8, 3.0) + 0.8 * hit(f - 18.5, 0.8, 3.0) + 2.4 * ramp(f, 28.0, 35.0) * (1.0 - ramp(f, 37.0, 42.0))
               + 2.2 * ramp(f, 45.0, 52.0) - 5.2 * spring(f, 53.6, 1.8, 7.0) + 2.6 * ramp(f, 58.0, 66.0);
    p = slide(p, vec2(490.0, 1160.0), vec2(48.0, 17.0), vec2(1.2 * knit * 0.5, knit));
    p = slide(p, vec2(602.0, 1158.0), vec2(50.0, 17.0), vec2(-1.2 * knit * 0.5, 0.85 * knit));
    // hair: every spike has its own delay and reach
    vec2 r = p - HAIR_ROOT;
    float k = length((p - vec2(545.0, 1200.0)) / vec2(118.0, 135.0));
    float w = smoothstep(0.95, 1.30, k) * (1.0 - smoothstep(1090.0, 1165.0, p.y));
    if (w > 0.0) {
        float sec = atan(r.x, max(-r.y, 1.0));
        float n = valueNoise(vec2(sec * 3.3 + 4.0, 1.7));
        float dl = 3.0 + 4.0 * n;
        float ang = 0.085 * gust(f - dl) * (0.5 + 0.9 * n) + 0.020 * sin(t * 2.3 + sec * 4.0 + 6.0 * n)
                  + 0.055 * jiggle(f, 37.2 + 2.0 * n, 2.8, 5.0) * sign(sec) + 0.8 * (headRoll(f - dl) - headRoll(f))
                  + 0.035 * (headBow(f - dl) - headBow(f)) * sign(sec) + 0.040 * jiggle(f, 56.0 + 2.5 * n, 1.9, 4.5) * sign(sec);
        float kk = clamp(length(r) / 190.0, 0.0, 1.0);
        vec2 ps = rotA(p, HAIR_ROOT, ang * kk * kk);
        float lag = clamp(headBow(f - dl) - headBow(f), -3.0, 3.0);
        ps = HAIR_ROOT + (ps - HAIR_ROOT) / (1.0 - 0.075 * lag);
        p = mix(p, ps, w);
    }
    return p;
}

// one arm with its hand: sd = -1 left (screen), +1 right. The forearm (with its wrist band) stays rigid and only
// turns about the elbow; the hand turns at the wrist joint just above the band, so the lock opens at the fingertips.
const vec2 WJ_L = vec2(490.0, 1478.0);
const vec2 WJ_R = vec2(622.0, 1478.0);
vec2 armPose(vec2 q, float f, float t, float sd) {
    float op = handOpen(f);
    float ch = clapHit(f);
    float press = hit(f - 0.3, 0.8, 3.0) + hit(f - 9.3, 0.8, 3.0) + hit(f - 18.3, 0.8, 3.0) + hit(f - 27.2, 0.8, 2.0);
    float rise = ramp(f, 50.2, 56.0) + 0.20 * jiggle(f, 56.0, 1.3, 4.0);   // the hands go up one frame after the chin
    float antic = ramp(f, 32.4, 34.6) * (1.0 - step(34.6, f));             // drift a hair lower in the held-open pose
    float squeeze = ramp(f, 61.0, 65.5) * (1.0 - ramp(f, 66.5, 71.5));
    vec2 p = chest(q, f, 0.6);
    float lift = 5.0 * max(op, 0.0) - 4.0 * antic - 8.0 * ch + 2.0 * press + 20.0 * rise - 3.0 * ramp(f, 47.0, 49.4) + 2.0 * squeeze;
    p.y += lift;
    vec2 elb = sd < 0.0 ? ELB_L : ELB_R;
    vec2 wj = sd < 0.0 ? WJ_L : WJ_R;
    vec2 kn = sd < 0.0 ? KN_L : KN_R;
    // elbow: kicks out on the impact and comes back; forearm stays straight
    float kick = hit(f - 36.0, 0.4, 2.6);
    p = rotA(p, elb, 0.004 * gust(f - 3.0) + sd * 0.004 * rise + sd * 0.016 * max(op, 0.0) - sd * 0.014 * kick);
    // hand at the wrist: open turns the fingertips apart, negative = pressed past the lock
    vec2 hd = normalize(TIP - wj);
    float aH = sd * (0.050 * op + 0.010 * press - 0.008 * squeeze);
    p = bendA(p, wj, hd, aH, 16.0);
    // index finger: rubs against the other
    float rub = sd < 0.0 ? 0.014 * sin(f * 0.37 + 0.5) : -0.011 * sin(f * 0.29 + 2.1);
    float aIx = rub * (1.0 - 0.8 * ramp(f, 30.0, 33.0) * (1.0 - ramp(f, 37.0, 40.0))) - sd * 0.020 * kick;
    p = bendA(p, kn, vec2(-sd * 0.34, -0.94), aIx, 18.0);
    return p;
}

// The face under the fingers, which the art never shows: nose tip, shut mouth with the smirk, chin.
vec3 facePatch(vec3 col, vec2 p, float e) {
    float dH = min(layerDist(L_ARML, p), layerDist(L_ARMR, p));
    float reg = fillAA(dH - 1.0, 2.0);
    if (reg <= 0.0) return col;
    // nose bridge: lit ridge down the middle, soft shade on both sides (more on its left, away from the light)
    float ax = p.x - 543.0 + 0.10 * (p.y - 1200.0);
    vec3 c = mix(SKIN, SHADE, smoothstep(5.0, 22.0, ax < 0.0 ? -1.3 * ax : ax));
    float inV = fillAA((p.x < 543.0 ? 543.0 - p.x : 1.18 * (p.x - 543.0)) - 0.40 * (p.y - 1258.0) - 6.0 * fbm(p * 0.05, 2), 3.0);                  // between the fingers it is dark
    c = mix(c, INK, inV);
    // nose: the bridge line on its shaded side and the nostril wing, in the art's thin ink
    float nl = stroke(p, vec2(535.0, 1196.0), vec2(529.0, 1221.0), 1.6, 1.2);
    float nw = fillAA(abs(length((p - vec2(536.0, 1222.0)) * vec2(1.0, 1.6)) - 8.0) - 0.9, 1.2) * step(p.x, 541.0) * step(1219.0, p.y);
    c = mix(c, INK, max(nl, nw));
    c = mix(c, DEEP, 0.55 * fillAA(length((p - vec2(531.0, 1227.0)) * vec2(1.0, 1.8)) - 4.0, 1.5));
    return mix(col, srgbToLinear(c), reg);
}

// His own eye, opened under the heavy lash line the art already has. c = middle of the shut lash line, hw = half
// width, slope = the line's dy/dx, open 0 (art untouched) .. 1, look = iris offset in px.
vec3 drawEye(vec3 col, vec2 p, vec2 c, float hw, float slope, float open, vec2 look, float slit, float e) {
    if (open < 0.02) return col;
    vec2 d = p - c;
    float u = d.x;
    float v = d.y - slope * d.x;
    float au = abs(u) / hw;
    if (au > 1.3 || v < -9.0 || v > 22.0) return col;
    float arch = pow(max(1.0 - au * au, 0.0), 0.7);
    float vb = 11.5 * open * arch + 0.6;
    float vt = -1.6 * arch * min(open, 1.0);
    float inside = fillAA(max(vt - v, v - vb), e) * step(au, 1.0);
    vec3 eye = mix(vec3(0.95, 0.92, 0.89), SHADE, 1.0 - smoothstep(vt + 1.5, vt + 5.0, v));
    vec2 ic = vec2(look.x, 5.3 + look.y);
    float ri = length(vec2(u, v) - ic);
    vec3 iris = mix(vec3(0.80, 0.07, 0.08), vec3(0.30, 0.02, 0.03), smoothstep(4.6, 6.4, ri));
    eye = mix(eye, iris, fillAA(ri - 7.0, e));
    eye = mix(eye, INK, fillAA(max(abs(u - ic.x) - slit, abs(v - ic.y) - 4.3), e));
    eye = mix(eye, vec3(1.0), fillAA(length(vec2(u, v) - ic - vec2(-3.0, -2.2)) - 1.2, e));
    vec3 outc = mix(col, srgbToLinear(eye), inside);
    float lashW = 1.4 + 1.3 * arch;
    float lash = fillAA(abs(v - vt + 0.6) - lashW, e) * (1.0 - smoothstep(1.02, 1.18, au));
    float low = fillAA(abs(v - vb) - 0.55, e) * (1.0 - smoothstep(0.55, 0.95, au)) * smoothstep(0.25, 0.6, open);
    outc = mix(outc, srgbToLinear(INK), max(lash, 0.8 * low) * smoothstep(0.02, 0.12, open));
    return outc;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    vec3 blood = BLOOD();
    vec3 bone = BONE();

    // ---- beats ----
    float xs = f - 36.0;
    float ch = clapHit(f);
    float flash = step(0.0, xs) * exp(-max(xs, 0.0) / 0.7);
    float xu = f - 54.0;
    float bloom = step(0.0, xu) * exp(-max(xu, 0.0) / 10.0);
    float eo = eyeOpen(f);

    // ---- camera: near-locked on hands + face, one slow push over the whole shot, a small tilt with the head
    //      when he looks up, a short jolt on the slam. Hand-held drift throughout. ----
    vec2 c = vec2(540.0, mix(1282.0, 1258.0, ramp(f, 0.0, 44.0)));
    c.y = mix(c.y, 1228.0, ramp(f, 50.0, 58.0));
    float vh = 708.0 - 46.0 * (f / 72.0);
    vh *= 1.0 - 0.025 * hit(xs, 0.5, 4.5);
    c += vec2(4.0 * fbm(vec2(t * 0.55, 3.0), 2), 3.0 * fbm(vec2(7.0, t * 0.6), 2));
    c += (4.0 * ch + 1.5 * bloom) * vec2(sin(f * 2.3), cos(f * 2.9));
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.006 * sin(t * 0.7) + 0.010 * ch * sin(f * 1.9), e);

    // ---- the mass behind him, lowered so the eyes sit round his head; it trails the camera ----
    float off = 478.0 + 0.30 * (c.y - 1150.0);
    vec2 pb = vec2(540.0 + (q.x - 540.0) / 1.2, q.y - off);
    // the clap sends a ring through it
    vec2 rc = pb - vec2(540.0, HANDS.y - off);
    float rl = max(length(rc), 1.0);
    float ringR = 60.0 + 85.0 * max(xs, 0.0);
    float ring = step(0.0, xs) * exp(-((rl - ringR) / 46.0) * ((rl - ringR) / 46.0)) * exp(-max(xs, 0.0) / 7.0);
    pb -= rc / rl * 70.0 * ring;
    // the tendrils lick like flame: each side on its own clock, more toward the tips, a flare as each eye opens
    {
        vec2 root = vec2(540.0, 930.0);
        vec2 rr0 = pb - root;
        float kk = clamp(length(rr0) / 900.0, 0.0, 1.0);
        float sd = rr0.x < 0.0 ? -1.0 : 1.0;
        float sw = 0.020 * sin(t * (1.6 + 0.3 * sd) + kk * 3.0 + sd) + 0.030 * fbm(vec2(atan(rr0.x, max(-rr0.y, 1.0)) * 2.0, t * 0.45), 2)
                 + 0.018 * gust(f - 2.0);
        pb = rotA(pb, root, sw * kk * (0.4 + kk));
        float flare = hit(f, 1.0, 4.0) + hit(f - 9.0, 1.0, 4.0) + hit(f - 18.0, 1.0, 4.0) + hit(f - 27.0, 1.0, 4.0) + 1.6 * hit(xu, 1.0, 6.0) + 2.2 * hit(xs, 0.6, 4.0);
        pb = root + (pb - root) / (1.0 + 0.030 * flare * kk);
        // they rise and flex with him as he lifts his head (late toward the tips)
        float up = ramp(f - 2.0 * kk, 50.0, 57.0) + 0.3 * jiggle(f - 2.0 * kk, 57.0, 1.4, 3.5);
        pb.y += 45.0 * up * kk;
        pb = rotA(pb, root, 0.025 * up * kk * sd);
    }
    float beyond = max(max(-pb.x, pb.x - REF_SIZE.x), 0.0);
    pb.x = REF_SIZE.x - abs(mod(pb.x, 2.0 * REF_SIZE.x) - REF_SIZE.x);
    vec2 wob = 3.0 * vec2(fbm(pb * 0.006 + vec2(0.0, t * 0.35), 2), fbm(pb * 0.006 + vec2(7.0, -t * 0.3), 2));
    vec2 pbs = pb + wob;

    // eyes: each a slit that opens across its long axis, then keeps widening until the whole mass is uncovered.
    // Each pupil swells as it opens, darts about on its own clock, and all four fix on him when he looks up.
    float reveal = 0.0, glow = 0.0, rim = 0.0, pulseSum = 0.0;
    float lidInk = 0.0, slitGlow = 0.0, irisA = 0.0, pupA = 0.0, hiA = 0.0;
    float en = 14.0 * fbm(pb * 0.035, 3) + 5.0 * fbm(pb * 0.12, 2);
    for (int i = 0; i < 4; i++) {
        float xe = f - 9.0 * float(i);
        // shut: one dark seam with a faint red crack, visible from the start, nothing else of the eye
        {
            vec2 r0 = pb - EC[i];
            float u0 = dot(r0, EA[i]);
            float v0 = dot(r0, vec2(-EA[i].y, EA[i].x));
            float ln = max(1.0 - (u0 / (EL[i] * 0.62)) * (u0 / (EL[i] * 0.62)), 0.0);
            float seam = fillAA(abs(v0 + 3.0 * sin(u0 * 0.02)) - 2.6 * sqrt(ln), 1.5) * step(0.001, ln);
            float shut = 1.0 - step(0.0, xe);
            lidInk = max(lidInk, seam * shut);
            slitGlow += shut * (0.25 + 0.75 * smoothstep(-4.0, 0.0, xe)) * exp(-abs(v0) / 4.0) * sqrt(ln);
        }
        if (xe < -4.0) continue;
        float fi = float(i);
        float xo = max(xe, 0.0);
        float on = step(0.0, xe);
        float pre = smoothstep(-4.0, -0.5, xe) * (1.0 - smoothstep(0.0, 3.0, xe));
        float per = 6.0 + 1.7 * fi;
        float sk = (f + 3.1 * fi) / per;
        vec2 la = hash32(vec2(floor(sk), fi + 2.0)).xy - 0.5;
        vec2 lb = hash32(vec2(floor(sk) + 1.0, fi + 2.0)).xy - 0.5;
        vec2 look = 30.0 * mix(la, lb, smoothstep(0.72, 1.0, fract(sk)));
        vec2 toHim = 17.0 * normalize(vec2(540.0, 650.0) - EC[i]);
        look = mix(toHim, look, smoothstep(5.0, 10.0, xo));
        look = mix(look, toHim, snap(f, 52.0 + 0.6 * fi, 4.0));
        float dil = 1.0 + 0.55 * hit(xo, 0.8, 4.0) - 0.28 * ramp(f, 53.0, 56.0);
        float wP = ellipseMask(pbs, EC[i], vec2(62.0, 62.0), 40.0);
        pbs = slide(pbs, EC[i], vec2(78.0, 78.0), look);
        pbs = stretch(pbs, EC[i] + look, vec2(dil), wP);

        // hard ease-out over ~4 output frames, one frame wide past open, then settle
        float xn = clamp(xo / 3.4, 0.0, 1.0);
        float o = on * ((1.0 - (1.0 - xn) * (1.0 - xn) * (1.0 - xn)) + 0.14 * bump(f, 9.0 * fi + 3.0, 2.2));
        float late = ramp(f, 30.0 + 2.0 * fi, 50.0);
        vec2 r = pb - EC[i];
        float u = dot(r, EA[i]);
        float v = dot(r, vec2(-EA[i].y, EA[i].x));
        float Lh = EL[i] + 900.0 * late;
        float lens = max(1.0 - (u / Lh) * (u / Lh), 0.0);
        float lensE = max(1.0 - (u / (EL[i] * 0.62)) * (u / (EL[i] * 0.62)), 0.0);
        float wEye = 120.0 * o * pow(lensE, 0.75);
        float w = max(wEye, 620.0 * late * lens);
        float edge = abs(v) - w + en * (0.15 + late);
        float inEye = on * (1.0 - smoothstep(-2.0, 2.0, abs(v) - wEye)) * step(0.001, lensE);
        reveal = max(reveal, on * (1.0 - smoothstep(-5.0, 5.0, edge)));
        // the lids: heavy ink along the almond, thinning to the corners, fading once the whole mass opens
        float lidW = (3.0 + 5.0 * sqrt(lensE)) * (1.0 - late);
        lidInk = max(lidInk, on * fillAA(abs(abs(v) - wEye) - lidW, 1.5) * step(0.001, lensE));
        // iris and pupil, drawn, under the lids; they roll toward him
        float ri = length(pb - EC[i] - look);
        irisA = max(irisA, inEye * fillAA(ri - 40.0 * dil, 1.5));
        pupA = max(pupA, inEye * fillAA(ri - 17.0 * dil, 1.5));
        hiA = max(hiA, inEye * fillAA(length(pb - EC[i] - look + vec2(12.0, 13.0)) - 5.0, 1.2));
        float pulse = on * exp(-xo / 5.0) + 0.4 * pre;
        float dseg = length(vec2(max(abs(u) - EL[i], 0.0), v));
        glow += pulse * exp(-dseg / 110.0);
        rim += on * exp(-xo / 5.0) * exp(-abs(edge) / 5.0) * step(0.02, lens);
        rim += 1.6 * pre * exp(-abs(v + 0.3 * en) / 3.0) * smoothstep(0.0, 0.15, lens);
        pulseSum += pulse;
    }
    pbs = clamp(pbs, vec2(0.5), REF_SIZE - 0.5);
    vec3 bg = grade(paintLayer(L_BG, pbs, e).rgb);
    reveal = max(reveal, ramp(f, 34.0, 50.0));
    float sideDim = mix(1.0, 0.10, smoothstep(0.0, 60.0, beyond));
    vec3 lin = bg * mix(0.035, 1.0, reveal) * sideDim * (1.0 + 0.55 * bloom + 0.5 * ring);
    lin += blood * (0.55 * glow * mix(0.35, 1.0, reveal) + 1.3 * rim + 0.5 * ring + 0.9 * slitGlow) * sideDim;
    lin = mix(lin, blood * 0.22 * sideDim, irisA);
    lin = mix(lin, vec3(0.003, 0.001, 0.001), max(pupA, lidInk));
    lin = mix(lin, blood * 1.6 * sideDim, hiA * (1.0 - lidInk));

    // ink drips running down the wall (they jump on the clap)
    {
        float cw = 34.0;
        float ci = floor(pb.x / cw);
        vec3 rd = hash32(vec2(ci, 3.0));
        float cx = (ci + 0.25 + 0.5 * rd.x) * cw;
        float head = mod(120.0 + 1500.0 * rd.y + t * (70.0 + 120.0 * rd.z) + 40.0 * rd.x * (1.0 - exp(-max(xs, 0.0) / 2.0)), 2300.0) - 150.0;
        float wd = 1.6 + 2.6 * rd.z;
        float body = (1.0 - smoothstep(wd * 0.5, wd * 0.5 + 1.2, abs(pb.x - cx))) * step(pb.y, head) * smoothstep(head - 420.0, head - 60.0, pb.y);
        float drop = 1.0 - smoothstep(wd, wd + 1.2, length((pb - vec2(cx, head)) * vec2(1.0, 0.6)));
        lin *= 1.0 - 0.92 * step(0.45, rd.x) * max(body, drop);
    }

    // ---- the figure ----
    vec2 pB = bodyPose(q, f, t);
    vec2 pF = headPose(q, f);
    vec2 pH = headFinish(pF, f, t);
    vec2 pL = armPose(q, f, t, -1.0);
    vec2 pR = armPose(q, f, t, 1.0);

    vec4 body = paintLayer(L_BODY, pB, e);
    vec3 gapC = mix(INK, DEEP * 0.55, smoothstep(0.05, 0.45, fbm(pB * vec2(0.020, 0.045) + vec2(pB.x < 543.0 ? 0.0 : 5.3, 0.0), 2)) * (pB.x < 543.0 ? 1.0 : 0.6));
    body.rgb = mix(body.rgb, srgbToLinear(gapC), fillAA(min(layerDist(L_ARML, pB), layerDist(L_ARMR, pB)) - 0.5, 2.0));   // the chest the arms uncover is in their shade
    body.rgb = deRed(body.rgb);
    vec4 head = paintLayer(L_HEAD, pH, e);
    if (head.a > 0.0) {
        head.rgb = deRed(head.rgb);
        head.rgb = facePatch(head.rgb, pF, e);
        // eyes: down at his hands as the lids crack, then up at the lens
        // down at his hands as the lids crack, up and off toward the mass, then one dart to the lens and hold
        float side = -4.0 * ramp(f, 55.0, 57.5) * (1.0 - smoothstep(61.4, 62.2, f));
        vec2 look = vec2(side + 0.3 * sin(f * 1.7) * step(62.2, f), 2.2 - 3.4 * ramp(f, 54.5, 58.0));
        float slit = 1.35 - 0.45 * snap(f, 58.5, 3.0);
        head.rgb = drawEye(head.rgb, pF, EYE_L, 29.0, 0.093, eo, look + vec2(2.0, 0.0), slit, e);
        head.rgb = drawEye(head.rgb, pF, EYE_R, 33.0, -0.092, eyeOpen(f - 1.3), look + vec2(-2.0, 0.0), slit, e);
    }
    vec4 aL = paintLayer(L_ARML, pL, e);
    vec4 aR = paintLayer(L_ARMR, pR, e);
    aL.rgb = deRed(aL.rgb);
    aR.rgb = deRed(aR.rgb);
    // the slam's in-between: drybrush ink dragged from the open pose to where the hands are now
    float smr = step(34.8, f) * step(f, 35.95);
    float brush = 0.0;
    if (smr > 0.0) {
        float dry = smoothstep(0.42, 0.60, valueNoise(vec2(q.x * 0.025, q.y * 0.32))) ;
        for (int k = 1; k <= 3; k++) {
            float fk = f - 0.22 * float(k);
            vec4 g1 = paintLayer(L_ARML, armPose(q, fk, t, -1.0), e);
            vec4 g2 = paintLayer(L_ARMR, armPose(q, fk, t, 1.0), e);
            float dk = max(g1.a * (1.0 - smoothstep(0.02, 0.12, luminance(g1.rgb))), g2.a * (1.0 - smoothstep(0.02, 0.12, luminance(g2.rgb))));
            float sk = max(g1.a, g2.a);
            brush = max(brush, max(dk, 0.55 * sk) * dry * (1.0 - 0.2 * float(k)));
        }
    }

    // the hands' shadow on face and scarf once they leave where the art shaded them
    float moved = clamp(handOpen(f), 0.0, 1.0);
    vec2 so = vec2(-5.0, 9.0);
    float dSh = min(layerDist(L_ARML, armPose(q + so, f, t, -1.0)), layerDist(L_ARMR, armPose(q + so, f, t, 1.0)));
    float shadow = 0.42 * moved * (1.0 - smoothstep(-3.0, 4.0, dSh));

    vec3 figC = body.rgb;
    float figA = body.a;
    figC = mix(figC, head.rgb, head.a);
    figA = max(figA, head.a);
    figC *= 1.0 - shadow;
    figC = mix(figC, INK, brush);
    figA = max(figA, brush);
    figC = mix(figC, aL.rgb, aL.a);
    figC = mix(figC, aR.rgb, aR.a);
    float hnd = max(aL.a, aR.a);
    figA = max(figA, hnd);
    vec3 figLin = grade(figC);

    // red light from the eyes on his edge
    float d = mix(layerDist(L_WHOLE, pB), layerDist(L_WHOLE, pH), head.a);
    float edgeIn = exp(min(d, 0.0) / 9.0) * (1.0 - hnd) * (1.0 - ellipseMask(pH, FACE_C, FACE_R * 0.92, 25.0) * head.a);   // no rim on holes in the old silhouette inside the face
    figLin += blood * edgeIn * (0.55 * min(pulseSum, 1.3) + 0.9 * bloom * step(0.0, xu) * smoothstep(0.0, 3.5, xu + 0.0) + 0.10 + 1.2 * ch);
    // his eyes burn through the lids as they crack, and flare when they open
    vec2 e1 = (pF - EYE_L - vec2(0.0, 5.0)) * vec2(1.0, 3.0);
    vec2 e2 = (pF - EYE_R - vec2(0.0, 5.0)) * vec2(1.0, 3.0);
    float eyeGlow = exp(-dot(e1, e1) / 520.0) + exp(-dot(e2, e2) / 520.0);
    float burn = (ramp(f, 49.5, 54.0) * (0.55 + 0.45 * bloom)) * (0.8 + 0.2 * sin(t * 9.0)) * head.a * (1.0 - hnd);
    // red light spreads out from his eyes over 3-4 frames; it lights his edges and highlights, never his blacks
    float bR = 40.0 + 110.0 * max(xu, 0.0);
    float dE = length((q - vec2(545.0, 1178.0)) * vec2(1.0, 1.3));
    float bLit = step(0.0, xu) * (1.0 - smoothstep(bR - 60.0, bR, dE)) * mix(1.0, 0.45, ramp(f, 58.0, 66.0));
    float lum0 = luminance(figLin);
    figLin += blood * 0.14 * bLit * smoothstep(0.05, 0.4, lum0) * (1.0 - 0.6 * hnd);
    figLin += burn * blood * 1.5 * eyeGlow;
    figLin *= 1.0 + 0.9 * flash * hnd;                                   // the hands flare on the hit, ink lines kept

    // ---- ink reveal: black spreads off him from the hands, torn edge, flecks ahead of the front ----
    float rr = mix(105.0, 1300.0, pow(clamp(f / 19.0, 0.0, 1.0), 1.5));
    vec2 dq = q - HANDS;
    float dist = length(dq * vec2(1.0, dq.y > 0.0 ? 1.25 : 0.85));
    // strands: the edge is torn along the drawing's vertical folds, so ink hangs in tongues and drips
    float tear = 70.0 * fbm(vec2(q.x * 0.022, q.y * 0.0035) + 3.0, 3) + 18.0 * fbm(q * 0.05, 3) + 5.0 * fbm(q * 0.17, 2);
    float inkM = 1.0 - smoothstep(-5.0, 5.0, dist + tear - rr);
    // droplets: fixed in place, left behind when the front passes, then they shrink and fall
    for (int j = 0; j < 2; j++) {
        vec2 cell = floor(q / 30.0) - vec2(0.0, float(j));
        vec3 h = hash32(cell + 71.0);
        if (h.z < 0.45) continue;
        vec2 dc = (cell + 0.2 + 0.6 * h.xy) * 30.0;
        vec2 dd = dc - HANDS;
        float dP = length(dd * vec2(1.0, dd.y > 0.0 ? 1.25 : 0.85)) + 70.0 * fbm(vec2(dc.x * 0.022, dc.y * 0.0035) + 3.0, 3);
        float fp = 19.0 * pow(clamp((dP - 105.0) / 1195.0, 0.0, 1.0), 0.6667);
        float age = f - fp;
        float life = 3.0 + 4.0 * h.y;
        if (age < 0.0 || age > life) continue;
        float rad = (2.5 + 4.5 * h.x) * pow(1.0 - age / life, 0.7);
        vec2 dp = dc + vec2(0.0, min(2.2 * age * age, 28.0));
        float drop = fillAA(length((q - dp) * vec2(1.0, 0.8)) - rad, 1.2);
        inkM = min(inkM, 1.0 - drop);
    }
    figLin = mix(vec3(0.004, 0.003, 0.003), figLin, inkM);
    lin = over(lin, vec4(figLin, figA));

    // ---- the clap throws ink off the hands: dashes that fly out, slow and fall ----
    if (xs > 0.0 && xs < 14.0) {
        vec2 r = q - HANDS;
        r.y -= 0.9 * xs * xs * 0.35;                                  // they drop as they go
        float rad = max(length(r), 1.0);
        float an = atan(r.y, abs(r.x) < 1e-4 ? 1e-4 : r.x) / 6.2831853 * 44.0 + 22.0;
        float cell = floor(an);
        vec3 rn = hash32(vec2(cell, 5.0));
        float R = 100.0 + 40.0 * rn.z + (30.0 + 400.0 * rn.x) * (1.0 - exp(-xs / (2.5 + 4.0 * rn.y)));
        float len = 15.0 * exp(-xs / 3.0) + 1.5 + 2.5 * rn.z;
        float dA = abs(fract(an) - 0.5 - 0.5 * (rn.z - 0.5)) * rad * 6.2831853 / 44.0 - (0.8 + 1.3 * rn.y);
        float m = fillAA(max(abs(rad - R) - len, dA), e) * step(0.45, rn.z) * (1.0 - smoothstep(6.0, 13.0, xs)) * (1.0 - figA);
        lin = mix(lin, rn.y > 0.75 ? bone : vec3(0.004, 0.003, 0.003), m);
    }

    // ---- red motes rising in front, carried sideways by the gusts ----
    float gx = 26.0 * gust(f - 1.0);
    for (int k = 0; k < 2; k++) {
        float sc = k == 0 ? 52.0 : 88.0;
        vec2 qm = q - HANDS;
        float qr = max(length(qm), 1.0);
        vec2 qp = q - qm / qr * 160.0 * step(0.0, xs) * (1.0 - exp(-max(xs, 0.0) / 1.5)) * smoothstep(40.0, 200.0, qr);
        vec2 mp = vec2(qp.x - gx * (k == 0 ? 1.0 : 0.6) + 14.0 * sin(t * 1.3 + qp.y * 0.01), qp.y + t * (k == 0 ? 64.0 : 38.0) + 30.0 * (1.0 - exp(-max(xs, 0.0) / 3.0))) / sc;
        vec2 cid = floor(mp);
        vec3 rnd = hash32(cid + 17.0 + 31.0 * float(k));
        vec2 mo = mp - cid - 0.2 - 0.6 * rnd.xy;
        float moteR = 0.020 + 0.035 * rnd.z;
        lin += blood * (1.1 + 1.5 * bloom) * exp(-dot(mo, mo) / (moteR * moteR)) * step(0.62, rnd.x) * (0.5 + 0.5 * sin(t * 6.0 + 6.0 * rnd.y)) * smoothstep(0.0, 9.0, f) * (1.0 - 0.9 * figA);
    }

    // ---- 36: one full white frame, only his ink left black; 54: the bloom ----
    float wf = step(36.0, f) * step(f, 36.75);
    float inkOnly = figA * (1.0 - smoothstep(0.012, 0.045, luminance(grade(figC))));
    lin = mix(lin, mix(bone * 1.25, vec3(0.002), inkOnly), wf);
    vec2 hb = (q - vec2(545.0, 1120.0)) / 520.0;
    float bgLit = step(0.0, xu) * (1.0 - smoothstep(bR * 1.6 - 120.0, bR * 1.6, dE)) * (1.0 - figA);
    lin += blood * (0.30 * bloom * exp(-dot(hb, hb)) + 0.45 * exp(-max(xu, 0.0) / 2.5)) * bgLit;
    return lin;
}
