#define SHOT_GRAIN 0.0
#define SHOT_VIGNETTE 0.0
// d6 p1: the hand sign. The arm punches up on an arc out of its sleeve, wrist and fingers drag behind and whip
// straight, the front finger sweeps across the back one (f2.5-6.5), the thumb clamps on the beat (f9), the fist
// tightens and trembles while the light eats it; white by f17. Rig and timeline: ../RIG.md
const vec2 SUN = vec2(960.0, 470.0);
const vec2 ARMP = vec2(950.0, 1500.0);      // far pivot of the forearm's arc (elbow, below the frame)
const vec2 WRIST = vec2(940.0, 862.0);
const vec2 KNK = vec2(905.0, 425.0);        // knuckle line of the two raised fingers
const vec2 TIPJ = vec2(930.0, 235.0);       // their middle joints
const vec2 FK = vec2(966.0, 392.0);         // front finger's knuckle
const vec2 TP = vec2(1112.0, 618.0);        // thumb's base joint

vec2 mirrorIn(vec2 p) {
    p = REF_SIZE - abs(mod(p, 2.0 * REF_SIZE) - REF_SIZE);
    return clamp(p, vec2(0.5), REF_SIZE - 0.5);
}
float ease3(float x) { x = clamp(x, 0.0, 1.0); float y = 1.0 - x; return y * y * y; }
// how far below its drawn place the arm is (1 = 340 px down), with a small overshoot past the top
float rise(float f) { return ease3(f / 5.0) - 0.05 * bump(f, 3.2, 5.0); }
// lean of the forearm (clockwise +): comes in leaning right, swings upright, a little past, back
float tilt(float f) { float x = clamp(f / 6.5, 0.0, 1.0); return 0.13 * (1.0 - x) * (1.0 - x) - 0.02 * bump(f, 5.0, 5.0); }
// the raised fingers: loose and bent at first, dragged by the swing, whip straight, past, settle
float knuck(float f) { return 0.30 * ease3((f - 1.0) / 5.5) - 0.07 * bump(f, 5.5, 4.5) + 1.5 * (tilt(f - 1.4) - tilt(f)); }
// front finger: open (leaning right, uncrossed) until f2.5, sweeps across by f6.5, presses past, holds
float cross_(float f) { return 0.24 * (1.0 - ramp(f, 3.0, 7.0)) - 0.045 * bump(f, 6.5, 3.5) - 0.02 * ramp(f, 9.0, 13.0); }
// front finger's upper joints wrap over the back finger (tip goes left): arrives after the back finger, overshoots,
// settles, then presses tighter through the hold
float wrap_(float f) { return -0.25 * snap(f, 6.0, 5.0) - 0.035 * ramp(f, 9.5, 16.0); }
// the hand's travel out of the cuff after the beat: drops a touch as the sign locks, then strains slowly upward
float lift_(float f) { return 16.0 * ramp(f, 9.8, 17.0) - 7.0 * bump(f, 9.0, 2.2); }
float sdCap(vec2 p, vec2 a, vec2 b, float ra, float rb) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    return length(pa - ba * h) - mix(ra, rb, h);
}
// the back finger's upper half, which the art hides behind the front finger: drawn here (outer edge of its outline)
float backFinger(vec2 p) {
    return min(sdCap(p, vec2(840.0, 323.0), vec2(945.0, 143.0), 48.0, 46.0), sdCap(p, vec2(945.0, 143.0), vec2(992.0, 98.0), 46.0, 42.0));
}
// thumb: held open, accelerates shut and lands on the beat (f9), small rebound
float thumb_(float f) { return 0.26 * (1.0 - pow(clamp((f - 3.5) / 5.5, 0.0, 1.0), 2.2)) + 0.035 * jiggle(f, 9.0, 4.0, 9.0); }

vec2 armInv(vec2 q, float f, float lag, float trem) {
    vec2 p = q;
    p.y -= 340.0 * rise(f - lag);
    p = turn(p, ARMP, tilt(f - 0.5 * lag) + trem, 1.0);
    float v = exp(-max(f - lag, 0.0) / 1.5);
    float sq = bump(f - lag, 3.0, 4.5);
    return stretch(p, vec2(950.0, 1080.0), vec2(1.0 - 0.05 * v + 0.03 * sq, 1.0 + 0.15 * v - 0.045 * sq), 1.0);
}
// upper edge of the cuff's front rim (the hand goes in behind it)
float rimY(float x) {
    float y = mix(826.0, 853.0, clamp((x - 745.0) / 80.0, 0.0, 1.0));
    y = mix(y, 888.0, clamp((x - 825.0) / 85.0, 0.0, 1.0));
    y = mix(y, 910.0, clamp((x - 910.0) / 60.0, 0.0, 1.0));
    y = mix(y, 908.0, clamp((x - 970.0) / 58.0, 0.0, 1.0));
    return mix(y, 868.0, clamp((x - 1028.0) / 117.0, 0.0, 1.0));
}
vec4 lay(vec4 a, vec4 s) { return vec4(mix(a.rgb, s.rgb, s.a), max(a.a, s.a)); }

vec3 shot(vec2 fragCoord, float t, float f) {
    float pulse = step(9.0, f) * exp(-max(f - 9.0, 0.0) / 2.5);     // the sign locks on the beat
    float swell = ramp(f, 7.0, 17.0);
    float tens = ramp(f, 9.0, 13.0);
    float arrive = exp(-f / 2.2);

    // camera: rides up with the punch, is bumped by the stop, pushes in, shakes as the light swells
    float pr = ramp(f, 0.0, 17.0);
    vec2 c = vec2(960.0 + 460.0 * tilt(f - 0.8), mix(520.0, 492.0, pr) + 45.0 * rise(f - 0.6));
    float vh = mix(960.0, 840.0, pr) * (1.0 + 0.07 * arrive - 0.035 * pulse);
    c += (1.5 + 8.0 * swell) * vec2(sin(f * 2.3), cos(f * 3.1)) * (0.3 + swell);
    c.y += 9.0 * jiggle(f, 3.2, 3.0, 7.0);
    vec2 hw = vec2(0.5 * vh * 16.0 / 9.0 + 8.0, 0.5 * vh + 8.0);
    c = clamp(c, hw, REF_SIZE - hw);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.012 * jiggle(f, 3.2, 2.0, 6.0), e);

    // ---- rays: each one breathes on its own, the burst spins up when the hand arrives and kicks on the beat
    vec2 r = q - SUN;
    float rl = length(r);
    float a = atan(r.y, r.x + 1e-5);
    float rot = 0.22 * t + 0.10 * (1.0 - arrive) + 0.07 * (1.0 - pulse) * step(9.0, f);
    float far = smoothstep(60.0, 300.0, rl);
    float wob = 0.040 * sin(a * 5.0 + f * 0.7) + 0.022 * sin(a * 11.0 - f * 1.1 + 2.0) + 0.012 * sin(a * 23.0 + f * 1.9);
    float a2 = a - rot - wob * far;
    float rad = rl * (1.0 - 0.05 * pr + 0.05 * pulse);
    vec3 lin = paintLayer(L_BG, mirrorIn(SUN + rad * vec2(cos(a2), sin(a2))), e).rgb;
    vec3 cyan = srgbToLinear(vec3(0.55, 0.96, 1.0));
    // shards of light thrown outward along the rays
    float lane = pow(0.5 + 0.5 * sin(a * 29.0 + 3.0 * sin(a * 7.0 + 1.0)), 10.0);
    float dash = pow(0.5 + 0.5 * sin(rl * 0.018 - f * 1.5 + 5.0 * sin(a * 13.0)), 3.0);
    lin += cyan * lane * dash * (0.25 + 0.9 * swell + 0.6 * pulse) * smoothstep(140.0, 420.0, rl);
    // shock ring when the sign locks
    float ringR = 90.0 + 95.0 * max(f - 9.0, 0.0);
    float ring = exp(-pow((rl - ringR) / (22.0 + 4.0 * max(f - 9.0, 0.0)), 2.0)) * step(9.0, f) * exp(-max(f - 9.0, 0.0) / 3.5);
    lin += mix(cyan, vec3(1.4), 0.5) * ring * 0.9;

    // ---- the arm
    float trem = tens * (0.004 * sin(f * 5.3) + 0.003 * sin(f * 8.1 + 1.0));
    float eff = tens * (0.6 + 0.8 * swell);                         // effort: every joint shakes on its own
    // sleeve: a breath behind the hand; the cuff flares as the wrist punches through it and rings down
    vec2 pS = armInv(q, f, 0.3, 0.6 * trem);
    float cuff = 1.0 - smoothstep(880.0, 1070.0, pS.y);
    pS = stretch(pS, vec2(948.0, 905.0), vec2(1.0 + 0.07 * jiggle(f, 2.2, 2.4, 5.0) + 0.05 * exp(-f / 1.5), 1.0 + 0.03 * jiggle(f, 3.0, 2.4, 5.0)), cuff);
    pS.x += (3.5 * jiggle(f, 3.5, 2.0, 4.0) + 3.0 * jiggle(f, 10.0, 2.6, 5.0)) * sin(pS.y * 0.028) * smoothstep(900.0, 1000.0, pS.y);   // folds shiver
    pS.y += 0.45 * lift_(f - 1.2) + 4.0 * jiggle(f, 10.2, 2.4, 6.0);    // the cuff follows the wrist a frame late
    pS = stretch(pS, vec2(948.0, 905.0), vec2(1.0 + 0.035 * jiggle(f, 10.0, 2.8, 6.0), 1.0), cuff);
    // hand: wrist lags the forearm, then rings; the grip tightens on the beat
    vec2 pH0 = armInv(q, f, 0.0, trem);
    float wr = 1.5 * (tilt(f - 1.4) - tilt(f)) + 0.10 * ease3(f / 4.5) - 0.035 * jiggle(f, 4.5, 2.6, 6.0);
    wr += 0.028 * jiggle(f, 9.0, 2.4, 5.0) + eff * (0.011 * sin(f * 4.1) + 0.007 * sin(f * 6.7 + 2.0));
    pH0 = turn(pH0, WRIST, wr, 1.0);
    pH0.y += lift_(f);                                              // drops on the beat, then strains out of the cuff
    pH0 = stretch(pH0, vec2(950.0, 620.0), vec2(1.0 - 0.028 * pulse - 0.012 * tens, 1.0 + 0.02 * pulse), 1.0);
    // raised fingers: knuckles, then the middle joints a little later
    float kn = knuck(f) + 0.022 * jiggle(f, 9.0, 3.0, 6.0) + eff * 0.012 * sin(f * 3.3 + 1.0);
    vec2 pH = bend(pH0, KNK, vec2(-0.39, -0.92), kn, 40.0);
    pH = bend(pH, TIPJ, vec2(0.03, -1.0), 0.7 * knuck(f - 0.9) + eff * 0.010 * sin(f * 4.4 + 2.5), 60.0);
    // front finger crosses over
    float cr = cross_(f);
    vec2 pF = turn(pH, FK, cr, 1.0);
    pF = bend(pF, vec2(945.0, 215.0), vec2(0.0, -1.0), 0.8 * (cross_(f - 1.0) - cr) + wrap_(f) + eff * 0.012 * sin(f * 4.7 + 0.6), 70.0);
    // thumb
    float th = thumb_(f) + eff * (0.010 * sin(f * 5.1 + 2.0) - 0.012);
    vec2 pT = turn(pH0, TP, th, 1.0);
    pT = bend(pT, vec2(1122.0, 468.0), vec2(0.0, -1.0), 0.7 * th, 36.0);

    vec4 sl = paintLayer(L_SLEEVE, pS, e);
    sl.rgb = mix(sl.rgb, srgbToLinear(vec3(0.055, 0.12, 0.16)), max(smoothstep(0.30, 0.55, sl.r), smoothstep(0.30, 0.45, sl.g) * smoothstep(5.0, 9.0, -layerDist(L_ARM, pS))));   // no pale specks or stray outline inside the cloth
    vec4 arm = sl;
    // inside of the cuff behind the wrist (flat, as in the art)
    float yTop = mix(790.0, 812.0, clamp((pS.x - 825.0) / 205.0, 0.0, 1.0));
    float inI = smoothstep(816.0, 822.0, pS.x) * (1.0 - smoothstep(1030.0, 1036.0, pS.x)) * step(yTop, pS.y) * step(pS.y, rimY(pS.x) + 2.0);
    vec3 navy = srgbToLinear(mix(vec3(0.051, 0.094, 0.137), vec3(0.059, 0.145, 0.188), clamp((pS.x - 825.0) / 205.0, 0.0, 1.0)));
    arm = lay(arm, vec4(navy, inI));
    vec4 thm = paintLayer(L_THUMB, pT, e);
    vec4 hnd = paintLayer(L_HAND, pH, e);
    // the thumb's hidden side (under-paint behind the fist) must not carry the outline's cyan
    float cyT = smoothstep(0.12, 0.35, thm.b - thm.r);
    thm.a *= 1.0 - cyT * max(paintLayer(L_HAND, pT, e).a, boxMask(pT, vec2(1030.0, 325.0), vec2(1088.0, 430.0), 6.0));
    vec4 fng = paintLayer(L_FING, pF, e);
    // what the front finger hides of the back one near the knuckle: flat shadow tone (the art's own mauve)
    float foot = paintLayer(L_FING, pH, e).a;
    hnd.rgb = mix(hnd.rgb, srgbToLinear(vec3(0.322, 0.275, 0.345)), foot);
    // above that the hidden back finger is DRAWN (bk), so the art's sliver of its tip and the under-paint go
    hnd.a *= 1.0 - max(foot * (1.0 - smoothstep(372.0, 396.0, pH.y)), boxMask(pH, vec2(990.0, 40.0), vec2(1056.0, 210.0), 3.0));
    float dB = backFinger(pH);
    dB = max(dB, min(layerDist(L_ARM, pH), pH.y - 130.0));       // below its tip it stays inside the drawn outline
    vec3 inkC = srgbToLinear(vec3(0.07, 0.05, 0.09));
    float litB = fillAA(-(backFinger(pH - vec2(-11.0, 19.0)) + 9.5), e) * (1.0 - paintLayer(L_FING, pF + vec2(-15.0, 5.0), e).a);
    vec3 bkC = mix(srgbToLinear(vec3(0.322, 0.275, 0.345)), srgbToLinear(vec3(0.95, 0.74, 0.71)), litB);
    bkC = mix(bkC, inkC, fillAA(abs(dB + 7.6) - 1.7, e));
    bkC = mix(bkC, srgbToLinear(vec3(0.10, 0.88, 0.95)), fillAA(-(dB + 5.6), e));
    vec4 bk = vec4(bkC, fillAA(dB, e));
    // where the front finger lies over the back one its outline is ink, not the cyan rim
    fng.rgb = mix(fng.rgb, inkC, smoothstep(0.12, 0.35, fng.b - fng.r) * fillAA(dB + 5.0, e));
    // the art's cyan outline fills the notch between knuckle and thumb and the corners at the cuff: those wedges
    // belong to the closed pose, so they go while the thumb is open / wherever the wrist has left the cuff
    float cyanish = smoothstep(0.12, 0.35, hnd.b - hnd.r);
    hnd.a *= 1.0 - cyanish * max(boxMask(pH, vec2(1040.0, 325.0), vec2(1112.0, 420.0), 8.0), smoothstep(770.0, 790.0, pH.y));
    // the wrist that was inside the cuff: keep it a wrist (two straight inked sides), not a spread of under-paint
    float below = smoothstep(-3.0, 3.0, pH.y - rimY(pH.x) + 4.0);
    hnd.a *= mix(1.0, smoothstep(821.0, 824.0, pH.x) * (1.0 - smoothstep(1030.0, 1033.0, pH.x)), below);
    // nothing of the hand beside the wrist at cuff height (outline corners, glow), no pale under-paint in the wrist
    hnd.a *= 1.0 - smoothstep(765.0, 780.0, pH.y) * (1.0 - smoothstep(819.0, 823.0, pH.x));
    hnd.rgb = mix(hnd.rgb, srgbToLinear(vec3(0.322, 0.275, 0.345)), smoothstep(0.6, 0.8, min(hnd.g, hnd.b)) * smoothstep(760.0, 790.0, pH.y));
    float wink = below * (1.0 - smoothstep(1.0, 2.2, min(abs(pH.x - 825.0), abs(pH.x - 1029.0))));
    hnd.rgb = mix(hnd.rgb, srgbToLinear(vec3(0.07, 0.05, 0.09)), wink);
    arm = lay(arm, thm);
    arm = lay(arm, bk);
    arm = lay(arm, hnd);
    arm = lay(arm, fng);
    float front = smoothstep(-1.5, 1.5, pS.y - rimY(pS.x) + 8.0);
    // pinholes in the traced cloth are backed with the cloth just above them
    vec4 back = paintLayer(L_SLEEVE, pS + vec2(0.0, -9.0), e);
    arm = lay(arm, vec4(back.rgb, back.a * front * (1.0 - sl.a) * smoothstep(5.0, 9.0, -layerDist(L_ARM, pS))));
    arm = lay(arm, vec4(sl.rgb, sl.a * front));

    // silhouette distance of the posed arm (each part answers for its own territory)
    float dS = max(layerDist(L_ARM, pS), 792.0 - pS.y);
    float dH = max(max(layerDist(L_ARM, pH), pH.y - 925.0), mix(-1e3, 48.0 - sdSegment(pH, vec2(1118.0, 360.0), vec2(1122.0, 590.0)), smoothstep(0.0, 0.03, th)));
    dH = max(dH, min(pH.y - 795.0, max(823.0 - pH.x, pH.x - 1032.0)));
    float dT = max(layerDist(L_ARM, pT), max(1058.0 - pT.x, pT.y - 650.0));
    float dF = max(layerDist(L_ARM, pF), max(903.0 - pF.x, pF.y - 405.0));
    // the front finger's drawn place is no longer part of the hand's own outline above the knuckle; the back finger is
    dH = max(dH, -max(sdCap(pH, vec2(966.0, 380.0), vec2(947.0, 68.0), 46.0, 43.0), pH.y - 380.0));
    dH = min(dH, dB);
    float d = min(min(dS, dH), min(dT, dF));

    // light behind the hand: bloom that grows, rim on the silhouette
    float out_ = abs(d);
    float core = exp(-rl / mix(170.0, 900.0, swell * swell));
    lin = mix(lin, vec3(1.6), clamp(core * (0.15 + 1.4 * swell), 0.0, 1.0));
    lin += cyan * exp(-out_ / (5.0 + 14.0 * swell)) * (0.25 + 0.5 * swell + 0.6 * pulse);
    lin += vec3(0.22) * exp(-f / 0.6);
    float white = pow(clamp((f - 9.0) / 7.5, 0.0, 1.0), 3.0);
    lin = mix(lin, vec3(1.0), 0.75 * white) + vec3(2.5) * pow(white, 3.0);

    // the arm: solid and backlit from the first frame, gaining colour as it arrives
    float din = max(-d, 0.0);
    vec3 hl = arm.rgb * mix(vec3(1.0), vec3(0.20, 0.25, 0.42), exp(-f / 1.3));
    // on the beat the rim light is one thin continuous line on the silhouette
    hl = mix(hl, mix(cyan, vec3(1.3), 0.5), pulse * (1.0 - smoothstep(2.0, 4.5, din)));
    // then the light EATS it: a hard front that works inward from the rim, its edge redrawn every other frame;
    // what is left goes darker against the glare. The palm's core goes last.
    float bx = clamp((f - 9.6) / 6.2, 0.0, 1.0);
    float bk2 = floor(f / 1.6);
    float boil = 7.0 * sin(pH.x * 0.045 + bk2 * 2.1) * sin(pH.y * 0.038 - bk2 * 1.3) + 4.0 * sin((pH.x + pH.y) * 0.11 + bk2 * 3.7);
    float depth = 62.0 * pow(bx, 1.5) + boil * smoothstep(0.0, 0.25, bx) - 12.0 * (1.0 - smoothstep(0.0, 0.08, bx));
    float el = length((pH - vec2(930.0, 610.0)) * vec2(1.0, 0.62)) + 2.0 * boil;
    float coreR = 540.0 * (1.0 - clamp((f - 13.2) / 2.7, 0.0, 1.0));
    float burnt = max(fillAA(din - depth, e), fillAA(coreR - el, e));
    float edge = max(fillAA(din - depth - 5.0, e), fillAA(coreR - 8.0 - el, e));
    hl *= 1.0 - 0.5 * bx;
    hl = mix(hl, cyan * 1.1, edge);
    hl = mix(hl, mix(lin, vec3(1.5), 0.85), burnt);
    lin = over(lin, vec4(hl, arm.a));
    lin = mix(lin, vec3(1.3), ramp(f, 16.1, 16.7));
    return lin;
}
