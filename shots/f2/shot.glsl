// f2  Malevolent Shrine rises. See RIG.md. No person in this shot: the shrine is the creature.
// 0-27 it breaches the blood water (body first, the four skull pillars shoot up after it, each leaning out and
// swinging upright on its own spring), the pillars roar one after another (15, 18.5, 21.5, 24.5) and the centre
// skull slams down on 27 as the island seats: ripple ring. 27-54 everything breathes, drips and sways on its own
// clock. 54-71: single slashes flash at three depths (3-6 alive at once),
// each parting the picture along itself, shaking the shrine and kicking spray where it crosses the water; every skull
// screams at 54 and 63; negative impact frames sit on the five close hits. The reflection is the posed shrine itself.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.28

const float YW = 768.0;                 // water line in the key art
const float RISE = 790.0;               // how far down the shrine starts
const float RSC = 0.85;                 // reflection squash
const int NSL = 22;
// slash schedule: birth frame and depth (1 = close and thick, 0.5 = middle, 0 = far, hair-thin, behind the shrine).
// The five close hits are born 0.2 f before an output frame, which is the negative impact frame.
const float SL_T[22] = float[22](54.0, 54.2, 54.5, 55.3, 55.8, 56.6, 57.0, 57.4, 58.5, 59.6, 60.3, 61.4, 62.2, 63.0, 63.8, 64.3, 65.3, 66.4, 67.5, 68.7, 70.0, 70.9);
const float SL_Z[22] = float[22](0.5, 1.0, 0.0, 0.0, 0.5, 1.0, 0.0, 1.0, 0.5, 0.0, 0.5, 1.0, 0.0, 0.5, 1.0, 0.0, 0.5, 0.0, 0.5, 1.0, 0.0, 0.5);
const float NEG_T[5] = float[5](54.2, 56.6, 57.4, 61.4, 63.8);
// drip and sheet sources: eave tips, centre fangs, horn tips
const vec2 EM[10] = vec2[10](vec2(778.0, 82.0), vec2(1148.0, 78.0), vec2(610.0, 172.0), vec2(1315.0, 168.0), vec2(362.0, 318.0),
                             vec2(1560.0, 318.0), vec2(898.0, 560.0), vec2(1018.0, 560.0), vec2(498.0, 180.0), vec2(1422.0, 176.0));
const float EYP[4] = float[4](17.0, 23.0, 19.0, 29.0);           // each skull's eye heat-breath period on the hold
vec2 gShake = vec2(0.0);                                          // shrine shake from the slash hits (set in shot)

// ---- skull pillars: 0 = far left (small), 1 = left (tall), 2 = right (tall), 3 = far right (small) ----
const vec2  P_BASE[4] = vec2[4](vec2(375.0, 640.0), vec2(643.0, 600.0), vec2(1283.0, 598.0), vec2(1547.0, 640.0));
const float P_BSOFT[4] = float[4](50.0, 70.0, 70.0, 50.0);
const vec2  P_NECK[4] = vec2[4](vec2(373.0, 592.0), vec2(645.0, 512.0), vec2(1283.0, 510.0), vec2(1548.0, 592.0));
const float P_YT[4] = float[4](580.0, 490.0, 485.0, 578.0);      // mouth cavity band: below the upper fang tips ..
const float P_YB[4] = float[4](615.0, 545.0, 540.0, 612.0);      // .. above the lower fang tips
const vec2  P_HEAD[4] = vec2[4](vec2(372.0, 500.0), vec2(650.0, 380.0), vec2(1275.0, 380.0), vec2(1548.0, 500.0));
const float P_HLINE[4] = float[4](462.0, 332.0, 332.0, 460.0);   // horns start above this line
const float P_SGN[4] = float[4](-1.0, -1.0, 1.0, 1.0);
const float T0[4] = float[4](12.0, 9.0, 11.0, 14.0);             // swings upright from here
const float T1[4] = float[4](21.5, 15.0, 18.5, 24.5);            // first roar
const float D54[4] = float[4](2.0, 0.8, 1.3, 2.6);               // the scream reaches each one this late after 54
const float D63[4] = float[4](1.5, 0.5, 2.2, 0.9);
const float LAGA[4] = float[4](70.0, 150.0, 100.0, 190.0);       // how far behind the body it breaches
const float LAGS[4] = float[4](5.0, 4.0, 6.0, 7.0);
const float LAGE[4] = float[4](12.5, 13.5, 13.0, 14.0);
const float SPHZ[4] = float[4](1.5, 1.1, 1.3, 1.7);
const float SPDAMP[4] = float[4](4.0, 3.2, 3.6, 4.5);
const float LEAN0[4] = float[4](-0.05, -0.06, 0.05, 0.06);
const float KROAR[4] = float[4](0.020, -0.025, 0.020, -0.018);
const float K54[4] = float[4](-0.030, -0.035, 0.035, 0.030);
const vec2  P_EYE[4] = vec2[4](vec2(377.0, 487.0), vec2(637.0, 364.0), vec2(1285.0, 364.0), vec2(1542.0, 490.0));   // between the two sockets
const vec2  P_EYR[4] = vec2[4](vec2(30.0, 16.0), vec2(48.0, 22.0), vec2(46.0, 22.0), vec2(30.0, 16.0));
const float BRP[4] = float[4](31.0, 37.0, 26.0, 41.0);           // each pillar breathes on its own clock (frames)

// loose skulls on the bone heap: they settle after the island seats, and jump when the cuts land
const vec2  H_C[5] = vec2[5](vec2(430.0, 705.0), vec2(205.0, 708.0), vec2(1488.0, 705.0), vec2(1712.0, 708.0), vec2(622.0, 738.0));
const vec2  H_R[5] = vec2[5](vec2(62.0, 40.0), vec2(46.0, 32.0), vec2(62.0, 40.0), vec2(46.0, 32.0), vec2(48.0, 28.0));
const float H_T[5] = float[5](28.5, 31.0, 30.0, 34.5, 39.0);

// pure vertical travel: up out of the water by 23, a few pixels past its rest height at 24, sunk back by 27
float Dof(float f) { float u = clamp(f / 23.0, 0.0, 1.0); return RISE * pow(1.0 - u, 2.3) - 9.0 * bump(f, 20.5, 6.5); }
// the frame an emitter point clears the surface (ignores the small overshoot)
float clearF(float y) { return 23.0 * (1.0 - pow(clamp((YW - y) / RISE, 0.0, 1.0), 1.0 / 2.3)); }

float segDist(vec2 p, vec2 a, vec2 b, out float s) {
    vec2 ab = b - a;
    s = clamp(dot(p - a, ab) / max(dot(ab, ab), 1e-4), 0.0, 1.0);
    return length(p - a - ab * s);
}

float lagF(int i, float f) { return LAGA[i] * (1.0 - ramp(f, LAGS[i], LAGE[i])); }

// mouth opening in pixels of skull lift: clenched under water, a roar with overshoot, breathing, a clench before 54, the scream
float gapeF(int i, float f) {
    float fi = float(i);
    float band = P_YB[i] - P_YT[i];
    float k = band / 55.0;
    float a = T1[i];
    float g = -20.0 + 52.0 * snap(f, a, 5.0) - 28.0 * ramp(f, a + 5.0, a + 16.0);
    if (i == 2) g += 20.0 * bump(f, a + 7.0, 5.0);                                             // right: barks twice
    if (i == 3) g += 9.0 * sin((f - a) * 2.4) * exp(-max(f - a, 0.0) / 6.0) * step(a, f);      // far right: chatters
    if (i == 0) g += 14.0 * (ramp(f, a + 3.0, a + 6.0) - ramp(f, a + 14.0, a + 22.0));         // far left: holds a howl
    g += 10.0 * (valueNoise(vec2(f * 0.13 + 17.0 * fi, 3.1 * fi + 0.7)) - 0.5) * ramp(f, a + 8.0, a + 16.0);
    g += 9.0 * jiggle(f, 27.4 + 0.9 * fi, 1.5 + 0.2 * fi, 3.0);                                  // jaw settles after the island seats
    float bph = (f + 5.0 * fi) / (0.8 * BRP[i]);
    g += 6.0 * (sin(6.2832 * bph) + 0.4 * sin(12.566 * bph + 2.0)) * ramp(f, 29.0, 34.0) * (1.0 - ramp(f, 45.0, 47.0));
    float h = 54.0 + D54[i];
    g -= 18.0 * ramp(f, 46.0 + 0.5 * fi, h - 0.5) * (1.0 - step(h, f));
    g += step(h, f) * 36.0 * exp(-max(f - h, 0.0) / 9.0) + 8.0 * jiggle(f, h, 3.2, 5.0);
    float h2 = 63.0 + D63[i];
    g += step(h2, f) * 20.0 * exp(-max(f - h2, 0.0) / 5.0);
    return clamp(g * k, -0.6 * band, 0.8 * band);
}
float leanF(int i, float f) {
    float fi = float(i);
    float l = LEAN0[i] * (1.0 - spring(f, T0[i], SPHZ[i], SPDAMP[i]));
    l += 0.034 * (valueNoise(vec2(f * (0.07 + 0.012 * fi) + 9.0 * fi, 1.7 + fi)) - 0.5) * (0.4 + 0.6 * ramp(f, 26.0, 34.0));
    l += KROAR[i] * jiggle(f, T1[i], 1.8, 4.0);
    l += K54[i] * jiggle(f, 54.0 + D54[i], 1.6, 3.5);
    l += 0.5 * K54[i] * jiggle(f, 63.0 + D63[i], 2.0, 4.5);
    return l;
}
float tiltF(int i, float f) {       // the skull on its neck: answers the trunk late, shakes when it roars
    return -0.7 * leanF(i, f - 3.0) + P_SGN[i] * (0.05 * jiggle(f, T1[i] + 1.0, 3.4, 6.0) + 0.06 * jiggle(f, 54.5 + D54[i], 3.6, 5.5)
           + 0.035 * jiggle(f, 63.5 + D63[i], 3.8, 6.0));
}
float hornF(int i, float f) {       // horns whip after the head stops
    return 0.8 * (tiltF(i, f - 2.5) - tiltF(i, f)) + 0.05 * jiggle(f, T1[i] + 2.0, 4.2, 5.0) + 0.05 * jiggle(f, 55.5 + D54[i], 4.2, 5.0);
}

// Mouth: the upper jaw lifts by d. The gap it uncovers is filled with the drawn throat itself at 1:1 (mirrored back
// and forth through the top of the cavity band), so teeth rows and throat striations stay drawn at every opening.
// A clench (d < 0) compresses the band.
vec2 gape(vec2 p, float yT, float yB, float d) {
    float y = p.y;
    if (d >= 0.0) {
        if (y < yT - d) y += d;
        else if (y < yT) { float B = 0.55 * (yB - yT); float m = mod(yT - y, 2.0 * B); y = yT + (m < B ? m : 2.0 * B - m); }
    } else {
        if (y < yT - d) y += d;
        else if (y < yB) y = yB - (yB - y) * (yB - yT) / max(yB - yT + d, 1.0);
    }
    return vec2(p.x, y);
}

vec4 ov4(vec4 dst, vec4 src) {
    float a = src.a + dst.a * (1.0 - src.a);
    return vec4((src.rgb * src.a + dst.rgb * dst.a * (1.0 - src.a)) / max(a, 1e-4), a);
}

float blob(vec2 p, vec2 c, vec2 r) { vec2 u = (p - c) / r; return exp(-dot(u, u)); }

// centre skull pose
float cLiftF(float f) {
    float l = 12.0 * ramp(f, 19.0, 26.0) * (1.0 - step(27.0, f));
    l -= step(27.0, f) * 9.0 * exp(-max(f - 27.0, 0.0) / 4.0) * cos(max(f - 27.0, 0.0) * 0.9);
    l += 6.0 * (valueNoise(vec2(f * 0.09, 40.0)) - 0.5) * ramp(f, 30.0, 38.0);
    l += 10.0 * ramp(f, 46.0, 53.5) * (1.0 - step(54.0, f));
    l -= step(54.0, f) * 7.0 * exp(-max(f - 54.0, 0.0) / 4.0) * cos(max(f - 54.0, 0.0) * 1.1);
    return l;
}
float cNodF(float f) {
    return 0.03 * (valueNoise(vec2(f * 0.07, 11.0)) - 0.5) + 0.035 * jiggle(f, 27.5, 2.6, 5.0) - 0.02 * ramp(f, 47.0, 53.5) * (1.0 - step(54.0, f))
         + 0.045 * jiggle(f, 54.0, 3.0, 4.5) - 0.03 * jiggle(f, 63.0, 3.2, 5.0);
}

// The shrine as it stands in the frame at reference position q (above the water): every part posed.
vec4 shrineAt(vec2 q, float e, float f, float t, float D) {
    // body frame: risen by D, and the whole mass squashes onto the water when it seats and when the cuts land
    float jg = jiggle(f, 27.0, 1.8, 4.5) + 0.6 * jiggle(f, 54.0, 2.4, 5.0) + 0.4 * jiggle(f, 63.0, 2.6, 5.5);
    vec2 ps = vec2(q.x, q.y - D) - gShake;
    ps = stretch(ps, vec2(960.0, YW), vec2(1.0 + 0.008 * jg, 1.0 - 0.016 * jg), 1.0);
    if (ps.y < 0.0 || ps.y > YW + 1.0) return vec4(0.0);
    vec4 res = vec4(0.0);

    // ---- back: pagoda, rib cage, gate, bone island. The ribs breathe; the spire whips. ----
    float br = 0.010 * sin(f * 0.21 + 0.6 * sin(f * 0.083)) * ramp(f, 24.0, 34.0) + 0.022 * ramp(f, 45.0, 53.5) * (1.0 - step(54.0, f))
             - step(54.0, f) * 0.02 * exp(-max(f - 54.0, 0.0) / 5.0) * cos(max(f - 54.0, 0.0) * 0.7) + 0.012 * jiggle(f, 27.0, 2.0, 4.0);
    float ribM = ellipseMask(ps, vec2(960.0, 560.0), vec2(500.0, 250.0), 180.0) * (1.0 - smoothstep(590.0, 680.0, ps.y));
    vec2 pb = stretch(ps, vec2(960.0, 655.0), vec2(1.0 + br), ribM);
    float spA = 0.10 * jiggle(f, 27.0, 2.2, 3.5) + 0.08 * jiggle(f, 54.3, 2.5, 4.0) + 0.05 * jiggle(f, 63.2, 2.8, 4.5) + 0.02 * (valueNoise(vec2(f * 0.1, 77.0)) - 0.5)
              + 0.05 * (1.0 - spring(f, 4.0, 1.4, 3.0));
    pb = sway(pb, vec2(960.0, 128.0), 120.0, spA, boxMask(ps, vec2(925.0, -40.0), vec2(995.0, 118.0), 24.0));
    for (int k = 0; k < 5; k++) {
        float w = ellipseMask(pb, H_C[k], H_R[k], 16.0);
        if (w <= 0.0) continue;
        float st = spring(f, H_T[k], 2.4 + 0.3 * float(k), 5.0);
        float kick = jiggle(f, 54.6 + 0.4 * float(k), 3.0, 5.0) + 0.6 * jiggle(f, 63.4 + 0.3 * float(k), 3.2, 5.5);
        float sg = (H_C[k].x < 960.0) ? -1.0 : 1.0;
        pb = turn(pb, H_C[k] + vec2(0.0, H_R[k].y * 0.6), sg * (0.045 * (1.0 - st) * step(20.0, f) + 0.05 * kick), w);   // tipped while it lands, rocks flat
        pb.y += w * (4.0 * (1.0 - st) * step(20.0, f) + 3.0 * kick);
    }
    vec4 back = paintLayer(L_BACK, pb, e);
    // the paint the back carries under the two tall pillars is only shown once they stand in front of it
    float wL = mix(40.0, -3.0, clamp(lagF(1, f) / 20.0, 0.0, 1.0)), wR = mix(40.0, -3.0, clamp(lagF(2, f) / 20.0, 0.0, 1.0));
    back.a *= (1.0 - smoothstep(wL, wL + 2.0, -layerDist(L_PILL, ps))) * (1.0 - smoothstep(wR, wR + 2.0, -layerDist(L_PILR, ps)));
    res = ov4(res, back);

    // ---- four skull pillars ----
    for (int i = 0; i < 4; i++) {
        if (abs(ps.x - P_BASE[i].x) > 190.0) continue;
        float cut = i == 1 ? mix(640.0, 656.0, clamp((ps.x - 579.0) / 123.0, 0.0, 1.0)) : (i == 2 ? mix(637.0, 660.0, clamp((ps.x - 1222.0) / 126.0, 0.0, 1.0)) : 668.0);
        if (ps.y > cut + 1.0) continue;                       // it stands behind the bone heap
        float g = gapeF(i, f);
        float fi = float(i);
        vec2 p = vec2(ps.x, ps.y - lagF(i, f));
        float bph = (f + 7.0 * float(i)) / BRP[i];
        float brth = (sin(6.2832 * bph) + 0.35 * sin(12.566 * bph + 1.0)) * ramp(f, T1[i] + 6.0, T1[i] + 14.0);
        p = stretch(p, P_BASE[i], vec2(1.0 - 0.004 * brth, 1.0 + 0.009 * brth), 1.0);
        p = bend(p, P_BASE[i], vec2(0.0, -1.0), leanF(i, f), P_BSOFT[i]);
        p = bend(p, P_NECK[i], vec2(0.0, -1.0), tiltF(i, f), 56.0);
        float gy = p.y;
        p = gape(p, P_YT[i], P_YB[i], g);
        float throat = g > 1.0 ? sin(3.14159 * clamp((P_YT[i] - gy) / g, 0.0, 1.0)) : 0.0;     // depth shading of the uncovered throat, soft at both ends
        p = sway(p, P_HEAD[i], 200.0, hornF(i, f), 1.0 - smoothstep(P_HLINE[i] - 24.0, P_HLINE[i] + 8.0, p.y));
        vec2 mc = vec2(P_NECK[i].x, 0.5 * (P_YT[i] + P_YB[i]));
        float mM = ellipseMask(p, mc, vec2(27.0, 0.8 * (P_YB[i] - P_YT[i]) + 16.0), 14.0);
        p.x += (1.5 + 0.12 * max(g, 0.0)) * sin(p.y * 0.09 - f * 1.9 + float(i) * 2.0) * mM;       // the tongue ripples
        vec4 pil = paintLayer(L_PILLL + i, p, e);
        if (pil.a > 0.0) {
            vec3 blood = srgbToLinear(vec3(0.80, 0.10, 0.11));
            float roar = clamp(g / 30.0, 0.0, 1.4);
            float pulse = 0.5 + 0.5 * sin(t * 4.2 + float(i) * 1.7);
            pil.rgb *= 1.0 - 0.30 * throat * ellipseMask(p, mc, vec2(24.0, 60.0), 14.0);                  // the uncovered throat is deeper
            pil.rgb += blood * blob(p, mc + vec2(0.0, 10.0), vec2(22.0, 40.0)) * (0.05 + 0.08 * pulse * step(T1[i], f) + 0.22 * roar);
            float ign = ramp(f, T1[i] - 3.0, T1[i] + 1.0) * (0.55 + 0.3 * valueNoise(vec2(f * 0.45 + 3.0 * float(i), 9.0)))
                      + 1.6 * step(54.0 + D54[i], f) * exp(-max(f - 54.0 - D54[i], 0.0) / 6.0) + 0.9 * step(63.0 + D63[i], f) * exp(-max(f - 63.0 - D63[i], 0.0) / 5.0);
            ign *= 1.0 + 0.5 * sin(6.2832 * f / EYP[i] + 2.1 * float(i)) * ramp(f, 27.0, 32.0) * (1.0 - ramp(f, 53.0, 54.0));   // heat-breath, out of phase
            float sock = ellipseMask(p, P_EYE[i], P_EYR[i], 10.0) * (1.0 - smoothstep(0.03, 0.16, luminance(pil.rgb)));
            pil.rgb = mix(pil.rgb, mix(srgbToLinear(vec3(0.75, 0.06, 0.06)), srgbToLinear(vec3(1.0, 0.38, 0.17)), clamp(ign - 1.0, 0.0, 1.0)), sock * clamp(ign, 0.0, 1.0));
            // runnels: blood crawls out of the lower jaw and down the trunk on the hold, two threads per pillar
            for (int r = 0; r < 2; r++) {
                float fr = float(r);
                float per = 13.0 + 3.0 * fi + 2.0 * fr;
                float st0 = 27.0 + 2.5 * fi + 4.0 * fr;
                float n = floor(max(f - st0, 0.0) / per);
                float born = st0 + n * per;
                float age = f - born;
                if (f < st0 || born > 62.0) continue;
                float xr = P_NECK[i].x + (fr < 0.5 ? -1.0 : 1.0) * (6.0 + 4.0 * hash11(fi * 7.0 + fr + 3.0 * n)) * (P_YB[i] - P_YT[i]) / 55.0;
                float y0 = P_YB[i] + 6.0;
                float head = y0 + age * (4.0 + 2.0 * hash11(fi * 5.0 + fr * 3.0 + n));
                float xx = abs(p.x - xr - 1.2 * sin(p.y * 0.08 + fi + fr));
                float len = 1.0 - smoothstep(head - 1.0, head + 1.5, p.y);
                float trail = step(y0, p.y) * len * (1.0 - smoothstep(0.9, 1.6, xx)) * exp(-max(head - p.y, 0.0) / 55.0) * (1.0 - ramp(age, per - 3.0, per));
                float bead = 1.0 - smoothstep(1.6, 2.6, length(vec2(p.x - xr, (p.y - head + 1.0) * 0.8)));
                float rv = clamp(max(trail, bead * step(y0, head)) * step(p.y, cut - 4.0), 0.0, 1.0);
                pil.rgb = mix(pil.rgb, srgbToLinear(vec3(0.42, 0.03, 0.04)), rv * 0.9);
                pil.rgb = mix(pil.rgb, srgbToLinear(vec3(0.95, 0.55, 0.50)), bead * rv * 0.5 * step(p.x, xr));
            }
            pil.a *= 1.0 - smoothstep(cut - 1.0, cut + 1.0, ps.y);
            res = ov4(res, pil);
        }
    }

    // ---- centre skull: hangs on the rib cage, lifts, slams, lunges ----
    if (abs(ps.x - 960.0) < 150.0 && ps.y > 200.0 && ps.y < 600.0) {
        float punch = 1.0 + 0.07 * step(54.0, f) * exp(-max(f - 54.0, 0.0) / 6.0) + 0.04 * step(63.0, f) * exp(-max(f - 63.0, 0.0) / 5.0)
                    + 0.03 * step(27.0, f) * exp(-max(f - 27.0, 0.0) / 5.0);
        vec2 p = vec2(ps.x, ps.y + cLiftF(f));
        p = turn(p, vec2(958.0, 335.0), cNodF(f), 1.0);
        p = stretch(p, vec2(958.0, 400.0), vec2(punch), 1.0);
        // the fangs drop open below the tooth line
        float fg = 0.05 * ramp(f, 24.0, 27.0) + 0.09 * step(54.0, f) * exp(-max(f - 54.0, 0.0) / 8.0) + 0.02 * sin(f * 0.21 + 0.6 * sin(f * 0.083));
        p = stretch(p, vec2(958.0, 440.0), vec2(1.0, 1.0 + fg), smoothstep(440.0, 470.0, p.y));
        vec4 cs = paintLayer(L_CSKULL, p, e);
        if (cs.a > 0.0) {
            // the sockets catch fire before it moves
            float ign = ramp(f, 20.0, 25.0);
            float ember = ign * (0.55 + 0.25 * sin(t * 5.0) + 0.2 * valueNoise(vec2(f * 0.5, 5.0))) + 2.2 * step(54.0, f) * exp(-max(f - 54.0, 0.0) / 6.0)
                        + 1.2 * step(27.0, f) * exp(-max(f - 27.0, 0.0) / 5.0) + 1.0 * step(63.0, f) * exp(-max(f - 63.0, 0.0) / 5.0)
                        + 0.35 * sin(6.2832 * f / 21.0 + 0.8) * ramp(f, 28.0, 33.0) * (1.0 - step(54.0, f));
            float so = blob(p, vec2(912.0, 367.0), vec2(10.0, 6.5)) + blob(p, vec2(1006.0, 367.0), vec2(10.0, 6.5));
            cs.rgb = mix(cs.rgb, mix(srgbToLinear(vec3(0.80, 0.07, 0.07)), srgbToLinear(vec3(1.0, 0.36, 0.16)), clamp(ember - 1.0, 0.0, 1.0)), clamp(so * 1.3, 0.0, 1.0) * clamp(ember, 0.0, 1.0));
            res = ov4(res, cs);
        }
    }
    // the dark of the great mouth smoulders
    res.rgb += srgbToLinear(vec3(0.80, 0.10, 0.11)) * blob(ps, vec2(958.0, 500.0), vec2(50.0, 46.0)) * res.a
             * (0.10 + 0.14 * (0.5 + 0.5 * sin(t * 4.2)) * step(27.0, f) + 0.8 * step(54.0, f) * exp(-max(f - 54.0, 0.0) / 5.0));
    return res;
}

// water ring born along a front of half-width hw (0 = a point): crest brightness (x) and displacement (y).
// The front is ragged (noise on the radius) so no crest is a ruled line.
vec2 ringW(vec2 q, float x0, float hw, float a, float f, float speed, float life, float wid) {
    float age = f - a;
    if (age <= 0.0) return vec2(0.0);
    float rr = length(vec2(max(abs(q.x - x0) - hw, 0.0), (q.y - 774.0) * 5.2));
    rr += 26.0 * (valueNoise(vec2(q.x * 0.006 + a, age * 0.08)) - 0.5) * min(age / 4.0, 1.0);
    float x = rr - speed * age;
    float amp = exp(-age / life) * (1.0 - exp(-age * 1.5));
    return amp * vec2(exp(-x * x / wid), exp(-x * x / (wid * 5.0)) * cos(x * 0.11));
}
vec2 ringAt(vec2 q, float x0, float a, float f, float speed, float life) { return ringW(q, x0, 0.0, a, f, speed, life, 130.0); }

vec2 mirrorRef(vec2 p) { p = abs(p); p = REF_SIZE - abs(REF_SIZE - p); return clamp(p, vec2(0.5), REF_SIZE - 0.5); }

// One slash: a finite segment a..b in reference space, born at SL_T, drawn across in half a frame. z = depth.
void slashGeo(int i, out vec2 a, out vec2 b, out vec2 dir, out float z, out float tb) {
    float fi = float(i);
    tb = SL_T[i]; z = SL_Z[i];
    vec3 h = hash32(vec2(fi * 13.0 + 1.0, fi * 7.0 + 5.0));
    vec2 mid = vec2(960.0, 470.0) + (h.xy - 0.5) * mix(vec2(1500.0, 800.0), vec2(900.0, 520.0), z);
    float ang = (h.z - 0.5) * 2.2 + (hash11(fi * 3.0 + 2.0) > 0.5 ? 0.0 : 3.14159) + 0.35 * fi;
    dir = vec2(cos(ang), sin(ang));
    float L = mix(260.0, 820.0, z) * (0.7 + 0.6 * hash11(fi * 11.0 + 4.0));
    a = mid - dir * L; b = mid + dir * L;
}
// brightness of a slash at age: a flash (1-2 frames) that vanishes; width flares while it is hot
float slashFlash(float age) { return age < 0.0 ? 0.0 : exp(-max(age - 0.45, 0.0) / 0.55); }

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- beats ----
    float u = clamp(f / 27.0, 0.0, 1.0);
    float D = Dof(f);
    float vel = step(f, 27.0) * pow(1.0 - u, 1.3);             // 1 at the start of the rise, 0 when seated
    float seat = step(27.0, f) * exp(-max(f - 27.0, 0.0) / 4.0);
    float cut = step(54.0, f);
    // every close or middle slash hits: camera kick, and the shrine shakes for 2-3 frames and settles
    float hit = 0.0;
    gShake = vec2(0.0);
    if (f >= 53.5) {
        for (int i = 0; i < NSL; i++) {
            if (SL_Z[i] < 0.3 || f < SL_T[i]) continue;
            vec2 a, b, dir; float z, tb;
            slashGeo(i, a, b, dir, z, tb);
            hit += z * exp(-(f - tb) / 2.5);
            gShake += vec2(-dir.y, dir.x) * mix(2.0, 6.0, z) * jiggle(f, tb, 5.5, 9.0);
        }
    }
    float roars = 0.0;
    for (int i = 0; i < 4; i++) roars += step(T1[i], f) * exp(-max(f - T1[i], 0.0) / 3.0);

    // ---- camera: framing locked through the rise (no zoom), a slight tilt up with the spire, then a slow creep in ----
    float pull = ramp(f, 0.0, 24.0);
    float push = ramp(f, 27.0, 72.0);
    vec2 c = vec2(960.0, mix(mix(574.0, 541.0, pull), 512.0, push));
    float vh = mix(1000.0, 920.0, push);
    c.y -= 14.0 * bump(f, 4.0, 18.0);                                           // the eye follows the spire up, then lets go
    c += vec2(7.0 * fbm(vec2(t * 0.45, 1.0), 2), 4.0 * fbm(vec2(t * 0.5, 7.0), 2)) * (0.4 + 0.6 * push);   // hand-held drift
    vh *= 1.0 - 0.012 * min(hit, 1.5) - 0.012 * seat;
    float shk = 2.2 * vel + 5.0 * seat + 3.0 * min(hit, 1.5) + 1.6 * roars;
    c += shk * vec2(sin(f * 2.3) * 0.6, cos(f * 3.1));
    float roll = 0.004 * sin(f * 1.9) * min(hit, 1.5) + 0.003 * fbm(vec2(t * 0.3, 13.0), 2);
    float e;
    vec2 q0 = camera(fragCoord, c, vh, roll, e);
    vec2 q = q0;

    // ---- every slash parts the picture along itself: the far side slides a few pixels along the line, near the
    // line only and within its length, then creeps back ----
    if (f >= 53.5) {
        for (int i = 0; i < NSL; i++) {
            if (f < SL_T[i]) continue;
            vec2 a, b, dir; float z, tb;
            slashGeo(i, a, b, dir, z, tb);
            float age = f - tb;
            if (age > 9.0) continue;
            vec2 ab = b - a; float L2 = max(dot(ab, ab), 1.0);
            float s = dot(q0 - a, ab) / L2;
            float sd = dot(q0 - a, vec2(-dir.y, dir.x));
            float inside = smoothstep(-0.05, 0.12, s) * (1.0 - smoothstep(0.88, 1.05, s));
            float amp = mix(1.5, 9.0, z) * ramp(age, 0.0, 0.5) * exp(-age / 3.0);
            q += dir * (sd > 0.0 ? 1.0 : -1.0) * amp * inside * exp(-abs(sd) / mix(50.0, 220.0, z));
        }
    }
    q = clamp(q, vec2(0.5), REF_SIZE - 0.5);

    float water = smoothstep(YW - 1.0, YW + 1.0, q.y);
    float depth = max(q.y - YW, 0.0);
    float above = max(YW - q.y, 0.0);

    // ---- rings: the rising swell (2), the island seats (27: one heavy ring born along the whole base, two weaker
    // after), each pillar's breach and roar, the cuts landing (54, 63) ----
    vec2 rg = ringW(q, 960.0, 120.0, 1.5, f, 52.0, 16.0, 700.0) + 0.6 * ringW(q, 960.0, 300.0, 6.0, f, 46.0, 12.0, 500.0);
    rg += 0.55 * ringW(q, 960.0, 800.0, 30.5, f, 70.0, 11.0, 600.0)
        + 0.35 * ringW(q, 960.0, 800.0, 35.0, f, 64.0, 9.0, 400.0);
    for (int i = 0; i < 4; i++) rg += 0.5 * ringAt(q, P_BASE[i].x, T1[i] + 1.0, f, 22.0, 9.0) + 0.45 * ringW(q, P_BASE[i].x, 40.0, LAGS[i] + 1.0, f, 30.0, 9.0, 250.0);
    rg += 0.8 * ringW(q, 960.0, 800.0, 54.5, f, 70.0, 11.0, 500.0) + 0.5 * ringW(q, 960.0, 800.0, 63.5, f, 70.0, 9.0, 400.0);
    // sheets of water that ran off the eaves and horns land 3-6 frames after each tip clears the surface
    for (int k = 0; k < 10; k++) {
        if (k == 6 || k == 7) continue;
        float tl = clearF(EM[k].y) + 3.5 + 2.5 * hash11(float(k) * 7.0 + 1.0);
        rg += 0.45 * ringAt(q, EM[k].x, tl, f, 20.0, 6.0);
    }
    // a slash that crosses the water line kicks a ripple there
    if (f >= 53.5) {
        for (int i = 0; i < NSL; i++) {
            if (SL_Z[i] < 0.3 || f < SL_T[i]) continue;
            vec2 a, b, dir; float z, tb;
            slashGeo(i, a, b, dir, z, tb);
            if ((a.y - YW) * (b.y - YW) > 0.0 || abs(dir.y) < 0.05) continue;
            float xi = a.x + (YW - a.y) * dir.x / dir.y;
            rg += mix(0.4, 0.8, z) * ringAt(q, xi, tb + 0.2, f, 26.0, 6.0);
        }
    }
    // the great ring of the seat (27): a crest with a highlight and a dark trough behind it, spreading out from the
    // whole base, thinning and fading over about 15 frames; it bends the reflection as it passes
    float trough = 0.0;
    {
        float age = f - 27.0;
        if (age > 0.0 && age < 18.0) {
            float rr = length(vec2(max(abs(q.x - 960.0) - 430.0, 0.0), (q.y - 772.0) * 5.2));
            rr += 22.0 * (valueNoise(vec2(q.x * 0.006 + 27.0, age * 0.08)) - 0.5) * min(age / 3.0, 1.0);
            float x = rr - (14.0 + 78.0 * age);
            float fade = exp(-age / 7.5) * (1.0 - exp(-age * 2.0));
            float th = mix(1.0, 0.4, age / 18.0);
            float cr = fade * exp(-x * x / (2.0 * 30.0 * 30.0 * th * th));
            float tr = fade * exp(-(x + 85.0 * th + 15.0) * (x + 85.0 * th + 15.0) / (2.0 * 42.0 * 42.0 * th * th));
            rg += vec2(1.25 * cr, 1.1 * (cr - tr));
            trough = tr;
        }
    }
    float ringL = rg.x * water, ringD = rg.y * water;

    // ---- sky, far plane: it moves less than the shrine with the camera, its cloud bands shear past each other,
    // and while the shrine rises the whole sky is dragged in toward it ----
    vec2 c0 = vec2(960.0, 541.0);
    float wy = 1.0 - smoothstep(560.0, 735.0, q.y);
    vec2 qs = q - 0.35 * (c - c0) * wy;
    qs = c + (qs - c) * mix(1.0, pow(1056.0 / vh, 0.4), wy);
    float pullIn = 0.075 * ramp(f, 0.0, 28.0) + 0.025 * ramp(f, 28.0, 72.0) + 0.01 * min(hit, 1.5);
    vec2 CC = vec2(960.0, 520.0);
    qs = mix(qs, CC + (qs - CC) * (1.0 + pullIn), wy);
    vec2 pb = qs;
    float band = 0.55 + 0.45 * sin(qs.y * 0.011 + 1.3) + 0.35 * fbm(vec2(qs.y * 0.006, 3.0), 2);
    pb.x += (6.0 + 44.0 * band * band) * (t - 1.5) * wy;                        // bands at different depths: strong parallax
    pb.x += 10.0 * (fbm(vec2(qs.y * 0.008 + t * 0.22, qs.x * 0.003 - t * 0.1), 2) - 0.5) * wy;
    pb.y += (4.0 * sin(qs.x * 0.006 + t * 1.3 + band * 4.0) + 12.0 * (fbm(vec2(qs.x * 0.004 - t * 0.3, qs.y * 0.01 + t * 0.12), 3) - 0.5)) * wy;   // the cloud shapes boil and change
    float lap = (valueNoise(vec2(q.x * 0.009 + t * 0.4, q.y * 0.07 - t * 1.6)) - 0.5) * 2.0 + 0.4 * sin(q.y * 0.11 - t * 3.0 + q.x * 0.003);
    float agit = 1.0 + 1.2 * vel + 2.0 * seat + 1.2 * roars + 1.0 * min(hit, 1.5);
    vec2 wob = vec2((0.7 + 0.007 * depth) * lap * agit + 9.0 * ringD, 15.0 * ringD) * water;
    pb += wob;
    vec3 lin = paintLayer(L_BG, mirrorRef(pb), e).rgb;

    // under the shrine and its painted reflection the plate has no paint: brush in ink cloud and calm water there
    float hidS = (1.0 - smoothstep(14.0, 44.0, layerDist(L_HULL, mirrorRef(pb)))) * (1.0 - water);     // also covers the plate's blur halo
    float hidR = (1.0 - smoothstep(-30.0, 40.0, layerDist(L_REFL, q))) * water;
    if (hidS > 0.0) {
        vec2 sq = vec2((qs.x - 960.0) * 0.0034 + (t - 1.5) * 0.05, qs.y * 0.0105 - abs(qs.x - 960.0) * 0.0032);
        float n = fbm(sq + 0.35 * vec2(fbm(sq * 2.3 + 5.0, 3), 0.0), 5) + 0.10 * fbm(qs * 0.05, 3);
        float ink = smoothstep(0.245, 0.258, n) * (1.0 - smoothstep(600.0, 760.0, q.y) * 0.6);   // hard-edged ink, like the painted clouds
        float wash = 0.5 + 0.5 * fbm(qs * 0.006 + 20.0, 3);
        vec3 sky = mix(srgbToLinear(vec3(0.60, 0.07, 0.10)), srgbToLinear(vec3(0.78, 0.13, 0.15)), wash);
        sky = mix(sky, srgbToLinear(vec3(0.035, 0.0, 0.005)), ink);
        lin = mix(lin, sky, hidS);
    }
    if (hidR > 0.0) {
        // drawn water: a flat mid red, darker further out, with clear horizontal ripple strokes (dark lines and a few
        // pale highlights) that taper at both ends and slide along their rows
        float dy = depth + 8.0 * ringD;
        vec3 wtr = mix(srgbToLinear(vec3(0.44, 0.04, 0.06)), srgbToLinear(vec3(0.24, 0.015, 0.025)), smoothstep(10.0, 260.0, depth));
        float rowH = 4.5 + 0.05 * depth;
        float row = floor(dy / rowH), fy = fract(dy / rowH);
        float hr = hash11(row * 17.0 + 3.0);
        float segL = 40.0 + 0.7 * depth + 90.0 * hr;
        float xs = q.x + t * (6.0 + 14.0 * hr) * (hr > 0.5 ? 1.0 : -1.0) + row * 37.0;
        float cell = floor(xs / segL), fx = fract(xs / segL);
        float hc = hash11(cell * 31.0 + row * 7.0 + 11.0);
        float len = 0.35 + 0.55 * hash11(cell * 13.0 + row * 5.0 + 2.0);
        float tap = clamp(1.0 - abs(fx - 0.5) * 2.0 / len, 0.0, 1.0);
        float aa = e / rowH;
        float lw = 0.16 * sqrt(tap);
        float stroke = (1.0 - smoothstep(lw - aa, lw + aa, abs(fy - 0.5))) * step(0.3, hc) * step(0.01, lw);
        vec3 sc = hc > 0.82 ? srgbToLinear(vec3(0.86, 0.26, 0.24)) : srgbToLinear(vec3(0.10, 0.0, 0.01));
        wtr = mix(wtr, sc, stroke * (hc > 0.82 ? 0.75 : 0.85));
        lin = mix(lin, wtr, hidR);
    }
    // ---- sky, near plane: thin ink wisps race across faster than the painted clouds and are sucked in too ----
    {
        float sw = (1.0 - water) * (1.0 - smoothstep(600.0, 730.0, q.y));
        vec2 wq = CC + (q - CC) * (1.0 + 1.8 * pullIn);
        vec2 sq = vec2(wq.x * 0.0021 - t * 0.17, wq.y * 0.0085 + 0.0006 * wq.x);
        float n = fbm(sq + 0.5 * vec2(fbm(sq * 1.9 + 3.0, 3), fbm(sq * 2.1 + 9.0, 3)), 4);
        float wisp = smoothstep(0.26, 0.31, n) * (1.0 - smoothstep(0.36, 0.46, n));
        lin = mix(lin, srgbToLinear(vec3(0.03, 0.0, 0.004)), 0.42 * wisp * sw);
    }
    lin *= mix(1.0, mix(0.62, 1.0, ramp(f, 0.0, 14.0)), 1.0 - 0.5 * water);     // the world lights as it surfaces
    lin *= mix(1.0, 0.86 + 0.14 * sin(t * 2.1 + q.x * 0.002), 1.0 - water);     // the sky breathes
    vec3 blood = srgbToLinear(vec3(0.80, 0.10, 0.11));
    vec3 pale = srgbToLinear(vec3(1.0, 0.86, 0.80));

    if (water > 0.0) {
        // ---- reflection: the posed shrine mirrored, broken into horizontal slivers of irregular length that
        // drift and merge; strongest by the base, darker and more broken further out ----
        float rowH = 5.0 + 0.035 * depth;
        float row = floor(depth / rowH);
        float hr = hash11(row * 1.13 + 7.0);
        float sl = valueNoise(vec2(row * 0.71 + 3.0, q.x * (0.0016 + 0.002 * hr) + t * (0.25 + 0.3 * hr) + row * 0.13)) - 0.5;
        float far = smoothstep(0.0, 300.0, depth);
        float wav = (2.0 + 0.03 * depth) * sin(depth * 0.045 - t * 2.6 + 1.5 * sin(q.x * 0.004 + t * 0.7)) * ramp(f, 26.0, 32.0);   // the reflection wavers on the hold
        vec2 pr = vec2(q.x + sl * (3.0 + 0.10 * depth) * (1.0 + 1.5 * vel) + wob.x * 1.3 + wav, YW - (depth + wob.y + 4.0 * ringD) / RSC);
        if (pr.y > 1.0 && pr.y < YW) {
            vec4 refl = shrineAt(pr, e / RSC, f, t, D);
            float gap = smoothstep(0.28, 0.52, valueNoise(vec2(q.x * (0.003 + 0.003 * hr) - t * (0.1 + 0.25 * hr), row * 1.37 + 0.2 * t)));
            refl.rgb = refl.rgb * vec3(0.80, 0.42, 0.40) * 0.85 + blood * 0.04;
            refl.a *= mix(1.0, gap, 0.30 + 0.55 * far) * (0.90 - 0.35 * far) * (1.0 - 0.45 * vel);
            lin = mix(lin, refl.rgb, refl.a * water);
        }
        float crest = clamp(ringL, 0.0, 1.2) * (0.55 + 0.45 * smoothstep(0.3, 0.6, valueNoise(vec2(q.x * 0.02, q.y * 0.1 - f * 0.3))));
        lin *= 1.0 - 0.55 * clamp(trough, 0.0, 1.0);                     // the dark trough behind the great crest
        lin = mix(lin, mix(blood * 1.5, pale, 0.65 * clamp(crest, 0.0, 1.0)), clamp(crest * 1.05, 0.0, 0.9));
    }
    float shrA = 0.0;
    if (water < 1.0) {
        // ---- the shrine ----
        vec4 shr = shrineAt(q, e, f, t, D);
        shr.a *= 1.0 - water;
        shrA = shr.a;
        // a thin wet sheen just above the surface while it climbs
        float wet = vel * exp(-above / 35.0);
        shr.rgb = mix(shr.rgb, shr.rgb * vec3(0.70, 0.16, 0.16), clamp(wet * 0.6, 0.0, 0.6));
        // water streams down the bones and the lower tiers from the moment they surface until ~15 frames after the
        // seat: thin runnels (fixed to the shrine) with beads travelling down them
        if (shr.a > 0.0) {
            vec2 sp = vec2(q.x, q.y - D) - gShake;
            float runT = step(1.0, f) * (1.0 - ramp(f, 30.0, 43.0)) * (1.0 - smoothstep(260.0, 420.0, YW - sp.y));
            if (runT > 0.0) {
                float cw = 9.0;
                float cell = floor(sp.x / cw);
                float hc = hash11(cell * 5.0 + 3.0);
                float cx = (cell + 0.25 + 0.5 * hash11(cell * 9.0 + 1.0)) * cw + 1.2 * sin(sp.y * 0.06 + cell);
                float dx = abs(sp.x - cx);
                float flow = smoothstep(0.30, 0.55, valueNoise(vec2(cell * 3.3, sp.y * 0.025 - f * (1.1 + 0.6 * hc))));
                float line = (1.0 - smoothstep(0.6 * e + 0.5, 1.2 * e + 0.9, dx)) * step(0.6, hc) * flow;
                float rv = line * runT * shr.a;
                shr.rgb = mix(shr.rgb, srgbToLinear(vec3(0.45, 0.03, 0.04)), 0.85 * rv);
                shr.rgb = mix(shr.rgb, srgbToLinear(vec3(0.98, 0.62, 0.56)), 0.55 * rv * step(sp.x, cx - 0.2) * flow);
            }
        }
        lin = over(lin, shr);
    }

    // ---- the surface domes up over each thing about to break it and sheets off it as it climbs ----
    float hump = 46.0 * (1.0 - ramp(f, 1.0, 7.0)) * exp(-pow((q.x - 960.0) / 300.0, 2.0)) * (0.8 + 0.2 * valueNoise(vec2(q.x * 0.02, t * 2.0)))
               + 26.0 * vel * (1.0 - smoothstep(-4.0, 40.0, layerDist(L_HULL, vec2(q.x, max(YW - D - 6.0, 2.0)))));   // water heaps up against the rising mass
    for (int i = 0; i < 4; i++) hump += 22.0 * bump(f, LAGS[i] - 3.0, LAGE[i] - LAGS[i] + 5.0) * exp(-pow((q.x - P_BASE[i].x) / 95.0, 2.0));
    float ytop = YW - hump;
    if (q.y > ytop - 12.0 && q.y < YW + 2.0 && hump > 0.5) {
        float inDome = smoothstep(ytop - 0.8 * e, ytop + 0.8 * e, q.y) * (1.0 - water);
        // the heaped water: dark body, pale streaks pouring down its face, a broken foam crest (clumps, not a line)
        float pour = valueNoise(vec2(q.x * 0.11, q.y * 0.035 - t * 7.0));
        float streak = smoothstep(0.62, 0.78, pour) * (1.0 - smoothstep(0.0, 1.0, (q.y - ytop) / max(hump, 1.0)) * 0.6);
        vec3 dome = mix(srgbToLinear(vec3(0.30, 0.02, 0.03)), srgbToLinear(vec3(0.50, 0.05, 0.07)), smoothstep(0.0, 1.0, (q.y - ytop) / max(hump, 1.0)));
        dome = mix(dome, srgbToLinear(vec3(0.90, 0.40, 0.36)), 0.75 * streak);
        lin = mix(lin, dome, inDome);
        float clumpC = smoothstep(0.50, 0.68, valueNoise(vec2(q.x * 0.06 + t * 1.5, t * 2.5))) * (0.5 + 0.5 * valueNoise(vec2(q.x * 0.2, t * 6.0)));
        float lipW = 1.5 + 4.0 * clumpC;
        float lip = (1.0 - smoothstep(lipW - e, lipW + e, abs(q.y - ytop + 0.5 * lipW))) * clumpC;
        lin = mix(lin, pale, clamp(lip * smoothstep(2.0, 10.0, hump), 0.0, 0.9));
    }

    // ---- water running off: threads from the eave tips and fangs while it rises, then single drops, each with its splash ----
    {
        float drip = 0.0, splash = 0.0;
        for (int k = 0; k < 10; k++) {
            float fk = float(k);
            vec2 em = EM[k];
            float tc = clearF(em.y);
            float h0 = hash11(fk * 7.3 + 1.0);
            float jx = em.x + 2.0 * sin(fk * 5.1);
            float ey = em.y + D;
            if (ey < YW && abs(q.x - jx) < 14.0) {
                float len = min(YW - ey, 150.0) * (1.0 - ramp(f, 16.0 + 6.0 * h0, 30.0 + 8.0 * h0));
                float along = q.y - ey;
                float gaps = smoothstep(0.35, 0.6, valueNoise(vec2(fk * 9.0, q.y * 0.05 - f * 0.9)));
                float sh = 1.0 - ramp(f, tc, tc + 5.0);                          // a sheet pours off as the tip clears, thins to a thread
                float w = e * (0.7 + 0.9 * valueNoise(vec2(fk, q.y * 0.03 - f * 0.6))) + 6.0 * sh;
                drip = max(drip, step(0.0, along) * step(along, len) * mix(gaps, 0.8 + 0.2 * gaps, sh) * (1.0 - smoothstep(w, w + e, abs(q.x - jx - 1.5 * sin(q.y * 0.05 + fk)))) * (0.6 + 0.25 * sh) * (1.0 - along / max(len, 1.0)));
            }
            float P = 13.0 + 7.0 * h0;
            for (int j = 0; j < 2; j++) {
                float ph = h0 * P + float(j) * P * 0.47;
                float n = floor((f - ph) / P);
                float born = ph + n * P;
                if (born < 14.0 + 10.0 * h0 || born > 66.0) continue;
                float age = f - born;
                float y0 = em.y + Dof(born);
                if (y0 > YW - 4.0) continue;
                float y = y0 + 1.7 * age * age;
                float fall = sqrt((YW - y0) / 1.7);
                if (age < fall) {
                    float sAl;
                    float d = segDist(q, vec2(jx, y), vec2(jx, y - min(3.4 * age * 1.3, 46.0) - 3.0), sAl);
                    float w = e * 1.5 * (1.0 - 0.6 * sAl);
                    drip = max(drip, (1.0 - smoothstep(w, w + e, d)) * step(q.y, YW));
                } else {
                    float ra = age - fall;
                    float rr = length(vec2(q.x - jx, (q.y - YW - 5.0) * 4.5));
                    float x = rr - 5.0 * ra - 3.0;
                    splash += exp(-ra / 2.5) * exp(-x * x / 6.0) * water;
                    float jet = exp(-ra / 1.2) * (1.0 - smoothstep(1.0, 3.0, abs(q.x - jx))) * step(q.y, YW) * (1.0 - smoothstep(0.0, 12.0 * exp(-ra / 2.0) + 1.0, above));
                    drip = max(drip, jet);
                }
            }
            // the sheet that fell off this tip lands: a crown of drops thrown up and out, then falling back
            if (k != 6 && k != 7) {
                float tl = tc + 3.5 + 2.5 * hash11(fk * 7.0 + 1.0);
                float ca = f - tl;
                if (ca > 0.0 && ca < 9.0 && abs(q.x - jx) < 60.0 && q.y < YW + 4.0 && q.y > YW - 80.0) {
                    for (int j = 0; j < 9; j++) {
                        float fj = float(j);
                        float hj = hash11(fk * 19.0 + fj * 3.0 + 5.0);
                        vec2 v0 = vec2((fj - 4.0) * (1.6 + 1.4 * hj) + 0.8 * (hj - 0.5), -(4.0 + 6.0 * hj) * (1.0 - 0.07 * abs(fj - 4.0)));
                        vec2 pos = vec2(jx, YW - 2.0) + v0 * ca + vec2(0.0, 0.75 * ca * ca);
                        if (pos.y > YW + 1.0) continue;
                        vec2 vel2 = v0 + vec2(0.0, 1.5 * ca);
                        float sAl;
                        float d = segDist(q, pos, pos - vel2 * 0.5, sAl);
                        float rr = (2.6 - 1.4 * sAl) * (1.0 - 0.06 * ca);
                        drip = max(drip, 1.0 - smoothstep(rr - 0.7 * e, rr + 0.7 * e, d));
                    }
                    // the column at the centre of the crown
                    float colH = 30.0 * bump(ca, 0.0, 6.0);
                    float cw = (1.0 + 4.0 * clamp((q.y - (YW - colH)) / max(colH, 1.0), 0.0, 1.0)) * step(0.5, colH);
                    drip = max(drip, (1.0 - smoothstep(cw - e, cw + e, abs(q.x - jx))) * step(YW - colH, q.y) * step(q.y, YW));
                }
            }
        }
        lin = mix(lin, mix(blood * 1.3, pale, 0.65), clamp(drip, 0.0, 1.0) * 0.85);
        lin = mix(lin, pale, clamp(splash, 0.0, 0.8));
    }

    // ---- foam: clumps that cling where the silhouette cuts the surface, not a ruled line ----
    float crossing = 1.0 - smoothstep(-6.0, 45.0, layerDist(L_HULL, vec2(q.x, max(YW - D - 3.0, 2.0))));
    float boil = (1.0 - ramp(f, 1.0, 8.0)) * exp(-pow((q.x - 960.0) / (70.0 + 45.0 * f), 2.0));
    for (int i = 0; i < 4; i++) {
        float bi = bump(f, LAGS[i] - 1.0, LAGE[i] - LAGS[i] + 4.0);
        boil = max(boil, 0.9 * bi * exp(-pow((q.x - P_BASE[i].x) / 85.0, 2.0)));
    }
    float crossF = max(crossing, boil);
    float act = max(vel, boil);
    float clump = smoothstep(0.42, 0.72, valueNoise(vec2(q.x * 0.03 + 2.0 * sin(t * 0.7), t * 2.2))) * (0.6 + 0.4 * valueNoise(vec2(q.x * 0.11, t * 5.0)));
    float th = 2.0 + 7.0 * valueNoise(vec2(q.x * 0.05, t * 3.0)) + 5.0 * boil;
    float foam = (0.95 * act + 0.6 * seat) * crossF * clump * exp(-(q.y < ytop ? ytop - q.y : (q.y - ytop) * 1.5) / th) * step(ytop - 40.0, q.y) * (1.0 - water);
    float bub = 0.5 * boil * water * exp(-depth / 20.0) * smoothstep(0.1, 0.5, fbm(vec2(q.x * 0.03 + t * 1.5, q.y * 0.12 - t * 5.0), 3));
    lin = mix(lin, pale, clamp(foam + 0.7 * bub, 0.0, 0.95));
    lin += blood * 0.22 * vel * (1.0 - water) * exp(-above / 60.0) * crossF;    // heat where it breaks through

    // ---- spray: drops thrown in arcs from each breaking point, big ones first, then a fine mist; on 27 the
    // island throws a low sheet all along its base ----
    {
        float drop = 0.0;
        for (int k = 0; k < 60; k++) {
            float fk = float(k);
            vec4 h = vec4(hash11(fk * 1.7 + 0.3), hash11(fk * 2.9 + 1.1), hash11(fk * 4.3 + 2.7), hash11(fk * 5.9 + 3.9));
            int src = k % 5;
            float x0, born, up, gx = 1.4;
            if (k >= 48) { x0 = 120.0 + 1680.0 * h.x; born = 27.0 + 3.0 * h.y; up = 6.0 + 7.0 * h.z; }
            else if (src == 0) { x0 = 960.0 + (h.x - 0.5) * 520.0; born = 0.3 + 9.0 * h.y; up = 12.0 + 16.0 * h.z; }
            else { int ii = src - 1; x0 = P_BASE[ii].x + (h.x - 0.5) * 130.0; born = LAGS[ii] - 1.0 + (LAGE[ii] - LAGS[ii] + 2.0) * h.y; up = 10.0 + 14.0 * h.z; }
            float age = f - born;
            if (age <= 0.0 || age > 26.0) continue;
            float out0 = (x0 - (src == 0 || k >= 48 ? 960.0 : P_BASE[max(src - 1, 0)].x));
            float vx = (h.w - 0.5) * 8.0 + sign(out0 + 0.01) * (2.0 + 5.0 * h.w);
            vec2 pos = vec2(x0 + vx * age, YW - 3.0 - up * age + 0.5 * gx * age * age);
            if (pos.y > YW + 2.0) continue;
            vec2 v = vec2(vx, -up + gx * age);
            float r = mix(5.0, 1.4, h.y) * (k >= 48 ? 0.7 : 1.0) * (1.0 - 0.3 * clamp(age / 20.0, 0.0, 1.0));
            float sAl;
            float d = segDist(q, pos, pos - v * min(0.6, 30.0 / max(length(v), 1.0)), sAl);
            float rr = r * (1.0 - 0.7 * sAl);
            drop = max(drop, (1.0 - smoothstep(rr - 0.7 * e, rr + 0.7 * e, d)) * (1.0 - smoothstep(18.0, 26.0, age)));
        }
        float mist = act * crossF * (1.0 - water) * exp(-above / 50.0) * smoothstep(0.55, 0.85, fbm(vec2(q.x * 0.012 + t * 0.6, q.y * 0.02 + t * 2.0), 3)) * 0.35;
        lin = mix(lin, mix(pale, blood * 1.4, 0.3), clamp(drop + mist, 0.0, 0.92));
    }
    lin *= 1.0 + 0.55 * seat + 0.12 * roars;

    // ---- 54-71: slashes. Each is a finite line tapering at both ends that draws across in half a frame, flares for
    // 1-2 frames and vanishes; close and middle ones leave a faint dark scar for a few frames. Close ones are thick
    // with a hot halo, far ones hair-thin, dimmer and behind the shrine. Splash where a slash crosses the water. ----
    if (f >= 53.5) {
        float lines = 0.0, scar = 0.0, halo = 0.0, spray = 0.0;
        for (int i = 0; i < NSL; i++) {
            if (f < SL_T[i]) continue;
            vec2 a, b, dir; float z, tb;
            slashGeo(i, a, b, dir, z, tb);
            float age = f - tb;
            if (age > 7.0) continue;
            float s;
            float grow = clamp((age + 0.3) / 0.5, 0.0, 1.0);
            vec2 bb = a + (b - a) * grow;
            float d = segDist(q0, a, bb, s);
            if (d > 80.0) continue;
            float sg = s * grow;                                         // position along the full slash, 0..1
            float taper = pow(clamp(4.0 * sg * (1.0 - sg), 0.0, 1.0), 0.6);
            float fl = slashFlash(age);
            float w = mix(0.35, 3.2, z) * (1.0 + 1.6 * exp(-age / 0.5)) * taper + 0.25 * e;
            float behind = z < 0.3 ? 1.0 - shrA : 1.0;
            lines = max(lines, fl * mix(0.6, 1.0, z) * behind * (1.0 - smoothstep(w, w + e, d)));
            halo += fl * z * taper * exp(-d / (6.0 + 10.0 * z));
            scar = max(scar, step(0.3, z) * 0.45 * exp(-age / 2.2) * ramp(age, 0.6, 1.4) * (1.0 - smoothstep(0.6 * w, 0.6 * w + e, d)));
            // spray kicked up where it crosses the water line
            if (z > 0.3 && (a.y - YW) * (b.y - YW) < 0.0 && abs(dir.y) > 0.05) {
                float xi = a.x + (YW - a.y) * dir.x / dir.y;
                float ca = age - 0.2;
                if (ca > 0.0 && ca < 7.0 && abs(q.x - xi) < 70.0) {
                    for (int j = 0; j < 6; j++) {
                        float fj = float(j);
                        float hj = hash11(float(i) * 23.0 + fj * 5.0 + 9.0);
                        vec2 v0 = vec2((fj - 2.5) * (1.6 + 1.2 * hj), -(6.0 + 6.0 * hj) * mix(0.6, 1.0, z));
                        vec2 pos = vec2(xi, YW - 2.0) + v0 * ca + vec2(0.0, 0.9 * ca * ca);
                        if (pos.y > YW + 1.0) continue;
                        float sAl;
                        float dd = segDist(q, pos, pos - (v0 + vec2(0.0, 1.8 * ca)) * 0.5, sAl);
                        float rr = (2.4 - 1.3 * sAl);
                        spray = max(spray, 1.0 - smoothstep(rr - 0.7 * e, rr + 0.7 * e, dd));
                    }
                }
            }
        }
        lin = mix(lin, srgbToLinear(vec3(0.30, 0.0, 0.02)), clamp(scar, 0.0, 1.0));
        lin += blood * 0.8 * min(halo, 1.2) * 0.5;
        lin = mix(lin, vec3(1.0, 0.97, 0.95) * 1.15, clamp(lines, 0.0, 1.0));
        lin = mix(lin, mix(pale, blood * 1.4, 0.3), clamp(spray, 0.0, 0.9));
        // impact frames: one negative (burnt black and white) frame on each close hit, irregular: out 68, 71, 72, 77, 80
        float isNeg = 0.0;
        for (int k = 0; k < 5; k++) isNeg += step(NEG_T[k] + 0.1, f) * step(f, NEG_T[k] + 0.35);
        float lum = luminance(lin);
        vec3 burnt = mix(vec3(0.012, 0.0, 0.0), vec3(1.0, 0.93, 0.90), smoothstep(0.10, 0.34, lum));
        lin = mix(lin, burnt, clamp(isNeg, 0.0, 1.0));
    }
    return lin;
}
