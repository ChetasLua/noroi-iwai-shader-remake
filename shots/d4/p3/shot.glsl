// d4 p3 (shot f54-71)  BLACK FLASH lands. White, then the negative picture close on the fist, then the full picture:
// Yuji follows through (hips, chest, arm, head, hair, hood, each later than the last) and the curse takes it
// (belly caves and ripples, the mass is thrown back, the head whips, the jaw gapes, the claws are flung).
// Rig and timeline: ../RIG.md. The first output frame of this part is shot f54.4, hence F0.

#define SHOT_GRAIN 0.02
const float F0 = 0.4;

const vec2 IMP = vec2(1238.0, 628.0);
const vec3 RED = vec3(0.86, 0.02, 0.02);
const vec2 SHO = vec2(610.0, 610.0);      // Yuji's punching shoulder
const vec2 NECKY = vec2(430.0, 640.0);
const vec2 HIPY = vec2(300.0, 1150.0);    // below the frame: the body leans about it

vec3 invertSrgb(vec3 lin) {
    vec3 s = pow(clamp(lin, 0.0, 1.0), vec3(1.0 / 2.2));
    return pow(1.0 - s, vec3(2.2));
}
float bolt(vec2 q, float seed) {
    vec2 r = q - IMP;
    float l = length(r);
    float a = atan(r.y, r.x + 1e-4);
    float a0 = 6.2832 * hash11(seed) - 3.1416;
    float wob = 0.22 * gradientNoise(vec2(l * 0.011 + seed * 7.0, seed)) + 0.10 * gradientNoise(vec2(l * 0.022, seed * 3.0 + 9.0));
    float da = a - a0 - wob;
    da = da - 6.2832 * floor((da + 3.1416) / 6.2832);
    return abs(da) * l + 400.0 * step(1.2, abs(da));
}

// the hit drives through from f2: fast in, overshoot, settle
float drive(float f) { float x = max(f - 2.0, 0.0); return (1.0 - exp(-x / 1.3)) * (1.0 - 0.45 * ramp(f, 6.0, 15.0)) + 0.18 * jiggle(f, 4.0, 2.6, 5.0); }
// after the hit both keep going: slow at first, faster to the cut, so the shot ends on motion
float follow(float f) { float x = clamp((f - 6.0) / 12.5, 0.0, 1.0); return x * x; }
// the curse answers later and keeps going
float thrown(float f) { float x = max(f - 2.8, 0.0); return 1.0 - exp(-x / 3.2) + 0.12 * jiggle(f, 4.5, 1.8, 3.5); }

vec2 bodyInv(vec2 p, float f) {                       // Yuji's chest: leans into the punch
    p.x -= 38.0 * drive(f) + 36.0 * follow(f);
    p.y -= 10.0 * drive(f) + 8.0 * follow(f);
    return turn(p, HIPY, 0.045 * drive(f) + 0.035 * follow(f), 1.0);
}
// the curse, warped in place inside the background layer
vec2 curseInv(vec2 p, float f) {
    float fl = follow(f - 0.5);
    float th = thrown(f) + 1.15 * fl;                 // then it leaves the fist, arcing away
    // whole mass thrown back and up, rolling away from the fist
    float wBody = (1.0 - smoothstep(0.55, 1.15, length((p - vec2(1560.0, 520.0)) / vec2(640.0, 700.0)))) * smoothstep(1230.0, 1520.0 + 420.0 * fl, p.x + 0.25 * abs(p.y - IMP.y));
    p -= (vec2(120.0, -34.0) * th + vec2(0.0, -50.0) * fl) * wBody;
    p = turn(p, vec2(1500.0, 760.0), 0.09 * th, wBody);
    // head whips toward the fist (left behind), then snaps back; the jaw gapes
    float wHead = ellipseMask(p, vec2(1650.0, 160.0), vec2(210.0, 180.0), 70.0);
    p = turn(p, vec2(1530.0, 300.0), -0.28 * bump(f, 2.5, 5.0) + 0.22 * ramp(f, 6.0, 9.5) + 0.06 * jiggle(f, 9.0, 2.0, 4.0) - 0.16 * follow(f - 2.0), wHead);
    float wJaw = ellipseMask(p, vec2(1715.0, 165.0), vec2(95.0, 95.0), 30.0);
    p = stretch(p, vec2(1690.0, 85.0), vec2(1.0 + 0.10 * ramp(f, 3.0, 7.0), 1.0 + 0.30 * ramp(f, 3.0, 7.0) + 0.05 * sin(f * 2.4)), wJaw);
    // claws: flung forward by the stop, fingers splay, then dragged after the body
    float wC1 = ellipseMask(p, vec2(840.0, 175.0), vec2(250.0, 190.0), 90.0);
    p = turn(p, vec2(1090.0, 190.0), 0.26 * bump(f, 2.6, 6.0) - 0.20 * ramp(f, 7.0, 13.0) + 0.05 * jiggle(f, 8.0, 2.3, 4.0) + 0.14 * follow(f - 1.0), wC1);
    p = stretch(p, vec2(900.0, 170.0), vec2(1.0 + 0.10 * bump(f, 3.0, 7.0)), wC1);
    float wC2 = ellipseMask(p, vec2(1700.0, 930.0), vec2(260.0, 190.0), 90.0);
    p = turn(p, vec2(1540.0, 800.0), -0.24 * bump(f, 3.2, 6.5) + 0.18 * ramp(f, 8.0, 14.0) + 0.05 * jiggle(f, 9.0, 2.0, 4.0) - 0.13 * follow(f - 2.5), wC2);
    p = stretch(p, vec2(1680.0, 900.0), vec2(1.0 + 0.09 * bump(f, 3.6, 7.0)), wC2);
    // belly: caves in round the fist, and a ripple runs out through the flesh
    vec2 r = p - IMP;
    float l = length(r);
    float cave = 0.62 * drive(f) * (1.0 - 0.75 * fl) * exp(-l * l / (2.0 * 210.0 * 210.0)) * step(-200.0, r.x + 0.5 * abs(r.y));
    p = IMP + r * (1.0 + cave);
    float wave = l - 55.0 * max(f - 2.0, 0.0);
    p += normalize(r + 1e-4) * 30.0 * sin(wave / 34.0) * exp(-wave * wave / (2.0 * 90.0 * 90.0)) * exp(-max(f - 2.0, 0.0) / 9.0) * smoothstep(60.0, 160.0, l) * step(2.0, f) * smoothstep(-300.0, 0.0, r.x);
    return p;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    f += F0;
    float g = max(f - 2.0, 0.0);
    // ---- camera: close on the fist, snap out, heavy shake that decays, slow creep in ----
    float outk = 1.0 - exp(-max(f - 5.0, 0.0) / 1.3);
    float vh = mix(700.0, 1010.0, outk) - 40.0 * ramp(f, 8.0, 18.0);
    vec2 c = mix(vec2(1010.0, 590.0), vec2(960.0, 540.0), outk) + vec2(14.0, 0.0) * ramp(f, 8.0, 18.0);
    float amp = 26.0 * exp(-g / 3.5) + 1.5;
    c += amp * vec2(sin(f * 2.9 + 1.0), cos(f * 3.7));
    vec2 halfW = vec2(vh * 8.0 / 9.0, vh * 0.5) + 2.0;
    c = clamp(c, halfW, REF_SIZE - halfW);
    float roll = 0.030 * exp(-g / 4.0) * sin(f * 2.3) * (1.0 - smoothstep(700.0, 900.0, vh));
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    // ---- shock ring f4-f14: bends what it passes ----
    float rk = clamp((f - 4.0) / 10.0, 0.0, 1.0);
    float R = 1250.0 * (1.0 - pow(1.0 - rk, 3.0));
    vec2 rv = (q - IMP) * vec2(1.0, 1.25);
    float rang = atan(rv.y, rv.x + 1e-4);
    float rl = length(rv) * (1.0 + 0.10 * (valueNoise(vec3(vec2(cos(rang), sin(rang)) * 1.6 + 5.0, floor(f / 1.6))) - 0.5) + 0.05 * sin(rang * 3.0 + 1.0));
    float ringOn = step(4.0, f) * (1.0 - step(13.6, f));
    float band = exp(-pow((rl - R) / 46.0, 2.0)) * ringOn * (1.0 - 0.6 * rk);
    vec2 qd = clamp(q - normalize(rv + 1e-4) * 38.0 * band, vec2(1.0), REF_SIZE - 1.0);

    // ---- background: the curse acts; the drawn lightning is blown outward and flickers ----
    vec2 pc = curseInv(qd, f);
    float z = 1.0 + 0.10 * exp(-g / 2.5) + 0.010 * hash11(floor(f / 1.6) + 2.0);
    float wCurse = 1.0 - smoothstep(0.75, 1.2, length((qd - vec2(1560.0, 520.0)) / vec2(640.0, 700.0)));
    vec2 pb = mix(IMP + (pc - IMP) / z, pc, wCurse);
    pb = clamp(pb, vec2(1.0), REF_SIZE - 1.0);
    vec3 lin = paintLayer(L_BG, pb, e).rgb;
    float ink = 1.0 - smoothstep(0.02, 0.20, luminance(lin));
    float patchN = valueNoise(vec3(qd * 0.006, floor(f / 1.6) * 1.7));
    lin = mix(lin, RED * 1.15, ink * smoothstep(0.56, 0.62, patchN) * smoothstep(5.5, 6.5, f));

    // procedural black-red bolts, a new set on twos
    for (int i = 0; i < 4; i++) {
        float seed = floor(f / 1.6) * 5.0 + float(i) * 13.0 + 1.0;
        if (hash11(seed + 3.0) < 0.35) continue;
        float d = bolt(q, seed);
        float l = length(q - IMP);
        float w = (7.0 + 9.0 * hash11(seed + 8.0)) * (1.0 - 0.6 * smoothstep(200.0, 1300.0, l)) * smoothstep(40.0, 160.0, l);
        lin = mix(lin, RED, fillAA(d - w - 5.0, e * 1.5) * step(2.0, f));
        lin = mix(lin, vec3(0.0), fillAA(d - w, e * 1.5) * step(2.0, f));
    }

    // ---- Yuji: follow-through travels hips -> chest -> shoulder -> fist; head, hair and hood come after ----
    float trem = exp(-g / 9.0);
    vec2 jit = 2.2 * trem * vec2(sin(f * 4.1), cos(f * 5.3));
    {
        vec2 p = bodyInv(qd - jit, f);
        // hood: thrown forward by the stop, then falls back
        float hoodM = ellipseMask(p, vec2(150.0, 520.0), vec2(200.0, 230.0), 90.0);
        p = sway(p, vec2(330.0, 700.0), 330.0, 0.16 * bump(f, 3.0, 6.0) - 0.10 * jiggle(f, 8.0, 1.8, 3.5) + 0.09 * follow(f - 3.0), hoodM);
        // the back fist rips the other way
        float fistM = ellipseMask(p, vec2(100.0, 880.0), vec2(170.0, 150.0), 60.0);
        p.x += fistM * (48.0 * drive(f - 0.6) );
        p = turn(p, vec2(200.0, 860.0), -0.12 * drive(f - 0.6), fistM);
        // cloth shudders down the back
        p.y += 5.0 * jiggle(f, 2.5, 3.0, 5.0) * sin(p.x / 60.0) * smoothstep(700.0, 900.0, p.y);
        vec4 c4 = paintLayer(L_BODY, p, e);
        lin = over(lin, c4);
    }
    {
        // head: arrives 1.5 f after the chest, chin drives down, jaw opens in the shout, hair lashes back then forward
        vec2 p = bodyInv(qd - jit, f - 1.5);
        p.x -= 18.0 * drive(f - 1.5) + 12.0 * follow(f - 1.5);
        p = turn(p, NECKY, 0.13 * drive(f - 1.5) + 0.05 * follow(f - 1.5), 1.0);
        float hairM = (1.0 - smoothstep(430.0, 500.0, p.y + 0.25 * (p.x - 300.0))) ;
        p = sway(p, vec2(450.0, 470.0), 230.0, -0.22 * bump(f, 2.2, 4.5) + 0.15 * jiggle(f, 6.0, 2.2, 3.6) + 0.10 * follow(f - 3.0), hairM);
        p = stretch(p, vec2(450.0, 470.0), vec2(1.0 + 0.10 * bump(f, 2.2, 5.0), 1.0 - 0.07 * bump(f, 2.2, 5.0)), hairM);
        p = jaw(p, vec2(482.0, 628.0), vec2(42.0, 26.0), 1.0 + 0.45 * ramp(f, 2.5, 5.5) - 0.25 * ramp(f, 10.0, 17.0));
        vec4 c4 = paintLayer(L_HEAD, p, e);
        lin = over(lin, c4);
    }
    {
        // punching arm: the shoulder throws it, it stretches through the target and recoils
        vec2 p = bodyInv(qd - jit, f + 0.6);
        float ex = 0.13 * drive(f + 0.8);
        p = turn(p, SHO, -0.050 * drive(f + 0.6) + 0.020 * jiggle(f, 4.0, 3.2, 5.0) + 0.085 * follow(f + 0.6), 1.0);   // the fist swings on through and down
        p.x = SHO.x + (p.x - SHO.x) / (1.0 + ex);
        // sleeve folds bunch toward the cuff
        p.x += 7.0 * drive(f) * sin((p.x - 600.0) / 55.0) * (1.0 - smoothstep(1040.0, 1080.0, p.x)) * smoothstep(620.0, 700.0, p.x) * exp(-g / 6.0);
        vec4 c4 = paintLayer(L_ARM, p, e);
        lin = over(lin, c4);
    }

    // ring drawn on top: white core, black then red rims, broken into arcs
    float rd = rl - R;
    float ringW = 46.0 * (1.0 - 0.7 * rk) * (0.35 + 1.1 * valueNoise(vec3(vec2(cos(rang), sin(rang)) * 2.6 + 9.0, floor(f / 1.6) * 0.7))) * (0.6 + 0.6 * smoothstep(-0.3, 0.8, cos(rang)));
    vec3 ringCol = mix(vec3(0.0), vec3(1.0), fillAA(abs(rd) - ringW * 0.45, 3.0));
    ringCol = mix(RED, ringCol, fillAA(abs(rd) - ringW * 0.8, 3.0));
    float tear = step(0.20 + 0.45 * rk, valueNoise(vec3(vec2(cos(rang), sin(rang)) * 4.0 + 2.0, floor(f / 1.6) * 3.1)));
    lin = mix(lin, ringCol, fillAA(abs(rd) - ringW, 3.0) * ringOn * tear * (1.0 - step(0.9, rk)));

    // ---- debris shards flying off the impact, tumbling, falling ----
    for (int i = 0; i < 26; i++) {
        float fi = float(i);
        float a = 6.2832 * hash11(fi * 3.0 + 1.0) + 0.3 * sin(fi);
        float sp = 260.0 + 900.0 * hash11(fi * 5.0 + 2.0);
        vec2 pos = IMP + vec2(cos(a), sin(a) * 0.85) * (50.0 + sp * (1.0 - exp(-g / 7.0))) + vec2(0.0, 0.9 * g * g);
        vec2 dq = rot2(a + f * (hash11(fi + 60.0) - 0.5) * 1.4) * (q - pos);
        float sz = (4.0 + 11.0 * hash11(fi * 7.0 + 4.0)) * (1.0 - 0.4 * clamp(g / 16.0, 0.0, 1.0));
        float dd = abs(dq.x) * 0.6 + abs(dq.y) * 1.3 - sz;
        vec3 sc = hash11(fi + 90.0) > 0.7 ? RED : vec3(0.0);
        lin = mix(lin, sc, fillAA(dd, e * 1.5) * step(2.0, f));
    }

    // ---- impact frames ----
    float neg = step(f, 5.5) + step(7.1, f) * step(f, 8.7);
    vec3 inv = invertSrgb(lin) + RED * 0.04 * (1.0 - luminance(invertSrgb(lin)));
    lin = mix(lin, inv, clamp(neg, 0.0, 1.0));
    if (f < 1.6) {
        vec2 r1 = fragCoord - iResolution.xy * vec2(0.62, 0.42);
        float an = atan(r1.y, r1.x + 1e-4);
        float needle = step(0.90, hash11(floor(an * 40.0))) * smoothstep(0.55, 0.95, length(r1) / iResolution.y) * (1.0 - abs(fract(an * 40.0) - 0.5) * 2.0);
        lin = vec3(1.0) - vec3(0.95) * step(0.5, needle) * step(0.8, f);
    }
    return lin;
}
