// f4 p4  wide, RIGGED (see ../RIG.md). f0 the wheel turns one notch (3 frames, overshoot): Mahoraga shudders with it,
// head jerking up; Sukuna's eyes flick up to it. f4-8 both coil, each his own way. f9 both lunge, the halves slide
// toward the centre: Sukuna pitches in with the claw thrust ahead and the jaw wide, Mahoraga's blade arm comes over
// (shoulder, then elbow, then the blade), head driving in, roaring. White out on the last 2 frames.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.25

const vec2 WC = vec2(1271.0, 172.0);          // wheel hub
const vec2 WU = vec2(151.0, -2.0);            // hub -> right orb
const vec2 WV = vec2(-11.0, 106.0);           // hub -> bottom orb
// Sukuna
const vec2 S_HIP = vec2(150.0, 1000.0);
const vec2 S_NECK = vec2(470.0, 590.0);
const vec2 S_FACE = vec2(555.0, 470.0);
const vec2 S_EYE = vec2(595.0, 462.0);
const vec2 S_MOUTH = vec2(565.0, 528.0);
const vec2 S_WRIST = vec2(625.0, 690.0);
const vec2 K_I = vec2(740.0, 585.0);
const vec2 K_M = vec2(770.0, 622.0);
const vec2 K_R = vec2(785.0, 650.0);
const vec2 K_T = vec2(705.0, 722.0);
// Mahoraga
const vec2 M_HIP = vec2(1650.0, 1050.0);
const vec2 M_NECK = vec2(1330.0, 620.0);
const vec2 M_MOUTH = vec2(1210.0, 555.0);
const vec2 M_SH = vec2(1610.0, 440.0);
const vec2 M_EL = vec2(1850.0, 370.0);
const vec2 M_WR = vec2(1795.0, 235.0);

// A mouth opened by drawing: the lower teeth, lip and chin drop away from the upper row along the bite line
// (c = centre of the bite line, tilt = its slope, hw = half its length, chin = how far below the skin takes up the
// drop, d = the drop in pixels at the middle). The gap that opens is painted as the inside of the mouth in
// paintMouth(): dark throat, tongue low, an ink edge along both rows.
vec2 mouthOpen(vec2 p, vec2 c, float tilt, float hw, float chin, float d, out vec3 gapInfo) {
    vec2 u = rot2(-tilt) * (p - c);
    float lens = sqrt(max(1.0 - (u.x / hw) * (u.x / hw), 0.0));
    float dl = d * pow(lens, 0.7);
    gapInfo = vec3(0.0, 0.0, dl);
    if (dl < 0.05 || u.y < 0.0) return p;
    if (u.y < dl) { gapInfo = vec3(1.0, u.y / max(dl, 1e-3), dl); return p; }
    float y2 = u.y - dl * (1.0 - clamp((u.y - dl) / chin, 0.0, 1.0));
    return c + rot2(tilt) * vec2(u.x, y2);
}
vec3 paintMouth(vec3 col, vec3 gapInfo, float e) {
    if (gapInfo.x < 0.5) return col;
    float y = gapInfo.y * gapInfo.z;                           // pixels below the upper row
    float edge = min(y, gapInfo.z - y);
    vec3 inside = mix(srgbToLinear(vec3(0.17, 0.03, 0.05)), srgbToLinear(vec3(0.55, 0.15, 0.18)), smoothstep(0.55, 1.0, gapInfo.y) * smoothstep(4.0, 10.0, gapInfo.z));
    inside = mix(srgbToLinear(vec3(0.08, 0.035, 0.045)), inside, smoothstep(0.9, 0.9 + 1.2 * e, edge));
    return mix(col, inside, smoothstep(0.0, 0.8, gapInfo.z));
}

const vec2 BITE = vec2(578.0, 524.0);
const float BITE_TILT = 0.58;

// The forearm continues under the sleeve: a point hidden behind the cuff line is fetched from the visible forearm
// by an oblique reflection along the arm (A), so its outline and its shadow band run on when the hand reaches.
float cuffT(vec2 p) { return -dot(p - vec2(600.0, 652.0), vec2(0.914, 0.406)) / 0.856; }   // > 0: behind the cuff
vec2 forearmRun(vec2 p) {
    const vec2 A = vec2(0.993, -0.12);
    float t = cuffT(p);
    if (t <= 0.0) return p;
    const float L = 42.0;
    float tri = L - abs(mod(t, 2.0 * L) - L);
    return p + (t + tri) * A;
}

float lines(vec2 q, float f, float dens, float dir) {
    float row = floor(q.y / 9.0);
    float r = hash12(vec2(row, 3.0));
    float r2 = hash12(vec2(row, 11.0));
    float on = step(1.0 - dens, r);
    float ph = fract(q.x / (500.0 + 900.0 * r2) + r * 7.0 - dir * f * (0.22 + 0.25 * r2));
    float body = smoothstep(0.0, 0.25, ph) * (1.0 - smoothstep(0.30, 0.34, ph));
    float th = 1.0 - smoothstep(0.10 + 0.25 * r2, 0.14 + 0.30 * r2, abs(fract(q.y / 9.0) - 0.5));
    return on * body * th;
}

vec3 bgAt(vec2 q, float e, float smear) {
    vec3 c = vec3(0.0);
    for (int i = 0; i < 5; i++) {
        vec2 p = q + vec2((float(i) - 2.0) * smear, 0.0);
        p = clamp(p, vec2(0.5), REF_SIZE - 0.5);
        c += paintLayer(L_BG, p, e).rgb;
    }
    return c / 5.0;
}

// the blade tip region (source pixels): a thin wedge from the tip at 1488,263 back toward the fist
float bladeTip(vec2 p) {
    vec2 a = vec2(1486.0, 264.0), b = vec2(1745.0, 178.0);
    vec2 ab = b - a; float h = clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0);
    float d = length(p - a - ab * h) - (8.0 + 26.0 * h);
    return 1.0 - smoothstep(0.0, 3.0, d);
}

// Sukuna's coil and lunge, read at time x (his own curves: quick, springy)
float suCoil(float x) { return ramp(x, 4.0, 8.0); }
float suLunge(float x) { return snap(x, 9.0, 3.5); }
// Mahoraga's: heavier, later, slower to settle
float maCoil(float x) { return ramp(x, 4.5, 8.8); }
float maLunge(float x) { return snap(x, 9.0, 5.0); }

vec3 shot(vec2 fragCoord, float t, float f) {
    f += 0.4; t += 0.4 / 24.0;     // this cut starts half an output frame late: 90 frames = 23 + 22 + 23 + 22 (last frame dropped)
    // wheel notch: -45 deg -> 0 with overshoot
    float wk = clamp((f - 0.2) / 2.4, 0.0, 1.0);
    wk = wk * wk;                                                    // accelerates into the click
    float wang = -0.7854 * (1.0 - wk) + 0.14 * exp(-max(f - 2.6, 0.0) / 0.9) * step(2.6, f) * cos((f - 2.6) * 2.2);
    float click = exp(-abs(f - 2.6) / 0.9);

    float u = clamp((f - 9.0) / 7.0, 0.0, 1.0);
    float coil = ramp(f, 4.0, 8.5);
    float glide = -55.0 * coil + 245.0 * u * u;
    float go = step(9.0, f);

    // camera
    float pu = u * u * (3.0 - 2.0 * u);
    float vh = mix(mix(900.0, 1010.0, coil), 640.0, pu);
    vec2 c = mix(mix(vec2(1010.0, 470.0), vec2(960.0, 540.0), coil), vec2(960.0, 500.0), pu);
    vh *= 1.0 - 0.05 * click;
    float sh = 9.0 * click + go * (4.0 + 9.0 * u) + 2.0;
    c += sh * vec2(sin(f * 2.3 + 1.0), cos(f * 3.1));
    vh = min(vh, 1040.0);
    c = clamp(c, vec2(vh * 8.0 / 9.0 + 2.0, vh * 0.5 + 2.0), REF_SIZE - vec2(vh * 8.0 / 9.0 + 2.0, vh * 0.5 + 2.0));
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.012 * sin(f * 1.7) * go, e);

    // sky
    vec3 lin = bgAt(q + vec2(0.0, 6.0 * sin(t * 2.0)), e, 3.0 + go * 60.0 * u);
    float side = sign(q.x - 960.0);
    float away = smoothstep(30.0, 260.0, abs(q.x - 960.0));
    float ln = away * lines(q, f, 0.10 + 0.5 * go * (0.3 + u), -side);
    lin = mix(lin, srgbToLinear(vec3(0.03, 0.0, 0.01)), 0.75 * ln * (0.25 + go));
    lin += srgbToLinear(vec3(1.0, 0.25, 0.2)) * 0.5 * go * away * lines(q + vec2(0.0, 431.0), f * 1.3, 0.14 + 0.2 * u, -side);

    // ================= Sukuna =================
    vec2 ps0 = q - vec2(glide, 0.0);
    float cS = suCoil(f), lS = suLunge(f);
    float wind = 0.3 + 0.9 * lS;
    // body: sinks and leans back on the coil, pitches in on the lunge
    vec2 pB = ps0 + vec2(0.0, -10.0 * cS * (1.0 - lS) + 4.0 * sin(f * 0.8));
    pB = turn(pB, S_HIP, -0.045 * cS * (1.0 - lS) + 0.055 * lS + 0.005 * sin(f * 0.9), 1.0);
    vec2 pB0 = pB;
    float wSl = (1.0 - smoothstep(160.0, 430.0, pB0.x)) * (1.0 - smoothstep(560.0, 720.0, pB0.y));
    pB += wSl * wind * vec2(5.0 * sin(f * 1.2 + pB0.y * 0.02), 6.0 * sin(f * 1.5 + pB0.x * 0.012));
    float wSc = ellipseMask(pB0, vec2(380.0, 500.0), vec2(105.0, 150.0), 40.0) * smoothstep(400.0, 600.0, pB0.y);
    pB.x += wSc * wind * 4.5 * sin(pB0.y * 0.035 - f * 1.5);
    vec4 sB = paintLayer(L_S_BODY, pB, e);
    // head: looks up at the wheel, pulls in on the coil, whips back then drives in on the lunge
    float cS2 = suCoil(f - 2.0), lS2 = suLunge(f - 1.5);
    vec2 pK0 = ps0 + vec2(0.0, -10.0 * cS * (1.0 - lS));
    pK0 = turn(pK0, S_HIP, -0.045 * cS2 * (1.0 - lS2) + 0.055 * lS2, 1.0);
    float aH = -0.05 * bump(f, 1.0, 5.0) + 0.04 * cS2 * (1.0 - lS2) - 0.04 * bump(f, 9.0, 4.0) + 0.02 * lS2;
    pK0 = turn(pK0, S_NECK, aH, 1.0);
    float look = bump(f, 0.5, 5.0);
    vec2 pK = slide(pK0, S_FACE, vec2(110.0, 120.0), vec2(3.0, -4.0) * look);
    pK = slide(pK, S_EYE, vec2(19.0, 14.0), vec2(1.5, -2.5) * look + vec2(2.0, 0.5) * lS);
    pK = blink(pK, S_EYE + vec2(0.0, 2.0), vec2(21.0, 15.0), 1.0 - 0.22 * cS * (1.0 - lS));
    pK = jaw(pK, S_MOUTH, vec2(40.0, 24.0), 1.0 - 0.15 * cS * (1.0 - lS));
    float snarl = snap(f, 10.0, 3.0);
    pK = slide(pK, vec2(592.0, 438.0), vec2(36.0, 17.0), vec2(-1.5, 6.0) * (snarl + 0.5 * cS * (1.0 - lS)));
    vec3 gapI;
    pK = mouthOpen(pK, BITE, BITE_TILT, 30.0, 55.0, 15.0 * snarl + 3.0 * jiggle(f, 13.0, 3.0, 4.0), gapI);
    pK = stretch(pK, BITE, vec2(1.0 + 0.12 * snarl, 1.0), ellipseMask(pK, BITE, vec2(42.0, 30.0), 14.0));
    float wHair = ellipseMask(pK0, vec2(470.0, 320.0), vec2(210.0, 115.0), 60.0) * (1.0 - smoothstep(385.0, 425.0, pK0.y));
    float aHair = -0.07 * suLunge(f - 3.0) + 0.04 * jiggle(f, 1.5, 3.0, 4.0) + 0.02 * sin(pK0.x * 0.045 + f * 1.6) + 0.02 * cS;
    pK = sway(pK, vec2(520.0, 420.0), 230.0, aHair, wHair);
    vec4 sK = paintLayer(L_S_HEAD, pK, e);
    sK.rgb = paintMouth(sK.rgb, gapI, e);
    // claw: drawn back with the wrist cocked, thrust ahead of him, fingers splay then clench
    float lH = suLunge(f - 1.0);
    vec2 pP = ps0 + vec2(0.0, -10.0 * cS * (1.0 - lS));
    pP = turn(pP, S_HIP, -0.045 * cS * (1.0 - lS) + 0.055 * lS, 1.0);
    float reach = -22.0 * cS * (1.0 - lH) + 46.0 * lH;
    pP -= reach * vec2(0.99, -0.12);
    pP = turn(pP, S_WRIST, -0.20 * cS * (1.0 - lH) + 0.07 * lH + 0.012 * sin(f * 2.1), 1.0);
    float splay = lH * (1.0 - ramp(f, 13.0, 16.0));
    float aI = 0.12 * cS * (1.0 - lH) - 0.10 * splay + 0.14 * ramp(f, 13.0, 16.0);
    float aM = 0.10 * cS * (1.0 - lH) - 0.08 * splay + 0.13 * ramp(f, 13.5, 16.5);
    float aR = 0.08 * cS * (1.0 - lH) - 0.06 * splay + 0.12 * ramp(f, 14.0, 17.0);
    float aT = -0.08 * cS * (1.0 - lH) + 0.10 * splay - 0.10 * ramp(f, 14.5, 17.0);
    vec2 pF = pP;
    pF = mix(pF, bend(pP, K_I, vec2(0.96, -0.27), aI, 22.0), ellipseMask(pP, vec2(808.0, 562.0), vec2(105.0, 42.0), 18.0));
    pF = mix(pF, bend(pP, K_M, vec2(1.0, 0.0), aM, 22.0), ellipseMask(pP, vec2(828.0, 626.0), vec2(90.0, 30.0), 16.0));
    pF = mix(pF, bend(pP, K_R, vec2(0.6, 0.8), aR, 18.0), ellipseMask(pP, vec2(812.0, 672.0), vec2(40.0, 40.0), 14.0));
    pF = mix(pF, bend(pP, K_T, vec2(0.95, 0.3), aT, 22.0), ellipseMask(pP, vec2(775.0, 735.0), vec2(85.0, 35.0), 16.0));
    // behind the cuff: hidden where the sleeve covers the screen point, the forearm runs on where it does not
    float tF = cuffT(pF);
    float sleeveOver = smoothstep(-2.0, 2.0, cuffT(pB)) * smoothstep(0.3, 0.6, sB.a);
    pF = forearmRun(pF);
    vec4 sP = paintLayer(L_S_HAND, pF, e);
    float dSP = layerDist(L_S_HAND, pF);
    sP.a *= 1.0 - step(0.0, tF) * (sleeveOver + (1.0 - sleeveOver) * smoothstep(110.0, 130.0, tF));
    sP.rgb = mix(sP.rgb, srgbToLinear(vec3(0.08, 0.05, 0.06)), (1.0 - smoothstep(1.4, 1.4 + 1.5 * e, abs(dSP + 1.6))) * sP.a);

    // ================= Mahoraga =================
    vec2 pm0 = q + vec2(glide, 0.0);
    float cM = maCoil(f), lM = maLunge(f);
    float jig = jiggle(f, 0.3, 4.0, 5.0);                                  // shudders with the wheel
    vec2 pM = pm0 + vec2(0.0, -6.0 * jig);
    pM = turn(pM, M_HIP, 0.012 * jig + 0.05 * cM * (1.0 - lM) - 0.10 * lM + 0.004 * sin(f * 0.7), 1.0);
    pM = turn(pM, vec2(1560.0, 760.0), -0.06 * lM * ellipseMask(pm0, vec2(1500.0, 520.0), vec2(260.0, 260.0), 120.0), 1.0);   // shoulder drives in
    pM = stretch(pM, vec2(1500.0, 1000.0), vec2(1.0, 1.0 + 0.010 * sin(f * 0.5) + 0.012 * cM * (1.0 - lM)), 1.0);
    vec4 mB = paintLayer(L_M_BODY, pM, e);
    // head: jerks up at the click, lowers on the coil, thrusts in on the lunge (late), roars
    float cM3 = maCoil(f - 2.5), lM3 = maLunge(f - 2.0);
    vec2 pH0 = pm0 + vec2(0.0, -6.0 * jiggle(f, 1.0, 4.0, 5.0));
    pH0 = turn(pH0, M_HIP, 0.05 * cM3 * (1.0 - lM3) - 0.10 * lM3, 1.0);
    pH0 = turn(pH0, M_NECK, 0.07 * bump(f, 0.3, 4.5) - 0.05 * cM3 * (1.0 - lM3) - 0.03 * lM3 + 0.01 * sin(f * 0.6), 1.0);
    pH0 += vec2(46.0 * maLunge(f - 0.5), -6.0 * lM3);              // the head leads the lunge
    float wFeat = 1.0 - smoothstep(400.0, 470.0, pH0.y);
    vec2 pH = sway(pH0, vec2(1330.0, 480.0), 260.0, 0.04 * jiggle(f, 0.5, 2.6, 3.0) + 0.05 * jiggle(f, 9.5, 2.2, 3.0) + 0.16 * lM3 * (1.0 - 0.5 * ramp(f, 13.0, 17.0)) + 0.012 * sin(pH0.x * 0.02 + f * 1.1), wFeat);
    pH = jaw(pH, M_MOUTH, vec2(50.0, 30.0), 1.0 - 0.12 * cM3 * (1.0 - lM3) + 0.45 * ramp(f, 10.0, 13.0));
    vec4 mH = paintLayer(L_M_HEAD, pH, e);
    mH.a *= 1.0 - bladeTip(pH);                            // the blade tip was traced into the head layer: it belongs to the arm
    // blade arm: drawn back on the coil, then comes over: shoulder, elbow 1.5 f, blade 3 f late
    float lS1 = maLunge(f), lE = maLunge(f - 1.5), lW = maLunge(f - 3.0);
    vec2 pA = pM;
    pA = turn(pA, M_SH, 0.10 * cM * (1.0 - lS1) - 0.22 * lS1 + 0.015 * jig, 1.0);
    pA = bend(pA, M_EL, vec2(-0.2, -1.0), 0.14 * cM * (1.0 - lE) - 0.15 * lE, 60.0);
    pA = bend(pA, M_WR, vec2(-1.0, 0.1), 0.18 * cM * (1.0 - lW) - 0.30 * lW + 0.05 * jiggle(f, 13.0, 3.0, 4.0), 40.0);
    vec4 mA = paintLayer(L_M_ARM, pA, e);
    vec4 tipA = paintLayer(L_M_HEAD, pA, e);
    tipA.a *= bladeTip(pA);
    mA = vec4(mix(tipA.rgb, mA.rgb, mA.a), max(mA.a, tipA.a));
    // wheel: rides the head, bounces, turns its notch in its own tilted plane
    vec2 pw = pH0 + vec2(0.0, 7.0 * jiggle(f, 1.5, 3.0, 4.0) + 5.0 * jiggle(f, 10.0, 2.5, 3.0));
    vec2 pwh = turn(pw, WC, wang, 1.0);                       // turns in the picture plane, stays round
    vec2 dW = pw - WC;
    float det = WU.x * WV.y - WU.y * WV.x;
    vec2 ab = vec2(dW.x * WV.y - dW.y * WV.x, -dW.x * WU.y + dW.y * WU.x) / det;
    vec4 wh = paintLayer(L_WHEEL, pwh, e);
    float dwh = layerDist(L_WHEEL, pwh);

    // wheel glow on the click
    vec3 cream = srgbToLinear(vec3(1.0, 0.95, 0.85));
    lin += cream * (0.45 * click + 0.12) * exp(-max(dwh, 0.0) / (6.0 + 8.0 * click));
    float rr = length(ab);
    lin += cream * 0.8 * click * exp(-abs(rr - (1.0 + 0.5 * clamp(f - 2.0, 0.0, 6.0))) * 9.0) * step(2.0, f);

    lin = over(lin, mA);
    lin = over(lin, mB);
    lin = over(lin, mH);
    lin = over(lin, vec4(mix(wh.rgb, vec3(1.0), 0.6 * click), wh.a));
    lin = over(lin, sB);
    lin = over(lin, sK);
    lin = over(lin, sP);

    // rim heat toward the clash point, streaks over everything
    float mid = exp(-length((q - vec2(960.0, 560.0)) / vec2(230.0, 330.0)));
    lin += srgbToLinear(vec3(1.0, 0.85, 0.8)) * mid * go * u * u * 0.35;
    lin += vec3(0.9) * go * 0.6 * u * away * lines(q + vec2(0.0, 777.0), f * 1.6, 0.06, -side);

    // flashes; white out on the last two frames
    // the collision: one inverted impact frame, then a hard smash to solid white for the last two frames
    if (f > 15.2 && f < 16.0) { float lum = dot(min(lin, vec3(1.2)), vec3(0.3, 0.55, 0.15)); lin = mix(vec3(1.0, 0.97, 0.95), srgbToLinear(vec3(0.75, 0.05, 0.06)), smoothstep(0.08, 0.35, lum)); lin = mix(lin, vec3(0.0), smoothstep(0.7, 1.0, lum)); }
    lin = mix(lin, vec3(1.3), step(16.0, f));
    return lin;
}
