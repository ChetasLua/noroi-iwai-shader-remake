// c4 p1  the fist (c3c.png), 9 frames. Pulled back and loose -> drives up at the lens -> clenches with a shock.
// Layers: bg (rubble), arc (the drawn lightning), fist (hand, wraps, sleeve). See ../RIG.md.
#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.32

const vec2 PIV = vec2(700.0, 1080.0);      // forearm leaves the frame here
const vec2 WRIST = vec2(800.0, 700.0);
const vec2 FC = vec2(930.0, 400.0);        // middle of the fist
const vec2 THB = vec2(1330.0, 480.0);      // thumb base
const float THIT = 0.5;                    // the punch arrives out of the white frame
const float TS = 4.3;                      // the squeeze

// 0 = pulled-back start pose, 1 = as drawn; dips below 0 (anticipation) and overshoots 1
float drivePos(float f) {
    float x = max(f - THIT, 0.0);
    return 1.0 + 0.24 * exp(-0.8 * x) * cos(1.1 * x);
}
// 0 loose, 1 as drawn, above 1 squeezed harder: closes over a frame and a half, one overshoot, back
float clench(float f) { return ramp(f, TS, TS + 1.5) + 0.30 * bump(f, TS + 0.7, 1.8); }

vec2 fistPose(vec2 q, float f) {
    float pos = drivePos(f), posL = drivePos(f - 0.9);
    float c = clench(f);
    vec2 p = q;
    p.y -= mix(84.0, 0.0, pos);
    p.x -= mix(-26.0, 0.0, pos);
    float strain = smoothstep(TS + 1.4, TS + 2.4, f);
    p += strain * 1.5 * vec2(sin(f * 5.3), cos(f * 6.7));                    // the arm shakes with the effort
    p = stretch(p, PIV, vec2(mix(0.83, 1.0, pos)), 1.0);
    p = turn(p, PIV, mix(-0.075, 0.0, pos), 1.0);
    p = bend(p, WRIST, vec2(0.2, -1.0), mix(-0.14, 0.0, posL), 150.0);       // wrist arrives after the forearm
    // the wrist wrap bunches as the tendons pull
    p = stretch(p, WRIST + vec2(0.0, 60.0), vec2(1.0 + 0.04 * c, 1.0 - 0.07 * c), ellipseMask(p, vec2(800.0, 790.0), vec2(300.0, 150.0), 120.0));
    p = stretch(p, FC, vec2(mix(1.05, 0.975, c), mix(1.035, 0.975, c)), ellipseMask(p, FC, vec2(430.0, 330.0), 220.0));
    p.y += 15.0 * c * ellipseMask(p, vec2(930.0, 190.0), vec2(430.0, 130.0), 120.0);        // the knuckle row rises
    p = turn(p, THB, mix(0.10, -0.025, c), ellipseMask(p, vec2(1225.0, 420.0), vec2(175.0, 125.0), 70.0));
    // little finger side curls in last
    p = turn(p, vec2(1250.0, 250.0), mix(-0.07, 0.0, clench(f - 0.6)), ellipseMask(p, vec2(1250.0, 170.0), vec2(120.0, 110.0), 60.0));
    // torn wrap ends flap behind the move
    float fl = 0.15 * jiggle(f, THIT, 3.0, 4.0) + 0.22 * jiggle(f, TS + 1.0, 4.0, 5.0) + 0.05 * sin(f * 2.1);   // whip two frames after the hand
    p = sway(p, vec2(660.0, 380.0), 150.0, fl, ellipseMask(p, vec2(600.0, 430.0), vec2(75.0, 120.0), 50.0));
    p = sway(p, vec2(860.0, 880.0), 140.0, -1.3 * fl, ellipseMask(p, vec2(950.0, 925.0), vec2(95.0, 70.0), 50.0));
    return p;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float pos = drivePos(f);
    float hit = step(THIT, f) * exp(-(f - THIT) * 0.75);
    vec3 cyan = srgbToLinear(vec3(0.36, 0.86, 1.00));
    vec3 blue = srgbToLinear(vec3(0.08, 0.50, 1.00));

    // ---- camera: follows the fist up, punches in when it stops, then trembles ----
    if (f < 0.4) return vec3(1.25);                                           // the cut is one pure white frame
    float arr = exp(-0.85 * max(f - THIT, 0.0));                             // lands big, settles back over four frames
    float sq = step(TS + 0.4, f) * exp(-max(f - TS - 0.4, 0.0) * 0.9);
    float vh = 800.0 / (1.0 + 0.52 * arr) * (1.0 - 0.03 * sq) * (1.0 - 0.010 * max(f - THIT, 0.0));
    vec2 c = vec2(945.0, 455.0);
    c += (hit * 12.0 + sq * 6.0) * vec2(sin(f * 7.1), cos(f * 5.9));
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 14.0, REF_SIZE - half_ - 14.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, -0.012 * (1.0 - clamp(pos, 0.0, 1.0)) + 0.006 * hit * sin(f * 3.0), e);

    // ---- rubble: slides down against the punch, jolts on the stop ----
    vec2 qb = q + vec2(-6.0 * pos, -11.0 * clamp(pos, -0.3, 1.1)) + hit * 7.0 * vec2(cos(f * 6.3), sin(f * 8.1));
    qb = clamp(qb, vec2(1.0), REF_SIZE - 1.0);
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    vec3 s = pow(clamp(lin, 0.0, 1.0), vec3(1.0 / 2.2));
    s = clamp((s - 0.5) * 1.22 + 0.5, 0.0, 1.0);
    lin = pow(s, vec3(2.2)) * (0.86 + 0.5 * hit);

    // dust and chips shaken off the rubble by the shock
    float x = f - THIT;
    if (x > 0.0) {
        for (int i = 0; i < 14; i++) {
            float fi = float(i);
            vec2 P0 = vec2(mix(60.0, 1860.0, hash11(fi + 3.0)), mix(640.0, 1000.0, hash11(fi + 41.0)));
            if (P0.x > 560.0 && P0.x < 1120.0) P0.x += 620.0;
            vec2 v = vec2(mix(-9.0, 9.0, hash11(fi + 77.0)), -mix(16.0, 34.0, hash11(fi + 91.0)));
            vec2 pp = P0 + v * x + vec2(0.0, 3.4 * x * x);
            vec2 d = rot2(fi + x * mix(-0.9, 0.9, hash11(fi + 5.0))) * (qb - pp);
            float sz = mix(5.0, 13.0, hash11(fi + 19.0));
            float sd = max(abs(d.x) - sz, abs(d.y) + 0.45 * d.x - 0.6 * sz);
            if (sd < 3.0) {
                vec3 chip = paintLayer(L_BG, P0, e).rgb * 0.45;
                lin = over(lin, celShape(sd, pow(chip, vec3(1.0 / 2.2)), vec3(0.06, 0.07, 0.12), 1.4, e));
            }
            // a puff where it broke off
            vec2 u = (qb - P0 - vec2(v.x * 0.5 * x, -9.0 * x)) / (vec2(34.0, 20.0) * (1.0 + 0.55 * x));
            lin = mix(lin, vec3(0.20, 0.25, 0.36), 0.42 * exp(-0.5 * x) * (1.0 - smoothstep(0.75, 1.0, length(u) + 0.25 * fbm(u * 2.0 + fi, 2))));
        }
    }

    // ---- the fist and its lightning ----
    vec2 pF = fistPose(q, f);
    float dF = layerDist(L_FIST, pF);
    float inF = boxMask(pF, vec2(4.0), REF_SIZE - 4.0, 4.0);
    float charge = 0.55 + 0.45 * sin(f * 4.3) * sin(f * 1.7 + 1.0) + 1.6 * hit + 1.0 * sq;
    // the drawn arcs: crawl around the hand in sectors that switch on and off, and jump outward on the stop
    for (int k = 0; k < 2; k++) {
        float fk = float(k);
        vec2 pa = pF;
        pa = turn(pa, FC, fk * 0.47 + 0.05 * sin(f * 3.1 + fk), 1.0);
        float tick = floor((f + fk * 0.7) / 1.3);
        float grow = 1.0 + 0.05 * (hash11(tick + 9.0 * fk) - 0.5) + 0.09 * hit + 0.07 * fk;
        pa = FC + (pa - FC) / grow;
        float sec = floor((atan(pa.y - FC.y, pa.x - FC.x + 1e-4) + 3.1416) * 1.75);
        float on = step(mix(0.42, 0.12, clamp(hit * 1.5, 0.0, 1.0)) + 0.25 * fk, hash12(vec2(sec + 20.0 * fk, tick)));
        float dA = layerDist(L_ARC, pa);
        lin += (1.0 - fk) * boxMask(pa, vec2(4.0), REF_SIZE - 4.0, 4.0) * (1.0 - smoothstep(30.0, 56.0, dA)) * (blue * 0.50 * exp(-max(dA, 0.0) / 20.0) + cyan * 0.6 * exp(-max(dA, 0.0) / 8.0)) * (0.5 + 0.7 * charge);
        vec4 a = paintLayer(L_ARC, pa, e);
        a.a *= smoothstep(0.10, 0.34, luminance(a.rgb));     // only the bolt itself, never the dark fringe traced with it
        a.rgb = mix(a.rgb, vec3(1.0), 0.35 * hit) * (1.0 + 0.5 * charge);
        a.a *= on * boxMask(pa, vec2(4.0), REF_SIZE - 4.0, 4.0);
        lin = over(lin, a);
    }
    lin += inF * blue * 0.30 * (0.4 + charge) * exp(-max(dF, 0.0) / 22.0) * (1.0 - smoothstep(30.0, 56.0, dF)) * step(0.0, dF);
    vec4 fist = paintLayer(L_FIST, pF, e);
    // cyan light from the arcs on the edge of the hand (never along the frame-bottom cut)
    float rim = exp(min(dF, 0.0) / 11.0) * (1.0 - smoothstep(900.0, 1000.0, pF.y));
    fist.rgb += cyan * rim * (0.10 + 0.30 * charge);
    // the knuckles tighten: skin blanches a little as the fist closes
    float cl = clench(f);
    fist.rgb = mix(fist.rgb, fist.rgb * vec3(1.06, 1.03, 1.0), 0.6 * cl * ellipseMask(pF, vec2(900.0, 190.0), vec2(420.0, 150.0), 120.0));
    lin = over(lin, fist);

    // shock lines racing out of frame on the stop
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
    float ang = atan(uv.y, uv.x + 1e-5);
    float ray = step(0.78, hash11(floor(ang * 46.0) + 3.0 + floor(f / 0.8) * 7.0));
    float edge = smoothstep(0.50 + 0.12 * x, 1.0 + 0.12 * x, length(uv));
    lin = mix(lin, vec3(1.0), ray * edge * step(0.30, hit));                 // solid white, two frames, never a veil
    return lin;
}
