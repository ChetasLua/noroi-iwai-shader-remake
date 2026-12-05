// b6  Sunset. Five backs at the guard rail, acting (see RIG.md). Crane up from the rail to the whole sky (f0..50).
// f27 Yuji shoulder-bumps Megumi, f36 Megumi shoves back, Nobara laughs and kicks, Gojo watches and chuckles, Nanami
// sighs. f53 Gojo looks up; f54 a drop of black ink falls, lands f58; the colour drains from the top by f72.

#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.22

const vec2 SUN = vec2(960.0, 505.0);
const vec2 LAND = vec2(0.5 * 16.0 / 9.0, 0.215);       // where the drop lands: screen, x in heights, y from the top
const vec2 UPV = vec2(0.0, -1.0);
const vec3 INK = vec3(0.11, 0.07, 0.11);

float segD(vec2 p, vec2 a, vec2 b) { vec2 e = b - a; vec2 w = p - a; return length(w - e * clamp(dot(w, e) / max(dot(e, e), 1e-6), 0.0, 1.0)); }
float accel(float f, float a, float b) { float x = clamp((f - a) / max(b - a, 1e-4), 0.0, 1.0); return x * x; }

// wind: steady from the right, gusts land on beats 18 and 36 (soft attack, slow decay)
const float GT[4] = float[4](18.0, 36.0, 48.0, 60.0);
float gustAt(float f) {
    float s = 0.5 + 0.18 * sin(f * 0.071);
    for (int i = 0; i < 4; i++) { float a = max(f - GT[i], 0.0); s += (i < 2 ? 0.85 : 0.7) * (1.0 - exp(-a / 1.5)) * exp(-a / 9.0); }
    return s;
}
// the same gusts as a sharp flick (0 .. about 1) and the spring-back that follows it. The wind comes from the right,
// so every figure calls these LATE by its distance from the right: Nanami 0, Megumi 3, Yuji 5.5, Nobara 8, Gojo 11.
float gEv(float f) {
    float s = 0.0;
    for (int i = 0; i < 4; i++) { float a = max(f - GT[i], 0.0); s += 1.9 * (1.0 - exp(-a / 1.2)) * exp(-a / 4.5); }
    return s;
}
float gJig(float f) {
    float s = 0.0;
    for (int i = 0; i < 4; i++) s += jiggle(f, GT[i] + 3.0, 1.9, 5.5);
    return s;
}
// cloth on a back: the folds and highlight shapes inside the silhouette slide downwind and spring back; the outline stays
vec2 cloth(vec2 p, float cx, float hw, float y0, float y1, float gE, float gJ, float t, float ph) {
    float wx = 1.0 - smoothstep(0.30, 0.95, abs(p.x - cx) / hw);
    float wy = smoothstep(y0, y0 + 50.0, p.y) * (1.0 - smoothstep(y1 - 40.0, y1, p.y));
    float w = wx * wy;
    float a = 6.0 * gE + 3.5 * gJ;
    p.x += w * (a * (0.65 + 0.35 * sin(p.y * 0.035 + ph)) + 1.3 * sin(t * 4.0 + p.y * 0.04 + ph));
    p.y += w * 0.5 * a * sin(p.x * 0.05 + ph + t * 3.0);
    return p;
}
float smn(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
float ripple(vec2 q, float t, float ph) { return sin(t * 5.2 + q.y * 0.045 + q.x * 0.03 + ph) + 0.45 * sin(t * 8.3 + q.y * 0.09 + ph * 1.7); }

// hair spikes about a crown: each strand on its own phase, plus `push` (wind lean and the head's own inertia)
vec2 spikes(vec2 p, vec2 c, float r0, float r1, float yMax, float amp, float t, float ph, float push) {
    vec2 hr = p - c;
    float hl = length(hr);
    float w = smoothstep(r0, r1, hl) * (1.0 - smoothstep(yMax - 8.0, yMax + 8.0, p.y));
    float hn = gradientNoise(vec2(atan(hr.y, hr.x + 1e-5) * 2.5, t * 0.9 + ph));
    return turn(p, c, amp * (sin(t * 3.6 + hl * 0.05 + 3.0 * hn + ph) + 0.5 * sin(t * 6.1 + hl * 0.08 + 2.0 * ph)) + push, w);
}

// ---------------------------------------------------------------- Yuji
float yLean(float f) {
    return -0.07 * bump(f, 12.0, 10.0) + 0.28 * accel(f, 21.0, 27.0) * (1.0 - 0.6 * ramp(f, 27.0, 31.5)) + 0.02 * jiggle(f, 27.0, 3.0, 7.0)
           - 0.17 * spring(f, 36.0, 1.4, 4.5) + 0.05 * ramp(f, 46.0, 58.0);
}
float yYaw(float f) { return ramp(f, 7.0, 12.0) - 0.7 * ramp(f, 27.0, 30.0) + 0.7 * ramp(f, 37.0, 41.0) - ramp(f, 52.0, 58.0); }
float yLau(float f) { return ramp(f, 38.0, 40.0) * (1.0 - ramp(f, 50.0, 57.0)); }
vec2 poseYuji(vec2 q, float f, float t, float gust) {
    vec2 p = q;
    float L0 = yLean(f), L1 = yLean(f - 1.5), L3 = yLean(f - 3.0), L6 = yLean(f - 6.0);
    float lau = yLau(f);
    float gE = gEv(f - 5.5), gJ = gJig(f - 5.5);
    float rk = snap(f, 60.5, 4.0);                                   // the ink: he is the first to straighten and look up
    float bounce = 3.5 * abs(sin((f - 38.0) * 0.85)) * lau;
    float up = 1.0 - smoothstep(790.0, 872.0, q.y);
    float br = sin(t * 2.9);
    p.x -= 45.0 * L0 * up;
    p.y += (bounce + 2.4 * br + 5.0 * rk) * up;
    p = bend(p, vec2(960.0, 822.0), UPV, 0.55 * L0, 110.0);
    p = bend(p, vec2(960.0, 742.0), UPV, 0.45 * L1, 90.0);
    p = stretch(p, vec2(960.0, 760.0), vec2(1.0 + 0.014 * br + 0.012 * lau, 1.0), boxMask(p, vec2(870.0, 690.0), vec2(1050.0, 800.0), 60.0));
    p = cloth(p, 962.0, 82.0, 690.0, 860.0, gE, gJ, t, 1.0);
    float hood = boxMask(p, vec2(900.0, 652.0), vec2(1026.0, 698.0), 18.0);
    p = stretch(p, vec2(962.0, 655.0), vec2(1.0 + 0.03 * gE, 1.0 - 0.14 * gE - 0.06 * gJ), hood);      // the gust lifts the hood's edge, it drops back
    p = stretch(p, vec2(962.0, 700.0), vec2(1.0 + 0.05 * rk, 1.0 + 0.10 * rk), hood);                  // head back: the hood bunches at the nape
    p.x += 55.0 * (L0 - L3) * hood;
    p.y += (3.0 * jiggle(f, 27.0, 3.0, 6.0) + 2.5 * jiggle(f, 36.0, 2.6, 6.0) + 0.5 * bounce) * hood;
    float wH = 1.0 - smoothstep(642.0, 656.0, p.y);
    float yaw = yYaw(f);
    p = turn(p, vec2(960.0, 650.0), -0.5 * L3 + 0.6 * (L3 - L0) + 0.09 * yaw, wH);
    p = stretch(p, vec2(960.0, 650.0), vec2(1.0 + 0.02 * rk, 1.0 - 0.11 * rk - 0.03 * lau), wH);
    p = slide(p, vec2(962.0, 602.0), vec2(48.0, 46.0), vec2(-6.0 * yaw, 0.0));
    p = spikes(p, vec2(962.0, 602.0), 20.0, 46.0, 622.0, 0.022 + 0.04 * gust, t, 2.1, clamp(0.5 * (L6 - L1), -0.10, 0.10) - 0.03 * (gust - 0.5)
               - 0.12 * gEv(f - 6.5) + 0.07 * gJig(f - 6.5) + 0.07 * jiggle(f, 60.5, 2.2, 5.0));
    return p;
}

// ---------------------------------------------------------------- Megumi
float mLean(float f) {
    float knock = 0.15 * (1.0 - exp(-max(f - 27.0, 0.0) / 1.2)) * (1.0 - ramp(f, 30.0, 34.0));
    float shove = -0.20 * accel(f, 32.0, 36.0) * (1.0 - ramp(f, 36.0, 45.0));
    return knock + shove + 0.025 * jiggle(f, 36.0, 1.6, 4.0);
}
float mYaw(float f) { return ramp(f, 29.5, 33.0) - ramp(f, 45.0, 53.0); }        // 1 = face turned left, at Yuji
vec2 poseMeg(vec2 q, float f, float t, float gust) {
    vec2 p = q;
    float L0 = mLean(f), L1 = mLean(f - 1.5), L3 = mLean(f - 3.0), L6 = mLean(f - 6.0);
    float up = 1.0 - smoothstep(790.0, 872.0, q.y);
    float brace = bump(f, 27.0, 5.0);
    float gE = gEv(f - 3.0), gJ = gJig(f - 3.0);
    float mk = snap(f, 62.5, 3.5);                                   // the ink: his shoulders tighten, two frames after Yuji moves
    float br = sin(t * 1.7 + 2.0);
    float shb = smoothstep(646.0, 668.0, q.y) * (1.0 - smoothstep(740.0, 850.0, q.y));
    p.x -= 40.0 * L0 * up;
    p.y += (2.0 * br + 2.5 * brace) * up + 5.5 * mk * shb;
    p = stretch(p, vec2(1175.0, 720.0), vec2(1.0 + 0.010 * br - 0.04 * mk, 1.0), shb);
    p = bend(p, vec2(1175.0, 822.0), UPV, 0.55 * L0, 110.0);
    p = bend(p, vec2(1175.0, 742.0), UPV, 0.45 * L1, 90.0);
    float sh = accel(f, 32.0, 36.0) * (1.0 - ramp(f, 36.0, 42.0));
    p = turn(p, vec2(1112.0, 694.0), 0.10 * sh, boxMask(p, vec2(1078.0, 705.0), vec2(1124.0, 815.0), 26.0));
    p = cloth(p, 1175.0, 78.0, 680.0, 860.0, gE, gJ, t, 2.7);
    float wH = 1.0 - smoothstep(640.0, 654.0, p.y);
    float yaw = mYaw(f);
    float look = snap(f, 63.5, 4.0);
    p = turn(p, vec2(1172.0, 648.0), -0.5 * L3 + 0.9 * (L3 - L0) - 0.10 * yaw, wH);
    p = stretch(p, vec2(1172.0, 648.0), vec2(1.0, 1.0 - 0.07 * look), wH);
    p = slide(p, vec2(1172.0, 602.0), vec2(48.0, 46.0), vec2(6.0 * yaw, 0.0));
    p = spikes(p, vec2(1172.0, 602.0), 22.0, 52.0, 640.0, 0.016 + 0.04 * gust, t, 4.4, clamp(0.6 * (L6 - L1), -0.10, 0.10) - 0.03 * (gust - 0.5)
               - 0.15 * gEv(f - 4.0) + 0.09 * gJig(f - 4.0) + 0.05 * jiggle(f, 62.5, 2.4, 5.0));
    return p;
}

// ---------------------------------------------------------------- Nobara
float nLau(float f) { return ramp(f, 35.0, 39.0) * (1.0 - ramp(f, 50.0, 57.0)); }
float nLean(float f) { return 0.018 * sin(f * 0.13 + 1.0) + 0.035 * ramp(f, 29.0, 34.0) * (1.0 - ramp(f, 35.0, 40.0)) - 0.07 * nLau(f); }
float nTilt(float f) { return 0.13 * ramp(f, 29.0, 33.5) * (1.0 - ramp(f, 53.0, 59.0)) + 0.025 * sin(f * 0.21); }
vec2 poseNob(vec2 q, float f, float t, float gust) {
    vec2 p = q;
    float lau = nLau(f);
    float bounce = 4.0 * abs(sin((f - 35.0) * 1.1)) * lau;
    float up = 1.0 - smoothstep(780.0, 858.0, q.y);
    float gE = gEv(f - 8.0), gJ = gJig(f - 8.0);
    float nk = snap(f, 63.5, 3.5);                                   // the ink: she presses on the rail, elbows lock, shoulders come up
    float shl = smoothstep(672.0, 690.0, q.y) * (1.0 - smoothstep(700.0, 760.0, q.y));
    p.y += (bounce + 2.2 * sin(t * 2.3 + 1.0) + 6.0 * nk) * up + 3.0 * nk * shl;
    p.x += 3.5 * nk * exp(-(q.y - 775.0) * (q.y - 775.0) / 2000.0) * sign(q.x - 760.0) * smoothstep(40.0, 60.0, abs(q.x - 760.0));
    float sk = smoothstep(778.0, 800.0, q.y) * (1.0 - smoothstep(850.0, 866.0, q.y));            // skirt pleats flick and settle
    p.x += sk * ((4.5 * gE + 3.0 * gJ) * smoothstep(778.0, 850.0, q.y) + 1.6 * gust * sin(t * 7.0 + q.x * 0.12));
    p = bend(p, vec2(760.0, 815.0), UPV, 0.6 * nLean(f), 100.0);
    p = bend(p, vec2(760.0, 735.0), UPV, 0.4 * nLean(f - 1.5), 80.0);
    float wH = 1.0 - smoothstep(662.0, 678.0, p.y);
    p = cloth(p, 762.0, 52.0, 690.0, 790.0, gE, gJ, t, 4.1);
    float look = snap(f, 64.5, 4.0);
    float tl = nTilt(f - 1.0), tl5 = nTilt(f - 6.0);
    p = turn(p, vec2(762.0, 668.0), tl - 0.5 * nLean(f - 3.0), wH);
    p = stretch(p, vec2(762.0, 668.0), vec2(1.0, 1.0 - 0.05 * lau - 0.06 * look), wH);
    // the hair lock: in a lull it falls back toward the neck and shortens; the gust whips it out again; a wave runs
    // from the root to the tips, which lag and curl
    float nh = (1.0 - smoothstep(690.0, 752.0, p.x)) * smoothstep(578.0, 592.0, p.y) * (1.0 - smoothstep(672.0, 690.0, p.y));
    float lull = bump(f, 9.0, 13.0) + bump(f, 46.0, 10.0);
    float wind = (0.55 + 0.6 * gust) * (1.0 - 0.8 * lull);
    p = sway(p, vec2(765.0, 622.0), 95.0, -0.36 * lull + 0.10 * gE + 0.08 * gJ + (0.03 + 0.05 * gust) * sin(t * 4.3) + 1.4 * (tl5 - tl) + 0.06 * (gust - 0.6), nh);
    p = stretch(p, vec2(758.0, 622.0), vec2(1.0 - 0.16 * lull + 0.05 * gE, 1.0), nh);
    float tip = 1.0 - smoothstep(668.0, 752.0, p.x);
    vec2 s = p;
    p.y += nh * wind * ((1.0 + 7.0 * tip * tip) * sin(t * 9.0 + s.x * 0.075) + 2.4 * tip * sin(t * 14.0 + s.x * 0.13 + 1.0));
    p.x += nh * 3.0 * tip * wind * sin(t * 6.0 + s.y * 0.11);
    p = turn(p, vec2(688.0, 618.0), 0.45 * wind * sin(t * 6.5 + 2.0), nh * ellipseMask(p, vec2(684.0, 618.0), vec2(22.0, 26.0), 14.0));
    return p;
}

// ---------------------------------------------------------------- Gojo
float gShift(float f) { return 12.0 * ramp(f, 14.0, 27.0) - 10.0 * ramp(f, 53.0, 62.0); }
float gYaw(float f) { return ramp(f, 8.0, 14.0) * (1.0 - ramp(f, 52.0, 55.0)); }
vec2 poseGojo(vec2 q, float f, float t, float gust) {
    vec2 p = q;
    float S0 = gShift(f), S2 = gShift(f - 2.0);
    p.x -= S0 * clamp((1038.0 - q.y) / 318.0, 0.0, 1.0);                           // hips travel, shoes stay
    float knee = sin(PI * clamp((p.y - 720.0) / 318.0, 0.0, 1.0));
    float leftLeg = 1.0 - smoothstep(426.0, 442.0, p.x);
    p.x += 6.0 * ramp(f, 17.0, 30.0) * (1.0 - ramp(f, 53.0, 61.0)) * knee * leftLeg;  // the free knee goes soft
    p = bend(p, vec2(428.0, 660.0), UPV, -0.05 * S2 / 12.0, 150.0);               // spine counters the hips
    float chk = ramp(f, 29.0, 31.0) * (1.0 - ramp(f, 38.0, 45.0));
    float beat = abs(sin((f - 29.0) * 0.7));
    float upb = 1.0 - smoothstep(560.0, 720.0, p.y);
    float tense = spring(f, 53.0, 1.3, 7.0);
    p.y += (2.6 * beat * chk + 2.3 * sin(t * 2.0) + 2.0 * tense) * upb;
    float flare = 0.03 * beat * chk + 0.012 * sin(t * 1.9) - 0.02 * tense;
    p = turn(p, vec2(350.0, 470.0), flare, boxMask(p, vec2(318.0, 500.0), vec2(366.0, 690.0), 26.0));
    p = turn(p, vec2(506.0, 470.0), -flare, boxMask(p, vec2(492.0, 500.0), vec2(540.0, 690.0), 26.0));
    float body = smoothstep(430.0, 600.0, p.y) * (1.0 - smoothstep(940.0, 1030.0, p.y));
    float hem = smoothstep(600.0, 705.0, p.y) * (1.0 - smoothstep(705.0, 760.0, p.y));
    float gE = gEv(f - 11.0), gJ = gJig(f - 11.0);
    float gt = snap(f, 65.0, 4.0);                                   // the ink: he only tips his head to one side
    p.x += (1.3 * body + 3.0 * hem) * gust * ripple(p, t, 0.0) + hem * (6.0 * gE + 3.5 * gJ) * (0.6 + 0.4 * sin(p.y * 0.07 + t * 6.0));
    p.y += hem * 3.0 * gE * (1.0 - smoothstep(380.0, 440.0, p.x));
    p = cloth(p, 428.0, 72.0, 440.0, 700.0, gE, gJ, t, 0.0);
    float wH = 1.0 - smoothstep(408.0, 422.0, p.y);
    float yaw = gYaw(f), yawL = gYaw(f - 5.0);
    p = turn(p, vec2(430.0, 414.0), 0.12 * yaw + 0.05 * S2 / 12.0 + 0.015 * beat * chk + 0.085 * gt, wH);
    p = stretch(p, vec2(430.0, 414.0), vec2(1.0, 1.0 - 0.08 * tense), wH);
    p = spikes(p, vec2(415.0, 366.0), 18.0, 52.0, 378.0, 0.03 + 0.045 * gust, t, 0.0, 0.12 * (yawL - yaw) + 0.05 * jiggle(f, 53.0, 2.0, 5.0)
               - 0.14 * gEv(f - 12.0) + 0.10 * gJig(f - 12.0) - 0.07 * jiggle(f, 65.0, 2.0, 5.0));
    return p;
}

// ---------------------------------------------------------------- Nanami
float kShift(float f) { return 6.0 - 13.0 * ramp(f, 41.0, 53.0); }
float kYaw(float f) { return ramp(f, 29.5, 34.0) * (1.0 - ramp(f, 39.0, 45.0)); }
vec2 poseNanami(vec2 q, float f, float t, float gust) {
    vec2 p = q;
    float S0 = kShift(f), S2 = kShift(f - 2.0);
    p.x -= S0 * clamp((1036.0 - q.y) / 296.0, 0.0, 1.0);
    float knee = sin(PI * clamp((p.y - 740.0) / 296.0, 0.0, 1.0));
    float rightLeg = smoothstep(1572.0, 1586.0, p.x);
    float k = ramp(f, 43.0, 55.0);
    p.x -= 5.0 * k * knee * rightLeg;
    p.x += 4.0 * (1.0 - k) * knee * (1.0 - rightLeg);
    p = bend(p, vec2(1570.0, 660.0), UPV, -0.045 * S2 / 12.0, 150.0);
    float sigh = 4.5 * ramp(f, 36.0, 41.5) - 6.5 * ramp(f, 41.5, 46.0) + 2.0 * ramp(f, 46.0, 56.0);
    float upb = 1.0 - smoothstep(560.0, 720.0, p.y);
    p.y += (sigh + 2.0 * sin(t * 1.4 + 1.0)) * upb;
    float flare = 0.008 * sigh + 0.006 * sin(t * 1.5 + 1.0);
    float gE = gEv(f), gJ = gJig(f);
    float hk = snap(f, 66.0, 4.0);                                   // the ink: the left hand comes half out of its pocket
    p.y += 12.0 * hk * smoothstep(600.0, 700.0, p.y) * (1.0 - smoothstep(704.0, 742.0, p.y)) * boxMask(p, vec2(1474.0, 530.0), vec2(1520.0, 745.0), 14.0);
    p = turn(p, vec2(1497.0, 506.0), flare + 0.035 * hk, boxMask(p, vec2(1474.0, 530.0), vec2(1522.0, 712.0), 24.0));
    p = turn(p, vec2(1650.0, 502.0), -flare, boxMask(p, vec2(1630.0, 530.0), vec2(1684.0, 708.0), 24.0));
    float body = smoothstep(480.0, 620.0, p.y) * (1.0 - smoothstep(960.0, 1030.0, p.y));
    float hem = smoothstep(620.0, 728.0, p.y) * (1.0 - smoothstep(728.0, 790.0, p.y));
    p.x += (1.1 * body + 3.2 * hem) * gust * ripple(p, t, 3.1) + hem * (5.0 * gE + 3.0 * gJ) * (0.6 + 0.4 * sin(p.y * 0.06 + t * 5.0));
    p = cloth(p, 1572.0, 72.0, 480.0, 720.0, gE, gJ, t, 5.3);
    p = sway(p, vec2(1600.0, 650.0), 90.0, -0.05 * (gust - 0.5) * (1.0 + 0.5 * sin(t * 7.0)) - 0.15 * gE - 0.07 * gJ, boxMask(p, vec2(1590.0, 662.0), vec2(1660.0, 740.0), 20.0));
    float wH = 1.0 - smoothstep(450.0, 463.0, p.y);
    float yaw = kYaw(f);
    float look = spring(f, 56.0, 1.0, 6.0);
    float dip = ramp(f, 41.5, 46.0) * (1.0 - ramp(f, 50.0, 56.0));
    p = turn(p, vec2(1562.0, 458.0), -0.09 * yaw + 0.045 * S2 / 12.0, wH);
    p = stretch(p, vec2(1562.0, 458.0), vec2(1.0, 1.0 + 0.035 * dip - 0.07 * look), wH);
    p = spikes(p, vec2(1562.0, 412.0), 14.0, 40.0, 428.0, 0.02 + 0.035 * gust, t, 1.3, 0.08 * (kYaw(f - 5.0) - yaw) - 0.10 * gEv(f - 1.0) + 0.06 * gJig(f - 1.0));
    p = sway(p, vec2(1585.0, 402.0), 45.0, (0.05 + 0.08 * gust) * sin(t * 5.0 + 1.0) - 0.30 * gEv(f - 1.0) + 0.16 * gJig(f - 1.0), smoothstep(1588.0, 1600.0, p.x) * (1.0 - smoothstep(410.0, 425.0, p.y)));
    return p;
}

// ---------------------------------------------------------------- the trio's lower legs under the rail
float kick(float f, float period, float ph) { float x = fract((f + ph) / period); return x < 0.35 ? smoothstep(0.0, 0.35, x) : 1.0 - smoothstep(0.35, 1.0, x); }
vec2 poseLegs(vec2 q, float f) {
    vec2 p = q;
    if (q.x < 830.0) {                                   // Nobara swings her legs, each on its own period
        float amp = (0.5 + 0.5 * nLau(f)) * (1.0 - ramp(f, 61.0, 65.0));
        float h = clamp(1030.0 - q.y, 0.0, 110.0);                   // height above the sole: the sole itself does not travel
        if (q.x < 757.5) { float k = amp * kick(f, 21.0, 3.0); p.x += 0.075 * k * h; p = stretch(p, vec2(736.0, 928.0), vec2(1.0, 1.0 - 0.035 * k), 1.0); }
        else { float k = amp * kick(f, 25.0, 15.0); p.x -= 0.065 * k * h; p = stretch(p, vec2(777.0, 928.0), vec2(1.0, 1.0 - 0.03 * k), 1.0); }
    } else if (q.x < 1070.0) {                           // Yuji: the far boot lifts as he throws his weight
        if (q.x < 960.0) {
            float k = bump(f, 21.0, 11.0) + 0.35 * yLau(f) * max(sin(f * 0.85), 0.0);
            p = turn(p, vec2(902.0, 928.0), 0.09 * bump(f, 21.0, 11.0), 1.0);
            p = stretch(p, vec2(902.0, 928.0), vec2(1.0, 1.0 - 0.11 * k), 1.0);
        } else {
            float jit = 0.035 * abs(sin(f * 0.9)) * (1.0 - ramp(f, 8.0, 14.0));
            float k = bump(f, 36.0, 10.0) + 0.35 * yLau(f) * max(-sin(f * 0.85), 0.0);
            p = turn(p, vec2(1017.0, 928.0), -0.09 * bump(f, 36.0, 10.0), 1.0);
            p = stretch(p, vec2(1017.0, 928.0), vec2(1.0, 1.0 - 0.11 * k - jit), 1.0);
        }
    } else {                                             // Megumi: knocked off one foot, stamps it back, braces with the other
        if (q.x < 1162.0) {
            float k = bump(f, 27.0, 7.0);
            p = turn(p, vec2(1120.0, 928.0), 0.05 * k, 1.0);
            p = stretch(p, vec2(1120.0, 928.0), vec2(1.0, 1.0 - 0.09 * k + 0.02 * jiggle(f, 34.0, 3.0, 8.0)), 1.0);
        } else {
            float pos = ramp(f, 27.0, 30.0) - ramp(f, 38.0, 42.0);
            float lift = bump(f, 27.0, 3.0) + bump(f, 38.0, 4.0);
            p = turn(p, vec2(1205.0, 928.0), -0.04 * pos, 1.0);
            p = stretch(p, vec2(1205.0, 928.0), vec2(1.0, 1.0 - 0.04 * lift), 1.0);
        }
    }
    return p;
}

// what a leaning body uncovers: the city mirrored sideways across its drawn silhouette edge (the inpaint there is only blur)
vec2 reveal(vec2 q, int L) {
    float d = layerDist(L, q);
    if (d > -0.5) return q;
    float gx = layerDist(L, q + vec2(5.0, 0.0)) - layerDist(L, q - vec2(5.0, 0.0));
    return q + vec2(gx < 0.0 ? -1.0 : 1.0, 0.0) * (2.0 * (-d) + 4.0);      // sideways only: the town and hills run in level bands
}

// white stroke marks thrown up from a hit
vec3 hitMarks(vec3 lin, vec2 q, vec2 c, float f, float f0, float size) {
    float a = (f - f0) / 4.5;
    if (a < 0.0 || a > 1.0) return lin;
    float m = 0.0;
    for (int i = 0; i < 4; i++) {
        float an = -2.55 + 0.66 * float(i);
        vec2 dir = vec2(cos(an), sin(an));
        float r0 = size * (0.55 + 1.3 * a);
        float r1 = r0 + size * (1.0 - a) * (0.8 + 0.4 * float(i & 1));
        m = max(m, 1.0 - smoothstep(0.7, 2.0, segD(q, c + dir * r0, c + dir * r1)));
    }
    return mix(lin, srgbToLinear(vec3(1.0, 0.96, 0.84)), m * (1.0 - a * a));
}

// a small flock far off; it breaks apart when the ink falls
vec3 birds(vec3 lin, vec2 q, float f, float t) {
    float sc = smoothstep(54.0, 62.0, f);
    for (int i = 0; i < 7; i++) {
        float fi = float(i);
        vec3 r = hash32(vec2(fi, 9.0));
        vec2 c = vec2(1340.0 - 62.0 * fi + 40.0 * r.x - (46.0 + 14.0 * r.y) * t, 200.0 + 24.0 * abs(fi - 3.0) + 30.0 * r.z + 5.0 * sin(t * 2.0 + fi));
        vec2 away = normalize(c - vec2(960.0, 330.0));
        c += away * (70.0 + 70.0 * r.x) * sc;
        vec2 d = q - c;
        if (abs(d.x) > 22.0 || abs(d.y) > 18.0) continue;
        float s = 0.8 + 0.5 * r.y;
        float fl = sin(t * (10.0 + 4.0 * r.z + 9.0 * sc) + 6.0 * r.x);
        float dm = 1e3;
        for (int k = 0; k < 2; k++) {
            float sx = k == 0 ? -1.0 : 1.0;
            vec2 el = s * vec2(sx * 4.5, -3.2 * fl - 0.6);
            vec2 tip = s * vec2(sx * 9.5, -4.6 * fl + 1.4);
            dm = min(dm, min(segD(d, vec2(0.0), el), segD(d, el, tip) + 0.25));
        }
        lin = mix(lin, srgbToLinear(vec3(0.20, 0.10, 0.20)), 1.0 - smoothstep(0.5 * s, 0.5 * s + 1.1, dm));
    }
    return lin;
}

// ---------------------------------------------------------------- ink (screen space, units = frame heights)
float inkBlot(vec2 bp, float tau) {
    if (tau < 0.0) return 1.0;
    float rr = tau < 1.0 ? mix(0.45, 1.28, tau) : 1.0 + 0.28 * exp(-(tau - 1.0) / 1.3) * cos((tau - 1.0) * 1.5);
    float R = 0.056 * rr + 0.0006 * min(tau, 14.0);
    float bl = length(bp);
    float an = atan(bp.y, bp.x + 1e-5);
    float d = bl - R * (1.0 + 0.10 * sin(an * 3.0 + 1.3) + 0.06 * sin(an * 7.0 + 4.0) + 0.035 * sin(an * 13.0 + 0.5));
    for (int i = 0; i < 7; i++) {                                    // fingers
        vec3 h = hash32(vec2(float(i), 17.0));
        float a = 6.2831853 * (float(i) + 0.15 + 0.7 * h.x) / 7.0;
        vec2 dir = vec2(cos(a), sin(a));
        float Lm = 0.072 + 0.062 * h.y * h.y;
        float x = clamp((tau - 0.8 * h.z) / (1.5 + 5.0 * fract(h.z * 7.3)), 0.0, 1.0);
        float li = Lm * (1.0 - (1.0 - x) * (1.0 - x) * (1.0 - x));
        float pr = clamp(dot(bp, dir), 0.0, li);
        float df = length(bp - dir * pr) - mix(0.026, 0.0045, sqrt(clamp(pr / Lm, 0.0, 1.0)));
        df = min(df, length(bp - dir * li) - (0.004 + 0.004 * h.x) * step(0.5, h.x) * smoothstep(0.03, 0.06, li));
        d = smn(d, df, 0.018);
    }
    for (int i = 0; i < 9; i++) {                                    // thrown drops
        vec3 h = hash32(vec2(float(i), 43.0));
        float a = 6.2831853 * (float(i) + 0.7 * h.x) / 9.0 + 0.35;
        float T = 3.0 + 5.0 * h.y;
        float tc = min(tau, T);
        vec2 c = vec2(cos(a), 0.8 * sin(a) - 0.35) * (0.020 + 0.022 * h.z) * tc + vec2(0.0, 0.0032 * tc * tc);
        float r = (0.0045 + 0.0055 * h.x) * (tau < T ? 0.85 : 1.0 + 0.35 * exp(-(tau - T) / 1.2));
        float run = clamp((tau - T) * 0.0022, 0.0, 0.012 + 0.03 * h.z);
        vec2 dq = bp - c;
        float dd = length(vec2(dq.x, dq.y - clamp(dq.y, 0.0, run))) - r * mix(1.0, 0.6, clamp(dq.y / max(run, 1e-4), 0.0, 1.0) * step(1e-4, run));
        d = min(d, tau > 0.6 ? dd : 1.0);
    }
    return d;
}
float inkBar(float sx, float fr, float t) { return fr * 0.20 * (0.8 + 0.5 * fbm(vec2(sx * 3.0 + 3.0, t * 0.5), 3)) - 0.010; }
float inkRuns(float sx, float v, float fr) {
    float dRun = 1.0;
    for (int i = -1; i <= 1; i++) {
        float id = floor(sx * 6.0) + float(i);
        vec3 rr = hash32(vec2(id, 5.0));
        float cx = (id + 0.2 + 0.6 * rr.x) / 6.0;
        float len = fr * (0.25 + 0.70 * rr.y) * step(0.25, rr.z);
        float wd = 0.004 + 0.007 * rr.z;
        dRun = min(dRun, length(vec2(sx - cx, max(v - len, 0.0))) - wd * (1.0 + 0.8 * (1.0 - smoothstep(0.0, 0.03, abs(v - len)))));
    }
    return dRun;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float gust = gustAt(f);
    float landed = step(58.0, f);
    float hit = landed * exp(-(f - 58.0) / 2.2);

    // ---- camera: crane up from the rail to the sky, then a slow settle; the hits and the ink landing knock it ----
    float rise = ramp(f, 0.0, 50.0);
    float vh = mix(700.0, 1040.0, rise) - 22.0 * ramp(f, 50.0, 72.0);
    vec2 c = vec2(mix(952.0, 960.0, rise), mix(724.0, 540.0, rise) - 6.0 * ramp(f, 50.0, 72.0));
    c += 1.6 * vec2(sin(t * 1.3), 0.7 * cos(t * 1.9)) * smoothstep(0.0, 6.0, f);
    c.x += 2.5 * jiggle(f, 27.0, 3.0, 8.0) - 1.8 * jiggle(f, 36.0, 3.0, 8.0);
    c.y += 5.0 * hit * cos((f - 58.0) * 1.9);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // ---- background ----
    vec2 qb = q;
    if (q.y > 540.0 && q.y < 900.0 && q.x > 630.0 && q.x < 1300.0) { qb = reveal(qb, L_NOB); qb = reveal(qb, L_YUJI); qb = reveal(qb, L_MEG); }
    float skyW = 1.0 - smoothstep(300.0, 455.0, q.y);
    qb.x += skyW * t * mix(19.0, 8.0, clamp(q.y / 455.0, 0.0, 1.0));
    qb += skyW * 3.0 * vec2(fbm(q * 0.008 + vec2(t * 0.25, 0.0), 3), fbm(q * 0.008 + vec2(5.0, t * 0.2), 3));
    float tree = boxMask(q, vec2(1800.0, 455.0), vec2(1960.0, 850.0), 50.0) + boxMask(q, vec2(-40.0, 655.0), vec2(285.0, 858.0), 50.0);
    qb += tree * gust * 2.2 * vec2(sin(t * 5.5 + q.y * 0.06 + 3.0 * fbm(q * 0.02 + t * 0.6, 2)), 0.5 * sin(t * 4.1 + q.x * 0.07));
    // grass under the rail leans in the gusts, rooted at the road edge; the rail posts stand still
    float gr = boxMask(q, vec2(-20.0, 940.0), vec2(1940.0, 1014.0), 12.0);
    gr *= 1.0 - max(max(boxMask(q, vec2(238.0, 930.0), vec2(296.0, 1030.0), 6.0), boxMask(q, vec2(566.0, 930.0), vec2(618.0, 1030.0), 6.0)),
                    max(boxMask(q, vec2(1350.0, 930.0), vec2(1402.0, 1030.0), 6.0), boxMask(q, vec2(1784.0, 930.0), vec2(1842.0, 1030.0), 6.0)));
    float hgt = clamp((1014.0 - q.y) / 70.0, 0.0, 1.0);
    qb.x += gr * hgt * (1.0 + 2.2 * gust) * sin(t * 5.0 + q.x * 0.045 + 2.5 * fbm(q * 0.015 + vec2(t * 0.5, 0.0), 2)) - gr * hgt * 2.0 * (gust - 0.5);
    // the sun sinks a little and shimmers at the horizon
    qb.y -= 5.0 * ramp(f, 0.0, 72.0) * ellipseMask(q, SUN, vec2(62.0, 56.0), 30.0);
    qb.x += 1.3 * sin(q.y * 0.8 + t * 7.0) * boxMask(q, vec2(880.0, 522.0), vec2(1040.0, 556.0), 16.0);
    qb = clamp(qb, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, qb, e).rgb;

    // windows come on across the town, one by one
    float cityM = smoothstep(600.0, 625.0, q.y) * (1.0 - smoothstep(800.0, 850.0, q.y));
    if (cityM > 0.0) {
        vec2 id = floor(qb / 13.0);
        vec3 r = hash32(id + 11.0);
        vec2 lp = (id + 0.25 + 0.5 * r.yz) * 13.0;
        vec2 dd = abs(qb - lp) - vec2(1.5, 1.1);
        float win = 1.0 - smoothstep(-0.7, 0.7, max(dd.x, dd.y));
        float on = step(0.90, r.x) * smoothstep(0.0, 3.0, f - 64.0 * fract(r.y * 7.3 + r.z));
        float house = step(lin.g, lin.r * 1.02) * smoothstep(0.05, 0.12, luminance(lin));
        lin += srgbToLinear(vec3(1.0, 0.82, 0.45)) * 0.9 * win * on * house * cityM * (0.8 + 0.2 * sin(t * 9.0 + 40.0 * r.z));
    }

    float sd = length(q - SUN);
    lin += srgbToLinear(vec3(1.0, 0.62, 0.25)) * (0.13 + 0.03 * sin(t * 2.3)) * exp(-sd / 150.0) * (1.0 - smoothstep(540.0, 600.0, q.y));
    lin = birds(lin, q, f, t);

    // ---- the five ----
    if (q.y > 900.0 && q.x > 690.0 && q.x < 1260.0) lin = over(lin, paintLayer(L_LEGS, poseLegs(q, f), e));
    if (q.x > 600.0 && q.x < 1400.0 && q.y > 480.0 && q.y < 920.0) {
        vec2 pm = poseMeg(q, f, t, gustAt(f - 3.0));
        lin = over(lin, paintLayer(L_MEG, pm, e));
        vec2 py = poseYuji(q, f, t, gustAt(f - 5.5));
        lin = over(lin, paintLayer(L_YUJI, py, e));
        lin = over(lin, paintLayer(L_NOB, poseNob(q, f, t, gustAt(f - 8.0)), e));
        lin = hitMarks(lin, q, vec2(1090.0, 688.0), f, 27.0, 15.0);
        lin = hitMarks(lin, q, vec2(1066.0, 698.0), f, 36.0, 11.0);
    }
    if (q.x < 640.0) {
        vec2 pg = poseGojo(q, f, t, gustAt(f - 11.0));
        lin = over(lin, paintLayer(L_GOJO, pg, e));
    }
    if (q.x > 1380.0) {
        vec2 pn = poseNanami(q, f, t, gust);
        lin = over(lin, paintLayer(L_NANAMI, pn, e));
    }

    // ---- leaves on the wind ----
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        float sz = 230.0 + 90.0 * fi;
        vec2 lp = vec2(q.x + t * (300.0 + 120.0 * fi), q.y - 40.0 * sin(q.x * 0.006 + t * 1.3 + fi * 2.0)) / sz;
        vec2 id = floor(lp);
        vec3 rnd = hash32(id + 31.0 * fi + 3.0);
        vec2 lo = (lp - id - 0.2 - 0.6 * rnd.xy) * sz;
        lo = rot2(t * (3.0 + 4.0 * rnd.z) + 6.0 * rnd.x) * lo;
        float leaf = 1.0 - smoothstep(0.8, 1.2, length(lo / vec2(6.5 - 1.5 * fi, 2.6 - 0.5 * fi)));
        leaf *= step(0.62, rnd.z) * smoothstep(380.0, 560.0, q.y);
        lin = mix(lin, srgbToLinear(mix(vec3(0.16, 0.20, 0.07), vec3(0.42, 0.22, 0.08), rnd.x)), 0.9 * leaf);
    }

    // ---- ink (screen space: sx in frame heights, v from the top) ----
    vec2 uv = fragCoord / iResolution.xy;
    float sx = uv.x * iResolution.x / iResolution.y;
    float v = 1.0 - uv.y;
    vec3 inkCol = srgbToLinear(vec3(0.020, 0.018, 0.030));

    // the falling drop, f54..58: a teardrop with a thin tail
    float fall = clamp((f - 54.0) / 4.0, 0.0, 1.0);
    float dropV = mix(-0.06, LAND.y, fall * fall);
    vec2 dp = vec2(sx - LAND.x, v - dropV);
    float tail = clamp(-dp.y / 0.085, 0.0, 1.0);
    float dDrop = length(vec2(dp.x, dp.y + 0.085 * tail)) - mix(0.017, 0.002, tail);
    float drop = (1.0 - smoothstep(-0.0015, 0.0015, dDrop)) * step(54.0, f) * (1.0 - landed);

    // the blot: slams out in two frames, overshoots, recoils; fingers shoot out at their own speeds and stop;
    // drops are thrown on arcs, stick where they land and start to run
    vec2 bp = vec2(sx - LAND.x, v - LAND.y);
    float tau = f - 58.0;
    float dBlot = inkBlot(bp, tau);
    float dStain = inkBlot(bp, tau - 3.0) - 0.009 - 0.013 * ramp(f, 61.0, 72.0);
    float blot = landed * (1.0 - smoothstep(-0.0012, 0.0012, dBlot));

    // black comes down from the top edge in round-tipped runs that sag out of an uneven bar; the colour dies in a
    // hard-edged stain that follows the black a few frames late and runs ahead along each drip
    float fr = 0.345 * ramp(f, 58.0, 72.0);
    float frL = 0.345 * ramp(f - 2.5, 58.0, 72.0);
    float dInk = smn(v - inkBar(sx, fr, t), inkRuns(sx, v, fr), 0.02);
    float ink = landed * (1.0 - smoothstep(-0.0015, 0.0015, dInk));
    float pull = 0.06 * exp(-abs(sx - LAND.x) / 0.16) * ramp(f, 62.0, 72.0);
    float band = v - (0.50 * frL * (0.9 + 0.5 * fbm(vec2(sx * 2.2, 3.0), 3)) + pull);
    float G = smn(band, inkRuns(sx, v, frL) - 0.016 - 0.075 * frL, 0.035);
    G += 0.05 * (1.0 - smoothstep(0.0, 0.02, frL));
    G = min(G, dStain);
    G += 0.016 * fbm(vec2(sx, v) * 11.0, 3) + 0.006 * fbm(vec2(sx, v) * 37.0, 2);
    float drain = landed * (1.0 - smoothstep(-0.0015, 0.0015, G));
    float rim = landed * (1.0 - smoothstep(0.0015, 0.004, abs(G + 0.003)));
    float grey = luminance(lin);
    lin = mix(lin, vec3(grey) * vec3(0.44, 0.42, 0.50) * (1.0 - 0.22 * rim), 0.94 * drain);
    lin = mix(lin, inkCol, max(max(ink, blot), drop));

    // the landing: one hard dark beat on the frame
    lin *= 1.0 - 0.30 * hit;
    return lin;
}
