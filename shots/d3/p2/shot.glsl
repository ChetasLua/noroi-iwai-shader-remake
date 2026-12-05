// d3 p2  YUJI and TODO back to back (9 f, shot f63-71).  Rigged: each has body / raised arm / head layers (../RIG.md).
// The fifth clap lands on f0: white frame, the camera punches out from their grins. They are still ARRIVING in the
// pose: Yuji lands first and throws his fist up (f0-3), Todo, heavier, sinks and curls the flex a beat later (f1.5-5),
// their backs bump (f4-6), hair, hood, knot and hakama settle last. Canvas is traced at 2x: sample at p * 2.

#define SHOT_GRAIN 0.012

const vec2 PIC = vec2(1920.0, 1080.0);
const vec2 SUN = vec2(910.0, 630.0);
const int NLEAF = 5;
const vec2 LEAF[NLEAF] = vec2[NLEAF](vec2(291.0, 222.0), vec2(184.0, 507.0), vec2(1745.0, 381.0), vec2(1667.0, 123.0), vec2(1609.0, 660.0));
// Yuji
const vec2 Y_SH = vec2(692.0, 292.0), Y_EL = vec2(552.0, 338.0), Y_NECK = vec2(800.0, 220.0), Y_HAIR = vec2(785.0, 150.0);
// Todo
const vec2 T_SH = vec2(1252.0, 285.0), T_EL = vec2(1372.0, 262.0), T_NECK = vec2(1096.0, 136.0), T_KNOT = vec2(1062.0, 52.0);

vec4 lay(int L, vec2 p, float e) {
    if (p.x < 0.0 || p.y < 0.0 || p.x >= PIC.x || p.y >= PIC.y) return vec4(0.0);
    return paintLayer(L, p * 2.0, e * 2.0);
}
// settle: 1 at f = a, swings through 0 and dies (hz in cycles per 24 f)
float settle(float f, float a, float hz, float damp) { float x = max(f - a, 0.0) / 24.0; return exp(-damp * x) * cos(6.2831853 * hz * x); }
// a body standing on the ground line: squashes above the ankles, leans from the ankles; shoes stay where they are
vec2 stand(vec2 q, float gx, float sy, float lean) {
    float y0 = 985.0;
    vec2 p = q;
    float w = 1.0 - smoothstep(640.0, 1000.0, p.y);
    p = turn(p, vec2(gx, 1040.0), lean, w);
    if (p.y < y0) p = vec2(gx + (p.x - gx) * mix(1.0, sqrt(sy), 1.0 - smoothstep(y0 - 260.0, y0, p.y)), y0 - (y0 - p.y) / sy);
    return p;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float hit = exp(-f / 1.5);
    // ---- camera: punch out from the faces, overshoot, settle, keep drifting ----
    float k = 1.0 - exp(-f / 1.1);
    float over_ = 0.06 * sin(f * 1.1) * exp(-f / 3.0);
    float vh = mix(520.0, 1030.0, k) + 1030.0 * over_ - 3.0 * f;
    vec2 c = mix(vec2(945.0, 215.0), vec2(960.0, 540.0), k) + 14.0 * hit * vec2(sin(f * 7.3), cos(f * 5.1));
    vh = min(vh, 1076.0);
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 1.0, PIC - half_ - 1.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // ---- sunburst: 19 ray pairs spinning round the measured centre, a shock ring runs out through them ----
    vec2 d = q - SUN;
    float r = length(d);
    float ringR = 160.0 + 190.0 * f;
    float ring = (1.0 - smoothstep(0.0, 26.0, abs(r - ringR))) * exp(-f / 5.0);
    float ang = atan(d.y, d.x + 1e-4) + 0.045 * f + 0.6 * hit + 0.022 * sin(r * 0.012 - f * 0.9) * exp(-f / 3.0);
    float sn = sin(ang * 19.0);
    float w = 19.0 * e / max(r, 8.0);
    float ray = smoothstep(-w, w, sn);
    vec3 orange = srgbToLinear(vec3(0.973, 0.447, 0.106)), yellow = srgbToLinear(vec3(0.992, 0.894, 0.204));
    vec3 lin = mix(orange, yellow, ray);
    lin = mix(lin, vec3(1.0), 0.50 * exp(-r / (140.0 + 160.0 * hit)));            // hot core behind them
    lin = mix(lin, vec3(1.0), 0.7 * ring);

    // ---- leaves: blown out by the ring, then drifting, each tumbling about its own centre at its own rate ----
    for (int i = 0; i < NLEAF; i++) {
        float fi = float(i);
        vec2 away = normalize(LEAF[i] - SUN);
        vec2 off = away * (46.0 * (1.0 - exp(-f / 2.5)) - 30.0) + vec2(-5.0 - 2.0 * fi, 3.0 + 1.5 * fi) * f;
        vec2 pl = q - off;
        float wl = 1.0 - smoothstep(70.0, 95.0, length(pl - LEAF[i]));
        if (wl > 0.0) {
            pl = turn(pl, LEAF[i], (mod(fi, 2.0) < 0.5 ? 0.13 : -0.10) * f + 0.5 * fi + 0.8 * hit, 1.0);
            pl = LEAF[i] + (pl - LEAF[i]) / vec2(1.0, 0.72 + 0.28 * cos(f * (0.5 + 0.13 * fi) + fi));      // it flips as it tumbles
            vec4 lf = lay(L_LEAVES, pl, e);
            lf.a *= wl;
            lin = over(lin, lf);
        }
    }

    // =================================== YUJI: lands first, fist thrown up ===================================
    float ySq = 1.0 - 0.085 * settle(f, 0.0, 1.8, 4.5);                               // landed: 8% squash, springs up, settles
    float yLean = 0.030 * settle(f, 0.0, 1.7, 3.6) + 0.022 * bump(f, 3.6, 3.6);       // rocks back, then leans into Todo
    vec2 py = stand(q, 560.0, ySq, yLean);
    // trouser legs and jacket hem still swinging
    py = sway(py, vec2(700.0, 560.0), 420.0, 0.052 * settle(f, 3.0, 2.6, 3.0), smoothstep(560.0, 700.0, py.y) * (1.0 - smoothstep(940.0, 1000.0, py.y)));
    // low fist pumps on a small counter-beat
    py = slide(py, vec2(872.0, 345.0), vec2(70.0, 80.0), vec2(4.0, 10.0) * settle(f, 0.8, 2.8, 5.0));
    // arm: shoulder swings up, elbow snaps straight-ish, overshoots, settles
    float yS = -0.50 * settle(f, 2.7, 2.5, 5.0);
    float yE = 0.55 * settle(f, 3.1, 2.6, 5.5);
    vec2 pya = turn(py, Y_SH, yS, 1.0);
    pya = bend(pya, Y_EL, vec2(0.36, -0.93), yE, 44.0);
    pya = bend(pya, vec2(590.0, 250.0), vec2(0.36, -0.93), -0.24 * settle(f, 3.8, 2.8, 6.0), 26.0);     // wrist follows through
    // head: comes up after the body, hair after the head
    float yH = 0.16 * settle(f, 2.6, 2.0, 5.0);
    vec2 pyh = turn(py - vec2(0.0, 6.0 * settle(f, 2.6, 2.0, 5.0)), Y_NECK, yH, 1.0);
    float yHair = 0.26 * settle(f, 4.4, 2.4, 3.0) - 0.16 * bump(f, 1.2, 2.2);
    pyh = sway(pyh, Y_HAIR, 90.0, yHair, 1.0 - smoothstep(150.0, 185.0, pyh.y + 0.45 * (pyh.x - 780.0)));
    pyh = slide(pyh, vec2(775.0, 170.0), vec2(72.0, 62.0), vec2(-4.0, 6.0) * settle(f, 0.8, 1.6, 4.5));  // face dips, then lifts to us
    vec2 eyeGo = vec2(3.0, 1.0) * (1.0 - smoothstep(2.5, 5.0, f));                                       // a glance at Todo first
    pyh = slide(pyh, vec2(712.0, 168.0), vec2(13.0, 11.0), eyeGo);
    pyh = slide(pyh, vec2(775.0, 141.0), vec2(15.0, 12.0), eyeGo);
    pyh = slide(pyh, vec2(745.0, 128.0), vec2(60.0, 14.0), vec2(0.0, -4.0) * bump(f, 5.4, 2.6));   // brows pop as the fist lands
    pyh = jaw(pyh, vec2(797.0, 190.0), vec2(34.0, 15.0), 1.0 + 0.25 * settle(f, 0.5, 2.0, 6.0));

    // =================================== TODO: heavier, a beat later, curls the flex ===================================
    float ft = f - 0.5;
    float tIn = smoothstep(-0.5, 0.0, ft);
    float tSq = 1.0 - 0.060 * settle(ft, 0.0, 1.9, 4.5) * tIn;
    float tLean = -0.020 * settle(ft, 0.0, 1.7, 3.5) * tIn - 0.020 * bump(f, 4.0, 3.6);
    vec2 pt = stand(q, 1300.0, tSq, tLean);
    // hakama balloons swing wide and slow
    pt = sway(pt, vec2(1180.0, 470.0), 520.0, -0.058 * settle(f, 3.4, 1.8, 2.4), smoothstep(470.0, 620.0, pt.y) * (1.0 - smoothstep(930.0, 1000.0, pt.y)));
    // chest swells as the flex lands, pec and abs bounce
    float flex = 1.0 - settle(f, 0.7, 2.7, 7.0);                 // 0 before, ~1 after with overshoot
    pt = stretch(pt, vec2(1130.0, 300.0), vec2(1.0 + 0.030 * flex, 1.0 + 0.020 * flex), ellipseMask(pt, vec2(1130.0, 290.0), vec2(200.0, 170.0), 120.0));
    pt = slide(pt, vec2(1150.0, 300.0), vec2(110.0, 90.0), vec2(0.0, 7.0) * settle(f, 2.6, 3.0, 6.0) * step(2.6, f));
    // hanging fist clenches and pulls back
    pt = slide(pt, vec2(1000.0, 500.0), vec2(75.0, 80.0), vec2(-5.0, -8.0) * flex + vec2(0.0, 6.0) * settle(f, 2.6, 2.6, 5.0) * step(2.6, f));
    // flex arm: starts open and low, curls in, bicep jumps
    float tS = 0.14 * (1.0 - flex);
    float tE = 0.48 * (1.0 - flex);
    vec2 pta = turn(pt, T_SH, tS, 1.0);
    vec2 bJ = vec2(1335.0, 255.0), bN = normalize(vec2(0.75, -0.66));
    float sideQ = dot(pta - bJ, bN), sideR = dot(rot2(-tE) * (pta - bJ), bN);
    float wedge = smoothstep(0.0, 12.0, sideQ) * (1.0 - smoothstep(-6.0, 14.0, sideR));          // the gap the opened elbow leaves: nothing lives there
    pta = bend(pta, vec2(1335.0, 255.0), vec2(0.75, -0.66), tE, 40.0);       // the plane passes between bicep peak and forearm
    pta = bend(pta, vec2(1352.0, 172.0), vec2(-0.10, -1.0), -0.12 * (1.0 - flex), 24.0);                // fist curls over last
    float bulge = 0.085 * max(flex - 0.55, 0.0) / 0.45 + 0.06 * settle(f, 3.0, 3.2, 6.0) * step(3.0, f);
    pta = stretch(pta, vec2(1330.0, 318.0), vec2(1.0 + 0.4 * bulge, 1.0 + bulge), ellipseMask(pta, vec2(1320.0, 300.0), vec2(95.0, 70.0), 60.0));
    // head: turns down toward us with the grin, knot whips after
    float fh = f - 2.2;
    float tH = -0.13 * (fh < 0.0 ? 1.0 : settle(fh, 0.0, 1.9, 6.0));
    vec2 pth = turn(pt, T_NECK, tH, 1.0);
    float kn = -0.13 * (f - 3.6 < 0.0 ? 1.0 : settle(f - 3.6, 0.0, 2.6, 4.0));
    pth = sway(pth, T_KNOT, 46.0, 1.6 * (kn - tH), 1.0 - smoothstep(48.0, 66.0, pth.y - 0.5 * (pth.x - 1060.0)));
    pth = slide(pth, vec2(1105.0, 92.0), vec2(55.0, 52.0), vec2(3.0, 5.0) * (fh < 0.0 ? -1.0 : -settle(fh, 0.0, 1.9, 6.0)));
    pth = jaw(pth, vec2(1113.0, 112.0), vec2(30.0, 13.0), 1.0 + 0.22 * (fh < 0.0 ? -1.0 : -settle(fh, 0.0, 1.9, 6.0)));

    // ---- composite: Yuji behind, Todo's back over his ----
    float fl = exp(-f / 0.55);                                                         // impact frame: figures burn white
    float dYa = mix(60.0, layerDist(L_YARM, pya * 2.0), boxMask(py, vec2(430.0, 40.0), vec2(770.0, 430.0), 4.0));
    float dTa = mix(60.0, layerDist(L_TARM, pta * 2.0), boxMask(pt, vec2(1215.0, 0.0), vec2(1520.0, 440.0), 4.0) * (1.0 - wedge));
    float dAll = min(min(layerDist(L_YBODY, py * 2.0), dYa), min(layerDist(L_TBODY, pt * 2.0), dTa)) * 0.5;
    float rim = 16.0 * exp(-f / 1.6);
    vec4 yb = lay(L_YBODY, py, e);
    vec4 ya = lay(L_YARM, pya, e);
    ya.a *= boxMask(py, vec2(430.0, 40.0), vec2(770.0, 430.0), 4.0);
    vec4 yh = lay(L_YHEAD, pyh, e);
    vec4 tb = lay(L_TBODY, pt, e);
    tb.a *= 1.0 - boxMask(pt, vec2(1247.0, 150.0), vec2(1420.0, 276.0), 3.0);      // no under-paint above the lowered shoulder
    vec4 ta = lay(L_TARM, pta, e);
    ta.a *= boxMask(pt, vec2(1215.0, 0.0), vec2(1520.0, 440.0), 4.0);
    ta.a *= 1.0 - wedge;
    vec4 th = lay(L_THEAD, pth, e);
    // Todo's eye narrows into the smirk as the head arrives (drawn lid)
    th.rgb = eyelid(th.rgb, pth, vec2(1132.0, 76.0), vec2(15.0, 7.0), 0.25, 0.55 + 0.45 * smoothstep(2.8, 5.5, f), vec3(0.955, 0.755, 0.56), vec3(0.07, 0.05, 0.06), e);
    vec3 fig = lin;
    fig = over(fig, yb); fig = over(fig, yh); fig = over(fig, ya);
    fig = over(fig, tb); fig = over(fig, ta); fig = over(fig, th);
    float cov = max(max(max(yb.a, ya.a), max(yh.a, tb.a)), max(ta.a, th.a));
    lin = mix(fig, mix(fig, vec3(1.0), 0.8 * fl), cov);

    // ---- the clap that brought us here ----
    lin = mix(lin, vec3(1.0), 0.34 * exp(-f / 0.45));
    return lin;
}
