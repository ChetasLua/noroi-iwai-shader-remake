// c4 p3  hammer and nail (c4b.png), 9 frames. The hammer swings down out of the top right, lands on frame 3:
// the nail is driven, the burst explodes, sparks fly, the cursed flame erupts, the hammer bounces.
// Layers: bg (speed lines), burst, spark, flame, nail, hammer. See ../RIG.md.
#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.2

const vec2 PIVH = vec2(2050.0, 250.0);     // the hand, out of frame along the handle
const vec2 HIT = vec2(930.0, 700.0);       // nail head
const float TC = 2.75;                     // contact
const float P0 = 58.0;                     // how far the nail stands proud before the blow
const float REACH = 1130.0;                // pivot to hammer face
const vec2 SPK[9] = vec2[9](vec2(645.0, 215.0), vec2(545.0, 340.0), vec2(268.0, 478.0), vec2(430.0, 698.0), vec2(540.0, 868.0),
                            vec2(1272.0, 868.0), vec2(1470.0, 700.0), vec2(1350.0, 490.0), vec2(1262.0, 570.0));

float nailUp(float f) { float x = f - TC; return x < 0.0 ? P0 : P0 * exp(-2.6 * x) * cos(2.0 * x); }   // driven home in one frame
float hamAng(float f) {
    if (f < 0.9) return 0.50 + 0.07 * sin(1.5708 * max(f, 0.0) / 0.9);            // still rising: anticipation
    if (f < TC) { float x = (f - 0.9) / (TC - 0.9); return mix(0.57, asin(P0 / REACH), pow(x, 2.4)); }
    float x = f - TC;                                                             // rides the nail down, recoils, hangs, settles
    return asin(clamp(nailUp(f) / REACH, -0.2, 0.2)) + 0.065 * exp(-0.55 * x) * abs(sin(0.95 * x));
}
vec2 hamPose(vec2 q, float f) {
    vec2 p = turn(q, PIVH, hamAng(f), 1.0);
    // the handle whips: the head trails on the way down and rings after the hit
    float flex = -0.05 * smoothstep(1.2, 2.6, f) * (1.0 - step(TC, f)) + 0.035 * jiggle(f, TC, 7.0, 7.0);
    return bend(p, vec2(1560.0, 250.0), vec2(-1.0, 0.0), flex, 320.0);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    f += 0.4;                                                   // this part starts 0.4 frame after its cut at 30 fps
    float x = f - TC;
    float hit = step(0.0, x) * exp(-max(x, 0.0) * 0.8);
    float th = hamAng(f);

    // ---- camera: watches the hammer come, drops with the blow ----
    float pre = 1.0 - smoothstep(1.2, TC, f);
    float vh = mix(985.0, 1040.0, pre) * (1.0 - 0.04 * hit);
    vec2 c = vec2(mix(960.0, 990.0, pre), mix(545.0, 522.0, pre)) + hit * vec2(10.0 * sin(f * 9.0), 30.0 * cos(x * 1.9));
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 2.0, REF_SIZE - half_ - 2.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.012 * hit * sin(x * 2.4), e);
    vec2 rq = q - HIT;

    // ---- speed lines stream outward (two zoom phases cross-faded), nothing but black behind the action ----
    vec3 lin = vec3(0.0);
    for (int k = 0; k < 2; k++) {
        float ph = fract(f / 2.6 + 0.5 * float(k));
        float sc = mix(1.0, 0.90, ph);
        float w = 1.0 - abs(2.0 * ph - 1.0);
        vec2 pb0 = HIT + rq * sc;
        float clear = smoothstep(8.0, 16.0, min(min(layerDist(L_HAMMER, pb0), layerDist(L_BURST, pb0)), layerDist(L_SPARK, pb0)));
        lin += w * clear * paintLayer(L_BG, pb0, e).rgb;      // only the speed lines: the drawn hammer, burst and sparks are layers
    }
    float dc = length(rq * vec2(0.80, 1.0));
    lin *= smoothstep(330.0, 440.0, dc) * (0.8 + 0.5 * hit);

    // ---- poses ----
    float proud = nailUp(f);
    vec2 nOff = vec2(7.0 * jiggle(f, TC, 9.0, 7.0), -proud);
    vec2 pH = hamPose(q, f);

    // ---- the burst ----
    if (x > 0.0) {
        float sB = 1.0 + 0.16 * exp(-0.9 * x) * cos(1.6 * x) - 0.95 * exp(-3.0 * x);
        float an = atan(rq.y, rq.x + 1e-4);
        sB *= 1.0 + 0.07 * (valueNoise(vec2(an * 5.0 + 20.0, floor(f / 1.25) * 7.3)) - 0.5);
        vec2 pb = HIT + rot2(0.03 * sin(floor(f / 1.25) * 2.0)) * rq / max(sB, 0.05);
        vec4 b = paintLayer(L_BURST, pb, e);
        float core = max(paintLayer(L_HAMMER, pb, e).a, paintLayer(L_NAIL, pb, e).a) * (1.0 - smoothstep(210.0, 300.0, length(pb - HIT)));
        lin = mix(lin, vec3(1.0), max(b.a, core));
        float dB = layerDist(L_BURST, pb);
        lin += vec3(1.0) * 0.5 * hit * exp(-max(dB, 0.0) / 16.0) * (1.0 - smoothstep(30.0, 56.0, dB));

        // sparks: thrown out a beat later, each one spinning and twinkling on its own
        float xs = x - 0.3;
        if (xs > 0.0) {
            float gS = 1.05 - 0.80 * exp(-1.3 * xs);
            vec2 ps = HIT + rq / gS;
            int best = 0; float bd = 1e9;
            for (int i = 0; i < 9; i++) { float d = length(ps - SPK[i]); if (d < bd) { bd = d; best = i; } }
            float fi = float(best);
            float tw = 1.0 + 0.40 * sin(f * 2.6 + fi * 1.9);
            ps = SPK[best] + rot2(0.9 * sin(f * 0.9 + fi * 2.3)) * (ps - SPK[best]) / tw;
            lin = over(lin, paintLayer(L_SPARK, ps, e));
        }
        // shards knocked off the nail head
        for (int i = 0; i < 10; i++) {
            float fi = float(i);
            float a = mix(-2.9, -0.25, hash11(fi + 2.0));
            float v = mix(150.0, 290.0, hash11(fi + 31.0));
            float s0 = (1.0 - exp(-0.7 * max(x - 0.55, 0.0))) / 0.7, s1 = (1.0 - exp(-0.7 * x)) / 0.7;
            vec2 dir = vec2(cos(a), sin(a));
            vec2 A = HIT + dir * v * s0 + vec2(0.0, 7.0 * max(x - 0.55, 0.0) * max(x - 0.55, 0.0));
            vec2 B = HIT + dir * v * s1 + vec2(0.0, 7.0 * x * x);
            float d = sdSegment(q, A, B) - mix(2.0, 5.0, hash11(fi + 8.0)) * exp(-0.25 * x);
            lin = mix(lin, vec3(1.0), (1.0 - smoothstep(-e, e, d)) * step(x, 5.5));
        }
    }

    // ---- the cursed flame on the nail: a wisp before, an eruption after ----
    {
        vec2 B0 = vec2(930.0, 1090.0);
        float sF = x < 0.0 ? 0.50 + 0.06 * sin(f * 3.3) : 1.0 + 0.42 * exp(-0.55 * x) * cos(1.1 * x) - 0.5 * exp(-2.5 * x);
        vec2 pf = q - nOff * vec2(1.0, 0.6);
        pf = B0 + (pf - B0) / vec2(mix(1.0, sF, 0.45), sF);
        float h = clamp((1080.0 - pf.y) / 380.0, 0.0, 1.0);
        float blow = x > 0.0 ? exp(-0.9 * x) * cos(1.3 * x) : 0.0;                // blown out sideways by the strike, curls back in
        pf.x = 930.0 + (pf.x - 930.0) / (1.0 + 0.9 * blow * h);
        pf.x += h * (20.0 * sin(pf.y * 0.022 + f * 1.9) + 9.0 * sin(pf.y * 0.051 - f * 3.1));
        pf.y += h * 12.0 * sin(pf.x * 0.03 + f * 2.3);
        vec4 fl = paintLayer(L_FLAME, pf, e);
        fl.rgb *= 0.8 + 0.25 * sin(f * 4.0) + 0.9 * hit;
        float dFl = layerDist(L_FLAME, pf);
        lin += srgbToLinear(vec3(0.0, 0.35, 1.0)) * (0.25 + 0.6 * hit) * exp(-max(dFl, 0.0) / 14.0) * (1.0 - smoothstep(28.0, 54.0, dFl)) * boxMask(pf, vec2(4.0), REF_SIZE - 4.0, 4.0);
        lin = over(lin, fl);
    }

    // ---- nail, then the hammer with its smear ----
    lin = over(lin, paintLayer(L_NAIL, q - nOff, e));
    float swing = smoothstep(1.3, 1.9, f) * (1.0 - smoothstep(TC + 0.2, TC + 0.9, f));
    if (swing > 0.0) for (int k = 3; k >= 1; k--) {
        vec4 g = paintLayer(L_HAMMER, hamPose(q, f - 0.22 * float(k)), e);
        lin = mix(lin, mix(g.rgb, vec3(1.0), 0.6), g.a * swing * 0.42 / float(k));
    }
    vec4 hm = paintLayer(L_HAMMER, pH, e);
    hm.rgb = mix(hm.rgb, vec3(1.0), 0.5 * hit * (1.0 - smoothstep(150.0, 420.0, length(pH - HIT))));   // lit by the burst
    lin = over(lin, hm);

    lin += vec3(1.2) * step(0.0, x) * exp(-max(x, 0.0) * 2.0) * exp(-length(rq) / 130.0);   // the blow lights its own spot; no veil, no flash on the cut
    return lin;
}
