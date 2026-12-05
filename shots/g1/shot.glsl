// g1  Snow (ref/gen/g1.png), RIGGED. See RIG.md for the skeleton and the acting timeline.
// One slow dolly toward Yuji, seen from behind in the ruined city at dawn. He is cut into legs, body, arms and head;
// the pelvis drives everything (poseAt), chest, head, hair and jacket tails read it late. Feet are planted: each
// leg is solved from its ankle up to wherever the pelvis put its hip. A gust arrives at f27, he braces and hunches,
// then notices one flake and draws his right hand out of the pocket to catch it (drawn hand, drawn cheek and ear).
// Every flake on screen falls: the painted ones are masked out of the background (layer "flakes", never painted).

#define SHOT_GRAIN 0.014
#define SHOT_VIGNETTE 0.22
#define PI 3.14159265

const vec2 HEADC = vec2(957.0, 651.0);
const vec2 NECK  = vec2(958.0, 671.0);
const vec2 SHR   = vec2(982.0, 687.0);
const vec2 ELR   = vec2(988.5, 722.0);
const vec2 WRR   = vec2(980.5, 749.0);
const vec2 WRH   = vec2(979.35, 748.66);    // centre of the sleeve end: the hand grows from here
const vec2 WAIST = vec2(958.0, 736.0);
const vec2 PELV  = vec2(958.0, 760.0);
const vec2 HIPL  = vec2(948.0, 760.0);
const vec2 HIPR  = vec2(969.0, 760.0);
const vec2 ANL   = vec2(944.5, 846.0);
const vec2 ANR   = vec2(974.5, 846.0);
const vec2 FEETC = vec2(959.5, 851.5);
const vec2 SUN   = vec2(902.0, 692.0);
const vec2 VP    = vec2(958.0, 705.0);
const vec2 FORE  = vec2(-0.2835, 0.9590);      // drawn forearm direction, elbow -> wrist
const vec2 FORN  = vec2(0.9590, 0.2835);       // across the forearm (ends up pointing at the sky once the arm is out)

const float SLV_K = 0.64, SLV_OFF = 2.0;                                // sleeve widening at the wrist; hand centre shift
float sq(float x) { return x * x; }
// forward turn, clockwise on screen (y down)
vec2 rcw(vec2 v, float a) { float c = cos(a), s = sin(a); return vec2(c * v.x - s * v.y, s * v.x + c * v.y); }

// ------------------------------------------------------------------ time curves (f = frame, fractional)
float gustAt(float f) { return smoothstep(26.0, 32.0, f) * (1.0 - smoothstep(38.0, 52.0, f)); }
float windAt(float f) {
    return 0.16 + 0.07 * sin(f * 0.23 + 1.0) + gustAt(f) + 0.22 * smoothstep(60.0, 65.0, f) * (1.0 - smoothstep(66.0, 74.0, f));
}
// breaths out: no fixed interval, each its own depth. A short one, a shorter one, the one the gust tears away,
// the long one as he sees the flake, a small one onto the flake in his hand.
const float EX[5]  = float[5](3.0, 15.5, 32.5, 47.5, 66.5);
const float EXA[5] = float[5](0.75, 0.50, 0.90, 1.00, 0.45);
float breathAt(float f) {                        // 1 = lungs full; falls by the breath's depth in 5 frames, refills slowly
    float a = -11.0, amp = 0.6, b = EX[0];
    for (int i = 0; i < 5; i++) if (f >= EX[i]) { a = EX[i]; amp = EXA[i]; b = i < 4 ? EX[i + 1] : 86.0; }
    float x = f - a;
    return x < 5.0 ? 1.0 - amp * smoothstep(0.0, 5.0, x) : 1.0 - amp * (1.0 - smoothstep(5.0, max(b - a, 6.0), x));
}
float wgt(float f) {                             // weight: 0 = on both feet as drawn, 1 = on his left leg
    float w = ramp(f, 7.0, 18.0) - 0.12 * bump(f, 3.0, 6.0) + 0.09 * jiggle(f, 18.0, 1.1, 4.5);
    w *= mix(1.0, 0.35, ramp(f, 27.0, 31.5));    // the gust: he sets the right foot down again and braces
    w += 0.45 * ramp(f, 43.0, 55.0);             // the right arm goes out, the weight goes left again
    return w;
}
float hunchAt(float f) { return ramp(f, 29.0, 34.0) * (1.0 - ramp(f, 40.0, 48.0)); }
float shiverAt(float f) { return 0.45 * sin(f * 2.6) * smoothstep(32.0, 35.0, f) * (1.0 - smoothstep(38.0, 43.0, f)); }
float leanAt(float f) {                          // about the feet; negative = to his left, into the wind
    return 0.015 * bump(f, 26.5, 5.5) - 0.045 * gustAt(f - 2.0) + 0.009 * jiggle(f, 48.0, 0.9, 4.0)
         + 0.004 * sin(f * 0.17 + 2.0) - 0.014 * ramp(f, 44.0, 56.0);
}
float liftAt(float f) { return ramp(f, 11.0, 17.5) * (1.0 - ramp(f, 27.5, 30.0)); }     // right heel off the snow
float antAt(float f) { return bump(f, 39.5, 5.5); }                                      // before the arm: dip and tuck
float catchAt(float f) { return ramp(f, 64.2, 68.0); }                                   // the flake is on his palm
float turnAt(float f) {                          // head turned to his right, 0 .. 1
    return 0.40 * ramp(f, 28.5, 33.0) * (1.0 - ramp(f, 38.0, 43.0)) + ramp(f, 42.0, 48.5) + 0.06 * jiggle(f, 48.5, 1.3, 5.0) + 0.22 * ramp(f, 63.0, 68.5);
}
float tiltAt(float f) {                          // head roll about the neck
    return -0.06 + 0.11 * wgt(f - 5.5) * (1.0 - 0.5 * ramp(f, 38.0, 46.0)) + 0.09 * gustAt(f - 1.0)
         - 0.05 * bump(f, 39.0, 7.0) + 0.21 * ramp(f, 46.0, 55.0) + 0.02 * jiggle(f, 55.0, 1.0, 5.0) + 0.11 * ramp(f, 64.5, 71.5);
}

// the right arm: shoulder swing, elbow (negative = folded up, the hand coming out of the pocket; positive = opened
// out to his right), foreshortening while the elbow comes back, wrist, finger curl
struct Arm { float sh; float el; float fs; float wr; float curl; float outw; float lenU; };
Arm armAt(float f) {
    Arm a;
    float cat = jiggle(f, 64.0, 1.1, 7.0);                         // the flake's touch: the palm sinks and comes back
    float hold = smoothstep(59.0, 64.0, f);
    float draw = ramp(f, 65.5, 73.0);                               // after the catch he brings the palm in to look at it
    a.sh = 0.52 * (ramp(f, 43.0, 58.0) + 0.06 * jiggle(f, 58.0, 1.1, 5.0)) - 0.06 * antAt(f) - 0.07 * draw
         + hold * (0.035 * sin(f * 0.37 + 1.0) - 0.030 * (1.0 - breathAt(f)));
    float flex = ramp(f, 43.0, 48.5) * (1.0 - ramp(f, 49.5, 57.0));
    a.el = -0.55 * flex + 1.25 * (mix(clamp((f - 49.0) / 15.0, 0.0, 1.0), ramp(f, 49.0, 64.0), 0.6) + 0.07 * jiggle(f, 64.0, 1.2, 5.0)) - 0.08 * cat - 0.30 * draw + 0.05 * hold * sin(f * 0.29 + 2.2);
    a.fs = 0.085 * ramp(f, 43.5, 48.5) * (1.0 - ramp(f, 50.0, 58.0));
    float trail = ramp(f, 46.5, 52.0) * (1.0 - ramp(f, 55.0, 64.5));   // the hand is dragged, then turns up slowly, fingers last
    a.wr = -0.24 * trail + 0.10 * ramp(f, 61.0, 65.5) - 0.07 * cat + 0.09 * draw + 0.04 * hold * sin(f * 0.43 + 0.7);
    a.curl = 0.10 + 0.30 * catchAt(f) + 0.26 * ramp(f, 66.0, 72.5) + 0.24 * ramp(f, 46.5, 52.0) * (1.0 - ramp(f, 57.0, 66.0)) + 0.05 * sin(f * 0.5) * hold;
    a.outw = smoothstep(0.02, 0.14, a.sh);
    a.lenU = 1.0 + 0.10 * ramp(f, 48.0, 58.0);
    return a;
}

struct Pose { vec2 P; float lean; float rp; float rc; float h; float b; float shv; float sr; };
Pose poseAt(float f) {
    Pose k;
    float w = wgt(f), h = hunchAt(f);
    k.P = vec2(-10.5 * w - 0.8 * h, 1.6 * h + 1.4 * bump(f, 7.0, 10.0) + 0.7 * bump(f, 27.5, 4.0) + 0.9 * antAt(f));
    k.lean = leanAt(f);
    k.rp = 0.085 * w;                                                        // hip over the standing leg rises
    k.rc = -0.17 * wgt(f - 3.0) + 0.012 * sin(f * 0.13 + 0.5) - 0.15 * ramp(f, 44.5, 57.0) + 0.025 * jiggle(f, 57.0, 1.1, 6.0) + 0.04 * ramp(f, 66.0, 73.0);   // shoulders tilt the other way, late
    k.h = h; k.b = breathAt(f); k.shv = shiverAt(f);
    k.sr = 5.4 * ramp(f, 41.5, 54.0) + 0.6 * jiggle(f, 57.5, 1.3, 6.0) - 1.2 * ramp(f, 66.0, 73.0) - 1.6 * antAt(f) - 0.5 * jiggle(f, 64.0, 1.1, 7.0);   // right shoulder
    return k;
}

Pose gK, gKH;
Arm gA;
vec2 gPH;
float gF, gWind, gWindLate, gWindHair, gWindLeg, gLift, gTurn, gTilt, gFlareL, gFlareR;
vec2 gHairLag;

// ------------------------------------------------------------------ body
vec2 invRigid(vec2 p, Pose k) { p = FEETC + rcw(p - FEETC, -k.lean); p -= k.P; return PELV + rcw(p - PELV, -k.rp); }
vec2 invChest(vec2 q, float rc) {
    vec2 p = q;
    for (int i = 0; i < 3; i++) { float w = 1.0 - smoothstep(WAIST.y - 16.0, WAIST.y + 6.0, p.y); p = WAIST + rcw(q - WAIST, -rc * w); }
    return p;
}
vec2 invSoft(vec2 p, Pose k) {
    float up = 1.0 - smoothstep(690.0, 735.0, p.y);
    p.y += 2.0 * k.b * up;                                             // breath lifts the shoulders
    p.x = 958.0 + (p.x - 958.0) / (1.0 + 0.026 * k.b * up);              // and widens the back
    float sh = smoothstep(5.0, 22.0, abs(p.x - 958.0));
    float up2 = 1.0 - smoothstep(684.0, 716.0, p.y);
    p.y += k.h * (1.2 + 3.6 * sh) * up2;                               // hunch: shoulder ends come up to the ears
    p.y += k.sr * smoothstep(960.0, 980.0, p.x) * up2;                 // the right shoulder goes up with its arm
    p.x += k.shv * up;
    return p;
}
vec2 invBody(vec2 q, Pose k) { return invSoft(invChest(invRigid(q, k), k.rc), k); }
vec2 fwdBody(vec2 s, Pose k) {
    float w = 1.0 - smoothstep(WAIST.y - 16.0, WAIST.y + 6.0, s.y);
    s = WAIST + rcw(s - WAIST, k.rc * w);
    s = PELV + rcw(s - PELV, k.rp);
    s += k.P;
    return FEETC + rcw(s - FEETC, k.lean);
}

vec2 srcBody(vec2 q) {
    vec2 p = invBody(q, gK);
    // jacket tails: hang from the waist, swing late after the hips and flap downwind
    float side = p.x < 958.0 ? -1.0 : 1.0;
    vec2 root = vec2(958.0 + 11.0 * side, 738.0);
    float k = clamp((p.y - root.y) / 21.0, 0.0, 1.0);
    float lagX = poseAt(gF - 4.0).P.x - gK.P.x;
    float a = 0.62 * (gWindLate - 0.16) - 0.16 * jiggle(gF, 44.0, 0.95, 4.5) + 0.10 * gWindLate * sin(gF * 1.55 + 1.9 * side) + 0.05 * lagX
            + 0.07 * jiggle(gF, 56.5, 1.2, 5.0)
            + (0.5 + 0.5 * sin(gF * 0.21 + 0.2)) * (0.11 * sin(gF * 0.57 + 1.9 * side) + 0.06 * sin(gF * 1.07 + 0.7 * side));   // the hem never hangs dead in this wind
    p = root + rcw(p - root, a * k * k);
    return p;
}

vec2 srcLeg(vec2 q, vec2 A, vec2 H, float side) {
    vec2 Ht = fwdBody(H, gK);
    vec2 a = H - A, b = Ht - A;
    float th = atan(b.y, b.x) - atan(a.y, a.x);
    float s = length(b) / max(length(a), 1.0);
    vec2 r = A + rcw(q - A, -th) / s;
    float w = 1.0 - smoothstep(838.0, 847.0, q.y);                      // the shoe stays where it stands
    r = mix(q, r, w);
    // trouser cloth: the downwind edge of each leg billows and flaps, more toward the cuff
    float m = smoothstep(766.0, 792.0, r.y) * (1.0 - smoothstep(836.0, 844.0, r.y));
    float cx = side < 0.0 ? 946.0 : 971.5;
    float wv = 0.62 + 0.38 * sin(r.y * 0.21 - gF * 1.7 + 1.3 * side);
    float flap = 4.8 * gWindLeg * wv * m * (0.35 + 0.65 * clamp((r.y - 770.0) / 70.0, 0.0, 1.0));
    r.x -= flap * smoothstep(cx - 3.0, cx + 7.0, r.x);
    r.x -= 0.5 * gWindLeg * sin(r.y * 0.30 - gF * 1.5 + 1.3 * side) * m;
    if (side > 0.0) {                                                   // unloaded right leg: knee gives, heel comes up
        r.y += 4.6 * gLift * smoothstep(832.0, 845.0, q.y);
        r.x += 4.6 * gLift * exp(-sq((r.y - 802.0) / 22.0));
    }
    return r;
}

vec2 srcArmL(vec2 q) {
    vec2 p = invBody(q, gK);
    p.x += gFlareL * exp(-sq((p.y - 722.0) / 17.0));            // elbow out (to his left)
    p.y -= 0.9 * gK.h * smoothstep(725.0, 748.0, p.y);                  // the fist goes deeper into the pocket
    return p;
}
vec2 srcArmR(vec2 q) {
    // in the pocket the arm is part of the body; once it is out it hangs rigidly from the shoulder joint
    // out of the pocket the whole arm belongs to the chest: it takes the chest's turn rigidly. (The soft waist blend
    // sheared the forearm and hand where they hung beside the hip, and left a second image of the fingers.)
    vec2 q0 = invRigid(q, gK);
    vec2 pr = mix(invChest(q0, gK.rc), WAIST + rcw(q0 - WAIST, -gK.rc), gA.outw);
    vec2 p = mix(invSoft(pr, gK), pr + invSoft(SHR, gK) - SHR, gA.outw);
    p = SHR + rcw(p - SHR, gA.sh);                                      // shoulder: the arm swings out to his right
    p = SHR + (p - SHR) / vec2(1.0, 1.0 - gA.fs);                       // the elbow comes back toward us
    float yE = SHR.y + (ELR.y - SHR.y) * gA.lenU;                       // upper arm at its real length once it is side-on
    p.y = p.y < yE ? SHR.y + (p.y - SHR.y) / gA.lenU : p.y - (ELR.y - SHR.y) * (gA.lenU - 1.0);
    // elbow. Everything past the joint is rigid, so try the rigid answer first: where it holds it is exact (the
    // soft iteration alone left ghost pieces of the hand along the forearm's arc while the elbow was opening)
    vec2 rH = ELR + rcw(p - ELR, gA.el);
    vec2 r = dot(rH - ELR, FORE) > 7.0 ? rH : p;
    for (int i = 0; i < 4; i++) {
        float w = smoothstep(-7.0, 7.0, dot(r - ELR, FORE));
        r = ELR + rcw(p - ELR, gA.el * w);
    }
    r.x -= gFlareR * exp(-sq((r.y - 722.0) / 17.0)) * (1.0 - gA.outw);
    // the inner half of the upper arm stays in the body layer: once the arm is out, the sleeve gets its width back
    r.x = 991.0 - (991.0 - r.x) / (1.0 + 0.35 * gA.outw * (1.0 - smoothstep(708.0, 728.0, r.y)));
    // the pocket and the body hid the inner half of the forearm too (the mask tapers to 7 px at the wrist): measured
    // from its outer edge, the sleeve is given an even width down to the cuff. The hand keeps its own proportions.
    gPH = dot(rH - ELR, FORE) > 7.0 ? rH + FORN * SLV_OFF * gA.outw : vec2(-4000.0);   // the hand exists only on the rigid branch
    vec2 ed = r - vec2(991.0, 722.0);
    float al = dot(ed, FORE), ac = dot(ed, FORN);
    float k = mix(1.0, SLV_K, gA.outw * smoothstep(1.0, 24.0, al));
    if (ac < -12.5) k = 1.0;                                             // nothing further than a sleeve's width is sleeve
    r = vec2(991.0, 722.0) + FORE * al + FORN * ac * k;
    return r;
}
// where a point of the drawn right arm (below the elbow) is on screen
vec2 fwdArmR(vec2 s, Arm a, Pose k) {
    s -= FORN * SLV_OFF * a.outw;
    s = ELR + rcw(s - ELR, -a.el);
    s.y += (ELR.y - SHR.y) * (a.lenU - 1.0);
    s = SHR + (s - SHR) * vec2(1.0, 1.0 - a.fs);
    s = SHR + rcw(s - SHR, -a.sh);
    s -= invSoft(SHR, k) - SHR;
    s = WAIST + rcw(s - WAIST, k.rc);
    s = PELV + rcw(s - PELV, k.rp) + k.P;
    return FEETC + rcw(s - FEETC, k.lean);
}
const float HS = 1.5;                                                   // hand size (reference px per unit)
vec2 handPoint(vec2 uv, Arm a) { return WRH + rcw((FORE * uv.x + FORN * uv.y) * HS, -a.wr); }
vec4 cel2(float d, vec3 fillLin, float inkW, float e) {
    float cov = fillAA(d - 0.5 * inkW, e);
    float line = fillAA(abs(d) - 0.5 * inkW, e);
    return vec4(mix(fillLin, srgbToLinear(vec3(0.17, 0.14, 0.22)), line), cov);
}
// the hand the drawing never shows. He holds it out to his right, palm to the sky, and we are behind him: the hand is
// seen from its edge, the thumb on our side standing up off the palm, the fingers a little cupped, one finger showing
// behind the nearest. u.x runs along the forearm, u.y to the sky.
vec4 drawHand(vec2 pA, Arm a, float show, float e) {
    vec2 v = rcw(pA - WRH, a.wr);
    float sup = mix(0.55, 1.0, clamp(a.el / 1.25, 0.0, 1.0));           // the palm turns up as the forearm opens out
    vec2 u = vec2(dot(v, FORE), dot(v, FORN) / sup) / HS;
    if (show <= 0.0 || abs(u.x - 7.0) > 12.0 || abs(u.y - 1.0) > 8.0) return vec4(0.0);
    vec3 skin = srgbToLinear(vec3(0.94, 0.87, 0.86)), shade = srgbToLinear(vec3(0.74, 0.67, 0.76));
    float c1 = 0.28 + a.curl;
    float tone = fillAA(u.y + 0.75 - 0.05 * u.x, e / HS);              // underside in shadow
    vec3 fill = mix(skin, shade, tone);
    vec2 k2 = vec2(12.0, 1.7), t2 = k2 + 2.9 * vec2(cos(c1 + 0.40), sin(c1 + 0.40));
    float dF = smin(sdSegment(u, vec2(8.3, 0.9), k2) - 1.15, sdSegment(u, k2, t2) - 0.95, 0.5);
    vec2 k1 = vec2(12.6, 0.2), t1 = k1 + 3.4 * vec2(cos(c1), sin(c1));
    float dP = sdSegment(u, vec2(-2.0, 0.0), vec2(3.0, -0.2)) - 1.8;
    dP = smin(dP, sdSegment(u, vec2(3.0, -0.2), vec2(8.2, -0.3)) - 2.2, 1.0);
    dP = smin(dP, sdSegment(u, vec2(8.2, -0.4), k1) - 1.5, 0.8);
    dP = smin(dP, sdSegment(u, k1, t1) - 1.2, 0.5);
    vec2 tb = vec2(3.6, 1.0), tt = vec2(6.9, 4.7 - 1.3 * a.curl), tm = mix(tb, tt, 0.55) + vec2(0.3, -0.2);
    float dT = smin(sdSegment(u, tb, tm) - 1.35, sdSegment(u, tm, tt) - 1.05, 0.5);
    vec4 h = cel2(dF * HS, mix(skin, shade, 0.45), 0.6, e);
    vec4 hp = cel2(dP * HS, fill, 0.6, e);
    h = vec4(mix(h.rgb, hp.rgb, hp.a), max(h.a, hp.a));
    vec4 ht = cel2(dT * HS, skin, 0.6, e);
    ht.rgb = mix(ht.rgb, fill, fillAA(dP * HS + 1.1, e) * fillAA(u.y - 1.3, e / HS));   // the thumb's root is part of the palm
    h = vec4(mix(h.rgb, ht.rgb, ht.a), max(h.a, ht.a));
    h.a *= show;
    return h;
}

vec2 srcHead(vec2 q, out vec2 pFace) {
    vec2 p = invChest(invRigid(q, gKH), gKH.rc);
    p.y += 1.3 * gKH.b - 2.8 * gKH.h - 1.1 * catchAt(gF);              // rides the breath; sinks between the shoulders; settles onto the flake
    p.x += 0.6 * gKH.shv;
    p = NECK + rcw(p - NECK, -gTilt);
    pFace = p;
    // turning to his right: the back of the head travels left across the skull
    p = slide(p, HEADC + vec2(0.0, -1.0), vec2(21.0, 15.0), vec2(-3.6 * gTurn, 0.6 * gTurn));
    // hair: every spike bends about its root. Top spikes lean downwind, upwind spikes are pressed in, downwind ones
    // stream out; each has its own flutter, and all of them trail the head when it moves.
    vec2 r = p - HEADC;
    float rad = length(r);
    float k = smoothstep(10.0, 27.0, rad) * (1.0 - smoothstep(662.0, 668.0, p.y));
    float an = rad > 1e-3 ? atan(r.y, r.x) : 0.0;
    float wd = gWindHair - 0.16;
    float fl = sin(gF * 0.93 + an * 5.0) + 0.6 * sin(gF * 0.59 - an * 3.0 + 1.0);      // every tuft on its own delay
    float gu = 0.5 + 0.5 * sin(gF * 0.21 + 0.6 - 0.5 * an);                                // the breeze comes and goes
    float bendA = (0.24 * wd + 0.030 * gHairLag.x + 0.10 * (gu - 0.35)) * (-sin(an)) + (0.030 + 0.055 * gu + 0.06 * gWindHair) * fl;
    r = rcw(r, -bendA * k);
    r /= 1.0 + (0.10 * wd + 0.012 * gHairLag.x) * cos(an) * k;
    return HEADC + r;
}

// cut-out fringe: the masks took a rim of sky and snow with the dark cloth. Nothing on the suit is that light and blue.
// mode 0: body (the stray rim is cut away); 1: legs (repainted as cloth); 2: arms (repainted; pale wrist and gold buttons kept)
vec4 cloth(vec4 c, int mode) {
    float l = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
    float bad = step(0.055, l) * (mode == 2 ? step(c.r, 0.75 * c.b) : 1.0);
    if (mode == 0) c.a *= 1.0 - bad;
    else c.rgb = mix(c.rgb, srgbToLinear(vec3(0.145, 0.175, 0.275)), bad);
    return c;
}
vec4 paintArmR(vec2 pA, float e) {
    vec4 c = cloth(paintLayer(L_ARMR, pA, e), 2);
    // drawn: the hem of the sleeve that the pocket hid, and the folds that open in the crook of the elbow
    float cu = dot(pA - WRR, FORE), cv = dot(pA - WRR, FORN);
    float show = ramp(gF, 44.5, 49.0);
    vec4 cuff = celShape(sdBox(vec2(cu + 0.9, cv + 1.2), vec2(1.3, 3.5)) - 0.5, vec3(0.135, 0.165, 0.265), vec3(0.06, 0.08, 0.15), 0.6, e);
    cuff.a *= show;
    c = vec4(mix(c.rgb, cuff.rgb, cuff.a), max(c.a, cuff.a));
    float fo = smoothstep(0.35, 0.95, gA.el);
    vec2 cr = ELR + FORN * 5.6 - FORE * 0.5;
    float dl = min(sdSegment(pA, cr, ELR + FORN * 0.3 + FORE * 1.5), sdSegment(pA, cr - FORE * 2.2 + FORN * 0.2, ELR - FORE * 5.0 + FORN * 1.2));
    c.rgb = mix(c.rgb, srgbToLinear(vec3(0.06, 0.08, 0.15)), fo * fillAA(dl - 0.32, e));
    return c;
}

// figure coverage at a figure-space point (for the cast shadow)
float figAlpha(vec2 u, float e) {
    vec2 pf;
    float a = paintLayer(L_LEGL, srcLeg(u, ANL, HIPL, -1.0), e).a;
    a = max(a, paintLayer(L_LEGR, srcLeg(u, ANR, HIPR, 1.0), e).a);
    if (u.y < 770.0) {
        vec2 pA = srcArmR(u);
        a = max(a, paintLayer(L_BODY, srcBody(u), e).a);
        a = max(a, paintLayer(L_ARML, srcArmL(u), e).a);
        a = max(a, paintLayer(L_ARMR, pA, e).a);
        a = max(a, drawHand(gPH, gA, ramp(gF, 44.0, 48.0), e).a);
        if (u.y < 690.0) a = max(a, paintLayer(L_HEAD, srcHead(u, pf), e).a);
    }
    return a;
}

// ------------------------------------------------------------------ snow
// One depth of snow. u: position in px (y down); the whole sheet has already been carried sideways by the wind.
float snowLayer(vec2 u, float t, float cell, float fall, float rMin, float rMax, float blur, float seed, float dens, float slant) {
    float acc = 0.0;
    for (int k = 0; k < 2; k++) {
        float fk = float(k);
        vec2 uu = u + vec2(fk * 0.37 * cell, fk * 0.61 * cell);
        uu.y -= t * fall * (1.0 + 0.23 * fk);
        vec2 g = uu / cell;
        vec2 id = floor(g);
        vec3 rnd = hash32(id + seed + 31.0 * fk);
        float sw = 0.11 * sin(t * (1.3 + 1.6 * rnd.z) + 6.28 * rnd.x) + 0.04 * sin(t * 3.1 + 9.0 * rnd.y);
        vec2 c = vec2(0.27 + 0.46 * rnd.x + sw, 0.27 + 0.46 * rnd.y + 0.03 * sin(t * 2.3 + 5.0 * rnd.x));
        vec2 d = (g - id - c) * cell;
        float sl = slant * (0.45 + 1.1 * rnd.y);
        d = vec2(d.x - sl * d.y, d.y) * vec2(1.0 + 0.25 * rnd.z, 1.0) / vec2(1.0 + (0.2 + 0.7 * rnd.x) * abs(sl), 1.0);   // streaks when it blows
        float r = mix(rMin, rMax, rnd.z * rnd.z);
        r *= 1.0 + 0.10 * sin(2.0 * atan(d.y, d.x + 1e-4) + 6.28 * rnd.x + t * (1.0 + 2.0 * rnd.y)) * step(8.0, rMin);
        float a = 1.0 - smoothstep(r - blur, r + blur, length(d));
        acc = max(acc, a * step(1.0 - dens, hash12(id + seed * 1.7 + 5.0 * fk)));
    }
    return acc;
}
// snow blown along the ground
float spindrift(vec2 g, float W, float G) {
    float y = max(g.y - 712.0, 2.0);
    float s = y / 140.0;
    vec2 u = vec2((g.x - 958.0) / s - W * 14.0, 60.0 * log(y));
    float n = fbm(u * vec2(0.010, 0.085), 3) + 0.5 * fbm(u * vec2(0.03, 0.2) + 7.0, 2);
    return smoothstep(0.10, 0.75, n) * G * smoothstep(730.0, 800.0, g.y);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---------------- state for this frame
    gF = f;
    gK = poseAt(f);
    gKH = poseAt(f - 2.5);
    gA = armAt(f);
    gWind = windAt(f);
    gWindHair = windAt(f - 1.0);                           // the gust reaches the hair first,
    gWindLate = windAt(f - 3.0);                           // then the jacket tails,
    gWindLeg = windAt(f - 4.5) - 0.16 - 0.30 * jiggle(f, 46.0, 0.9, 4.5) + 0.26 * max(sin(f * 0.29 + 2.0), 0.0);                     // then the trousers
    gLift = liftAt(f);
    gTurn = turnAt(f);
    gTilt = tiltAt(f);
    gFlareL = 2.5 * gK.h + 1.4 * bump(f, 9.0, 12.0) + 0.7 * (1.0 - gK.b) + 3.4 * ramp(f, 45.0, 57.0) + 0.9 * jiggle(f, 57.0, 1.2, 6.0) - 1.0 * ramp(f, 66.0, 73.0);
    gFlareR = 1.9 * hunchAt(f - 1.0) + 0.6 * (1.0 - breathAt(f - 1.0)) + 2.6 * bump(f, 39.5, 6.5);
    Pose kOld = poseAt(f - 7.0);
    vec2 headNow = fwdBody(HEADC, gKH) + rcw(HEADC - NECK, gTilt) - (HEADC - NECK);
    vec2 headOld = fwdBody(HEADC, kOld) + rcw(HEADC - NECK, tiltAt(f - 4.5)) - (HEADC - NECK);
    gHairLag = headOld - headNow;
    float W = 0.0;                                         // how far the wind has carried the air so far
    for (int i = 0; i < 18; i++) W += windAt(f * (float(i) + 0.5) / 18.0);
    W *= f / 18.0;
    float G = gustAt(f);
    float handShow = ramp(f, 44.0, 48.0);

    // ---------------- camera: a creep toward him; the gust buffets it
    float u01 = clamp(f / 72.0, 0.0, 1.0);
    float push = mix(u01, u01 * u01 * (3.0 - 2.0 * u01), 0.5);
    float vh = mix(1080.0, 780.0, push);
    vec2 c = mix(vec2(960.0, 540.0), vec2(972.0, 728.0), push);
    c += 0.7 * vec2(sin(t * 0.9), cos(t * 0.7));
    c += G * vec2(1.8 * sin(f * 0.9) + 2.5, 1.1 * sin(f * 1.3 + 1.0));
    c.x += 0.35 * (headNow.x - HEADC.x);
    c.y = clamp(c.y, 0.5 * vh + 1.0, 1080.0 - 0.5 * vh - 1.0);
    c.x = clamp(c.x, vh * 8.0 / 9.0 + 1.0, 1920.0 - vh * 8.0 / 9.0 - 1.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // the dolly is a move in depth: what stands near the lens (frame edges, foreground rubble) opens faster
    // than the far city. Nothing changes within 170 px of him, so his feet stay on their ground.
    vec2 dq = (q - VP) * vec2(1.0, 1.3);
    float par = 0.10 * push * smoothstep(170.0, 900.0, length(dq));
    vec2 qb = VP + (q - VP) / (1.0 + par);

    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    // the traced sky is stepped: where the paint above and below is nearly the same colour (open sky, cloud bellies),
    // the steps are blended away. Buildings and cloud edges differ too much and stay crisp.
    if (qb.y < 692.0) {
        vec3 s1 = paintLayer(L_BG, qb + vec2(3.0, -26.0), e).rgb, s2 = paintLayer(L_BG, qb + vec2(-2.0, -11.0), e).rgb;
        vec3 s3 = paintLayer(L_BG, qb + vec2(2.0, 11.0), e).rgb, s4 = paintLayer(L_BG, qb + vec2(-3.0, 26.0), e).rgb;
        vec3 d1 = max(max(abs(s1 - lin), abs(s2 - lin)), max(abs(s3 - lin), abs(s4 - lin)));
        float dm = max(d1.r, max(d1.g, d1.b));
        lin = mix(lin, (lin * 2.0 + s1 + 2.0 * s2 + 2.0 * s3 + s4) / 8.0, 1.0 - smoothstep(0.035, 0.085, dm));
    }

    // ---------------- dawn: the sun edges up, the horizon warms all shot long
    float warm = 0.10 + 0.90 * ramp(f, 0.0, 71.0);
    warm += 0.05 * sin(t * 1.3);
    vec2 sun = SUN - vec2(0.0, 5.0 * ramp(f, 0.0, 72.0));
    vec2 sd = (qb - sun) / vec2(760.0, 150.0);
    float band = exp(-dot(sd, sd)) * (1.0 - smoothstep(700.0, 790.0, qb.y));
    vec2 sc = (qb - sun) / vec2(120.0, 62.0);
    float core = exp(-dot(sc, sc)) * (1.0 - smoothstep(694.0, 716.0, qb.y));
    vec3 peach = srgbToLinear(vec3(1.00, 0.66, 0.50));
    vec3 gold  = srgbToLinear(vec3(1.00, 0.88, 0.62));
    lin = mix(lin, lin * vec3(1.20, 1.00, 0.86) + 0.14 * peach, 0.75 * warm * band);
    lin += gold * 0.55 * warm * core;
    float field = smoothstep(700.0, 860.0, qb.y) * exp(-sq((qb.x - sun.x) / 520.0)) * (1.0 - smoothstep(860.0, 1080.0, qb.y));
    lin += peach * 0.045 * warm * field;

    // ---------------- rusted rebar; the bars hanging under the broken deck swing in the gust
    vec2 pr = qb;
    float hang = smoothstep(1420.0, 1460.0, pr.x) * (1.0 - smoothstep(660.0, 700.0, pr.y));
    float hk = clamp((pr.y - 555.0) / 100.0, 0.0, 1.0);
    pr.x -= hang * hk * hk * (5.0 * (windAt(f - 3.0) - 0.16) + 1.2 * gWind * sin(f * 0.8 + pr.x * 0.05));
    lin = over(lin, paintLayer(L_REBAR, pr, e));

    // ---------------- his shadow: the low sun throws it toward the lens; it is cast from the posed body, so the
    // hips, the shoulders and the arm that goes out are all in it
    vec3 snowCol = srgbToLinear(vec3(0.93, 0.96, 1.00));
    float gy = q.y - FEETC.y;
    if (gy > -3.0 && gy < 300.0) {
        vec2 uS = vec2(FEETC.x + (q.x - FEETC.x - 0.34 * gy) / (1.0 + gy / 300.0), FEETC.y - gy / 1.12);
        if (uS.x > 898.0 && uS.x < 1062.0 && uS.y > 622.0) {
            float sa = figAlpha(uS, e * (1.5 + gy / 50.0));
            float sh = sa * (0.30 + 0.30 * warm) * (1.0 - smoothstep(150.0, 290.0, gy)) * smoothstep(-3.0, 1.0, gy);
            lin = mix(lin, lin * vec3(0.52, 0.62, 0.90), sh);
        }
    }
    // contact shade under the soles
    float cs = exp(-sq((q.y - 852.5) / 2.2)) * (exp(-sq((q.x - 945.0) / 9.0)) + exp(-sq((q.x - 974.0) / 9.0)) * (1.0 - 0.5 * gLift));
    lin = mix(lin, lin * vec3(0.66, 0.72, 0.92), 0.35 * cs);

    // ---------------- snow behind him: two depths in the world, carried by the wind
    float slant = 0.9 * (windAt(f - 7.0 * (fragCoord.x / iResolution.x - 0.35)) - 0.16);
    float far = snowLayer(q + vec2(-2.2 * W, 0.0), t, 46.0, 46.0, 1.2, 2.6, 0.7, 3.0, 0.55, 0.5 * slant);
    lin = mix(lin, snowCol, 0.80 * far);
    vec2 qm = VP + (q - VP) * (1.0 + 0.06 * push);
    float mf = snowLayer(qm + vec2(57.0 - 3.6 * W, 211.0), t, 78.0, 84.0, 2.2, 4.4, 0.9, 7.0, 0.60, 0.7 * slant);
    lin = mix(lin, snowCol, 0.86 * mf);
    lin = mix(lin, snowCol, 0.42 * spindrift(q, W, G + 0.02));

    // ---------------- breath. He faces away, so it leaves on the far side of his head and is painted BEHIND him:
    // only what the air carries past his cheek shows. Each breath is a string of small puffs let out one after
    // another, so it starts narrow at mouth height, lengthens downwind and thins out.
    if (abs(q.x - headNow.x - 60.0) < 130.0 && abs(q.y - headNow.y + 24.0) < 78.0) {
        vec3 puffCol = srgbToLinear(vec3(0.97, 0.98, 1.00));
        for (int i = 0; i < 5; i++) {
            float age = f - EX[i];
            if (age <= 0.0 || age > 31.0) continue;
            float sz = EXA[i];
            vec2 m0 = fwdBody(HEADC, poseAt(EX[i] - 2.5)) + vec2(9.0 + 5.0 * turnAt(EX[i]), 9.5);
            float acc = 0.0;
            for (int j = 0; j < 5; j++) {
                float fj = float(j);
                float te = EX[i] + 0.9 * fj * (0.6 + 0.6 * sz);
                float aj = f - te;
                if (aj <= 0.0) continue;
                float ws = 0.0;
                for (int n = 0; n < 4; n++) ws += windAt(te + aj * (float(n) + 0.5) / 4.0);
                ws *= aj / 4.0;
                float l = clamp(aj / (14.0 + 10.0 * sz), 0.0, 1.0);
                vec2 pc = m0 + vec2(9.0 * sz * (1.0 - exp(-aj / 3.0)) + 0.55 * aj + 3.2 * ws + 0.8 * sin(aj * 0.5 + fj + float(i)),
                                    -0.80 * aj - 1.6 * sqrt(l) * fj * 0.4 + 0.9 * sin(aj * 0.33 + 2.0 * fj));
                float rad = (3.0 + 12.5 * sqrt(l)) * (0.55 + 0.65 * sz) * (1.0 - 0.10 * fj);
                float nz = fbm(q * 0.21 + vec2(-f * 0.07, 7.0 * float(i) + fj), 2);
                float dd = length((q - pc) / vec2(1.35, 1.0)) / max(rad, 0.5);
                float al = (1.0 - smoothstep(0.15, 1.0, dd + 0.40 * nz)) * smoothstep(0.0, 1.5, aj) * (1.0 - smoothstep(0.40, 1.0, l));
                acc = max(acc, al);
            }
            lin = mix(lin, lin * vec3(0.62, 0.71, 0.96), 0.50 * smoothstep(0.0, 0.5, acc));
            lin = mix(lin, puffCol, 0.90 * smoothstep(0.04, 0.45, acc) * (0.6 + 0.4 * sz));
        }
    }

    // the little burst of snow where the right heel comes down again: behind the shoe, so it shows beside it
    {
        float a = f - 29.2;
        if (a > 0.0 && a < 14.0) {
            float gr = a / 14.0;
            vec2 d = (q - vec2(977.0 + 7.0 * gr, 851.5 - 4.0 * sqrt(gr))) / vec2(10.0 + 13.0 * gr, 2.6 + 4.5 * gr);
            float n = fbm(q * 0.25 + vec2(-f * 0.2, 3.0), 2);
            float pfv = (1.0 - smoothstep(0.4, 1.0, length(d) + 0.35 * n)) * (1.0 - gr) * (1.0 - gr);
            lin = mix(lin, snowCol, 0.75 * pfv);
        }
    }

    // snow gives under the heel as it peels up: a few crumbs roll off the back of the shoe
    for (int i = 0; i < 4; i++) {
        float fi = float(i), a = f - 11.8 - 1.1 * fi;
        if (a > 0.0 && a < 9.0) {
            vec2 pp = vec2(978.5 + 1.6 * fi + (0.9 + 0.3 * fi) * a, 848.5 - 1.2 * a + 0.20 * a * a + 0.6 * fi);
            pp.y = min(pp.y, 852.2);
            float rr = 1.15 - 0.12 * fi;
            lin = mix(lin, lin * vec3(0.66, 0.72, 0.92), 0.5 * (1.0 - smoothstep(rr, rr + 1.6, length(q - pp - vec2(0.5, 0.9)))) * (1.0 - smoothstep(6.0, 9.0, a)));
            lin = mix(lin, snowCol, (1.0 - smoothstep(rr - 0.5, rr + 0.5, length(q - pp))) * (1.0 - smoothstep(6.0, 9.0, a)));
        }
    }
    {   // the dent the heel leaves while it is up
        float dn = exp(-sq((q.x - 975.0) / 5.5) - sq((q.y - 852.6) / 1.5)) * gLift;
        lin = mix(lin, lin * vec3(0.60, 0.68, 0.90), 0.55 * dn);
    }

    // ---------------- the figure
    vec2 pf;
    vec2 pLL = srcLeg(q, ANL, HIPL, -1.0);
    vec2 pLR = srcLeg(q, ANR, HIPR, 1.0);
    vec2 pB = srcBody(q);
    vec2 pAL = srcArmL(q);
    vec2 pAR = srcArmR(q);
    vec2 pHd = gPH;
    vec2 pH = srcHead(q, pf);

    // drawn: the right hand, behind the body so it comes out of the pocket
    vec4 hand = drawHand(pHd, gA, handShow, e);
    hand.rgb = mix(hand.rgb, hand.rgb * vec3(1.08, 0.97, 0.88) + 0.05 * peach, warm);     // the dawn reaches the palm
    lin = over(lin, hand);

    float soleA = 0.0;
    vec4 legL = cloth(paintLayer(L_LEGL, pLL, e), 1);
    vec4 legR = cloth(paintLayer(L_LEGR, pLR, e), 1);
    // drawn: the sole of the lifted right heel, toe still in the snow
    {
        float lift = 4.6 * gLift;
        float yy = (q.y - (852.3 - lift)) / max(lift, 0.05);
        float halfW = mix(6.6, 4.2, clamp(yy, 0.0, 1.0));
        float dS = max(abs(q.x - 973.4) - halfW, max(-(q.y - (851.3 - lift)), q.y - 852.6));
        vec4 sole = celShape(dS, vec3(0.15, 0.17, 0.24), vec3(0.09, 0.10, 0.15), 0.5, e);
        sole.a *= smoothstep(0.15, 0.5, gLift);
        lin = over(lin, sole);
        soleA = sole.a;
    }
    vec4 body = cloth(paintLayer(L_BODY, pB, e), 0);
    vec4 armL = cloth(paintLayer(L_ARML, pAL, e), 2);
    vec4 armR = paintArmR(pAR, e);
    vec4 head = paintLayer(L_HEAD, pH, e);

    // dawn catches the hair on the sun's side; the dark suit keeps its clean ink contour
    float dH = layerDist(L_HEAD, pH);
    float rH = smoothstep(-2.2, -0.3, dH) * clamp(layerDist(L_HEAD, pH - vec2(1.5, 0.0)) - dH, 0.0, 1.0) * (1.0 - smoothstep(656.0, 662.0, pH.y));
    head.rgb += peach * 0.44 * warm * rH;
    // and the shoulder and sleeve on the sun's side (never below the shoulder blade, never on a cut edge)
    float dB = layerDist(L_BODY, pB);
    float rB = smoothstep(-2.0, -0.3, dB) * clamp(layerDist(L_BODY, pB + vec2(-1.3, -1.0)) - dB, 0.0, 1.0) * (1.0 - smoothstep(698.0, 712.0, pB.y));
    body.rgb += peach * 0.15 * warm * rB;
    float dAL = layerDist(L_ARML, pAL);
    float rAL = smoothstep(-2.0, -0.3, dAL) * clamp(layerDist(L_ARML, pAL + vec2(-1.5, -0.4)) - dAL, 0.0, 1.0) * (1.0 - smoothstep(708.0, 724.0, pAL.y));
    armL.rgb += peach * 0.12 * warm * rAL;
    // drawn: the jacket back pulls into creases toward the shoulder that is raised
    {
        float cz = ramp(f, 46.0, 55.0);
        float dcr = min(sdSegment(pB, vec2(966.0, 715.0), vec2(977.5, 697.0)), sdSegment(pB, vec2(961.5, 724.0), vec2(970.0, 709.5)));
        dcr = min(dcr, sdSegment(pB, vec2(970.5, 728.0), vec2(978.5, 713.0)));
        body.rgb = mix(body.rgb, srgbToLinear(vec3(0.06, 0.08, 0.15)), 0.85 * cz * fillAA(dcr - 0.30, e));
    }

    // snow that settled on his shoulders rides the body; the shiver shakes it off
    float keep = 1.0 - smoothstep(34.0, 36.5, f);
    float sp = 0.0;
    sp = max(sp, 1.0 - smoothstep(0.6, 1.2, length((pB - vec2(943.0, 683.6) + vec2(0.0, 0.22 * (pB.x - 943.0))) * vec2(0.30, 1.0))));
    sp = max(sp, 1.0 - smoothstep(0.5, 1.0, length((pB - vec2(950.5, 681.9)) * vec2(0.8, 1.0))));
    sp = max(sp, 1.0 - smoothstep(0.6, 1.1, length((pB - vec2(972.5, 683.2) - vec2(0.0, 0.25 * (pB.x - 972.5))) * vec2(0.42, 1.0))));
    body.rgb = mix(body.rgb, snowCol, sp * keep);

    lin = over(lin, legL);
    lin = over(lin, legR);
    lin = over(lin, body);
    lin = over(lin, armL);
    lin = over(lin, armR);

    // drawn: cheek and jaw come into view under the hair as the head turns, then the ear over it
    {
        vec2 cc = vec2(964.5 + 3.4 * gTurn, 659.8);
        vec2 rr = vec2(6.4, 8.4);
        float dC = (length((pf - cc) / rr) - 1.0) * 6.4;
        dC = max(dC, 958.0 - pf.x);
        vec4 cheek = celShape(dC, vec3(0.95, 0.80, 0.77), vec3(0.17, 0.14, 0.22), 0.5, e);
        cheek.a *= smoothstep(0.04, 0.25, gTurn);
        lin = over(lin, cheek);
    }
    lin = over(lin, head);
    float figA = max(max(max(legL.a, legR.a), max(body.a, armL.a)), max(max(armR.a, head.a), max(hand.a, soleA)));
    {
        float te = smoothstep(0.25, 0.8, gTurn);
        vec2 ce = vec2(971.4 + 1.3 * gTurn, 659.8);
        float dE = (length((pf - ce) / vec2(1.25, 2.3)) - 1.0) * 1.25;
        vec4 ear = celShape(dE, vec3(0.93, 0.76, 0.74), vec3(0.17, 0.14, 0.22), 0.45, e);
        ear.a *= te;
        lin = over(lin, ear);
        // snow in his hair
        float hsn = max(1.0 - smoothstep(0.7, 1.5, length(pH - vec2(948.0, 641.0))), 1.0 - smoothstep(0.6, 1.3, length(pH - vec2(964.5, 638.5))));
        lin = mix(lin, snowCol, hsn * head.a * (1.0 - smoothstep(31.0, 34.0, f)));
    }

    // the snow he shook off, thrown downwind
    for (int i = 0; i < 6; i++) {
        float fi = float(i);
        vec2 s0 = i < 4 ? vec2(941.5 + 9.0 * fi + (i > 1 ? 9.5 : 0.0), 684.0) : vec2(948.0 + 16.0 * (fi - 4.0), 640.0);
        float t0 = i < 4 ? 33.6 + 0.9 * hash12(vec2(fi, 5.0)) + 0.4 * fi : 31.5 + fi - 4.0;
        float a = f - t0;
        if (a > 0.0 && a < 13.0) {
            float h1 = hash12(vec2(fi, 3.0)), h2 = hash12(vec2(fi, 9.0));
            vec2 pp = fwdBody(s0, poseAt(t0)) + vec2((4.2 + 3.0 * h1) * a + 0.8 * sin(a * 0.9 + fi), (-1.5 + 1.6 * h2) * a + (0.07 + 0.05 * h1) * a * a);
            float rr = (1.1 - 0.05 * a) * (0.7 + 0.5 * h2);
            vec2 dv = (q - pp) * vec2(0.55, 1.0);
            lin = mix(lin, snowCol, (1.0 - smoothstep(rr - 0.5, rr + 0.5, length(dv))) * (1.0 - smoothstep(7.0, 13.0, a)));
        }
    }
    // ---------------- new snow settles on him once the gust has passed and stays: left shoulder, hair, collar.
    // Each flake falls in the frame of the part it lands on, so it meets it exactly and then rides it.
    for (int i = 0; i < 3; i++) {
        vec2 s0 = i == 0 ? vec2(942.5, 684.2) : (i == 1 ? vec2(953.0, 636.5) : vec2(966.0, 674.6));
        float tl = i == 0 ? 51.0 : (i == 1 ? 57.5 : 62.5);
        float uu = clamp((f - tl + 15.0) / 15.0, 0.0, 1.0);
        vec2 off = (1.0 - uu) * vec2(-16.0 - 5.0 * float(i) + 3.0 * sin(f * 0.45 + float(i)), -66.0);
        vec2 pp = (i == 1 ? pH : pB) - s0 - off;
        float landed = step(tl, f);
        float d = length(pp * vec2(mix(1.0, 0.7, landed), 1.0));
        float rr = mix(1.5, 1.2, landed);
        lin = mix(lin, snowCol, (1.0 - smoothstep(rr - 0.5, rr + 0.5, d)) * step(tl - 15.0, f) * 0.95);
    }

    // ---------------- the one flake he sees. The gust carries it over his head from the left, it sinks to his right,
    // his head follows it, and the hand comes out to meet it where it is going to be.
    {
        const float FC = 64.0;
        vec2 rest = vec2(9.6, 3.0);                                       // on the palm, at the root of the fingers
        vec2 palmC = fwdArmR(handPoint(rest, armAt(FC)), armAt(FC), poseAt(FC));
        vec2 palmN = fwdArmR(handPoint(rest, gA), gA, gK);
        float uu = clamp((f - 33.0) / (FC - 33.0), 0.0, 1.0);
        vec2 fp = vec2(mix(872.0, palmC.x + 20.0, smoothstep(0.0, 0.42, uu)) - 20.0 * smoothstep(0.42, 1.0, uu)
                       + 7.0 * sin(uu * 11.0) * (1.0 - uu),
                       mix(552.0, palmC.y, pow(uu, 1.35)) - 9.0 * sin(uu * 3.14159) * (1.0 - uu));
        float landed = step(FC, f);
        fp = mix(fp, palmN, landed);
        float rr = mix(2.3, 2.7, ramp(f, 60.0, 64.0)) * (1.0 - 0.12 * ramp(f, 68.0, 73.0));
        vec2 dd = (q - fp) * vec2(1.0, mix(1.0, 1.3, landed));
        float fa = (1.0 - smoothstep(rr - 0.6, rr + 0.6, length(dd))) * smoothstep(33.0, 36.0, f);
        float halo = exp(-dot(dd, dd) / 26.0) * 0.16 * smoothstep(33.0, 37.0, f) * (1.0 - figA);
        lin = mix(lin, lin * vec3(0.55, 0.64, 0.92), 0.22 * (1.0 - smoothstep(rr, rr + 3.0, length(dd))) * ramp(f, 62.0, 65.0) * (1.0 - figA));   // a blue edge, so it reads on the bright horizon
        lin = mix(lin, vec3(1.0), clamp(fa + halo, 0.0, 1.0));
    }

    // ---------------- snow in front of him
    vec2 qn = VP + (q - VP) * (1.0 + 0.16 * push);
    float mid = snowLayer(qn + vec2(311.0 - 5.2 * W, 97.0), t, 124.0, 112.0, 3.0, 5.2, 2.3, 11.0, 0.62, 0.55 * slant);
    lin = mix(lin, snowCol, (0.72 - 0.20 * figA) * mid);
    lin = mix(lin, snowCol, 0.30 * spindrift(q + vec2(140.0, 0.0), W * 1.3, G + 0.01) * smoothstep(846.0, 870.0, q.y));

    // near snow: big, soft, close to the lens, so the dolly does not scale it; kept off his head and the hand
    vec2 s = vec2(fragCoord.x, iResolution.y - fragCoord.y) * (1080.0 / iResolution.y);
    s += (c - vec2(960.0, 540.0)) * 1.6;
    float near = snowLayer(s + vec2(-12.0 * W, 0.0), t, 400.0, 300.0, 15.0, 28.0, 15.0, 23.0, 0.85, 0.5 * slant);
    lin = mix(lin, mix(snowCol, vec3(1.0), 0.3), 0.40 * near * sqrt(near) * (1.0 - 0.9 * figA) * smoothstep(100.0, 230.0, length(q - headNow - vec2(30.0, 40.0))));

    lin *= mix(vec3(0.96, 0.97, 1.00), vec3(1.035, 1.0, 0.975), warm);
    return lin;
}
