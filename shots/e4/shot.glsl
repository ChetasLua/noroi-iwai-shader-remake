// e4  Three shadows under a street lamp. The ground is the key art with the shadows painted out (src.png); the
// shadows are the traced silhouettes posed as three people (see RIG.md). Arms that leave the pockets are redrawn as
// signed-distance sleeves with one hand design each. All shadow parts are unioned and composited once.
//  0-20  Nobara winds up and nudges Yuji (lands 11), laughs, hand to hip; Yuji rocks, takes it, scratches his head;
//        Megumi sighs. 19.5-24 a gust. 24-27 Nobara turns to Yuji and lifts her hand to him.
//  27    the left shadow breaks into petals (gone by 41). Yuji lunges and reaches (29.5-34), closes on nothing, the arm falls.
//  41-50 Megumi steps in and puts a hand on Yuji's shoulder.
//  54    the right shadow buckles, then melts into the ground (55-63.5, feet first, head last); his hand slides off
//        Yuji's shoulder and the arm falls with him; the pool spreads, settles, soaks in by 69.5. Yuji grabs for it
//        (59.5-63), then stands alone and slumps. 59.5 on: rain.

#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.22

const vec2 WIND = vec2(-0.80, -0.60);
const float YG = 1066.0;          // the line the right shadow melts down to

// ------------------------------------------------------------------------------------------------ helpers
float gust(float f, float a) { float x = f - a; return x <= 0.0 ? 0.0 : (1.0 - exp(-x / 1.4)) * exp(-x / 8.0) * (1.0 + 0.25 * sin(x * 1.1)); }
// inverse of "the part turns so that what is above the pivot goes RIGHT by a"; rotR(d, -a) is the forward turn
vec2 rotR(vec2 d, float a) { float c = cos(a), s = sin(a); return vec2(c * d.x + s * d.y, -s * d.x + c * d.y); }
vec2 bendUp(vec2 q, vec2 j, float a, float soft) {
    vec2 p = q;
    for (int i = 0; i < 3; i++) { float w = 1.0 - smoothstep(-0.5 * soft, 0.5 * soft, p.y - j.y); p = j + rotR(q - j, a * w); }
    return p;
}
vec2 swayA(vec2 p, vec2 root, float len, float a, float w) { float k = clamp(length(p - root) / len, 0.0, 1.3); return root + rotR(p - root, a * k * k * w); }
float legW(float y, float hipY) { return clamp((1250.0 - y) / (1250.0 - hipY), 0.0, 1.0); }
vec2 nudge(vec2 p, vec2 c, vec2 r, vec2 off) { vec2 u = (p - c) / r; return p - off * exp(-dot(u, u)); }
// everything above yFull moves up by dy (+ tilt per px right of cx), nothing below yZero
vec2 lift(vec2 p, float yFull, float yZero, float dy, float tilt, float cx) {
    return vec2(p.x, p.y + (dy + tilt * (p.x - cx)) * (1.0 - smoothstep(yFull, yZero, p.y)));
}
float cap(vec2 p, vec2 a, vec2 b, float ra, float rb) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    return length(pa - ba * h) - mix(ra, rb, h);
}
vec2 bez(vec2 a, vec2 b, vec2 c, float t) { return mix(mix(a, b, t), mix(b, c, t), t); }
vec2 safeN(vec2 v, vec2 fb) { float l = length(v); return l > 1e-3 ? v / l : fb; }
float cutSide(vec2 p, vec2 a, vec2 b, vec2 c, float s) {
    float x = p.y < b.y ? mix(a.x, b.x, clamp((p.y - a.y) / (b.y - a.y), 0.0, 1.0)) : mix(b.x, c.x, clamp((p.y - b.y) / (c.y - b.y), 0.0, 1.0));
    return min(s * (p.x - x), min(p.y - a.y, c.y - p.y));
}
float covOf(float d, float e) { return 1.0 - smoothstep(-0.5 * e, 0.5 * e, d); }

// ------------------------------------------------------------------------------------------------ drawn arms
// One hand: palm wider at the knuckles, four separate fingers that lengthen and fan with `open` (0 = fist with
// knuckle bumps, 1 = spread), the little finger shorter, a thumb on side th.
float sdHand2(vec2 p, vec2 W, vec2 fd, float hs, float open, float th) {
    if (hs < 0.5) return 1e3;
    vec2 n = vec2(-fd.y, fd.x);
    float d = cap(p, W + fd * hs * 0.08, W + fd * hs * 0.60, hs * 0.29, hs * 0.34);
    for (int i = 0; i < 4; i++) {
        float k = float(i) - 1.5;
        float a = k * (0.06 + 0.22 * open);
        vec2 dir = fd * cos(a) + n * sin(a);
        vec2 b0 = W + fd * hs * (0.66 - 0.05 * abs(k)) + n * k * hs * 0.17;
        float len = hs * (0.13 + 0.66 * open) * (1.0 - 0.10 * abs(k)) * (k * th < -1.0 ? 0.80 : 1.0);
        d = min(d, cap(p, b0, b0 + dir * len, hs * 0.088, hs * 0.066));
    }
    float ta = 0.45 + 0.65 * open;
    vec2 tdir = fd * cos(ta) + n * th * sin(ta);
    vec2 t0 = W + fd * hs * 0.20 + n * th * hs * 0.27;
    return min(d, cap(p, t0, t0 + tdir * hs * (0.32 + 0.30 * open), hs * 0.12, hs * 0.075));
}
// An arm with anatomy, from shoulder S through elbow E to wrist W: deltoid cap rounding into the shoulder line,
// bicep bulging on the inside of the bend, a pointed elbow on the outside, forearm swelling below the elbow and
// narrowing to the wrist, then the hand. thin scales every radius; drag (world px of recent hand travel) makes the
// hand trail behind the wrist (the wrist breaks against the move); wr bends the wrist on purpose.
float armShape(vec2 p, vec2 S, vec2 E, vec2 W, float rS, float hs, float open, float th, float wr, float thin, vec2 drag) {
    vec2 u1 = safeN(E - S, vec2(0.0, 1.0));
    vec2 u2 = safeN(W - E, u1);
    vec2 n1 = vec2(-u1.y, u1.x);
    float rSh = rS * 1.02 * thin, rB = rS * 0.84 * thin, rE = rS * 0.58 * thin, rF = rS * 0.70 * thin, rW = rS * 0.40 * thin;
    float l1 = length(E - S), l2 = length(W - E);
    vec2 bv = u2 - u1;
    float bl = length(bv);
    float bendAmt = 1.0 - dot(u1, u2);
    float side = bl > 1e-3 ? sign(dot(bv, n1) + 1e-4) : 1.0;
    vec2 B = S + u1 * l1 * 0.45;
    float d = smin(cap(p, S, B, rSh * 0.92, rB), cap(p, B, E, rB, rE), 2.0);
    d = smin(d, length(p - S - u1 * rS * 0.22) - rSh, rS * 0.35);
    d = smin(d, length(p - (S + u1 * l1 * 0.52 + n1 * side * rB * 0.30)) - rB * (0.70 + 0.20 * smoothstep(0.1, 1.0, bendAmt)), rB * 0.5);
    vec2 F = E + u2 * l2 * 0.28;
    d = smin(d, smin(cap(p, E, F, rE, rF), cap(p, F, W, rF, rW), 2.0), rE * 0.45);
    if (bl > 1e-3) {
        vec2 o = -bv / bl;
        float k = smoothstep(0.06, 0.6, bendAmt);
        d = min(d, cap(p, E - u1 * rE * 0.4, E + o * rE * (0.45 + 0.60 * k), rE * 0.80, 1.1 + 0.4 * thin));
    }
    float dl = length(drag);
    vec2 fd = safeN(rot2(wr) * u2 - drag / max(dl, 1e-3) * 0.028 * min(dl, 22.0), u2);
    d = smin(d, cap(p, W - u2 * 2.0, W + fd * hs * 0.18, rW, hs * 0.31 * step(0.5, hs)), 1.5);
    return min(d, sdHand2(p, W, fd, hs, open, th));
}
// two-bone arm: fixed upper / forearm lengths, elbow toward pole
float sdArm2(vec2 p, vec2 S, vec2 H, float l1, float l2, vec2 pole, float rS, float hs, float open, float th, float wr, vec2 drag) {
    vec2 dd = H - S;
    float L = length(dd);
    vec2 n = dd / max(L, 1e-3);
    float Lc = clamp(L, abs(l1 - l2) + 4.0, l1 + l2 - 0.5);
    float a = (l1 * l1 - l2 * l2 + Lc * Lc) / (2.0 * Lc);
    float h = sqrt(max(l1 * l1 - a * a, 0.0));
    vec2 perp = vec2(-n.y, n.x);
    vec2 E = S + n * a + clamp(3.0 * dot(perp, normalize(pole)), -1.0, 1.0) * perp * h;
    return armShape(p, S, E, S + n * Lc, rS, hs, open, th, wr, 1.0, drag);
}

// ------------------------------------------------------------------------------------------------ NOBARA (left)
float nLaugh(float f) { return ramp(f, 12.5, 13.6) * (1.0 - ramp(f, 17.5, 20.5)) * sin((f - 12.5) * 1.25); }
float nLean(float f) {
    return -6.0 + 2.5 * sin(6.2832 * f / 23.0 + 1.0) - 9.0 * ramp(f, 3.5, 8.5) + 31.0 * ramp(f, 8.5, 11.0)
        + 4.0 * jiggle(f, 11.0, 2.0, 7.0) - 19.0 * ramp(f, 13.0, 19.5) - 5.0 * gust(f, 21.5) + 8.0 * ramp(f, 23.5, 28.0);
}
float nDip(float f) { return 0.010 * ramp(f, 4.0, 8.0) * (1.0 - ramp(f, 8.5, 10.0)) + 0.022 * ramp(f, 8.5, 11.0) * (1.0 - ramp(f, 13.0, 18.5)); }
float nWaistA(float f) {
    return 0.0030 * (nLean(f - 1.5) - nLean(f)) - 0.035 * ramp(f, 4.0, 8.5) + 0.12 * ramp(f, 8.8, 11.3) - 0.12 * ramp(f, 12.5, 17.0)
        + 0.035 * ramp(f, 24.5, 28.5);
}
float nUp(float f) {
    return 1.6 * sin(f * 0.26 + 0.5) + 4.5 * nLaugh(f - 1.0) + 2.5 * ramp(f, 4.0, 8.0) * (1.0 - ramp(f, 9.0, 11.0)) + 3.0 * ramp(f, 24.0, 27.0);
}
float nHeadA(float f) {
    return 0.09 + 0.03 * sin(f * 1.4) * (1.0 - ramp(f, 3.0, 5.0)) - 0.06 * ramp(f, 3.0, 7.5) + 0.12 * ramp(f, 8.5, 11.5)
        - 0.24 * ramp(f, 12.5, 15.5) + 0.06 * ramp(f, 16.0, 20.0) + 0.16 * ramp(f, 23.5, 27.0) + 0.015 * sin(f * 0.41);
}
vec2 nFwd(vec2 s, float f) {
    s.y -= nUp(f);
    s = vec2(604.0, 455.0) + rotR(s - vec2(604.0, 455.0), -nWaistA(f));
    s = vec2(600.0, 590.0) + rotR(s - vec2(600.0, 590.0), -0.0022 * nLean(f));
    s.x += nLean(f) * legW(s.y, 560.0);
    s.y = 1250.0 + (s.y - 1250.0) * (1.0 - nDip(f));
    return s;
}
// Yuji's left upper arm in the world (where she lands the nudge)
vec2 yArmL(float f);
float yHeadA(float f);
// Nobara's right hand position (world), opening, and pocket visibility
vec3 nHand(float f, out float vis) {
    vis = ramp(f, 3.5, 5.5);
    vec2 P0 = nFwd(vec2(652.0, 540.0), f);
    vec2 cock = nFwd(vec2(704.0, 448.0), f);
    vec2 H = bez(P0, nFwd(vec2(704.0, 528.0), f), cock, ramp(f, 3.5, 8.5));
    float pj = clamp((f - 8.5) / 2.5, 0.0, 1.0);
    vec2 T = yArmL(f) + vec2(-10.0, 4.0);
    H = bez(H, mix(cock, T, 0.5) + vec2(0.0, -40.0), T, pj * pj);
    H += vec2(-3.0, 1.0) * ramp(f, 11.0, 12.5) * (1.0 - ramp(f, 12.5, 13.5));
    float back = ramp(f, 13.0, 19.5);
    vec2 hip = nFwd(vec2(684.0, 498.0), f);
    H = bez(H, mix(T, hip, 0.5) + vec2(28.0, 18.0), hip, back);
    H += vec2(2.0, -3.0) * jiggle(f, 19.5, 1.6, 6.0);
    float up = ramp(f, 24.0, 28.5);
    vec2 toY = nFwd(vec2(780.0, 345.0), f);
    H = bez(H, mix(hip, toY, 0.5) + vec2(30.0, 30.0), toY, up);
    float open = 0.05 + 0.30 * ramp(f, 17.0, 20.0) + 0.55 * ramp(f, 24.5, 28.5);
    return vec3(H, open);
}
float covN(vec2 q, float f, float e) {
    float ln = nLean(f);
    float gN = gust(f, 21.5);
    vec2 p = q;
    p.y = 1250.0 + (p.y - 1250.0) / (1.0 - nDip(f));
    p.x -= ln * legW(p.y, 560.0);
    // legs: the near knee breaks on the nudge, the far one locks; idle hip sway gives and takes
    float sideR = smoothstep(-10.0, 10.0, p.x - mix(562.0, 470.0, clamp((p.y - 680.0) / 360.0, 0.0, 1.0)));
    float kR = 7.0 - 12.0 * ramp(f, 8.5, 11.0) + 9.0 * ramp(f, 13.0, 19.0) + 3.0 * sin(6.2832 * f / 23.0 + 2.2) - 6.0 * ramp(f, 24.0, 28.0);
    float kL = -3.0 - 6.0 * ramp(f, 4.0, 8.0) + 18.0 * ramp(f, 8.5, 11.0) - 11.0 * ramp(f, 14.0, 19.5) + 4.0 * ramp(f, 24.0, 28.0);
    p.x -= exp(-pow((p.y - 860.0) / 170.0, 2.0)) * mix(kL, kR, sideR) * smoothstep(640.0, 720.0, p.y);
    p = bendUp(p, vec2(600.0, 590.0), 0.0022 * ln, 120.0);
    p = bendUp(p, vec2(604.0, 455.0), nWaistA(f), 110.0);
    // skirt: swings late behind the hips, flares and ripples in the gust
    float wS = smoothstep(505.0, 590.0, p.y) * (1.0 - smoothstep(655.0, 705.0, p.y));
    float skA = 0.011 * (nLean(f - 3.0) - nLean(f - 7.0)) + 0.11 * gust(f, 22.5) + 0.012 * sin(f * 0.4 + 2.0);
    p = swayA(p, vec2(600.0, 500.0), 170.0, skA, wS);
    p.x += wS * 4.0 * gN * sin(p.y / 44.0 - f * 0.8) * smoothstep(560.0, 660.0, p.y);
    p = lift(p, 380.0, 470.0, nUp(f), 0.0, 600.0);
    // her far arm (traced): swings back as counterweight to the nudge, flaps with the laugh
    float br = sin(f * 0.26 + 0.5);
    p = nudge(p, vec2(520.0, 445.0), vec2(40.0, 70.0), vec2(2.0 * br + 4.0 * bump(f, 4.0, 5.0) - 12.0 * bump(f, 8.8, 6.5) + 4.0 * nLaugh(f - 1.5) - 5.0 * gN, -2.0 * bump(f, 8.8, 6.5)));
    // neck, head, hair
    p = bendUp(p, vec2(626.0, 310.0), nHeadA(f - 2.5), 26.0);
    float hw = 1.0 - smoothstep(296.0, 312.0, p.y);
    float turnTo = max(ramp(f, 23.5, 27.0), 0.8 * ramp(f, 6.5, 9.5) * (1.0 - ramp(f, 13.0, 16.0)));   // looks at him for the nudge
    p.y = mix(p.y, 306.0 + (p.y - 306.0) / (1.0 + 0.03 * nLaugh(f - 2.5)), hw);
    p.x = mix(p.x, 626.0 + (p.x - 626.0) / (1.0 - 0.06 * turnTo) - 4.0 * turnTo, hw);
    float hairA = 0.006 * (nLean(f - 4.0) - nLean(f - 8.0)) + 0.16 * gust(f, 21.8) + 0.02 * sin(f * 0.5) + 0.04 * nLaugh(f - 4.0)
        - 0.05 * (ramp(f, 26.0, 29.0) - ramp(f, 23.5, 27.0));
    float wH = smoothstep(240.0, 275.0, p.y) * hw * smoothstep(8.0, 30.0, abs(p.x - 626.0));
    p = swayA(p, vec2(626.0, 232.0), 70.0, hairA, wH);
    p.x += wH * 6.0 * gN * (0.6 + 0.4 * sin(f * 1.3 + p.y * 0.05));
    float cov = paintLayer(L_LEFT, p, e).a;
    cov *= 1.0 - smoothstep(-0.5 * e, 0.5 * e, cutSide(p, vec2(664.0, 333.0), vec2(654.0, 440.0), vec2(667.0, 506.0), 1.0));

    // her right arm, drawn
    float vis;
    vec3 Ho = nHand(f, vis);
    vec2 S = nFwd(vec2(666.0, 346.0), f);
    vec2 pl = mix(vec2(-0.3, 1.0), vec2(1.0, 0.45), ramp(f, 3.5, 8.0));
    pl = mix(pl, vec2(0.15, 1.0), ramp(f, 8.5, 10.0));
    pl = mix(pl, vec2(1.0, 0.35), ramp(f, 14.5, 18.0));
    float vis0;
    vec2 drag = Ho.xy - nHand(f - 1.5, vis0).xy;
    float dA = sdArm2(q, S, Ho.xy, 105.0, 95.0, pl, 18.5, 24.0 * vis, Ho.z, -1.0, 0.15 * ramp(f, 13.0, 19.0), drag);
    return max(cov, covOf(dA, e));
}

// ------------------------------------------------------------------------------------------------ YUJI (middle)
float yHit(float f) { float x = max(f - 11.0, 0.0); return step(11.0, f) * exp(-x / 4.5) * sin(x * 0.75); }
float yEarly(float f) { return 1.0 - ramp(f, 8.0, 12.0); }
float ySlump(float f) { return ramp(f, 63.0, 71.5); }
float yLean(float f) {
    return 4.5 * sin(6.2832 * f / 20.0 + 0.6) * yEarly(f) + 14.0 * yHit(f) - 5.0 * ramp(f, 13.0, 17.0) + 4.0 * ramp(f, 21.0, 26.0)
        + 6.0 * bump(f, 27.5, 3.0) - 26.0 * snap(f, 29.5, 6.0) + 14.0 * ramp(f, 41.0, 49.0) - 3.0 * jiggle(f, 50.0, 1.8, 6.0)
        - 4.0 * ramp(f, 54.0, 58.5) - 5.0 * bump(f, 58.5, 1.8) + 24.0 * snap(f, 59.5, 5.5) - 20.0 * ramp(f, 63.5, 71.5);
}
float yWaistA(float f) {
    return 0.0030 * (yLean(f - 1.5) - yLean(f)) - 0.06 * snap(f, 29.8, 5.0) + 0.05 * ramp(f, 41.0, 48.0) + 0.06 * snap(f, 59.8, 5.0)
        - 0.07 * ramp(f, 63.5, 71.0);
}
float yRock(float f) { return 4.0 * abs(sin(6.2832 * f / 20.0 + 0.6)) * yEarly(f) + 1.5 * sin(f * 0.23) - 4.0 * bump(f, 26.8, 2.2) - 3.0 * bump(f, 29.0, 3.0); }
float yLaugh(float f) { return ramp(f, 13.0, 14.5) * (1.0 - ramp(f, 17.5, 21.0)) * sin((f - 13.0) * 1.05 + 1.0); }
float ySob(float f) { return ramp(f, 66.0, 68.0) * sin((f - 66.0) * 1.35) * (0.7 + 0.3 * sin(f * 0.37)); }
float yUp(float f) {
    return 3.5 * yLaugh(f) + 1.5 * sin(f * 0.21 + 2.0) + 3.0 * ramp(f, 15.5, 19.0) * (1.0 - ramp(f, 23.0, 26.5)) + 5.0 * bump(f, 27.2, 4.0) + 4.0 * bump(f, 58.5, 3.0) - 12.0 * ySlump(f) + 2.4 * ySob(f);
}
// + = right shoulder lower: the left sags after the reach, the right under the hand, then the uneven slump
float yTilt(float f) {
    return -0.05 * ramp(f, 15.0, 19.0) * (1.0 - ramp(f, 23.0, 26.5)) - 0.03 * ramp(f, 45.0, 50.0) * (1.0 - ramp(f, 52.0, 58.0)) + 0.05 * ramp(f, 50.0, 52.0) * (1.0 - ramp(f, 59.0, 61.0))
        - 0.07 * ySlump(f);
}
float yPress(float f) { return spring(f, 50.0, 2.2, 6.0) * (1.0 - ramp(f, 56.5, 58.0)) + 0.8 * ramp(f, 54.0, 56.5) * (1.0 - ramp(f, 56.5, 58.0)); }
vec2 yFwd(vec2 s, float f) {
    s.y -= yUp(f) + yTilt(f) * (s.x - 938.0);
    s = vec2(938.0, 470.0) + rotR(s - vec2(938.0, 470.0), -yWaistA(f));
    s = vec2(938.0, 600.0) + rotR(s - vec2(938.0, 600.0), -0.0020 * yLean(f));
    s.y -= yRock(f);
    s.x += yLean(f) * legW(s.y, 590.0);
    s.y = 1250.0 + (s.y - 1250.0) * (1.0 - 0.05 * ySlump(f));
    return s;
}
vec2 yShoulderR(float f) { return yFwd(vec2(1018.0, 335.0), f) + vec2(0.0, 7.0 * yPress(f)); }
vec2 yArmL(float f) { return yFwd(vec2(856.0, 400.0), f); }
// left hand: pocket -> lunge and reach (29.5-34), holds, falls heavy (45-50.5) to hang clear of the body
vec2 yHandLp(float f) {
    vec2 SL = yFwd(vec2(866.0, 336.0), f);
    vec2 pocketL = yFwd(vec2(872.0, 546.0), f);
    vec2 hangL = yFwd(vec2(824.0, 558.0), f);
    vec2 T1 = vec2(655.0, 345.0) + vec2(-16.0, -18.0) * ramp(f, 33.0, 40.0) + vec2(2.0, 1.5) * sin(f * 0.7) * ramp(f, 34.0, 36.0);
    vec2 HL = bez(pocketL, vec2(820.0, 560.0), T1, ramp(f, 29.5, 33.5));
    HL += safeN(T1 - SL, vec2(-1.0, 0.0)) * 8.0 * jiggle(f, 33.5, 1.5, 5.0);
    HL = bez(HL, vec2(760.0, 560.0), hangL, pow(ramp(f, 45.0, 50.5), 1.4));
    HL.x += -10.0 * jiggle(f, 50.5, 1.4, 3.5) + 2.0 * ySob(f) * ySlump(f);
    return HL;
}
// right hand: pocket -> out and up round the side to the back of his head (14-19), rubs, folds down past the
// shoulder to hang (23-27.5) -> grabs at the melting shadow (59.5-63) -> drops
vec2 yHandRp(float f) {
    vec2 pocketR = yFwd(vec2(1004.0, 546.0), f);
    vec2 hangR = yFwd(vec2(1058.0, 558.0), f);
    vec2 headB = yFwd(vec2(962.0, 205.0), f);
    vec2 HR = bez(pocketR, yFwd(vec2(1150.0, 380.0), f), headB, ramp(f, 14.0, 19.0));
    HR += vec2(7.0 * sin((f - 19.0) * 1.7), 4.0 * cos((f - 19.0) * 1.7)) * bump(f, 19.0, 4.0);
    HR = bez(HR, yFwd(vec2(1110.0, 330.0), f), hangR, ramp(f, 23.0, 27.5));
    HR.x += 6.0 * jiggle(f, 27.5, 1.6, 4.0);
    HR += vec2(-8.0, -10.0) * bump(f, 58.5, 1.8);
    vec2 T2 = mix(vec2(1222.0, 600.0), vec2(1262.0, 760.0), ramp(f, 60.0, 63.5));
    HR = mix(HR, T2, snap(f, 59.5, 4.5));
    HR = bez(HR, vec2(1120.0, 600.0), hangR, pow(ramp(f, 64.0, 69.5), 1.4));
    HR.x += 9.0 * jiggle(f, 69.5, 1.4, 3.0) - 2.0 * ySob(f) * ySlump(f);
    return HR;
}
float covY(vec2 q, float f, float e) {
    float ln = yLean(f);
    float slump = ySlump(f);
    float sob = ySob(f);
    vec2 p = q;
    p.y = 1250.0 + (p.y - 1250.0) / (1.0 - 0.05 * slump);
    p.x -= ln * legW(p.y, 590.0);
    float sideR = smoothstep(-8.0, 8.0, p.x - 931.0);
    // steps: the left foot slides out for the reach, the right for the grab (planted again after)
    float footL = -44.0 * ramp(f, 29.5, 32.5);
    float footR = 30.0 * ramp(f, 59.5, 62.0);
    p.x -= mix(footL, footR, sideR) * (1.0 - legW(p.y, 590.0)) * step(590.0, p.y);
    float cyc = sin(6.2832 * f / 20.0 + 0.6) * yEarly(f);
    float kL = -5.0 * max(cyc, 0.0) - 14.0 * ramp(f, 29.5, 32.5) + 12.0 * ramp(f, 41.0, 48.0) - 4.0 * slump + 2.0 * gust(f, 20.0);
    float kR = -5.0 * min(cyc, 0.0) + 7.0 * yHit(f) + 12.0 * ramp(f, 59.8, 62.5) - 6.0 * ramp(f, 63.5, 70.0) + 12.0 * slump;
    p.x -= exp(-pow((p.y - 820.0) / 130.0, 2.0)) * mix(kL, kR, sideR) * step(620.0, p.y);
    p.x += 3.0 * gust(f, 20.0) * sin(p.y / 21.0 - f * 1.0) * smoothstep(640.0, 760.0, p.y);
    p = lift(p, 620.0, 1000.0, yRock(f), 0.0, 938.0);
    p = bendUp(p, vec2(938.0, 600.0), 0.0020 * ln, 130.0);
    p = bendUp(p, vec2(938.0, 470.0), yWaistA(f), 120.0);
    p = lift(p, 400.0, 520.0, yUp(f), yTilt(f), 938.0);
    p = nudge(p, vec2(1015.0, 310.0), vec2(70.0, 60.0), vec2(0.0, 7.0 * yPress(f)));
    // neck and head: eyes lead, the head turns before the body; bows at the end
    p = bendUp(p, vec2(941.0, 262.0), yHeadA(f - 1.0), 24.0);
    float hw = 1.0 - smoothstep(246.0, 262.0, p.y);
    float nod = 0.035 * sin(f * 0.95) * yEarly(f) + 0.04 * yLaugh(f - 1.5) + 0.03 * bump(f, 27.0, 3.0)
        - 0.06 * ramp(f, 16.0, 19.5) * (1.0 - ramp(f, 23.0, 26.5)) - 0.15 * ramp(f, 64.0, 71.5) + 0.03 * sob;
    p.y = mix(p.y, 258.0 + (p.y - 258.0) / (1.0 + nod), hw);
    p.y -= 20.0 * ramp(f, 64.0, 71.5) * hw;
    float hairA = -0.012 * (yLean(f - 3.0) - yLean(f - 7.0)) - 0.16 * gust(f, 20.0) - 0.015 * sin(f * 0.6 + 1.0);
    p = swayA(p, vec2(940.0, 218.0), 60.0, hairA * (1.0 + 0.4 * sin(atan(p.x - 940.0, 219.0 - p.y + 1e-3) * 5.0 + f * 0.7)), 1.0 - smoothstep(190.0, 214.0, p.y));
    float cov = paintLayer(L_MID, p, e).a;
    float cutL = cutSide(p, vec2(870.0, 292.0), vec2(866.0, 440.0), vec2(849.0, 542.0), -1.0);
    float cutR = cutSide(p, vec2(1011.0, 292.0), vec2(1014.0, 445.0), vec2(1026.0, 542.0), 1.0);
    cov *= 1.0 - smoothstep(-0.5 * e, 0.5 * e, max(cutL, cutR));

    // ---- left arm
    vec2 SL = yFwd(vec2(866.0, 336.0), f);
    float visL = ramp(f, 28.0, 30.0);
    float reach = ramp(f, 29.5, 33.5);
    float fall = pow(ramp(f, 45.0, 50.5), 1.4);
    vec2 HL = yHandLp(f);
    float oL = 0.12 + 0.88 * ramp(f, 30.0, 34.0) - 0.84 * ramp(f, 38.5, 46.5) + 0.25 * fall;
    vec2 poleL = mix(vec2(-1.0, 0.25), vec2(0.2, 1.0), reach * (1.0 - fall));
    float dA = sdArm2(q, SL, HL, 116.0, 106.0, poleL, 25.0, 28.0 * visL, clamp(oL, 0.0, 1.0), 1.0,
        -0.25 * ramp(f, 30.0, 34.0) * (1.0 - fall), HL - yHandLp(f - 1.5));

    // ---- right arm
    vec2 SR = yShoulderR(f);
    float visR = ramp(f, 13.5, 15.5);
    float toHead = ramp(f, 14.0, 19.0);
    float down = ramp(f, 23.0, 27.5);
    float grab = snap(f, 59.5, 4.5);
    float drop = pow(ramp(f, 64.0, 69.5), 1.4);
    vec2 HR = yHandRp(f);
    float oR = 0.20 + 0.40 * toHead * (1.0 - down) + 0.80 * ramp(f, 59.5, 61.5) - 0.85 * ramp(f, 62.5, 68.0) + 0.2 * drop;
    vec2 poleR = mix(vec2(1.0, 0.25), vec2(1.0, -0.6), toHead * (1.0 - down));
    poleR = mix(poleR, vec2(-0.2, 1.0), grab * (1.0 - drop));
    dA = min(dA, sdArm2(q, SR, HR, 116.0, 106.0, poleR, 25.0, 28.0 * visR, clamp(oR, 0.0, 1.0), -1.0,
        0.5 * toHead * (1.0 - down), HR - yHandRp(f - 1.5)));
    return max(cov, covOf(dA, e));
}
float yHeadA(float f) {
    return 0.08 - 0.18 * ramp(f, 11.5, 14.5) + 0.16 * ramp(f, 16.5, 19.5) - 0.04 * ramp(f, 23.0, 26.0) - 0.22 * snap(f, 27.2, 4.0) + 0.14 * ramp(f, 41.0, 48.0)
        + 0.20 * ramp(f, 50.0, 53.0) + 0.12 * ramp(f, 54.5, 57.0) + 0.06 * bump(f, 58.5, 2.0) - 0.25 * ramp(f, 63.5, 71.0) + 0.05 * yHit(f - 1.0);
}

// ------------------------------------------------------------------------------------------------ MEGUMI (right)
float mLean(float f) {
    return 6.0 * sin(6.2832 * f / 26.0 + 2.0) + 2.0 * sin(f * 0.53 + 1.0) - 5.0 * ramp(f, 10.0, 15.0) + 5.0 * ramp(f, 21.0, 26.0) + 9.0 * ramp(f, 27.6, 30.2) - 9.0 * ramp(f, 35.0, 41.0) - 22.0 * ramp(f, 40.5, 46.5)
        + 3.5 * jiggle(f, 46.5, 1.8, 5.0) - 7.0 * ramp(f, 47.5, 51.0);
}
float mBuckle(float f) { return ramp(f, 53.6, 57.5); }
float mWaistA(float f) { return 0.0030 * (mLean(f - 1.5) - mLean(f)) - 0.04 * ramp(f, 43.0, 49.0) + 0.10 * mBuckle(f); }
float mUp(float f) {
    return 1.4 * sin(f * 0.19 + 4.0) + 5.5 * bump(f, 14.0, 4.5) - 3.5 * bump(f, 17.5, 7.0) + 6.0 * ramp(f, 27.3, 28.6) * (1.0 - ramp(f, 30.0, 37.0))
        + 5.0 * bump(f, 36.0, 6.0) + 3.0 * ramp(f, 44.0, 49.0) - 12.0 * mBuckle(f);
}
float mHeadA(float f) {
    return 0.10 - 0.20 * ramp(f, 12.5, 17.0) + 0.06 * ramp(f, 18.0, 20.0) - 0.16 * ramp(f, 28.5, 32.5) - 0.06 * ramp(f, 33.0, 38.0)
        + 0.02 * sin(f * 0.37 + 1.0) + 0.12 * ramp(f, 40.0, 45.0) + 0.45 * ramp(f, 54.0, 58.5);
}
vec2 mFwd(vec2 s, float f) {
    s.y -= mUp(f);
    s = vec2(1305.0, 440.0) + rotR(s - vec2(1305.0, 440.0), -mWaistA(f));
    s = vec2(1320.0, 580.0) + rotR(s - vec2(1320.0, 580.0), -0.0018 * mLean(f));
    s.x += mLean(f) * legW(s.y, 560.0);
    return s;
}
// the melt (54.5-65.5): every height above the pool line YG collapses toward it, the lowest first and the head
// last; what collapses spreads sideways (volume goes into width). mM = progress, mlAt = local collapse 0..1.
float mM(float f) { float x = clamp((f - 54.5) / 11.0, 0.0, 1.0); return x * x * (3.0 - 2.0 * x); }
float mlAt(float H, float m) { return clamp(m * 1.8 - 0.8 * clamp(H / 900.0, 0.0, 1.0), 0.0, 1.0); }
float meltWY(float y, float m) { float H = YG - y; return YG - H * (1.0 - mlAt(H, m)); }
float mCx(float f) { return 1335.0 + mLean(f); }
vec2 meltFwd(vec2 s, float f) {
    float m = mM(f);
    float ml = mlAt(YG - s.y, m);
    return vec2(mCx(f) + (s.x - mCx(f)) * (1.0 + ml * (0.9 - 0.5 * clamp((YG - s.y) / 900.0, 0.0, 1.0))), meltWY(s.y, m));
}
float covMb(vec2 q, float f, float e, out float dist) {
    float ln = mLean(f);
    float buckle = mBuckle(f);
    vec2 p = q;
    p.x -= ln * legW(p.y, 560.0);
    float sideR = smoothstep(-8.0, 8.0, p.x - mix(1325.0, 1440.0, clamp((p.y - 560.0) / 480.0, 0.0, 1.0)));
    // the near foot steps in toward Yuji (40.5-45.5); the knees go at 54
    float stepX = -40.0 * ramp(f, 40.5, 45.5);
    p.x -= stepX * (1.0 - legW(p.y, 560.0)) * (1.0 - sideR) * step(560.0, p.y);
    float kL = -3.0 * sin(6.2832 * f / 26.0 + 2.0) - 16.0 * bump(f, 40.3, 5.5) - 15.0 * buckle + 6.0 * bump(f, 27.6, 4.0) + 5.0 * ramp(f, 45.0, 50.0);
    float kR = 4.0 * sin(6.2832 * f / 26.0 + 2.6) + 8.0 * ramp(f, 41.0, 46.0) + 15.0 * buckle;
    p.x -= exp(-pow((p.y - 800.0) / 130.0, 2.0)) * mix(kL, kR, sideR) * step(580.0, p.y);
    p.x += 3.5 * gust(f, 18.6) * sin(p.y / 23.0 - f * 1.1) * smoothstep(600.0, 720.0, p.y);
    p = bendUp(p, vec2(1320.0, 580.0), 0.0018 * ln, 130.0);
    p = bendUp(p, vec2(1305.0, 440.0), mWaistA(f), 120.0);
    p = lift(p, 360.0, 480.0, mUp(f), 0.0, 1305.0);
    // far arm (traced): elbow breathes, jerks out at the start, counter-swings when the near arm goes up
    p = nudge(p, vec2(1412.0, 410.0), vec2(42.0, 75.0), vec2(1.5 * sin(f * 0.19 + 4.0) + 2.5 * bump(f, 14.0, 4.5) + 7.0 * bump(f, 27.5, 6.0)
        + 4.0 * gust(f, 18.6) + 6.0 * ramp(f, 44.0, 50.0) + 10.0 * buckle, 0.0));
    p = bendUp(p, vec2(1292.0, 246.0), mHeadA(f - 1.5), 24.0);
    float hw = 1.0 - smoothstep(228.0, 246.0, p.y);
    float nod = 0.05 * ramp(f, 18.0, 19.5) * (1.0 - ramp(f, 21.5, 25.0)) + 0.04 * ramp(f, 29.0, 32.0) * (1.0 - ramp(f, 36.0, 41.0))
        - 0.04 * bump(f, 16.5, 6.0) - 0.20 * buckle;
    p.y = mix(p.y, 242.0 + (p.y - 242.0) / (1.0 + nod), hw);
    // head turns toward the other two (12.5-17), half back, then follows the petals and Yuji (28-45)
    float turnL = clamp(0.7 * ramp(f, 12.5, 17.0) * (1.0 - 0.5 * ramp(f, 21.0, 25.0)) + 0.6 * ramp(f, 28.0, 31.5), 0.0, 1.0) * (1.0 - ramp(f, 53.0, 56.0));
    p.x = mix(p.x, 1285.0 + (p.x - 1285.0) / (1.0 - 0.07 * turnL) + 7.0 * turnL, 1.0 - smoothstep(228.0, 250.0, p.y));
    // spikes: each answers wind and head a little differently, late; they droop last in the melt
    float th = atan(p.x - 1285.0, 195.0 - p.y + 1e-3);
    float droop = 0.7 * ramp(f, 59.0, 62.5);
    float hairA = -0.012 * (mLean(f - 3.0) - mLean(f - 7.0)) - 0.5 * (mHeadA(f - 1.5) - mHeadA(f - 5.0))
        - 0.17 * gust(f, 18.6) * (1.0 + 0.4 * sin(th * 4.0 + f * 1.3)) + 0.018 * sin(f * 0.45 + 3.0 * th) - 0.35 * droop * sign(th);
    float wHair = 1.0 - smoothstep(196.0, 226.0, p.y);
    p = swayA(p, vec2(1285.0, 195.0), 110.0, hairA, wHair);
    p.y = mix(p.y, 195.0 + (p.y - 195.0) / (1.0 - 0.45 * droop), wHair * step(p.y, 195.0));
    float cov = paintLayer(L_RIGHT, p, e).a;
    float ct = cutSide(p, vec2(1226.0, 248.0), vec2(1243.0, 400.0), vec2(1235.0, 502.0), -1.0);
    ct -= 45.0 * ramp(f, 57.0, 60.0);     // once the arm hangs away, the traced side closes the cut (no straight edge)
    cov *= 1.0 - smoothstep(-0.5 * e, 0.5 * e, ct);
    dist = (p.y < 0.0 || p.y >= 1080.0 || p.x < 0.0 || p.x >= 1920.0) ? 60.0 : max(layerDist(L_RIGHT, p), ct);
    return cov;
}
// one pass of the melting body: world q -> source, sampled from the posed figure; drop moves the pass down
float meltPass(vec2 q, float f, float e, float m, float drop, out float dd, out vec2 ps) {
    float qy = q.y - drop;
    float lo = -300.0, hi = 1500.0;
    for (int i = 0; i < 18; i++) { float mid = 0.5 * (lo + hi); if (meltWY(mid, m) < qy) lo = mid; else hi = mid; }
    float y = 0.5 * (lo + hi);
    float ml = mlAt(YG - y, m);
    vec2 p = vec2(mCx(f) + (q.x - mCx(f)) / (1.0 + ml * (0.9 - 0.5 * clamp((YG - y) / 900.0, 0.0, 1.0))), y);
    ps = p;
    p.x += 7.0 * ml * fbm(vec2(y / 40.0 - f * 0.5, q.x / 70.0), 2);          // liquid wobble running down
    float c = covMb(p, f, e, dd);
    dd -= ml * (5.0 + 14.0 * valueNoise(vec2(q.x / 28.0, y / 50.0 - f * 0.4)));  // swollen, rounded edge
    return max(c, covOf(dd, e));
}
// the right shadow as it melts: same tone throughout. Knees buckle and the shoulders drop (54-57.5, in covMb),
// then the mass sags into the pool from the feet up, dripping in overlapping lobes; the head goes last, sinking
// into the shoulders.
float covMelt(vec2 q, float f, float e, out float dist) {
    float m = mM(f);
    if (m <= 0.0) return covMb(q, f, e, dist);
    float dd;
    vec2 ps;
    float body = meltPass(q, f, e, m, 0.0, dd, ps);
    // the body pass leaves out the head by its shape (all above the chin, plus a narrow neck column)
    float nx = abs(ps.x - 1292.0 - mLean(f));
    float bm = 1.0 - max(1.0 - smoothstep(232.0, 240.0, ps.y), (1.0 - smoothstep(252.0, 262.0, ps.y)) * (1.0 - smoothstep(34.0, 44.0, nx)));
    body *= bm;
    dist = mix(60.0, dd, bm);
    // the head keeps its drawing and rides the sinking shoulder line, then sinks into the shoulders and shrinks
    float drop = meltWY(300.0, m) - 300.0 + 45.0 * smoothstep(0.35, 0.85, m);
    vec2 hc = vec2(1290.0 + mLean(f), 230.0);
    float hsz = 1.0 - 0.75 * smoothstep(0.78, 1.0, m);
    vec2 ph = hc + (q - vec2(0.0, drop) - hc) / max(hsz, 0.05);
    ph.x = mCx(f) + (ph.x - mCx(f)) / (1.0 + 0.4 * smoothstep(0.6, 1.0, m));
    float dh;
    float hx = abs(ph.x - 1292.0 - mLean(f));
    float head = covMb(ph, f, e, dh) * max(1.0 - smoothstep(240.0, 248.0, ph.y), (1.0 - smoothstep(260.0, 270.0, ph.y)) * (1.0 - smoothstep(40.0, 50.0, hx)))
        * step(0.06, hsz);
    float cov = max(body, head);
    // drips: lobes of the mass above hang down and run, staggered column by column
    float lobe = smoothstep(0.42, 0.68, valueNoise(vec2(q.x / 24.0, 5.0)));
    float dl = (18.0 + 55.0 * valueNoise(vec2(q.x / 30.0, 9.0))) * smoothstep(0.05, 0.45, m) * (1.0 - smoothstep(0.75, 1.0, m));
    if (dl * lobe > 2.0) {
        float d2;
        vec2 p2;
        cov = max(cov, meltPass(q - vec2(0.0, dl * lobe), f, e, m, 0.0, d2, p2) * lobe * smoothstep(262.0, 275.0, p2.y));
    }
    return cov;
}
// Megumi's near arm (world): pocket -> out (41-44) -> onto Yuji's shoulder (50) -> as his shoulder sinks the hand
// slides off (55.5-58) and the arm falls limp with the body, shrinking into it as it melts
float sdArmM(vec2 q, float f) {
    float m = mM(f);
    float thin = 1.0 - smoothstep(0.55, 0.97, m);
    if (thin < 0.02) return 1e3;
    vec2 S = meltFwd(mFwd(vec2(1222.0, 302.0), f), f);
    vec2 pocket = mFwd(vec2(1244.0, 495.0), f);
    float vis = ramp(f, 41.0, 43.0);
    vec2 outP = mFwd(vec2(1218.0, 548.0), f);
    vec2 H = mix(pocket, outP, ramp(f, 41.0, 44.0));
    vec2 tgt = yShoulderR(f) + vec2(14.0, -14.0);
    float w = ramp(f, 44.0, 50.0);
    H = bez(H, vec2(1150.0, 330.0), tgt, w);
    H += vec2(0.0, 5.0) * jiggle(f, 50.0, 2.4, 7.0) * step(50.0, f);
    float sq = 1.0 - 0.55 * smoothstep(0.30, 1.0, m);
    float l1 = 102.0 * sq, l2 = 100.0 * sq;
    float slide = ramp(f, 55.5, 58.5);
    H += vec2(-6.0, 34.0) * slide;                                          // slides down his upper arm
    float limp = ramp(f, 57.5, 61.0);
    vec2 Hl = S + normalize(vec2(-0.30, 1.0)) * (l1 + l2) * 0.93 + vec2(-7.0, 3.0) * jiggle(f, 60.0, 1.6, 5.0);
    H = mix(H, Hl, limp);
    float L = length(H - S);
    if (L > l1 + l2 - 2.0) H = S + (H - S) * (l1 + l2 - 2.0) / L;            // never stretches: the grip gives
    float open = 0.15 + 0.55 * ramp(f, 46.0, 50.0) - 0.15 * ramp(f, 54.0, 56.0) + 0.25 * limp;
    vec2 pole = mix(vec2(-1.0, 0.35), vec2(-1.0, -0.1), limp);
    return sdArm2(q, S, H, l1, l2, pole, 21.0 * thin, 25.0 * vis * thin, open, 1.0, 0.55 * w * (1.0 - limp), vec2(0.0));
}

// ------------------------------------------------------------------------------------------------ petals
// when the piece at o lets go: a wave from her raised hand through the body (85 px a frame), and inside the wave
// the outline goes first and the core later, so the shape erodes from the outside in
float letGo(vec2 o, float rnd, float f) {
    float wave = length((o - vec2(790.0, 340.0)) * vec2(1.0, 0.85)) / 85.0;
    float depth = clamp(-layerDist(L_LEFT, o), 0.0, 60.0);
    return 26.8 + wave + 0.045 * depth + 0.6 * rnd;
}
float petalShape(vec2 d, float L, float H, float e) {
    float x = d.x / L;
    float inside = H * (1.0 - x * x) - abs(d.y);
    // a sakura notch at the tip
    inside = min(inside, length(d - vec2(L, 0.0)) - 0.32 * H);
    return smoothstep(-0.6 * e, 0.6 * e, inside) * step(abs(x), 1.0);
}

// ------------------------------------------------------------------------------------------------ ground
float moth(vec2 q, float t, float s, vec2 c0, vec2 amp) {
    vec2 c = c0 + amp * vec2(sin(t * 1.3 + s * 2.1) + 0.32 * sin(t * 3.7 + s), sin(t * 1.9 + s * 1.3) + 0.4 * cos(t * 4.3 + s * 3.0));
    vec2 d = q - c;
    float flap = 0.3 + 0.7 * abs(sin(t * 38.0 + s));
    float body = exp(-dot(d, d) / 30.0);
    float wing = exp(-(d.x * d.x / (220.0 * flap * flap) + d.y * d.y / 60.0));
    return max(body, 0.75 * wing);
}
float poolD(vec2 q, float grow, float crack) {
    vec2 rad = vec2(250.0, 62.0) * grow * (1.0 + 0.18 * fbm(q / 55.0 + 5.0, 3));
    if (rad.x < 1.0) return 60.0;
    vec2 u = (q - vec2(1432.0, 1040.0)) / rad;
    return (length(u) - 1.0) * rad.y - 22.0 * crack * grow;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float e;
    float s = ramp(f, 0.0, 71.0);
    float viewH = mix(1056.0, 996.0, s);
    vec2 hand = 4.0 * vec2(fbm(vec2(t * 0.45, 1.3), 2), fbm(vec2(t * 0.45, 7.7), 2))
        + vec2(-5.0, -2.5) * jiggle(f, 27.0, 1.6, 5.0) + vec2(1.5, 5.0) * jiggle(f, 54.0, 1.4, 4.5);
    vec2 q = camera(fragCoord, vec2(mix(960.0, 938.0, s), 1080.0 - 0.5 * viewH - 11.0) + hand, viewH, 0.0018 * fbm(vec2(t * 0.3, 4.1), 2), e);

    // ---- ground and the lamp: the light pool flickers; before each loss it dips and its rim pulls in ----
    vec3 lin = paintLayer(L_BG, q, e).rgb;
    float lum = luminance(lin);
    float warm = smoothstep(0.0, 0.10, lin.r - lin.b);
    float dip = exp(-pow((f - 25.5) / 1.3, 2.0)) + 0.5 * exp(-pow((f - 26.8) / 0.5, 2.0)) + exp(-pow((f - 52.5) / 1.3, 2.0))
        + 0.6 * exp(-pow((f - 51.2) / 0.5, 2.0));
    // small flicker dips through the shot, plus the two big ones
    float fdip = dip + 0.45 * exp(-pow((f - 9.5) / 0.7, 2.0)) + 0.35 * exp(-pow((f - 38.5) / 0.7, 2.0)) + 0.40 * exp(-pow((f - 61.0) / 0.7, 2.0))
        + 0.25 * exp(-pow((f - 47.0) / 0.5, 2.0));
    float rN = length((q - vec2(955.0, 520.0)) / vec2(780.0, 640.0));
    float flick = 1.0 + 0.025 * sin(t * 41.0) * sin(t * 13.7 + 1.0) - fdip * (0.10 + 0.30 * smoothstep(0.55, 1.0, rN));
    lin *= mix(1.0, flick, warm);
    float es = e * (1.0 + 2.0 * min(fdip, 1.0));          // shadow edges go soft with each dip
    float dens = 1.0 - 0.07 * min(fdip, 1.0);           // and less dense

    float mo = moth(q, t, 1.0, vec2(980.0, 250.0), vec2(380.0, 150.0)) + moth(q, t * 0.83 + 3.0, 4.7, vec2(1120.0, 640.0), vec2(300.0, 220.0));
    lin *= 1.0 - 0.30 * warm * min(mo, 1.0);
    float gAll = gust(f, 19.5) + 0.35 * gust(f, 27.0) + 0.3 * gust(f, 54.0);
    vec2 wd = normalize(WIND);
    vec2 wq = vec2(dot(q, wd), dot(q, vec2(-wd.y, wd.x)));
    float grit = smoothstep(0.25, 0.75, fbm(vec2(wq.x * 0.004 - f * 0.16, wq.y * 0.06), 3)) * smoothstep(0.3, 0.6, valueNoise(vec2(wq.x * 0.05 - f * 2.0, wq.y * 0.5)));
    lin += srgbToLinear(vec3(0.80, 0.62, 0.44)) * 0.07 * grit * min(gAll, 1.2) * (0.25 + 0.75 * warm);
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        float age = f - (17.5 + 2.6 * fi);
        if (age < 0.0 || age > 44.0) continue;
        vec2 pos = vec2(2000.0 - 260.0 * fi, 520.0 + 260.0 * fi) + wd * (46.0 + 7.0 * fi) * age * (1.0 - 0.004 * age) + vec2(0.0, -26.0 * abs(sin(age * (0.42 + 0.05 * fi))));
        vec2 d = rot2(age * (0.9 - 0.2 * fi) + fi) * (q - pos);
        float flat1 = 0.35 + 0.65 * abs(cos(age * 0.7 + fi));
        float x = d.x / 17.0;
        float inside = 7.5 * flat1 * (1.0 - x * x) - abs(d.y);
        float a = smoothstep(-0.6 * e, 0.8, inside) * step(abs(x), 1.0);
        vec2 d2 = q - pos - vec2(5.0, 9.0 + 16.0 * abs(sin(age * (0.42 + 0.05 * fi))));
        lin *= 1.0 - 0.35 * exp(-dot(d2, d2) / 150.0);
        lin = mix(lin, srgbToLinear(vec3(0.24, 0.16, 0.10)) * (0.6 + 0.6 * flat1), a);
    }

    // ---- the damp stain the ink leaves ----
    float crack = 1.0 - smoothstep(0.05, 0.16, lum);
    if (f > 65.0) {
        float st = covOf(poolD(q, 1.0, crack), 6.0) * smoothstep(0.25, 0.55, valueNoise(q / 16.0) * 0.6 + 0.4 * (0.5 + 0.5 * fbm(q / 45.0, 2)));
        lin *= 1.0 - 0.16 * st * ramp(f, 65.5, 69.0) * (1.0 - 0.30 * ramp(f, 69.5, 72.0));
    }

    vec3 shade = srgbToLinear(vec3(0.158, 0.153, 0.160)) + 0.010 * lin;
    float sh = 0.0;      // union of every shadow part

    // ---- middle shadow: the one that stays ----
    sh = covY(q, f, es);

    // ---- left shadow: breaks into petal-shaped bites from the hand and head down, from 27 ----
    if (f < 41.0) {
        float cov = (q.x < 900.0 && q.x > 300.0) ? covN(q, f, es) : 0.0;
        if (cov > 0.0 && f >= 26.0) {
            vec2 c = rot2(0.55) * q / vec2(16.0, 9.5);
            vec2 base = floor(c);
            float best = 1e9;
            vec2 bp = vec2(0.0), bid = vec2(0.0);
            for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
                vec2 id = base + vec2(float(i), float(j));
                vec2 pt = id + 0.15 + 0.7 * hash32(id).xy;
                float dd = length(c - pt);
                if (dd < best) { best = dd; bp = pt; bid = id; }
            }
            vec3 hc = hash32(bid + 17.0);
            vec2 cc = rot2(-0.55) * (bp * vec2(16.0, 9.5));
            float go = letGo(cc, hc.z, f);
            vec2 lc = rot2((hc.x - 0.5) * 0.8) * ((c - bp) * vec2(16.0, 9.5));
            float x = lc.x / 9.0;
            float lensD = max(abs(lc.y) / max(5.0 * (1.0 - x * x), 0.3), abs(x));
            float k = (f - go) / 0.45 - min(lensD, 1.8);
            cov *= 1.0 - smoothstep(-0.06, 0.06, k);
        }
        sh = max(sh, cov);

        if (f >= 26.5) {
            float pet = 0.0;
            for (int i = 0; i < 560; i++) {
                vec3 h = hash32(vec2(float(i), 3.0));
                vec2 o = vec2(361.0, 190.0) + h.xy * vec2(450.0, 890.0);
                float go = letGo(o, h.z, f);
                float age = f - go;
                if (age <= 0.0 || age > 14.0) continue;
                vec3 g = hash32(vec2(float(i), 11.0));
                bool faller = g.x > 0.84;
                vec2 pos;
                if (faller) {
                    // drops low and skitters along the asphalt in fits and starts
                    float sk = age + 0.8 * sin(age * 1.7 + 6.28 * g.y);
                    pos = o + vec2(-5.0 - 4.0 * g.z, 3.0) * sk + vec2(0.0, 16.0 * (1.0 - exp(-age / 2.0)));
                } else {
                    vec2 dir = rot2((g.x - 0.5) * 1.0) * WIND;
                    pos = o + dir * ((10.0 + 14.0 * g.z) * age + (1.6 + 2.8 * g.y) * age * age)
                        + vec2(sin(age * 0.7 + 6.28 * g.z), cos(age * 0.55 + 6.28 * g.x)) * 10.0 * min(age, 3.0) / 3.0;
                }
                vec2 d = q - pos;
                if (dot(d, d) > 1100.0) continue;
                if (covN(o, go, 1.0) < 0.5) continue;
                d = rot2(6.28 * g.z + age * (faller ? 0.15 : 0.25 + 0.55 * g.y)) * d;
                float size = (0.65 + 1.05 * g.y) * (1.0 - 0.35 * age / 14.0) * (1.0 + 0.22 * sin(age * (0.8 + 0.6 * g.x) + 6.28 * g.y)) * (1.0 - ramp(f, 38.5, 41.0));
                float flip = faller ? 0.8 : abs(cos(age * (0.6 + 0.5 * g.z) + 6.28 * g.x));
                float a = petalShape(d, 11.0 * size, (1.6 + 4.6 * flip) * size, e) * step(0.05, size);
                a *= step(0.3, age) * (1.0 - step(faller ? 14.0 : 10.0, age));
                pet = max(pet, a);
            }
            sh = max(sh, pet);
        }
    }

    // ---- right shadow: buckles at 54, melts into the ground 55-63.5, the pool spreads, settles and soaks in ----
    if (f < 71.0 && q.x > 960.0) {
        float dl;
        float cov = covMelt(q, f, es, dl);
        float dArm = sdArmM(q, f);
        if (mM(f) <= 0.0) {
            sh = max(sh, max(cov, covOf(dArm, es)));
        } else {
            float shrink = ramp(f, 65.5, 70.5);
            float grow = spring(f, 57.5, 2.0, 6.5) * (1.0 - 0.35 * shrink);
            float dp = poolD(q, grow, crack);
            float d = smin(min(dl, 60.0), dp, 26.0);
            float body = max(cov, covOf(d, max(es, 0.8)));
            body = max(body, covOf(dArm, es));
            float n = 0.55 + 0.45 * fbm(q / 26.0, 3) * 0.8 + 0.2 * fbm(q / 70.0, 2);
            body *= 1.0 - smoothstep(-0.03, 0.03, shrink * 1.25 - n);
            sh = max(sh, body);
        }
    }

    lin = mix(lin, shade, clamp(sh, 0.0, 1.0) * dens);

    // ---- rain from 59.5, more and more toward 72: a dark hit, one thin ring opening flat in the ground's
    //      perspective and fading, a wet spot that stays; the asphalt darkens in patches as it gets wet ----
    if (f > 59.0) {
        float wetAll = ramp(f, 61.0, 72.0) * smoothstep(0.50, 0.80, 0.5 + 0.5 * fbm(q / 70.0 + 3.0, 3));
        lin *= 1.0 - 0.13 * wetAll * (1.0 - 0.6 * sh);
        for (int i = 0; i < 64; i++) {
            float fi = float(i);
            vec3 h = hash32(vec2(fi, 41.0));
            float t0 = 59.5 + 12.5 * sqrt((fi + 0.6 * h.z) / 64.0);
            vec2 c = vec2(180.0 + 1560.0 * h.x, 80.0 + 980.0 * h.y);
            if (i == 7) c = vec2(925.0, 430.0);
            if (i == 15) c = vec2(958.0, 770.0);
            if (i == 22) c = vec2(890.0, 300.0);
            if (i == 33) c = vec2(1000.0, 620.0);
            float age = f - t0;
            if (age < 0.0) continue;
            vec2 v = (q - c) * vec2(1.0, 1.9);
            float r = length(v);
            if (r > 80.0) continue;
            float hs = hash11(fi * 7.0 + 2.0);
            float hit = (1.0 - smoothstep(2.0, 3.6, r)) * (1.0 - smoothstep(0.7, 1.7, age));
            float rr = 3.0 + (20.0 + 14.0 * hs) * (1.0 - exp(-age / 2.0));
            float ring = exp(-pow((r - rr) / (0.9 + 0.25 * age), 2.0)) * smoothstep(0.2, 0.8, age) * exp(-age / 2.4);
            float wr = (8.0 + 8.0 * hs) * (1.0 + 0.25 * fbm(v / 9.0 + fi, 2));
            float wet = (1.0 - smoothstep(wr - 2.0, wr + 2.0, r)) * smoothstep(0.3, 1.5, age);
            float lit = 1.0 - sh;
            lin *= 1.0 - (0.55 * hit + 0.45 * ring + 0.20 * wet) * lit;
            lin += srgbToLinear(vec3(0.80, 0.58, 0.38)) * (0.035 * ring + 0.010 * wet) * sh;
        }
    }
    return lin;
}
