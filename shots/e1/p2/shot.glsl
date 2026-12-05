// e1 p2: the empty platform. The sealed cube falls in tumbling, hits on a corner at f9, bounces, comes down on its
// edge at f18, tips over a quarter turn onto its face (f24), rocks once and rests. The hanging tube flickers and
// swings from the knocks, the wet floor ripples and splashes. Plan: ../RIG.md.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.30

const float GROUND = 975.0;
const float HALF = 120.0;
const vec2 PIV = vec2(842.0, 975.0);        // the floor edge the cube tips over
const vec2 CD = vec2(962.0, 855.0);         // its centre as drawn
const float TH0 = -1.87;                    // attitude at the first hit (on a corner)
const float TH1 = -1.15;
// contacts, each on an output frame (f = 0.8 x output frame): corner hit, edge landing, flat slap, last tap
const float T1 = 8.8, T2 = 16.0, TS = 20.0, TT = 21.8;                    // attitude at the second (on the edge it tips over)

float hit(float f, float f0, float tau) { return step(f0, f) * exp(-(f - f0) / tau); }

// centre, attitude (0 = as drawn, radians clockwise on screen) and squash of the cube at frame f
void cubeState(float f, out vec2 C, out float th, out float sq) {
    float h = 0.0;
    float x18 = PIV.x + HALF * (cos(TH1) + sin(TH1));
    if (f < T1) {
        float x = f / T1;
        h = 820.0 * (1.0 - x * x);                                   // already in frame a few frames after the cut
        th = TH0 - 0.95 * (1.0 - x);
    } else if (f < T2) {
        float x = (f - T1) / (T2 - T1);
        h = 150.0 * 4.0 * x * (1.0 - x);
        th = mix(TH0, TH1, x * (1.6 - 0.6 * x));
    } else {
        float x = clamp((f - T2) / (TS - T2), 0.0, 1.0);
        th = TH1 * (1.0 - x * x);                                    // falls over faster and faster
        float r = clamp((f - TS) / (TT - TS), 0.0, 1.0);
        th -= 0.085 * sin(3.14159 * r) * step(TS, f);                // the far edge slaps down, lifts once more, taps
        float r2 = clamp((f - TT) / 1.4, 0.0, 1.0);
        th -= 0.022 * sin(3.14159 * r2) * step(TT, f);               // a last small rock, then still
    }
    if (f < T2) {
        float cx = mix(x18 - 215.0, x18, f / T2);
        C = vec2(cx, GROUND - HALF * (abs(cos(th)) + abs(sin(th))) - h + 22.0 * (1.0 - smoothstep(T2 - 3.0, T2, f)));   // the drawn cube is not a square: on a corner it sits lower
    } else {
        float cs = cos(th), sn = sin(th);
        C = PIV + vec2(HALF * cs + HALF * sn, HALF * sn - HALF * cs);
    }
    // on the contact frame the soft body is squashed onto the floor; it stretches as it leaves
    sq = 0.15 * hit(f, T1, 0.9) + 0.10 * hit(f, T2, 0.8) + 0.09 * hit(f, TS, 1.1) + 0.03 * hit(f, TT, 0.9);
    sq -= 0.07 * smoothstep(T1 + 0.5, T1 + 1.4, f) * (1.0 - smoothstep(T1 + 1.6, T1 + 3.2, f));
    sq -= 0.07 * smoothstep(T1 - 4.5, T1 - 0.4, f) * step(f, T1 - 0.2);            // stretched by the fall
}
vec2 cubeSrc(vec2 q, float f) {
    vec2 C; float th, sq;
    cubeState(f, C, th, sq);
    vec2 p = q;
    p.y = GROUND + (p.y - GROUND) / (1.0 - sq);
    p.x = C.x + (p.x - C.x) / (1.0 + 0.6 * sq);
    vec2 v = p - C;
    float cs = cos(th), sn = sin(th);
    return CD + vec2(v.x * cs + v.y * sn, -v.x * sn + v.y * cs);
}

float tubeLevel(float f) {
    float h = hash11(floor(f * 1.25) * 1.37 + 3.1);
    float lvl = 1.0 - 0.50 * step(0.72, h) - 0.25 * step(0.93, h);
    lvl *= 0.96 + 0.04 * sin(f * 2.9);
    lvl *= 1.0 - 0.70 * hit(f, T1, 1.1) - 0.50 * hit(f, T2, 0.9) - 0.40 * hit(f, TS, 0.8);     // every knock dims it
    return clamp(lvl, 0.12, 1.0);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    vec2 C; float th, sq;
    cubeState(f, C, th, sq);
    float hgt = clamp((GROUND - HALF - C.y) / 400.0, 0.0, 1.0);

    // ---- camera: looks up the hall, whips down after the falling cube, takes each knock, then creeps in on it
    float fol = ramp(f, 1.0, T1 + 0.8);
    float push = ramp(f, T1 + 1.0, 27.0);
    float vh = mix(mix(930.0, 900.0, fol), 770.0, push);
    vec2 c = vec2(mix(960.0, 968.0, push), mix(mix(465.0, 628.0, fol), 690.0, push));
    c.y += 22.0 * jiggle(f, T1, 2.6, 7.0) + 10.0 * jiggle(f, T2, 3.0, 8.0) + 12.0 * jiggle(f, TS, 3.2, 8.0);
    c.x += 5.0 * jiggle(f, T1 + 0.3, 3.4, 7.0) + 6.0 * jiggle(f, TS, 2.7, 8.0) + 3.0 * sin(f * 0.13);
    float roll = 0.006 * jiggle(f, T1, 2.2, 6.0) - 0.004 * jiggle(f, TS, 2.4, 7.0);
    c.y = min(c.y, 1078.0 - 0.5 * vh);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    // ---- the wet floor: rings run out from every landing and bend what it mirrors
    float lvl = tubeLevel(f);
    float floorM = smoothstep(655.0, 720.0, q.y);
    float wave = 0.0, ringL = 0.0;
    for (int i = 0; i < 4; i++) {
        float f0 = i == 0 ? T1 : (i == 1 ? T2 : (i == 2 ? TS : TT));
        float x0 = i == 0 ? PIV.x - HALF - 40.0 : (i == 1 ? PIV.x : PIV.x + 2.0 * HALF);
        float amp = i == 0 ? 1.0 : (i == 1 ? 0.6 : (i == 2 ? 0.75 : 0.3));
        float age = f - f0;
        if (age < 0.0) continue;
        vec2 d = (q - vec2(x0, GROUND - 4.0)) * vec2(1.0, 3.6);
        float r = length(d);
        for (int j = 0; j < 2; j++) {
            float R = (j == 0 ? 60.0 : 10.0) + (j == 0 ? 46.0 : 30.0) * age;
            float w = 9.0 + 1.6 * age;
            float g = exp(-pow((r - R) / w, 2.0)) * exp(-age / (j == 0 ? 6.0 : 4.0)) * amp;
            wave += g * (r - R) / w;
            ringL += g;
        }
    }
    vec2 qb = q;
    qb.x += 9.0 * wave * floorM;
    qb.y += 3.0 * wave * floorM;
    // a slow shimmer in the standing water, stronger near the camera
    qb.x += floorM * smoothstep(700.0, 1080.0, q.y) * 2.2 * sin(q.y * 0.09 + f * 0.33 + 2.0 * sin(q.x * 0.004));
    // the tube hangs from its bracket: every knock sets it swinging
    float swing = 0.022 * jiggle(f, T1 + 0.5, 1.15, 2.2) + 0.012 * jiggle(f, T2 + 0.5, 1.4, 3.0) + 0.012 * jiggle(f, TS + 0.5, 1.3, 3.0);
    float wTube = boxMask(q, vec2(905.0, -20.0), vec2(1020.0, 372.0), 50.0);
    float sag = clamp(q.y / 360.0, 0.0, 1.0);
    qb.x -= wTube * swing * 360.0 * sag * sag;
    // ... and its long reflection on the floor swings the other way
    qb.x += floorM * exp(-abs(q.x - 962.0) / 90.0) * swing * 240.0;

    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    // the floor under the drawn cube: carry the reflections straight down through the hole
    float hole = 1.0 - smoothstep(4.0, 12.0, min(layerDist(L_CUBE, qb), layerDist(L_SHADOW, qb)));
    if (hole > 0.0) {
        vec3 up = paintLayer(L_BG, vec2(qb.x, 734.0), e).rgb;
        vec3 dn = paintLayer(L_BG, vec2(qb.x, 1004.0), e).rgb;
        lin = mix(lin, mix(up, dn, smoothstep(734.0, 1004.0, qb.y)), hole);
    }
    lin = over(lin, paintLayer(L_LINES, qb, e));
    float tube = boxMask(qb, vec2(938.0, 40.0), vec2(986.0, 362.0), 6.0);
    float glowT = exp(-abs(qb.x - 962.0) / 70.0) * (1.0 - smoothstep(330.0, 560.0, qb.y));
    float refl = exp(-abs(qb.x - 962.0) / 60.0) * smoothstep(640.0, 700.0, qb.y);
    float lightDep = clamp(0.55 + 0.9 * max(max(tube, 0.6 * glowT), 0.7 * refl), 0.0, 1.0);
    lin *= mix(1.0, lvl, lightDep);
    vec3 green = srgbToLinear(vec3(0.55, 1.0, 0.78));
    lin += green * (0.10 * glowT + 0.04 * refl) * lvl * lvl;
    lin += green * 0.20 * ringL * lvl * floorM;

    // ---- dust shaken off the ceiling by the first landing, falling through the tube's light
    for (int i = 0; i < 16; i++) {
        float fi = float(i);
        float age = f - T1 - 0.5 - 3.0 * hash11(fi * 2.3);
        if (age < 0.0) continue;
        vec2 o = vec2(700.0 + 520.0 * hash11(fi * 5.1 + 0.7) + 9.0 * sin(age * 0.5 + fi), 20.0 + 150.0 * hash11(fi * 9.4) + age * (9.0 + 9.0 * hash11(fi)) + 0.25 * age * age);
        float r = 1.6 + 1.8 * hash11(fi * 4.4);
        lin += green * 0.30 * lvl * exp(-abs(o.x - 962.0) / 260.0) * (1.0 - smoothstep(r - e, r + e, length(q - o))) * (1.0 - smoothstep(600.0, 700.0, o.y));
    }

    // ---- the cube's image in the wet floor: broken into bands by the ripples, green like everything the floor mirrors
    float GM = GROUND + 6.0;
    if (q.y > GM - 40.0) {
        vec2 qm = vec2(q.x + 9.0 * sin(q.y * 0.21 + f * 0.6) + 16.0 * wave, 2.0 * GM - q.y - 10.0 * wave);
        vec4 rc = paintLayer(L_CUBE, cubeSrc(qm, f), e);
        float fall = 1.0 - smoothstep(20.0, 210.0, q.y - GM);
        float band = 0.50 + 0.50 * step(0.38, fract(q.y / 12.0 - f * 0.11 + 0.35 * sin(q.x * 0.021 + f * 0.2)));
        lin = mix(lin, rc.rgb * vec3(0.46, 0.80, 0.66) * lvl, rc.a * 0.66 * fall * band * (1.0 - 0.85 * hgt));
    }

    // ---- shadow: a soft blob that tightens as the cube comes down, the drawn one once it rests
    float rest = ramp(f, TS - 0.5, TS + 1.5);
    vec2 sd = (q - vec2(C.x + 14.0 + 30.0 * hgt, GROUND - 2.0)) / vec2(168.0 - 70.0 * hgt, 24.0 - 10.0 * hgt);
    float blob = (1.0 - smoothstep(0.50, 1.0, length(sd))) * (0.66 - 0.48 * hgt) * (1.0 - 0.55 * rest);
    lin *= 1.0 - blob;
    vec4 shd = paintLayer(L_SHADOW, q, e);
    lin = over(lin, vec4(shd.rgb * mix(1.0, lvl, 0.5), shd.a * rest));

    // ---- the cube, in the room's light: green rim on the edges turned to the tube, green-dark on the sides turned away
    vec4 cube = paintLayer(L_CUBE, cubeSrc(q, f), e);
    vec2 Ld = normalize(vec2(962.0, 200.0) - C);
    float rim = cube.a * (1.0 - paintLayer(L_CUBE, cubeSrc(q + Ld * 5.0, f), e).a);
    float away = clamp(dot((q - C) / (1.3 * HALF), -Ld), -1.0, 1.0);
    vec3 roomTint = vec3(0.80, 0.95, 0.87) * mix(1.0, lvl, 0.55);
    cube.rgb *= roomTint * mix(vec3(1.0), vec3(0.48, 0.66, 0.60), smoothstep(-0.2, 0.9, away));
    cube.rgb += green * 0.34 * lvl * rim;
    // the last two frames of the fall: one drawn smear behind it, opaque, in its own colours, combed into speed lines
    float fast = step(T1 - 2.0, f) * step(f, T1 - 0.2);
    if (fast > 0.0 && cube.a < 0.99) {
        vec2 Cp; float thp, sqp;
        cubeState(f - 0.4, Cp, thp, sqp);
        vec2 dv = C - Cp;
        vec2 dir = dv / max(length(dv), 1e-3);
        float wl = dot(q - C, vec2(-dir.y, dir.x));
        float tooth = valueNoise(vec2(wl / 34.0, 3.0));
        float Ls = 40.0 + 170.0 * tooth * tooth;
        vec4 sm = vec4(0.0);
        for (int i = 1; i <= 7; i++) {
            vec4 s2 = paintLayer(L_CUBE, cubeSrc(q + dir * (Ls * float(i) / 7.0), f), e);
            if (sm.a < 0.5 && s2.a > 0.5) sm = s2;
        }
        float line = step(fract(wl / 29.0 + 0.3 * tooth), 0.09);
        vec3 smc = srgbToLinear(vec3(0.40, 0.34, 0.29)) * roomTint * mix(0.85, 0.40, line);
        cube.rgb = mix(smc, cube.rgb, cube.a);
        cube.a = max(cube.a, sm.a);
    }
    lin = over(lin, cube);

    // ---- water thrown up by each landing: drops fly out on arcs and fall back
    for (int i = 0; i < 30; i++) {
        float fi = float(i);
        float f0 = i < 14 ? T1 : (i < 22 ? T2 : TS);
        float x0 = i < 14 ? PIV.x - HALF - 40.0 : (i < 22 ? PIV.x : PIV.x + 2.0 * HALF);
        float pw = i < 14 ? 1.0 : 0.62;
        float age = f - f0 - 0.3;
        if (age < 0.0) continue;
        float h1 = hash11(fi * 3.7 + 1.3), h2 = hash11(fi * 8.1 + 4.0), h3 = hash11(fi * 5.3 + 2.2);
        vec2 v = vec2((h1 - 0.5) * 2.0 * (11.0 + 9.0 * h3), -(9.0 + 17.0 * h2)) * pw;
        vec2 o = vec2(x0 + (h1 - 0.5) * 150.0, GROUND - 8.0 + 14.0 * (h3 - 0.5)) + v * age + vec2(0.0, 1.55 * age * age);
        if (o.y > GROUND + 16.0) continue;
        vec2 vel = v + vec2(0.0, 3.1 * age);
        vec2 dir = vel / max(length(vel), 1e-3);
        float r = (3.2 + 3.6 * h3) * pw;
        float d = sdSegment(q, o, o - dir * (1.0 + 0.22 * length(vel))) - r;
        vec4 drop = celShape(d, vec3(0.63, 0.86, 0.72) * (0.35 + 0.65 * lvl), vec3(0.07, 0.11, 0.10), 1.4, e);
        lin = over(lin, drop);
    }
    return lin;
}
