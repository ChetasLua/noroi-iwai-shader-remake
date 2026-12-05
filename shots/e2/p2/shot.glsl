// e2 p2  NANAMI on the beach, seen from behind, hands in his pockets. Out of white: the glare on the water first,
// then sky and sand, then him, burnt out and settling. A sea breeze crosses him as one force (collar, back, sleeve
// rolls, then hair); he breathes in, shifts his weight onto one hip, and at f18 looks back over his shoulder: face
// first, then the head, then the near shoulder opens. The wash runs up the sand and drains. The push in starts
// only after the turn has landed.

#define SHOT_GRAIN 0.012
#define SHOT_VIGNETTE 0.10

const vec2 NECK = vec2(1335.0, 262.0);
const vec2 LENS = vec2(1243.0, 168.0);
const vec2 SKULL = vec2(1320.0, 175.0);

float glints(vec2 q, float t, float cell, float seed) {
    vec2 g = q / vec2(cell, cell * 0.55);
    vec2 id = floor(g);
    vec3 r = hash32(id + seed);
    vec2 o = (g - id - 0.25 - 0.5 * r.xy) * vec2(cell, cell * 0.55);
    float tw = pow(max(sin(t * (3.0 + 4.0 * r.z) + 6.28 * r.x), 0.0), 3.0);
    float s = 2.0 + 5.0 * r.y;
    float star = exp(-abs(o.x) / s) * exp(-abs(o.y) / 0.7) + exp(-abs(o.y) / (0.7 * s)) * exp(-abs(o.x) / 0.7);
    return step(0.62, r.z) * tw * (star + 1.5 * exp(-dot(o, o) / 2.5));
}

// ---- acting curves ----
float breath(float f) { return ramp(f, -3.0, 12.0) - ramp(f, 22.0, 44.0); }                 // in, held through the look, then out
float antic(float f) { return bump(f, 12.5, 6.0); }                                         // a small dip away before the look
float faceLead(float f) { return snap(f, 16.0, 9.0); }                                      // the face goes first
float headTurn(float f) { return snap(f, 18.0, 9.0); }                                      // then the head, with overshoot
float shoulders(float f) { return spring(f, 20.5, 1.1, 5.0) - 0.30 * antic(f - 1.0); }      // then the shoulder line
float weight(float f) { return ramp(f, 6.0, 16.0) + 0.12 * jiggle(f, 16.0, 1.3, 5.0); }     // onto one hip before the look
// the breeze: two gusts. Everything reads it late by its distance from the collar.
float gust(float f) { return 0.30 + 0.95 * bump(f, 1.0, 15.0) + 0.70 * bump(f, 19.0, 14.0) + 0.10 * sin(f * 0.9); }
float clothLag(float y) { return (y - 300.0) / 62.0; }

// trunk, arms and trousers: everything the head rides on
vec2 trunkSrc(vec2 q, float f) {
    vec2 p = q;
    float w = weight(f);
    p.x += 9.0 * w * smoothstep(540.0, 830.0, q.y);                                 // hips slide to screen left
    p = turn(p, vec2(1300.0, 830.0), 0.022 * w, smoothstep(690.0, 800.0, q.y));     // and tip
    float up = 1.0 - smoothstep(500.0, 770.0, q.y);
    p = turn(p, vec2(1345.0, 640.0), -0.012 * weight(f - 2.0) - 0.034 * shoulders(f), up);   // shoulders tilt against the hips, then open with the look
    float br = breath(f);
    p.y += 5.0 * br * (1.0 - smoothstep(300.0, 620.0, q.y));                        // shoulders lift on the breath
    vec2 u = (q - vec2(1345.0, 470.0)) / vec2(250.0, 230.0);
    p = stretch(p, vec2(1345.0, 520.0), vec2(1.0 + 0.016 * br, 1.0), exp(-dot(u, u)));
    // elbows: pinned at shoulder and pocket, they open on the breath and trade places as the shoulders turn
    vec2 ul = (q - vec2(1200.0, 650.0)) / vec2(100.0, 150.0);
    vec2 ur = (q - vec2(1515.0, 650.0)) / vec2(90.0, 140.0);
    float sh = shoulders(f - 2.0);
    p.x += (4.0 * breath(f - 2.0) + 6.0 * sh) * exp(-dot(ul, ul));
    p.y += 3.5 * sh * exp(-dot(ul, ul));
    p.x -= (3.2 * breath(f - 3.0) - 4.0 * sh) * exp(-dot(ur, ur));
    p.y -= 2.5 * sh * exp(-dot(ur, ur));
    return p;
}
vec2 bodySrc(vec2 q, float t, float f) {
    vec2 p = trunkSrc(q, f);
    // the breeze comes off the sea (screen left): it presses the cloth on that side and fills the shirt on the lee
    // side, a swell that starts at the collar and reaches the belt and the sleeve rolls 6-7 frames later
    float g = gust(f - clothLag(q.y));
    float cloth = smoothstep(285.0, 360.0, q.y) * (1.0 - smoothstep(745.0, 775.0, q.y));
    float lee = smoothstep(1350.0, 1500.0, q.x) * (1.0 - smoothstep(650.0, 700.0, q.y) * smoothstep(1425.0, 1450.0, q.x));
    float wind = (1.0 - smoothstep(1170.0, 1300.0, q.x)) * (1.0 - smoothstep(660.0, 705.0, q.y));
    p.x -= cloth * (10.0 * lee + 4.0 * wind) * (g - 0.30);
    float low = smoothstep(560.0, 740.0, q.y) * (1.0 - smoothstep(1420.0, 1445.0, q.x)) * smoothstep(1230.0, 1290.0, q.x);
    p.y += cloth * low * 5.0 * (g - 0.30);                                           // the blouse above the belt fills and sags
    float rip = sin(q.y * 0.035 - t * 5.0 + q.x * 0.012) + 0.5 * sin(q.y * 0.08 - t * 7.5 + 2.0) + 0.4 * sin(q.x * 0.05 + t * 3.1);
    p.x += cloth * (0.35 + 0.65 * lee) * 2.6 * g * rip;
    // the rolled sleeves lift and drop last
    float gl = gust(f - 6.5) - 0.30;
    vec2 rl = (q - vec2(1205.0, 665.0)) / vec2(80.0, 45.0);
    vec2 rr = (q - vec2(1505.0, 665.0)) / vec2(70.0, 45.0);
    p.y += 4.5 * gl * exp(-dot(rl, rl)) + 6.0 * gl * exp(-dot(rr, rr));
    p.x -= 4.0 * gl * exp(-dot(rr, rr));
    // trousers flutter along the lee side
    float tr = smoothstep(800.0, 900.0, q.y);
    p.x += tr * 2.6 * gust(f - 8.0) * sin(q.y * 0.03 - t * 6.0) * smoothstep(1250.0, 1420.0, q.x);
    return p;
}
vec2 headSrc(vec2 q, float t, float f) {
    vec2 p = trunkSrc(q, f);
    float h = headTurn(f);
    float an = antic(f);
    p = turn(p, NECK, mix(-0.085, 0.0, h) - 0.030 * an + 0.020 * breath(f - 1.5) + 0.005 * sin(t * 1.6), 1.0);
    p.y -= 3.5 * an;                                                                 // the dip
    p = slide(p, SKULL, vec2(105.0, 130.0), vec2(-17.0, 2.0) * (1.0 - faceLead(f)) + vec2(-3.0, 2.5) * an);   // the face travels round the skull, ahead of the neck
    // hair: the breeze lifts the loose locks a few frames after the shirt, and they arrive after the head has stopped
    vec2 hr = p - SKULL;
    float wHair = smoothstep(62.0, 118.0, length(hr * vec2(1.0, 0.9))) * (1.0 - smoothstep(175.0, 215.0, p.y));
    float late = headTurn(f - 3.5) - h;
    float ha = 0.055 * (gust(f - 3.5) - 0.30) + 0.016 * gust(f - 3.5) * sin(t * 4.6 + hr.x * 0.03) + 0.008 * sin(t * 7.1 + hr.y * 0.05)
             + 0.13 * late + 0.04 * jiggle(f, 24.0, 2.4, 5.0);
    p = sway(p, vec2(1335.0, 150.0), 120.0, ha, wHair);
    return p;
}
// A drawn fold: a long wedge of the shirt's shade colour from apex a, opening to half-width w at b. Coverage.
float wedge(vec2 p, vec2 a, vec2 b, float w, float e) {
    vec2 ab = b - a;
    float L = length(ab);
    vec2 u = ab / L;
    float s = dot(p - a, u) / L;
    float d = abs(dot(p - a, vec2(-u.y, u.x)) + 0.10 * L * s * (1.0 - s));            // slightly bowed
    float half_ = w * s * (1.0 - 0.35 * s * s);
    return (1.0 - smoothstep(-e, e, d - half_)) * smoothstep(0.0, 0.06, s) * (1.0 - smoothstep(0.97, 1.0, s)) * smoothstep(0.5, 2.0, w);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float push = 0.75 * ramp(f, 26.0, 62.0);                    // slow, and only once the look has landed

    float dr = f / 35.0;
    vec2 c = mix(vec2(mix(930.0, 972.0, dr), 541.0), vec2(1245.0, 397.0), push);
    float vh = mix(mix(1040.0, 1020.0, dr), 722.0, push);
    c += vec2(1.4 * sin(t * 1.1), 1.0 * sin(t * 1.7 + 1.0));
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // ---- background: clouds drift, sea swells, foam comes in ----
    vec2 pb = q;
    float sky = 1.0 - smoothstep(385.0, 408.0, q.y);
    pb.x += 30.0 * t * sky;                                     // clouds drift (against the camera's own drift)
    float sea = smoothstep(412.0, 440.0, q.y) * (1.0 - smoothstep(800.0, 850.0, q.y));
    float depth = smoothstep(412.0, 820.0, q.y);                // 0 at the horizon, 1 at the shore
    float swell = sin(q.y * 0.045 - t * 2.4 + 0.004 * q.x) + 0.5 * sin(q.y * 0.11 - t * 3.3 + 1.7);
    pb.x += sea * (3.0 + 16.0 * depth) * swell;
    pb.y += sea * depth * (5.0 * sin(t * 2.0 + q.x * 0.006) + 2.5 * sin(t * 3.1 + q.x * 0.017));
    pb.y -= sea * depth * depth * 0.55 * f;                     // the painted foam lines travel in
    pb = clamp(pb, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, pb, e).rgb;
    // the sky's gradient, painted smooth (the traced one steps in bands above the horizon); clouds are left alone
    vec3 skyLin = srgbToLinear(mix(vec3(0.478, 0.780, 0.992), vec3(0.576, 0.824, 0.992), clamp((q.y - 60.0) / 350.0, 0.0, 1.0)));
    lin = mix(lin, skyLin, (1.0 - smoothstep(0.035, 0.11, abs(lin.r - skyLin.r))) * (1.0 - smoothstep(408.0, 411.0, q.y)));
    // the blurred fill left where he was cut out shows on the sand beside him: lay clean sand from further along
    float dCut = layerDist(L_BODY, q);
    float patch_ = (1.0 - smoothstep(22.0, 62.0, dCut)) * smoothstep(835.0, 880.0, q.y);
    if (patch_ > 0.0) lin = mix(lin, paintLayer(L_BG, clamp(vec2(q.x - 560.0, q.y + 32.0), vec2(0.5), REF_SIZE - 0.5), e).rgb, patch_);

    // offshore foam lines roll toward the shore, the nearer the faster
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        float yy = mix(478.0, 668.0, fi * 0.5) + (0.45 + 0.5 * fi) * f + 6.0 * sin(q.x * 0.008 + fi * 2.1) + 3.0 * sin(q.x * 0.023 + t + fi);
        float th = 1.2 + 1.6 * fi;
        float brk = smoothstep(0.42, 0.58, fbm(vec2(q.x * 0.006 + fi * 7.3 - t * 0.12, fi * 3.1), 3));
        float a = (1.0 - smoothstep(th, th + 1.6, abs(q.y - yy + 2.0 * fbm(vec2(q.x * 0.05, fi + t * 0.4), 2)))) * brk;
        lin = mix(lin, vec3(1.0), 0.85 * a * sea);
    }

    // the wash: a sheet of water runs well up the sand behind a lace of foam, stops, drains, and leaves the sand dark
    float shore = 838.0 - 0.058 * q.x + 6.0 * sin(q.x * 0.011 + 1.0);
    float upRun = ramp(f, 1.0, 15.0);
    float run = upRun * (1.0 - 0.85 * ramp(f, 17.0, 40.0));
    float lobes = 14.0 * fbm(vec2(q.x * 0.008, 3.0), 3) + 5.0 * sin(q.x * 0.03 + 1.3);
    float reach = 10.0 + (96.0 + lobes * 2.0) * run + 3.0 * sin(q.x * 0.05 + t * 1.3);
    float peak = 10.0 + (96.0 + lobes * 2.0) * upRun;
    float below = q.y - shore;
    float wet = smoothstep(-6.0, 6.0, below) * (1.0 - smoothstep(peak - 3.0, peak + 5.0, below)) * smoothstep(0.02, 0.2, upRun);
    lin *= mix(vec3(1.0), vec3(0.74, 0.76, 0.80), wet);
    float film = smoothstep(-8.0, 10.0, below) * (1.0 - smoothstep(reach - 2.0, reach + 2.0, below));
    lin = mix(lin, mix(lin, srgbToLinear(vec3(0.60, 0.89, 0.90)), 0.50), film);
    float lace = smoothstep(0.02, 0.25, fbm(vec2(q.x * 0.05 + t * 0.6, below * 0.16 - t * 1.4), 3) + 0.45 - abs(below - reach + 6.0) / 11.0);
    lace *= smoothstep(-8.0, 6.0, below) * (1.0 - smoothstep(reach, reach + 2.5, below));
    float streak = smoothstep(0.30, 0.55, fbm(vec2(q.x * 0.03 - t * 0.3, below * 0.22 - t * 2.0), 3)) * film * 0.5;
    lin = mix(lin, vec3(1.0), clamp(lace + streak, 0.0, 1.0) * 0.92);

    // moving light bands on the water, and the glitter path (it is the first thing to come out of the white)
    float wSea = 1.0 - ramp(f, -2.5, 4.0);
    float band = smoothstep(0.55, 1.0, sin(q.y * 0.09 - t * 2.4 + 0.5 * sin(q.x * 0.01 + t)));
    lin += vec3(0.35, 0.9, 0.9) * 0.035 * band * sea;
    float path = exp(-(q.x - 560.0) * (q.x - 560.0) / 176400.0) * (1.0 - smoothstep(430.0, 560.0, q.y)) * smoothstep(412.0, 420.0, q.y);
    float wide = 0.2 * smoothstep(412.0, 420.0, q.y) * (1.0 - smoothstep(470.0, 700.0, q.y));
    float gl = glints(q, t, 34.0, 5.0) + glints(q + 13.0, t * 1.3, 21.0, 31.0);
    vec3 glit = vec3(1.0, 1.0, 0.96) * 1.5 * gl * (path + 0.5 * wide);
    lin += glit;

    // out of white, the world: water, then sand, then sky
    float wBg = mix(1.0 - ramp(f, 2.0, 8.5), wSea, smoothstep(372.0, 470.0, q.y));
    wBg = mix(wBg, 1.0 - ramp(f, 1.0, 7.5), smoothstep(-90.0, 50.0, below));
    lin = mix(lin, vec3(1.7), wBg * wBg) + glit * 3.0 * wSea;

    // ---- Nanami ----
    vec2 pH = headSrc(q, t, f);
    vec2 pB = bodySrc(q, t, f);
    vec4 head = paintLayer(L_HEAD, pH, e);
    vec4 body = paintLayer(L_BODY, pB, e);
    float dB = layerDist(L_BODY, pB);
    // his soft shadow on the sand follows the posed body
    float d = layerDist(L_BODY, pB + vec2(-26.0, 0.0));
    lin *= 1.0 - 0.10 * (1.0 - smoothstep(-10.0, 30.0, d)) * smoothstep(800.0, 900.0, q.y) * (1.0 - wBg);
    // folds the breeze opens in the shirt and lets close again: wedges of the shirt's own shade, under the line work
    float isShirt = smoothstep(0.10, 0.20, body.b - body.r) * smoothstep(0.16, 0.22, body.b);
    float g1 = gust(f - clothLag(470.0)) - 0.30, g2 = gust(f - clothLag(690.0)) - 0.30, g3 = gust(f - 6.5) - 0.30;
    float fold = wedge(pB, vec2(1508.0, 452.0), vec2(1432.0, 566.0), 15.0 * g1, e);
    fold = max(fold, wedge(pB, vec2(1432.0, 632.0), vec2(1352.0, 742.0), 14.0 * g2, e));
    fold = max(fold, wedge(pB, vec2(1212.0, 428.0), vec2(1252.0, 548.0), 10.0 * g3, e));
    fold = max(fold, wedge(pB, vec2(1470.0, 585.0), vec2(1500.0, 668.0), 9.0 * g3, e));
    // the collar and near shoulder crease as he looks round
    float look = clamp(shoulders(f), 0.0, 1.2);
    fold = max(fold, wedge(pB, vec2(1296.0, 322.0), vec2(1226.0, 358.0), 7.0 * look, e));
    fold = max(fold, wedge(pB, vec2(1352.0, 330.0), vec2(1300.0, 392.0), 6.0 * look, e));
    body.rgb = mix(body.rgb, srgbToLinear(vec3(0.133, 0.271, 0.404)), fold * isShirt);
    vec3 headCol = over(head.rgb, paintLayer(L_INK, pH, e) * vec4(vec3(0.72), 1.0));    // line work and goggles ride each part
    vec3 bodyCol = over(body.rgb, paintLayer(L_INK, pB, e) * vec4(vec3(0.72), 1.0));
    // the collar's shadow on the neck moves with the turn
    float dBody = layerDist(L_BODY, pB + vec2(6.0, -9.0));
    headCol *= mix(vec3(1.0), vec3(0.80, 0.70, 0.66), (1.0 - smoothstep(-6.0, 3.0, dBody)) * smoothstep(235.0, 262.0, q.y));
    // the lens catches the sun as he comes round
    float flash = ramp(f, 20.0, 24.5) * (1.0 - ramp(f, 25.5, 33.0));
    vec2 lo = pH - LENS;
    float flare = exp(-dot(lo, lo) / 40.0) + 0.7 * exp(-abs(lo.x) / 22.0) * exp(-abs(lo.y) / 1.2) + 0.5 * exp(-abs(lo.y) / 14.0) * exp(-abs(lo.x) / 1.2);
    headCol += vec3(1.0, 1.0, 0.95) * 2.2 * flash * flare;
    // he comes out of the light last: burnt out, his edges still eaten by the glare, settling over 8 frames
    float figW = 1.0 - ramp(f, 0.5, 10.5);
    float inside = clamp(max(-dB, -layerDist(L_HEAD, pH)) / 60.0, 0.0, 1.0);
    float burn = smoothstep(0.0, 1.0, figW * 2.4 - 1.4 * inside);
    headCol = mix(headCol * (1.0 + 2.5 * burn), vec3(1.7), 0.45 * burn);      // over-exposed, not painted white
    bodyCol = mix(bodyCol * (1.0 + 2.5 * burn), vec3(1.7), 0.45 * burn);
    float wrap = 1.0 - 0.9 * smoothstep(0.35, 1.0, burn);                       // the glare wraps round his edges
    lin = over(lin, vec4(headCol, head.a * wrap));
    lin = over(lin, vec4(bodyCol, body.a * wrap));
    lin += vec3(1.0, 1.0, 0.95) * 0.5 * flash * flare * (1.0 - max(head.a, body.a));
    lin += vec3(0.5) * (1.0 - ramp(f, 0.0, 6.0));
    return lin;
}
