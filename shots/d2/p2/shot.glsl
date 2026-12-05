// d2 p2  HAIRPIN, RIGGED (see ../RIG.md). f0: the nails inside the curse go off: every spike drives out on its own
// delay, the body is thrown open (arms flung, head snapped back) and shudders. f9: closer, second surge. From f11 it
// sags and sheds. Nobara swings the hammer up onto her shoulder and turns away (f0-8); f18: close on her, the
// closed smirk breaks into the grin, eyes flick from the curse to us, she laughs through her shoulders and taps the
// hammer on her shoulder on f27.
#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.24

const vec2 CC = vec2(1290.0, 560.0);
const vec2 SL = vec2(905.0, 465.0), EL = vec2(775.0, 640.0), WL = vec2(748.0, 800.0);
const vec2 SR = vec2(1565.0, 612.0), ER = vec2(1770.0, 695.0), WRR = vec2(1812.0, 845.0);
const vec2 CNECK = vec2(1290.0, 265.0), CWAIST = vec2(1290.0, 700.0);
const vec2 HIPS = vec2(350.0, 900.0), PSH = vec2(480.0, 358.0), NECKJ = vec2(390.0, 318.0);
const vec3 SKIN = vec3(0.945, 0.812, 0.733), LASH = vec3(0.13, 0.08, 0.06);
const vec3 NAVY = vec3(0.114, 0.108, 0.167);

vec2 clampC(vec2 c, float vh, float m) {
    vec2 h = 0.5 * vec2(vh * 16.0 / 9.0, vh) + m;
    return clamp(c, min(h, 0.5 * REF_SIZE), max(REF_SIZE - h, 0.5 * REF_SIZE));
}
vec2 jawT(vec2 p, vec2 c, vec2 r, float open, float tilt) {     // jaw() for a mouth drawn on a slope
    vec2 l = c + rot2(-tilt) * (p - c);
    l = jaw(l, c, r, open);
    return c + rot2(tilt) * (l - c);
}

// ---- Nobara's curves ----
float arrive(float f) { return 1.0 - ramp(f, 0.0, 8.5); }                     // she is still landing the pose: hips and weight settle all the way to the cut
float heh(float f) { return bump(f, 23.4, 2.6) + 0.8 * bump(f, 26.3, 2.3) + 0.62 * bump(f, 29.2, 2.6) + 0.36 * bump(f, 32.1, 2.4); }
float tapLift(float f) { return ramp(f, 23.0, 25.8) * (1.0 - smoothstep(26.2, 27.0, f)); }
float levA(float f) {                                                          // the hammer falls the last of the way onto her shoulder (lands f6.4), bounces, later taps
    float x = clamp(f / 6.4, 0.0, 1.0);
    float tb = max(f - 6.4, 0.0);
    return -0.30 * (1.0 - x * x) - 0.13 * exp(-tb / 2.2) * abs(sin(tb * 1.05)) - 0.10 * tapLift(f) + 0.045 * jiggle(f, 27.0, 3.0, 7.0) + 0.006 * sin(f * 0.5);
}
float bodA(float f) { return -0.075 * arrive(f) + 0.02 * jiggle(f, 6.4, 1.4, 5.0) + 0.010 * sin(f * 0.31) - 0.018 * ramp(f, 20.0, 24.0) + 0.016 * heh(f); }
float headA(float f) { return 0.13 * (1.0 - ramp(f, 1.5, 8.8)) - 0.12 * snap(f, 20.8, 5.5) + 0.05 * ramp(f, 27.0, 34.0) + 0.045 * heh(f) + 0.012 * sin(f * 0.43 + 0.7); }

// ---- the curse's curves ----
float g9f(float f) { return step(9.0, f) * exp(-max(f - 9.0, 0.0) / 2.2); }
float sagF(float f) { return ramp(f, 5.0, 18.0) + 0.4 * ramp(f, 18.0, 36.0); }
// lumps torn off it by the burst: thrown out from the centre, tumbling, falling, shrinking away
float chunkD(vec2 q, float tf, float seed) {
    float d = 1e3;
    if (tf <= 0.0) return d;
    for (int j = 0; j < 9; j++) {
        float fj = float(j) + seed;
        float a = fj * 2.399 + 0.7 * hash11(fj * 3.1);
        float v = 240.0 + 420.0 * hash11(fj * 7.7);
        float tj = max(tf - 1.5 * hash11(fj * 5.3), 0.0);
        vec2 pos = CC + vec2(cos(a), sin(a)) * (150.0 + v * (1.0 - exp(-tj / 5.0))) + vec2(0.0, 0.9 * tj * tj);
        float sz = (7.0 + 13.0 * hash11(fj * 9.1)) * (1.0 - smoothstep(9.0, 16.0, tj));
        vec2 l = rot2(tj * (0.5 + hash11(fj))) * (q - pos);
        if (tj > 0.0 && sz > 0.5) d = min(d, length(l * vec2(1.0, 1.5)) - sz);
    }
    return d;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float fb = f - 18.0;
    float grin = step(18.0, f);
    float g9 = g9f(f);
    float sag = sagF(f);
    vec3 blue = srgbToLinear(vec3(0.10, 0.55, 1.00));
    vec3 cyan = srgbToLinear(vec3(0.50, 0.90, 1.00));

    // ---- camera ----
    vec2 c; float vh; float roll = 0.0;
    if (f < 9.0) {
        vh = 1010.0 * (1.0 - 0.12 * exp(-f / 2.0));
        c = vec2(1005.0 - 2.5 * f, 540.0) + 24.0 * exp(-f / 3.5) * vec2(sin(f * 2.4), cos(f * 3.3));
        roll = 0.022 * exp(-f / 3.0) * sin(f * 2.9);
    } else if (f < 18.0) {
        float g = f - 9.0;
        vh = mix(690.0, 610.0, g / 9.0) * (1.0 - 0.09 * exp(-g / 2.0));
        c = vec2(1335.0 - 3.0 * g, 455.0 + 6.0 * g) + 12.0 * exp(-g / 3.0) * vec2(sin(f * 2.4), cos(f * 3.3));
        roll = 0.012 * exp(-g / 3.0) * sin(f * 2.1);
    } else {
        float u = ramp(f, 18.0, 36.0);
        vh = mix(650.0, 492.0, u) * (1.0 - 0.09 * exp(-fb / 2.2)) * (1.0 - 0.012 * step(27.0, f) * exp(-max(f - 27.0, 0.0) / 1.6));
        c = mix(vec2(520.0, 335.0), vec2(432.0, 262.0), u) + 6.0 * exp(-fb / 3.0) * vec2(sin(f * 2.4), cos(f * 3.3));
        c += 2.5 * vec2(fbm(vec2(f * 0.12, 1.0), 2), fbm(vec2(5.0, f * 0.14), 2));
        c.y += 3.0 * step(27.0, f) * exp(-max(f - 27.0, 0.0) / 1.4);
    }
    c = clampC(c, vh, 14.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);
    vec2 qc = clamp(q, vec2(0.5), REF_SIZE - 0.5);

    // ---- flat teal: burst lines from the curse, stripes sliding behind her ----
    vec3 lin = paintLayer(L_BG, qc, e).rgb;
    // the arms now swing well clear of where they were drawn: the filled background there carries their baked glow, so it is laid flat
    float dArm0 = min(layerDist(L_CARML, qc), layerDist(L_CARMR, qc));
    lin = mix(lin, srgbToLinear(vec3(0.004, 0.227, 0.259)), 1.0 - smoothstep(14.0, 44.0, dArm0));
    vec2 dc = q - CC;
    float rc = length(dc);
    float ac = atan(dc.y, dc.x + 1e-4);
    float ray = step(0.55, hash11(floor(ac * 46.0) + 3.0 + floor(f * 0.5) * 17.0));
    float frontR = 120.0 + 190.0 * f;
    lin += blue * 0.55 * ray * smoothstep(frontR - 260.0, frontR, rc) * exp(-f / 3.2);
    lin += blue * 0.20 * ray * smoothstep(300.0, 500.0, rc) * g9;
    float stripe = smoothstep(0.86, 1.0, sin((q.x + 0.8 * q.y) * 0.016 - f * 0.58));
    lin += srgbToLinear(vec3(0.03, 0.42, 0.50)) * 0.5 * stripe * (0.25 + 0.75 * grin);
    lin *= 1.0 + 0.25 * exp(-rc * rc / 500000.0) * (0.6 + 0.4 * sin(f * 1.3));

    // ---- spikes: each drives out from inside on its own delay, overshoots, and surges again on f9 ----
    float nA = 0.5 + 0.30 * sin(ac * 2.0 + 1.3) + 0.20 * sin(ac * 3.0 - 0.7);     // slow round the body, so a needle stays straight
    float tl = max(f - 2.4 * nA - 1.6 * (0.5 + 0.5 * sin(ac * 9.0 + 1.0)), 0.0);     // neighbours go off a frame or two apart
    float sS = 0.10 + 0.90 * (1.0 - exp(-tl / 0.45)) + 0.24 * exp(-tl / 2.0) * sin(min(tl * 1.5, 6.2832));      // shoots past its length, recoils
    float t9 = max(f - 9.0 - 1.4 * (0.5 + 0.5 * sin(ac * 7.0 + 4.0)), 0.0);
    sS += 0.13 * exp(-t9 / 1.8) * sin(min(t9 * 1.6, 6.2832)) + 0.010 * sin(f * 2.1 + ac * 2.0) + 0.02 * sin(f * 0.7 + ac * 5.0) - 0.06 * sag * nA;
    sS = sS < 1.0 ? sS : 1.0 + (sS - 1.0) * smoothstep(140.0, 420.0, rc);          // past full length only the tips reach further
    vec2 ps = CC + (q - CC) / sS;
    float dS = max(layerDist(L_SPIKES, ps), 0.0) * sS;
    float glow = 0.30 + 0.12 * sin(f * 0.9 + ac * 3.0) + 1.2 * exp(-f / 3.0) + 0.9 * g9;
    glow *= (0.60 + 0.80 * smoothstep(-0.15, 0.35, fbm(vec2(rc * 0.012 - f * 0.7, 3.0 * sin(ac) + 2.0 * cos(ac * 2.0)), 2))) * (1.0 - 0.55 * ramp(f, 11.0, 18.0));   // light runs out along the spikes, then dies down
    float kArm = smoothstep(0.0, 14.0, min(layerDist(L_CARML, ps), layerDist(L_CARMR, ps)));     // scraps of the spike layer traced under the claws stay hidden when the arms leave
    lin += blue * glow * (0.16 * exp(-dS / 16.0) + 0.5 * exp(-dS / 3.5)) * kArm;
    vec4 spk = paintLayer(L_SPIKES, ps, e / sS);
    spk.rgb += cyan * 0.5 * (exp(-f / 2.5) + g9) * smoothstep(0.05, 0.3, spk.b);
    spk.a *= kArm;
    lin = over(lin, spk);

    // ---- the curse's body: thrown open, shuddering, then sagging; its smoke outline never stops boiling ----
    float pop = 1.0 + 0.07 * exp(-f / 1.8) + 0.035 * g9;
    vec2 jerk = vec2(16.0 * exp(-f / 2.6) * sin(f * 1.5), -26.0 * exp(-f / 2.2) * (1.0 - exp(-f / 0.4))) + vec2(-10.0, -12.0) * jiggle(f, 9.0, 3.0, 7.0) + vec2(0.0, 14.0 * sag);
    vec2 pb = stretch(q - jerk, vec2(1290.0, 1080.0), vec2(1.0 + 0.04 * sag, 1.0 - 0.075 * sag), 1.0);
    pb = CC + (pb - CC) / pop;
    float arch = -0.10 * exp(-f / 3.0) * cos(f * 0.9) + 0.05 * jiggle(f, 9.0, 2.5, 5.0) + 0.09 * sag;
    pb = bend(pb, CWAIST, vec2(0.0, -1.0), arch, 260.0);
    vec2 pArm = pb;                                                        // the arms hang from the arched chest
    float headC = 0.26 * jiggle(f, 0.4, 2.2, 4.5) - 0.20 * exp(-f / 2.5) + 0.30 * sag + 0.10 * jiggle(f, 9.4, 2.6, 5.0);
    pb = bend(pb, CNECK, vec2(0.0, -1.0), headC, 90.0);
    float rip = 5.0 * exp(-f / 5.0) + 2.5 * g9 + 0.8;
    vec2 boil = vec2(fbm(q * 0.018 + vec2(0.0, f * 0.16), 2), fbm(q * 0.018 + vec2(7.0, f * 0.13), 2));
    vec2 pbb = pb + vec2(rip * sin(q.y * 0.045 + f * 2.3), 0.0) + (3.0 + 4.0 * sag) * boil;
    vec4 body = paintLayer(L_CBODY, pbb, e);
    float dB = layerDist(L_CBODY, pbb);

    // left arm: flung out and up, elbow whipping after it, claws splayed; right arm later and smaller
    float aL = 0.55 * exp(-f / 2.6) * (1.0 - exp(-f / 0.5)) + 0.08 * jiggle(f, 1.0, 3.3, 4.0) + 0.17 * jiggle(f, 9.0, 2.0, 5.0) - 0.30 * sag + 0.02 * sin(f * 0.9);
    float eL = 0.60 * exp(-max(f - 0.8, 0.0) / 2.4) * (1.0 - exp(-f / 0.8)) - 0.14 * jiggle(f, 2.0, 2.8, 4.0) + 0.16 * jiggle(f, 9.6, 2.2, 5.0) - 0.28 * sag;
    float wL = -0.50 * exp(-max(f - 1.4, 0.0) / 2.6) * (1.0 - exp(-f / 1.0)) + 0.12 * jiggle(f, 3.0, 3.4, 4.0) + 0.40 * sag + 0.05 * sin(f * 1.7);
    vec2 pL = turn(pArm, SL, aL, 1.0);
    pL = bend(pL, EL, vec2(-0.15, 1.0), eL, 70.0);
    pL = bend(pL, WL, vec2(0.0, 1.0), wL, 44.0);
    pL += 2.5 * boil;
    vec4 armL = paintLayer(L_CARML, pL, e);
    float dL = layerDist(L_CARML, pL);
    float aR = -0.42 * exp(-max(f - 0.9, 0.0) / 3.0) * (1.0 - exp(-f / 0.9)) - 0.07 * jiggle(f, 2.0, 2.7, 4.0) - 0.15 * jiggle(f, 9.5, 2.3, 5.0) + 0.26 * sag + 0.02 * sin(f * 0.74 + 2.0);
    float eR = -0.45 * exp(-max(f - 1.8, 0.0) / 2.8) * (1.0 - exp(-f / 1.2)) + 0.12 * jiggle(f, 3.0, 2.4, 4.0) - 0.12 * jiggle(f, 10.0, 2.5, 5.0) + 0.24 * sag;
    float wR = 0.34 * exp(-max(f - 2.4, 0.0) / 2.8) * (1.0 - exp(-f / 1.4)) - 0.10 * jiggle(f, 4.0, 3.1, 4.0) - 0.36 * sag + 0.05 * sin(f * 1.45 + 1.0);
    vec2 pR = turn(pArm, SR, aR, 1.0);
    pR = bend(pR, ER, vec2(0.25, 1.0), eR, 70.0);
    pR = bend(pR, WRR, vec2(0.0, 1.0), wR, 44.0);
    pR -= 2.5 * boil.yx;
    vec4 armR = paintLayer(L_CARMR, pR, e);
    float dR = layerDist(L_CARMR, pR);

    // black silhouette first; the blue seams inside it open a moment after the burst
    float seams = ramp(f, 0.6, 3.0);
    body.rgb = mix(vec3(0.004), body.rgb, seams);
    body.rgb = mix(body.rgb, vec3(0.004), 1.0 - smoothstep(0.0, 10.0, min(layerDist(L_CARML, pbb), layerDist(L_CARMR, pbb))));     // what the body carries under the arms is under-paint: keep it black, never a blue slab
    lin = over(lin, body);
    lin = over(lin, armL);
    lin = over(lin, armR);
    float dAll = min(dB, min(dL, dR));
    float rim = exp(-abs(dAll - 2.0) / 3.5) * (0.35 + 0.9 * exp(-f / 2.5) + 0.7 * g9 + 0.2 * sin(f * 1.1 + q.y * 0.03));
    lin += blue * rim * smoothstep(-1.0, 1.5, dAll);

    float dCh = min(chunkD(q, f, 0.0), chunkD(q, f - 9.0, 20.0)) + 4.0 * fbm(q * 0.06, 2);
    lin = mix(lin, vec3(0.004), fillAA(dCh, e));
    lin += blue * 0.35 * exp(-abs(dCh - 1.5) / 1.5) * step(0.0, dCh) * (exp(-f / 4.0) + g9);
    float curseA = max(max(body.a, max(armL.a, armR.a)), max(spk.a, fillAA(dCh, e)));

    // flecks coming off it as it sags
    vec2 gq = vec2(q.x + 14.0 * sin(q.y * 0.02 + f * 0.2), q.y + f * 7.0) / 46.0;
    vec2 gid = floor(gq);
    float gh = hash12(gid);
    vec2 gp = (fract(gq) - 0.5) * 46.0 - (hash22(gid + 9.0) - 0.5) * 26.0;
    float fleck = step(0.78, gh) * (1.0 - smoothstep(2.0 + 5.0 * gh, 3.5 + 5.0 * gh, length(gp)));
    float nearB = (1.0 - smoothstep(10.0, 58.0, dAll)) * smoothstep(-30.0, 0.0, dAll);
    lin = mix(lin, vec3(0.004), fleck * nearB * ramp(f, 8.0, 14.0));
    lin += blue * 0.5 * fleck * nearB * ramp(f, 8.0, 14.0) * step(0.93, gh);

    // ---- Nobara ----
    float ar = arrive(f);
    float hh = heh(f);
    vec2 pB = turn(q - vec2(-14.0, 6.0) * ar, HIPS, bodA(f), 1.0);                 // the weight comes over onto the hip
    pB = stretch(pB, vec2(350.0, 840.0), vec2(1.0, 1.0 + 0.020 * hh + 0.010 * sin(f * 0.33)), 1.0 - smoothstep(760.0, 840.0, pB.y));
    float skA = 0.12 * jiggle(f, 0.0, 1.6, 4.0) + 0.02 * sin(f * 0.4);
    vec2 pBd = sway(pB, vec2(330.0, 860.0), 260.0, skA, smoothstep(880.0, 960.0, pB.y) * (1.0 - smoothstep(330.0, 430.0, pB.x)));
    pBd = turn(pBd, vec2(455.0, 930.0), 0.09 * ar + 0.012 * hh, ellipseMask(pBd, vec2(665.0, 640.0), vec2(130.0, 230.0), 90.0));
    vec4 nbody = paintLayer(L_NBODY, pBd, e);
    // what the body layer carries beneath the head is neck, and beneath the handle at the collar is nothing
    nbody.rgb = mix(nbody.rgb, srgbToLinear(vec3(0.647, 0.475, 0.392)), paintLayer(L_HEAD, pBd, e).a);
    nbody.rgb = mix(nbody.rgb, srgbToLinear(NAVY), paintLayer(L_HAM, pBd, e).a * boxMask(pBd, vec2(300.0, 300.0), vec2(600.0, 440.0), 8.0));     // jacket, so lifting the hammer opens no hole

    // hammer + fist + forearm: a lever resting on her shoulder
    vec2 pHm = turn(pB, PSH, levA(f), 1.0);
    vec4 ham = paintLayer(L_HAM, pHm, e);
    ham.a *= 1.0 - boxMask(pB, vec2(338.0, 332.0), vec2(436.0, 432.0), 4.0) * nbody.a;     // the handle passes behind her collar

    // head: neck, late hair, then the face
    float hA = headA(f);
    vec2 pHd = bend(pB, NECKJ, vec2(-0.25, -1.0), hA, 36.0);
    float flut = fbm(vec2(f * 0.4, pHd.y * 0.02), 2);
    float h1 = 2.0 * (headA(f - 3.0) - hA) + 1.4 * (bodA(f - 3.0) - bodA(f)) + 0.03 * flut + 0.05 * jiggle(f, 21.5, 1.2, 3.5) + 0.04 * jiggle(f, 27.2, 1.5, 4.0);
    float h2 = 2.6 * (headA(f - 4.5) - hA) + 1.8 * (bodA(f - 4.5) - bodA(f)) + 0.04 * flut + 0.08 * jiggle(f, 21.9, 1.0, 3.0) + 0.06 * jiggle(f, 27.5, 1.3, 3.5);
    pHd = sway(pHd, vec2(300.0, 90.0), 250.0, h1, (1.0 - smoothstep(262.0, 312.0, pHd.x - 0.35 * (pHd.y - 200.0))) * smoothstep(150.0, 230.0, pHd.y));
    pHd = sway(pHd, vec2(490.0, 140.0), 170.0, h2, smoothstep(462.0, 492.0, pHd.x) * smoothstep(170.0, 230.0, pHd.y));
    pHd = slide(pHd, vec2(345.0, 205.0), vec2(125.0, 135.0), vec2(13.0, -3.0) * ar + vec2(-5.0, 3.0) * grin * snap(f, 20.8, 5.5));
    float gw = snap(f, 20.0, 5.0);                                          // the closed smirk spreads into the grin: wider, then open
    pHd = stretch(pHd, vec2(362.0, 246.0), vec2(mix(1.0, mix(0.78, 1.0, gw), grin), 1.0), ellipseMask(pHd, vec2(362.0, 246.0), vec2(62.0, 27.0), 20.0));
    float jo = min(mix(1.0, 0.15 + 0.85 * gw + 0.06 * hh, grin), 1.02) * (1.0 - 0.3 * ar);
    pHd = jawT(pHd, vec2(362.0, 246.0), vec2(44.0, 15.0), jo, -0.42);
    float toUs = ramp(f, 20.9, 22.0);
    vec2 look = mix(vec2(2.6, -0.6) * ar, mix(vec2(3.0, -0.8), vec2(-1.6, 1.0), toUs), grin);
    pHd = slide(pHd, vec2(299.0, 195.0), vec2(15.0, 12.0), look);
    pHd = slide(pHd, vec2(385.0, 151.0), vec2(16.0, 11.0), look);
    vec2 pHe = pHd;
    float lid = 1.0 - grin * (bump(f, 20.4, 3.0) + 0.10 * hh);          // a wink: only the far eye shuts (the near one sits under the fringe)
    pHe = lidSrc(pHe, vec2(384.0, 151.0), vec2(24.0, 13.0), -0.40, lid, 1.75);
    vec4 head = paintLayer(L_HEAD, pHe, e);
    head.rgb = mix(head.rgb, srgbToLinear(LASH), lashLine(pHd, vec2(384.0, 151.0), vec2(24.0, 13.0), -0.40, lid, e));

    nbody.a *= 1.0 - paintLayer(L_HEAD, pBd, e).a * (1.0 - head.a);           // under-paint never shows beside the moved head
    vec3 fig = lin;
    fig = over(fig, nbody);
    fig = over(fig, ham);
    fig = over(fig, head);
    float figA = max(nbody.a, max(ham.a, head.a));
    fig += blue * (0.55 * exp(-f / 2.5) + 0.22 * g9) * 0.18 * figA;
    lin = fig;

    // glint on the hammer head when it lands back on her shoulder
    vec2 hhp = PSH + rot2(levA(f)) * (vec2(612.0, 322.0) - PSH);
    vec2 dg = q - hhp;
    float gl = step(27.0, f) * exp(-max(f - 27.0, 0.0) / 2.2) + 0.8 * exp(-pow((f - 6.0) / 1.6, 2.0));
    dg = rot2(0.35 + 0.08 * f) * dg;
    float sz = 10.0 + 62.0 * gl;
    lin += vec3(1.0) * 1.5 * gl * (exp(-abs(dg.x) / 2.5 - abs(dg.y) / sz) + exp(-abs(dg.y) / 2.5 - abs(dg.x) / sz) + exp(-dot(dg, dg) / 160.0));

    // the burst is one hard impact frame (white field, black curse, she keeps her colours); the cuts are clean
    lin = mix(lin, vec3(0.90, 0.97, 1.0), 0.94 * (1.0 - step(0.4, f)) * (1.0 - figA) * (1.0 - curseA));
    lin += blue * 0.10 * step(9.0, f) * exp(-max(f - 9.0, 0.0) / 0.8) * (1.0 - figA);
    return lin;
}
