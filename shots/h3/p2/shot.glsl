// h3 p2  The spider lilies grow out of white paper, the heart flower first, the rest outward (ref/gen/h3b.png).
// See ../RIG.md. Every plant in the table below owns the ink round it (ownerOf). A plant comes up as itself: a
// tapered stem climbs with a bud on its tip, the bud splits, and the plant's OWN drawing grows out of the head:
// petals lengthen one after another round the head, curled, and unwind past straight; the stamens spring out last
// and overshoot. Nothing is revealed by a moving window: the drawing itself is scaled and unwound about the head.
// The ink arrives red and the black bleeds along each petal from the base to the tip. Then the field lives.
#define SHOT_GRAIN 0.014
#define TWOPI 6.2831853

const vec3 PAPER = vec3(0.985, 0.975, 0.95);
const vec2 HEART = vec2(925.0, 470.0);

// loose petals found in the art (src/prep.py): centre, half length, half width; long-axis angle
const int NPET = 11;
const vec4 PET[NPET] = vec4[NPET](vec4(503.9, 36.8, 63.4, 22.9), vec4(1293.8, 46.4, 37.8, 15.9), vec4(1185.4, 102.0, 84.1, 28.7), vec4(1431.5, 103.5, 38.4, 16.0), vec4(1116.8, 151.3, 29.0, 12.0), vec4(1517.8, 212.0, 48.4, 18.8), vec4(117.7, 315.8, 32.7, 13.2), vec4(1826.0, 334.0, 38.9, 14.9), vec4(212.9, 351.4, 45.0, 16.3), vec4(1651.3, 532.6, 49.1, 15.6), vec4(1157.3, 666.5, 51.5, 18.9));
const float PETA[NPET] = float[NPET](-0.684, -0.685, 0.662, -0.562, -0.484, -0.041, -0.758, 0.785, -0.148, -1.190, -0.594);

// the plants: head centre, head radius (petals; stamens reach about 1.5 x further), and where the stem is rooted
const int NF = 23;
const vec3 FH[NF] = vec3[NF](
    vec3(925.0, 470.0, 400.0), vec3(160.0, 160.0, 290.0), vec3(820.0, 140.0, 240.0), vec3(1790.0, 150.0, 300.0),
    vec3(130.0, 860.0, 330.0), vec3(1620.0, 900.0, 380.0), vec3(400.0, 450.0, 180.0), vec3(500.0, 300.0, 140.0),
    vec3(70.0, 420.0, 110.0), vec3(175.0, 510.0, 85.0), vec3(280.0, 620.0, 110.0), vec3(490.0, 700.0, 140.0),
    vec3(1670.0, 420.0, 170.0), vec3(1450.0, 590.0, 180.0), vec3(1800.0, 520.0, 110.0), vec3(1840.0, 660.0, 160.0),
    vec3(1370.0, 720.0, 110.0), vec3(890.0, 720.0, 100.0), vec3(740.0, 770.0, 80.0), vec3(1130.0, 820.0, 190.0),
    vec3(640.0, 900.0, 210.0), vec3(1010.0, 990.0, 130.0), vec3(820.0, 825.0, 70.0));
const vec2 FR[NF] = vec2[NF](
    vec2(880.0, 1120.0), vec2(-40.0, 540.0), vec2(830.0, 395.0), vec2(1960.0, 520.0),
    vec2(60.0, 1240.0), vec2(1650.0, 1280.0), vec2(300.0, 1040.0), vec2(502.0, 455.0),
    vec2(-5.0, 620.0), vec2(180.0, 660.0), vec2(296.0, 800.0), vec2(505.0, 880.0),
    vec2(1735.0, 790.0), vec2(1462.0, 790.0), vec2(1875.0, 620.0), vec2(1885.0, 830.0),
    vec2(1382.0, 830.0), vec2(902.0, 830.0), vec2(752.0, 870.0), vec2(1125.0, 1080.0),
    vec2(620.0, 1120.0), vec2(1000.0, 1120.0), vec2(826.0, 900.0));

float wob(float f, float hz, float seed) { return 2.0 * valueNoise(vec2(f * hz, seed)) - 1.0; }

float bigOf(int i) { return clamp(FH[i].z / 400.0, 0.15, 1.0); }
// when plant i starts to open: the heart first, the rest by distance from it, over about 16 frames
float openAt(int i) {
    if (i == 0) return 2.0;
    vec3 h = FH[i];
    return 2.0 + 15.0 * pow(length((h.xy - HEART) * vec2(1.0, 1.2)) / 950.0, 0.8) + 1.4 * (hash11(float(i) * 7.3 + 1.0) - 0.5);
}
float durOf(int i) { return 5.5 + 2.5 * bigOf(i); }            // how long one head takes to open (settled by 1.3 x this)
// which plant the ink at p belongs to: the earliest plant whose petals reach it, else the nearest head (in head radii)
int ownerOf(vec2 p) {
    int best = 1, disc = -1;
    float bm = 1e9, bt = 1e9;
    for (int j = 1; j < NF; j++) {                      // plant 0, the heart flower, is its own layer and owns no field ink
        vec3 h = FH[j];
        float m = length(p - h.xy) / h.z;
        if (m < bm) { bm = m; best = j; }
        if (m < 1.3) { float tj = openAt(j); if (tj < bt) { bt = tj; disc = j; } }
    }
    return disc >= 0 ? disc : best;
}
// The gust: crosses the field left to right once the field stands (x = 0 at f 22, x = 1920 at f 31).
float gust(float f, float x) {
    float tau = f - (22.0 + 9.0 * x / 1920.0);
    return tau < 0.0 ? 0.0 : (1.0 - exp(-tau / 1.3)) * exp(-tau / 5.5);
}
// lean of plant i's stem (radians, + = to the right). Far (small) plants are quick and small, near ones slow and wide.
float lean(int i, float f) {
    vec3 h = FH[i];
    float fi = float(i);
    float big = bigOf(i);
    float per = 8.0 + 18.0 * big + 3.0 * hash11(fi * 3.7);
    float amp = mix(0.034, 0.060, big);
    float t0 = openAt(i);
    float tau = f - (22.0 + 9.0 * h.x / 1920.0);
    float ring = tau < 0.0 ? 0.0 : exp(-tau / (10.0 + 10.0 * big)) * sin(TWOPI * tau / per) * (1.0 - exp(-tau / 3.0));
    float sgn = hash11(fi * 5.1 + 2.0) < 0.5 ? -1.0 : 1.0;
    float nodk = sgn * 0.6 * jiggle(f, t0 + 0.6 * durOf(i), 24.0 / per, 5.0);       // the head nods as its weight comes on
    float breeze = 0.75 * wob(f + 40.0 * fi, 0.11, fi) + 0.35 * sin(f * TWOPI / (per * 0.6) + fi * 2.4);
    return amp * (1.7 * gust(f, h.x) - 0.9 * ring + nodk + breeze);
}
float sprg(float x, float k, float w) { return x <= 0.0 ? 0.0 : 1.0 - exp(-k * x) * cos(w * x); }
// Plant i, tau frames after it starts to open: where in its own drawing the ink at picture position p comes from.
// Petal zone (inside one head radius) is scaled by gp, which runs 0.10 (the bud) -> 1.10 -> 1, later for petals
// further round the head; the stamen zone beyond is scaled by gs, later still, overshooting 20 %. Both are wound
// round the head while small and unwind. ru = source distance from the head in head radii.
vec2 bloomSrc(vec2 p, vec3 h, int i, float tau, out float ru) {
    float fi = float(i);
    float T = durOf(i);
    vec2 d = p - h.xy;
    float r = length(d) / h.z;
    float th = atan(d.y, d.x + 1e-5);
    float dirS = hash11(fi * 2.9) < 0.5 ? -1.0 : 1.0;
    float ph = TWOPI * hash11(fi * 1.7);
    float dl = T * (0.16 * (1.0 + sin(dirS * th + ph)) + 0.05 * (1.0 + sin(3.0 * th + 2.0 * ph)));
    float done = ramp(tau, 1.05 * T, 1.3 * T);
    float sp = sprg((tau - dl) / (0.50 * T), 4.0, 5.5);
    float ss = sprg((tau - dl - 0.30 * T) / (0.34 * T), 3.0, 6.0);
    float gp = mix(0.10 + 0.90 * sp, 1.0, done);
    float gs = mix(ss, 1.0, done);
    float rs = r <= gp ? r / gp : 1.0 + (r - gp) / max(gs, 1e-3);
    float tw = dirS * (1.0 - done) * (1.5 * (1.0 - sp) * min(rs, 1.0) + 0.9 * (1.0 - ss) * clamp(rs - 1.0, 0.0, 1.5));
    ru = rs;
    return h.xy + h.z * min(rs, 8.0) * vec2(cos(th + tw), sin(th + tw));
}

// The living field: where the ink at picture position q comes from once every plant sways on its own stem.
// Also draws the stems as they climb: sStem > 0 (pixels) inside a stem line or its bud, stemK 0 = fresh red .. 1 = black.
vec2 field(vec2 q, float f, out float sStem, out float stemK) {
    vec2 sumD = vec2(0.0);
    float sumW = 0.0;
    sStem = -1e3; stemK = 0.0;
    float kcam = ramp(f, 6.0, 30.0);
    for (int i = 0; i < NF; i++) {
        vec3 h = FH[i];
        float fi = float(i);
        float big = bigOf(i);
        // depth: while the camera pulls back the near plants close in faster than the far rows, and the rows drift
        vec2 par = (h.xy - vec2(960.0, 540.0)) * 0.11 * (big - 0.5) * (1.0 - kcam) + vec2((f - 22.0) * 1.1 * (big - 0.5), 0.0);
        vec2 qq = q - par;
        vec2 C = h.xy;
        vec2 root = FR[i];
        vec2 dq = qq - C;
        float dh = length(dq) / h.z;
        vec2 ax = C - root;
        float L = length(ax);
        vec2 an = ax / L;
        float s = dot(qq - root, an);
        float dseg = length(qq - root - an * clamp(s, 0.0, L));
        if (dh > 2.9 && dseg > 80.0) continue;
        float t0 = openAt(i);
        float T = durOf(i);
        float tau = f - t0;
        float th = lean(i, f);
        // ---- the stem: a drawn line of ink, pointed, thicker toward the root, slightly bowed, a bud riding its tip
        float k0 = pow(clamp(s / L, 0.0, 1.4), 1.6);
        vec2 qs = root + rot2(-th * k0) * (qq - root);
        float s2 = dot(qs - root, an);
        float side = hash11(fi * 9.1) < 0.5 ? -1.0 : 1.0;
        float v2 = dot(qs - root, vec2(-an.y, an.x)) - side * 0.018 * L * sin(3.14159 * clamp(s2 / L, 0.0, 1.0));
        float climb = clamp((f - (t0 - 4.5)) / 4.5, 0.0, 1.0);
        climb = (1.0 - (1.0 - climb) * (1.0 - climb)) * L;
        float wS = (1.5 + 0.011 * h.z) * pow(clamp((climb - s2) / (0.45 * L), 0.0, 1.0), 0.7) * (1.0 - ramp(tau, 0.9 * T, 1.3 * T));
        float dd = (i > 0 && s2 > 0.0 && s2 < climb) ? wS - abs(v2) : -1e3;      // the heart's stem is its own art (see shot)
        float bs = ramp(f, t0 - 4.5, t0 - 1.5) * (1.0 - ramp(tau, 0.0, 0.9)) * step(0.5, fi);
        vec2 bl = vec2((s2 - climb + 0.07 * h.z) / (0.12 * h.z), v2 / (0.048 * h.z));
        bl.y *= 1.0 + 0.8 * abs(bl.x);                                    // a closed bud: pointed at both ends
        dd = max(dd, (bs - length(bl)) * 0.048 * h.z);
        if (dd > sStem) { sStem = dd; stemK = clamp((climb - s2) / L * 2.2 - 0.25 + max(tau, 0.0) * 0.25, 0.0, 1.0); }
        // ---- motion
        float wh = 1.0 - smoothstep(0.95, 1.75, dh);
        float ws = (1.0 - smoothstep(16.0, 44.0, dseg)) * 0.9;
        float w = max(wh, ws);
        if (w < 0.002) continue;
        // stem: bends from the root, more the further up
        float k = pow(clamp(s / L, 0.0, 1.4), 1.6);
        vec2 D = (rot2(th * k) * (qq - root)) - (qq - root) + par;
        // head: rides the stem tip late; the further out along a petal or stamen, the later and the wider it swings
        float late = 1.2 + 3.2 * min(dh, 1.8);
        float drag = lean(i, f - late) - th;
        float tw = 2.6 * drag * (0.4 + dh) + 0.030 * sin(f * (0.55 + 0.5 * hash11(fi * 6.3)) + fi * 2.0 + dh * 3.0);
        float sc = 1.0 + 0.028 * sin(f * (0.30 + 0.25 * hash11(fi * 8.7)) + fi * 1.7);          // each head breathes at its own rate
        vec2 Dh = (rot2(tw) * dq) * sc - dq;
        // petals flex one against the next
        float pa = atan(dq.y, dq.x + 1e-5);
        Dh += dq / max(length(dq), 1.0) * h.z * 0.022 * sin(f * 0.37 + fi * 1.3 + 3.0 * pa) * smoothstep(0.3, 1.0, dh);
        // stamens quiver: a travelling wave out along them (so the tips trail the head), stronger in the gust
        float gu = gust(f - 2.5 * dh, C.x);
        Dh += vec2(-an.y, an.x) * (4.0 + 12.0 * big) * smoothstep(0.9, 1.6, dh) * sin(f * 1.1 - dh * 5.0 + fi) * (0.6 + 1.4 * gu);
        D += Dh * wh;
        float we = w * (0.03 + ramp(f, t0 - 3.5, t0 + 1.0));              // a plant that has not come up yet moves nothing
        sumD += we * D;
        sumW += we;
    }
    float m = clamp(sumW, 0.0, 1.0);
    vec2 D = sumD / max(sumW, 1.0);
    // the small growth between the listed plants still breathes with the breeze, patch by patch
    float phz = 6.0 * valueNoise(q * 0.0035);
    D += (1.0 - m) * vec2(9.0 * sin(f * 0.5 + phz) + 20.0 * gust(f, q.x), 3.5 * cos(f * 0.4 + 1.7 * phz));
    return q - D;
}

// one loose petal of the art as a sprite: l = position in the petal's own frame (art pixels, long axis along x)
vec4 petalSprite(vec2 l, int i, float e) {
    vec4 P = PET[i];
    if (abs(l.x) > P.z || abs(l.y) > P.w) return vec4(0.0);
    vec4 c = paintLayer(L_PETALS, P.xy + rot2(PETA[i]) * l, e);
    c.a *= 1.0 - smoothstep(0.55, 0.9, sqrt(max(c.g, 0.0)));
    return c;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // camera: close on the first flower while it opens, then pulls back with the opening front; nudged by the gust
    float kc = ramp(f, 6.0, 30.0);
    float viewH = mix(600.0, 1030.0, kc) * (1.0 - 0.012 * ramp(f, 28.0, 36.0));
    vec2 center = mix(vec2(940.0, 455.0), vec2(960.0, 540.0), kc);
    center += vec2(11.0 * gust(f - 1.0, 960.0) + 3.0 * wob(f, 0.12, 3.0), 2.5 * wob(f, 0.1, 9.0)) * (viewH / 1030.0);
    float roll = 0.030 * (1.0 - kc) - 0.007 * gust(f - 1.0, 960.0);
    vec2 half_ = vec2(viewH * 8.0 / 9.0, viewH * 0.5) * (1.0 + 0.8 * abs(roll));
    center = clamp(center, half_ + 4.0, vec2(1920.0, 1080.0) - half_ - 4.0);
    float e;
    vec2 q = camera(fragCoord, center, viewH, roll, e);

    vec3 paper = srgbToLinear(PAPER) * (1.0 - 0.025 * fbm(q * 0.004, 3));
    vec3 red = srgbToLinear(vec3(0.90, 0.04, 0.05));
    vec3 blk = srgbToLinear(vec3(0.07, 0.012, 0.02));
    float sStem, stemK;
    vec2 pS = field(q, f, sStem, stemK);
    vec3 lin = mix(paper, mix(red, blk, smoothstep(0.35, 0.65, stemK)), smoothstep(-e, e, sStem));

    // ---- every plant paints its own ink: settled ones where it stands, opening ones through bloomSrc
    int own = ownerOf(pS);
    float bestL = 0.90;
    vec3 best = lin;
    for (int i = 1; i < NF; i++) {
        float tau = f - openAt(i);
        if (tau <= 0.0) continue;
        float T = durOf(i);
        vec2 p = pS;
        float ru;
        if (tau >= 1.3 * T) {
            if (i != own) continue;
            ru = length(p - FH[i].xy) / FH[i].z;
        } else {
            p = bloomSrc(pS, FH[i], i, tau, ru);
            if (ru > 7.0 || ownerOf(p) != i) continue;
        }
        vec4 a = paintLayer(L_BG, p, e);
        vec3 c = mix(paper, a.rgb, a.a);
        float lum = luminance(c);
        if (lum >= bestL) continue;
        // the ink arrives red; the black bleeds out along each petal from its base, ragged, the art's red edges stay
        vec2 dd = p - FH[i].xy;
        vec2 dn = dd / max(length(dd), 1.0);
        float ageB = tau - 0.55 * T - 2.3 * min(ru, 3.0) - 1.6 * (valueNoise(dn * 2.6 + float(i) * 3.0) - 0.5) - 0.5 * (valueNoise(p * 0.03) - 0.5);
        float dark = 1.0 - smoothstep(0.02, 0.5, lum);
        c = mix(c, red, dark * (1.0 - smoothstep(-0.10, 0.10, ageB)));
        bestL = lum;
        best = c;
    }
    lin = best;

    // ---- the heart flower is its own layer (masks/heart.png): its stem climbs as drawn with a bud on the tip, then
    // the head opens out of the umbel where the stem ends, over whatever stands behind it
    {
        const vec3 H0 = vec3(950.0, 590.0, 430.0);
        float tau = f - openAt(0);
        float T = durOf(0);
        float cl = clamp((f + 2.5) / 4.5, 0.0, 1.0);
        float yTip = mix(1100.0, 640.0, 1.0 - (1.0 - cl) * (1.0 - cl));
        float xs = 953.0 - 33.0 * (pS.y - 640.0) / 293.0;
        bool stemZ = pS.y > 650.0 && abs(pS.x - xs) < 70.0;
        vec2 p = pS;
        float ru = 0.0, show = 0.0, ageB = 1.0;
        if (stemZ) {
            show = smoothstep(-e, e, pS.y - yTip);
            ageB = (pS.y - yTip) / 150.0 - 1.0 + max(tau, 0.0);
        } else if (tau > 0.0) {
            if (tau < 1.3 * T) p = bloomSrc(pS, H0, 0, tau, ru); else ru = length(pS - H0.xy) / H0.z;
            float xp = 953.0 - 33.0 * (p.y - 640.0) / 293.0;
            show = (p.y > 650.0 && abs(p.x - xp) < 70.0 && tau < 1.3 * T) ? 0.0 : 1.0;
            vec2 dn = (p - H0.xy) / max(length(p - H0.xy), 1.0);
            ageB = tau - 0.55 * T - 2.3 * min(ru, 3.0) - 1.6 * (valueNoise(dn * 2.6) - 0.5) - 0.5 * (valueNoise(p * 0.03) - 0.5);
        }
        if (show > 0.0) {
            vec4 a = paintLayer(L_HEART, p, e);
            float dark = 1.0 - smoothstep(0.02, 0.5, luminance(a.rgb));
            a.rgb = mix(a.rgb, red, dark * (1.0 - smoothstep(-0.10, 0.10, ageB)));
            a.a *= show;
            lin = over(lin, a);
        }
        float bs = ramp(f, -2.5, 0.5) * (1.0 - ramp(tau, 0.0, 0.9));
        vec2 bl = vec2((pS.y - yTip + 30.0) / 46.0, (pS.x - (953.0 - 33.0 * (yTip - 640.0) / 293.0)) / 17.0);
        bl.y *= 1.0 + 0.8 * abs(bl.x);
        lin = mix(lin, red, smoothstep(-e, e, (bs - length(bl)) * 17.0));
    }

    // ---- thrown off the first flower once it stands open: five petals flung up and out, then falling
    float tH = f - (openAt(0) + 0.62 * durOf(0));
    for (int j = 0; j < 5; j++) {
        float fj = float(j);
        float tt = tH - 0.5 * fj;
        if (tt < 0.0) continue;
        vec3 h = hash32(vec2(fj * 4.1 + 2.0, 31.0));
        float a0 = -1.5708 + (fj - 2.0) * 0.62 + 0.3 * (h.x - 0.5);
        vec2 pos = HEART + vec2(cos(a0), sin(a0)) * (330.0 + 240.0 * h.y) * (1.0 - exp(-tt / 3.0)) + vec2(0.0, 2.0 * tt + 0.42 * tt * tt);
        float ph = TWOPI * (tt / (11.0 + 6.0 * h.z) + h.x);
        pos.x += 30.0 * sin(ph) * (1.0 - exp(-tt / 4.0));
        float tauG = f - (22.0 + 9.0 * pos.x / 1920.0);
        pos.x += tauG < 0.0 ? 0.0 : 130.0 * (1.0 - exp(-tauG / 4.0));
        float flip = cos(1.3 * ph + 5.0 * h.y);
        flip = (flip < 0.0 ? -1.0 : 1.0) * max(abs(flip), 0.14);
        float sz = (1.1 + 0.6 * h.z) * (0.35 + 0.65 * (1.0 - exp(-tt / 2.0)));
        vec2 l = rot2(-(0.9 * cos(ph) + 2.0 * a0 + 0.5 * tt)) * (q - pos) / sz;
        l.y /= flip;
        lin = over(lin, petalSprite(l, int(mod(fj * 3.0 + 2.0, float(NPET))), e / sz));
    }

    // ---- loose petals falling past the lens, in three sizes (screen space: y down, 1 = frame height). None is in
    // the air before the first flower stands open: each enters from above the frame after that, at its own time.
    vec2 sp = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
    sp.y = -sp.y;
    for (int k = 20; k >= 0; k--) {
        float fk = float(k);
        vec3 h = hash32(vec2(fk * 3.3 + 1.0, 9.0));
        vec3 g = hash32(vec2(fk * 7.9 + 4.0, 23.0));
        int id = int(mod(fk * 5.0 + 1.0, float(NPET)));
        float cls = k < 3 ? 2.0 : (k < 11 ? 1.0 : 0.0);
        float halfLen = cls > 1.5 ? 0.17 + 0.05 * h.x : (cls > 0.5 ? 0.050 + 0.018 * h.x : 0.026 + 0.010 * h.x);
        float sz = halfLen / PET[id].z;
        float per = (cls > 1.5 ? 20.0 : 11.0) + 9.0 * h.x;
        float ph = TWOPI * (f / per + h.y);
        vec2 pos;
        if (cls > 1.5) {
            float ts = k == 0 ? 9.0 : (k == 1 ? 16.5 : 24.0);
            pos = vec2(k == 0 ? -0.40 : (k == 1 ? 0.48 : -0.05), -0.80 + 0.082 * (f - ts));
            pos.x += 0.012 * (f - ts) * (k == 1 ? -1.0 : 1.0);
        } else {
            float sp0 = cls > 0.5 ? 0.050 + 0.020 * h.z : 0.034 + 0.016 * h.z;
            float ts = 7.0 + 15.0 * g.y;
            pos = vec2((g.x - 0.5) * 1.9, -0.62 + sp0 * (f - ts) + 0.010 * sin(2.0 * ph));
        }
        pos.x += (0.035 + 0.045 * g.z) * (0.6 + cls) * sin(ph);
        float xr = center.x + pos.x * viewH;
        float tauG = f - (22.0 + 9.0 * xr / 1920.0);
        pos.x += tauG < 0.0 ? 0.0 : (0.10 + 0.08 * h.z) * (1.0 - exp(-tauG / 4.0));
        pos.y -= tauG < 0.0 ? 0.0 : 0.035 * (1.0 - exp(-tauG / 2.0)) * exp(-tauG / 6.0);
        float ang = 0.95 * cos(ph) + (h.z - 0.5) * 0.14 * f + 1.4 * gust(f, xr) + 6.0 * g.x;
        float flip = cos(ph * (0.7 + 0.8 * g.y) + 6.0 * h.z + 0.16 * f);                // it turns over as it falls: the width closes and opens
        flip = (flip < 0.0 ? -1.0 : 1.0) * max(abs(flip), 0.13);
        vec2 l = rot2(-ang) * (sp - pos) / sz;
        l.y /= flip;
        float soft = cls > 1.5 ? 2.5 : 1.0;
        lin = over(lin, petalSprite(l, id, soft / (iResolution.y * sz)));
    }
    lin = mix(lin, vec3(1.0), 1.0 - ramp(f, 0.0, 1.0));
    return lin;
}
