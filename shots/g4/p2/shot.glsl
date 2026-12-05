// g4 p2  祝, 81 frames (see RIG.md):
//   示 (L_INKL) is WRITTEN in stroke order, one continuous wet front per stroke (press, drag, flick), wet ink darker
//   and swollen at the front, drying back; gloss fades over ~22 f; feathered bleed at stroke ends. f0.4-25.4.
//   兄 (L_INKR) is there from p1 (registered across the cut), takes the jolts and the light.
//   f42-45 the stamp's soft shadow closes in; f45 the seal hits at 108% all at once and settles.
//   f47-70 four petals fall, flip, land with a tight shadow and slide; f71 gust; f68.8-80.4 out to white.

#define SHOT_GRAIN 0.0
#define SHOT_VIGNETTE 0.0

const vec2 SEAL_C = vec2(1597.0, 935.0);
const vec2 PET[4] = vec2[4](vec2(115.0, 135.0), vec2(1811.0, 102.0), vec2(132.0, 990.0), vec2(1804.0, 1025.0));
const vec2 POUT[4] = vec2[4](vec2(-0.85, -0.53), vec2(0.85, -0.53), vec2(-0.99, 0.14), vec2(0.99, 0.14));
const float PT0[4] = float[4](47.0, 50.5, 48.6, 52.6);
const float PDUR[4] = float[4](19.0, 16.0, 21.4, 17.2);
const float PPH[4] = float[4](0.4, 2.3, 4.1, 1.2);
const float POM[4] = float[4](19.5, 15.2, 23.0, 17.3);
const float PSPIN[4] = float[4](2.3, -1.7, -2.6, 1.9);
const float PAX[4] = float[4](0.5, -0.7, 1.9, 0.9);

// brush paths of the four strokes of 示, in stroke order (reference px)
const vec2 PTS[24] = vec2[24](
    vec2(605.0, 100.0), vec2(700.0, 135.0), vec2(785.0, 170.0), vec2(745.0, 215.0), vec2(655.0, 222.0), vec2(600.0, 268.0), vec2(538.0, 322.0),
    vec2(395.0, 495.0), vec2(520.0, 478.0), vec2(680.0, 410.0), vec2(835.0, 335.0), vec2(770.0, 465.0), vec2(665.0, 600.0), vec2(545.0, 720.0), vec2(400.0, 800.0), vec2(225.0, 842.0),
    vec2(697.0, 560.0), vec2(692.0, 650.0), vec2(676.0, 820.0), vec2(652.0, 930.0), vec2(664.0, 1036.0),
    vec2(745.0, 505.0), vec2(825.0, 545.0), vec2(868.0, 610.0));
const int SA[4] = int[4](0, 7, 16, 21);
const int SN[4] = int[4](7, 9, 5, 3);

float strokeEval(int a, int n, vec2 p, out float sPx) {
    float best = 1e9, acc = 0.0; sPx = 0.0;
    for (int j = 0; j < n - 1; j++) {
        vec2 A = PTS[a + j], ab = PTS[a + j + 1] - A;
        float L = length(ab);
        float h = clamp(dot(p - A, ab) / (L * L), 0.0, 1.0);
        float d = length(p - A - ab * h);
        if (d < best) { best = d; sPx = acc + h * L; }
        acc += L;
    }
    return best;
}
// stroke timing (24 fps f): press-drag-flick, 6-8 output frames per stroke, a 1-2 frame lift between strokes
const float T0[4] = float[4](0.4, 6.4, 15.6, 22.0);
const float T1[4] = float[4](5.2, 14.4, 20.8, 25.4);
const float LC = 472.2;                                  // stroke 2: length of the horizontal up to its turn
float pathLen(int a, int n) { float L = 0.0; for (int j = 0; j < n - 1; j++) L += length(PTS[a + j + 1] - PTS[a + j]); return L; }
// press (heavy, almost still), held drag, flick release (faster)
float pdf(float u) {
    u = clamp(u, 0.0, 1.0);
    if (u < 0.15) return 0.09 * pow(u / 0.15, 0.6);
    if (u < 0.82) return 0.09 + 0.68 * (u - 0.15) / 0.67;
    return 0.77 + 0.23 * (u - 0.82) / 0.18;
}
// where the wet front is along stroke i's path (px) at frame f; it runs 70 px past the end so every edge fills
float prog(int i, float f) {
    float u = (f - T0[i]) / (T1[i] - T0[i]);
    if (u <= 0.0) return -200.0;
    if (i == 1) {                                        // horizontal, a held turn, then the long sweep down-left
        if (u < 0.42) return (LC + 20.0) * pdf(u / 0.42 * 0.82);
        if (u < 0.52) return mix((LC + 20.0) * 0.77, LC + 34.0, ramp(u, 0.42, 0.52));
        return LC + 34.0 + (pathLen(SA[1], SN[1]) + 70.0 - LC - 34.0) * pdf(0.15 + 0.85 * (u - 0.52) / 0.48);
    }
    return (pathLen(SA[i], SN[i]) + 70.0) * pdf(u);
}
// one continuous wet front per stroke along its writing direction; a pixel belongs to every stroke it lies well
// inside (so crossings fill with the earlier stroke and leave no interior holes), and always to its nearest one
float reveal(float f, float d[4], float s[4], float w[4], float lead, float nz) {
    float R = 0.0, bestN = 1e9, rBest = 0.0;
    for (int i = 0; i < 4; i++) {
        float r = smoothstep(0.0, 9.0, prog(i, f) - s[i] - 0.22 * d[i] - lead);
        float n = d[i] / w[i];
        if (n < bestN) { bestN = n; rBest = r; }
        R = max(R, r * (1.0 - smoothstep(0.72, 0.80, n + 0.22 * (nz - 0.5))));
    }
    return max(R, rBest);
}
vec2 pathAt(int a, int n, float sv) {
    vec2 P = PTS[a];
    for (int j = 0; j < n - 1; j++) {
        vec2 A = PTS[a + j], B = PTS[a + j + 1];
        float L = length(B - A);
        if (sv <= L) return A + (B - A) * (sv / max(L, 1e-3));
        sv -= L; P = B;
    }
    return P;
}
// the unseen brush: tip position (xy) and height above the paper (z: 0 pressing .. 1 lifted)
// the unseen brush tip (xy) and its height above the paper (z: 0 pressing .. 1 lifted); only the paper shows it
vec3 brushAt(float f) {
    for (int i = 0; i < 4; i++) {
        if (f >= T0[i] && f <= T1[i]) {
            float L = pathLen(SA[i], SN[i]);
            return vec3(pathAt(SA[i], SN[i], clamp(prog(i, f), 0.0, L)), 0.2 * ramp(f, T1[i] - 0.6, T1[i]));
        }
    }
    return vec3(0.0, 0.0, 1.0);
}
float sdBox2(vec2 p, vec2 b) { vec2 d = abs(p) - b; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0); }
float jolt(float f, float a, float amp) { float g = f - a; return g >= 0.0 ? amp * exp(-g / 1.5) * cos(g * 2.6) : 0.0; }
float boxIn(vec2 p, vec2 lo, vec2 hi) { return step(lo.x, p.x) * step(p.x, hi.x) * step(lo.y, p.y) * step(p.y, hi.y); }

// one petal: where the paint at q comes from. off = travel, ang = turn, c = foreshortening (signed: < 0 is the back)
vec2 petalSrc(int i, vec2 q, vec2 off, float ang, float c, float sc) {
    vec2 d = rot2(-ang) * (q - PET[i] - off);
    vec2 dl = rot2(-PAX[i]) * d;
    dl.x /= c;
    return PET[i] + rot2(PAX[i]) * dl / sc;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- camera: slow pull-back that leaves the lower quarter empty; jolts at every landing of the brush ----
    float pull = ramp(f, 2.0, 72.0);
    float g = f - 45.0;
    float stamp = g >= 0.0 ? exp(-g / 1.8) : 0.0;
    vec2 c = vec2(960.0, mix(540.0, 752.0, pull));
    float vh = mix(1064.0, 1504.0, pull) - 12.0 * stamp;
    c.y += jolt(f, 0.4, 5.0) + jolt(f, 6.4, 7.0) + jolt(f, 15.6, 5.0) + jolt(f, 22.0, 3.5) + jolt(f, 45.0, 9.0);
    c.x += jolt(f, 10.0, 5.0) - jolt(f, 6.4, 3.0) + jolt(f, 14.2, 2.5);
    c += normalize(SEAL_C - c) * 16.0 * bump(f, 37.0, 8.0) * step(f, 45.0);         // leans toward the seal before it lands
    c += vec2(2.5 * sin(f * 0.17), 2.0 * sin(f * 0.13 + 2.0));
    float e;
    vec2 q0 = camera(fragCoord, c, vh, 0.003 * sin(f * 0.1 + 1.0) + 0.004 * stamp * cos(g * 2.0), e);
    vec2 q = q0;

    // ---- the sheet itself moves: a dimple under the pressing brush, a ring from the seal, a breath of air ----
    float lift = 0.0;
    vec3 br = brushAt(f);
    float press = 1.0 - br.z;
    {
        vec2 dv = q - br.xy; float r = length(dv);
        q -= dv / max(r, 1.0) * 7.0 * press * exp(-r * r / 3600.0) * (r / 60.0);
        lift -= 0.9 * press * exp(-r * r / 6400.0);
    }
    if (g >= 0.0) {
        float r = length(q - SEAL_C), x = r - 85.0 * g;
        float wv = sin(x / 38.0) * exp(-x * x / 8100.0) * 5.0 * exp(-g / 7.0);
        q += (q - SEAL_C) / max(r, 1.0) * wv;
        lift += 0.25 * wv;
    }
    {
        float xg = -500.0 + 115.0 * (f - 29.0);
        float sw = exp(-pow((q.x + 0.3 * q.y - xg) / 430.0, 2.0)) * step(29.0, f);
        q += sw * (vec2(2.0, -5.0) + 2.5 * vec2(fbm(q * 0.004 + f * 0.05, 2), fbm(q * 0.004 - f * 0.05 + 7.0, 2)));
        lift += sw;
    }

    // ---- paper: beyond the sheet its mirror continues ----
    vec2 qb = REF_SIZE - abs(mod(q, 2.0 * REF_SIZE) - REF_SIZE);
    qb = clamp(qb, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    {   // the seal's spot is clean paper until it is pressed (the traced paper kept specks of the old seal there)
        vec2 qc = clamp(qb + vec2(0.0, -230.0), vec2(0.5), REF_SIZE - 0.5);
        lin = mix(lin, paintLayer(L_BG, qc, e).rgb, boxMask(qb, SEAL_C - 100.0, SEAL_C + 100.0, 14.0));
    }
    lin *= 1.0 + 0.028 * (valueNoise(q * 0.9) - 0.5) + 0.010 * (valueNoise(q * 0.02 + f * 0.05) - 0.5);
    lin *= 1.0 + 0.018 * lift;
    float inside = boxMask(q, vec2(0.0), REF_SIZE, 1.0);

    float streak = 0.5 + 0.5 * valueNoise(vec2((q.x + q.y) * 0.02, (q.x - q.y) * 0.22));
    vec3 sheen = srgbToLinear(vec3(0.24, 0.26, 0.32));
    float rake = exp(-pow((q.x * 0.8 + q.y * 0.6 - (-250.0 + 150.0 * (f - 26.0))) / 260.0, 2.0)) * ramp(f, 25.0, 27.0);

    float inkOut = 1.0 - 0.55 * ramp(f, 66.0, 77.0);                                  // the ink dries away ahead of the paper
    // ---- 兄: there from the first frame, still wet, drying ----
    vec4 inkR = paintLayer(L_INKR, q, e);
    inkR.rgb += sheen * streak * (0.10 + 0.55 * rake);                                // same ink black as p1 at the cut
    lin = over(lin, vec4(inkR.rgb, inkR.a * inside * inkOut));

    // ---- 示: written stroke by stroke ----
    float d[4]; float s[4]; float w[4];
    for (int i = 0; i < 4; i++) d[i] = strokeEval(SA[i], SN[i], q, s[i]);
    d[0] += 6.0 * max(dot(q - vec2(500.0, 330.0), vec2(0.268, 0.963)), 0.0);        // the dot ends at the gap above stroke 2
    w[0] = 88.0; w[1] = mix(92.0, 62.0, smoothstep(400.0, 620.0, s[1])); w[2] = 62.0; w[3] = 62.0;
    // fibre-feathered front: fine streaks along the paper grain, no large knife-cut lobes
    float nz = valueNoise(q * 0.03 + 3.0);
    float lead = 9.0 * valueNoise(q * 0.11) + 7.0 * valueNoise(q * vec2(0.45, 0.06)) + 6.0 * nz;
    float R0 = reveal(f, d, s, w, lead, nz);
    float Rb = reveal(f - 1.4, d, s, w, lead, nz);                                  // the bead: the last 1.4 f of the front
    float Rw = reveal(f - 4.4, d, s, w, lead, nz);                                  // fresh: darker, swollen (dries back in ~5 output frames)
    float Rg = reveal(f - 22.0, d, s, w, lead, nz);                                 // gloss: fades over ~25 output frames
    float bead = R0 - Rb, fresh = R0 - Rw, gloss = R0 - Rg;
    float inA = boxIn(q, vec2(280.0, 140.0), vec2(525.0, 330.0));
    float inB = boxIn(q, vec2(160.0, 310.0), vec2(342.0, 520.0));
    float inC = boxIn(q, vec2(322.0, 856.0), vec2(480.0, 985.0));
    float notSpl = 1.0 - max(inA, max(inB, inC));
    vec4 inkL = paintLayer(L_INKL, q, e);
    float sw = paintLayer(L_INKL, q, e + 7.0).a;                                    // the stroke's edge, softened outward
    float swell = max(inkL.a, smoothstep(0.08, 0.45, sw)) ;
    float aL = mix(inkL.a, swell, clamp(bead * 1.4 + 0.5 * fresh, 0.0, 1.0)) * R0;
    // wet ink is darker and glossier than dry: deep black with a few thin specular glints, drying back to the
    // stroke's own tone (its dry-brush texture comes back as it dries)
    vec3 lcol = inkL.rgb * (1.0 - 0.75 * clamp(fresh + 0.6 * bead, 0.0, 1.0)) * (1.0 - 0.25 * gloss);
    float glint = pow(0.5 + 0.5 * valueNoise(q * 0.012 + 4.0), 6.0) * (0.10 * gloss + 0.18 * fresh) + pow(streak, 3.0) * 0.5 * rake * gloss;
    lcol += sheen * glint;
    // feathered bleed at the stroke ends, creeping out once each stroke is down
    float bl = 0.0;
    for (int i = 0; i < 4; i++) {
        vec2 E0 = PTS[SA[i]], E1 = PTS[SA[i] + SN[i] - 1];
        float near = exp(-dot(q - E0, q - E0) / 9000.0) + exp(-dot(q - E1, q - E1) / 9000.0);
        bl = max(bl, min(near, 1.0) * ramp(f, T1[i], T1[i] + 24.0));
    }
    float bw = 2.0 + 9.0 * bl;
    float soft = paintLayer(L_INKL, q, e + bw).a;
    float fib = smoothstep(0.35, 0.75, valueNoise(q * vec2(0.35, 0.09)) * 0.6 + valueNoise(q * 0.5) * 0.4);
    float bleedA = max(soft - inkL.a, 0.0) * bl * fib * 0.5 * R0;
    lin = over(lin, vec4(inkL.rgb, bleedA * inside * notSpl * inkOut));
    lin = over(lin, vec4(lcol, aL * inside * notSpl * inkOut));

    // splatter: thrown from the tail flick (A), the heavy landing of stroke 2 (B), the end of the vertical (C)
    for (int k = 0; k < 3; k++) {
        vec2 O = k == 0 ? vec2(600.0, 268.0) : (k == 1 ? vec2(400.0, 480.0) : vec2(655.0, 1000.0));
        float t0 = k == 0 ? 4.6 : (k == 1 ? 6.6 : 20.5);
        float tau = f - t0;
        if (tau <= 0.0) continue;
        float kk = max(1.0 - exp(-tau * 1.4), 0.05);
        vec2 src = O + (q - O) / kk;
        float in_ = k == 0 ? boxIn(src, vec2(280.0, 140.0), vec2(525.0, 330.0)) : (k == 1 ? boxIn(src, vec2(160.0, 310.0), vec2(342.0, 520.0)) : boxIn(src, vec2(322.0, 856.0), vec2(480.0, 985.0)));
        if (in_ < 0.5) continue;
        vec4 sp = paintLayer(L_INKL, src, e / kk);
        sp.rgb *= 1.0 - 0.6 * exp(-tau / 4.0);                                        // lands wet (darker), dries back
        sp.rgb += sheen * pow(streak, 5.0) * (0.3 * exp(-tau / 8.0) + 0.5 * rake);
        lin = over(lin, vec4(sp.rgb, sp.a * inside * inkOut));
    }

    // ---- the stamp comes down from above: its soft shadow closes in, shrinks and sharpens in the last 3 f ----
    {
        float dn = ramp(f, 42.0, 45.0);
        float hs = 1.0 - dn;                                                              // height of the stamp
        vec2 sc = SEAL_C + vec2(18.0, 26.0) * hs;
        float bl2 = 9.0 + 26.0 * hs;
        float sd = sdBox2(q - sc, vec2(82.0 + 14.0 * hs)) - 6.0;
        float sh = 1.0 - smoothstep(-bl2, bl2, sd);
        float vis = ramp(f, 42.0, 43.5) * step(f, 45.0);
        lin *= 1.0 - vis * sh * (0.02 + 0.07 * dn * dn);
    }

    // ---- seal: hits at 45 at 108% with a small squash of ink, the red there all at once; settles to 100% ----
    if (g >= 0.0) {
        float sS = 1.0 + 0.08 * exp(-g / 1.1) * cos(g * 1.3);
        vec2 ps = SEAL_C + (q - SEAL_C) / sS;
        vec4 seal = paintLayer(L_SEAL, ps, e);
        seal.rgb *= mix(1.0, 0.80, exp(-g / 6.0));                                      // wet: deeper red, dries
        seal.rgb += vec3(0.16, 0.08, 0.07) * pow(streak, 4.0) * exp(-g / 8.0) + vec3(0.10, 0.05, 0.05) * rake;
        float squash = paintLayer(L_SEAL, ps, e + 4.0 + 3.0 * (1.0 - exp(-g / 2.0))).a;    // ink pressed out at the rim
        float dS = layerDist(L_SEAL, ps);
        lin *= 1.0 - 0.13 * exp(-g / 2.2) * (1.0 - smoothstep(0.0, 42.0, dS));        // the sheet dimples under the press
        lin = over(lin, vec4(seal.rgb, max(squash - seal.a, 0.0) * 0.35 * inkOut));
        lin = over(lin, vec4(seal.rgb, seal.a * inkOut));
    }

    // ---- petals: fall from the lens onto the sheet, flutter, land, rock, settle; stirred by a gust at 71 ----
    float gu = ramp(f, 70.5, 77.0); gu *= gu;
    vec2 pOff[4]; float pAng[4]; float pC[4]; float pSc[4]; float pH[4]; float pIn[4];
    for (int i = 0; i < 4; i++) {
        float u = clamp((f - PT0[i]) / PDUR[i], 0.0, 1.0);
        float tl = PT0[i] + PDUR[i];
        float h = pow(1.0 - u, 1.35);
        float ph = PPH[i] + u * POM[i];
        vec2 perp = vec2(-POUT[i].y, POUT[i].x);
        float land = jiggle(f, tl, 2.2 + 0.3 * float(i), 5.0);
        float sgn = (i == 1 || i == 2) ? -1.0 : 1.0;
        pOff[i] = POUT[i] * 700.0 * h + perp * 95.0 * h * (0.35 + 0.65 * h) * sin(ph)
                - POUT[i] * 20.0 * (1.0 - exp(-max(f - tl, 0.0) / 1.6)) * step(tl, f)     // slides on after landing
                + vec2(34.0 + 12.0 * float(i), -14.0 - 5.0 * float(i)) * gu;
        float th = 1.25 * cos(ph) * smoothstep(0.0, 0.25, h) + 0.55 * land + (0.5 + 0.12 * float(i)) * gu * sin(f * 0.9 + float(i));
        float cc = cos(th);
        pC[i] = (cc < 0.0 ? -1.0 : 1.0) * max(abs(cc), 0.16);
        pAng[i] = PSPIN[i] * h + 0.5 * sin(ph) * h + 0.11 * land + 0.22 * sgn * gu;
        pSc[i] = 1.0 + 1.15 * h + 0.07 * gu;
        pH[i] = h + 0.12 * gu;
        pIn[i] = smoothstep(0.0, 0.10, u) * step(PT0[i], f);
    }
    for (int i = 0; i < 4; i++) {                                                         // shadows on the sheet
        if (pIn[i] <= 0.0) continue;
        float h = pH[i];
        vec2 offS = pOff[i] + vec2(30.0, 42.0) * h + vec2(4.0, 6.0);                  // tight under the petal, closes in
        float scS = pSc[i] * (1.0 + 0.1 * h);
        if (length(q - PET[i] - offS) > 150.0 * scS) continue;
        float sh = 0.0, br = 1.5 + 14.0 * h;
        for (int k = 0; k < 3; k++) {
            vec2 o = br * vec2(cos(2.094 * float(k) + 0.5), sin(2.094 * float(k) + 0.5));
            vec2 pp = petalSrc(i, q + o, offS, pAng[i], pC[i], scS);
            sh += paintLayer(L_PETALS, pp, e + br).a * (1.0 - smoothstep(105.0, 125.0, length(pp - PET[i])));
        }
        lin *= 1.0 - (sh / 3.0) * pIn[i] * 0.16 * (1.0 - smoothstep(0.0, 0.45, h)) * inkOut;
    }
    for (int i = 0; i < 4; i++) {
        if (pIn[i] <= 0.0) continue;
        if (length(q - PET[i] - pOff[i]) > 150.0 * pSc[i]) continue;
        vec2 pp = petalSrc(i, q, pOff[i], pAng[i], pC[i], pSc[i]);
        float m = 1.0 - smoothstep(105.0, 125.0, length(pp - PET[i]));
        vec4 pet = paintLayer(L_PETALS, pp, e / pSc[i]);
        if (pC[i] < 0.0) pet.rgb = mix(pet.rgb, vec3(0.93, 0.80, 0.85), 0.45);            // the paler back
        pet.rgb *= 0.84 + 0.16 * abs(pC[i]);
        lin = over(lin, vec4(pet.rgb, pet.a * m * pIn[i] * inkOut));
    }

    // ---- out to white ----
    float wo = ramp(f, 68.8, 80.4);                                                    // output 120-134, eased
    lin = mix(lin, vec3(1.0), wo);
    return lin;
}
