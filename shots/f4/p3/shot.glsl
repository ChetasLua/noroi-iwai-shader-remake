// f4 p3  the palm closes on the slash and holds it, RIGGED (see ../RIG.md). f0 the hand is open, every finger thrown
// out from the grip; they slam shut one after another (top finger first, thumb last), each pressing into the
// blade and settling, the palm recoiling along the slash. Held: each finger trembles on its own, the forearm flexes,
// cracks pulse, sparks spit. f9 the slash shoves the hand back; the grip slips and re-clenches finger by finger.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.3

const vec2 K = vec2(880.0, 572.0);                 // where the palm meets the slash
const vec2 SD = vec2(0.9008, 0.4342);              // slash direction (down-right)
const vec2 SN = vec2(-0.4342, 0.9008);             // its normal
const vec2 BD = vec2(0.9120, -0.4102);             // sky streak direction (up-right)
const vec2 WRIST = vec2(1380.0, 560.0);

float streaks(vec2 q, float f, float dens, float seed) {
    float along = dot(q, BD), across = dot(q, vec2(-BD.y, BD.x));
    float row = floor(across / 10.0);
    float r = hash12(vec2(row, seed)), r2 = hash12(vec2(row, seed + 9.0));
    float ph = fract(along / (500.0 + 900.0 * r2) + r * 7.0 - f * (0.28 + 0.3 * r2));
    float body = smoothstep(0.0, 0.3, ph) * (1.0 - smoothstep(0.36, 0.40, ph));
    float th = 1.0 - smoothstep(0.08 + 0.3 * r2, 0.12 + 0.34 * r2, abs(fract(across / 10.0) - 0.5));
    return step(1.0 - dens, r) * body * th;
}

// one finger: rides the palm pose p. o = 1 thrown open (spread out from the grip, uncurled and lengthened),
// 0 as drawn, below 0 crushed in past the drawing. str = strain tremble.
vec2 finger(vec2 p, vec2 pivot, vec2 outDir, float mag, float ang, float o, float f, float k, float str) {
    float oo = max(o, 0.0);
    p -= outDir * mag * o;
    p = turn(p, pivot, ang * o, 1.0);
    p = stretch(p, pivot, vec2(1.0 + 0.10 * oo - 0.04 * max(-o, 0.0)), 1.0);   // open fingers read longer
    return p - (1.3 + 2.6 * str) * vec2(sin(f * k), cos(f * (k * 1.37 + 0.5)));
}
// one finger's opening over time: thrown open (anticipation spread on the blade's arrival), slammed shut in 1.2
// frames (accelerating), crushing past the drawing, settling into a held clench; slips on the shove and re-grips.
float fOpen(float f, float a, float slip) {
    float x = clamp((f - a) / 1.2, 0.0, 1.0);
    float shut = 1.0 + 0.14 * bump(f, a - 2.6, 2.4) - 1.32 * x * x;
    float d = max(f - a - 1.2, 0.0);
    float held = -0.06 - 0.26 * exp(-d / 0.9) * cos(1.9 * d);
    return (f < a + 1.2 ? shut : held) + slip * bump(f, 9.0 + (a - 3.0), 3.4) - 0.04 * ramp(f, 10.0 + (a - 3.0), 13.0 + (a - 3.0));
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float close = step(9.0, f);
    float g = f - 9.0 * close;
    float hit = exp(-g / 1.7);
    float pulse = 0.5 + 0.5 * sin(f * 2.4);
    float grip = snap(f, 4.6, 3.0);                    // the moment the grip locks

    vec2 c; float vh;
    if (close < 0.5) { vh = mix(1000.0, 900.0, ramp(f, 0.0, 9.0)); c = mix(vec2(960.0, 540.0), vec2(930.0, 550.0), ramp(f, 0.0, 9.0)); }
    else             { vh = mix(680.0, 590.0, ramp(g, 0.0, 9.0));  c = mix(vec2(900.0, 560.0), K + vec2(20.0, 0.0), ramp(g, 0.0, 9.0)); }
    vh *= 1.0 + 0.06 * exp(-max(f - 4.7, 0.0) / 1.8) * step(4.4, f) + 0.07 * hit * close;
    vh = min(vh, 1040.0);
    float shake = 3.0 + 14.0 * exp(-max(f - 4.7, 0.0) / 2.0) * step(4.4, f) + 12.0 * hit * close;
    c += shake * vec2(sin(f * 2.9 + 0.3), cos(f * 3.7));
    c = clamp(c, vec2(vh * 8.0 / 9.0 + 1.0, vh * 0.5 + 1.0), REF_SIZE - vec2(vh * 8.0 / 9.0 + 1.0, vh * 0.5 + 1.0));
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.02 * sin(f * 2.1) * (0.4 + hit), e);

    // sky with streaks tearing along its grain
    vec3 lin = paintLayer(L_BG, clamp(q, vec2(0.5), REF_SIZE - 0.5), e).rgb;
    lin = mix(lin, srgbToLinear(vec3(0.02, 0.0, 0.005)), 0.85 * streaks(q, f, 0.4, 3.0));
    lin += srgbToLinear(vec3(0.95, 0.12, 0.12)) * 0.6 * streaks(q + vec2(0.0, 311.0), f * 1.3, 0.3, 21.0);

    // ---- palm: scale punch about the grip, slides along the slash (never across it), forearm flexes ----
    float punch = 0.10 * exp(-max(f - 4.7, 0.0) / 1.8) * step(4.4, f) + 0.08 * exp(-g / 1.4) * close + 0.04 * exp(-f / 1.2);
    float along = 30.0 * (1.0 - ramp(f, 0.0, 4.8)) - 34.0 * exp(-g / 2.2) * cos(g * 1.5) * close + 6.0 * grip * exp(-max(f - 5.5, 0.0) / 3.0);
    vec2 pb = K + (q - K) / (1.0 + punch);
    pb -= SD * along;
    pb -= SN * 1.2 * sin(f * 4.1);
    pb = bend(pb, WRIST, vec2(1.0, 0.1), 0.012 * sin(f * 1.7) - 0.015 * hit * close + 0.01 * grip, 120.0);
    pb = stretch(pb, vec2(1650.0, 600.0), vec2(1.0, 1.0 + 0.012 * pulse + 0.015 * hit * close), smoothstep(1350.0, 1500.0, pb.x));
    vec4 hb = paintLayer(L_BASE, pb, e);
    float dh = layerDist(L_BASE, pb);

    // ---- fingers: open on the blade's arrival, slam shut as a smear one after another, crush, hold and tremble ----
    float strain = smoothstep(4.2, 5.6, f);
    float oB = fOpen(f, 3.0, 0.10), oC = fOpen(f, 3.2, 0.12), oD = fOpen(f, 3.4, 0.12), oE = fOpen(f, 3.6, 0.10), oA = fOpen(f, 3.85, 0.08);
    float sq = 0.02 * pulse * strain;
    vec2 qE = finger(pb, vec2(600.0, 880.0), vec2(-0.50, 0.87), 150.0, 0.34, oE - sq, f, 3.9, strain);
    vec2 qD = finger(pb, vec2(470.0, 690.0), vec2(-0.92, 0.38), 150.0, 0.30, oD - sq, f, 4.6, strain);
    vec2 qC = finger(pb, vec2(430.0, 470.0), vec2(-0.95, -0.30), 150.0, 0.30, oC - sq, f, 5.3, strain);
    vec2 qB = finger(pb, vec2(840.0, 230.0), vec2(-0.55, -0.83), 150.0, 0.38, oB - sq, f, 4.2, strain);
    vec2 qA = finger(pb, vec2(1240.0, 90.0), vec2(0.57, -0.82), 120.0, 0.40, oA - sq, f, 3.4, strain);
    vec4 hE = paintLayer(L_FE, qE, e);
    vec4 hD = paintLayer(L_FD, qD, e);
    vec4 hC = paintLayer(L_FC, qC, e);
    vec4 hB = paintLayer(L_FB, qB, e);
    vec4 hA = paintLayer(L_FA, qA, e);
    // smear drawings: while a finger slams (o falling fast) it is drawn stretched along its path, the trailing
    // copies flattened to the hand's light tone with dry-brush streaks: the in-between of open and shut
    vec3 handLt = srgbToLinear(vec3(0.86, 0.78, 0.73));
    float smE = step(3.6, f) * step(f, 4.85), smD = step(3.4, f) * step(f, 4.65), smC = step(3.2, f) * step(f, 4.45);
    float smB = step(3.0, f) * step(f, 4.25), smA = step(3.85, f) * step(f, 5.1);
    vec4 smear = vec4(0.0);
    for (int i = 1; i <= 3; i++) {
        float k = float(i) / 3.0;
        float back = 0.55 * k;                                    // how far back along the path (in o units)
        vec4 s1 = paintLayer(L_FE, finger(pb, vec2(600.0, 880.0), vec2(-0.50, 0.87), 150.0, 0.34, oE + back, f, 3.9, 0.0), e) * smE;
        vec4 s2 = paintLayer(L_FD, finger(pb, vec2(470.0, 690.0), vec2(-0.92, 0.38), 150.0, 0.30, oD + back, f, 4.6, 0.0), e) * smD;
        vec4 s3 = paintLayer(L_FC, finger(pb, vec2(430.0, 470.0), vec2(-0.95, -0.30), 150.0, 0.30, oC + back, f, 5.3, 0.0), e) * smC;
        vec4 s4 = paintLayer(L_FB, finger(pb, vec2(840.0, 230.0), vec2(-0.55, -0.83), 150.0, 0.38, oB + back, f, 4.2, 0.0), e) * smB;
        vec4 s5 = paintLayer(L_FA, finger(pb, vec2(1240.0, 90.0), vec2(0.57, -0.82), 120.0, 0.40, oA + back, f, 3.4, 0.0), e) * smA;
        float a5 = max(max(max(s1.a, s2.a), max(s3.a, s4.a)), s5.a);
        float brush = 0.55 + 0.45 * step(0.35 + 0.4 * k, hash12(vec2(floor(dot(q, vec2(0.40, 0.92)) / 7.0), float(i))));
        smear = max(smear, vec4(handLt, a5 * brush * (1.0 - 0.25 * k)));
    }
    // the palm's inside, drawn: where a finger has left its drawn place the hollow of the palm shows, in shadow
    float rest = max(max(paintLayer(L_FE, pb, e).a, paintLayer(L_FD, pb, e).a), max(max(paintLayer(L_FC, pb, e).a, paintLayer(L_FB, pb, e).a), paintLayer(L_FA, pb, e).a));
    float hollow = rest * smoothstep(0.02, 0.25, max(max(oB, oC), max(oD, oE)));
    if (hollow > 0.0) {
        vec3 palmSh = srgbToLinear(vec3(0.52, 0.20, 0.21)), palmDk = srgbToLinear(vec3(0.30, 0.10, 0.12));
        vec3 pc = mix(palmSh, palmDk, smoothstep(140.0, 380.0, length(pb - vec2(560.0, 600.0))));
        float crease = min(min(abs(length(pb - vec2(820.0, 860.0)) - 330.0), abs(length(pb - vec2(380.0, 300.0)) - 360.0)), abs(length(pb - vec2(900.0, 480.0)) - 260.0));
        pc = mix(pc, srgbToLinear(vec3(0.07, 0.035, 0.04)), (1.0 - smoothstep(1.2, 1.2 + 1.5 * e, crease)) * 0.85);
        hb = vec4(mix(hb.rgb, pc, hollow), max(hb.a, hollow));
    }
    // forearm tendons stand out under the strain: thin tapered ink strokes with a light ridge above each
    float ten = 0.0, ridge = 0.0;
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        vec2 a0 = vec2(1450.0 + 20.0 * fi, 470.0 + 70.0 * fi), a1 = vec2(1760.0 + 30.0 * fi, 395.0 + 72.0 * fi);
        vec2 ab = a1 - a0; float h = clamp(dot(pb - a0, ab) / dot(ab, ab), 0.0, 1.0);
        vec2 n = normalize(vec2(-ab.y, ab.x));
        float bow = 14.0 * sin(3.14159 * h) * (0.6 + 0.4 * strain);
        float dd = dot(pb - a0 - ab * h, n) + bow;
        float w = (0.6 + 2.0 * sin(3.14159 * h)) * strain;
        ten = max(ten, (1.0 - smoothstep(w, w + 1.5 * e, abs(dd))) * step(0.02, h) * step(h, 0.98));
        ridge = max(ridge, (1.0 - smoothstep(0.0, 9.0, abs(dd + 7.0))) * sin(3.14159 * h) * strain);
    }
    float onArm = hb.a * smoothstep(1400.0, 1460.0, pb.x) * step(0.35, dot(hb.rgb, vec3(0.33)));
    hb.rgb = mix(hb.rgb, handLt * 1.08, 0.35 * ridge * onArm);
    hb.rgb = mix(hb.rgb, srgbToLinear(vec3(0.07, 0.035, 0.04)), ten * hb.a * smoothstep(1400.0, 1460.0, pb.x));

    // cracks burn brighter with the pulse (red of the art)
    float near = exp(-length(pb - K) / 260.0);
    float redness = clamp((hb.r - 2.2 * max(hb.g, hb.b)) * 3.0, 0.0, 1.0) * step(0.25, hb.r);
    hb.rgb += srgbToLinear(vec3(1.0, 0.2, 0.15)) * redness * near * (0.5 + 1.2 * pulse + 1.5 * hit * close + grip * exp(-max(f - 4.7, 0.0) / 3.0));
    hb.rgb += srgbToLinear(vec3(1.0, 0.25, 0.2)) * 0.30 * exp(-length(pb - K) / 110.0) * (0.4 + pulse + hit);

    // the slash, redrawn exactly where the art has it (the hand moves against it)
    float s = dot(q - K, SD), dn = dot(q - K, SN);
    float hw = max(21.5 - 0.0115 * s, 4.0);
    float db = abs(dn - (21.3 + 0.0141 * s)) - hw;
    float flick = 0.6 + 0.4 * sin(f * 5.1) + hit;
    float beam = 1.0 - smoothstep(-e, e, db - 2.0);

    lin += srgbToLinear(vec3(1.0, 0.3, 0.25)) * 0.35 * exp(-max(dh, 0.0) / 16.0) * (0.3 + hit);
    lin += vec3(1.0, 0.9, 0.9) * 0.5 * flick * exp(-max(db, 0.0) / 22.0) * (1.0 - hb.a);
    lin = over(lin, hb);
    lin = mix(lin, vec3(1.15, 1.08, 1.06), beam);
    lin += vec3(1.0, 0.85, 0.85) * 0.35 * flick * exp(-max(db, 0.0) / 7.0) * (1.0 - beam);
    lin = over(lin, smear);
    lin = over(lin, hE);
    lin = over(lin, hD);
    lin = over(lin, hC);
    lin = over(lin, hB);
    lin = over(lin, hA);

    // sparks: shards thrown from the grip, more while the fingers bite and on the shove
    float bite = grip * exp(-max(f - 4.7, 0.0) / 3.0);
    for (int i = 0; i < 22; i++) {
        float fi = float(i);
        float life = 4.0 + floor(3.0 * hash11(fi * 3.1));
        float born = floor((f + fi * 1.7) / life);
        float age = fract((f + fi * 1.7) / life);
        vec2 rr = hash22(vec2(fi * 7.3 + 1.0, born * 3.7 + 2.0));
        float a = (rr.x - 0.5) * 2.6 + (hash11(fi) < 0.5 ? 3.5 : 0.4);
        vec2 dir = vec2(cos(a), sin(a));
        float sp = (240.0 + 520.0 * rr.y) * (1.0 + 0.8 * hit * close + 0.8 * bite);
        vec2 a0 = K + dir * sp * age, a1 = K + dir * sp * max(age - 0.20, 0.0);
        a0.y += 120.0 * age * age; a1.y += 120.0 * max(age - 0.2, 0.0) * max(age - 0.2, 0.0);
        float ds = sdSegment(q, a0, a1) - (3.5 * (1.0 - age));
        float on = step(0.5, f) * step(hash11(fi * 5.7 + born), 0.55 + 0.45 * max(bite, close));
        lin += on * vec3(1.3, 1.2, 1.15) * (1.0 - smoothstep(0.0, 1.5 * e + 1.0, ds)) * (1.0 - age);
        lin += on * srgbToLinear(vec3(1.0, 0.2, 0.15)) * 0.5 * exp(-max(ds, 0.0) / 10.0) * (1.0 - age);
    }
    vec2 dk = q - K;
    float ka = atan(dk.y, dk.x + 1e-4);
    float star = pow(abs(sin(ka * 6.0 + f * 1.3)), 24.0) * exp(-length(dk) / (60.0 + 150.0 * max(bite, hit * close) + 30.0 * pulse));
    lin += vec3(1.2, 1.1, 1.05) * star * (0.4 + 1.5 * max(bite, hit * close)) * step(0.5, f);
    lin += vec3(1.0, 0.9, 0.85) * exp(-length(dk) / (26.0 + 60.0 * hit)) * (0.5 + bite + hit * close);

    lin += vec3(0.95) * 0.6 * streaks(q + vec2(0.0, 97.0), f * 1.8, 0.04, 41.0);
    // impact: one inverted frame when the grip locks on the blade (output frame 6), nothing else washes the image
    float inv = step(4.45, f) * step(f, 5.15);
    if (inv > 0.5) { float lum = dot(min(lin, vec3(1.2)), vec3(0.3, 0.55, 0.15)); lin = mix(vec3(1.0, 0.97, 0.95), srgbToLinear(vec3(0.75, 0.05, 0.06)), smoothstep(0.08, 0.35, lum)); lin = mix(lin, vec3(0.0), smoothstep(0.7, 1.0, lum)); }
    return lin;
}
