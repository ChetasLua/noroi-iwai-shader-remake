// d5  Hollow Purple. See RIG.md. Parts: head, body, arml (frame left, red orb), armr (frame right, blue orb).
// f0 blue ignites, f9 red ignites, f19-27 wind-up, f27-36 he tosses the orbs up, f35-45 his hands pull them together,
// f44-45.2 they squeeze to a point, f45.6 impact frame, f46-49 purple blooms, f49.5-54 squash, f54 thrust and release.

#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.28

const float PI_ = 3.14159265;
const vec2 RC = vec2(189.0, 475.0);      // red orb centre in the picture
const vec2 BC = vec2(1735.0, 500.0);     // blue orb centre
const float ORB_R = 74.0;
const vec2 MERGE = vec2(960.0, 660.0);

const vec2 SHL = vec2(735.0, 690.0), ELL = vec2(478.0, 875.0), WRL = vec2(262.0, 735.0), KNL = vec2(190.0, 610.0);
const vec2 SHR = vec2(1185.0, 700.0), ELR = vec2(1415.0, 895.0), WRR = vec2(1655.0, 745.0), KNR = vec2(1745.0, 615.0);
const vec2 NECK = vec2(962.0, 418.0), HROOT = vec2(965.0, 262.0), BPIV = vec2(960.0, 760.0);

struct Base { vec2 off; float s; float roll; };
struct Arm { float sh; float el; float wr; float fg; vec2 d; float gr; };
struct Head { vec2 off; float tilt; vec2 look; float grin; };

// ---- body: float, lean toward each ignition, sink before the throw, surge, jolt, hunch, thrown back ----
Base bodyBase(float f) {
    float t = f / 24.0;
    float ant = ramp(f, 19.0, 26.0) * (1.0 - ramp(f, 27.0, 30.5));
    float thr = snap(f, 27.0, 9.0) * (1.0 - 0.6 * ramp(f, 36.0, 45.0));
    float gath = ramp(f, 35.5, 44.5) * (1.0 - 0.7 * ramp(f, 45.6, 48.0));
    float jolt = jiggle(f, 45.6, 2.2, 5.0);
    float sq = ramp(f, 49.5, 53.5) * (1.0 - ramp(f, 54.0, 55.0));
    float push = ramp(f, 54.0, 55.5) * (1.0 - ramp(f, 55.5, 58.0));
    float rec = snap(f, 55.5, 5.0);
    Base b;
    b.off = vec2(5.0 * sin(t * 1.3 + 0.7) + 6.0 * jiggle(f, 0.0, 1.1, 4.0) - 6.0 * jiggle(f, 9.0, 1.0, 4.0) - 5.0 * gath,
                 7.0 * sin(t * 2.1) + 3.0 * sin(t * 3.4 + 1.0) + 14.0 * ant - 16.0 * thr + 12.0 * gath + 9.0 * jolt + 10.0 * sq - 8.0 * push - 18.0 * rec);
    b.s = 1.0 - 0.06 * ant + 0.03 * thr + 0.03 * gath - 0.02 * jolt + 0.03 * sq + 0.035 * push - 0.07 * rec;
    b.roll = 0.010 * sin(t * 1.7) + 0.014 * jiggle(f, 0.0, 1.1, 4.0) - 0.016 * jiggle(f, 9.0, 1.0, 4.0) - 0.012 * thr * (1.0 - ramp(f, 34.0, 40.0)) + 0.014 * gath + 0.010 * jolt - 0.012 * sq;
    return b;
}
vec2 bInv(vec2 q, Base b) { return BPIV + rot2(-b.roll) * (q - BPIV - b.off) / b.s; }
vec2 bFwd(vec2 p, Base b) { return BPIV + b.off + b.s * (rot2(b.roll) * (p - BPIV)); }

// ---- shoulders: each lifts and rolls ahead of its arm (about 2 frames before the elbow), hunches into the gather and
// the squash, drops on the release. Offset of the shoulder joint in reference pixels; the body layer is slid by it
// and the arm rides it. sg = +1 frame-left arm, -1 frame-right (which runs later).
vec2 shoulderOff(float f, float sg) {
    float d = sg > 0.0 ? 0.0 : 1.3;
    float ant = ramp(f, 17.0 + d, 24.0 + d) * (1.0 - ramp(f, 24.5 + d, 27.5 + d));
    float up = snap(f, 25.0 + d, 8.0);
    float relax = ramp(f, 46.0, 49.0);
    float gath = ramp(f, 33.5 + d, 43.0) * (1.0 - relax);
    float jolt = jiggle(f, 45.6, 2.5, 5.0);
    float sq = ramp(f, 49.0, 53.0) * (1.0 - ramp(f, 53.6, 55.0));
    float rel = snap(f, 54.0, 5.0);
    float y = 8.0 * ant - 26.0 * up * (1.0 - 0.4 * relax) - 12.0 * gath + 6.0 * jolt - 14.0 * sq + 18.0 * rel + 2.0 * sin(f / 24.0 * 2.2 + sg);
    float x = sg * (-7.0 * ant + 5.0 * up + 12.0 * gath + 9.0 * sq - 12.0 * rel);
    return vec2(x, y);
}

// ---- arms. Angles in the arm's own sense: + = shoulder lifts the elbow, elbow flexes, wrist and fingers close inward ----
Arm armL(float f) {                                              // frame left, red orb, ignites at f9
    float t = f / 24.0;
    float idle = 1.0 - ramp(f, 5.0, 9.5);
    float ign = jiggle(f, 9.0, 1.7, 4.5);
    float ant = ramp(f, 19.0, 26.0) * (1.0 - ramp(f, 26.5, 29.5));
    float thS = snap(f, 27.0, 9.0), thE = snap(f, 28.5, 8.0), thW = snap(f, 31.0, 6.0);
    float hold = ramp(f, 37.0, 45.0);
    float gS = ramp(f, 34.5, 43.0), gE = ramp(f, 36.5, 44.6), gW = ramp(f, 37.0, 45.0);   // the pull: shoulder, then elbow, then wrist and fingers
    float jolt = jiggle(f, 45.6, 2.6, 5.0);
    float kick = bump(f, 45.2, 3.2);
    float strain = ramp(f, 46.0, 50.0);
    float sq = ramp(f, 49.5, 53.5) * (1.0 - ramp(f, 54.0, 55.0));
    float rel = snap(f, 54.0, 4.5);
    float tA = (0.25 * ramp(f, 38.0, 41.0) + 0.75 * ramp(f, 40.0, 45.0) + 0.5 * sq) * (1.0 - ramp(f, 54.0, 55.0));
    float trem = tA * (sin(f * 4.3) + 0.6 * sin(f * 7.9 + 1.0));
    float trem2 = tA * sin(f * 5.6 + 2.0);
    Arm a;
    a.sh = 0.012 * sin(t * 1.9 + 0.4) - 0.05 * idle + 0.03 * ign - 0.04 * ant + 0.20 * thS - 0.04 * hold - 0.035 * gS + 0.03 * jolt - 0.03 * strain + 0.05 * sq - 0.05 * rel;
    a.el = 0.020 * sin(t * 2.3 + 1.0) - 0.12 * idle - 0.07 * ign - 0.07 * ant + 0.70 * thE + 0.05 * hold + 0.09 * gE - 0.12 * jolt - 0.10 * strain + 0.10 * sq - 0.12 * rel + 0.010 * trem;
    a.wr = 0.030 * sin(t * 2.9 + 2.0) - 0.22 * idle + 0.18 * ign - 0.12 * ant - 0.30 * (thE - thW) + 0.35 * thW + 0.08 * hold + 0.20 * gW - 0.16 * jolt - 0.10 * kick + 0.02 * strain + 0.12 * sq - 0.38 * rel + 0.022 * trem;
    a.fg = 0.22 * idle - 0.16 * ign + 0.12 * ant - 0.22 * bump(f, 30.0, 7.0) + 0.14 * hold + 0.20 * gW - 0.20 * kick + 0.08 * strain + 0.16 * sq - 0.46 * rel + 0.03 * trem2;
    a.d = vec2(-9.0 * kick, 4.0 * idle + 12.0 * ant - 7.0 * thS * (1.0 - 0.5 * hold) - 4.0 * strain) + shoulderOff(f, 1.0);
    a.gr = 0.34 * ramp(f, 54.0, 58.5);
    return a;
}
Arm armR(float f) {                                              // frame right, blue orb, ignites at f0
    float t = f / 24.0;
    float ign = jiggle(f, 0.0, 1.5, 4.0);
    float symp = jiggle(f, 9.5, 1.2, 5.0);
    float ant = ramp(f, 20.5, 27.0) * (1.0 - ramp(f, 27.5, 30.5));
    float thS = snap(f, 28.2, 9.0), thE = snap(f, 29.6, 8.5), thW = snap(f, 32.3, 6.0);
    float hold = ramp(f, 38.0, 45.0);
    float gS = ramp(f, 35.6, 43.4), gE = ramp(f, 37.8, 44.8), gW = ramp(f, 38.4, 45.0);
    float jolt = jiggle(f, 45.6, 2.3, 4.5);
    float kick = bump(f, 45.2, 3.6);
    float strain = ramp(f, 46.3, 50.5);
    float sq = ramp(f, 50.0, 53.6) * (1.0 - ramp(f, 54.0, 55.0));
    float rel = snap(f, 54.3, 4.5);
    float tA = (0.25 * ramp(f, 38.5, 41.5) + 0.75 * ramp(f, 40.5, 45.0) + 0.5 * sq) * (1.0 - ramp(f, 54.0, 55.0));
    float trem = tA * (sin(f * 4.7 + 2.0) + 0.6 * sin(f * 7.1));
    float trem2 = tA * sin(f * 5.1 + 0.5);
    Arm a;
    a.sh = 0.014 * sin(t * 1.6 + 2.1) + 0.03 * ign - 0.035 * ant + 0.17 * thS - 0.03 * hold - 0.03 * gS + 0.04 * jolt - 0.04 * strain + 0.04 * sq - 0.04 * rel;
    a.el = 0.022 * sin(t * 2.0 + 0.2) - 0.09 * ign + 0.03 * symp - 0.06 * ant + 0.62 * thE + 0.07 * hold + 0.10 * gE - 0.12 * jolt - 0.09 * strain + 0.09 * sq - 0.10 * rel + 0.010 * trem;
    a.wr = 0.028 * sin(t * 2.6 + 0.9) + 0.22 * ign - 0.03 * symp - 0.10 * ant - 0.28 * (thE - thW) + 0.42 * thW + 0.05 * hold + 0.17 * gW - 0.14 * jolt - 0.10 * kick + 0.03 * strain + 0.10 * sq - 0.36 * rel + 0.022 * trem;
    a.fg = -0.20 * ign + 0.10 * ant - 0.20 * bump(f, 31.3, 7.0) + 0.18 * hold + 0.18 * gW - 0.18 * kick + 0.07 * strain + 0.15 * sq - 0.44 * rel + 0.03 * trem2;
    a.d = vec2(9.0 * kick, 11.0 * ant - 6.0 * thS * (1.0 - 0.5 * hold) - 3.0 * strain) + shoulderOff(f, -1.0);
    a.gr = 0.31 * ramp(f, 54.3, 58.8);
    return a;
}
// inverse: where this pixel's arm paint comes from.  sg = +1 left arm, -1 right arm
vec2 armSrc(vec2 q, Base b, Arm a, vec2 SH, vec2 EL, vec2 WR, vec2 KN, float sg) {
    vec2 p = bInv(q, b) - a.d;
    float rr = length(p - SH);
    p = SH + (p - SH) / (1.0 + a.gr * smoothstep(0.0, 520.0, rr));   // release: forearm and palm come at the lens
    p = turn(p, SH, sg * a.sh, 1.0);
    p = bend(p, EL, vec2(-0.940 * sg, -0.342), sg * a.el, 70.0);   // plane tilted so the raised forearm never crosses back over it
    p = bend(p, WR, vec2(-0.59 * sg, -0.81), sg * a.wr, 34.0);
    p = bend(p, KN, vec2(-0.2 * sg, -0.98), sg * a.fg, 46.0);
    return p;
}
// forward: where a point that rides the hand (the orb) ends up
vec2 armFwd(vec2 s, Base b, Arm a, vec2 SH, vec2 EL, vec2 WR, float sg) {
    vec2 x = WR + rot2(sg * a.wr) * (s - WR);
    x = EL + rot2(sg * a.el) * (x - EL);
    x = SH + rot2(sg * a.sh) * (x - SH);
    return bFwd(x + a.d, b);
}

Head headPose(float f) {
    float t = f / 24.0;
    float toB = ramp(f, 0.5, 5.0) * (1.0 - ramp(f, 8.0, 12.0));
    float toR = ramp(f, 9.5, 14.0) * (1.0 - ramp(f, 18.5, 23.5));
    float ant = ramp(f, 22.0, 27.0) * (1.0 - ramp(f, 27.5, 31.0));
    float up = snap(f, 28.5, 8.0) * (1.0 - ramp(f, 35.0, 42.0));
    float watch = ramp(f, 35.5, 43.5) * (1.0 - ramp(f, 45.6, 46.6));       // chin dips to the orbs
    float cocky = snap(f, 45.6, 3.5) * (1.0 - ramp(f, 49.5, 53.0));        // snaps up with the grin
    float jolt = jiggle(f, 45.6, 2.4, 5.0);
    float sq = ramp(f, 49.5, 53.5) * (1.0 - ramp(f, 54.2, 55.5));          // head down into the squash
    float rel = snap(f, 54.5, 5.0);
    float pitch = 0.4 * ant - 0.5 * up + watch - 0.75 * cocky + 0.9 * sq - rel - 0.3 * jolt;   // + = chin down
    Head h;
    h.look = vec2(9.0 * toB - 10.0 * toR + 1.5 * sin(t * 1.3) - 4.0 * watch + 3.0 * cocky, 13.0 * pitch);
    h.tilt = 0.035 * toB - 0.040 * toR + 0.008 * sin(t * 1.7 + 1.0) - 0.030 * watch + 0.045 * cocky + 0.020 * jolt - 0.020 * sq - 0.030 * rel;
    h.off = vec2(3.0 * toB - 3.0 * toR - 3.0 * watch + 2.0 * cocky, 13.0 * pitch);
    h.grin = ramp(f, 45.3, 47.0);
    return h;
}

vec3 skyTone(float y) {
    float k = pow(clamp((y - 120.0) / 640.0, 0.0, 1.0), 1.5);
    return srgbToLinear(mix(vec3(0.047, 0.082, 0.250), vec3(0.075, 0.137, 0.369), k));
}
float segDist(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    return length(pa - ba * h);
}
float popIn(float f, float f0) {
    float x = clamp((f - f0) / 6.0, 0.0, 1.0);
    return (1.0 - pow(1.0 - x, 3.0)) * (1.0 + 0.28 * sin(PI_ * x));
}

float h1_(float x) { return hash12(vec2(x, x * 0.37 + 5.3)); }
float jag_(float x, float sd) { float i = floor(x); return mix(h1_(i + sd * 13.1), h1_(i + 1.0 + sd * 13.1), fract(x)) - 0.5; }
// One lightning arc from a to b: a jagged line, thick at the root, thin at the tip, with a little glow.
float bolt(vec2 p, vec2 a, vec2 b, float sd, float e) {
    vec2 ba = b - a;
    float L = max(length(ba), 1.0);
    vec2 dir = ba / L;
    float h = dot(p - a, dir) / L;
    if (h < 0.0 || h > 1.0) return 0.0;
    float env = smoothstep(0.0, 0.12, h) * (1.0 - 0.75 * smoothstep(0.75, 1.0, h));
    float off = (jag_(h * 7.0, sd) * 0.17 + jag_(h * 19.0, sd + 3.0) * 0.06) * L * env;
    float d = abs(dot(p - a, vec2(-dir.y, dir.x)) - off);
    float w = mix(2.2, 0.7, h);
    return (1.0 - smoothstep(w, w + 1.2 * e + 0.8, d)) + 0.28 * exp(-d / 8.0) * (1.0 - 0.6 * h);
}

// Orb centre: rides its palm a little late; is tossed up off the hand, hangs, then is drawn down and in on a curve
// while the hands close. The start of the curve stays tied to the hand two frames late, so the hands lead.
// They touch at f44 and are squeezed to a point by f45.2.
vec2 orbAt(float f, float side, out float u) {
    float f0 = side > 0.0 ? 32.5 : 33.8;
    float fl = f - mix(0.7, 2.0, ramp(f, f0, f0 + 3.0));
    float t = f / 24.0;
    Base b = bodyBase(fl - 0.8);
    vec2 anchor;
    float lift = 1.0 + 0.16 * ramp(fl, 27.0, 32.0);                // it floats higher off the palm as the hand whips
    if (side > 0.0) anchor = armFwd(WRL + (RC - WRL) * lift, b, armL(fl), SHL, ELL, WRL, 1.0);
    else anchor = armFwd(WRR + (BC - WRR) * lift, b, armR(fl), SHR, ELR, WRR, -1.0);
    anchor += vec2(2.0 * sin(t * 2.3 + side), -5.0 + 4.0 * sin(t * 3.1 + side * 1.7));
    float x = clamp((f - f0) / (44.0 - f0), 0.0, 1.0);
    u = x * x * (0.55 + 0.45 * x);
    vec2 toss = side > 0.0 ? vec2(70.0, -190.0) : vec2(-40.0, -230.0);
    vec2 end = MERGE + side * vec2(-1.0, 0.35) * mix(34.0, 5.0, ramp(f, 44.0, 45.1));
    float v = 1.0 - u;
    vec2 p = v * v * anchor + 2.0 * u * v * (anchor + toss) + u * u * end;
    p += vec2(-side * 30.0, side * 55.0) * sin(PI_ * u) * u;
    return p;
}

// One orb: traced swirl spun about its centre, over a flat base so the finger gaps in the trace stay filled.
vec4 orb(int L, vec2 q, vec2 c, vec2 rest, float s, float ang, vec3 base, float e, vec2 ax, float pull) {
    if (s < 0.01) return vec4(0.0);
    vec2 d = (q - c) / s;
    float da = dot(d, ax);
    d = ax * da / (1.0 + (da > 0.0 ? 1.5 : 0.25) * pull) + (d - ax * da) / (1.0 - 0.22 * pull);
    float r = length(d);
    float cov = 1.0 - smoothstep(ORB_R - 1.0, ORB_R + 1.0, r);
    if (cov <= 0.0) return vec4(0.0);
    vec2 p = rest + rot2(ang) * d;
    vec4 tr = paintLayer(L, p, e / s);
    vec3 col = over(base, tr);
    col *= 1.0 + 0.35 * smoothstep(0.55, 1.0, r / ORB_R);
    return vec4(col, cov);
}

// rim lights belong to the orbs: dark until each ignites, flickering, violet after the merge
vec3 relight(vec3 c, float rimB, float rimR, float merged) {
    vec3 VIO = srgbToLinear(vec3(0.62, 0.30, 1.00));
    vec3 coatDark = srgbToLinear(vec3(0.07, 0.06, 0.13));
    float isCy = smoothstep(0.25, 0.5, c.b) * (1.0 - smoothstep(0.10, 0.25, c.r));
    float isRd = smoothstep(0.35, 0.6, c.r) * (1.0 - smoothstep(0.08, 0.16, c.g));
    vec3 tgt = mix(c, VIO * 1.3, merged);
    vec3 o = mix(c, mix(coatDark, tgt * (0.75 + 0.45 * rimB), min(rimB, 1.0)), isCy);
    return mix(o, mix(coatDark, tgt * (0.75 + 0.45 * rimR), min(rimR, 1.0)), isRd);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    vec3 RED = srgbToLinear(vec3(1.00, 0.16, 0.22));
    vec3 BLU = srgbToLinear(vec3(0.10, 0.62, 1.00));
    vec3 VIO = srgbToLinear(vec3(0.62, 0.30, 1.00));
    vec3 PALE = srgbToLinear(vec3(0.93, 0.86, 1.00));

    // ---- beats ----
    float sB = popIn(f, 0.0);
    float sR = popIn(f, 9.0);
    float flB = exp(-f / 2.2);
    float flR = step(9.0, f) * exp(-max(f - 9.0, 0.0) / 2.2);
    float merged = step(45.2, f);                                // the orbs are gone
    float imp = merged * (1.0 - step(46.0, f));                  // one impact frame
    float purple = step(46.0, f);
    float mergeFl = merged * exp(-max(f - 45.2, 0.0) / 2.5);
    float rel = max(f - 54.0, 0.0);
    float released = step(54.0, f);
    float charge = purple * (1.0 - released) * (f - 45.0) / 9.0;
    float strain = ramp(f, 46.0, 53.0);
    float sqz = ramp(f, 49.5, 53.5) * (1.0 - ramp(f, 54.0, 55.0));
    float gx = clamp((f - 46.0) / 3.2, 0.0, 1.0);
    float grow = (1.0 - pow(1.0 - gx, 3.0)) * (1.0 + 0.8 * sin(PI_ * gx) * (1.0 - gx));      // blooms past its size, settles
    float Rp = (62.0 + 26.0 * charge + 7.0 * sin(f * 2.6)) * grow * (1.0 - 0.16 * sqz) + 70.0 * (exp(rel * 0.26) - 1.0);
    float relF = released * exp(-rel / 1.3);                     // the release flash, as light from the sphere
    float srcL = purple * (0.20 + 0.25 * charge + 0.9 * exp(-max(f - 46.0, 0.0) / 1.6)) + 0.45 * relF;
    float vl = purple * (0.45 + 0.35 * charge + 0.5 * ramp(f, 54.0, 58.0));                   // violet light on the world
    vec2 sOL = shoulderOff(f, 1.0), sOR = shoulderOff(f, -1.0);

    Base b = bodyBase(f);
    Base bA = bodyBase(f - 0.8);
    Base bH = bodyBase(f - 1.5);
    Arm aL = armL(f);
    Arm aR = armR(f);
    Head h = headPose(f);

    // ---- camera: slow push, a glance toward each ignition, half-follows the float, kicks, shake ----
    vec2 c = vec2(960.0, 540.0);
    float vh = mix(1060.0, 1076.0, ramp(f, 14.0, 24.0));          // wide enough to hold both hands through the wind-up
    vh = mix(vh, 900.0, ramp(f, 30.0, 40.0));
    c.y = mix(c.y, 560.0, ramp(f, 30.0, 40.0));
    vh = mix(vh, 820.0, ramp(f, 45.0, 54.0));
    c = mix(c, vec2(960.0, 600.0), ramp(f, 45.0, 54.0));
    vh = mix(vh, 740.0, ramp(f, 54.0, 62.0));
    c = mix(c, vec2(960.0, 615.0), ramp(f, 54.0, 62.0));
    c.x += 12.0 * sin(t * 0.9) + 16.0 * ramp(f, 0.0, 5.0) * (1.0 - ramp(f, 9.0, 15.0)) - 16.0 * ramp(f, 9.0, 15.0) * (1.0 - ramp(f, 19.0, 26.0));
    c.y += 0.4 * b.off.y;
    vh *= 1.0 - 0.035 * (flB + flR) - 0.07 * mergeFl;
    float shk = 2.0 * ramp(f, 27.0, 40.0) * (1.0 - merged) + 3.0 * ramp(f, 41.0, 45.0) * (1.0 - merged) + merged * (5.0 + 5.0 * charge) + 6.0 * released;
    c += shk * vec2(sin(f * 2.3), cos(f * 3.1));
    vec2 half_ = vec2(vh * 8.0 / 9.0, vh * 0.5) + 1.0;
    c = clamp(c, half_, REF_SIZE - half_);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // ---- sky and city: the sky drifts, the city sits still, both a little slower than the figure ----
    float bz = mix(1.0, 0.965, ramp(f, 0.0, 54.0));
    vec2 qb = (q - vec2(960.0, 620.0)) * bz + vec2(960.0, 620.0);
    qb.x += (-10.0 + 9.0 * t) * (1.0 - smoothstep(700.0, 900.0, qb.y)) - 6.0 * sin(t * 0.9);
    float blow = ramp(f, 54.0, 61.0) * (1.0 - smoothstep(700.0, 860.0, qb.y));
    qb = MERGE + (qb - MERGE) * (1.0 - 0.24 * blow);             // the cloud layer is pushed out from the sphere
    qb = clamp(qb, vec2(0.5), REF_SIZE - 0.5);
    vec2 qs = qb;
    qs.x -= 45.0 * (1.0 - smoothstep(12.0, 20.0, length(qb - vec2(799.0, 247.0))));   // a stray fleck of hair left in the sky
    vec3 lin = paintLayer(L_BG, qs, e * bz).rgb;
    // What the arms and orbs uncover is only a smeared fill: clone real sky (tone-matched) and real city into it.
    float sgx = qb.x < 960.0 ? 1.0 : -1.0;
    float mx = qb.x < 960.0 ? qb.x : 1920.0 - qb.x;
    float foot = max(1.0 - smoothstep(2.0, 12.0, min(layerDist(L_ARML, qb), layerDist(L_ARMR, qb))),
                     1.0 - smoothstep(168.0, 180.0, length(qb - (qb.x < 960.0 ? RC : BC))));
    if (foot > 0.0) {
        vec2 src;
        if (qb.y > 815.0) { float tx = abs(mod(mx, 380.0) - 190.0) + 8.0; src = vec2(qb.x < 960.0 ? tx : 1920.0 - tx, qb.y); }
        else if (mx < 360.0 && qb.y < 700.0) src = qb + vec2(340.0 * sgx, -175.0);
        else src = qb + vec2(0.0, -540.0);
        src = clamp(src, vec2(0.5), REF_SIZE - 0.5);
        vec3 cl = paintLayer(L_BG, src, e * bz).rgb;
        if (qb.y <= 815.0) cl *= skyTone(qb.y) / max(skyTone(src.y), vec3(1e-4));
        lin = mix(lin, cl, foot);
    }
    float tw = valueNoise(floor(qb / 6.0) + floor(t * 9.0));
    lin *= 1.0 + 0.5 * step(0.25, luminance(lin)) * (tw - 0.5);
    // the world answers the sphere: cloud undersides catch violet, the city's lights bloom, the sky dims on a flash
    if (vl > 0.0) {
        float isSky = 1.0 - smoothstep(760.0, 830.0, qb.y);
        float cl0 = smoothstep(0.022, 0.034, luminance(lin)) * isSky;
        float clB = smoothstep(0.022, 0.034, luminance(paintLayer(L_BG, clamp(qs + vec2(0.0, 13.0), vec2(0.5), REF_SIZE - 0.5), e * bz).rgb));
        float fall = exp(-length(qb - MERGE) / 900.0);
        lin += VIO * vl * fall * cl0 * (0.10 + 0.75 * (1.0 - clB));
        float lit = smoothstep(0.10, 0.35, luminance(lin)) * (1.0 - isSky);
        lin += (lin * 1.3 + VIO * 0.55) * lit * vl + VIO * 0.07 * vl * smoothstep(800.0, 1080.0, qb.y) * (1.0 - isSky);
    }
    lin *= 1.0 - 0.55 * min(relF, 1.0);
    // streaks running into the sphere while it charges
    vec2 dvb = q - MERGE;
    float rrb = length(dvb);
    float st = valueNoise(vec2(atan(dvb.y, dvb.x + 1e-4) * 28.0, rrb * 0.006 + t * 9.0));
    lin += VIO * 0.5 * smoothstep(0.74, 0.95, st) * smoothstep(140.0, 420.0, rrb) * strain * (1.0 - ramp(f, 54.0, 57.0));

    // ---- orbs ----
    float uR, uB, uT;
    vec2 pR = orbAt(f, 1.0, uR);
    vec2 pB = orbAt(f, -1.0, uB);
    vec2 tR = orbAt(f - 3.0, 1.0, uT);
    vec2 tB = orbAt(f - 3.0, -1.0, uT);
    float pinch = mix(1.0, 0.30, ramp(f, 43.4, 45.0));
    float scR = sR * mix(1.0, 0.62, uR) * (1.0 + 0.05 * sin(t * 9.0)) * pinch;
    float scB = sB * mix(1.0, 0.62, uB) * (1.0 + 0.05 * sin(t * 9.0 + 2.0)) * pinch;
    float pull = ramp(f, 42.2, 44.4);
    vec2 axRB = normalize(pB - pR + vec2(1e-3, 0.0));
    float liveR = step(9.0, f) * (1.0 - merged);
    float liveB = 1.0 - merged;
    float flick = 0.82 + 0.3 * valueNoise(vec2(t * 13.0, 3.0));
    float flick2 = 0.82 + 0.3 * valueNoise(vec2(t * 13.0, 9.0));
    float dR = length(q - pR), dB = length(q - pB);
    float gR = liveR * scR * flick2, gB = liveB * scB * flick;
    vec3 glowC = RED * gR * (0.9 * exp(-max(dR - ORB_R * scR, 0.0) / 16.0) + 0.10 * exp(-dR / 170.0))
               + BLU * gB * (0.9 * exp(-max(dB - ORB_R * scB, 0.0) / 16.0) + 0.10 * exp(-dB / 170.0));
    float kR = segDist(q, tR, pR), kB = segDist(q, tB, pB);
    float lenR = length(pR - tR), lenB = length(pB - tB);
    float taperR = clamp(length(q - tR) / max(lenR, 1.0), 0.0, 1.0);
    float taperB = clamp(length(q - tB) / max(lenB, 1.0), 0.0, 1.0);
    glowC += (1.0 - merged) * 0.9 * (RED * liveR * smoothstep(20.0, 70.0, lenR) * exp(-kR / (6.0 + 34.0 * taperR * scR)) * taperR
                                   + BLU * smoothstep(20.0, 70.0, lenB) * exp(-kB / (6.0 + 34.0 * taperB * scB)) * taperB);
    vec2 nB = (q - pB) / max(dB, 1.0), nR = (q - pR) / max(dR, 1.0);
    float brB = valueNoise(nB * 2.6 + 3.0), brR = valueNoise(nR * 2.6 + 11.0);
    float ringB = exp(-pow((dB * (1.0 + 0.16 * (brB - 0.5)) - 40.0 * f) / (6.0 + 22.0 * brB), 2.0)) * exp(-f / 4.0) * smoothstep(0.30, 0.55, valueNoise(nB * 5.0 + 20.0));
    float ringR = step(9.0, f) * exp(-pow((dR * (1.0 + 0.16 * (brR - 0.5)) - 40.0 * (f - 9.0)) / (6.0 + 22.0 * brR), 2.0)) * exp(-max(f - 9.0, 0.0) / 4.0) * smoothstep(0.30, 0.55, valueNoise(nR * 5.0 + 40.0));
    glowC += BLU * 1.6 * ringB + RED * 1.6 * ringR;
    // the squeeze: the two smear into each other and a white point opens between them
    float brd = ramp(f, 43.0, 44.4) * (1.0 - merged);
    if (brd > 0.0) {
        vec2 rb = pB - pR;
        float hb = clamp(dot(q - pR, rb) / max(dot(rb, rb), 1e-3), 0.0, 1.0);
        float kd = segDist(q, pR, pB);
        glowC += brd * (mix(RED, BLU, hb) * 1.3 * exp(-kd / (16.0 * pinch + 4.0)) + vec3(1.4) * exp(-kd / 5.0) * sin(PI_ * hb));
    }
    lin += glowC;

    float spinR = t * 2.6 + 5.0 * uR * uR, spinB = -t * 2.6 - 5.0 * uB * uB;
    vec4 oR = orb(L_RED, q, pR, RC, scR * liveR, spinR, srgbToLinear(vec3(0.86, 0.08, 0.13)), e, axRB, pull);
    vec4 oB = orb(L_BLUE, q, pB, BC, scB * liveB, spinB, srgbToLinear(vec3(0.10, 0.50, 0.96)), e, -axRB, pull);
    oR.rgb *= 1.0 + 1.5 * flR; oB.rgb *= 1.0 + 1.5 * flB;
    lin = over(lin, oR); lin = over(lin, oB);                    // in the hands: behind the fingers

    float rimB = min(sB, 1.0) * flick * (1.0 + 1.2 * flB);
    float rimR = step(9.0, f) * min(sR, 1.0) * flick2 * (1.0 + 1.2 * flR);

    // ---- head: follows the body late; turns, nods; hair later still ----
    Head hl = headPose(f - 4.5);
    Base bl = bodyBase(f - 6.0);
    vec2 ph = bInv(q, bH) - h.off;
    ph = turn(ph, NECK, h.tilt, 1.0);
    vec2 hu = (ph - vec2(963.0, 250.0)) / vec2(135.0, 75.0);
    float hw = smoothstep(1.0, 1.7, length(hu)) * (1.0 - smoothstep(270.0, 320.0, ph.y));
    vec2 hd = normalize(ph - HROOT + vec2(1e-3, 0.0));
    float relS = snap(f, 54.0, 5.0);
    float gust = 0.018 + 0.03 * (flB + flR) + 0.035 * ramp(f, 27.0, 34.0) + 0.02 * ramp(f, 40.0, 45.0) + 0.05 * merged + 0.06 * mergeFl + 0.07 * relS;
    float hang = -0.9 * (h.tilt - hl.tilt) - 0.004 * (bH.off.x + h.off.x - bl.off.x - hl.off.x)
               + gust * (0.55 * sin(t * 6.3 + hd.x * 4.0) + 0.45 * sin(t * 10.1 + hd.x * 7.0 + hd.y * 3.0));
    ph = sway(ph, HROOT, 230.0, hang, hw);
    float hs = 1.0 + 0.004 * (bH.off.y + h.off.y - bl.off.y - hl.off.y) + 0.04 * strain + 0.03 * jiggle(f, 45.6, 3.0, 5.0) + 0.12 * relS;
    ph = stretch(ph, HROOT, vec2(hs), hw);
    ph = slide(ph, vec2(965.0, 305.0), vec2(105.0, 110.0), h.look);
    vec4 hd4 = paintLayer(L_HEAD, ph, e / bH.s);
    if (h.grin > 0.01) {                                         // drawn: the open grin, on the art's own mouth line
        float u = (ph.x - 968.0) / 44.0;
        float au = min(abs(u), 1.0);
        float yT = 328.0 - 3.0 * u * u;
        float yB = yT + h.grin * 15.0 * pow(max(1.0 - au * au, 0.0), 0.7);
        float dg = max(max(yT - ph.y, ph.y - yB), (abs(u) - 1.0) * 44.0);
        vec4 gr = celShape(dg, vec3(0.97, 0.96, 0.99), vec3(0.07, 0.05, 0.10), 2.2, e);
        hd4.rgb = mix(hd4.rgb, gr.rgb, gr.a * smoothstep(0.0, 0.3, h.grin));
    }

    // ---- body: breath, collar tips flap ----
    vec2 pb = bInv(q, b);
    pb = slide(pb, SHL, vec2(215.0, 300.0), sOL);               // shoulders lift, roll and hunch; the folds go with them
    pb = slide(pb, SHR, vec2(215.0, 300.0), sOR);
    float br = sin(t * 2.6) + 0.4 * sin(t * 4.3 + 1.0) + 2.0 * strain * sin(f * 1.3);
    float chOpen = ramp(f, 19.0, 26.0) * (1.0 - ramp(f, 28.0, 33.0)) + 0.5 * snap(f, 54.0, 4.0);     // chest opens on the wind-up and the thrust
    float chHol = ramp(f, 35.5, 44.5) * (1.0 - 0.6 * ramp(f, 45.6, 48.0)) + 0.6 * sqz;              // hollows as he gathers and squeezes
    pb = stretch(pb, vec2(960.0, 780.0), vec2(1.0 + 0.010 * br + 0.035 * chOpen - 0.045 * chHol, 1.0 + 0.005 * br - 0.012 * chOpen + 0.025 * chHol), ellipseMask(pb, vec2(960.0, 800.0), vec2(300.0, 300.0), 200.0));
    float cg = 0.5 * gust + 0.05 * relS;
    pb = sway(pb, vec2(905.0, 525.0), 120.0, cg * (sin(t * 7.1) + 0.6 * sin(t * 12.3 + 1.0)) + 0.05 * jiggle(f, 45.6, 3.0, 4.0), boxMask(pb, vec2(790.0, 405.0), vec2(905.0, 530.0), 30.0));
    pb = sway(pb, vec2(1045.0, 525.0), 120.0, -cg * (sin(t * 6.3 + 2.0) + 0.6 * sin(t * 11.1)) - 0.05 * jiggle(f, 46.0, 2.6, 4.0), boxMask(pb, vec2(1045.0, 410.0), vec2(1150.0, 530.0), 30.0));
    pb.y = min(pb.y, REF_SIZE.y - 0.5);
    vec4 bd = paintLayer(L_BODY, pb, e / b.s);

    // ---- arms ----
    vec2 pal = armSrc(q, bA, aL, SHL, ELL, WRL, KNL, 1.0), par = armSrc(q, bA, aR, SHR, ELR, WRR, KNR, -1.0);
    vec4 al = paintLayer(L_ARML, pal, e / bA.s);
    vec4 ar = paintLayer(L_ARMR, par, e / bA.s);

    vec4 fig = hd4;
    fig = vec4(mix(fig.rgb, bd.rgb, bd.a), max(fig.a, bd.a));
    fig = vec4(mix(fig.rgb, al.rgb, al.a), max(fig.a, al.a));
    fig = vec4(mix(fig.rgb, ar.rgb, ar.a), max(fig.a, ar.a));
    vec3 fc = relight(fig.rgb, rimB, rimR, merged);
    fc += glowC * (0.35 + 0.65 * smoothstep(0.02, 0.3, luminance(fc)));
    vec2 dvM = q - MERGE;
    float rM = length(dvM);
    if (srcL > 0.0) {                                            // lit from the sphere: chest and under the chin blow out, the sky does not
        float fl2 = exp(-rM / (230.0 + 120.0 * min(relF, 1.0))) * (dvM.y < 0.0 ? 1.0 : 0.6);
        fc += (VIO * 1.5 + vec3(0.45)) * srcL * fl2 * (0.22 + 0.78 * smoothstep(0.004, 0.16, luminance(fig.rgb)));
        fc = mix(fc, PALE * 1.25, clamp(1.1 * relF * exp(-rM / 110.0), 0.0, 0.9));
    }
    lin = over(lin, vec4(fc, fig.a));
    if (released > 0.5) {                                        // the erase edge eats the silhouette into light before the white arrives
        float eat = 1.0 - smoothstep(0.0, 190.0, rM - Rp);
        float an = atan(dvM.y, dvM.x + 1e-4);
        float nz = 0.65 * valueNoise(vec2(an * 46.0, rM / 38.0 - f * 1.6)) + 0.35 * valueNoise(q / 5.0 + f);
        float gone = (1.0 - smoothstep(eat * 1.12 - 0.06, eat * 1.12 + 0.04, nz)) * step(0.002, eat);
        lin = mix(lin, mix(VIO * 1.6, PALE * 1.3, eat), gone * mix(0.30, 1.0, fig.a));
    }

    // once thrown, the orbs are in front of everything
    lin = over(lin, vec4(oR.rgb, oR.a * ramp(f, 31.0, 34.0)));
    lin = over(lin, vec4(oB.rgb, oB.a * ramp(f, 32.3, 35.3)));
    lin += RED * 0.9 * flR * exp(-max(dR - ORB_R, 0.0) / 60.0) + BLU * 0.9 * flB * exp(-max(dB - ORB_R, 0.0) / 60.0);

    // the white point they are squeezed into
    float pin = ramp(f, 43.6, 45.0) * (1.0 - merged);
    lin += vec3(2.2, 2.0, 2.4) * pin * (exp(-rM / (5.0 + 9.0 * pin)) + 0.7 * exp(-abs(dvM.x) / 2.5) * exp(-abs(dvM.y) / (40.0 + 90.0 * pin)) + 0.7 * exp(-abs(dvM.y) / 2.5) * exp(-abs(dvM.x) / (60.0 + 150.0 * pin)));

    // ---- hollow purple ----
    float sd2 = floor(f / 1.6);                                  // arcs are redrawn every second output frame
    if (purple > 0.5) {
        float r = rM;
        float ang = atan(dvM.y, dvM.x + 1e-5);
        float wob = 1.0 + 0.07 * fbm(vec2(ang * 3.0, t * 6.0), 3) * (1.0 - smoothstep(600.0, 1500.0, Rp));
        float rn = r / max(Rp * wob, 1.0);
        float near_ = exp(-max(r - Rp, 0.0) / (110.0 + 60.0 * charge));
        lin = mix(lin, luminance(lin) * VIO * 3.0, 0.5 * near_);
        lin += VIO * (0.22 + 0.2 * charge) * exp(-max(r - Rp, 0.0) / 70.0) * (0.85 + 0.3 * flick);
        float body = 1.0 - smoothstep(0.97, 1.0, rn);
        float whiten = clamp(rel / 14.0, 0.0, 1.0);
        vec3 sph = mix(vec3(1.5), VIO * 1.25, smoothstep(0.18 + 0.6 * whiten, 0.80 + 0.2 * whiten, rn));
        sph = mix(sph, VIO * 0.55, 0.5 * smoothstep(0.62, 0.95, rn) * (0.5 + 0.5 * fbm(vec2(ang * 4.0 - t * 3.0, rn * 5.0 + t * 4.0), 3)) * (1.0 - whiten));
        sph += vec3(0.9, 0.7, 1.2) * exp(-pow((rn - 0.96) / 0.03, 2.0));
        sph = mix(sph, PALE * 1.15, whiten * whiten);
        lin = mix(lin, sph, body);
        lin += vec3(1.2, 1.0, 1.5) * exp(-max(r - Rp * wob, 0.0) / (10.0 + 0.05 * Rp)) * (1.0 - body) * 0.9;

        // arcs: a few long ones that jump to the hands, the collar and off into the sky, in front of the arms
        float arcs = 0.0;
        vec2 tg[4];
        tg[0] = armFwd(vec2(215.0, 640.0), bA, aL, SHL, ELL, WRL, 1.0);
        tg[1] = armFwd(vec2(1715.0, 650.0), bA, aR, SHR, ELR, WRR, -1.0);
        tg[2] = bFwd(vec2(845.0, 455.0), b);
        tg[3] = bFwd(vec2(1105.0, 460.0), b);
        for (int i = 0; i < 8; i++) {
            float fi = float(i);
            float sd = sd2 * 7.31 + fi * 3.7;
            if (h1_(sd) < (i < 2 ? 0.45 : (i < 4 ? 0.62 : 0.45))) continue;         // gaps: not every arc every time
            vec2 dirA, b1;
            if (i < 4) {
                b1 = tg[i] + 26.0 * vec2(h1_(sd + 1.0) - 0.5, h1_(sd + 2.0) - 0.5);
                if (length(b1 - MERGE) < Rp * 1.25) continue;
                dirA = normalize(b1 - MERGE);
            } else {
                float aa = (i == 4 ? -2.55 : (i == 5 ? -0.62 : (i == 6 ? 2.85 : 0.33))) + 0.5 * (h1_(sd + 4.0) - 0.5);   // never straight up through the face
                dirA = vec2(cos(aa), sin(aa));
                b1 = MERGE + dirA * (Rp * (2.4 + 2.6 * h1_(sd + 5.0)) + 180.0 + 380.0 * h1_(sd + 6.0));
            }
            arcs += bolt(q, MERGE + dirA * Rp * 0.96, b1, sd, e);
        }
        lin += mix(VIO * 2.2, vec3(1.9), 0.6) * min(arcs, 1.6) * (0.75 + 0.45 * charge) * (1.0 - whiten * whiten);
    }
    // the last of it: a couple of arcs still crossing the white
    float resA = step(62.0, f) * (1.0 - ramp(f, 63.6, 66.0));
    if (resA > 0.0) {
        float arcs = 0.0;
        for (int i = 0; i < 3; i++) {
            float sd = sd2 * 5.17 + float(i) * 9.1;
            float aa = 6.2831853 * h1_(sd + 1.0);
            vec2 dA = vec2(cos(aa), sin(aa));
            arcs += bolt(q, MERGE + dA * (60.0 + 200.0 * h1_(sd + 2.0)), MERGE + dA * (520.0 + 380.0 * h1_(sd + 3.0)), sd, e);
        }
        lin = mix(lin, VIO * 0.85, clamp(arcs, 0.0, 1.0) * 0.75 * resA);
    }

    // ---- the impact frame: two tones. Black sky and coat, white edge and everything the point lights ----
    if (imp > 0.5) {
        float dF = min(min(layerDist(L_HEAD, ph), layerDist(L_BODY, pb)), min(layerDist(L_ARML, pal), layerDist(L_ARMR, par)));
        float an = atan(dvM.y, dvM.x + 1e-4);
        float needles = smoothstep(0.80, 0.88, valueNoise(vec2(an * 34.0, 2.0))) * smoothstep(90.0, 260.0, rM)
                      + smoothstep(0.86, 0.92, valueNoise(vec2(an * 90.0, 7.0))) * smoothstep(200.0, 520.0, rM);
        float burst = 1.0 - smoothstep(34.0, 40.0, rM * (1.0 + 0.35 * valueNoise(vec2(an * 9.0, 4.0))));
        vec3 skyI = mix(vec3(0.004, 0.0, 0.012), vec3(1.6), clamp(needles, 0.0, 1.0));
        float edge = 1.0 - smoothstep(3.0, 5.5, -dF);
        float litA = smoothstep(0.030, 0.045, luminance(fig.rgb)) * (1.0 - smoothstep(560.0, 640.0, rM + 60.0 * valueNoise(q / 40.0)));
        vec3 figI = mix(vec3(0.004, 0.0, 0.012), vec3(1.6, 1.55, 1.7), max(edge, litA));
        lin = mix(skyI, figI, fig.a);
        lin = mix(lin, vec3(1.8), burst);
    }
    return lin;
}
