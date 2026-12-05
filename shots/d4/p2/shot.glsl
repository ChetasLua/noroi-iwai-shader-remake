// d4 p2 (shot f36-53)  The hush. Extreme close: the cocked fist trembles, then the punch leaves in slow motion,
// hips first, chest, shoulder, fist at the lens; his face behind it in the dark. The light is drawn into the fist.
// Same parts and rig as p1 (../RIG.md); the pose starts where p1's coil ends.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.45

const vec2 VP = vec2(975.0, 845.0);
const vec2 ANK = vec2(862.0, 832.0);
const vec2 HIPF = vec2(880.0, 430.0);
const vec2 HIPB = vec2(1030.0, 462.0);
const vec2 HIPC = vec2(930.0, 450.0);
const vec2 WAIST = vec2(965.0, 410.0);
const vec2 NECK = vec2(1040.0, 312.0);
const vec2 SH_L = vec2(822.0, 175.0);
const vec2 EL_L = vec2(712.0, 245.0);
const vec2 WR_L = vec2(672.0, 338.0);
const vec2 FIST_L = vec2(680.0, 400.0);
const vec2 SH_R = vec2(1215.0, 215.0);
const vec2 EL_R = vec2(1365.0, 285.0);
const vec2 WR_R = vec2(1300.0, 385.0);
const vec2 EYE_L = vec2(1004.0, 208.0);
const vec2 EYE_R = vec2(1090.0, 214.0);
const vec2 MOUTH = vec2(1037.0, 278.0);
const vec3 CYAN = vec3(0.10, 0.78, 1.00);

// the launch, read late by each link of the chain: hips -> chest -> shoulder -> fist
float go(float f) { float x = clamp((f - 7.5) / 10.0, 0.0, 1.0); return x * x * (0.35 + 0.65 * x); }   // leaves slowly, arrives fast
float ant(float f) { return bump(f, 0.0, 7.5); }                                            // one more pull back before it goes

vec2 pelvis(float f) { return vec2(20.0, 46.0) + vec2(-34.0, 10.0) * go(f + 2.0) + vec2(4.0, 6.0) * ant(f); }
float bodyK(float f) { return 1.16 + 0.06 * go(f); }
float bodyRoll(float f) { return 0.22 + 0.04 * ant(f) - 0.38 * go(f + 0.5); }
vec2 torsoInv(vec2 p, float f) { p -= pelvis(f); p = HIPC + (p - HIPC) / bodyK(f); return turn(p, WAIST, bodyRoll(f), 1.0); }
vec2 torsoFwd(vec2 p, float f) { p = WAIST + rot2(bodyRoll(f)) * (p - WAIST); p = HIPC + (p - HIPC) * bodyK(f); return p + pelvis(f); }

float armK(float f) { return 0.70 - 0.05 * ant(f) + 1.95 * go(f - 1.2); }                   // the fist comes at the lens
float aShL(float f) { return 0.62 + 0.08 * ant(f) - 0.92 * go(f - 1.0); }
float aElL(float f) { return 0.85 + 0.04 * ant(f) - 0.87 * go(f - 1.5); }
float aWrL(float f) { return 0.30 - 0.50 * go(f - 2.0); }
vec2 shiftL(float f) { return vec2(58.0, -18.0) + vec2(6.0, 3.0) * ant(f) + vec2(-92.0, 16.0) * go(f - 0.5); }
vec2 armLInv(vec2 p, float f, float trem) {
    p = torsoInv(p, f - 0.5) - shiftL(f);
    p = SH_L + (p - SH_L) / armK(f);
    p = turn(p, SH_L, aShL(f) + trem, 1.0);
    p = bend(p, EL_L, WR_L - EL_L, aElL(f), 46.0);
    p = bend(p, WR_L, vec2(0.1, 1.0), aWrL(f), 22.0);
    return p;
}
vec2 armLFwd(vec2 p, float f) {                       // a point of the hand, from the art to where the pose puts it
    p = WR_L + rot2(aWrL(f)) * (p - WR_L);
    p = EL_L + rot2(aElL(f)) * (p - EL_L);
    p = SH_L + rot2(aShL(f)) * (p - SH_L) * armK(f);
    return torsoFwd(p + shiftL(f), f - 0.5);
}
vec2 fistLFwd(float f) { return armLFwd(FIST_L, f); }
float fRB(vec2 p, vec2 b, float r) { vec2 d = abs(p) - b + r; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r; }
float fSeg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; return length(pa - ba * clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0)); }
vec2 armRInv(vec2 p, float f) {
    p = torsoInv(p, f - 0.8) - vec2(-45.0, 14.0) - vec2(62.0, -14.0) * go(f);
    p = SH_R + (p - SH_R) / (1.36 - 0.50 * go(f - 0.5));                                      // the lead hand is ripped back to the hip
    p = turn(p, SH_R, 0.20 - 0.34 * go(f - 0.5), 1.0);
    p = bend(p, EL_R, WR_R - EL_R, 0.38 + 0.30 * go(f - 1.0), 50.0);
    return p;
}
vec2 headInv(vec2 p, float f) {
    p = torsoInv(p, f - 1.6);
    p.y -= 24.0 + 5.0 * ant(f) - 26.0 * go(f - 1.0);
    p = NECK + (p - NECK) / (1.0 + 0.09 * go(f - 1.0));
    p = turn(p, NECK, -0.8 * bodyRoll(f - 1.6) + 0.03 * go(f), 1.0);
    return p;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float k = f / 18.0;
    float hush = ramp(f, 6.0, 14.0);                       // the light is drawn in
    float pulse = 0.85 + 0.15 * sin(f * 6.2832 / 4.5);
    float flick = 0.8 + 0.4 * hash11(floor(f / 1.6) + 5.0);
    float trem = (0.012 * sin(f * 5.3) + 0.007 * sin(f * 8.1)) * (1.0 - 0.7 * go(f));

    // ---- camera: close on fist and face, sinking toward the fist as it comes ----
    vec2 fistNow = fistLFwd(f);
    vec2 fist0 = fistLFwd(0.0);
    vec2 c = fist0 + vec2(170.0, 125.0) + 0.72 * (fistNow - fist0) + vec2(-20.0, 10.0) * k;
    float vh = mix(470.0, 450.0, k) + 40.0 * go(f);
    c += 1.5 * vec2(sin(f * 1.3), cos(f * 1.7));
    float e;
    vec2 q = camera(fragCoord, c, vh, -0.20 + 0.12 * k - 0.04 * go(f), e);
    vec2 pf = q;                                            // figure scale is 1: he is planted

    // ---- world: nearly gone, a breath of the street left ----
    vec3 bg = paintLayer(L_BG, VP + (q - VP) / (1.0 + 0.02 * k), e).rgb;
    vec3 lin = vec3(luminance(bg)) * vec3(0.55, 0.62, 0.80) * 0.10 * (1.0 - 0.8 * hush);
    lin += lin * CYAN * 3.0 * flick * exp(-length(q - fistNow) / 300.0) * (1.0 - hush);

    float reach = mix(1.0, 0.50, hush) + 0.6 * go(f);                     // how far the fist's light carries
    #define DARK(col) (vec3(luminance(col)) * vec3(0.50, 0.60, 0.85) * 0.17 * (1.0 - 0.45 * hush))
    #define LITP(col, pp) mix(DARK(col), (col) * (0.55 + 0.25 * pulse) * (1.0 + vec3(0.0, 0.5, 0.9) * flick), exp(-length((pp) - fistNow) / (210.0 * reach + 10.0)))

    // back leg, lead arm
    {
        vec2 p = torsoInv(pf, f - 0.4);
        p = HIPB + (p - HIPB) / vec2(1.12, 1.14 + 0.22 * go(f));
        p = turn(p, HIPB, -0.06 - 0.12 * go(f), 1.0);
        vec4 c4 = paintLayer(L_LEGB, p, e);
        lin = over(lin, vec4(LITP(c4.rgb, pf) * 0.85, c4.a));
    }
    {
        vec4 c4 = paintLayer(L_ARMR, armRInv(pf, f), e);
        lin = over(lin, vec4(LITP(c4.rgb, pf), c4.a));
    }
    // torso: the hood and hem are left behind by the turn
    {
        vec2 p = torsoInv(pf, f);
        float hoodM = max(ellipseMask(p, vec2(925.0, 190.0), vec2(75.0, 120.0), 40.0), ellipseMask(p, vec2(1140.0, 215.0), vec2(55.0, 95.0), 30.0));
        p = sway(p, vec2(1040.0, 330.0), 240.0, 0.9 * (bodyRoll(f) - bodyRoll(f - 3.5)) + 0.012 * sin(f * 0.6), hoodM);
        float hemM = smoothstep(340.0, 430.0, p.y);
        p = sway(p, vec2(960.0, 330.0), 150.0, 0.6 * (bodyRoll(f) - bodyRoll(f - 3.0)) + 0.008 * sin(f * 0.7), hemM);
        p = stretch(p, vec2(1010.0, 400.0), vec2(1.0 + 0.015 * sin(f * 0.7), 1.0), 1.0 - hemM);
        vec4 c4 = paintLayer(L_TORSO, p, e);
        lin = over(lin, vec4(LITP(c4.rgb, pf), c4.a));
    }
    // planted leg: ankle fixed, the knee drives forward with the hips
    {
        vec2 p = pf;
        if (p.y < ANK.y) {
            vec2 Dh = pelvis(f) + vec2(0.0, 4.0);
            float ky = 1.0 - Dh.y / 402.0;
            float tt = clamp((ANK.y - p.y) / (402.0 * ky), 0.0, 1.4);
            p = vec2(p.x - Dh.x * tt, ANK.y + (p.y - ANK.y) / ky);
            p.x = 860.0 + (p.x - 860.0) / (1.0 + 0.9 * (1.0 / ky - 1.0) * sin(3.1416 * clamp(tt, 0.0, 1.0)));
        }
        vec4 c4 = paintLayer(L_LEGF, p, e);
        lin = over(lin, vec4(LITP(c4.rgb, pf), c4.a));
    }
    // head: jaw opens into the shout, eyes on the target, hair streams back as he goes
    {
        vec2 p = headInv(pf, f);
        float hairM = 1.0 - smoothstep(150.0, 185.0, p.y);
        p = sway(p, vec2(1040.0, 190.0), 150.0, 0.014 * sin(f * 0.6 + 1.0) + 0.9 * (bodyRoll(f - 1.6) - bodyRoll(f - 5.0)), hairM);
        p = stretch(p, vec2(1040.0, 175.0), vec2(1.0, 1.03 + 0.05 * go(f - 2.0)), hairM);
        p = jaw(p, MOUTH, vec2(32.0, 14.0), 1.45 - 0.35 * ant(f) + 0.15 * ramp(f, 7.0, 10.0));
        p = slide(p, EYE_L, vec2(15.0, 10.0), vec2(-3.0, 2.5) + vec2(-1.0, 1.0) * go(f));
        p = slide(p, EYE_R, vec2(14.0, 10.0), vec2(-3.0, 2.5) + vec2(-1.0, 1.0) * go(f));
        float eo = 0.70 - 0.15 * bump(f, 1.0, 7.0) - 0.6 * bump(f, 6.2, 2.4) + 0.30 * ramp(f, 8.5, 11.0);                       // narrows, one fast blink, then wide
        p = blink(p, EYE_L, vec2(22.0, 12.0), eo);
        p = blink(p, EYE_R, vec2(22.0, 12.0), eo);
        vec4 c4 = paintLayer(L_HEAD, p, e);
        vec3 col = LITP(c4.rgb, pf);
        // the fist burns in his eyes: a cyan catch-light that tightens with the hush
        vec2 pe = headInv(pf, f);
        float glint = exp(-dot(pe - EYE_L - vec2(-4.0, -2.0), pe - EYE_L - vec2(-4.0, -2.0)) / 5.0) + exp(-dot(pe - EYE_R - vec2(-4.0, -2.0), pe - EYE_R - vec2(-4.0, -2.0)) / 5.0);
        col += (CYAN + 0.3) * 0.8 * glint * pulse;
        col += c4.rgb * CYAN * 0.9 * flick * (1.0 - 0.6 * hush) * smoothstep(1010.0, 930.0 - 1.0, 1940.0 - pe.x) * 0.0;
        lin = over(lin, vec4(col, c4.a));
    }

    // ---- the punching arm, over everything ----
    vec2 pL = armLInv(pf, f, trem);
    float ea = e / armK(f);
    {
        float sq = 0.95 - 0.02 * sin(f * 4.0) * (1.0 - go(f)) + 0.10 * go(f);
        vec2 p = stretch(pL, FIST_L, vec2(sq, 1.0 / sq), ellipseMask(pL, FIST_L, vec2(62.0, 66.0), 20.0));
        vec4 c4 = paintLayer(L_ARML, p, ea);
        c4.a *= 1.0 - smoothstep(0.0, 5.0, dot(pL - vec2(672.0, 352.0), normalize(vec2(-6.0, 60.0))));     // the art's side-view hand ends at the cuff
        float fd = length(pL - FIST_L - vec2(-4.0, 6.0));
        float keep = 1.0 - smoothstep(90.0 * reach + 10.0, 260.0 * reach + 30.0, fd);
        vec3 col = mix(DARK(c4.rgb) + c4.rgb * CYAN * 0.9 * pulse * exp(-fd / (190.0 * reach + 8.0)), c4.rgb * (0.62 + 0.06 * pulse + 0.25 * go(f)) + c4.rgb * CYAN * 0.15 * exp(-fd / 70.0), keep);
        lin = over(lin, vec4(col, c4.a));
    }

    // ---- the fist, drawn from the front: knuckle ridge on top, four finger faces, thumb folded across below ----
    {
        vec2 fw = armLFwd(vec2(672.0, 350.0), f);
        vec2 ax = normalize(armLFwd(vec2(668.0, 392.0), f) - fw + 1e-4);
        ax = normalize(mix(ax, vec2(0.2, 1.0), 0.35 + 0.65 * go(f)));                     // the knuckles square up to the lens as it comes
        float S = 0.66 * armK(f) * bodyK(f - 0.5) * (1.0 + 0.55 * go(f - 0.5));              // the knuckles grow faster than the wrist
        vec2 fc = fw + ax * 34.0 * S;
        vec2 vel = fc - (armLFwd(vec2(672.0, 350.0), f - 1.0) + ax * 34.0 * S / max(armK(f), 0.1) * armK(f - 1.0));
        float sm = 0.45 * bump(f, 14.2, 2.6);                                                // two smear frames at the release
        vec2 vd = normalize(vel + 1e-4);
        vec2 d0 = q - fc;
        float al = dot(d0, vd);
        d0 -= vd * min(al, 0.0) * (1.0 - 1.0 / (1.0 + 1.4 * sm));                             // smear: the trailing side is dragged out behind
        vec2 u = vec2(dot(d0, vec2(ax.y, -ax.x)), dot(d0, ax)) / S;
        float eu = e / S;
        float body = fRB(u - vec2(0.0, 6.0), vec2(57.0, 44.0), 20.0);
        for (int i = 0; i < 4; i++) {
            float fi = float(i);
            body = min(body, length(u - vec2(-41.0 + 27.5 * fi, -30.0 - 9.0 * sin(3.1416 * (fi + 0.6) / 4.2))) - (17.5 - 1.2 * fi));
        }
        float dT = fSeg(u, vec2(-56.0, 30.0), vec2(16.0, 36.0)) - 15.5 + 3.0 * clamp((u.x + 56.0) / 72.0, 0.0, 1.0);
        float dAll = min(body, dT);
        vec3 skin = vec3(0.953, 0.769, 0.659), shade = vec3(0.80, 0.585, 0.52), deep = vec3(0.62, 0.42, 0.40);
        vec3 fcol = skin;
        fcol = mix(fcol, shade, fillAA(-(u.y - 15.0 + 0.05 * u.x), eu) * step(0.0, dT));       // the curled fingers under the fold are in shadow
        fcol = mix(fcol, shade, fillAA(-(u.x - 40.0 - 0.25 * u.y), eu) * step(0.0, dT));       // the side away from the light
        fcol = mix(fcol, deep, fillAA(-(u.y - 40.0 + 0.1 * u.x), eu) * step(0.0, dT));
        fcol = mix(fcol, shade, fillAA(-(u.y - 40.0), eu) * step(dT, 0.0));                    // under the thumb
        float ln = 1e4;
        for (int i = 0; i < 3; i++) {
            float gx = -27.0 + 27.5 * float(i);
            ln = min(ln, fSeg(u, vec2(gx, -40.0), vec2(gx * 0.93 + 1.0, 14.0)) - 0.5 * smoothstep(-44.0, -10.0, u.y));   // between the fingers: thin at the knuckle, fuller below
        }
        ln = min(ln, fSeg(u, vec2(-52.0, 14.0), vec2(54.0, 17.0)) - 0.3);                      // the fold of the fingers
        ln = max(ln, -dT);                                                                     // hidden behind the thumb
        ln = min(ln, abs(dT) + 0.2 + 40.0 * step(0.0, -body - 0.0) * 0.0);
        ln = min(ln, fSeg(u, vec2(4.0, 27.0), vec2(9.0, 44.0)) + 0.3 + 100.0 * step(0.0, dT));  // thumb joint
        for (int i = 0; i < 4; i++) {
            float fi = float(i);
            vec2 kc = vec2(-41.0 + 27.5 * fi, -19.0 - 7.0 * sin(3.1416 * (fi + 0.6) / 4.2));
            fcol = mix(fcol, shade, fillAA(fSeg(u, kc - vec2(6.0, 0.0), kc + vec2(6.0, 1.0)) - 1.0, eu) * step(0.0, dT));   // knuckle creases
        }
        fcol = mix(fcol, vec3(0.05, 0.04, 0.06), fillAA(ln - 1.2, eu));
        vec4 fs = celShape(dAll, fcol, vec3(0.05, 0.04, 0.06), 2.8, eu);
        float fdl = length(u) * S;
        vec3 fl = fs.rgb * (0.66 + 0.06 * pulse + 0.25 * go(f)) * (1.0 + vec3(0.0, 0.10, 0.22) * pulse);
        lin = over(lin, vec4(fl, fs.a));
    }

    // ---- the energy: crawling on twos, breathing, then pulled into the fist ----
    float crawl = floor(f / 1.6);
    float auraAmt = 1.0;
    float pull = mix(1.0, 0.46, hush) * (1.0 + 0.10 * sin(f * 1.4));
    vec2 pA = pL + 5.0 * vec2(valueNoise(vec3(pL * 0.02, crawl)) - 0.5, valueNoise(vec3(pL * 0.02 + 9.0, crawl)) - 0.5);
    pA = FIST_L + rot2(0.12 * sin(crawl * 2.4) - 1.2 * hush) * (pA - FIST_L) / (pull * (1.0 + 0.08 * sin(crawl * 1.7)));
    vec4 au = paintLayer(L_AURA, pA, ea / pull);
    float offHead = 1.0 - ellipseMask(headInv(pf, f), vec2(1040.0, 190.0), vec2(150.0, 170.0), 50.0);
    au.a *= (1.0 - smoothstep(760.0, 836.0, pA.x)) * offHead * (1.0 - 0.75 * ellipseMask(pA, vec2(668.0, 392.0), vec2(40.0, 52.0), 30.0));       // the hand keeps its drawing under the glow
    float outA = max(layerDist(L_AURA, pA), 0.0) + 100.0 * (1.0 - offHead);
    float rF = length(q - fistNow);
    lin += CYAN * 0.22 * pulse * exp(-rF * rF / (2.0 * 160.0 * 160.0 * reach * reach + 400.0));
    lin += CYAN * 0.55 * exp(-outA / 4.0) * (1.0 - smoothstep(20.0, 40.0, outA)) * auraAmt;
    lin = over(lin, vec4(au.rgb * (0.9 + 0.3 * flick), au.a * auraAmt));

    // motes falling into the fist
    vec2 qf = q - fistNow;
    float sa = atan(qf.y, qf.x + 1e-4);
    float sid = floor(sa * 7.0 / 6.2832 * 6.2832);
    float sr = fract(hash11(sid + 40.0) - f / 16.0);
    vec2 mp = fistNow + vec2(cos((sid + 0.5) / 7.0 * 6.2832 / 6.2832), sin((sid + 0.5) / 7.0 * 6.2832 / 6.2832)) * (26.0 + 230.0 * sr);
    float mote = exp(-dot(q - mp, q - mp) / (3.0 + 6.0 * sr));
    lin += CYAN * 1.8 * mote * (1.0 - sr) * step(0.3, hash11(sid + 5.0)) * (1.0 - 0.6 * hush);

    // the core: a white-blue point on the knuckles that tightens as everything else dies
    float fdc = length(pL - FIST_L - vec2(-4.0, 6.0)) * armK(f);
    float coreR = mix(70.0, 26.0, hush) * (1.0 + 1.2 * go(f));
    float core = exp(-fdc * fdc / (coreR * coreR)) * pulse;
    lin *= 1.0 + 0.9 * hush * hush * core;
    lin += (CYAN * 0.8 + vec3(0.35)) * 0.30 * hush * hush * core;

    // black-red sparks cross the core: the Black Flash is coming
    for (int i = 0; i < 3; i++) {
        float sd0 = floor(f / 1.6) * 3.0 + float(i) * 7.0;
        if (hash11(sd0 + 1.0) < 0.45) continue;
        float a0 = 6.2832 * hash11(sd0);
        float sc = armK(f) * (0.8 + 0.6 * hash11(sd0 + 4.0));
        vec2 qa = q + 26.0 * sc * (vec2(valueNoise(q * 0.05 + sd0), valueNoise(q * 0.05 + sd0 + 7.0)) - 0.5);
        float ds = fSeg(qa, fistNow + vec2(cos(a0), sin(a0)) * 12.0 * sc, fistNow + vec2(cos(a0 + 0.5), sin(a0 + 0.5)) * 105.0 * sc);
        float on = ramp(f, 8.5, 10.5);
        lin = mix(lin, vec3(0.86, 0.02, 0.02), fillAA(ds - 3.6 * sc, e * 1.5) * on);
        lin = mix(lin, vec3(0.0), fillAA(ds - 1.8 * sc, e * 1.5) * on);
    }
    // the white-out of the hit is born from the core
    { float wb = ramp(f, 16.0, 18.4); float rr = rF / (30.0 + 1700.0 * wb * wb);
      lin = mix(lin, vec3(1.0), (1.0 - smoothstep(0.35, 1.0, rr)) * min(wb * 4.0, 1.0)); }

    // speed lines dragged out of the fist as it comes
    { vec2 r2 = q - fistNow; float a2 = atan(r2.y, r2.x + 1e-4); float cA = floor(a2 * 22.0);
      float st = step(0.80, hash12(vec2(cA, floor(f / 1.6)))) * smoothstep(150.0, 260.0, length(r2) / max(armK(f), 0.5) * 2.0) * (1.0 - smoothstep(0.04, 0.16, abs(fract(a2 * 22.0) - 0.5)));
      lin = mix(lin, vec3(0.55, 0.92, 1.0), 0.55 * st * smoothstep(0.25, 0.8, go(f))); }
    return lin;
}
