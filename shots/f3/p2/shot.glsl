// f3 p2  MAHORAGA strides at us (f3b), 27 f (shot f45..71). See ../RIG.md for the skeleton and the acting plan.
// f0  the front foot lands and the blade arm is cut off: it tumbles away on an arc, ink sprays, the body is knocked.
// f9  (shot f54) the wheel winds back and turns ONE notch, the arm grows back from the stump and unfurls.
// f4..18 the rear leg (the front leg's mirrored twin, solid white) peels, swings through toward the lens and stamps at f18.
// Layers: bg, dust, legb, legf, torso (with head, wings, tail, arm stub), cloth, arml (free arm), armr (blade arm), wheel.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.30

const float PI = 3.14159265;
const vec2 ANKLE = vec2(852.0, 985.0);      // planted front foot: everything hangs off this
const vec2 PELVIS = vec2(958.0, 650.0);
const vec2 HIP_B = vec2(1010.0, 655.0);
const vec2 FOOT_B = vec2(992.0, 1052.0);
const vec2 WAIST = vec2(962.0, 585.0);
const vec2 NECK = vec2(965.0, 412.0);
const vec2 FACE = vec2(965.0, 352.0);
const vec2 MOUTH = vec2(966.0, 386.0);
const vec2 SH_L = vec2(1128.0, 447.0);      // free arm (screen right)
const vec2 EL_L = vec2(1208.0, 592.0);
const vec2 WR_L = vec2(1262.0, 672.0);
const vec2 KN_L = vec2(1274.0, 730.0);
const vec2 SH_R = vec2(800.0, 418.0);       // blade arm (screen left)
const vec2 EL_R = vec2(556.0, 432.0);
const vec2 WR_R = vec2(487.0, 265.0);
const vec2 WHEEL = vec2(965.5, 155.0);
const vec2 CUT_A = vec2(708.0, 360.0);
const vec2 CUT_B = vec2(684.0, 488.0);
const vec2 CUT_M = vec2(696.0, 424.0);
const vec2 ARM_G = vec2(590.0, 300.0);
const vec3 INKC = vec3(0.07, 0.065, 0.065);
const vec3 DUSTC = vec3(0.535, 0.505, 0.50);
const vec3 BLOOD = vec3(0.10, 0.02, 0.03);

float land(float f, float h) { float a = (f - h) / 1.6; return a <= 0.0 ? 0.0 : a * exp(1.0 - a); }
float hitT(float f, float h, float tau) { return step(h, f) * exp(-max(f - h, 0.0) / tau); }
float hitc(float f) { float a = f / 1.3; return a <= 0.0 ? 0.0 : a * exp(1.0 - a); }
float cov(float d, float e) { return 1.0 - smoothstep(-e, e, d); }

// ---- pelvis: carried by the planted front leg; drops on each footfall and recovers slowly, shifts over the standing leg
float pelvUp(float f) { float hu = sin(PI * clamp((f - 3.0) / 14.0, 0.0, 1.0)); return 9.0 * hu * hu - 14.0 * land(f, 0.0) - 22.0 * land(f, 19.0); }
float pelvX(float f) { return -11.0 * ramp(f, 0.0, 8.0) * (1.0 - ramp(f, 14.0, 21.0)) + 15.0 * ramp(f, 16.5, 24.0); }
float pelvRoll(float f) { return 0.022 * ramp(f, 1.0, 8.0) * (1.0 - ramp(f, 13.0, 19.0)) - 0.026 * ramp(f, 17.0, 23.0); }
vec2 pelvisAt(float f) { return ANKLE + vec2(106.0 + pelvX(f), -335.0 - pelvUp(f)); }
vec2 bodyShake(float f) { return vec2(9.0 * jiggle(f, 9.0, 3.4, 5.0), 5.0 * jiggle(f, 9.2, 2.8, 5.0)); }
vec2 fig(vec2 q, float f) { return PELVIS + rot2(-pelvRoll(f)) * (q - pelvisAt(f) - bodyShake(f)); }
// the chest lands a frame after the hips and the head after the chest: extra drop above the waist
float chestDrop(float f) { return 9.0 * land(f, 20.0) + 4.0 * land(f, 1.0); }
vec2 upper(vec2 p, float f) { return p - vec2(0.0, chestDrop(f)) * (1.0 - smoothstep(560.0, 660.0, p.y)); }

// front leg: the foot never moves; the shin and thigh shear and compress to carry the pelvis, the muscle bulges under load
vec2 legF(vec2 q, float f) {
    float up = pelvUp(f), hx = pelvX(f);
    float sy = 1.0 + up / 335.0;
    vec2 d = q - ANKLE;
    float dy = d.y / sy;
    float bulge = 1.0 + 0.9 * (1.0 - sy);
    float dx = (d.x - hx * (-dy) / 335.0) / bulge;
    float w = smoothstep(-30.0, 40.0, -d.y);
    vec2 p = mix(q, ANKLE + vec2(dx, dy), w);
    p = stretch(p, vec2(852.0, 1066.0), vec2(1.0 + 0.03 * land(f, 0.0), 1.0 - 0.04 * land(f, 0.0)), 1.0 - w);
    // the knee gives under the load and straightens as the weight passes over; it buckles again on the stamp
    float kn = 0.07 * ramp(f, 0.5, 4.0) * (1.0 - ramp(f, 9.0, 16.0)) - 0.05 * jiggle(f, 18.5, 2.4, 5.0) + 0.05 * ramp(f, 19.0, 26.0);
    p = bend(p, vec2(905.0, 820.0), vec2(0.0, 1.0), kn, 90.0);
    p = stretch(p, vec2(900.0, 800.0), vec2(1.0 + 0.04 * kn / 0.07, 1.0), ellipseMask(p, vec2(900.0, 800.0), vec2(110.0, 90.0), 50.0));
    // after the other foot lands the heel of this one peels: the foot shortens toward the toes
    p = stretch(p, vec2(860.0, 1066.0), vec2(1.0, 1.0 - 0.09 * ramp(f, 20.5, 27.0)), smoothstep(960.0, 1000.0, p.y));
    return p;
}

// rear leg = the front leg's own drawing mirrored (README 2b twin): planted to f4, peels, swings through toward the lens
// (bigger, lower, further right; the knee comes at us so the leg shortens mid-swing), stamps down at f18.
float swingU(float f) { return clamp((f - 4.0) / 14.0, 0.0, 1.0); }
float swingX(float f) { float u = swingU(f); return u * u * (3.0 - 2.0 * u); }
vec2 footB(float f) {
    float u = swingU(f), x = swingX(f);
    float lift = 78.0 * sin(PI * pow(u, 0.72));
    return mix(vec2(1000.0, 1058.0), vec2(1112.0, 1132.0), x) - vec2(0.0, lift) + vec2(0.0, 6.0 * land(f, 18.0));
}
vec2 legTwin(vec2 q, float f) {
    float u = swingU(f), x = swingX(f);
    vec2 fb = footB(f);
    vec2 hb = pelvisAt(f) + vec2(55.0, 20.0);
    float sx = mix(0.52, 0.92, x) * (1.0 + 0.04 * land(f, 18.0));
    float sy = (fb.y - hb.y) / 430.0;
    float shear = (hb.x - (fb.x - 15.0 * sx)) / max(fb.y - hb.y, 1.0);
    float qx = q.x - shear * (fb.y - q.y);
    vec2 p = vec2(860.0 - (qx - fb.x) / sx, 1066.0 + (q.y - fb.y) / max(sy, 0.3));
    // knee toward the lens mid-swing: the knee swells, the toes hang (foot shorter)
    float kb = sin(PI * u);
    p = stretch(p, vec2(895.0, 790.0), vec2(1.0 + 0.10 * kb, 1.0 + 0.06 * kb), ellipseMask(p, vec2(895.0, 790.0), vec2(120.0, 100.0), 60.0));
    p = stretch(p, vec2(860.0, 985.0), vec2(1.0, 1.0 - 0.22 * kb), smoothstep(960.0, 1000.0, p.y));
    return p;
}

// ---- upper body angles (positive = clockwise on screen)
float look(float f) { return snap(f, 0.4, 2.6) * (1.0 - ramp(f, 8.6, 11.0)); }
float aWaist(float f) { return -1.8 * pelvRoll(f - 1.5) + 0.11 * hitc(f) + 0.03 * jiggle(f, 2.0, 2.0, 5.0) - 0.014 * snap(f, 9.2, 5.0) * (1.0 - ramp(f, 14.0, 20.0)) - 0.022 * jiggle(f, 18.6, 2.5, 6.0); }
float aNeck(float f) { return -0.08 * hitc(f) - 0.10 * look(f) + 0.04 * jiggle(f, 20.5, 2.2, 4.0) + 0.03 * snap(f, 9.6, 5.0) * (1.0 - ramp(f, 13.0, 18.0)) + 0.035 * jiggle(f, 19.6, 2.2, 5.0); }
float aStub(float f) { return 0.26 * hitc(f) - 0.12 * land(f, 2.0) - 0.06 * ramp(f, 1.0, 4.0) * (1.0 - ramp(f, 8.8, 11.0)) + 0.03 * sin(f * 2.1) * ramp(f, 3.0, 5.0) * (1.0 - ramp(f, 7.0, 9.0))
                             + 0.08 * jiggle(f, 9.0, 2.2, 5.0) + 0.10 * ramp(f, 14.0, 26.0) + 0.03 * jiggle(f, 18.8, 2.5, 5.0); }
float flap(float f) { return 0.05 * sin(2.0 * PI * f / 13.0 + 1.0) + 0.11 * jiggle(f, 0.5, 2.8, 5.0) + 0.17 * snap(f, 9.5, 5.0) * (1.0 - 0.5 * ramp(f, 15.0, 24.0)) + 0.07 * jiggle(f, 19.0, 2.6, 5.0); }
float aTail(float f) { return 0.03 * sin(2.0 * PI * f / 15.0) + 0.06 * jiggle(f, 1.0, 1.8, 3.5) - 0.05 * snap(f, 10.0, 6.0) + 0.05 * jiggle(f, 19.5, 1.9, 3.5); }
float jawOpen(float f) { return 1.0 - 0.3 * hitc(f) + 0.34 * snap(f, 9.5, 6.0) - 0.16 * ramp(f, 15.0, 22.0); }
float aShL(float f) { return -0.16 * land(f, 0.5) + 0.10 * bump(f, 4.0, 15.0) - 0.07 * ramp(f, 16.0, 25.0) + 0.03 * jiggle(f, 19.0, 2.4, 5.0); }
float aElL(float f) { return -0.26 * land(f, 0.5) + 0.10 * bump(f, 5.0, 14.0) + 0.24 * snap(f, 9.5, 5.0) * (1.0 - 0.65 * ramp(f, 14.0, 21.0)) - 0.05 * jiggle(f, 19.2, 2.2, 4.5); }
float aFing(float f) { return -0.42 * land(f, 0.8) + 0.45 * snap(f, 10.0, 5.0) * (1.0 - 0.5 * ramp(f, 16.0, 24.0)); }
float aElR(float f) { return 0.42 * (1.0 - snap(f, 9.3, 6.0)) + 0.12 * ramp(f, 15.0, 26.0); }
float aWrR(float f) { return 0.30 * (1.0 - snap(f, 10.3, 6.0)); }
float aBlade(float f) { return 0.22 * (1.0 - snap(f, 11.0, 7.0)) + 0.05 * jiggle(f, 18.5, 2.4, 4.0) - 0.08 * ramp(f, 16.0, 26.0); }

// shoulders twist against the hips: the chest slides toward the side whose leg is going back
float twist(float f) { return 12.0 * (swingX(f - 1.5) - 0.5) * (1.0 - ramp(f, 19.0, 26.0)) - 6.0 * ramp(f, 19.0, 26.0) + 4.0 * jiggle(f, 19.5, 2.0, 4.0); }
vec2 chestRigid(vec2 q, float f) { vec2 p = upper(fig(q, f), f); p.x -= twist(f) * (1.0 - smoothstep(560.0, 660.0, p.y)); return turn(p, WAIST, aWaist(f), 1.0); }

float headMask(vec2 p) {
    return max(1.0 - smoothstep(330.0, 362.0, p.y), (1.0 - smoothstep(60.0, 100.0, abs(p.x - 965.0))) * (1.0 - smoothstep(395.0, 430.0, p.y)));
}

vec2 torsoPose(vec2 q, float f) {
    vec2 p = upper(fig(q, f), f);
    p = slide(p, vec2(965.0, 470.0), vec2(230.0, 150.0), vec2(twist(f), 0.0));
    p = bend(p, WAIST, vec2(0.0, -1.0), aWaist(f), 70.0);
    p = turn(p, NECK, aNeck(f - 1.5), headMask(p));
    float ws = (1.0 - smoothstep(770.0, 850.0, p.x)) * boxMask(p, vec2(400.0, 348.0), vec2(900.0, 520.0), 16.0);
    p = turn(p, SH_R, aStub(f), ws);
    float lk = look(f - 1.0);
    p = slide(p, FACE, vec2(62.0, 64.0), vec2(-8.0 * lk, 3.0 * lk - 5.0 * ramp(f, 9.3, 12.5)));
    p = jaw(p, MOUTH, vec2(34.0, 12.0), jawOpen(f));
    p = sway(p, vec2(905.0, 338.0), 230.0, flap(f - 4.5), ellipseMask(p, vec2(800.0, 285.0), vec2(150.0, 72.0), 30.0));
    p = sway(p, vec2(1025.0, 338.0), 230.0, -0.85 * flap(f - 6.0) + 0.02 * sin(2.0 * PI * f / 11.0), ellipseMask(p, vec2(1140.0, 285.0), vec2(150.0, 72.0), 30.0));
    float wt = max(1.0 - smoothstep(205.0, 240.0, p.y), (1.0 - smoothstep(250.0, 290.0, p.y)) * (1.0 - smoothstep(150.0, 200.0, abs(p.x - 1075.0))));
    p = sway(p, vec2(985.0, 292.0), 300.0, aTail(f - 6.0), wt);
    float br = sin(2.0 * PI * f / 20.0) + 2.2 * snap(f, 9.3, 5.0) * (1.0 - 0.6 * ramp(f, 14.0, 22.0));
    p = stretch(p, vec2(962.0, 505.0), vec2(1.0 + 0.012 * br, 1.0 + 0.010 * br), ellipseMask(p, vec2(962.0, 490.0), vec2(175.0, 105.0), 80.0));
    p = slide(p, vec2(972.0, 458.0), vec2(105.0, 42.0), vec2(3.0 * jiggle(f, 1.0, 3.0, 5.0) + 3.0 * jiggle(f, 19.0, 3.0, 5.0), 4.0 * jiggle(f, 1.5, 2.6, 5.0) + 5.0 * jiggle(f, 19.4, 2.6, 5.0)));
    return p;
}

vec2 clothPose(vec2 q, float f) {
    vec2 p = fig(q, f);
    float fl = f - 5.0;
    float aT = 0.07 * sin(2.0 * PI * fl / 11.0 + 0.6) + 0.035 * sin(2.0 * PI * fl / 4.7) + 0.16 * jiggle(f, 0.5, 2.2, 4.0) + 0.12 * jiggle(f, 19.5, 2.0, 4.0);
    float wL = 1.0 - smoothstep(790.0, 880.0, p.x);
    p = sway(p, vec2(850.0, 610.0), 250.0, aT, wL);
    float dl = length(p - vec2(850.0, 610.0));
    p.y += 7.0 * sin(dl * 0.035 - f * 0.9) * wL * smoothstep(40.0, 200.0, dl);
    float kb = sin(PI * swingU(f - 2.5)) + 0.6 * swingX(f - 2.5);
    float aR = -0.05 * sin(2.0 * PI * (f - 6.0) / 12.5) - 0.13 * kb - 0.10 * jiggle(f, 19.0, 2.4, 4.5) - 0.08 * jiggle(f, 0.8, 2.4, 4.5);
    float wR = smoothstep(1010.0, 1085.0, p.x) * smoothstep(630.0, 700.0, p.y);
    p = sway(p, vec2(1045.0, 650.0), 230.0, aR, wR);
    p = slide(p, vec2(1080.0, 800.0), vec2(150.0, 120.0), vec2(-14.0 * kb, 10.0 * kb));
    float aH = 0.05 * sin(2.0 * PI * (f - 7.0) / 12.0) + 0.10 * jiggle(f, 1.0, 2.2, 4.5) + 0.08 * jiggle(f, 20.0, 2.0, 4.5);
    float wH = smoothstep(680.0, 760.0, p.y) * (1.0 - smoothstep(870.0, 940.0, p.x)) * smoothstep(770.0, 850.0, p.x + 0.4 * (p.y - 700.0));
    p = sway(p, vec2(810.0, 660.0), 280.0, aH, wH);
    p = slide(p, vec2(1041.0, 612.0), vec2(36.0, 36.0), vec2(2.0 * jiggle(f, 19.0, 3.0, 6.0), 5.0 * jiggle(f, 19.2, 3.0, 6.0) + 3.0 * jiggle(f, 1.0, 3.0, 6.0)));
    return p;
}

vec2 armLPose(vec2 q, float f) {
    vec2 p = chestRigid(q, f);
    p = turn(p, SH_L, aShL(f), 1.0);
    p = bend(p, EL_L, normalize(vec2(54.0, 85.0)), aElL(f - 1.5), 50.0);
    p = bend(p, WR_L, normalize(vec2(25.0, 90.0)), -0.6 * aElL(f - 3.5) + 0.05 * jiggle(f, 19.8, 2.6, 4.5), 30.0);
    p = bend(p, KN_L, normalize(vec2(22.0, 95.0)), aFing(f - 3.0), 26.0);
    return p;
}

const vec2 DIR_FORE = vec2(-0.3819, -0.9242);
const vec2 DIR_BLADE = vec2(0.4258, -0.9048);
vec2 armBends(vec2 p, float el, float wr, float bl) {
    p = bend(p, EL_R, DIR_FORE, el, 50.0);
    p = bend(p, WR_R, DIR_BLADE, wr, 40.0);
    float wb = smoothstep(-20.0, 50.0, dot(p - WR_R, DIR_BLADE));
    return sway(p, WR_R, 420.0, bl, wb);
}
vec2 armRPose(vec2 q, float f) {
    vec2 p = chestRigid(q, f);
    p = turn(p, SH_R, aStub(f), 1.0);
    return armBends(p, aElR(f), aWrR(f), aBlade(f));
}
vec2 flyOff(float a) { return vec2(-150.0, -64.0) * 9.0 * (1.0 - exp(-a / 9.0)) + vec2(0.0, 1.1 * a * a); }
float flySpin(float a) { return 2.3 * (1.0 - exp(-a / 4.5)); }      // fast at the cut, slowing as it goes
vec2 armFly(vec2 q, float a) {
    float th = -flySpin(a);
    vec2 p = ARM_G + rot2(-th) * (q - ARM_G - flyOff(a));
    float lim = 1.0 - exp(-a / 2.0);
    return armBends(p, 0.28 * sin(a * 0.75) * lim, 0.15 * sin(a * 0.75 - 0.7) * lim, 0.30 * sin(a * 0.75 - 1.3) * lim);
}
// distance along the arm from the cut to the blade tip (source space), for the regrowth front
float armS(vec2 p, out float dist) {
    vec2 P[6] = vec2[6](CUT_M, EL_R, WR_R, vec2(520.0, 180.0), vec2(600.0, 95.0), vec2(745.0, 5.0));
    float best = 1e9, s = 0.0, acc = 0.0;
    for (int i = 0; i < 5; i++) {
        vec2 ab = P[i + 1] - P[i];
        float L = length(ab);
        float t = clamp(dot(p - P[i], ab) / (L * L), 0.0, 1.0);
        float d = length(p - P[i] - ab * t);
        if (d < best) { best = d; s = acc + t * L; }
        acc += L;
    }
    dist = best;
    return s;
}

// a cel dust puff: a core and five lobes that roll round it
float puffD(vec2 q, vec2 c, float r, float spin, float seed) {
    float d = length(q - c) - r * 0.72;
    for (int i = 0; i < 5; i++) {
        float an = spin + 6.2831853 * (float(i) + 0.37 * hash11(seed + float(i))) / 5.0;
        float rr = r * (0.42 + 0.22 * hash11(seed + 9.0 + float(i)));
        d = min(d, length(q - c - r * 0.62 * vec2(cos(an), sin(an))) - rr);
    }
    return d;
}
vec3 puff(vec3 lin, vec2 q, vec2 c, float r, float spin, float seed, float e) {
    if (r < 2.0) return lin;
    float d = puffD(q, c, r, spin, seed);
    lin = over(lin, celShape(d, DUSTC, INKC, 2.4, e));
    float d2 = puffD(q, c + r * vec2(-0.10, -0.16), r * 0.80, spin, seed);      // inner arcs, like the drawn clouds
    float arc = cov(abs(d2) - 0.9, e) * step(0.0, q.y - c.y + 0.15 * r) * cov(d + 6.0, e);
    return mix(lin, srgbToLinear(INKC), 0.8 * arc);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float cutHit = hitT(f, 0.0, 2.2), turnHit = hitT(f, 9.0, 2.6), stepHit = hitT(f, 18.0, 2.5);

    // ---- camera: low, hand-held, pushing in; knocked along the cut, shaken by the wheel, dropped by the footfall ----
    float push = f / 27.0;
    float vh = mix(1020.0, 1004.0, push * push * (3.0 - 2.0 * push)) * (1.0 - 0.03 * turnHit);
    vec2 c = vec2(960.0, mix(540.0, 530.0, push));
    c += vec2(3.0 * sin(f * 0.31 + 1.0) + 1.5 * sin(f * 0.83), 2.5 * sin(f * 0.27) + 1.5 * sin(f * 0.71 + 2.0));
    c += vec2(-0.5, 0.2) * 8.0 * cutHit * cos(f * 2.6);
    c += 22.0 * turnHit * vec2(sin((f - 9.0) * 3.1), cos((f - 9.0) * 2.5));
    c.y -= 16.0 * stepHit * cos((f - 18.0) * 2.0);
    c.y -= 0.35 * pelvUp(f - 2.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.006 * turnHit * sin((f - 9.0) * 2.0) - 0.004 * stepHit * sin((f - 18.0) * 1.7), e);
    q = clamp(q, vec2(0.5), REF_SIZE - 0.5);

    // ---- ground and background: the rubble jumps when a foot comes down ----
    float jolt = 3.0 * jiggle(f, 0.3, 5.0, 9.0) + 7.0 * jiggle(f, 18.3, 5.0, 9.0);
    vec2 qb = q + vec2(0.0, jolt * smoothstep(880.0, 1010.0, q.y));
    vec3 lin = paintLayer(L_BG, qb, e).rgb;

    // embers drifting up across the red sky
    for (int k = 0; k < 2; k++) {
        float sp = 1.0 + 0.7 * float(k);
        vec2 g = (q + vec2(1.1 * f * sp + 40.0 * float(k), 2.6 * f * sp)) / (120.0 - 30.0 * float(k));
        vec2 id = floor(g);
        vec3 h = hash32(id + 17.0 * float(k + 1));
        vec2 o = (g - id - 0.2 - 0.6 * h.xy) * (120.0 - 30.0 * float(k));
        o.x += 5.0 * sin(f * 0.4 + h.z * 6.0);
        float sz = 1.0 + 1.2 * h.z;
        float em = cov(sdSegment(o, vec2(0.0), vec2(-3.0, -8.0) * sp) - sz, e) * step(0.74, h.z) * (1.0 - smoothstep(480.0, 700.0, q.y));
        lin = mix(lin, srgbToLinear(vec3(0.80, 0.10, 0.09)), 0.7 * em);
    }

    // dust clouds behind him roll upward and swell after each footfall
    float swell = 0.02 * push + 0.03 * spring(f, 1.0, 1.4, 4.0) + 0.06 * spring(f, 19.5, 1.4, 4.0);
    float hgt = 1.0 - smoothstep(560.0, 1000.0, q.y);
    vec2 wob = vec2(fbm(q * 0.006 + vec2(0.0, f * 0.035), 3), fbm(q * 0.006 + vec2(7.3, f * 0.035), 3));
    vec2 pd = qb + (3.0 + 9.0 * hgt) * wob;
    pd.y = 1010.0 + (pd.y - 1010.0) / (1.0 + swell * step(pd.y, 1010.0));
    pd.x += (pd.x - 960.0) * 0.012 * swell * 10.0 * hgt;
    lin = over(lin, paintLayer(L_DUST, pd, e));
    // where the old rear-leg drawing was, clone the smoke and sky from beside it (the twin leg replaces that drawing)
    {
        float oldLeg = paintLayer(L_LEGB, qb, e).a;
        vec2 off = vec2(118.0, 0.0);
        vec3 cl = over(paintLayer(L_BG, qb + off, e).rgb, paintLayer(L_DUST, pd + off, e));
        lin = mix(lin, cl, oldLeg);
    }

    // kicked-up dust: under the landing front foot (f0) and where the rear foot pushes off (f4)
    {
        float a0 = max(f, 0.0);
        float g0 = 1.0 - exp(-a0 / 2.5);
        lin = puff(lin, q, vec2(742.0 - 62.0 * g0, 1052.0 - 16.0 * g0 - 0.5 * a0), 50.0 * g0 * (1.0 - 0.5 * ramp(f, 12.0, 27.0)), 0.06 * a0, 3.0, e);
        lin = puff(lin, q, vec2(700.0 - 120.0 * g0, 1062.0 - 6.0 * g0 - 0.3 * a0), 32.0 * g0 * (1.0 - 0.6 * ramp(f, 10.0, 24.0)), -0.08 * a0, 21.0, e);
        float a1 = max(f - 3.5, 0.0);
        float g1 = 1.0 - exp(-a1 / 3.0);
        lin = puff(lin, q, vec2(1004.0 + 8.0 * g1, 1010.0 - 38.0 * g1 - 0.8 * a1), 78.0 * g1, 0.05 * a1, 40.0, e);
        lin = puff(lin, q, vec2(1052.0 + 34.0 * g1, 1040.0 - 20.0 * g1 - 0.5 * a1), 52.0 * g1, -0.07 * a1, 57.0, e);
    }

    // ---- legs: the twin rear leg goes behind the planted one until it has passed it, then in front ----
    vec2 pTw = legTwin(q, f);
    vec4 tw = paintLayer(L_LEGF, pTw, e);
    float near = smoothstep(0.55, 0.75, swingX(f));
    // kilt tatters that hang over the drawn front leg are not on this leg: paint them out in the leg's own white
    float redk = smoothstep(1.3, 2.2, tw.r / max(tw.g, 0.004)) * smoothstep(0.004, 0.02, tw.r);
    tw.rgb = mix(tw.rgb, srgbToLinear(vec3(0.84, 0.82, 0.80)), redk);
        tw.rgb *= mix(0.84, 1.0, near);
    tw.rgb *= mix(0.62, 1.0, smoothstep(730.0, 840.0, pTw.y));            // in the kilt's shadow
    tw.a *= smoothstep(700.0, 730.0, pTw.y) * (1.0 - smoothstep(1070.0, 1076.0, pTw.y));    // thigh stays under the kilt
    // the art's small ink holes inside the leg mask: close them (inside on both opposite sides) and fill with ink
    float hx = paintLayer(L_LEGF, pTw + vec2(12.0, 0.0), e).a * paintLayer(L_LEGF, pTw - vec2(12.0, 0.0), e).a;
    float hy = paintLayer(L_LEGF, pTw + vec2(0.0, 12.0), e).a * paintLayer(L_LEGF, pTw - vec2(0.0, 12.0), e).a;
    float holes = max(hx, hy) * (1.0 - tw.a) * smoothstep(700.0, 730.0, pTw.y) * (1.0 - smoothstep(1070.0, 1076.0, pTw.y));
    tw.rgb = mix(tw.rgb, srgbToLinear(INKC), holes / max(tw.a + holes, 1e-3) * step(0.001, holes));
    tw.a = max(tw.a, holes);
    float rimTw = cov(layerDist(L_LEGF, pTw) - 2.2, e) * (1.0 - tw.a) * smoothstep(700.0, 730.0, pTw.y) * (1.0 - smoothstep(1070.0, 1076.0, pTw.y));
    vec2 pLf = legF(q, f);
    vec4 lf = paintLayer(L_LEGF, pLf, e);
    float rimLf = cov(layerDist(L_LEGF, pLf) - 2.2, e) * (1.0 - lf.a);
    if (near < 0.5) {
        lin = mix(lin, srgbToLinear(INKC), rimTw); lin = over(lin, tw);
        lin = mix(lin, srgbToLinear(INKC), rimLf); lin = over(lin, lf);
    } else {
        lin = mix(lin, srgbToLinear(INKC), rimLf); lin = over(lin, lf);
        lin = mix(lin, srgbToLinear(INKC), rimTw); lin = over(lin, tw);
    }

    // ---- torso, head, wings, tail, the stub of the cut arm ----
    vec2 pT = torsoPose(q, f);
    lin = over(lin, paintLayer(L_TORSO, pT, e));
    float gone = 1.0 - step(9.0, f);
    {
        // the cut face on the stump
        vec2 ax = normalize(CUT_B - CUT_A);
        vec2 r = pT - (CUT_M + vec2(3.0, 0.0));
        vec2 rr2 = vec2(dot(r, ax), dot(r, vec2(-ax.y, ax.x)));
        float dE = sdEllipse(rr2, vec2(56.0, 20.0));
        vec4 face = celShape(dE, vec3(0.42, 0.05, 0.06), INKC, 3.0, e);
        face.a *= gone;
        lin = over(lin, face);
        float dI = sdEllipse(rr2 - vec2(4.0, 3.0), vec2(34.0, 9.0));          // the darker core and a bone ring
        lin = mix(lin, srgbToLinear(BLOOD), cov(dI, e) * gone);
        lin = mix(lin, srgbToLinear(vec3(0.93, 0.90, 0.86)), cov(abs(sdEllipse(rr2 - vec2(4.0, 3.0), vec2(14.0, 5.0))) - 1.6, e) * gone);
        // drips running down the stump
        for (int k = 0; k < 3; k++) {
            float hk = hash11(float(k) + 3.0);
            vec2 o = CUT_M + ax * (hk - 0.5) * 70.0 + vec2(4.0, 10.0);
            float L = 40.0 * ramp(f, 1.0 + 2.0 * hk, 7.0 + 2.0 * hk);
            lin = mix(lin, srgbToLinear(BLOOD), cov(sdSegment(pT, o, o + vec2(0.0, L)) - 3.0 - 2.0 * step(L - 6.0, pT.y - o.y), e) * gone);
        }
    }

    // ---- loincloth over the hips and thighs ----
    vec2 pC = clothPose(q, f);
    vec4 cl = paintLayer(L_CLOTH, pC, e);
    lin = mix(lin, srgbToLinear(INKC), cov(layerDist(L_CLOTH, pC) - 2.2, e) * (1.0 - cl.a));
    lin = over(lin, cl);

    // ---- free arm ----
    lin = over(lin, paintLayer(L_ARML, armLPose(q, f), e));

    // ---- blade arm, grown back from f9: a white-hot front runs from the stump to the blade tip while it unfurls ----
    if (f >= 9.0) {
        vec2 pA = armRPose(q, f);
        float x = clamp((f - 9.4) / 5.0, 0.0, 1.0);
        float S = 720.0 * (1.0 - (1.0 - x) * (1.0 - x));                    // flesh front
        float xb = clamp((f - 9.0) / 3.4, 0.0, 1.0);
        float SB = 720.0 * (1.0 - (1.0 - xb) * (1.0 - xb));                 // bone front, ahead of the flesh
        float dB;
        float s = armS(pA, dB);
        // the bone: an ivory core along the arm's line, ink edged, pushing out first
        float bw = 13.0 - 4.0 * smoothstep(0.0, 720.0, s);
        float boneA = cov(dB - bw, e) * (1.0 - smoothstep(SB - 4.0, SB + 4.0, s)) * (1.0 - ramp(f, 14.0, 15.5));
        lin = mix(lin, srgbToLinear(INKC), boneA);
        lin = mix(lin, srgbToLinear(vec3(0.95, 0.93, 0.89)), cov(dB - bw + 3.0, e) * (1.0 - smoothstep(SB - 4.0, SB + 4.0, s)) * (1.0 - ramp(f, 14.0, 15.5)));
        // the flesh: the traced arm grows over the bone behind a hot red-white front
        vec4 arm = paintLayer(L_ARMR, pA, e);
        arm.a *= 1.0 - smoothstep(S - 5.0, S + 5.0, s);
        float hot = smoothstep(S - 90.0, S, s) * (1.0 - ramp(f, 13.5, 15.0));
        arm.rgb = mix(arm.rgb, srgbToLinear(vec3(0.95, 0.35, 0.30)), 0.8 * hot);
        float rimA = cov(layerDist(L_ARMR, pA) - 2.2, e) * (1.0 - arm.a) * (1.0 - smoothstep(S - 5.0, S + 5.0, s));
        lin = mix(lin, srgbToLinear(INKC), rimA);
        lin = over(lin, arm);
    }

    // ---- wheel: rides the head late, floats on its own, winds back and turns one notch on f9 ----
    vec2 pw = turn(fig(q, f - 2.0), WAIST, aWaist(f - 3.0), 1.0);
    pw = turn(pw, NECK, aNeck(f - 5.0), 1.0);
    pw += vec2(3.0 * sin(2.0 * PI * f / 23.0), 5.0 * sin(2.0 * PI * f / 17.0 + 0.6) + 6.0 * jiggle(f, 20.0, 1.6, 3.5));
    float x9 = clamp((f - 9.0) / 2.4, 0.0, 1.0);
    float wind = -0.11 * ramp(f, 5.0, 8.8);
    float over9 = 0.16 * step(11.4, f) * exp(-max(f - 11.4, 0.0) / 1.4) * cos(max(f - 11.4, 0.0) * 1.9);
    float ang = mix(wind, 0.785398, x9 * x9) + over9;
    float kick = 1.0 + 0.07 * jiggle(f, 9.0, 3.0, 7.0) + 0.012 * sin(f * 0.9);
    pw = WHEEL + (pw - WHEEL) / kick;
    float rw = length(pw - WHEEL);
    float glow = 0.10 + 0.05 * sin(t * 7.0) + 0.6 * turnHit;
    lin += vec3(1.0, 0.93, 0.88) * glow * exp(-rw * rw / (150.0 * 150.0)) * 0.6;
    float moving = step(9.0, f) * (1.0 - step(11.4, f));
    for (int i = 2; i >= 0; i--) {
        // spinning: two speed-smear copies trail the spokes, gone on the hard stop
        float lag = float(i) * 0.11 * moving;
        vec2 ps = WHEEL + rot2(-(ang - lag)) * (pw - WHEEL);
        vec4 wl = paintLayer(L_WHEEL, ps, e);
        wl.a *= i == 0 ? 1.0 : 0.35 * moving;
        lin = over(lin, wl);
    }
    float ringR = 60.0 + 95.0 * (f - 9.0);
    lin += vec3(1.0, 0.95, 0.9) * step(9.0, f) * exp(-max(f - 9.0, 0.0) / 2.0) * exp(-pow((rw - ringR) / 14.0, 2.0));

    // ---- the severed arm: thrown up and left on an arc, spinning fast then slower, smeared for its first frames,
    //      limp at the elbow, the blade whipping after it; it is out of frame by f13 and never comes back ----
    if (f < 14.0) {
        float a = max(f, 0.0);
        for (int k = 2; k >= 0; k--) {
            float ak = max(a - 0.45 * float(k), 0.0);
            float wk = k == 0 ? 1.0 : step(0.2, a) * step(a, 2.5 - 0.5 * float(k));   // 2-3 solid smear frames
            if (wk <= 0.0) continue;
            vec2 pF = armFly(q, ak);
            vec4 arm = paintLayer(L_ARMR, pF, e);
            if (k > 0) arm.rgb = srgbToLinear(k == 1 ? vec3(0.90, 0.87, 0.84) : vec3(0.74, 0.70, 0.69));   // smear: flat drag shapes
            arm.a *= wk;
            if (k == 0) lin = mix(lin, srgbToLinear(INKC), cov(layerDist(L_ARMR, pF) - 2.2, e) * (1.0 - arm.a));
            lin = over(lin, arm);
            if (k == 0) {
                vec2 ax = normalize(CUT_B - CUT_A);
                vec2 r = pF - (CUT_M - vec2(2.0, 0.0));
                float dE = sdEllipse(vec2(dot(r, ax), dot(r, vec2(-ax.y, ax.x))), vec2(54.0, 16.0));
                vec4 face = celShape(dE, vec3(0.42, 0.05, 0.06), INKC, 2.8, e);
                face.a *= smoothstep(0.3, 1.2, a);
                lin = over(lin, face);
            }
        }
    }
    {
        float a = max(f, 0.0);
        // spray: a jet out of the stump for three frames, then fat drops on their own arcs, streaked by speed
        vec3 inkL = srgbToLinear(BLOOD);
        vec2 endp = CUT_M + flyOff(a) + rot2(-flySpin(a)) * (CUT_M - ARM_G) - (CUT_M - ARM_G);
        float wS = 16.0 * exp(-a / 1.2) * step(0.05, a);
        vec2 mid = 0.5 * (CUT_M + endp) + vec2(0.0, 6.0 * a);
        float dS = min(sdSegment(q, CUT_M, mid), sdSegment(q, mid, endp)) - wS * (0.5 + 0.5 * sin(length(q - CUT_M) * 0.05 + 1.0));
        lin = mix(lin, inkL, cov(dS, e) * step(1.2, wS) * step(a, 3.0));
        for (int i = 0; i < 22; i++) {
            float ti = 0.28 * float(i);
            float ad = f - ti;
            if (ad <= 0.0) continue;
            vec3 h = hash32(vec2(float(i), 7.0));
            float an = mix(-2.2, -0.7, h.x) - PI * 0.25 * step(14.0, float(i));
            vec2 v = vec2(cos(an), sin(an)) * (26.0 + 34.0 * h.y);
            vec2 o = CUT_M + (h.z - 0.5) * 80.0 * normalize(CUT_B - CUT_A);
            vec2 p1 = o + v * ad + vec2(0.0, 1.6 * ad * ad);
            float ab = max(ad - 0.7, 0.0);
            vec2 p0 = o + v * ab + vec2(0.0, 1.6 * ab * ab);
            float rr = (4.0 + 8.0 * h.z * h.z) * (1.0 - smoothstep(8.0, 15.0, ad));
            float dD = min(sdSegment(q, p0, p1) - rr * 0.55, length(q - p1) - rr);
            lin = over(lin, celShape(dD, BLOOD, INKC, 1.4, e) * vec4(1.0, 1.0, 1.0, step(1.0, rr)));
        }
    }

    // ---- f18: the stamping foot kicks rubble and dust up round itself ----
    if (f > 17.6) {
        float a = f - 17.6;
        float g = 1.0 - exp(-a / 2.2);
        vec2 ft = footB(18.0);
        for (int i = 0; i < 9; i++) {
            vec3 h = hash32(vec2(float(i), 31.0));
            vec2 pc = ft + vec2((h.x - 0.5) * 300.0, -30.0) + vec2((h.x - 0.5) * 30.0, -22.0 - 18.0 * h.y) * a + vec2(0.0, 1.9 * a * a);
            vec2 o = rot2(a * (h.z - 0.5) * 1.6 + h.x * 6.0) * (q - pc);
            float sz = 4.0 + 8.0 * h.z;
            float dB = max(abs(o.x) - sz, abs(o.y) - sz * 0.6) + 2.0 * sin(o.x * 0.7 + h.y * 9.0);
            lin = over(lin, celShape(dB, mix(vec3(0.36, 0.34, 0.34), vec3(0.55, 0.52, 0.51), h.y), INKC, 1.8, e));
        }
        lin = puff(lin, q, ft + vec2(170.0 + 70.0 * g, -40.0 - 60.0 * g - 1.2 * a), 58.0 * g * (1.0 - 0.4 * ramp(f, 22.0, 27.0)), -0.05 * a, 83.0, e);
        lin = puff(lin, q, ft + vec2(-150.0 - 40.0 * g, -36.0 - 52.0 * g - 1.0 * a), 46.0 * g * (1.0 - 0.4 * ramp(f, 22.0, 27.0)), 0.06 * a, 71.0, e);
        lin = puff(lin, q, ft + vec2(250.0 + 120.0 * g, -20.0 - 40.0 * g - 0.9 * a), 40.0 * g, 0.07 * a, 127.0, e);
    }

    // ---- the cut on f0: a white slash through the arm; flashes on the cut and on the notch ----
    vec2 sd = normalize(CUT_B - CUT_A);
    vec2 rs = q - CUT_M;
    float su = dot(rs, sd) / 620.0;
    float sw = (16.0 * exp(-max(f, 0.0) / 1.0)) * clamp(1.0 - su * su, 0.0, 1.0);
    float sdist = abs(dot(rs, vec2(-sd.y, sd.x)));
    float sl = (1.0 - smoothstep(sw - 1.0, sw + 1.0, sdist)) * step(1.6, sw) * (1.0 - step(0.5, f));
    // impact frames: ONE frame of hard black-and-white on the cut (f0) and on the notch, then straight back to colour
    float imp = (1.0 - step(0.8, f)) + step(9.4, f) * (1.0 - step(10.2, f));
    vec3 bw = vec3(smoothstep(0.16, 0.20, luminance(lin)));
    lin = mix(lin, bw, imp);
    lin = mix(lin, vec3(0.0), (1.0 - smoothstep(sw + 1.0, sw + 3.0, sdist)) * step(1.6, sw) * (1.0 - step(0.5, f)));
    lin = mix(lin, vec3(1.0, 0.97, 0.94), sl);
    lin += srgbToLinear(vec3(0.9, 0.05, 0.04)) * 0.06 * (cutHit + turnHit) * (1.0 - imp);
    return lin;
}
