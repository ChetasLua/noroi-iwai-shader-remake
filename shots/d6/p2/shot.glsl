#define SHOT_GRAIN 0.0
#define SHOT_VIGNETTE 0.0
// d6 p2: Unlimited Void. f0-2 inverted, then the void: the swirl winds inward and its ribbons ripple, the corona
// licks, light streaks fall into the black sun, the camera falls after them, and the tiny man is dragged round and
// in, flailing. Each beat (f9, 18, 27) the pull heaves. At f36 everything stops dead; the colour drains; hold.
// Rig and timeline: ../RIG.md
const vec2 SUN = vec2(955.4, 511.2);
const float SUN_R = 209.0;
const vec2 FIG0 = vec2(320.0, 945.0);
// the falling man (side view, silhouette): joints in reference pixels
const vec2 SHO = vec2(319.0, 929.0);
const vec2 ELB = vec2(338.0, 912.0);
const vec2 HIP = vec2(326.0, 963.0);
const vec2 KNEE = vec2(352.0, 944.0);
const vec2 ANK = vec2(390.0, 943.0);
const vec2 NECK = vec2(304.0, 932.0);
const vec2 COAT = vec2(298.0, 950.0);

vec2 mirrorIn(vec2 p) {
    p = REF_SIZE - abs(mod(p, 2.0 * REF_SIZE) - REF_SIZE);
    return clamp(p, vec2(0.5), REF_SIZE - 0.5);
}
float armLine(vec2 p) { return 934.0 - (p.x - 313.0) * 0.373 - p.y; }       // > 0: above the thigh, arm side
float wArm(vec2 p) { return smoothstep(-2.0, 3.0, armLine(p)) * smoothstep(309.0, 317.0, p.x); }
float wLeg(vec2 p) { return smoothstep(324.0, 334.0, p.x) * (1.0 - smoothstep(-3.0, 2.0, armLine(p))); }
float wCoat(vec2 p) { return (1.0 - smoothstep(290.0, 303.0, p.x)) * smoothstep(934.0, 944.0, p.y); }
float wHead(vec2 p) { return 1.0 - smoothstep(15.0, 21.0, length(p - vec2(294.0, 920.0))); }

// coverage of the posed man at art position p (he is flat black, so the parts are taken from one layer by region)
float man(vec2 p, float fm, float drag, float whip, float coatA, float e) {
    // arms: clawing back at where he came from; far forearm waves on its own, later
    // (whip = his tumble rate a moment ago: every limb is thrown late, behind the torso)
    float aA = 0.55 * sin(fm * 0.95 + 0.5) + 0.25 * sin(fm * 1.63) - 0.25 * drag + 0.9 * whip;
    float aE = clamp(0.50 * sin(fm * 0.95 - 0.9) + 0.28 * sin(fm * 2.1 + 1.0) + 0.6 * whip, -0.9, 0.9);
    vec2 pa = turn(p, SHO, aA, 1.0);
    pa = bend(pa, ELB, vec2(0.8, -0.6), aE, 8.0);
    // leg: kicks from the hip, the knee only folds one way, the foot flops last
    float aL = 0.45 * sin(fm * 0.81 + 2.0) + 0.18 * sin(fm * 1.9) + 0.2 * drag + 0.7 * whip;
    float aK = 0.85 * (0.5 + 0.5 * sin(fm * 0.81 + 0.9));
    aK *= aK;
    vec2 pl = turn(p, HIP, aL, 1.0);
    pl = bend(pl, KNEE, vec2(1.0, 0.0), aK, 10.0);
    pl = bend(pl, ANK, vec2(1.0, 0.0), 0.45 * sin(fm * 0.81 - 0.4), 5.0);
    // coat tails stream behind the tumble and whip; head rolls on the neck
    vec2 pc = sway(p, COAT, 62.0, coatA + 0.18 * sin(fm * 1.4 + 1.0) + 0.15 * drag, 1.0);
    vec2 ph = turn(p, NECK, 0.24 * sin(fm * 0.63 + 3.0) - 0.3 * drag + 0.4 * whip, 1.0);
    float body = paintLayer(L_FIG, p, e).a * (1.0 - wArm(p)) * (1.0 - wLeg(p)) * (1.0 - wCoat(p)) * (1.0 - wHead(p));
    float cov = body + paintLayer(L_FIG, pa, e).a * wArm(pa) + paintLayer(L_FIG, pl, e).a * wLeg(pl)
              + paintLayer(L_FIG, pc, e).a * wCoat(pc) + paintLayer(L_FIG, ph, e).a * wHead(ph);
    cov = min(cov, 1.0);                                // the region weights sum to 1, so shared edges stay solid
    // joints stay filled
    cov = max(cov, fillAA(length(p - SHO) - 5.0, e));
    cov = max(cov, fillAA(length(p - HIP) - 8.0, e));
    cov = max(cov, fillAA(sdSegment(p, NECK, vec2(298.0, 946.0)) - 6.0, e));
    cov = max(cov, fillAA(sdSegment(p, vec2(307.0, 937.0), vec2(322.0, 961.0)) - 9.0, e));
    cov = max(cov, fillAA(length(p - COAT) - 8.0, e));
    return cov;
}

// his tumble: uneven (fast over the top, slow as he hangs), speeding up as the void takes him
float spinAt(float fm) { float s = 5.2 * pow(clamp(fm, 0.0, 40.0) / 36.0, 1.35); return s + 0.55 * sin(s + 0.6); }
// his place: carried clockwise round the sun on a tightening spiral (x = 0 .. 1 and a little past)
vec2 figAt(float x) {
    x = max(x, 0.0);
    float fa = 2.542 + 1.35 * pow(x, 1.6);
    float fr = mix(769.0, 295.0, clamp(x * (0.45 + 0.55 * x), 0.0, 1.0));
    return SUN + fr * vec2(cos(fa), sin(fa));
}
// slivers of light / torn ribbon riding the spiral inward, each lane at its own speed. Returns coverage.
float fallers(float a, float lr, float wind, float tm, float lanes, float wid, float len, float speed, float seed, float keep) {
    float sp = (a + 0.55 * lr - wind) * lanes / 6.2831853;
    float lane = mod(floor(sp), lanes);
    float lf = fract(sp) - 0.5;
    float h1 = hash11(lane + seed);
    float along = lr * len + tm * speed * (0.8 + 1.1 * h1) + 9.0 * h1;
    float h2 = hash11(lane * 7.0 + floor(along) * 3.0 + seed * 5.0);
    float af = fract(along);
    float w = wid * pow(sin(3.14159265 * af), 1.5) * (0.6 + 0.8 * h2);
    return (1.0 - smoothstep(0.75 * w, w + 1e-4, abs(lf))) * step(1.0 - keep, h2);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float fm = min(f, 36.0);                            // the clock of everything that moves; stops dead at 36
    float u = fm / 36.0;
    // the pull heaves on each beat: kick = the jolt, kacc = what it adds for good
    float kick = 0.0;
    float kacc = 0.0;
    for (int b = 1; b <= 3; b++) {
        float x = fm - 9.0 * float(b);
        kick += step(0.0, x) * exp(-max(x, 0.0) / 3.0);
        kacc += step(0.0, x) * (1.0 - exp(-max(x, 0.0) / 3.0));
    }
    float tm = fm / 24.0 * (0.55 + 0.95 * u * u) + 0.11 * kacc;     // the winding speeds up all the way to the stop

    // camera: falling toward the sun, rolling, jolted by each heave
    float fall = 0.25 * u + 0.75 * u * u * u;
    float vh = mix(1010.0, 600.0, fall) * (1.0 - 0.11 * exp(-f / 0.8) - 0.03 * kick);       // f0: the world is hit
    vec2 c = mix(vec2(940.0, 536.0), SUN + vec2(-20.0, 14.0), fall);
    c += 7.0 * vec2(sin(fm * 0.31 + 1.0), cos(fm * 0.23)) + 5.0 * kick * vec2(sin(fm * 2.9), cos(fm * 3.7));
    c += 16.0 * exp(-f / 0.9) * vec2(sin(f * 7.3 + 1.0), cos(f * 5.9));
    vec2 hw = vec2(0.5 * vh * 16.0 / 9.0, 0.5 * vh) * 1.03 + 4.0;
    c = clamp(c, hw, REF_SIZE - hw);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.03 * u + 0.08 * u * u + 0.012 * kick, e);

    // swirl: winds about the sun (faster near it), is drawn inward, and its arms ripple like cloth in a current
    vec2 r = q - SUN;
    float rl = length(r);
    float a = atan(r.y, r.x + 1e-5);
    float band = smoothstep(SUN_R + 20.0, SUN_R + 220.0, rl);
    float xw = max(rl - SUN_R, 0.0);
    float wind = tm * (0.16 + 0.60 * exp(-xw / 240.0));
    float pull = 1.0 + tm * (0.04 + 0.10 * exp(-xw / 300.0)) * smoothstep(SUN_R, SUN_R + 120.0, rl);
    // the flame teeth of the inner bands live: each grows out and is sucked back on its own 3-4 frame rhythm
    float ap = a - wind;
    float kT = 1.0 + 0.24 * sin(a * 7.0 + 1.0) * sin(fm * 1.50) + 0.17 * sin(ap * 11.0 + 2.0) * sin(fm * 1.93 + 1.0)
             + 0.13 * sin(ap * 19.0) * sin(fm * 2.45 + 2.0) + 0.10 * sin(ap * 31.0 + 4.0) * sin(fm * 1.70 + 3.0) - 0.18 * kick;
    kT = mix(clamp(kT, 0.45, 1.6), 1.0, smoothstep(40.0, 260.0, xw));
    float rlc = SUN_R + xw * kT;
    float breathe = 1.0 + 0.012 * sin(tm * 7.0 - rl * 0.012) * smoothstep(SUN_R + 10.0, SUN_R + 90.0, rl);
    float rr = rlc * pull * breathe + band * (9.0 * sin(a * 6.0 + rl * 0.020 - fm * 0.50) + 5.0 * sin(a * 13.0 - rl * 0.035 + fm * 0.80));
    float a2 = a - wind + 0.05 * sin(xw * 0.06 - fm * 1.1 + ap * 9.0) * smoothstep(0.0, 30.0, xw) * (1.0 - smoothstep(30.0, 200.0, xw)) + band * (0.022 * sin(rl * 0.030 - fm * 0.60 + a * 3.0) + 0.010 * sin(rl * 0.011 + fm * 0.37 - a * 8.0));
    vec2 pb = SUN + rr * vec2(cos(a2), sin(a2));
    vec3 lin = paintLayer(L_BG, mirrorIn(pb), e).rgb;

    // stars twinkle hard, each on its own phase (a star = a bright speck with dark on both sides)
    float lum = luminance(lin);
    float nb = max(luminance(paintLayer(L_BG, mirrorIn(pb + vec2(13.0, 8.0)), e).rgb), luminance(paintLayer(L_BG, mirrorIn(pb - vec2(13.0, 8.0)), e).rgb));
    float star = smoothstep(0.35, 0.7, lum) * (1.0 - smoothstep(0.12, 0.35, nb));
    float tw = valueNoise(pb * 0.03 + vec2(fm * 0.35, -fm * 0.5));
    lin *= mix(1.0, 0.15 + 2.6 * tw * tw, star);

    // light falling in, faster than the paint: thin streaks, and wider tatters torn off the ribbons
    vec3 ice = srgbToLinear(vec3(0.80, 0.93, 1.0));
    float lr = log(max(rl, 1.0));
    float zone = smoothstep(SUN_R + 20.0, SUN_R + 90.0, rl) * (1.0 - smoothstep(700.0, 1000.0, rl));
    float streak = fallers(a, lr, wind, tm, 30.0, 0.07, 3.2, 3.6, 3.0, 0.5);
    lin = mix(lin, ice * (1.2 + 0.6 * kick), streak * zone);
    float tat = fallers(a + 0.1 * sin(lr * 9.0 - fm * 0.7), lr, wind, tm, 13.0, 0.05, 2.1, 2.3, 41.0, 0.4);
    float tatZone = smoothstep(SUN_R + 50.0, SUN_R + 130.0, rl) * (1.0 - smoothstep(520.0, 640.0, rl));
    lin = mix(lin, mix(ice * 1.2, srgbToLinear(vec3(0.25, 0.93, 0.98)), step(0.5, fract(a * 13.0 / 6.2831853 * 0.5 + 0.25))), tat * tatZone);

    // corona: tongues of white lick the rim, every one on its own rhythm; the rim glows; the sun stays a clean disc
    float n1 = 0.5 + 0.5 * sin(ap * 17.0 + 2.0 * sin(a * 5.0 - fm * 0.35)) * sin(fm * 1.6 + 3.0 * sin(a * 3.0));
    float n2 = 0.5 + 0.5 * sin(ap * 41.0 + 3.0 * sin(a * 9.0 + fm * 0.2)) * sin(fm * 2.2 + 1.0 + 4.0 * sin(a * 7.0));
    float flame = 17.0 + 22.0 * n1 * n1 + 13.0 * n2 * n2 + 22.0 * kick;
    lin = mix(lin, ice * 1.25, 1.0 - smoothstep(0.62 * flame, flame, rl - SUN_R));
    float rim = exp(-max(rl - SUN_R - 7.0, 0.0) / (10.0 + 5.0 * sin(tm * 9.0) + 10.0 * kick));
    lin += ice * rim * (0.30 + 0.20 * sin(tm * 9.0) + 0.5 * kick);
    lin = mix(lin, vec3(0.0, 0.0, 0.004), 1.0 - smoothstep(SUN_R + 5.0 - 4.0 * kick, SUN_R + 8.0 - 4.0 * kick + e, rl));

    // the man: carried round with the current and in, faster each heave; tumbling; shrinking with distance
    float ua = u + 0.035 * kacc;
    vec2 fpos = figAt(ua);
    vec2 vel = fpos - figAt(ua - 1.5 / 36.0);
    float fs = mix(1.0, 0.33, pow(u, 1.3));
    float spin = spinAt(fm) + 0.5 * kacc;
    float whip = clamp(1.6 * (spinAt(fm - 1.0) - spinAt(fm - 2.5)) / 1.5, 0.0, 0.7);
    float drag = 0.25 + 0.5 * u + 0.6 * kick;                         // how hard the current tears at him
    // coat and hair stream away from where he is going, so they swing through and snap over as he flips
    float coatA = 0.62 * sin(atan(-vel.y, -vel.x + 1e-5) - 2.585 + spinAt(fm - 1.5) + 0.5 * kacc);
    vec2 pf = FIG0 + rot2(spin) * (q - fpos) / fs;
    float cov = 0.0;
    if (abs(pf.x - 320.0) < 140.0 && abs(pf.y - 935.0) < 120.0) cov = man(pf, fm, drag, whip, coatA, e / fs);
    lin = over(lin, vec4(0.004, 0.006, 0.02, cov));

    // f0-2: the world inverted, then a flash
    if (f < 2.0) lin = srgbToLinear(1.0 - pow(clamp(lin, 0.0, 1.0), vec3(1.0 / 2.2)));
    lin *= 1.0 + 0.8 * exp(-max(f - 2.0, 0.0) / 1.5) * step(2.0, f);

    // the stop: one frame of hard contrast as everything locks, then the colour drains to pale grey-blue and stays
    float pop = step(36.4, f) * step(f, 37.2);
    lin = mix(lin, mix(vec3(0.0, 0.0, 0.01), vec3(1.25), smoothstep(0.22, 0.40, luminance(lin))), 0.9 * pop);
    float drain = ramp(f, 37.2, 46.0);
    vec3 pale = srgbToLinear(vec3(0.70, 0.76, 0.84));
    float l2 = luminance(lin);
    vec3 grey = mix(pale * 0.03, pale * 1.3, smoothstep(0.0, 0.75, l2));
    lin = mix(lin, grey, 0.82 * drain);
    return lin;
}
