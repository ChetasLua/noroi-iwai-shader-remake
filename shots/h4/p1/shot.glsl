// h4 p1  Two fists, the wind-up. Yuji left, Sukuna right, the ruined city between them. See ../RIG.md.
// Each figure is three parts (head, body, arm) posed on its own clock:
//   Yuji   f0-8 glares, breathes hard through his teeth, dips in (anticipation); f8-20 winds back from the hips
//          (chest, shoulder, arm, head and hair each later); f24+ he strains and shakes; f32.2 he launches.
//   Sukuna f2-12 chuckles (jaw, head tipping back, shoulders); f13-27 lazily draws his fist back, rolling it, chin
//          sinking, eyes dropping to Yuji's fist and back; f24+ his cloth and hair lift in his own aura; f33 he goes.

#define SHOT_GRAIN 0.012
#define SHOT_VIGNETTE 0.22

// ---- skeletons (reference pixels, measured on key.png) ----
const vec2 Y_HIP = vec2(120.0, 1080.0);
const vec2 Y_NECK = vec2(436.0, 476.0);
const vec2 Y_CROWN = vec2(472.0, 345.0);
const vec2 Y_ELBOW = vec2(-150.0, 392.0);
const vec2 Y_WRIST = vec2(62.0, 268.0);
const vec2 Y_FIST = vec2(150.0, 265.0);
const vec2 Y_MOUTH = vec2(572.0, 476.0);
const vec2 Y_EYE = vec2(578.0, 374.0);

const vec2 S_HIP = vec2(1800.0, 1080.0);
const vec2 S_NECK = vec2(1516.0, 482.0);
const vec2 S_CROWN = vec2(1440.0, 318.0);
const vec2 S_ELBOW = vec2(1895.0, 545.0);
const vec2 S_FIST = vec2(1768.0, 265.0);
const vec2 S_MOUTH = vec2(1318.0, 482.0);
const vec2 S_EYE = vec2(1322.0, 383.0);

// Sky colour of the key art by height (sRGB, 50 px steps): the open sky is painted from this.
const vec3 SKY[20] = vec3[20](vec3(127.,153.,202.),vec3(129.,155.,204.),vec3(132.,157.,204.),vec3(136.,160.,207.),vec3(138.,162.,208.),
    vec3(139.,163.,209.),vec3(141.,164.,209.),vec3(143.,165.,210.),vec3(146.,168.,211.),vec3(149.,170.,213.),vec3(152.,172.,214.),
    vec3(158.,176.,215.),vec3(165.,179.,217.),vec3(172.,183.,218.),vec3(182.,188.,218.),vec3(194.,193.,215.),vec3(212.,198.,210.),
    vec3(234.,203.,201.),vec3(246.,210.,196.),vec3(248.,212.,198.));
vec3 skyAt(float y) {
    float x = clamp(y / 50.0, 0.0, 18.999);
    int i = int(floor(x));
    return srgbToLinear(mix(SKY[i], SKY[i + 1], fract(x)) / 255.0);
}

float sdRBox(vec2 p, vec2 c, vec2 b, float r) { vec2 d = abs(p - c) - b; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r; }
float buildAt(float f) { return ramp(f, 22.0, 32.0); }
float gF = 0.0;   // the raw frame: the strain tremor runs on 1s while the drawings hold on 2s

// ================= Yuji: tense, early, tight; everything from the hips =================
// coil: a dip toward Sukuna (f2-7), a fast wind-up (f6-15) that overshoots and locks, held and shaking to f31.5
float wY(float f) { return ramp(f, 6.0, 15.0) - 0.30 * bump(f, 1.5, 6.0) + 0.10 * jiggle(f, 15.0, 1.6, 5.0); }
float lY(float f) { float x = clamp((f - 31.6) / 4.4, 0.0, 1.0); return x * x * (1.6 - 0.6 * x); }
float dxY(float f) { return -46.0 * wY(f); }
float brY(float f) { float b = buildAt(f); return sin(6.2832 * f / 15.0 + 0.6 + 0.4 * sin(f * 0.23)) * (1.0 - 0.8 * b) + 0.9 * b; }
vec2 tremY(float f, float s) {
    float b = ramp(f, 15.0, 31.0); float a = (0.6 + 2.2 * b * b) * (1.0 - 0.7 * lY(f)) * smoothstep(11.0, 15.0, f);
    float g = gF;
    return a * vec2(sin(g * 11.7 + s) + 0.5 * sin(g * 17.9 + 2.0 * s), cos(g * 13.3 + 1.3 * s) + 0.5 * sin(g * 19.1 + s));
}
vec2 yBody(vec2 q, float f) {
    float w = wY(f), l = lY(f);
    vec2 p = q;
    p.x -= dxY(f);
    p.y -= 10.0 * max(w, 0.0) * (1.0 - l);                                  // he sinks into the wind-up
    p = turn(p, Y_HIP, -0.065 * w + 0.05 * l, 1.0);                         // leans back, then drives over
    float br = brY(f);
    p = stretch(p, vec2(250.0, 1080.0), vec2((1.0 + 0.010 * br) * (1.0 - 0.035 * w), 1.0 + 0.016 * br), 1.0);
    p = stretch(p, vec2(-30.0, 760.0), vec2(1.0 + 0.17 * l), 1.0);         // the launch: he comes at the lens
    return p;
}
vec2 shY(float f) { return vec2(-14.0, -22.0) * wY(f); }   // shoulder hunch
float armAngY(float f) { return -0.09 * wY(f - 2.0) - 0.02 * jiggle(f, 17.0, 1.7, 4.0) + 0.26 * lY(f - 0.3); }
vec2 yArm(vec2 q, float f) {
    vec2 p = yBody(q, f - 1.0);
    p -= shY(f - 1.5) + 1.2 * tremY(f, 1.0);
    p -= 2.4 * tremY(f, 6.0) * ellipseMask(p, Y_FIST, vec2(140.0, 110.0), 60.0);   // the tremor lives in the fist                                // rides the hunching shoulder, shakes
    p = turn(p, Y_ELBOW, armAngY(f), 1.0);
    // the wrist cocks the fist back and up (knuckles to the sky), overshoots, then snaps straight on the launch
    float curl = 0.22 * wY(f - 3.5) + 0.07 * jiggle(f, 18.5, 1.3, 3.5) + 0.02 * tremY(f, 4.0).x - 0.36 * lY(f);
    float sFist = (p.y - 280.0) - 0.59 * (p.x - 45.0);                     // the fist/sleeve line, measured on the art
    p = turn(p, vec2(50.0, 275.0), -curl, (1.0 - smoothstep(-8.0, 8.0, sFist)) * smoothstep(20.0, 50.0, p.x));   // the fist only, not the sleeve under it
    float sq = 0.05 * ramp(f, 18.0, 28.0) + 0.015 * sin(f * 1.7) * ramp(f, 18.0, 22.0);  // the fist squeezes, pulses
    float v = lY(f) - lY(f - 1.2);                                          // smear when it goes
    p = stretch(p, Y_FIST, vec2((1.0 - sq) * (1.0 + 0.6 * v), 1.0 - 0.6 * sq), ellipseMask(p, Y_FIST, vec2(130.0, 105.0), 50.0));
    return p;
}
float hairW(vec2 p, vec2 c, float sgn) {                                    // 1 on the spikes, 0 on the face
    vec2 d = p - c; float l = max(length(d), 1.0); float up = -d.y / l;
    float back = 1.0 - smoothstep(-175.0, -105.0, d.x * sgn);
    return smoothstep(85.0, 150.0, l) * max(smoothstep(0.22, 0.52, up), back * smoothstep(-0.15, 0.2, up));
}
vec2 yHead(vec2 q, float f) {
    vec2 p = yBody(q, f - 1.4);
    p -= 0.45 * shY(f - 2.0);
    // the head counter-turns chin-down so the eyes stay locked on Sukuna while the body leans back
    float aH = 0.06 * wY(f - 2.8) + 0.014 * sin(f * 0.37 + 1.0) + 0.010 * brY(f - 2.0) + 0.05 * lY(f - 0.5) + 0.005 * tremY(f, 2.0).x
             - 0.03 * bump(f, 1.0, 6.0);
    p = turn(p, Y_NECK, aH, 1.0);
    p.x -= 7.0 * buildAt(f - 1.0) - 6.0 * bump(f, 1.5, 6.0);                // the head pushes at him
    // hair: trails what the body did a few frames ago, shivers in the aura, streams back on the launch
    float hv = dxY(f - 2.0) - dxY(f - 6.0) - 30.0 * (lY(f - 1.5) - lY(f - 4.0));
    float th = atan(p.y - Y_CROWN.y, p.x - Y_CROWN.x + 1e-4);
    float ang = clamp(-0.009 * hv, -0.26, 0.26) + (0.010 + 0.03 * buildAt(f)) * sin(f * 0.62 + th * 3.0) + 0.03 * sin(f * 0.23 + th * 2.0)
              - 0.05 * jiggle(f, 15.5, 1.4, 3.0);
    p = sway(p, Y_CROWN, 210.0, ang, hairW(p, Y_CROWN, 1.0));
    // face: a breath out, teeth clamp through the wind-up, the snarl, the brow drops, eye narrows; the yell as he goes
    float ang2 = ramp(f, 8.0, 17.0);
    float open = 1.0 + 0.20 * bump(f, 1.0, 5.0) + 0.12 * bump(f, 7.0, 4.0) - 0.42 * ramp(f, 9.0, 16.0)
               + 0.10 * buildAt(f) * (0.5 + 0.5 * sin(f * 1.3)) + 0.70 * lY(f + 0.8);
    p = jaw(p, Y_MOUTH, vec2(28.0, 20.0), open);
    p = slide(p, vec2(546.0, 448.0), vec2(42.0, 34.0), vec2(2.5, -10.0) * ang2 + vec2(0.0, 1.5) * tremY(f, 5.0).y * 0.4);   // snarl: cheek rides up
    p = slide(p, vec2(608.0, 432.0), vec2(16.0, 12.0), vec2(4.0, -2.5) * (ang2 * (0.6 + 0.4 * sin(f * 1.9))));          // nostril flares
    p = slide(p, vec2(584.0, 344.0), vec2(42.0, 24.0), vec2(2.0, 10.0) * ang2 + vec2(0.0, 3.0) * bump(f, 21.0, 4.0) - vec2(0.0, 5.0) * bump(f, 31.0, 4.0));     // brow drops
    p = stretch(p, vec2(574.0, 372.0), vec2(1.0, 1.0 - 0.26 * ramp(f, 10.0, 19.0) - 0.30 * bump(f, 20.0, 4.0) + 0.24 * lY(f)), ellipseMask(p, vec2(574.0, 376.0), vec2(34.0, 30.0), 14.0));  // eye narrows, squints hard on the strain, flies open on the yell
    p = slide(p, vec2(590.0, 377.0), vec2(14.0, 16.0), vec2(2.5, -2.5) * (ramp(f, 11.0, 12.5) - ramp(f, 18.0, 19.5)));     // flick to his fist and back
    return p;
}

// ================= Sukuna: loose, late, bigger, amused =================
// a lazy wind-up f13-30 that is still travelling while Yuji is already locked; it settles over two beats
float wS(float f) { float x = clamp((f - 12.0) / 18.0, 0.0, 1.0); return x * x * (3.0 - 2.0 * x) * (1.0 + 0.06 * sin(3.14159 * x)) + 0.06 * jiggle(f, 30.0, 0.9, 3.0); }
float lS(float f) { float x = clamp((f - 32.8) / 3.2, 0.0, 1.0); return x * x; }
float chS(float f) { return bump(f, 2.0, 3.4) + 0.8 * bump(f, 5.6, 3.0) + 0.5 * bump(f, 8.8, 3.2) + 0.25 * bump(f, 25.0, 3.0); }   // heh, heh, heh ... heh
float chEnv(float f) { return ramp(f, 1.0, 4.0) * (1.0 - ramp(f, 10.0, 16.0)); }
float dxS(float f) { return 52.0 * wS(f) + 3.0 * sin(f * 0.21 + 1.0); }
float brS(float f) { return sin(6.2832 * f / 29.0 + 2.0); }
vec2 sBody(vec2 q, float f) {
    float w = wS(f), l = lS(f);
    vec2 p = q;
    p.x -= dxS(f);
    p.y += 4.0 * chS(f - 0.5);                                              // shoulders bounce with each laugh
    p = turn(p, S_HIP, 0.05 * w - 0.05 * l + 0.006 * sin(f * 0.21 + 1.0) + 0.012 * chEnv(f), 1.0);
    p = stretch(p, vec2(1700.0, 1080.0), vec2(1.0 + 0.007 * brS(f), 1.0 + 0.010 * brS(f) + 0.014 * chS(f)), 1.0);
    p = stretch(p, vec2(1950.0, 760.0), vec2(1.0 + 0.16 * l), 1.0);         // he goes: at the lens
    return p;
}
float armAngS(float f) { return 0.22 * wS(f - 3.0) + 0.03 * chS(f - 1.0) - 0.30 * lS(f - 0.4); }
vec2 sArm(vec2 q, float f) {
    vec2 p = sBody(q, f - 1.5);
    p.x -= 26.0 * wS(f - 3.0);                                              // the elbow pulls back behind him
    p = turn(p, S_ELBOW, armAngS(f), 1.0);
    float roll = 0.16 * sin((f - 9.0) * 0.40) * ramp(f, 8.0, 12.0) * (1.0 - ramp(f, 22.0, 28.0)) + 0.08 * ramp(f, 25.0, 31.0);
    p = turn(p, S_FIST + vec2(40.0, 30.0), roll, 1.0);                      // he rolls the fist on its wrist, idly
    float sq = 0.035 * ramp(f, 28.0, 32.0);
    float v = lS(f) - lS(f - 1.2);
    p = stretch(p, S_FIST, vec2((1.0 - sq) * (1.0 + 0.6 * v), 1.0 - 0.5 * sq), 1.0);
    return p;
}
vec2 sHead(vec2 q, float f) {
    vec2 p = sBody(q, f - 2.0);
    // laughing tips the head back; then the chin sinks as he draws back, and the face leans in for the build
    float aH = 0.075 * chEnv(f) + 0.02 * chS(f) - 0.09 * wS(f - 2.5) - 0.03 * lS(f) + 0.01 * sin(f * 0.29) + 0.045 * snap(f, 17.0, 5.0) * (1.0 - lS(f));   // the head cocks
    p = turn(p, S_NECK, aH, 1.0);
    p.y += 5.0 * chS(f - 0.5);
    p.x += 12.0 * buildAt(f - 2.0);
    float hv = dxS(f - 2.5) - dxS(f - 7.0) + 30.0 * (lS(f - 1.5) - lS(f - 4.0));
    float th = atan(p.y - S_CROWN.y, p.x - S_CROWN.x + 1e-4);
    float ang = clamp(-0.009 * hv, -0.26, 0.26) + 0.03 * chS(f - 2.5) + (0.012 + 0.035 * buildAt(f)) * sin(f * 0.47 - th * 3.0 + 2.0)
              + 0.03 * sin(f * 0.19 + th * 3.0) - 0.05 * buildAt(f - 3.0);   // the aura lifts the swept hair
    p = sway(p, S_CROWN, 230.0, ang, hairW(p, S_CROWN, -1.0));
    float open = 1.0 + 0.40 * chS(f) + 0.32 * ramp(f, 24.0, 31.0) + 0.30 * lS(f);
    p = jaw(p, S_MOUTH, vec2(44.0, 20.0), open);
    // the grin pulls wider at the corner and the teeth show more (f19-28), the lower lid lifts (smug), the eye locks
    float grin = ramp(f, 19.0, 28.0) + 0.3 * chEnv(f);
    p = slide(p, vec2(1360.0, 446.0), vec2(40.0, 32.0), vec2(12.0, -9.0) * grin);
    p = stretch(p, vec2(1285.0, 470.0), vec2(1.0 + 0.12 * grin, 1.0 + 0.09 * grin), ellipseMask(p, vec2(1318.0, 470.0), vec2(70.0, 34.0), 16.0));
    p = stretch(p, vec2(1332.0, 352.0), vec2(1.0, 1.0 - 0.28 * ramp(f, 19.0, 26.0)), ellipseMask(p, vec2(1332.0, 376.0), vec2(52.0, 30.0), 14.0));
    float look = ramp(f, 14.0, 16.5) * (1.0 - ramp(f, 21.0, 23.5));         // eyes drop to Yuji's fist, come back up
    p = slide(p, vec2(1368.0, 375.0), vec2(16.0, 15.0), vec2(-3.5 * look + 1.5 * ramp(f, 24.0, 26.0), 3.5 * look));
    return p;
}

// a flame-edged aura licking off a silhouette: tongues rise, change on 2s (Yuji) or 3s (Sukuna), thicker in front
vec4 auraFlame(float d, vec2 q0, vec2 q, float f, float b, float hold, float seed, float thick, vec3 cOut, vec3 cIn, float e) {
    float fh = hold * floor(f / hold);
    float n = fbm(vec2(q.x * 0.010 + seed, q.y * 0.0045 + fh * 0.11 * (4.0 - hold)), 3);
    float n2 = fbm(vec2(q.x * 0.028 - seed, q.y * 0.012 + fh * 0.23), 2);
    float L = b * thick * max(-0.38 + 1.3 * n + 0.6 * n2, 0.0) * (1.0 + 0.004 * max(q.y - q0.y, -60.0) * 0.0);
    float aa = 1.2 * e;
    float outer = (1.0 - smoothstep(L - aa, L + aa, d)) * step(0.0, d + 3.0);
    float inner = 1.0 - smoothstep(0.42 * L - aa, 0.42 * L + aa, d);
    vec3 col = mix(cOut, cIn, inner);
    return vec4(col, outer * (0.55 + 0.25 * inner) * smoothstep(0.02, 0.2, b));
}

float dYat(vec2 q, float f) {
    return min(min(layerDist(L_YHEAD, yHead(q, f)), layerDist(L_YBODY, clamp(yBody(q, f), vec2(0.5), REF_SIZE - vec2(0.5)))), sdRBox(yArm(q, f), Y_FIST + vec2(-40.0, 0.0), vec2(95.0, 48.0), 30.0));
}
float dSat(vec2 q, float f) {
    return min(min(layerDist(L_SHEAD, sHead(q, f)), layerDist(L_SBODY, clamp(sBody(q, f), vec2(0.5), REF_SIZE - vec2(0.5)))), sdRBox(sArm(q, f), S_FIST, vec2(58.0, 42.0), 30.0));
}
vec2 footOf(vec2 q, float d, float dx, float dyy) {     // the nearest silhouette point, from the distance gradient
    vec2 g = vec2(dx - d, dyy - d);
    return q - normalize(g + vec2(1e-4, 0.0)) * max(d, 0.0);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float build = buildAt(f);
    float go = pow(clamp((f - 32.3) / 3.7, 0.0, 1.0), 1.7);

    // camera: the slow push, a breath of drift, then it goes in with them
    float push = f / 36.0;
    float vh = mix(1056.0, 1024.0, push) - 34.0 * go;
    vec2 c = vec2(960.0 + 3.0 * sin(f * 0.11), 540.0 - 6.0 * push + 2.0 * sin(f * 0.17 + 1.0));
    c = clamp(c, vec2(vh * 8.0 / 9.0, vh * 0.5), vec2(1920.0 - vh * 8.0 / 9.0, 1080.0 - vh * 0.5));
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // the city sits further back: it grows slower than the figures as the camera pushes
    vec2 C0 = vec2(960.0, 540.0);
    vec2 qb = C0 + (q - C0) * (1.0 + 0.55 * (1056.0 / vh - 1.0));
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    vec3 sky = skyAt(qb.y);
    // above the skyline the sky is painted from its own gradient (no halo where a figure stood), with thin haze drifting
    lin = mix(sky, lin, smoothstep(0.03, 0.065, length(lin - sky)) * smoothstep(640.0, 700.0, qb.y));
    float wisp = fbm(vec2(qb.x * 0.0016 + f * 0.004, qb.y * 0.009), 3);
    lin = mix(lin, srgbToLinear(vec3(0.80, 0.82, 0.92)), 0.06 * smoothstep(0.1, 0.6, wisp) * (1.0 - smoothstep(600.0, 760.0, qb.y)));

    // haze crawling through the ruins
    float hzn = 0.5 + 0.5 * fbm(vec2(qb.x * 0.004 - f * 0.02, qb.y * 0.011), 3);
    lin = mix(lin, srgbToLinear(vec3(0.72, 0.74, 0.86)), 0.30 * hzn * smoothstep(760.0, 1040.0, qb.y));
    // the horizon glow swells as the build starts
    float hz = exp(-pow((qb.y - 900.0) / 150.0, 2.0)) * exp(-pow((qb.x - 960.0) / 520.0, 2.0));
    lin += srgbToLinear(vec3(1.0, 0.78, 0.72)) * hz * (0.035 + 0.02 * sin(t * 1.6) + 0.10 * build);

    // dust rising from the ruins: it slows and hangs as the breath is held, then is torn sideways on the launch
    float rise = 1.1 * f - 0.016 * f * f;
    for (int k = 0; k < 2; k++) {
        float sc = k == 0 ? 54.0 : 31.0;
        vec2 mp = vec2(qb.x + 13.0 * sin(qb.y * 0.01 + t), qb.y + rise * (k == 0 ? 1.0 : 0.6)) / sc;
        vec2 cid = floor(mp);
        vec3 rnd = hash32(cid + 31.0 * float(k));
        vec2 mo = mp - cid - 0.2 - 0.6 * rnd.xy;
        float r = 0.03 + 0.04 * rnd.z;
        float m = exp(-dot(mo, mo) / (r * r)) * step(0.62, rnd.x) * smoothstep(380.0, 900.0, qb.y);
        lin += srgbToLinear(vec3(0.86, 0.84, 0.95)) * m * (0.20 + 0.15 * sin(t * 4.0 + 6.0 * rnd.y));
    }
    // rubble lifting off the ground between them once the build starts (each chip on its own start and speed)
    {
        vec2 gp = vec2(q.x / 38.0, 0.0);
        float id = floor(gp.x);
        for (int k = 0; k < 2; k++) {
            float idk = id + float(k) * 0.5 + 100.0 * float(k);
            vec3 rnd = hash32(vec2(idk, 7.0 + float(k)));
            float t0 = 20.0 + 9.0 * rnd.x;
            float up = max(f - t0, 0.0);
            vec2 cp = vec2((floor(q.x / 38.0) + 0.2 + 0.6 * rnd.y) * 38.0, 1075.0 - 30.0 * rnd.z - (1.2 + 2.0 * rnd.y) * up * (1.0 + 0.09 * up));
            vec2 dd = rot2(up * (rnd.x - 0.5) * 0.5) * (q - cp);
            float sz = 3.5 + 7.0 * rnd.z * rnd.z;
            float chip = 1.0 - smoothstep(sz - 1.0, sz + 0.5, max(abs(dd.x) * 0.8, abs(dd.y) * 1.3));
            float mid = smoothstep(430.0, 640.0, q.x) * (1.0 - smoothstep(1300.0, 1500.0, q.x));
            lin = mix(lin, srgbToLinear(vec3(0.24, 0.26, 0.36)), chip * step(0.001, up) * step(0.35, rnd.x + rnd.z * 0.5) * mid);
        }
    }

    // ---- pose the six parts: the drawings change on 2s, the camera and world on 1s ----
    float fr = f;
    gF = f;
    f = on2s(f);
    vec2 pyb = yBody(q, f), pyh = yHead(q, f), pya = yArm(q, f);
    vec2 psb = sBody(q, f), psh = sHead(q, f), psa = sArm(q, f);

    // Yuji's body extras: the near shoulder shrugs up with the arm, the hood drags behind, cloth shivers
    pyb = slide(pyb, vec2(75.0, 440.0), vec2(250.0, 190.0), shY(f - 1.5) + 0.9 * tremY(f, 1.0));
    float hvY = dxY(f) - dxY(f - 3.5);
    pyb = slide(pyb, vec2(262.0, 418.0), vec2(125.0, 88.0), vec2(-0.9 * hvY, 3.5 * brY(f - 3.0) - 6.0 * wY(f - 4.0)) + 1.6 * tremY(f - 1.0, 3.0));
    pyb += (0.6 + 1.2 * build) * smoothstep(150.0, 330.0, pyb.x) * vec2(fbm(pyb * 0.011 + vec2(3.0, f * 0.21), 2), fbm(pyb * 0.011 + vec2(11.0, f * 0.21), 2));

    // Sukuna's body extras: the sleeve goes with the forearm inside it, the scarf lags, the loose cloth lifts
    float wSl = smoothstep(1630.0, 1760.0, psb.x) * (1.0 - smoothstep(470.0, 660.0, psb.y));
    psb = turn(psb, S_ELBOW, 0.85 * armAngS(f - 0.8), wSl);
    float hvS = dxS(f) - dxS(f - 4.5);
    psb = slide(psb, vec2(1610.0, 500.0), vec2(140.0, 150.0), vec2(-0.9 * hvS, -6.0 * chS(f - 1.5) + 3.0 * brS(f - 4.0) - 8.0 * buildAt(f - 3.0)));
    float lift = 1.6 + 5.0 * build;
    psb += lift * vec2(fbm(psb * 0.008 + vec2(5.0, f * 0.16), 2), fbm(psb * 0.008 + vec2(17.0, f * 0.16), 2)) * smoothstep(1400.0, 1560.0, psb.x);

    // the art ends at the picture edge: continue the edge colours outward so a part may travel inward
    vec2 lo = vec2(0.5), hi = REF_SIZE - vec2(0.5);
    pyb = clamp(pyb, lo, hi); pya = clamp(pya, lo, hi); psb = clamp(psb, lo, hi);

    float dy = min(min(layerDist(L_YHEAD, pyh), layerDist(L_YBODY, pyb)), sdRBox(pya, Y_FIST + vec2(-40.0, 0.0), vec2(95.0, 48.0), 30.0));
    float ds = min(min(layerDist(L_SHEAD, psh), layerDist(L_SBODY, psb)), sdRBox(psa, S_FIST, vec2(58.0, 42.0), 30.0));

    // the build: a flame-edged halo climbing each silhouette (blue for Yuji, crimson for Sukuna)
    float fl = 0.5 + 0.5 * fbm(vec2(q.x * 0.02, q.y * 0.02 + f * 0.42), 3);
    float gy = build * exp(-max(dy, 0.0) / 10.0);
    float gs = build * exp(-max(ds, 0.0) / 14.0);
    lin += srgbToLinear(vec3(0.55, 0.75, 1.0)) * gy * 0.03;
    lin += srgbToLinear(vec3(1.0, 0.42, 0.45)) * gs * 0.03;
    // Yuji: blue-white, quick, sharp tongues, longest on the side facing Sukuna; Sukuna: slower, heavier, crimson with a dark core
    float frontY = 0.55 + 0.9 * smoothstep(250.0, 620.0, q.x);
    float frontS = 0.55 + 0.9 * (1.0 - smoothstep(1300.0, 1650.0, q.x));
    vec2 fy = q, fs = q;
    if (build > 0.001 && dy < 170.0) fy = footOf(q, dy, dYat(q + vec2(3.0, 0.0), f), dYat(q + vec2(0.0, 3.0), f));
    if (build > 0.001 && ds < 170.0) fs = footOf(q, ds, dSat(q + vec2(3.0, 0.0), f), dSat(q + vec2(0.0, 3.0), f));
    lin = over(lin, auraFlame(dy, fy, fy + vec2(0.0, -0.25 * dy), f, ramp(f, 22.0, 30.0), 2.0, 3.1, 58.0 * frontY, srgbToLinear(vec3(0.50, 0.70, 1.0)), srgbToLinear(vec3(0.90, 0.96, 1.0)), e));
    lin = over(lin, auraFlame(ds, fs, fs + vec2(0.0, -0.25 * ds), f, ramp(f, 24.5, 32.0), 3.0, 7.7, 74.0 * frontS, srgbToLinear(vec3(0.62, 0.06, 0.12)), srgbToLinear(vec3(1.0, 0.38, 0.42)), e));

    // launch: wind streaks behind each of them
    float rowv = hash11(floor(q.y / 5.0) * 1.7 + 2.0);
    float sdir = q.x < 960.0 ? 1.0 : -1.0;
    float sx = fract(q.x * sdir / 620.0 - f * 0.55 + rowv * 7.0);
    float streak = step(0.86, rowv) * smoothstep(0.0, 0.7, sx) * (1.0 - smoothstep(0.7, 1.0, sx));
    lin = mix(lin, vec3(1.0), 0.5 * streak * go * (1.0 - smoothstep(0.0, 500.0, 960.0 - abs(q.x - 960.0))));

    // ---- composite: head under the hood / scarf that wraps the neck; Sukuna's fist behind his sleeve ----
    vec4 yh = paintLayer(L_YHEAD, pyh, e);
    // the head's under-paint is for the neck only: where the nape runs in under the hood / scarf top it must not show
    yh.a *= 1.0 - smoothstep(4.0, 10.0, (pyh.y - 350.0) - 1.05 * (pyh.x - 300.0)) * (1.0 - smoothstep(385.0, 410.0, pyh.x));
    vec4 yb = paintLayer(L_YBODY, pyb, e);
    vec4 ya = paintLayer(L_YARM, pya, e);
    vec4 sa = paintLayer(L_SARM, psa, e);
    vec4 sh = paintLayer(L_SHEAD, psh, e);
    sh.a *= 1.0 - smoothstep(4.0, 10.0, psh.y - (362.0 + 0.576 * (1662.0 - psh.x))) * smoothstep(1560.0, 1580.0, psh.x);
    vec4 sb = paintLayer(L_SBODY, psb, e);
    // aura light on the figures themselves: a rim on the side facing the other one
    float rimY = build * 0.10 * smoothstep(-16.0, -2.0, min(layerDist(L_YHEAD, pyh), layerDist(L_YBODY, pyb))) * fl;
    float rimS = build * 0.10 * smoothstep(-16.0, -2.0, min(layerDist(L_SHEAD, psh), layerDist(L_SBODY, psb))) * fl;
    yh.rgb += srgbToLinear(vec3(0.55, 0.75, 1.0)) * rimY; yb.rgb += srgbToLinear(vec3(0.55, 0.75, 1.0)) * rimY;
    sh.rgb += srgbToLinear(vec3(1.0, 0.42, 0.45)) * rimS; sb.rgb += srgbToLinear(vec3(1.0, 0.42, 0.45)) * rimS;

    // backing behind the necks: the body's own cloth, shifted, fills the sky gap a turning head opens
    vec4 ybk = paintLayer(L_YBODY, clamp(pyb - vec2(18.0, -6.0), lo, hi), e); ybk.a *= ellipseMask(q, vec2(345.0, 445.0), vec2(80.0, 90.0), 30.0);
    vec4 sbk = paintLayer(L_SBODY, clamp(psb + vec2(20.0, 14.0), lo, hi), e); sbk.a *= ellipseMask(q, vec2(1450.0, 560.0), vec2(90.0, 90.0), 30.0);
    lin = over(lin, ybk);
    lin = over(lin, sbk);
    lin = over(lin, yh);
    lin = over(lin, yb);
    lin = over(lin, ya);
    lin = over(lin, sa);
    lin = over(lin, sh);
    lin = over(lin, sb);

    // faint drawn-in tension lines converging on the gap, only in the last beat
    vec2 d = q - vec2(960.0, 470.0);
    float ang = atan(d.y, d.x + 1e-5);
    float ln = hash11(floor(ang * 46.0) + floor(f * 0.5) * 7.0);
    float lines = step(0.90, ln) * smoothstep(380.0, 900.0, length(d)) * (1.0 - abs(fract(ang * 46.0) - 0.5) * 2.0);
    float open2 = step(0.0, min(dy, ds));
    lin = mix(lin, vec3(1.0), 0.28 * lines * build * open2);

    // light held down, then lifting with the build
    lin *= mix(0.94, 1.06, build);
    return lin;
}
