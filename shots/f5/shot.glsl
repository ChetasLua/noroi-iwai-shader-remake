// f5  FUGA ("open").  One illustration (ref/1.jpg): he falls head-first at the lens through fire, the fire arrow under his hand.
// 0-18 black, one spark falling to his fingers. 18 the whisper: firelight floods out from the arrow. 18-54 the arrow
// grows from its tail, the draw: the arm pushes at the lens, the rear hand pulls the fire string, the camera tilts down
// the arm and pushes in on the hand. 54 loose: fingers fling open, the arrow shoots down its axis with a streak, the
// frame jolts and snaps wide, he is thrown back. 57-72 fire climbs over everything, then white.
// Rig and acting plan: RIG.md.

#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.25

const vec2 TAIL = vec2(378.0, 742.0);        // the arrow's tail, between the two dark fire knots under his fingers
const vec2 AXIS = vec2(0.018, 0.9998);       // tail -> tip (385, 1140)
const vec2 FINGERS = vec2(350.0, 680.0);
const vec2 LUNGE = vec2(675.0, 240.0);       // root pivot on the image edge
const vec2 NECK = vec2(268.0, 262.0);
const vec2 EYE = vec2(217.0, 277.0);
const vec2 MOUTH = vec2(230.0, 343.0);
const vec2 HAIRROOT = vec2(205.0, 275.0);
const vec2 H2PIV = vec2(250.0, 362.0);       // rear (draw) hand
const vec2 H2TIP = vec2(238.0, 430.0);
const vec2 ELBOW = vec2(365.0, 280.0);       // inside the sleeve
const vec2 WRIST = vec2(350.0, 472.0);
const vec2 K1 = vec2(300.0, 650.0);          // knuckles, two near fingers
const vec2 K2 = vec2(432.0, 662.0);          // knuckle, far finger
const vec2 THUMB = vec2(452.0, 596.0);
const vec2 STRH = vec2(262.0, 522.0);        // where the fire string meets the near hand
const vec2 PULL = vec2(-0.45, -0.89);        // the string's line, near hand -> rear fingers

vec3 fireRamp(float x) {
    x = clamp(x, 0.0, 1.0);
    vec3 c = mix(vec3(0.12, 0.047, 0.016), vec3(0.63, 0.15, 0.03), smoothstep(0.0, 0.22, x));
    c = mix(c, vec3(0.86, 0.27, 0.06), smoothstep(0.18, 0.40, x));
    c = mix(c, vec3(0.97, 0.47, 0.09), smoothstep(0.36, 0.58, x));
    c = mix(c, vec3(0.97, 0.87, 0.34), smoothstep(0.55, 0.80, x));
    c = mix(c, vec3(0.96, 0.99, 0.74), smoothstep(0.80, 1.0, x));
    return srgbToLinear(c);
}

float embers(vec2 q, float t, float size, float speed, float seed) {
    vec2 mp = vec2(q.x + 14.0 * sin(q.y * 0.013 + t * 1.7 + seed), q.y + t * speed) / size;
    vec2 cid = floor(mp);
    vec3 rnd = hash32(cid + seed);
    vec2 mo = mp - cid - 0.2 - 0.6 * rnd.xy;
    float r = 0.020 + 0.035 * rnd.z;
    return exp(-dot(mo, mo) / (r * r)) * step(0.45, rnd.x) * (0.55 + 0.45 * sin(t * 9.0 + 40.0 * rnd.y));
}

// ------------------------------------------------ acting curves (all functions of the frame, so parts can run late)
float pulse(float f) { return step(18.0, f) * step(f, 54.0) * exp(-mod(max(f - 18.0, 0.0), 9.0) / 3.0); }
float drawA(float f) { return ramp(f, 18.0, 45.0); }
float wind(float f) { return ramp(f, 45.0, 53.0) * (1.0 - ramp(f, 54.0, 55.0)); }        // 45-54 the wind-up: pulled back, shaking harder
float coil(float f) { return ramp(f, 50.5, 53.8) * (1.0 - ramp(f, 54.0, 55.0)); }        // the last squeeze before the loose
float loosed(float f) { return step(54.0, f); }
float rec(float f) { return snap(f, 54.2, 2.6); }                                         // thrown back in ~2 frames, with overshoot
// the draw as a tug of war: four eased pulls with holds between them (rear hand back along the string, arm at the lens)
float drawS(float f) { return 0.25 * (ramp(f, 19.0, 23.0) + ramp(f, 27.0, 31.0) + ramp(f, 36.0, 40.0) + ramp(f, 44.5, 48.5)); }
// the elbow locks: the forearm shoves out and stops with a jolt
float lockE(float f) { return snap(f, 39.5, 3.0); }
// the release: on frame 54 the fingers are already flung open (hyper-extended), then settle in 4-6 frames
float openK(float f) { float r = max(f - 54.0, 0.0); return loosed(f) * (1.0 + 0.55 * exp(-r / 1.6) * cos(r * 1.5)); }
float trembleK(float f, float s) { float r = max(f - 54.8, 0.0); return step(54.8, f) * exp(-r / 4.0) * (0.6 * sin(f * 3.1 + s) + 0.4 * sin(f * 5.3 + 1.7 * s)); }
float tension(float f) { float d = drawA(f); return (d * d + 1.8 * wind(f)) * (1.0 - ramp(f, 54.0, 55.0)); }
float trem(float f, float s) { return 0.55 * sin(f * 2.3 + s) + 0.30 * sin(f * 3.7 + 1.7 * s) + 0.25 * sin(f * 5.9 + 2.3 * s); }
float tremor(float f) { return tension(f) * trem(f, 0.0); }
float squeeze(float f) { return bump(f, 27.5, 4.0) + bump(f, 36.5, 4.0) + bump(f, 45.5, 4.0); }   // each beat, one frame late
float windSteps(float f) { return (ramp(f, 45.0, 45.8) + ramp(f, 48.0, 48.8) + ramp(f, 51.0, 51.8)) / 3.0 * (1.0 - ramp(f, 54.0, 56.0)); }

float sRoot(float f) { return 0.975 + 0.05 * ramp(f, 0.0, 54.0) + 0.010 * pulse(f) - 0.075 * snap(f, 54.3, 2.6) + 0.02 * ramp(f, 58.0, 70.0); }
float aRoot(float f) {
    return 0.020 * (1.0 - ramp(f, 2.0, 16.0)) - 0.030 * drawS(f) + 0.015 * wind(f) + 0.012 * jiggle(f, 18.0, 1.8, 5.0)
         + 0.100 * snap(f, 54.3, 2.6) + 0.04 * jiggle(f, 56.0, 1.6, 3.0) + 0.006 * sin(f * 0.23) + 0.004 * sin(f * 0.37 + 1.3);
}
float aHead(float f) {
    return 0.050 * (1.0 - ramp(f, 3.0, 17.0)) + 0.050 * jiggle(f, 18.0, 2.0, 6.0) - 0.065 * drawS(f) + 0.035 * wind(f)
         + 0.220 * snap(f, 54.4, 2.2) - 0.05 * ramp(f, 59.0, 68.0) + 0.006 * sin(f * 0.31 + 2.0) - 0.012 * squeeze(f - 1.0) + 0.005 * tremor(f - 1.0);
}
// the whisper "Fu-ga": lips round (Fu), jaw drops (ga), shut; then the jaw sets on the draw, flies open on the loose
float jawOpen(float f) {
    return 0.95 - 0.30 * ramp(f, 17.5, 19.0) + 0.45 * ramp(f, 19.0, 20.0) - 0.35 * ramp(f, 20.5, 21.5)
         + 0.75 * ramp(f, 22.5, 23.5) - 0.95 * ramp(f, 25.0, 27.0)
         - 0.10 * drawS(f) + 0.06 * squeeze(f) - 0.10 * wind(f)
         + 0.95 * loosed(f) * (1.0 - exp(-max(f - 54.0, 0.0) / 1.0)) - 0.25 * ramp(f, 62.0, 70.0);
}
float eyeOpen(float f) {
    float bl = 1.0 - 0.5 * ramp(f, 28.0, 29.0) - 0.5 * ramp(f, 29.0, 29.8) + 0.5 * ramp(f, 31.0, 31.8) + 0.5 * ramp(f, 31.8, 33.0);
    return min(bl, 1.0 - 0.55 * ramp(f, 17.5, 18.5) * (1.0 - ramp(f, 24.5, 27.0))
               - 0.92 * smoothstep(8.0, 9.0, f) * (1.0 - smoothstep(11.0, 12.0, f))
               - 0.18 * ramp(f, 36.0, 40.0) - 0.22 * wind(f) - 0.25 * coil(f) - 0.45 * ramp(f, 60.0, 64.0));
}
float aElbow(float f) {
    return -0.10 * (1.0 - ramp(f, 4.0, 17.0)) + 0.045 * jiggle(f, 18.0, 2.2, 6.0) + 0.055 * drawS(f) + 0.030 * wind(f)
         - 0.012 * pulse(f) + 0.010 * tremor(f) - 0.34 * rec(f) - 0.06 * ramp(f, 58.0, 72.0);
}
float sArm(float f) {
    return 0.90 + 0.06 * ramp(f, 4.0, 17.0) + 0.10 * drawS(f) + 0.06 * lockE(f) - 0.07 * wind(f) + 0.03 * jiggle(f, 18.0, 2.2, 6.0)
         - 0.015 * pulse(f) + 0.012 * squeeze(f) + 0.05 * bump(f, 54.0, 1.2) - 0.30 * rec(f) - 0.04 * ramp(f, 58.0, 72.0);
}
float aWrist(float f) {
    // cocks back with the draw, flexes on the wind-up, kicks on the loose, lags the throw and catches up
    return 0.10 * (1.0 - ramp(f, 5.0, 16.0)) - 0.22 * drawS(f) + 0.12 * wind(f) + 0.08 * coil(f) + 0.014 * tremor(f)
         + 0.34 * jiggle(f, 54.0, 2.6, 5.5) + 0.40 * (rec(f - 0.6) - rec(f - 3.5)) + 0.08 * ramp(f, 58.0, 72.0);
}
float sHand(float f) {
    return 0.94 + 0.06 * drawS(f) + 0.04 * lockE(f) + 0.02 * pulse(f) - 0.04 * wind(f) + 0.08 * bump(f, 54.0, 1.6) - 0.06 * rec(f - 1.0);
}
// per-finger grip: the near finger (A) re-grips first (31), the others one beat later (35); every beat a squeeze;
// the coil before the loose; at 54 the fingers are flung open and hyper-extended at the lens, then tremble and settle
float fingerLen(float f, float tg, float s) {
    return 0.80 + 0.20 * ramp(f, 7.0, 15.0) - 0.08 * bump(f, 16.0, 5.0) + 0.05 * drawS(f) - 0.08 * ramp(f, tg, tg + 1.5)
         - 0.05 * squeeze(f) - 0.08 * wind(f) - 0.12 * coil(f) + 0.02 * tension(f) * trem(f * 1.1, s)
         + loosed(f) * (-0.06 + 0.32 * openK(f) + 0.03 * trembleK(f, s));
}
float fingerAng(float f, float tg, float s, float k) {
    return k * (-0.06 * (1.0 - ramp(f, 7.0, 15.0)) + 0.05 * drawS(f) - 0.05 * ramp(f, tg, tg + 1.5) - 0.04 * squeeze(f)
         - 0.05 * wind(f) - 0.08 * coil(f) + loosed(f) * (0.34 * openK(f) + 0.05 * trembleK(f, s)))
         + 0.022 * tension(f) * trem(f, s);
}
float aThumb(float f) {
    return 0.16 * (1.0 - ramp(f, 6.0, 14.0)) - 0.14 * drawS(f) - 0.10 * wind(f) + 0.08 * coil(f) - 0.04 * squeeze(f)
         - loosed(f) * (0.04 + 0.14 * openK(f) + 0.03 * trembleK(f, 2.0));                // flicked back
}
float bunch(float f) { return 0.5 * squeeze(f) + 0.4 * ramp(f, 30.0, 31.5) + 0.6 * wind(f) + 0.8 * coil(f) - 0.8 * loosed(f) * openK(f); }
// the cuff bunches at the wrist on each pull and as the elbow locks
float cuffSq(float f) { return 0.6 * drawS(f) + 0.3 * lockE(f) + 0.4 * wind(f) - 0.9 * rec(f); }
vec2 hand2Off(float f) {
    return vec2(6.0, 26.0) * (1.0 - snap(f, 5.0, 9.0)) + PULL * (44.0 * drawS(f) + 6.0 * wind(f) + 1.8 * tremor(f * 1.13))
         + vec2(0.0, 5.0) * (jawOpen(f) - 1.0) + vec2(-22.0, 10.0) * snap(f, 54.2, 2.2);
}
float aHand2(float f) { return -0.35 * (1.0 - ramp(f, 5.0, 14.0)) - 0.16 * drawS(f) - 0.05 * wind(f) + 0.80 * snap(f, 54.2, 2.4); }

// ------------------------------------------------ inverse poses (display position -> source position)
vec2 rootInv(vec2 q, float f) { return turn(LUNGE + (q - LUNGE) / sRoot(f), LUNGE, aRoot(f), 1.0); }
vec2 rootFwd(vec2 x, float f) { return LUNGE + sRoot(f) * (rot2(aRoot(f)) * (x - LUNGE)); }

vec2 bodyInv(vec2 q, float f, float t) {
    vec2 p = rootInv(q, f);
    p = stretch(p, vec2(520.0, 240.0), vec2(1.0, 1.0 + 0.012 * sin(f * 0.26)), 1.0);                 // breath
    float wHood = (1.0 - smoothstep(300.0, 345.0, p.x)) * (1.0 - smoothstep(225.0, 255.0, p.y));
    float hoodA = 3.0 * (aRoot(f - 5.0) - aRoot(f)) + (0.02 + 0.03 * step(18.0, f)) * fbm(vec2(f * 0.11, 3.7), 2)
                + 0.06 * jiggle(f, 19.0, 2.5, 5.0) + 0.18 * jiggle(f, 55.0, 2.0, 3.5);
    p = sway(p, vec2(335.0, 170.0), 190.0, hoodA, wHood);
    float wHem = smoothstep(300.0, 385.0, p.y) * smoothstep(430.0, 520.0, p.x);
    p.y += (2.0 + 3.0 * drawA(f) + 5.0 * loosed(f)) * sin(p.x * 0.05 - f * 0.55 + 0.6 * sin(f * 0.17)) * wHem;
    p.x = min(p.x, 674.3);                                                                          // the cropped edge never opens
    return p;
}

vec2 headBaseInv(vec2 q, float f) { return turn(rootInv(q, f), NECK, aHead(f - 2.0), 1.0); }
vec2 headFwd(vec2 x, float f) { return rootFwd(NECK + rot2(aHead(f - 2.0)) * (x - NECK), f); }
// pL = the face position before the iris and hair move (the eyelid is drawn there)
vec2 headInv(vec2 q, float f, vec2 look, out vec2 pL) {
    vec2 p = headBaseInv(q, f);
    p = slide(p, vec2(232.0, 288.0), vec2(55.0, 62.0), vec2(0.4, 0.9) * (3.0 * drawA(f - 2.0) - 3.0 * jiggle(f, 18.0, 2.0, 6.0) - 4.0 * spring(f, 54.6, 2.2, 4.5)));
    // cheek and jaw strain on the draw: the cheek bunches toward the eye
    p = slide(p, vec2(250.0, 318.0), vec2(30.0, 26.0), vec2(-1.0, 2.5) * (drawS(f) + 0.8 * wind(f) + 0.6 * coil(f)) * (1.0 - loosed(f)));
    p = jaw(p, MOUTH, vec2(34.0, 9.0), jawOpen(f));
    pL = p;
    p = slide(p, EYE, vec2(8.0, 13.0), look);
    // hair: three lock groups whip up in the updraft of the fall, each on its own delayed rhythm (drawn on twos)
    vec2 dh = p - HAIRROOT;
    float th = atan(dh.y, -dh.x - 1e-3);                     // 0 = straight out to the left, the way the spikes point
    float wHair = 1.0 - smoothstep(150.0, 198.0, p.x);
    float fh = on2s(f);
    float g0 = exp(-pow((th + 0.75) / 0.42, 2.0)), g1 = exp(-pow(th / 0.42, 2.0)), g2 = exp(-pow((th - 0.75) / 0.42, 2.0));
    float a0 = 0.075 * sin(fh * 0.55 + 0.3) + 0.035 * sin(fh * 1.31 + 2.0) + 0.16 * jiggle(f, 55.5, 2.0, 3.5);
    float a1 = 0.065 * sin(fh * 0.47 + 2.1) + 0.030 * sin(fh * 1.07 + 0.5) + 0.20 * jiggle(f, 56.5, 1.8, 3.0);
    float a2 = 0.080 * sin(fh * 0.61 + 4.0) + 0.040 * sin(fh * 1.53 + 1.1) + 0.14 * jiggle(f, 57.5, 2.2, 3.5);
    float gs = g0 + g1 + g2 + 1e-3;
    float ang = (g0 * a0 + g1 * a1 + g2 * a2) / gs * (0.6 + 0.4 * step(18.0, f))
              + 2.8 * (aHead(f - 7.0) - aHead(f - 2.0)) + 0.05 * jiggle(f, 18.5, 2.6, 5.0) + 0.02 * pulse(f - 4.0);
    return sway(p, HAIRROOT, 185.0, ang, wHair);
}

vec2 hand2Inv(vec2 q, float f) { return turn(headBaseInv(q, f) - hand2Off(f), H2PIV, aHand2(f), 1.0); }
vec2 hand2Fwd(vec2 x, float f) { return headFwd(H2PIV + rot2(aHand2(f)) * (x - H2PIV) + hand2Off(f), f); }

// one finger group: sideways turn about its knuckle, only inside its own band (id 0: two near fingers, 1: far finger, 2: thumb)
float bandW(vec2 p, int id) {
    if (id == 0) return 1.0 - smoothstep(400.0, 412.0, p.x);
    if (id == 1) return smoothstep(400.0, 412.0, p.x) * smoothstep(640.0, 656.0, p.y);
    return 1.0 - smoothstep(646.0, 662.0, p.y);
}
vec2 bendBand(vec2 q, vec2 joint, vec2 dir, float ang, float soft, int id) {
    vec2 n = normalize(dir);
    vec2 p = q;
    for (int i = 0; i < 4; i++) {
        float w = smoothstep(-0.5 * soft, 0.5 * soft, dot(p - joint, n)) * bandW(p, id);
        p = joint + rot2(-ang * w) * (q - joint);
    }
    return p;
}
// the hand before the fingers: root -> arm -> elbow -> cuff -> wrist -> hand -> tremor -> knuckles -> thumb
vec2 armInv(vec2 q, float f) {
    vec2 p = rootInv(q, f);
    p = ELBOW + (p - ELBOW) / sArm(f - 1.0);
    p = turn(p, ELBOW, aElbow(f - 1.0), 1.0);
    // the cuff lags the forearm and catches up, and bunches (compresses toward the wrist) under strain
    float wCuff = smoothstep(400.0, 440.0, p.y) * (1.0 - smoothstep(500.0, 545.0, p.y));
    p = turn(p, ELBOW, clamp(0.6 * (aElbow(f - 4.5) - aElbow(f - 1.0)), -0.035, 0.035), wCuff);
    float wBand = smoothstep(395.0, 435.0, p.y) * (1.0 - smoothstep(500.0, 520.0, p.y));
    p.y = mix(p.y, 500.0 + (p.y - 500.0) / (1.0 - 0.10 * clamp(cuffSq(f - 1.0), -0.5, 1.0)), wBand);
    p = bend(p, WRIST, vec2(-0.05, 1.0), aWrist(f - 1.2), 46.0);
    p = mix(p, WRIST + (p - WRIST) / sHand(f - 1.0), smoothstep(455.0, 525.0, p.y));
    // the strained hand shakes, harder toward the loose
    p -= vec2(1.0, 0.55) * 2.4 * tension(f) * trem(f * 1.31, 0.7) * smoothstep(470.0, 590.0, p.y);
    // knuckles bunch together when he grips (the thumb is left out)
    float wK = smoothstep(585.0, 640.0, p.y) * (1.0 - smoothstep(455.0, 480.0, p.x) * (1.0 - smoothstep(646.0, 662.0, p.y)));
    p.x = mix(p.x, 372.0 + (p.x - 372.0) * (1.0 + 0.07 * bunch(f - 1.0)), wK);
    p = bendBand(p, THUMB, vec2(1.0, 0.15), aThumb(f - 1.0) + 0.015 * tension(f) * trem(f, 2.4), 70.0, 2);
    float st = clamp(1.0 + 0.5 * (fingerLen(f - 1.0, 35.0, 2.0) - 1.0), 0.9, 1.1);
    p.x = THUMB.x + min(p.x - THUMB.x, 0.0) + max(p.x - THUMB.x, 0.0) / mix(1.0, st, smoothstep(545.0, 570.0, p.y) * (1.0 - smoothstep(646.0, 662.0, p.y)));
    return p;
}
// one finger as a rigid copy of itself: turned about its knuckle (blending in over 30 px) and lengthened past it
vec2 fingerInv(vec2 p, vec2 kn, vec2 dir, float ang, float len) {
    vec2 d = normalize(dir);
    vec2 r = p;
    for (int i = 0; i < 3; i++) {
        float w = smoothstep(-4.0, 26.0, dot(r - kn, d));
        r = kn + rot2(-ang * w) * (p - kn);
    }
    float a = dot(r - kn, d);
    return r - d * max(a, 0.0) * (1.0 - 1.0 / max(len, 0.3));
}
// which finger a source point belongs to (below its knuckle line); id 0: A (near), 1: B, 2: C (far)
float fingerMask(vec2 p, int id) {
    if (id == 0) return (1.0 - smoothstep(318.8, 320.2, p.x)) * smoothstep(-5.0, -3.0, p.y - K1.y);
    if (id == 1) return smoothstep(318.8, 320.2, p.x) * (1.0 - smoothstep(374.0, 382.0, p.x)) * smoothstep(-5.0, -3.0, p.y - K1.y);
    return smoothstep(384.0, 390.0, p.x) * smoothstep(-5.0, -3.0, dot(p - K2, normalize(vec2(0.3, 1.0))));
}
// the wristband's two stripes, redrawn clean: near a stripe edge the paint is taken from inside the stripe or from
// the band beside it, so the edge is the fitted curve (measured on the art) instead of the traced stair-steps
vec2 cleanStripes(vec2 p) {
    float wx = step(286.0, p.x) * step(p.x, 424.0);
    if (wx < 0.5) return p;
    float x = p.x - 350.0;
    float c1 = ((-3.629e-5 * x + 4.394e-3) * x + 0.30690) * x + 455.41;
    float c2 = ((-4.003e-5 * x + 3.699e-3) * x + 0.33628) * x + 477.23;
    float d1 = p.y - c1, d2 = p.y - c2;
    if (abs(d1) < 6.6) p.y = c1 + 0.3 * d1;
    else if (abs(d1) < 10.5 && abs(d2) > 6.6) p.y = c1 + sign(d1) * 11.0;
    else if (abs(d2) < 6.6) p.y = c2 + 0.3 * d2;
    else if (abs(d2) < 10.5) p.y = c2 + sign(d2) * 11.5;
    return p;
}
// drawn fingertips: the art's fingers end under the flames, so each tip is cut on a line and closed with a round,
// inked cap whose colour is cloned from the finger just above the cut (its own shading, lateral position kept)
// .x = how far below the cut (0 above), .y = cap signed distance, .zw = clone source
vec4 tipCap(vec2 p, vec2 c, vec2 dir, float half_, float along) {
    vec2 d = normalize(dir);
    vec2 n = vec2(-d.y, d.x);
    float a = dot(p - c, d), b = dot(p - c, n);
    vec2 u = vec2(b / half_, max(a, 0.0) / along);
    float sd = (length(u) - 1.0) * min(half_, along);
    vec2 src = c + n * clamp(b, -half_ + 3.0, half_ - 3.0) - d * (6.0 + 0.25 * max(a, 0.0));
    float inBand = 1.0 - smoothstep(half_ + 2.0, half_ + 6.0, abs(b));
    return vec4(step(0.0, a) * inBand, sd, src);
}
// where a point of the hand (below the wrist, above the knuckles) is on screen
vec2 armFwd(vec2 x, float f) {
    x = WRIST + (x - WRIST) * sHand(f - 1.0);
    x = WRIST + rot2(aWrist(f - 1.2)) * (x - WRIST);
    x = ELBOW + rot2(aElbow(f - 1.0)) * (x - ELBOW);
    x = ELBOW + (x - ELBOW) * sArm(f - 1.0);
    return rootFwd(x, f);
}
float sleeveRegion(vec2 p) { return 1.0 - (1.0 - smoothstep(286.0, 296.0, p.x)) * smoothstep(283.0, 297.0, p.y); }

// anime flame tongues off the arrow's edge. Each cell may own one tongue that lives 8 frames as four drawings on
// twos: born (short), licking (long), broken off (a separate piece further out), dying (a small drop). Two flat
// tones and a hard core, no soft edge. Returns (coverage, core).
vec2 flameTongues(vec2 tq, float f, float grow, float e, float amp) {
    const float CS = 44.0;
    vec2 cell = floor(tq / CS);
    float cov = 0.0, core = 0.0;
    float fd = on2s(f);
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            vec2 id = cell + vec2(float(i), float(j));
            vec3 h = hash32(id + 17.0);
            vec2 c0 = (id + 0.25 + 0.5 * h.xy) * CS;
            float dE = layerDist(L_ARROW, TAIL + (c0 - TAIL) / grow) * grow;
            if (dE < -12.0 || dE > 10.0) continue;
            float ph = 2.0 * floor(h.z * 4.0);
            float age = mod(fd + ph, 8.0);
            float stg = floor(age / 2.0 + 0.01);
            vec3 hc = hash32(id + 31.0 * floor((fd + ph) / 8.0) + 5.0);
            if (hc.z < 0.25) continue;                                      // some cells rest this cycle
            vec2 dir = normalize(vec2(sign(c0.x - TAIL.x + 1e-3) * (0.25 + 0.6 * hc.x), -1.0));
            vec2 nn = vec2(-dir.y, dir.x);
            float Lm = (18.0 + 22.0 * hc.y) * amp, r0 = (5.0 + 5.0 * hc.x) * amp;
            float bo = stg < 1.5 ? 0.0 : (stg < 2.5 ? 0.6 * Lm : 1.15 * Lm);
            float L = stg < 0.5 ? 0.45 * Lm : (stg < 1.5 ? Lm : (stg < 2.5 ? 0.55 * Lm : 0.25 * Lm));
            float r = r0 * (stg < 0.5 ? 0.8 : (stg < 1.5 ? 1.0 : (stg < 2.5 ? 0.62 : 0.35)));
            vec2 rel = tq - c0 - dir * bo;
            float t = clamp(dot(rel, dir) / max(L, 1.0), 0.0, 1.0);
            float side = (hc.x - 0.5) * 0.6 * L * t * t;
            float rr = r * pow(1.0 - t, 0.9);
            float d = length(rel - dir * L * t - nn * side) - rr;
            cov = max(cov, 1.0 - smoothstep(-0.5 * e, 0.5 * e, d));
            core = max(core, 1.0 - smoothstep(-0.5 * e, 0.5 * e, d + 0.45 * rr));
        }
    }
    return vec2(cov, core);
}

// firelight on a figure colour: a tone is lit once the light front is past it by an amount that grows as the tone
// darkens (light cel planes face the arrow, shadow planes catch it late), on a hard edge; `extra` = local lights
vec3 litFig(vec3 c, float past, float lit, float lvl, float extra, float under, float e) {
    float tone = sqrt(clamp(luminance(c), 0.0, 1.0));
    float reach = lit * smoothstep(-3.0 * e, 3.0 * e, past - 320.0 * (1.0 - tone));
    float L = max(lvl * (0.10 + 0.90 * reach) * lit, extra);
    return c * L * under * mix(vec3(0.85, 0.5, 0.35), vec3(1.0), smoothstep(0.15, 0.85, L));
}

float segD(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a; vec2 ba = b - a; return length(pa - ba * clamp(dot(pa, ba) / max(dot(ba, ba), 1e-6), 0.0, 1.0)); }

vec3 shot(vec2 fragCoord, float t, float f) {
    vec2 uv = fragCoord / iResolution.xy;                       // y up
    // ---- beats ----
    float lit = step(18.0, f);
    float charge = ramp(f, 18.0, 54.0);
    float loose = step(54.0, f);
    float rel = max(f - 54.0, 0.0);
    float jolt = loose * exp(-rel / 2.2);
    float beat = pulse(f);
    float f2 = floor(f * 0.5) * 2.0;                            // flame drawings change on twos
    float t2 = f2 / 24.0;
    float flicker = 0.86 + 0.14 * gradientNoise(vec2(t2 * 11.0, 3.0)) + 0.06 * sin(t2 * 23.0);

    // ---- camera: holds the face, tilts down the arm and pushes in on the hand; jolts on the loose, holds while the
    // arrow leaves, then rides the thrown hand back up to his face as the fire climbs ----
    // (the camera moves less than before: the face holds through the whisper and blink, then one tilt to the hand)
    float push = ramp(f, 25.0, 50.0);
    vec2 c = mix(vec2(336.0, 418.0), vec2(356.0, 730.0), push);
    float vh = mix(372.0, 336.0, push) + 6.0 * wind(f);         // the wind-up eases the frame back with the arm
    float whip = 0.0;
    if (f >= 54.0) {
        whip = ramp(f, 56.8, 58.2);                             // whip to the wide in under 2 frames
        c = mix(vec2(337.5, 700.0), vec2(337.5, 430.0), whip);
        vh = mix(350.0, 374.0, whip) * (1.0 - 0.06 * jolt);
    }
    c += vec2(2.0 * fbm(vec2(f * 0.05, 1.0), 2), 3.0 * fbm(vec2(f * 0.045, 7.0), 2)) + vec2(0.0, -7.0) * (1.0 - ramp(f, 0.0, 20.0));
    c += 13.0 * jolt * vec2(sin(f * 2.4), cos(f * 3.1)) + 0.6 * wind(f) * (1.0 - loose) * vec2(sin(f * 1.9), cos(f * 2.6));
    c += 10.0 * vec2(sin(f * 2.2), cos(f * 2.9)) * bump(f, 57.8, 2.5);  // the whip lands with a shake
    c.y += 2.0 * beat * (1.0 - loose);
    float roll = 0.008 * sin(f * 0.13 + 1.0) * clamp((376.0 - vh) / 30.0, 0.0, 1.0) + 0.03 * jolt * sin(f * 2.0) + 0.02 * bump(f, 57.2, 2.0);
    vh = min(vh, 376.0);
    float hw = vh * 8.0 / 9.0 + 0.5 * vh * abs(roll) + 0.5;
    c.x = clamp(c.x, hw, REF_SIZE.x - hw);                      // never past the image sides
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    // ---- where the hand is: the arrow, the light and the spark hang on it ----
    float fh = min(f, 54.0);
    vec2 shift = armFwd(FINGERS, fh) - FINGERS;
    vec2 tail = TAIL + shift;
    vec2 strB = armFwd(STRH, f);
    vec2 strA = hand2Fwd(H2TIP, f);

    // ---- arrow pose: grows from its tail, flaps, pumps on beats, squashes, then is stretched and shot down its axis ----
    float grow = mix(0.16, 1.0, ramp(f, 18.0, 48.0)) * (1.0 + 0.07 * beat + 0.04 * windSteps(f)) + 0.02 * sin(t2 * 17.0) * charge;
    float mv = 1000.0 * pow(max(rel - 0.5, 0.0) / 2.6, 2.0);   // gone past the bottom edge by about rel 3
    float stA = 1.0 + 2.4 * ramp(rel, 0.0, 1.3);                // stretched long down its axis
    vec2 wob = vec2(fbm(q * 0.035 + vec2(0.0, t2 * 5.0), 3), fbm(q * 0.035 + vec2(9.0, t2 * 5.0), 3));
    float lick = smoothstep(0.0, 260.0, length(q - tail));
    vec2 qa = q - shift + wob * (1.0 + 1.5 * lick) * (0.5 + 0.5 * charge);

    // ---- firelight: floods outward from the arrow at 18, flickering, brightening in steps on the wind-up ----
    float dArrow = length((q - FINGERS - shift) * vec2(0.8, 1.0));
    float front = 30.0 + 1100.0 * ramp(f, 18.0, 31.0);
    float edgeN = 70.0 * fbm(q * 0.012 + vec2(0.0, t * 3.0), 3);
    float lraw = lit * (1.0 - smoothstep(front - 170.0, front, dArrow + edgeN));
    float sweep = 4.0 * lraw * (1.0 - lraw) * (1.0 - ramp(f, 27.0, 33.0));     // the light's leading edge, on the figure's rims
    float level = mix(0.55, 1.0, charge) * flicker * (1.0 + 0.12 * beat + 0.22 * windSteps(f));
    float light = lraw * level;

    // ---- release shock: a ring leaves the tail, the fire behind is sucked down after the arrow ----
    vec2 dT = q - tail;
    float rT = length(dT) + 1e-3;
    float ringR = 20.0 + 62.0 * rel;
    float ring = loose * exp(-rel / 5.0) * exp(-pow((rT - ringR) / (12.0 + 2.5 * rel), 2.0));
    float across = dT.x - dT.y * AXIS.x;
    float suck = loose * 90.0 * exp(-rel / 3.0) * (1.0 - exp(-rel / 0.6)) * exp(-abs(across) / 110.0) * smoothstep(-60.0, 80.0, dT.y);

    // ---- background fire, sampled through heat shimmer ----
    vec2 sh = vec2(fbm(vec2(q.x * 0.030, q.y * 0.018 + t * 4.2), 3), fbm(vec2(q.x * 0.022 + 5.0, q.y * 0.026 + t * 3.4), 3));
    float heat = (2.5 + 6.0 * charge) * exp(-max(rT - 120.0, 0.0) / 420.0) * (1.0 - 0.7 * loose);
    vec2 qb = clamp(q + sh * heat - 14.0 * ring * dT / rT - AXIS * suck, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    float roll1 = fbm(vec2(q.x * 0.008, q.y * 0.006 + t * 1.9) + 0.5 * sh, 4);
    float roll2 = fbm(vec2(q.x * 0.021 + 3.0, q.y * 0.011 + t * 3.6), 3);
    lin *= 1.0 + 0.28 * roll1 + 0.14 * roll2;
    lin += fireRamp(0.45) * (0.10 * max(roll1, 0.0) + 0.06 * max(roll2, 0.0));
    lin *= light * mix(vec3(0.75, 0.45, 0.35), vec3(1.0), smoothstep(0.2, 0.9, light));
    lin += fireRamp(0.8) * 0.5 * ring * light;

    // ---- the arrow ----
    vec4 arr = vec4(0.0);
    float dA = 60.0;
    vec2 paS = vec2(0.0);                                       // arrow source position (for the flames over the fingertips)
    if (lit > 0.5 && rel < 4.0) {
        vec2 pa;
        float sc = grow;
        if (f < 54.0) {
            pa = TAIL + (qa - TAIL) / grow;
            pa.y = TAIL.y + (pa.y - TAIL.y) / (1.0 - 0.10 * coil(f) - 0.05 * wind(f));
            float side = pa.x - TAIL.x;
            float flap = sign(side) * (0.045 * sin(f2 * 0.6 - length(pa - TAIL) * 0.012) + 0.05 * beat - 0.06 * coil(f) - 0.03 * wind(f));
            pa = turn(pa, TAIL, flap, smoothstep(50.0, 230.0, abs(side)));
            pa.x += 5.0 * sin(f2 * 0.8 + pa.y * 0.02) * smoothstep(120.0, 380.0, pa.y - TAIL.y);
        } else {
            vec2 d = qa - TAIL - AXIS * mv;
            float al = dot(d, AXIS);
            vec2 ac = d - AXIS * al;
            pa = TAIL + AXIS * (al / stA) + ac * (1.0 + 0.7 * ramp(rel, 0.0, 1.3));   // long and thin as it goes
            sc = 1.0;
        }
        paS = pa;
        arr = paintLayer(L_ARROW, pa, e / sc);
        float ldA = layerDist(L_ARROW, pa);
        dA = ldA > 58.0 ? 1e3 : ldA * sc;                   // the field saturates at 60: far is far, whatever the scale
        // the two dark knots of the art read as burnt holes in motion: recolour them as deep orange fire cores
        float darkK = 1.0 - smoothstep(0.30, 0.50, arr.r);                        // the maroon knots (orange fire has r > 0.6)
        arr.rgb = mix(arr.rgb, fireRamp(0.40 + 0.06 * flicker), 0.92 * darkK);
    }
    // flame tongues: separate drawn shapes born at the arrow's edge, licking out, breaking off and dying (on twos)
    vec2 tq = q - shift;
    if (lit > 0.5 && loose < 0.5) {
        vec2 ft = flameTongues(tq, f, grow, e, 0.45 + 0.55 * charge + 0.25 * windSteps(f));
        float tOn = (1.0 - arr.a) * ramp(f, 18.0, 22.0);
        lin = mix(lin, mix(fireRamp(0.64), fireRamp(0.93), ft.y) * 1.08, ft.x * tOn);
    }
    if (loose > 0.5 && rel < 9.0) {
        vec2 pr = q - shift - AXIS * suck * 1.6 + wob * 4.0;
        vec4 res = paintLayer(L_ARROW, pr, e);
        float keep = step(ramp(rel, 0.3, 8.0), valueNoise(pr * vec2(0.05, 0.02) + vec2(f2 * 0.7, -f2 * 0.4)) * 0.85 + 0.1);
        float lum = dot(res.rgb, vec3(0.3, 0.6, 0.1));
        vec3 burn = fireRamp(0.30 + 0.45 * smoothstep(0.05, 0.8, lum) - 0.15 * ramp(rel, 2.0, 8.0));
        lin = mix(lin, burn, res.a * keep * (1.0 - arr.a));
    }
    float glowR = mix(10.0, 34.0, charge) * (1.0 + 0.5 * beat) * flicker;
    float aGlow = lit * exp(-max(dA, 0.0) / glowR) * (1.0 - smoothstep(3.0, 6.0, rel));
    lin += fireRamp(0.72) * 0.25 * aGlow * (0.4 + 0.6 * charge);
    arr.rgb *= 1.0 + 0.25 * beat + 0.3 * jolt + 0.2 * coil(f) + 0.25 * windSteps(f);
    lin = over(lin, vec4(arr.rgb, arr.a * lit));
    // the wake: a solid ribbon of fire down the axis, from his fingers to the leaving arrow, thinning over 6 frames
    float wakeLen = mv + 40.0 + 400.0 * ramp(rel, 0.0, 1.0);
    float wN = valueNoise(vec2(dT.y * 0.02 - f2 * 1.3, f2 * 0.7));
    float wW = loose * (30.0 + 14.0 * wN) * (1.0 - ramp(rel, 1.0, 7.0)) * smoothstep(-30.0, 10.0, dT.y) * (1.0 - smoothstep(wakeLen - 80.0, wakeLen, dT.y));
    float wD = abs(across) - wW;
    float wake = 1.0 - smoothstep(-0.8, 0.8, wD);
    lin = mix(lin, mix(fireRamp(0.66), fireRamp(0.97), 1.0 - smoothstep(-0.45 * wW - 0.8, -0.45 * wW + 0.8, wD)) * 1.15, wake);
    lin += fireRamp(0.8) * 0.5 * loose * exp(-max(wD, 0.0) / 30.0) * (1.0 - ramp(rel, 1.0, 8.0)) * smoothstep(-90.0, 0.0, dT.y) * (1.0 - smoothstep(wakeLen - 120.0, wakeLen + 60.0, dT.y));
    // sparks thrown out of the tail on the release
    float sa = atan(dT.y, dT.x + 1e-3) * 9.0;
    float sh1 = hash11(floor(sa) + 3.0);
    float sr = 34.0 + rel * (26.0 + 70.0 * sh1);
    float sline = exp(-pow((fract(sa) - 0.5) * rT * 0.11, 2.0)) * smoothstep(sr - 46.0, sr, rT) * (1.0 - smoothstep(sr, sr + 5.0, rT));
    lin += fireRamp(0.95) * 1.1 * loose * step(0.5, sh1) * sline * exp(-rel / 4.5);

    // ---- embers: slow drifters, fast streaks of the fall, all pushed outward by the release ----
    vec2 qe = q - dT / rT * 70.0 * loose * (1.0 - exp(-rel / 4.0)) * exp(-rT / 600.0);
    float em = embers(qe, t, 54.0, 150.0, 3.0) + 0.8 * embers(qe, t, 31.0, 235.0, 11.0);
    em += 0.7 * embers(vec2(qe.x, qe.y * 0.28), t, 46.0, 190.0, 23.0);
    lin += fireRamp(0.85) * 1.5 * em * light * (0.4 + 0.6 * charge);

    // ---- the fire string, drawn: rear fingertips -> near hand. Lights at 18, taut with the draw, snaps at 54 ----
    float strOn = lit * (1.0 - ramp(f, 56.0, 59.5));
    float dStr = 1e3;
    float sStr = 0.0;
    if (strOn > 0.0) {
        vec2 a = mix(strB, strA, ramp(f, 18.0, 23.0));
        a = mix(a, strB, ramp(f, 54.0, 58.0));
        vec2 ab = strB - a;
        vec2 perp = vec2(-ab.y, ab.x) / max(length(ab), 1e-3);
        float sag = 13.0 * (1.0 - drawA(f)) + 2.5 * beat * sin(f * 4.0) + 1.5 * tremor(f) + 16.0 * jiggle(f, 54.0, 5.0, 6.0);
        vec2 cc = 0.5 * (a + strB) + perp * sag;
        vec2 qs = q + 4.5 * vec2(fbm(vec2(q.y * 0.06 - t2 * 7.0, q.x * 0.05), 2), fbm(vec2(q.x * 0.06, q.y * 0.05 - t2 * 6.0), 2));
        vec2 p0 = a;
        for (int i = 1; i <= 8; i++) {
            float s = float(i) / 8.0;
            vec2 p1 = mix(mix(a, cc, s), mix(cc, strB, s), s);
            float d = segD(qs, p0, p1);
            if (d < dStr) { dStr = d; sStr = s - 0.0625; }
            p0 = p1;
        }
        float dp = length((qs - a) * vec2(1.0, 0.75)) - (5.0 + 3.0 * drawA(f) + 2.0 * beat) * (1.0 - loose);
        dStr = min(dStr, dp + 4.5);
        float db = length((qs - strB - vec2(-4.0, -6.0)) * vec2(0.8, 1.0)) - (9.0 + 3.0 * beat) * (1.0 - ramp(f, 54.0, 57.0));
        dStr = min(dStr, db + 4.5);
    }
    float strW = (4.0 + 5.0 * sin(3.14159 * clamp(sStr, 0.0, 1.0))) * (0.8 + 0.5 * drawA(f) + 0.3 * wind(f)) * (1.0 + 0.4 * beat)
               + 5.0 * max(fbm(vec2(sStr * 7.0 - t2 * 5.0, t2 * 3.0), 2), 0.0);
    float strA1 = strOn * (1.0 - smoothstep(strW - 0.8, strW + 0.8, dStr));
    float strCore = 1.0 - smoothstep(0.42 * strW - 0.7, 0.42 * strW + 0.7, dStr);
    lin += fireRamp(0.7) * 0.45 * strOn * exp(-max(dStr, 0.0) / 13.0) * flicker;

    // ---- the figure, cel-crisp. The firelight reaches it from the arrow outward: the planes facing the arrow (the
    // light cel tones) catch it first on a hard edge, the shadow tones hold dark longer, a thin rim rides the front ----
    float sk = clamp(f / 18.0, 0.0, 1.0);
    vec2 spEnd = armFwd(vec2(334.0, 588.0), f);
    vec2 sp = mix(vec2(322.0, 222.0), spEnd, sk * sk * (3.0 - 2.0 * sk)) + vec2(16.0 * sin(t * 5.0 + 1.0), 7.0 * sin(t * 8.3)) * (1.0 - sk);
    float sd = length(q - sp);
    float sparkOn = (1.0 - lit) * (0.7 + 0.3 * sin(t * 31.0)) * smoothstep(0.0, 3.0, f + 1.0);
    float sparkLight = sparkOn * 0.30 * exp(-sd * sd / (95.0 * 95.0));
    float past = front - dArrow - edgeN;                                     // px behind the light front
    float ignite = 0.75 * lit * (1.0 - ramp(f, 22.0, 30.0)) * exp(-length(q - tail + vec2(0.0, 55.0)) / 70.0);
    float strGlow = 0.60 * strOn * exp(-max(dStr, 0.0) / 46.0) * (1.0 - 0.6 * ramp(f, 26.0, 32.0));
    float extra = max(sparkLight, max(ignite, strGlow));
    float under = mix(0.72, 1.12, smoothstep(300.0, 700.0, q.y)) + 0.10 * beat;
    float lvl = mix(0.55, 1.0, charge) * flicker * (1.0 + 0.12 * beat + 0.22 * windSteps(f));
    float rimK = lit * (smoothstep(-12.0, 0.0, past) * (1.0 - smoothstep(40.0, 220.0, past)) + 0.18 * charge);
    vec3 rimCol = fireRamp(0.86) * (0.9 * rimK) * (1.0 - loose * 0.5);
    vec3 inkCol = srgbToLinear(vec3(0.16, 0.07, 0.03));

    vec2 pB = bodyInv(q, f, t);
    vec4 body = paintLayer(L_BODY, pB, e);
    body.rgb = mix(body.rgb, inkCol, 0.8 * paintLayer(L_INK, pB, e).a);
    float dB = layerDist(L_BODY, pB);

    vec2 eyeNow = headFwd(EYE, f);
    vec2 tgt = mix(sp, tail + vec2(0.0, 120.0), smoothstep(17.0, 20.0, f));
    tgt = mix(tgt, tail + AXIS * (mv + 200.0), ramp(f, 54.0, 55.5));          // the eye chases the arrow
    tgt = mix(tgt, eyeNow + vec2(40.0, 30.0), ramp(f, 61.0, 64.0)) - eyeNow;   // then comes back to us
    vec2 look = 2.6 * tgt / max(length(tgt), 1.0);
    vec2 pL;
    vec2 pH = headInv(q, f, look, pL);
    vec4 head = paintLayer(L_HEAD, pH, e);
    head.rgb = mix(head.rgb, inkCol, 0.8 * paintLayer(L_INK, pH, e).a);
    float dH = layerDist(L_HEAD, pH);
    float eo = clamp(eyeOpen(f), 0.0, 1.0);
    vec2 ue = vec2((pL.y - EYE.y) / 17.0, (pL.x - EYE.x) / 10.0);
    if (eo < 0.985 && abs(ue.x) < 1.05 && abs(ue.y) < 1.4) {
        float arch = sqrt(max(1.0 - ue.x * ue.x, 0.0));
        float yLid = mix(0.80 * arch, -arch, eo);
        float px = e / 10.0;
        float cover = (1.0 - smoothstep(yLid - px, yLid + px, ue.y)) * smoothstep(-arch - 0.10 - px, -arch - 0.10 + px, ue.y) * (1.0 - smoothstep(0.92, 1.0, abs(ue.x)));
        vec3 lidCol = paintLayer(L_HEAD, vec2(236.0, 254.0), e).rgb;
        head.rgb = mix(head.rgb, lidCol, cover * head.a);
        float lw = 0.10 + 0.06 * arch;
        float lash = (1.0 - smoothstep(lw - px, lw + px, abs(ue.y - yLid))) * (1.0 - smoothstep(0.90, 1.0, abs(ue.x)));
        head.rgb = mix(head.rgb, srgbToLinear(vec3(0.10, 0.05, 0.03)), lash);
    }

    vec2 p2 = hand2Inv(q, f);
    vec4 hand2 = paintLayer(L_HAND2, p2, e);
    hand2.rgb = mix(hand2.rgb, inkCol, 0.8 * paintLayer(L_INK, p2, e).a);

    // the near hand: palm / wrist / forearm from one map, the three fingers as rigid copies of themselves on top
    vec2 pA0 = armInv(q, f);
    vec2 pAs = cleanStripes(pA0);
    vec4 arm = paintLayer(L_ARM, pAs, e);
    arm.rgb = mix(arm.rgb, inkCol, 0.8 * paintLayer(L_INK, pA0, e).a);
    float dAr = layerDist(L_ARM, pA0);
    arm.a *= mix(smoothstep(-1.0, 0.5, layerDist(L_BODY, pA0)), 1.0, sleeveRegion(pA0));
    arm.a *= 1.0 - max(max(fingerMask(pA0, 0), fingerMask(pA0, 1)), fingerMask(pA0, 2));
    vec2 fPiv[3] = vec2[3](vec2(300.0, 648.0), vec2(340.0, 648.0), K2);
    vec2 fDir[3] = vec2[3](vec2(0.0, 1.0), vec2(0.04, 1.0), vec2(0.30, 1.0));
    float fTg[3] = float[3](31.0, 35.0, 35.6);
    float fK[3] = float[3](1.0, 0.30, -1.0);
    float fDl[3] = float[3](0.0, 0.7, 1.3);
    vec2 capC[3] = vec2[3](vec2(300.0, 716.0), vec2(338.0, 722.0), vec2(446.0, 711.0));
    vec2 capD[3] = vec2[3](vec2(0.0, 1.0), vec2(0.04, 1.0), vec2(0.30, 1.0));
    vec2 capS[3] = vec2[3](vec2(21.0, 17.0), vec2(19.0, 16.0), vec2(31.0, 19.0));
    float tipCov = 0.0;
    for (int k = 2; k >= 0; k--) {
        float s = 1.3 * float(k) + 1.0;
        float fk = f - fDl[k] * (1.0 - loose);                              // they grip one after another, open together
        vec2 pk = fingerInv(pA0, fPiv[k], fDir[k], fingerAng(fk, fTg[k], s, fK[k]), fingerLen(fk, fTg[k], s));
        float m = fingerMask(pk, k);
        if (m < 0.001) continue;
        vec4 cf = paintLayer(L_ARM, pk, e);
        cf.rgb = mix(cf.rgb, inkCol, 0.8 * paintLayer(L_INK, pk, e).a);
        cf.a *= m;
        // the art's fingertips end ragged under the flames: cut on a line, close with a drawn inked cap
        vec4 cp = tipCap(pk, capC[k], capD[k], capS[k].x, capS[k].y);
        float cut = cp.x;
        // the flame licks traced into the arm mask beside the fingertips are not fingers: cut them off
        if (k == 0) cut = max(cut, max((1.0 - smoothstep(279.0, 283.0, pk.x)) * smoothstep(708.0, 712.0, pk.y), (1.0 - smoothstep(266.0, 270.0, pk.x)) * smoothstep(668.0, 676.0, pk.y)));
        if (k == 1) cut = max(cut, smoothstep(358.0, 362.0, pk.x) * smoothstep(686.0, 694.0, pk.y));
        if (k == 2) cut = max(cut, (1.0 - smoothstep(396.0, 400.0, pk.x)) * smoothstep(670.0, 678.0, pk.y));
        float cov = cp.x * (1.0 - smoothstep(-0.5 * e, 0.5 * e, cp.y)) * m;
        cf.a *= 1.0 - cut;
        if (cov > 0.001) {
            vec3 col = paintLayer(L_ARM, cp.zw, e).rgb;
            col = mix(col, inkCol, 1.0 - smoothstep(0.6 - 0.5 * e, 1.1 + 0.5 * e, abs(cp.y + 0.9)));
            cf = vec4(mix(cf.rgb, col, cov), max(cf.a, cov));
        }
        if (k == 0) cf.rgb = mix(cf.rgb, inkCol, (1.0 - smoothstep(0.5, 1.5, abs(pk.x - 318.8))) * smoothstep(694.0, 702.0, pk.y));
        tipCov = max(tipCov, cov);
        float ao = cf.a + arm.a * (1.0 - cf.a);
        arm = vec4((cf.rgb * cf.a + arm.rgb * arm.a * (1.0 - cf.a)) / max(ao, 1e-4), ao);
    }
    // knuckles whiten as he squeezes before the loose
    float wKn = smoothstep(596.0, 622.0, pA0.y) * (1.0 - smoothstep(664.0, 690.0, pA0.y)) * (1.0 - smoothstep(450.0, 470.0, pA0.x));
    float paleT = step(0.45, luminance(arm.rgb));                              // only the lit knuckle planes, flat
    arm.rgb = mix(arm.rgb, srgbToLinear(vec3(1.0, 0.97, 0.78)), paleT * step(0.5, wKn) * (0.45 * coil(f) + 0.15 * wind(f)));

    // rim: a thin hard line on the outer silhouette only (never along a cut between parts), no outer halo
    float rimB = (1.0 - smoothstep(1.4, 2.6, -dB)) * step(dB, 0.3) * smoothstep(3.0, 14.0, dH) * smoothstep(3.0, 14.0, dAr);
    float rimH = (1.0 - smoothstep(1.4, 2.6, -dH)) * step(dH, 0.3) * smoothstep(3.0, 14.0, dB);
    float rimA = (1.0 - smoothstep(1.4, 2.6, -dAr)) * step(dAr, 0.3) * smoothstep(3.0, 14.0, layerDist(L_BODY, pB)) * (1.0 - tipCov);
    float hot = lit * (1.0 - loose * (1.0 - exp(-rel / 3.0)) * 0.5) * (0.10 + 0.25 * charge + 0.2 * beat + 0.2 * windSteps(f)) * smoothstep(560.0, 760.0, pA0.y);

    lin = over(lin, vec4(litFig(body.rgb, past, lit, lvl, extra, under, e) + rimCol * rimB, body.a));
    lin = over(lin, vec4(litFig(head.rgb, past, lit, lvl, extra, under, e) + rimCol * rimH, head.a));
    lin = over(lin, vec4(litFig(hand2.rgb, past, lit, lvl, 1.3 * extra, under, e), hand2.a));
    lin = over(lin, vec4(mix(fireRamp(0.66), fireRamp(0.95), strCore) * (0.9 + 0.3 * flicker), strA1));
    lin = over(lin, vec4(litFig(arm.rgb, past, lit, lvl, extra, under, e) * (1.0 + hot) + rimCol * rimA + fireRamp(0.75) * 0.25 * hot, arm.a));
    lin = over(lin, vec4(litFig(body.rgb, past, lit, lvl, extra, under, e) + rimCol * rimB, body.a * sleeveRegion(pB) * smoothstep(275.0, 290.0, pB.x)));
    // before the loose the arrow's own flames burn in front of his fingertips (as drawn)
    float overTips = lit * (1.0 - loose) * smoothstep(686.0, 700.0, paS.y) * (1.0 - smoothstep(820.0, 840.0, paS.y)) * (1.0 - smoothstep(150.0, 190.0, abs(paS.x - TAIL.x)));
    lin = over(lin, vec4(arr.rgb, arr.a * overTips));

    lin += fireRamp(1.0) * sparkOn * (1.6 * exp(-sd * sd / 7.0) + 0.35 * exp(-sd / 7.0)) + fireRamp(0.55) * sparkOn * 0.10 * exp(-sd / 26.0);

    // ---- ignition at 18 and the release at 54 land on a hot frame ----
    lin += fireRamp(0.5) * 0.35 * lit * exp(-max(f - 18.0, 0.0) / 1.0) * (1.0 - loose) * exp(-dArrow / 140.0);
    lin += fireRamp(0.9) * 0.6 * loose * exp(-rel / 0.7);
    // the whip to the wide: speed lines along the move for the two frames it takes
    float wv = bump(f, 56.8, 1.6);
    if (wv > 0.0) {
        float ln = step(0.82, hash11(floor(fragCoord.x / 7.0) + 3.0 * floor(f * 2.0)));
        lin = mix(lin, fireRamp(0.95), 0.55 * wv * ln * (0.5 + 0.5 * sin(fragCoord.y * 0.004 + hash11(floor(fragCoord.x / 7.0)) * 6.0)));
    }

    // ---- 57-72: fire climbs over everything as stacked flame silhouettes, then white ----
    float rise = ramp(f, 57.0, 70.0);
    if (rise > 0.0) {
        float asp = iResolution.x / iResolution.y;
        float fd = on2s(f);
        float pxu = 1.5 / iResolution.y;
        for (int i = 0; i < 4; i++) {
            float fi = float(i);
            float base = -0.28 + 1.55 * rise - 0.13 * fi;
            float xs = uv.x * asp * (3.0 + 1.3 * fi) + 7.3 * fi + 0.15 * sin(fd * 0.4 + fi);
            float col = floor(xs), fr = fract(xs);
            float h1 = hash11(col + 17.0 * fi + 1.0);
            float age = fract(fd / 8.0 + h1);                                    // each tongue: born, licks up, tears off
            float hgt = (0.06 + 0.30 * pow(hash11(col + 17.0 * fi + 9.0), 1.5)) * (0.45 + 0.9 * age);
            float lean = (h1 - 0.5) * 0.8;
            float wid = 0.55 + 0.45 * hash11(col + 17.0 * fi + 4.0);
            float hy = clamp((uv.y - base) / max(hgt, 0.01), 0.0, 1.0);
            float frl = (fr - 0.5 - lean * hy * hy - 0.08 * sin(hy * 6.0 + fd * 0.9 + h1 * 6.0) * hy) / wid;
            float yTop = base + hgt * pow(max(1.0 - abs(2.0 * frl), 0.0), 2.2);
            // a second, smaller tongue between the big ones
            float fr2 = fract(xs + 0.5) - 0.5;
            yTop = max(yTop, base + 0.35 * hgt * hash11(col + 3.0 * fi + 40.0) * pow(max(1.0 - abs(3.0 * fr2), 0.0), 2.0));
            float cov = 1.0 - smoothstep(-pxu, pxu, uv.y - yTop);
            // the torn-off piece above the tongue rises and shrinks
            vec2 bp = vec2((col + 0.5 + lean) / (asp * (3.0 + 1.3 * fi)), base + hgt * (1.15 + 0.9 * age));
            vec2 dv = vec2((uv.x - bp.x) * asp, uv.y - bp.y);
            float br = 0.028 * (1.0 - age) * step(0.45, age) * step(0.5, fi);
            float drop = length(vec2(dv.x, max(dv.y, 0.0) * 0.45 + min(dv.y, 0.0))) - br;
            cov = max(cov, 1.0 - smoothstep(-pxu, pxu, drop));
            lin = mix(lin, fireRamp(0.38 + 0.18 * fi) * (1.0 + 0.1 * fi), cov);
        }
        lin += fireRamp(0.6) * 0.12 * rise;
    }
    float white = ramp(f, 65.0, 71.0);
    lin = mix(lin, vec3(1.0), white * white) + vec3(1.0, 0.9, 0.6) * 0.5 * white;
    return lin;
}
