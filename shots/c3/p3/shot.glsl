// c3 p3: the bandaged fist. The clench shakes up the arm (sleeve least, knuckles most), builds, and stops dead on
// f9; the loose bandage tail and the lifted rubble keep going and settle, the energy crawls.
#define SHOT_GRAIN 0.022
#define SHOT_VIGNETTE 0.32
const vec2 CUFF = vec2(850.0, 900.0);
const vec2 WRIST = vec2(800.0, 700.0);
const vec2 CEN = vec2(950.0, 470.0);
const vec2 TAIL = vec2(600.0, 715.0);    // where the loose end leaves the wrap (just inside the wrist's left edge)
vec2 shk(float f) { return vec2(0.6 * sin(f * 1.9) + 0.4 * sin(f * 3.3 + 1.0) + 0.25 * sin(f * 0.7 + 2.0), 0.6 * cos(f * 2.3 + 0.5) + 0.4 * sin(f * 3.7)); }
float ell(vec2 p, vec2 c, vec2 r) { return 1.0 - smoothstep(0.65, 1.0, length((p - c) / r)); }
// tapered capsule: distance, and which side of the spine (for the two-tone)
float capD(vec2 p, vec2 a, vec2 b, float ra, float rb, out float side) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-3), 0.0, 1.0);
    side = (ba.x * pa.y - ba.y * pa.x) / max(length(ba), 1e-3);
    return length(pa - ba * h) - mix(ra, rb, h);
}
vec3 shot(vec2 fragCoord, float t, float f) {
    float A = (0.45 + 0.55 * ramp(f, 0.0, 8.0)) * (1.0 - smoothstep(8.3, 9.0, f));     // shake, cut dead at 9
    A *= 0.55 + 0.75 * smoothstep(-0.3, 0.6, sin(f * 1.15 + 0.4) + 0.5 * sin(f * 0.53 + 2.0));   // uneven: it comes in bursts
    float stopK = step(8.6, f) * exp(-max(f - 8.6, 0.0) / 0.9);                         // the stop: one frame of overshoot
    float hit = step(9.0, f) * exp(-(f - 9.0) / 2.5);
    float still = ramp(f, 9.0, 18.0);
    float k9 = 1.0 - exp(-max(f - 9.0, 0.0) / 1.0);
    vec2 c = mix(vec2(940.0, 480.0), vec2(960.0, 505.0), k9) + 5.0 * A * shk(f - 1.5) + 2.0 * vec2(fbm(vec2(f * 0.1, 5.0), 2), fbm(vec2(f * 0.1, 12.0), 2));
    float vh = mix(760.0 - 30.0 * ramp(f, 0.0, 9.0), 890.0, k9) - 40.0 * ramp(f, 10.0, 18.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);
    vec3 cyan = srgbToLinear(vec3(0.30, 0.85, 1.0));
    float seed = floor(f / (f < 9.0 ? 2.0 : 3.0)) + (f < 9.0 ? 0.0 : 40.0);
    float fl = hash11(seed * 7.13 + 1.0);

    // ---- ground and ruins tremble with the arm, a touch late
    vec3 lin = paintLayer(L_BG, q + 3.0 * A * shk(f - 3.0) * vec2(1.0, 0.5), e).rgb;
    lin *= 1.0 + 0.10 * fl * (0.4 + A) + 0.15 * hit;

    // ---- rubble chips shaken loose: hop while it shakes, hang and drift up after
    for (int i = 0; i < 10; i++) {
        float h1 = hash11(float(i) * 2.9 + 3.0), h2 = hash11(float(i) * 6.1 + 5.0), h3 = hash11(float(i) * 4.3 + 7.0);
        float t0 = 0.5 + 6.5 * h3;
        float up = (1.0 - exp(-max(f - t0, 0.0) / 2.5)) * (60.0 + 150.0 * h2) + 2.6 * max(f - 9.0, 0.0) * (0.4 + h1);
        vec2 cp = vec2(180.0 + 1560.0 * h1, 940.0 - 200.0 * h2 - up) + 5.0 * A * shk(f - 2.0 - 3.0 * h3);
        float ra = 6.28 * h3 + (0.35 * min(f, 9.0) + 0.05 * max(f - 9.0, 0.0)) * (h2 - 0.5) * 2.0;
        vec2 v = rot2(ra) * (q - cp);
        v.x += 0.35 * v.y;
        float d = max(abs(v.x) - (9.0 + 12.0 * h2), abs(v.y) - (6.0 + 9.0 * h1));
        vec4 chip = celShape(d, mix(vec3(0.26, 0.34, 0.44), vec3(0.21, 0.29, 0.40), step(0.0, v.y + 0.5 * v.x)), vec3(0.055, 0.075, 0.145), 2.5, e);
        chip.a *= smoothstep(t0, t0 + 1.0, f);
        lin = over(lin, chip);
    }

    // ---- the arm: sleeve -> forearm -> fist, each a beat later and bigger
    vec2 base = 9.0 * A * shk(f - 0.3) + vec2(3.0, -7.0) * stopK;       // the sleeve and wrist drive
    vec2 p = q - base;
    float aC = 0.050 * A * shk(f - 0.6).x - 0.012 * stopK;
    float aWr = 0.110 * A * shk(f - 1.5).y + 0.035 * stopK * cos((f - 8.6) * 2.2);      // the fist follows a frame behind and swings further
    p = bend(p, CUFF, vec2(0.1, -1.0), aC, 100.0);
    p = bend(p, WRIST, vec2(0.2, -1.0), aWr, 140.0);
    float sq = A * (0.5 + 0.5 * sin(f * 2.6)) + 0.6 * smoothstep(7.0, 9.0, f) + 0.4 * still;       // the clench itself
    float cl = snap(f, 8.4, 3.0) + 0.25 * still + 0.35 * A * (0.5 + 0.5 * sin(f * 2.6 + 1.0));        // the fist locks tighter on the stop
    p = stretch(p, vec2(900.0, 430.0), vec2(1.0 + 0.018 * sq, 1.0 - 0.022 * sq), ell(p, vec2(900.0, 420.0), vec2(480.0, 380.0)));
    p = slide(p, vec2(1190.0, 420.0), vec2(170.0, 130.0), vec2(-7.0, 2.0) * sq + vec2(-13.0, 6.0) * cl);     // thumb digs in
    p = slide(p, vec2(735.0, 270.0), vec2(120.0, 100.0), vec2(2.0, -10.0) * snap(f, 8.4, 3.0) * 1.0 + vec2(0.0, -4.0) * sq);   // knuckles rise one after the other
    p = slide(p, vec2(915.0, 175.0), vec2(120.0, 100.0), vec2(0.0, -12.0) * snap(f, 8.8, 3.0) + vec2(0.0, -4.0) * sq);
    p = slide(p, vec2(1110.0, 145.0), vec2(120.0, 100.0), vec2(0.0, -11.0) * snap(f, 9.2, 3.0) + vec2(0.0, -3.0) * sq);
    p = slide(p, vec2(1270.0, 205.0), vec2(105.0, 95.0), vec2(-2.0, -9.0) * snap(f, 9.6, 3.0) + vec2(0.0, -3.0) * sq);
    p = slide(p, vec2(780.0, 480.0), vec2(230.0, 110.0), vec2(0.0, 8.0) * cl);                                  // finger pads curl in under them
    p = slide(p, vec2(1040.0, 430.0), vec2(160.0, 100.0), vec2(0.0, 7.0) * cl);
    // the wrap's torn ends (traced) flap behind the shake and settle after the stop
    float flap = (0.45 + 0.55 * ramp(f, 0.0, 8.0)) * exp(-max(f - 9.0, 0.0) / 2.2);
    p = sway(p, vec2(960.0, 880.0), 90.0, 0.30 * flap * shk(f - 2.5).x + 0.22 * jiggle(f, 9.0, 1.6, 3.2), ell(p, vec2(1000.0, 910.0), vec2(75.0, 70.0)));
    p = sway(p, vec2(640.0, 660.0), 80.0, 0.26 * flap * shk(f - 3.2).y - 0.18 * jiggle(f, 9.3, 1.9, 3.4), ell(p, vec2(590.0, 650.0), vec2(60.0, 75.0)));
    float d = layerDist(L_FIST, p);
    float od = max(d, 0.0);

    // ---- energy: glow and arcs hugging the posed silhouette
    vec2 r = q - base - CEN;
    float ang = atan(r.y, r.x + 1e-5);
    float crawl = f < 9.0 ? 0.0 : 0.06 * (f - 9.0);
    float n = fbm(vec2(ang * 5.0 + crawl, seed * 13.7), 4);
    float r0 = 20.0 + 26.0 * n + 10.0 * sin(ang * 23.0 + seed * 3.0);
    float gate = smoothstep(0.50, 0.62, valueNoise(vec2(ang * 2.2 + seed * 5.1 + crawl, seed * 1.7)));
    float power = 0.55 + 0.6 * fl + 0.7 * A + 1.4 * hit;
    float arc = exp(-abs(d - r0) / 1.4) + 0.35 * exp(-abs(d - r0) / 7.0);
    lin += cyan * (0.16 + 0.22 * fl + 0.5 * hit) * exp(-od / 22.0) * step(0.0, d);
    lin += mix(cyan, vec3(1.0), 0.45) * arc * gate * power * step(0.0, d) * (1.0 - smoothstep(48.0, 58.0, d));

    // ---- loose bandage tail (drawn): whips with the shake, keeps swinging after the stop
    float envR = (0.45 + 0.55 * ramp(f, 0.0, 8.0)) * exp(-max(f - 9.0, 0.0) / 2.5);
    vec2 jp = TAIL + base + aC * vec2(200.0, -260.0) + 0.5 * aWr * vec2(0.0, -210.0);
    float thA = 2.05, dt = 1e3, sd = 0.0, along = 0.0;
    for (int i = 0; i < 9; i++) {
        float k = float(i);
        // a wave runs down the cloth while it shakes; after the stop it swings on, each piece later, and hangs
        thA += (i == 0 ? 0.0 : 0.05) + (0.20 + 0.03 * k) * envR * sin(k * 0.9 - f * 2.4) + (0.07 + 0.03 * k) * envR * shk(f - 1.0 - 0.8 * k).x
             + (0.08 + 0.035 * k) * jiggle(f - 0.6 * k, 9.0, 1.3, 2.6) - 0.05 * still + 0.03 * sin(f * 0.5 + k);
        vec2 jn = jp + 24.0 * vec2(cos(thA), sin(thA));
        float si;
        float wv = 12.0 - 0.5 * k + 2.0 * sin(k * 2.3);                 // cloth is not an even tube
        float di = capD(q, jp, jn, wv, wv - 0.8, si);
        if (di < dt) { dt = di; sd = si; along = k; }
        jp = jn;
    }
    vec2 te = q - jp;
    dt = max(dt, 6.0 - length(te - 6.0 * vec2(cos(thA + 0.7), sin(thA + 0.7))));       // torn bites out of the end
    dt = max(dt, 4.0 - length(te - 8.0 * vec2(cos(thA - 1.0), sin(thA - 1.0))));
    dt += 1.2 * sin(q.x * 0.35 + q.y * 0.27) * smoothstep(-6.0, 0.0, dt);              // frayed edge
    vec3 tcol = mix(vec3(0.863, 0.827, 0.812), vec3(0.58, 0.57, 0.60), smoothstep(1.5, 4.0, sd + 3.0 * sin(along * 1.7)));
    vec4 tail = celShape(dt, tcol, vec3(0.06, 0.07, 0.12), 2.2, e);
    tail.rgb = mix(tail.rgb, srgbToLinear(vec3(0.45, 0.44, 0.48)), 0.6 * step(0.7, fract(along * 0.5 + 0.2)) * (1.0 - smoothstep(0.5, 1.6, abs(sd + 4.0))) * step(dt, -3.0));   // weave nicks
    lin = over(lin, tail);

    vec4 fi = paintLayer(L_FIST, p, e);
    vec3 fc = fi.rgb;
    fc += cyan * (0.10 + 0.25 * fl + 0.3 * hit) * smoothstep(-16.0, 0.0, d);       // rim light
    fc = mix(fc, fc * vec3(0.92, 1.0, 1.1), 0.5);
    lin = over(lin, vec4(fc, fi.a));
    // the stop, as a drawn exposure frame: lights burn to blue-white, shadows go to ink
    float fx = exp(-max(f - 9.0, 0.0) / 0.7) * step(9.0, f);
    float lm = luminance(lin);
    lin = mix(lin, lin * (1.0 + 1.5 * smoothstep(0.08, 0.5, lm)) * vec3(0.90, 1.0, 1.08), fx) * (1.0 - 0.45 * fx * (1.0 - smoothstep(0.01, 0.12, lm)));
    return lin;
}
