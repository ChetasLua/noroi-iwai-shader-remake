// d1 p1 (27 f)  MEGUMI calls the Divine Dogs. Rig: legs / head / body / coat tail / arms+hands (see ../RIG.md).
// f0-5.5 breath in (rises, shoulders up, eyes shut), f5.5-9 he drops his weight and locks the sign (beat 9: pool
// answers), f8-16 the call (mouth), f18 the shadow surges (gust from below), f23.5-27 the ink swallows the frame.

#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.28

const float S = 2.0;                 // traced from a 2x upscale; all rig numbers are in 1080p units
const float BASE = 1005.0;
const float ANKLE = 930.0;
const float HIPY = 545.0;
const vec2 HIP = vec2(935.0, 545.0);
const vec2 NECK = vec2(937.0, 190.0);
const vec2 FACE = vec2(937.0, 152.0);
const vec2 CROWN = vec2(945.0, 108.0);
const vec2 EYE_L = vec2(918.0, 139.5);
const vec2 EYE_R = vec2(956.5, 139.5);
const vec2 MOUTH = vec2(937.0, 175.0);
const vec2 WRIST = vec2(950.0, 300.0);
const vec2 TAILROOT = vec2(1008.0, 470.0);

// ---- the body's clocks ----
float sink(float g) {                // hips, px down
    float rise = ramp(g, 0.0, 4.5) * (1.0 - ramp(g, 5.0, 6.5));
    return -9.0 * rise + 34.0 * spring(g, 5.8, 1.5, 5.5) + 13.0 * spring(g, 17.6, 2.0, 7.0) - 8.0 * ramp(g, 21.0, 27.0);
}
float hipX(float g) { return 2.5 * sin(g * 0.21 + 0.5) + 3.5 * jiggle(g, 18.0, 1.6, 5.0) - 10.0 * ramp(g, 5.0, 9.0) + 5.0 * ramp(g, 12.0, 17.0); }
float tilt(float g) { return 0.012 * sin(g * 0.17) - 0.03 * ramp(g, 5.0, 8.5) * (1.0 - ramp(g, 12.0, 17.0)) + 0.03 * jiggle(g, 5.8, 1.4, 5.0) - 0.028 * jiggle(g, 18.0, 1.8, 5.0); }
float breath(float g) {
    return ramp(g, 0.0, 5.0) * (1.0 - ramp(g, 5.5, 7.5)) - 0.5 * ramp(g, 5.5, 8.0) * (1.0 - ramp(g, 10.0, 16.0)) + 0.3 * sin(g * 0.5);
}
float updraft(float g) { return ramp(g, 18.0, 21.0); }

vec2 bodyPose(vec2 q, float g) {
    vec2 p = q - vec2(hipX(g), sink(g));
    p = turn(p, HIP, tilt(g - 1.5), 1.0);
    float wC = 1.0 - smoothstep(330.0, 480.0, p.y);
    float b = breath(g - 1.0);
    p = stretch(p, vec2(935.0, 420.0), vec2(1.0 + 0.02 * b, 1.0 + 0.014 * b), wC);
    return p;
}

// planted boots; the legs give at the knee (foreshortened: shorter, knees out)
vec2 legsPose(vec2 q, float g) {
    float s = sink(g), h = hipX(g);
    float hipY = HIPY + s;
    vec2 p = q;
    if (q.y < hipY) p = q - vec2(h, s);
    else if (q.y < ANKLE) {
        float v = (ANKLE - q.y) / max(ANKLE - hipY, 1.0);
        float mid = 935.0 + h * v;
        float side = q.x < mid ? -1.0 : 1.0;
        float bow = 0.95 * s * sin(3.14159 * v) * smoothstep(0.0, 16.0, abs(q.x - mid));
        p.y = ANKLE - v * (ANKLE - HIPY);
        p.x = q.x - h * v - side * bow;
    }
    return p;
}

vec2 coatPose(vec2 q, float g) {     // torso + hem that follows late
    vec2 p = bodyPose(q, g);
    float wHem = smoothstep(455.0, 540.0, p.y);
    p.y -= 0.5 * (sink(g - 3.5) - sink(g)) * wHem;
    p.y += (2.5 + 4.0 * updraft(g)) * sin(g * 0.9 + q.x * 0.05) * wHem;
    p.y += 10.0 * updraft(g - 1.0) * wHem * wHem;
    return p;
}

vec2 tailPose(vec2 q, float g) {
    vec2 p = bodyPose(q, g);
    float lagT = sink(g - 3.0) - sink(g);
    float u = updraft(g);
    float ang = 0.06 * sin(g * 0.62) + 0.03 * sin(g * 1.37 + 1.0) + 0.018 * lagT - 0.30 * ramp(g, 18.0, 22.5) + 0.06 * u * sin(g * 2.1);
    p = sway(p, TAILROOT, 300.0, ang, 1.0);
    float reach = clamp((p.x - 1010.0) / 280.0, 0.0, 1.0);
    p.y += (10.0 + 9.0 * u) * reach * sin(g * 0.75 - reach * 5.0);
    p.x += 5.0 * reach * sin(g * 0.52 - reach * 4.0 + 1.0);
    return p;
}

float nod(float g) {                 // face features, px down
    return -5.0 * ramp(g, 0.5, 5.0) * (1.0 - ramp(g, 5.5, 7.5)) + 11.0 * spring(g, 6.5, 1.6, 6.0) * (1.0 - 0.75 * ramp(g, 9.5, 15.0))
         - 9.0 * ramp(g, 17.5, 21.5);
}
float mouthOpen(float g) {
    float a = ramp(g, 8.0, 9.3) * (1.0 - ramp(g, 10.2, 11.2));
    float b = ramp(g, 11.4, 12.6) * (1.0 - ramp(g, 14.5, 16.5));
    float c = 0.8 * ramp(g, 18.0, 19.2) * (1.0 - ramp(g, 22.0, 25.0));
    return max(max(a, b), c);
}

vec2 headPose(vec2 q, float g) {
    vec2 p = bodyPose(q, g);
    float n = nod(g);
    p.y -= 0.10 * (sink(g - 2.5) - sink(g)) + 0.9 * max(n, 0.0) + 0.3 * min(n, 0.0);
    p = turn(p, NECK, -0.7 * tilt(g - 1.5) + 0.02 * sin(g * 0.23 + 2.0) + 0.025 * jiggle(g, 8.0, 1.8, 6.0), 1.0);
    // hair: every spike on its own phase, late behind the head, lifted by the gust from the pool
    vec2 hr = p - CROWN;
    float hl = length(hr);
    float ha = atan(hr.y, hr.x + 1e-4);
    float wH = smoothstep(38.0, 62.0, length((p - FACE) * vec2(1.0, 0.85)));
    float u = updraft(g - 1.5);
    float lagH = (sink(g - 5.0) - sink(g)) / 17.0;
    float aw = (0.05 + 0.04 * u) * sin(g * 0.8 + ha * 2.0) + 0.03 * sin(g * 1.45 + hl * 0.05 + ha) + 0.02 - 0.24 * u * cos(ha);
    p = turn(p, CROWN, aw * smoothstep(20.0, 100.0, hl), wH);
    p.y -= 10.0 * lagH * wH * smoothstep(30.0, 110.0, hl);
    p = mix(p, CROWN + (p - CROWN) / (1.0 + 0.10 * u), wH);
    // face: nod, chin drops with the mouth
    p = slide(p, FACE, vec2(40.0, 44.0), vec2(0.6 * sin(g * 0.3), 0.55 * n));
    p = slide(p, vec2(937.0, 184.0), vec2(18.0, 9.0), vec2(0.0, 2.4 * mouthOpen(g)));
    return p;
}

float raise(float g) { return ramp(g, 1.4, 6.6) + 0.07 * bump(g, 6.0, 3.6); }      // 0 hands held low at the belt .. 1 the sign at the chest
float handW(vec2 p) {                // 1 on the hands, falling to 0 at each elbow along the forearm
    float box = boxMask(p, vec2(905.0, 186.0), vec2(1052.0, 300.0), 14.0);
    float fore = clamp((p.x - 800.0) / 115.0, 0.0, 1.0) * clamp((1097.0 - p.x) / 110.0, 0.0, 1.0);
    return max(box, fore * smoothstep(250.0, 285.0, p.y));
}
vec2 armsPose(vec2 q, float g) {
    vec2 p = bodyPose(q, g);
    float inh = ramp(g, 0.5, 3.0) * (1.0 - ramp(g, 5.5, 8.0));
    float lock = ramp(g, 3.0, 7.0) + 0.08 * bump(g, 6.6, 3.4);
    // shoulders shrug with the breath, elbows flare, then tuck as the sign locks
    p.y += 9.0 * inh - 4.0 * spring(g, 5.8, 1.6, 6.0);
    float flare = 1.6 * bump(g, 2.2, 6.0) - 0.7 * bump(g, 6.5, 5.0) + 0.25 * sin(g * 0.45 + 1.0) + 0.5 * updraft(g);
    float wOut = smoothstep(55.0, 150.0, abs(p.x - 945.0));
    p.x = 945.0 + (p.x - 945.0) / (1.0 + 0.05 * flare * wOut);
    p.y += 6.0 * flare * wOut * wOut;
    // the forearms hang and the hands sit low until the sign comes up (overshoots, settles)
    float D = 78.0 * (1.0 - raise(g));
    float w0 = handW(p - vec2(0.0, D));
    float w1 = handW(p - vec2(0.0, D * w0));
    p.y -= D * w1;
    // hands: canted and low while he breathes in, then the sign snaps square and is pushed out at the target
    vec2 hb = abs(p - vec2(965.0, 248.0)) - vec2(58.0, 62.0);
    float db = length(max(hb, 0.0));
    float wHand = 1.0 - smoothstep(0.0, 95.0, db);
    float trem = step(8.0, g) * (0.7 + 0.8 * updraft(g));
    vec2 d = vec2(0.0, 7.0 * (1.0 - lock) + 6.0 * spring(g, 6.2, 1.8, 6.0) * (1.0 - 0.5 * ramp(g, 10.0, 16.0)))
           + trem * vec2(sin(g * 5.3), cos(g * 4.1));
    float sc = 0.94 + 0.06 * lock + 0.07 * bump(g, 6.4, 4.6) + 0.05 * spring(g, 18.0, 2.2, 7.0);
    float tw = -0.17 * (1.0 - lock) + 0.02 * jiggle(g, 18.0, 2.4, 6.0);
    p = mix(p, WRIST + rot2(-tw) * (p - WRIST - d) / sc, wHand);
    // index finger comes out to point as the sign locks
    float fa = 0.30 * (1.0 - ramp(g, 4.6, 7.4));
    vec2 pf = bend(p, vec2(976.0, 243.0), vec2(1.0, 0.0), fa, 6.0);
    p = mix(p, pf, boxMask(p, vec2(968.0, 218.0), vec2(1045.0, 272.0), 2.0) * step(0.002, fa));
    return p;
}

// droplets thrown from a point on ballistic arcs
float spray(vec2 p, vec2 o, float age, float seed, vec2 dir, float speed) {
    if (age < 0.0 || age > 13.0) return 0.0;
    float cov = 0.0;
    for (int i = 0; i < 8; i++) {
        vec3 h = hash32(vec2(float(i) * 5.3 + seed, seed * 1.7));
        vec2 v = normalize(dir + 1.2 * (h.xy - 0.5)) * speed * (0.5 + h.z);
        vec2 pos = o + v * age + vec2(0.0, 1.9 * age * age);
        float r = (3.5 + 6.0 * h.x) * (1.0 - age / 13.0) * smoothstep(0.0, 1.5, age);
        vec2 dd = p - pos;
        vec2 vn = normalize(v + vec2(0.0, 3.8 * age) + 1e-3);
        float along = dot(dd, vn), across = dot(dd, vec2(-vn.y, vn.x));
        cov = max(cov, 1.0 - smoothstep(r - 1.2, r, length(vec2(along * 0.5, across))));
    }
    return cov;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float surge = ramp(f, 17.0, 18.8) * exp(-max(f - 18.8, 0.0) / 3.5);
    float glowS = ramp(f, 15.5, 21.0) * (1.0 - 0.45 * ramp(f, 21.0, 27.0));   // light from the pool, comes up over 5 frames
    float beat9 = step(9.0, f) * exp(-(f - 9.0) / 3.0);
    float pulse = exp(-f / 3.0) * 0.5 + beat9 * 0.55 + 0.9 * surge;
    float climb = ramp(f, 20.0, 27.0);
    climb *= climb;

    // camera: push in, breathing drift, follows his drop late, shakes from the surge on
    float u = pow(clamp(f / 26.0, 0.0, 1.0), 0.85);
    float vh = mix(1060.0, 900.0, u) * (1.0 - 0.035 * surge - 0.012 * beat9);
    vec2 c = vec2(960.0 + 5.0 * fbm(vec2(t * 0.9, 3.0), 2), mix(535.0, 462.0, u) + 3.0 * fbm(vec2(t * 0.8, 9.0), 2));
    c.y += 0.12 * sink(f - 2.0);
    float sh = step(8.5, f) * (5.0 * surge + 3.0 * climb + 1.6 * beat9);
    c += sh * vec2(sin(f * 2.3), 0.4 * cos(f * 3.1));
    vh = min(vh, 2.0 * min(c.y, 1080.0 - c.y) - 1.0);
    float e;
    vec2 q = camera(fragCoord, c * S, vh * S, 0.0, e) / S;
    float e1 = e / S;

    // ---- background: clouds drift, the tree and bushes shiver in the wind ----
    vec2 pb = q;
    float wT = ellipseMask(q, vec2(1530.0, 420.0), vec2(165.0, 215.0), 60.0);
    pb = sway(pb, vec2(1530.0, 640.0), 430.0, 0.045 * sin(t * 4.3 + 0.5) + 0.02 * sin(t * 9.1) + 0.06 * surge, wT);
    pb.x += (3.5 * sin(t * 6.0 + q.y * 0.045) + 2.0 * sin(t * 9.5 + q.x * 0.06)) * wT * (1.0 + surge);
    pb.y += 2.5 * sin(t * 7.3 + q.x * 0.05) * wT;
    float wBush = boxMask(q, vec2(0.0, 480.0), vec2(1920.0, 625.0), 20.0) * (1.0 - boxMask(q, vec2(480.0, 400.0), vec2(1180.0, 700.0), 30.0));
    pb.x += 3.2 * sin(t * 8.0 + q.y * 0.09 + q.x * 0.02) * wBush * (1.0 - wT);
    float wS = boxMask(q, vec2(430.0, -40.0), vec2(1760.0, 205.0), 25.0) * (1.0 - ellipseMask(q, vec2(1495.0, 65.0), vec2(78.0, 78.0), 20.0));
    pb.x -= 50.0 * t * wS;
    vec3 lin = paintLayer(L_BG, pb * S, e).rgb;
    lin *= 1.0 - 0.35 * climb;
    vec3 blue = srgbToLinear(vec3(0.36, 0.52, 1.0));
    vec3 ink = srgbToLinear(vec3(0.004, 0.004, 0.016));

    // ---- the pool: every column stretched about the ground line, so the spikes rise and fall ----
    float ax = abs(q.x - 935.0);
    float out1 = clamp((q.x - 935.0) / 260.0, -1.0, 1.0);
    float k = 1.0 + 0.34 * fbm(vec2(ax * 0.0055 - t * 1.7, t * 2.2), 3) + 0.12 * sin(t * 11.0 - ax * 0.021)
            + pulse * (0.45 + 0.35 * sin(ax * 0.013 - (f - 9.0) * 0.5)) + climb * (2.4 + 1.8 * fbm(vec2(q.x * 0.004, t * 3.0), 2))
            + 0.55 * ramp(f, 11.0, 18.0) * exp(-ax * ax / 90000.0);
    k = max(k, 0.35);
    vec2 pp = q;
    float up = max(BASE - q.y, 0.0);
    pp.y = q.y > BASE ? q.y : BASE - up / k;
    pp.x -= out1 * 70.0 * t;                                   // the whole pool spreads outward from his feet
    pp.x += up * 0.085 * sin(t * 7.0 - up * 0.013 + q.x * 0.008) * (1.0 + surge)
          + out1 * 0.00030 * up * up * (0.6 + 0.4 * sin(t * 5.0 + q.x * 0.01));   // tips lean out and whip late
    float pool = paintLayer(L_POOL, pp * S, e).a;
    float dPool = layerDist(L_POOL, pp * S) / S;
    vec2 dp = vec2(q.x, q.y + t * 620.0) / 34.0;
    vec2 cid = floor(dp);
    vec3 rnd = hash32(cid + 5.0);
    vec2 dv = (dp - cid - 0.25 - 0.5 * rnd.xy) * vec2(1.0, 0.4);
    float dropR = 0.07 + 0.10 * rnd.z;
    float drop = (1.0 - smoothstep(dropR * 0.8, dropR, length(dv))) * step(0.45, rnd.x)
               * (1.0 - smoothstep(14.0, 28.0, dPool)) * step(q.y, BASE - 40.0);
    pool = max(pool, drop);
    // drops thrown from his boots on the beats: they fly on arcs and fall back
    float thrown = max(max(spray(q, vec2(805.0, 1000.0), f - 8.6, 3.0, vec2(-0.7, -1.0), 24.0), spray(q, vec2(1060.0, 1000.0), f - 9.0, 7.0, vec2(0.7, -1.0), 26.0)),
                       max(spray(q, vec2(780.0, 990.0), f - 17.6, 13.0, vec2(-0.5, -1.0), 34.0), spray(q, vec2(1085.0, 990.0), f - 18.0, 17.0, vec2(0.5, -1.0), 36.0)));
    pool = max(pool, thrown);
    lin += blue * (0.10 + 0.5 * glowS + 0.4 * climb) * exp(-max(dPool, 0.0) / (5.0 + 12.0 * glowS)) * (1.0 - pool) * step(dPool, 59.0);
    lin = mix(lin, ink, pool);
    // rings run out over the pool from his boots when the weight lands (f8) and when it surges (f18)
    for (int i = 0; i < 2; i++) {
        float f0 = i == 0 ? 8.0 : 18.0;
        float age = f - f0;
        if (age > 0.0 && age < 12.0) {
            for (int j = 0; j < 2; j++) {
                vec2 rc = (q - vec2(j == 0 ? 800.0 : 1050.0, 1012.0)) * vec2(1.0, 3.2);
                float rad = 40.0 + age * (34.0 + 10.0 * float(i));
                float ring = exp(-abs(length(rc) - rad) / 3.5) * exp(-age / 4.0);
                lin += blue * 0.45 * ring * pool * step(BASE - 20.0, q.y);
            }
        }
    }

    // leaves torn across the yard by the wind, pulled toward him once the shadow surges
    for (int i = 0; i < 10; i++) {
        float fi = float(i);
        vec3 h = hash32(vec2(fi * 3.7, 11.0));
        float x = mod(-300.0 + h.x * 2400.0 + t * (900.0 + 500.0 * h.y), 2500.0) - 280.0;
        float y = 600.0 + 380.0 * h.z + 40.0 * sin(t * 5.0 + fi * 2.0) - 140.0 * updraft(f) * h.y;
        vec2 lp = rot2(t * (7.0 + 5.0 * h.x) + fi) * (q - vec2(x, y));
        float ld = sdEllipse(lp, vec2(10.0 + 5.0 * h.y, 3.6 + 1.2 * sin(t * 9.0 + fi)));
        lin = over(lin, celShape(ld, vec3(0.30, 0.40, 0.66), vec3(0.03, 0.04, 0.10), 1.0, e1));
    }

    // ---- Megumi, back to front ----
    float lowW = mix(0.10, 1.0, smoothstep(300.0, 900.0, q.y));
    vec2 hq = (q - vec2(960.0 + hipX(f), 262.0 + sink(f))) / vec2(120.0, 110.0);
    float handG = exp(-dot(hq, hq));
    float fig = 1.0 + (0.55 * glowS + 0.06 * beat9) * max(lowW, 0.7 * handG);
    vec2 pB = coatPose(q, f);
    float d = layerDist(L_BODY, pB * S) / S;
    lin += blue * (0.10 + 0.75 * glowS + 0.45 * climb + 0.25 * beat9) * max(lowW * lowW, 0.8 * handG * glowS) * exp(-max(d, 0.0) / (3.0 + 5.0 * glowS + 4.0 * climb)) * step(0.0, d);

    vec4 legs = paintLayer(L_LEGS, legsPose(q, f) * S, e);
    legs.rgb = legs.rgb * fig + blue * 0.10 * glowS * smoothstep(560.0, 980.0, q.y);
    // the shadow climbs his legs in tongues
    float hc = 55.0 + 70.0 * ramp(f, 8.0, 13.0) + 150.0 * ramp(f, 15.5, 21.0) + 420.0 * climb;
    float tong = 0.45 + 0.35 * pow(abs(sin(q.x * 0.075 + 0.8 * sin(t * 4.0 + q.x * 0.02))), 3.0) + 0.25 * fbm(vec2(q.x * 0.03, t * 2.5), 2);
    float yc = BASE - hc * tong;
    float inkLeg = smoothstep(yc - e1, yc + e1, q.y);
    legs.rgb = mix(legs.rgb, blue * 0.55 * glowS, (1.0 - inkLeg) * exp(-max(yc - q.y, 0.0) / 2.5));
    legs.rgb = mix(legs.rgb, ink, inkLeg);
    lin = over(lin, legs);

    vec2 pn = bodyPose(q, f);                                  // inside of the collar behind the chin
    lin = mix(lin, srgbToLinear(vec3(0.078, 0.078, 0.133)), boxMask(pn, vec2(906.0, 170.0), vec2(970.0, 204.0), 4.0));
    vec2 pH = headPose(q, f - 0.6);
    vec4 head = paintLayer(L_HEAD, pH * S, e);
    float open = 1.0 - ramp(f, 2.4, 4.0) * (1.0 - ramp(f, 6.4, 7.5));
    vec3 skin = vec3(0.941, 0.800, 0.678), lash = vec3(0.05, 0.06, 0.11);
    head.rgb = eyelid(head.rgb, pH, EYE_L, vec2(11.5, 6.0), 0.14, open, skin, lash, e1);
    head.rgb = eyelid(head.rgb, pH, EYE_R, vec2(12.0, 6.0), -0.14, open, skin, lash, e1);
    float mo = mouthOpen(f - 0.6);
    if (mo > 0.02) {
        vec2 pm = pH - vec2(937.0, 173.0);
        vec2 mr = vec2(5.6 + 1.2 * mo, 0.6 + 5.2 * mo);
        float md = max(sdEllipse(pm, mr), -(pm.y + 0.5));         // flat top on the drawn lip line, round below
        vec4 m = celShape(md, vec3(0.15, 0.05, 0.09), vec3(0.06, 0.05, 0.10), 0.7, e1);
        float tongue = 1.0 - smoothstep(-0.4, 0.4, sdEllipse(pm - vec2(0.3, mr.y * 0.78), vec2(3.4, 0.42 * mr.y)));
        m.rgb = mix(m.rgb, srgbToLinear(vec3(0.52, 0.24, 0.30)), tongue * step(md, -0.6));
        float teeth = (1.0 - smoothstep(0.9, 1.5, pm.y)) * step(md, -0.5) * smoothstep(0.35, 0.6, mo) * (1.0 - smoothstep(4.2, 5.0, abs(pm.x)));
        m.rgb = mix(m.rgb, srgbToLinear(vec3(0.78, 0.80, 0.90)), teeth);
        head.rgb = mix(head.rgb, m.rgb, m.a * smoothstep(0.02, 0.25, mo));
    }
    lin = over(lin, vec4(head.rgb * fig, head.a));

    vec2 pc = bodyPose(q, f);
    float chest = paintLayer(L_ARMS, pc * S, e).a;            // the coat where the arms were drawn, seen while the hands are low
    lin = mix(lin, srgbToLinear(vec3(0.078, 0.078, 0.133)) * fig, chest);
    vec4 body = paintLayer(L_BODY, pB * S, e);
    lin = over(lin, vec4(body.rgb * fig, body.a));
    vec4 tail = paintLayer(L_TAIL, tailPose(q, f - 1.0) * S, e);
    lin = over(lin, vec4(tail.rgb * fig, tail.a));
    vec4 arms = paintLayer(L_ARMS, armsPose(q, f) * S, e);
    lin = over(lin, vec4(arms.rgb * fig, arms.a));

    // ---- the ink swallows the frame into the cut ----
    float wipe = pow(ramp(f, 23.5, 27.0), 1.3);
    float yb = 1160.0 - 1300.0 * wipe + 90.0 * fbm(vec2(q.x * 0.005, t * 4.0), 3) - 150.0 * wipe * pow(abs(sin(q.x * 0.011 + 0.7 + t * 2.0)), 6.0);
    float cov = smoothstep(yb - 2.0, yb + 2.0, q.y);
    lin += blue * 0.5 * exp(-max(yb - q.y, 0.0) / 6.0) * (1.0 - cov) * step(0.01, wipe);
    lin = mix(lin, ink, cov);

    // flashes on the beats
    lin += blue * 0.03 * beat9 * exp(-(f - 9.0) / 1.0);
    return lin;
}
