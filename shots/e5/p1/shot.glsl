// e5 p1  Rain. Wide: the tiny kneeling figure in the crater, one slow push in through heavy rain.
// Yuji is rigged (body, two arms, head): he sobs, curls down, lifts a fist and drives it into the water (f52),
// thumps once more with the other hand, then starts to rear up into the scream of p2. See ../RIG.md.

const vec2 WAIST = vec2(962.0, 742.0);
const vec2 NECK = vec2(962.0, 686.0);
const float SHY = 676.0;      // shoulder line
const float WRY = 759.0;      // wrist line (the fists below it stay on the ground)
const vec2 FISTL = vec2(950.0, 778.0);
const vec2 FISTR = vec2(975.0, 778.0);
const vec3 RAINC = vec3(0.60, 0.68, 0.80);

// ---------------- acting curves: functions of time so that later body parts can be called late ----------------
float sobs(float f) {         // each sob: the shoulders jump and ring down
    return 0.6 * jiggle(f, 4.0, 2.6, 5.0) + 1.0 * jiggle(f, 13.0, 3.0, 5.0) + 1.3 * jiggle(f, 26.0, 3.0, 5.0)
         + 0.9 * jiggle(f, 29.5, 3.4, 5.5) + 1.2 * jiggle(f, 39.0, 2.8, 4.5) + 0.8 * jiggle(f, 57.0, 3.2, 5.0);
}
float curl(float f) {         // 0 as drawn, 1 folded down over the fists, negative = rising
    return 0.3 * ramp(f, 14.0, 21.0) + 0.7 * ramp(f, 30.0, 41.0) - 0.45 * ramp(f, 43.0, 48.5)
         + 0.75 * smoothstep(50.4, 52.0, f) + 0.35 * jiggle(f, 52.0, 2.6, 5.0) - 2.3 * ramp(f, 61.5, 73.0);
}
float leanX(float f) {        // shoulders shift sideways, px (+ = image right)
    return -2.0 * ramp(f, 22.0, 30.0) + 5.5 * ramp(f, 43.0, 49.0) - 6.0 * smoothstep(50.4, 52.0, f)
         + 2.5 * ramp(f, 54.0, 60.0) + 1.5 * jiggle(f, 52.0, 2.2, 4.0);
}
float trem(float f) {         // muscles shaking under tension
    return (0.3 + 0.6 * ramp(f, 30.0, 44.0) * (1.0 - ramp(f, 52.0, 58.0))) * sin(f * 2.9) * (0.6 + 0.4 * sin(f * 0.7 + 1.0));
}
float liftL(float f) { return 19.0 * ramp(f, 43.0, 49.3) * (1.0 - smoothstep(50.4, 51.8, f)); }   // his right fist (image left)
float liftR(float f) { return 6.0 * ramp(f, 56.0, 59.5) * (1.0 - smoothstep(60.2, 61.2, f)); }
float headBack(float f) { return ramp(f, 63.0, 73.0); }

// displacement (shown minus source) of body paint at source position p
vec2 bodyD(vec2 p, float f) {
    float h = clamp((WAIST.y - p.y) / (WAIST.y - SHY), 0.0, 1.0);
    float hw = h * h * (3.0 - 2.0 * h);
    float dy = 6.5 * curl(f) * hw - (2.4 * sobs(f) + 0.9 * sin(f * 0.26) + trem(f)) * hw * hw;
    return vec2(leanX(f) * hw, dy);
}
// an arm: the shoulder rides the body, the fist stays on the ground (or lifts), the elbow bows outward
vec2 armD(vec2 p, float f, float side, float lift) {
    float w = clamp((WRY - p.y) / (WRY - SHY), 0.0, 1.0);
    vec2 ds = bodyD(vec2(962.0, SHY), f);
    vec2 d = ds * w;
    d.y -= lift * (1.0 - w * w) + 0.18 * lift * w;
    d.x += side * ((0.55 * max(ds.y, 0.0) + 0.5 * lift) * sin(3.14159 * w) + 0.15 * lift * (1.0 - w));
    return d;
}

// head offset (shown minus source) at time f: rides the shoulders late, hangs lower as he folds, whips on the hit,
// lifts at the end. Called late again for the hair tips.
vec2 headOff(float f) {
    float fh = f - 1.5;
    vec2 dh = bodyD(vec2(962.0, SHY), fh);
    dh.y += 4.0 * max(curl(f - 3.0), -0.2) + 2.5 * jiggle(fh, 52.0, 3.0, 5.0) + 1.2 * sobs(f - 2.5) - 10.0 * headBack(f);
    dh.x += 0.25 * leanX(f - 2.5);
    return dh;
}
float sdEll(vec2 p, vec2 c, vec2 r) { return (length((p - c) / r) - 1.0) * min(r.x, r.y); }

// The red hood of his uniform (the close-up's costume), bunched round the collar and over the shoulders, drawn in
// the art's flat two-tone with its ink line, graded into the rain like the rest of the wide. p = body source px.
vec4 hoodPiece(vec2 p, float e) {
    float d = sdEll(p, vec2(962.0, 680.5), vec2(22.0, 6.5));
    d = smin(d, sdEll(p, vec2(944.0, 677.5), vec2(7.5, 4.5)), 3.0);
    d = smin(d, sdEll(p, vec2(980.0, 677.5), vec2(7.5, 4.5)), 3.0);
    d = smin(d, sdEll(p, vec2(962.0, 686.0), vec2(7.0, 4.0)), 3.0);           // the fold that hangs over the collar
    d = max(d, layerDist(L_BODY, p) + 1.2);                                      // never past his outline
    if (d > 3.0) return vec4(0.0);
    // two tones: lit top, shadowed underside and inner fold, a crease line
    float sh = smoothstep(-0.5, 0.5, p.y - 681.0 - 2.0 * sin((p.x - 962.0) * 0.12));
    vec3 fill = mix(vec3(0.50, 0.28, 0.31), vec3(0.27, 0.16, 0.19), sh);
    vec4 c = celShape(d, fill, vec3(0.09, 0.09, 0.13), 0.7, e);
    float crease = (1.0 - smoothstep(0.0, 0.35, abs(p.y - 683.0 - 0.012 * (p.x - 962.0) * (p.x - 962.0)))) * step(d, -1.0) * step(abs(p.x - 962.0), 12.0);
    c.rgb = mix(c.rgb, srgbToLinear(vec3(0.20, 0.12, 0.15)), 0.7 * crease);
    return c;
}

float rainSheet(vec2 uv, float cw, float len, float ph, float th, float seed, float dens) {
    uv.x += uv.y * 0.10;
    float col = floor(uv.x / cw);
    float r = hash12(vec2(col, seed));
    float r2 = hash12(vec2(col, seed + 31.0));
    float x = (fract(uv.x / cw) - 0.5) * cw - (r - 0.5) * cw * 0.6;
    float y = uv.y / len - ph * (0.75 + 0.5 * r2) + r * 23.0;
    float cy = floor(y);
    float fy = fract(y);
    float on = step(1.0 - dens, hash12(vec2(col + 7.0, cy + seed)));
    float body = smoothstep(0.05, 0.75, fy) * (1.0 - smoothstep(0.86, 0.94, fy));
    return on * body * (1.0 - smoothstep(th * 0.4, th, abs(x)));
}

// rain rings on standing water
float rings(vec2 q, float t) {
    float persp = mix(0.55, 1.6, clamp((q.y - 620.0) / 460.0, 0.0, 1.0));
    vec2 g = vec2(q.x, (q.y - 620.0) * 2.6) / (70.0 * persp);
    float acc = 0.0;
    for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
        vec2 cid = floor(g) + vec2(float(i), float(j));
        vec3 rnd = hash32(cid + 3.0);
        float age = fract(t * (0.55 + 0.35 * rnd.z) + rnd.x * 9.0);
        vec2 d = g - cid - 0.2 - 0.6 * rnd.xy;
        float rr = length(d);
        float rad = 0.08 + 0.55 * age;
        float w = 0.035 + 0.02 * age;
        acc += (1.0 - smoothstep(0.0, w, abs(rr - rad))) * (1.0 - age) * (1.0 - age) * step(0.35, rnd.y);
        acc += 0.5 * (1.0 - smoothstep(0.0, w, abs(rr - rad * 0.55))) * (1.0 - age) * (1.0 - age) * step(0.35, rnd.y) * step(0.25, age);
    }
    return acc;
}
// one ring thrown by the body: opens from c, age in frames
float ringAt(vec2 q, vec2 c, float age, float speed) {
    if (age < 0.0) return 0.0;
    float d = length((q - c) * vec2(1.0, 2.8));
    float r = 5.0 + speed * age;
    return (1.0 - smoothstep(0.0, 1.3, abs(d - r))) * exp(-age / 9.0);
}
// water thrown up by a fist: n beads on arcs
float splash(vec2 q, vec2 o, float age, float power, float seed) {
    if (age < 0.0 || age > 11.0) return 0.0;
    float acc = 0.0;
    for (int i = 0; i < 9; i++) {
        vec2 r = hash32(vec2(float(i), seed)).xy;
        float a = mix(-2.75, -0.4, r.x);
        vec2 v = power * (0.55 + 0.6 * r.y) * vec2(cos(a) * 0.8, sin(a));
        vec2 pos = o + v * age + vec2(0.0, 0.17 * age * age);
        if (pos.y > o.y + 1.0) continue;
        vec2 d = q - pos;
        d = vec2(d.x, d.y * 0.7);
        acc += 1.0 - smoothstep(0.5, 1.5, length(d));
    }
    return min(acc, 1.0) * (1.0 - smoothstep(7.0, 11.0, age));
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- camera: one slow push toward him, a breath of drift, a knock when the fist lands ----
    float k = f / 71.0;
    float push = mix(1.0 - pow(1.0 - k, 2.0), ramp(f, 0.0, 71.0), 0.35);      // most of the travel early, so the acting plays close
    float vh = mix(1080.0, 540.0, push);
    vec2 c = mix(vec2(960.0, 540.0), vec2(962.0, 704.0), push);
    c += (1.0 - vh / 1080.0) * vec2(5.0 * sin(t * 0.9) + 0.25 * leanX(f - 4.0), 3.0 * sin(t * 1.3 + 1.0));
    c.y += 1.6 * jiggle(f, 52.0, 5.0, 9.0) - 4.0 * (1.0 - vh / 1080.0) * headBack(f - 1.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // ---- world ----
    float hitE = (f > 52.0 ? exp(-(f - 52.0) / 9.0) : 0.0) + (f > 61.0 ? 0.4 * exp(-(f - 61.0) / 7.0) : 0.0);
    vec2 qb = q;
    // the hanging traffic light swings in the wind
    qb = turn(qb, vec2(380.0, 212.0), 0.075 * sin(t * 2.1) + 0.03 * sin(t * 4.7 + 1.0), ellipseMask(q, vec2(360.0, 282.0), vec2(48.0, 70.0), 14.0));
    // the bent pole and the cables shiver in the wind
    qb.x += 1.2 * sin(t * 3.4 + q.y * 0.01) * boxMask(q, vec2(40.0, 140.0), vec2(300.0, 690.0), 40.0) * (1.0 - smoothstep(200.0, 690.0, q.y));
    // his reflection breaks up on the moving water
    float refl = boxMask(q, vec2(922.0, 791.0), vec2(1004.0, 885.0), 14.0);
    qb.x += refl * (0.8 + 2.5 * hitE + 0.8 * abs(sobs(f - 2.0))) * sin(q.y * 0.85 - f * 0.75 + 2.0 * sin(q.y * 0.21 + f * 0.3));
    qb.y += refl * (0.8 * curl(f - 2.0) + 2.0 * hitE * sin(q.y * 0.4 - f * 0.9));
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    // the standing water shimmers: its reflections break into wobbling rows
    float pud = smoothstep(0.16, 0.26, luminance(lin)) * smoothstep(740.0, 800.0, q.y) * (1.0 - refl);
    if (pud > 0.01) {
        vec2 qw = qb + vec2(1.1 * sin(q.y * 0.7 + t * 8.0 + 4.0 * fbm(q * 0.01 + vec2(0.0, t), 2)), 0.0);
        lin = mix(lin, paintLayer(L_BG, qw, e).rgb, pud);
    }
    float ground = smoothstep(600.0, 660.0, q.y);

    float far = rainSheet(q, 9.0, 70.0, t * 9.0, 0.9, 1.0, 0.55) + rainSheet(q + 300.0, 13.0, 95.0, t * 8.0, 1.1, 5.0, 0.5);
    lin += RAINC * 0.10 * far;
    lin = mix(lin, RAINC * 0.30, 0.10 * (1.0 - ground) + 0.035 * fbm(vec2(q.x * 0.004 + t * 0.15, q.y * 0.01 - t * 1.2), 3));

    float water = smoothstep(0.10, 0.22, luminance(lin)) * ground;
    float rg = rings(q, t);
    // rings he makes: knees on every sob, the fists when they land
    float mine = 0.0;
    float st[6] = float[6](4.0, 13.0, 26.0, 29.5, 39.0, 57.0);
    for (int i = 0; i < 6; i++) {
        mine += 0.5 * ringAt(q, vec2(913.0, 777.0), f - st[i] - 1.0, 1.5) + 0.5 * ringAt(q, vec2(1012.0, 777.0), f - st[i] - 1.6, 1.4);
    }
    mine += 1.6 * ringAt(q, FISTL + vec2(0.0, 1.0), f - 51.8, 3.2) + 1.0 * ringAt(q, FISTL + vec2(0.0, 1.0), f - 54.0, 2.4);
    mine += 0.9 * ringAt(q, FISTR + vec2(0.0, 1.0), f - 61.2, 2.6);
    lin += RAINC * ((0.10 + 0.30 * water) * rg + 0.34 * mine * step(770.0, q.y)) * ground;

    // ---- him ----
    vec2 pb = q;
    for (int i = 0; i < 3; i++) pb = q - bodyD(pb, f);
    vec4 body = paintLayer(L_BODY, pb, e);

    float lL = liftL(f);
    float lR = liftR(f);
    vec2 pl = q;
    for (int i = 0; i < 4; i++) pl = q - armD(pl, f, -1.0, lL);
    vec2 pr = q;
    for (int i = 0; i < 4; i++) pr = q - armD(pr, f, 1.0, lR);
    // the fists grind on the ground while he shakes
    pl.x += 0.6 * trem(f + 3.0) * smoothstep(WRY - 6.0, WRY + 4.0, pl.y) * step(lL, 0.5);
    vec4 armL = paintLayer(L_ARML, pl, e);
    vec4 armR = paintLayer(L_ARMR, pr, e);

    // head: rides the shoulders late, hangs lower as he folds, whips on the hit, tips back at the end
    vec2 dh = headOff(f);
    float hb = headBack(f);
    float roll = 0.018 * leanX(f - 2.5) + 0.03 * sin(f * 0.37 + 0.5) * ramp(f, 26.0, 40.0) * (1.0 - ramp(f, 50.0, 53.0)) + 0.05 * jiggle(f, 53.0, 2.4, 4.5);
    vec2 ph = q - dh;
    ph = turn(ph, NECK, roll, 1.0);
    ph = stretch(ph, NECK, vec2(1.0 + 0.06 * hb, 1.0 - 0.18 * hb + 0.025 * sobs(f - 3.5)), 1.0);
    // hair: heavy and wet, follows late, flicks after the hit, the wind worries it
    float hairA = 0.035 * (leanX(f - 6.0) - leanX(f - 2.5)) + 0.14 * jiggle(f, 53.5, 2.8, 4.0) + 0.05 * jiggle(f, 62.5, 2.5, 4.0)
                + 0.035 * sin(t * 3.1) * sin(t * 1.3 + 2.0) + 0.05 * sobs(f - 4.5);
    ph = sway(ph, vec2(962.0, 680.0), 46.0, hairA, 1.0);
    ph.x += 0.8 * sin(ph.y * 0.5 + t * 6.0) * (1.0 - smoothstep(640.0, 652.0, ph.y));       // spike tips shiver
    // wet hair is heavy: the hanging tips (lower and outer hair) trail the head by 2.5 frames
    vec2 crown = vec2(962.0, 650.0);
    float tipW = smoothstep(12.0, 24.0, length((ph - crown) * vec2(1.0, 1.3))) * (1.0 - smoothstep(674.0, 680.0, ph.y));
    ph += tipW * (dh - headOff(f - 2.5));
    vec4 head = paintLayer(L_HEAD, ph, e);
    // rain-soaked clumps: the flat pink breaks into darker wet bundles running from the crown to the tips, with
    // pale wet glints on the top of the clumps
    {
        vec2 dc = ph - crown;
        float rr = length(dc);
        float ang = atan(dc.y, dc.x);
        float hairM = head.a * (1.0 - smoothstep(670.0, 676.0, ph.y)) * smoothstep(0.14, 0.24, head.r) * step(head.g, head.r);
        float st = sin(ang * 23.0 + 1.2 * valueNoise(vec2(ang * 4.0, 1.0)));
        float clump = smoothstep(0.80, 0.98, st) * smoothstep(7.0, 15.0, rr);
        head.rgb *= 1.0 - 0.22 * clump * hairM;
        float glint = (1.0 - smoothstep(0.0, 0.25, abs(st + 0.35))) * smoothstep(8.0, 16.0, rr) * step(dc.y, 2.0) * step(0.6, hash12(vec2(floor(ang * 23.0 / 6.2831853 * 4.0), 3.0)));
        head.rgb = mix(head.rgb, srgbToLinear(vec3(0.84, 0.82, 0.90)), 0.45 * glint * hairM);
    }

    // contact shadows of the fists on the wet ground (they leave with a lifted fist)
    float shL = (1.0 - smoothstep(0.0, 1.0, length((q - FISTL) / vec2(11.0, 2.6)))) * (1.0 - smoothstep(0.0, 6.0, lL));
    float shR = (1.0 - smoothstep(0.0, 1.0, length((q - FISTR) / vec2(11.0, 2.6)))) * (1.0 - smoothstep(0.0, 4.0, lR));
    lin *= 1.0 - 0.45 * max(shL, shR);

    // the knees and shins sit IN the puddle: a dark wet contact shadow fused to the underside, then a thin
    // water line where the surface meets the cloth
    {
        float dK = layerDist(L_BODY, pb);
        float under = smoothstep(762.0, 772.0, q.y) * (1.0 - smoothstep(60.0, 72.0, abs(q.x - 962.0)));
        float sh = (1.0 - smoothstep(0.0, 4.5, dK)) * step(0.0, dK) * under;
        lin *= 1.0 - 0.55 * sh;
        float wl = (1.0 - smoothstep(0.0, 0.7, abs(dK - 3.0))) * under * step(0.0, layerDist(L_BODY, pb - vec2(0.0, 4.0)));
        lin = mix(lin, RAINC * 0.55, 0.55 * wl);
    }
    lin = over(lin, body);
    lin = over(lin, armL);
    lin = over(lin, armR);
    // torn shoulders, as in the close-up: ragged rips at the outer shoulder seams
    for (int i = 0; i < 2; i++) {
        vec2 pa = i == 0 ? pl : pr;
        vec2 tc0 = i == 0 ? vec2(933.5, 688.0) : vec2(991.0, 690.0);
        float dt = sdEll(pa, tc0, vec2(1.5, 4.2)) + 0.9 * (valueNoise(pa * 1.7 + float(i) * 7.0) - 0.5);
        vec4 rip = celShape(dt, vec3(0.44, 0.30, 0.33), vec3(0.08, 0.08, 0.12), 0.6, e);   // the red lining shows through
        lin = over(lin, vec4(rip.rgb, rip.a * (i == 0 ? armL.a : armR.a)));
    }
    lin = over(lin, hoodPiece(pb, e));
    lin = over(lin, head);

    // rain bursting on his head and shoulders: flecks on the up-facing rim
    float dH = layerDist(L_HEAD, ph);
    float dB = min(layerDist(L_BODY, pb), min(layerDist(L_ARML, pl), layerDist(L_ARMR, pr)));
    float dAll = min(dH, dB);
    float dBelow = min(layerDist(L_HEAD, ph + vec2(0.0, 3.0)), layerDist(L_BODY, pb + vec2(0.0, 3.0)));
    float rim = smoothstep(-0.5, 0.5, dAll) * (1.0 - smoothstep(1.0, 2.2, dAll)) * step(dBelow, dAll - 1.2) * (1.0 - smoothstep(700.0, 720.0, q.y));
    float fl = step(0.80, hash12(vec2(floor(q.x / 1.6), floor(f / 1.6))));
    lin += RAINC * 0.32 * rim * fl;

    // drips let go of the wet hair tips and fall past his face
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        vec2 tip = (i == 0 ? vec2(945.0, 683.0) : i == 1 ? vec2(962.0, 689.0) : vec2(979.0, 683.0)) + headOff(f - 2.5);
        float per = 8.0 + 2.5 * fi;
        float age = mod(f + 3.1 * fi, per);
        float swell = smoothstep(0.0, per - 3.0, age) * (1.0 - step(per - 3.0, age));
        float fall = max(age - (per - 3.0), 0.0);
        vec2 dp = q - (tip + vec2(0.0, 0.4 + 1.4 * swell + 3.2 * fall * fall));
        float dr = length(dp * vec2(1.0, 0.8)) - mix(0.45, 0.9, max(swell, step(0.01, fall)));
        float dropA = 1.0 - smoothstep(-0.5 * e, 0.5 * e, dr);
        lin = mix(lin, RAINC * 1.05, 0.85 * dropA);
    }

    // water thrown by the fists, rain hopping off the puddle around his knees
    float sp = splash(q, FISTL, f - 51.8, 2.4, 3.0) + 0.8 * splash(q, FISTR, f - 61.2, 1.6, 9.0);
    lin = mix(lin, RAINC * 1.15, 0.8 * min(sp, 1.0));
    // (round beads that jump up on a small arc and fall back; never over him)
    {
        float cx = floor(q.x / 9.0);
        float tt = t * 6.0 + hash12(vec2(cx, 2.0)) * 5.0;
        float on = step(0.80, hash12(vec2(cx, floor(tt))));
        float ag = fract(tt);
        vec2 bp = vec2((cx + 0.2 + 0.6 * hash12(vec2(cx, floor(tt) + 9.0))) * 9.0, 779.0 - 14.0 * ag * (1.0 - ag));
        float bd = length(q - bp) - 0.75;
        float hopA = on * (1.0 - smoothstep(-0.5 * e, 0.5 * e, bd)) * (1.0 - smoothstep(60.0, 120.0, abs(q.x - 962.0)))
                   * step(0.5, layerDist(L_BODY, pb)) * step(0.5, min(layerDist(L_ARML, pl), layerDist(L_ARMR, pr)));
        lin = mix(lin, RAINC * 1.0, 0.7 * hopA);
    }

    // ---- near rain: fixed to the lens ----
    vec2 s = fragCoord;
    s.y = 1080.0 - s.y;
    float near = rainSheet(s, 26.0, 330.0, t * 6.5, 1.6, 11.0, 0.5) + rainSheet(s + 500.0, 41.0, 520.0, t * 5.2, 2.6, 17.0, 0.42);
    lin += RAINC * 0.16 * near;

    vec2 v = fragCoord / vec2(1920.0, 1080.0) - 0.5;
    lin *= 1.0 - 0.55 * dot(v, v);
    lin += 0.012 * (hash12(fragCoord + f * 17.0) - 0.5);
    return max(lin, 0.0);
}
