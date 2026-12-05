// h4 p2  Two fists, the hit. (Image: clean.png = h4b with its ring and rays lifted off; they are drawn here.)
// f0-17 the last metre in slow motion: the arms start 420 px apart each and close, no ring, no cracks.
// f18 (shot f54) they meet: white burst, the ring expands, the cracks shoot out. f20-22 second cracks.
// f22-35 the picture breaks along the cracks into shards that tumble away into white.

#define SHOT_GRAIN 0.010

const vec2 PIC = vec2(1920.0, 1080.0);   // the picture; the key image is stacked: arms on top, sky plate below
const vec2 C = vec2(952.0, 537.0);       // where the knuckles meet
const vec2 RC = vec2(955.0, 547.0);      // ring centre in the key art
const float RR = 329.0;                  // ring radius in the key art
const int NRAY = 14;
const float ANG[NRAY] = float[NRAY](19.6, 38.4, 63.0, 89.6, 117.0, 141.1, 159.4, 197.0, 216.0, 243.6, 271.3, 297.4, 324.0, 343.0);

float deg(vec2 d) {
    float a = degrees(atan(d.y, d.x + 1e-5));
    return a < 0.0 ? a + 360.0 : a;
}
float hzig(float i, float j) { return 2.0 * hash11(i * 17.13 + j * 3.71 + 0.5) - 1.0; }
// a crack zig-zags: piecewise straight in the radius (segments 48 px and 17 px), smooth across the angle
float zig(float r, float a) {
    float u = r / 48.0, i = floor(u), fr = fract(u);
    float v = a / 20.0, j = floor(v), fa = smoothstep(0.0, 1.0, fract(v));
    float z = mix(mix(hzig(i, j), hzig(i + 1.0, j), fr), mix(hzig(i, j + 1.0), hzig(i + 1.0, j + 1.0), fr), fa);
    float u2 = r / 17.0, i2 = floor(u2), f2 = fract(u2);
    float z2 = mix(mix(hzig(i2 + 50.0, j), hzig(i2 + 51.0, j), f2), mix(hzig(i2 + 50.0, j + 1.0), hzig(i2 + 51.0, j + 1.0), f2), fa);
    return 4.0 * z + 1.3 * z2;
}
float warpDeg(vec2 p) {
    float r = length(p - C);
    float a = deg(p - C);
    a += zig(r, a) * smoothstep(20.0, 140.0, r);
    return a < 0.0 ? a + 360.0 : (a >= 360.0 ? a - 360.0 : a);
}
int sectorOf(vec2 p) {
    float a = warpDeg(p);
    int s = 0;
    for (int k = 0; k < NRAY; k++) s += a >= ANG[k] ? 1 : 0;
    return s == NRAY ? 0 : s;
}
float sectorMid(int s) {
    return s == 0 ? 1.3 : 0.5 * (ANG[s - 1] + ANG[s]);
}
float outerR0(int s) { return 500.0 + 190.0 * hash11(float(s) * 3.7 + 1.0); }
float outerR(int s, vec2 p) {             // the second crack in sector s: a jagged arc
    float a = deg(p - C) / 6.0; float i = floor(a);
    return outerR0(s) + 26.0 * mix(hzig(i + 90.0, 1.0), hzig(i + 91.0, 1.0), fract(a));
}
int shardOf(vec2 p) {
    int s = sectorOf(p);
    int b = length(p - RC) < RR ? 0 : (length(p - C) < outerR(s, p) ? 1 : 2);
    return b * NRAY + s;
}

// the cracks: jagged, unequal, tapering, growing out over 3-4 frames, with side branches. Returns ink coverage.
float cracks(vec2 p, float since, float e) {
    float r = length(p - C);
    float wa = warpDeg(p);
    float cov = 0.0;
    for (int k = 0; k < NRAY; k++) {
        float hk = hash11(float(k) + 9.0);
        float full = 700.0 + 700.0 * hk;
        float lim = full * (1.0 - exp(-since / (0.9 + 0.8 * hash11(float(k) + 2.0))));
        float dA = wa - ANG[k]; dA -= 360.0 * floor(dA / 360.0 + 0.5);
        float d = abs(dA) * r * 0.017453;
        float taper = clamp(1.0 - r / max(lim, 1.0), 0.0, 1.0);
        float w = (0.8 + 3.4 * taper * (0.6 + 0.4 * hk)) * (1.0 + 0.6 * exp(-since / 2.0));
        cov = max(cov, (1.0 - smoothstep(w - e, w + e, d)) * step(r, lim));
        for (int b = 0; b < 2; b++) {
            float hb = hash11(float(k) * 7.0 + float(b) * 3.0 + 1.0);
            float r0 = (0.22 + 0.45 * hb) * full;
            float g = clamp((lim - r0) / (90.0 + 120.0 * hb), 0.0, 1.0);
            if (g <= 0.0) continue;
            float a0 = ANG[k] - zig(r0, ANG[k]);
            vec2 P0 = C + r0 * vec2(cos(radians(a0)), sin(radians(a0)));
            float ab = radians(ANG[k] + (b == 0 ? 1.0 : -1.0) * (18.0 + 16.0 * hb));
            vec2 P1 = P0 + g * (90.0 + 120.0 * hb) * vec2(cos(ab), sin(ab));
            vec2 pa = p - P0, ba = P1 - P0;
            float hh = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-3), 0.0, 1.0);
            float db = length(pa - ba * hh);
            float wb = 0.7 + 1.8 * (1.0 - hh);
            cov = max(cov, 1.0 - smoothstep(wb - e, wb + e, db));
        }
    }
    return cov;
}

// the whole picture at reference position p (before it breaks)
vec3 scene(vec2 p, float e, float t, float f) {
    float hit = step(18.0, f);
    float since = max(f - 18.0, 0.0);

    // ---- the two arms, each on its own path (see ../RIG.md) ----
    float x = clamp(f / 18.0, 0.0, 1.0), inv = 1.0 - x;
    // the last metre: slow, then the final two frames snap shut (60 px a frame at contact)
    float off = 420.0 * (1.0 - 0.30 * x - 0.70 * pow(x, 4.0));
    // after contact: both bounce off 5 px, then lean in; the line where they meet see-saws as each one pushes
    // the hit throws both arms back ~30 px in 1-2 frames, a decaying shudder, then they grind back in
    float rec = hit * (32.0 * (1.0 - exp(-max(since - 0.7, 0.0) / 0.45)) * exp(-since / 3.2) + 5.0 * sin(max(since - 0.7, 0.0) * 5.2) * exp(-since / 1.6) - 3.0 * (1.0 - exp(-since / 4.0)));
    float blow = hit * (1.0 - exp(-since / 0.7)) * exp(-since / 5.5);           // the shock blows the cloth outward
    // drive: the elbow and sleeve lead in early, the forearm extends to full length only at contact
    float kDrive = 0.60;
    float saw = hit * 11.0 * sin(since * 0.85) * exp(-since / 6.0);
    float smear = smoothstep(0.80, 1.0, x) * (1.0 - hit);                      // the last two frames smear
    float sqz = 1.0 - hit * 0.20 * exp(-since / 1.1) * cos(since * 1.9);          // knuckles squash, spring back
    float wImp = exp(-dot((p - C) / vec2(170.0, 240.0), (p - C) / vec2(170.0, 240.0)));
    float dC = abs(p.x - C.x);
    float rip = hit * 6.0 * exp(-since / 3.2) * sin(0.034 * dC - since * 2.1) * smoothstep(40.0, 190.0, dC)
              * (1.0 - smoothstep(60.0 + 210.0 * since, 160.0 + 210.0 * since, dC));   // the shock runs up each arm

    // Yuji (left): straight and rising from below, the whole arm shaking with the effort, wrist locked early
    vec2 pl = C + (p - C) / 1.06;                                       // his hand drawn a touch larger: matched to Sukuna's
    float uL = pl.x + off;
    pl.x += off * mix(kDrive, 1.0, smoothstep(250.0, 830.0, uL)) + rec - saw;
    pl.y -= 30.0 * pow(inv, 1.6) - 10.0 * sin(3.14159 * x) * inv;
    pl -= (1.0 - hit) * (0.6 + 1.4 * x) * vec2(sin(f * 5.1), cos(f * 6.3) + 0.5 * sin(f * 8.7));
    pl -= hit * 5.0 * exp(-since / 3.5) * vec2(sin(f * 6.1), cos(f * 7.3));
    pl = stretch(pl, vec2(940.0, 565.0), vec2(1.0 + 0.22 * smear, 1.0 - 0.06 * smear), 1.0);   // smear stretches back from the knuckles
    // the wrist rolls the fist over into the hit: knuckles turn down then square up in the last frames
    float rollL = 0.22 * (1.0 - smoothstep(0.55, 0.97, x)) * (1.0 - hit);
    pl = bend(pl, vec2(640.0, 568.0), vec2(1.0, 0.0), rollL, 60.0);
    pl = stretch(pl, vec2(850.0, 600.0), vec2(1.0, 1.0 - 0.10 * rollL / 0.22), ellipseMask(pl, vec2(860.0, 580.0), vec2(150.0, 130.0), 60.0));
    pl = turn(pl, vec2(945.0, 560.0), -0.105 * pow(inv, 1.3) + 0.012 * sin(f * 0.5), 1.0);
    pl = bend(pl, vec2(600.0, 566.0), vec2(1.0, 0.0), 0.085 * inv * inv - hit * 0.035 * exp(-since / 2.5) * sin(since * 1.7), 70.0);
    float clL = 0.03 * sin(f * 0.9) * inv + 0.06 * ramp(f, 12.0, 17.0) + 0.01 * sin(f * 9.0) * ramp(f, 12.0, 17.0) * (1.0 - hit);            // the fist tightens before it lands
    pl = stretch(pl, vec2(850.0, 580.0), vec2(1.0 - 0.5 * clL, 1.0 - clL), ellipseMask(pl, vec2(850.0, 580.0), vec2(190.0, 170.0), 80.0));
    pl = stretch(pl, C, vec2(sqz, 1.0 / sqz), wImp);
    pl.y += rip;
    // his sleeve: stiff jacket cloth, the cuff end flaps behind and whips forward when the fist stops dead
    float wCuff = 1.0 - smoothstep(330.0, 560.0, pl.x);
    pl.y += wCuff * (2.5 * sin(pl.x * 0.021 + f * 0.95) * (1.0 - 0.6 * hit) + 7.0 * jiggle(f, 18.6, 2.2, 5.0) * sin(pl.x * 0.012));
    pl.x += wCuff * (9.0 * jiggle(f, 18.3, 1.6, 4.5) + 34.0 * blow);
    pl.y += wCuff * 14.0 * blow * sin(pl.x * 0.02 + f * 1.3);

    // Sukuna (right): loose, dropping in from above, wrist cocked until the last instant, sleeve streaming
    vec2 pr = C + (p - C) / 0.86;                                       // his hand drawn ~1.4x Yuji's: brought to scale
    float uR = pr.x - off;
    pr.x -= off * mix(kDrive, 1.0, 1.0 - smoothstep(1080.0, 1600.0, uR)) + 0.9 * rec + saw;
    pr.y += 42.0 * pow(inv, 1.3) + 12.0 * sin(3.14159 * x) * inv;
    pr -= hit * 4.0 * exp(-since / 3.0) * vec2(cos(f * 5.7), sin(f * 6.9));
    pr = stretch(pr, vec2(962.0, 560.0), vec2(1.0 + 0.22 * smear, 1.0 - 0.06 * smear), 1.0);
    float rollR = 0.18 * (1.0 - smoothstep(0.6, 0.97, x)) * (1.0 - hit);
    pr = stretch(pr, vec2(1065.0, 590.0), vec2(1.0, 1.0 - 0.10 * rollR / 0.18), ellipseMask(pr, vec2(1060.0, 570.0), vec2(170.0, 150.0), 60.0));
    pr = turn(pr, vec2(957.0, 556.0), -0.14 * pow(inv, 1.2) + 0.02 * sin(f * 0.31 + 2.0) * inv, 1.0);
    pr = bend(pr, vec2(1335.0, 560.0), vec2(-1.0, 0.0), 0.20 * (1.0 - pow(x, 3.0)) * step(f, 18.0) + hit * 0.05 * exp(-since / 3.5) * sin(since * 1.1), 80.0);
    float clR = 0.05 * ramp(f, 13.0, 17.5);
    pr = stretch(pr, vec2(1065.0, 570.0), vec2(1.0 - 0.5 * clR, 1.0 - clR), ellipseMask(pr, vec2(1065.0, 570.0), vec2(200.0, 180.0), 80.0));
    pr = stretch(pr, C, vec2(sqz, 1.0 / sqz), wImp);
    pr.y -= 0.8 * rip;
    // his sleeve: light cloth. It trails behind and above while he travels, keeps going when the fist stops, settles
    float wSl = smoothstep(1500.0, 1640.0, pr.x);
    float far = clamp((pr.x - 1540.0) / 380.0, 0.0, 1.0);
    float swing = -0.09 * inv + 0.085 * jiggle(f, 18.4, 1.25, 3.2);
    pr = sway(pr, vec2(1560.0, 520.0), 650.0, swing - 0.16 * blow, wSl);
    pr -= wSl * far * blow * vec2(60.0, -30.0);
    pr += wSl * far * (5.0 + 5.0 * inv + 6.0 * hit * exp(-since / 4.0)) * vec2(fbm(pr * 0.006 + vec2(f * 0.22, 2.0), 2), fbm(pr * 0.006 + vec2(9.0, f * 0.22), 2));
    // the picture ends at its edge: continue the edge colours outward
    pl = clamp(pl, vec2(0.5), PIC - vec2(0.5));
    pr = clamp(pr, vec2(0.5), PIC - vec2(0.5));

    // sky plate: clouds drift, and the shock ring bends the sky as it passes
    float radN = RR * (1.0 - exp(-(since + 1.0) / 1.6)) + 2.5 * max(since - 4.0, 0.0);
    vec2 rdir = (p - RC) / max(length(p - RC), 1.0);
    vec2 pb = C + (p - C) / 1.05 + vec2(22.0 - 1.5 * f, 0.0);
    pb -= hit * rdir * (22.0 * exp(-abs(length(p - RC) - radN) / 34.0) * exp(-since / 5.0) + 60.0 * (1.0 - exp(-since / 2.5)) * smoothstep(100.0, 600.0, length(p - RC)));
    vec3 lin = paintLayer(L_BG, clamp(pb, vec2(0.5, 5.0), PIC - vec2(0.5, 5.0)) + vec2(0.0, 1080.0), e).rgb;

    // slow-motion streaks trailing each arm (only before the hit)
    float side = p.x < C.x ? -1.0 : 1.0;
    float row = floor(p.y / 7.0);
    float rr = hash11(row * 1.37 + 3.0);
    float sx = fract((p.x * side) / 900.0 - f * 0.012 - rr * 5.0);
    float streak = step(0.80, rr) * smoothstep(0.0, 0.5, sx) * (1.0 - smoothstep(0.5, 1.0, sx)) * (1.0 - abs(fract(p.y / 7.0) - 0.5) * 2.0);
    float band = 1.0 - smoothstep(170.0, 330.0, abs(p.y - 570.0));
    lin = mix(lin, vec3(1.0), 0.20 * streak * band * (1.0 - hit) * smoothstep(60.0, 300.0, abs(p.x - C.x)));


    vec4 la = paintLayer(L_LARM, pl, e);
    vec4 ra = paintLayer(L_RARM, pr, e);
    // smear frames: two fading drybrush copies trail each arm in the last frames before contact
    if (smear > 0.01) {
        float vel = 420.0 * (0.30 + 2.80 * pow(x, 3.0)) / 18.0;
        for (int k = 1; k <= 2; k++) {
            float g = float(k) * 0.9 * vel;
            float brush = step(0.35, hash11(floor(p.y / 5.0) * 3.1 + float(k)));
            vec4 gl = paintLayer(L_LARM, pl + vec2(g, 0.0), e); gl.a *= smear * brush * (0.55 / float(k));
            vec4 gr = paintLayer(L_RARM, pr - vec2(g, 0.0), e); gr.a *= smear * brush * (0.55 / float(k));
            lin = over(lin, gl); lin = over(lin, gr);
        }
    }
    // ink outline redrawn from each silhouette (the fists share one drawn line where they touch)
    vec3 ink = srgbToLinear(vec3(0.09, 0.06, 0.09));
    float ol = smoothstep(-5.8, -4.6, layerDist(L_LARM, pl)) * smoothstep(3.0, 9.0, pl.x) * smoothstep(3.0, 9.0, PIC.y - pl.y);
    float orr = smoothstep(-4.1, -3.1, layerDist(L_RARM, pr)) * smoothstep(3.0, 9.0, PIC.x - pr.x) * smoothstep(3.0, 9.0, PIC.y - pr.y);
    la.rgb = mix(la.rgb, ink, ol);
    ra.rgb = mix(ra.rgb, ink, orr);
    lin = over(lin, la);
    lin = over(lin, ra);

    // ---- the hit ----
    vec3 white = vec3(1.0);
    vec3 halo = srgbToLinear(vec3(0.93, 0.86, 1.0));
    // ring: bursts out to its drawn radius, then keeps creeping
    float rad = RR * (1.0 - exp(-(since + 1.0) / 1.6)) + 2.5 * max(since - 4.0, 0.0);
    float dr = abs(length(p - RC) - rad);
    float rga = deg(p - RC) / 11.0; float ri = floor(rga);
    float rn = mix(hash11(ri + 40.0), hash11(ri + 41.0), smoothstep(0.0, 1.0, fract(rga)));
    float ringW = (7.5 + 10.0 * exp(-since / 1.5)) * (0.12 + 1.7 * rn * rn);
    float ring = hit * (1.0 - smoothstep(ringW - 1.5, ringW + 1.5, dr)) * smoothstep(0.14 * since - 0.05, 0.14 * since + 0.05, rn);
    lin += hit * halo * 0.35 * exp(-dr / 14.0);
    lin = mix(lin, white, ring);
    // cracks: shoot out from the knuckles
    float ck = hit * cracks(p, since + 0.6, max(e, 0.8));
    lin = mix(lin, halo, 0.5 * hit * cracks(p, since + 0.6, 6.0));
    lin = mix(lin, white, ck);
    // second cracks across each wedge, just before it goes
    int s = sectorOf(p);
    float d2 = abs(length(p - C) - outerR(s, p));
    float grow2 = ramp(f, 19.5 + 2.0 * hash11(float(s) + 4.0), 22.0);
    float a0 = s == 0 ? ANG[NRAY - 1] - 360.0 : ANG[s - 1];
    float a1 = ANG[s];
    float aa = warpDeg(p); if (s == 0 && aa > 180.0) aa -= 360.0;
    float frac = (aa - a0) / max(a1 - a0, 1e-3);
    lin = mix(lin, white, step(0.001, grow2) * step(frac, grow2) * (1.0 - smoothstep(1.2, 2.6, d2)) * step(RR, length(p - RC)));
    // the burst itself
    float dl = length(p - C);
    float core = hit * smoothstep(0.0, 1.1, since) * exp(-since / 1.7) * exp(-dl * dl / (2.0 * 150.0 * 150.0));
    vec2 st = (p - C);
    float star = hit * exp(-since / 2.5) * (exp(-abs(st.y) / 5.0) * exp(-abs(st.x) / 420.0) + exp(-abs(st.x) / 5.0) * exp(-abs(st.y) / 260.0));
    lin += white * (1.4 * core + 0.9 * star * smoothstep(0.0, 0.8, since) + 0.20 * hit * smoothstep(0.0, 0.8, since) * exp(-since / 1.4));
    return lin;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- camera: slow push while they close, punch out on the hit, locked off for the break ----
    float since = max(f - 18.0, 0.0);
    float xa = clamp(f / 18.0, 0.0, 1.0);
    float vh = f < 18.0 ? mix(980.0, 880.0, xa * xa * (3.0 - 2.0 * xa) * 0.7 + 0.3 * xa) : mix(880.0, 1080.0, ramp(f, 18.0, 21.5));
    vec2 c = vec2(956.0, 540.0) + (1.0 - step(18.0, f)) * vec2(5.0 * sin(f * 0.21), 14.0 * (1.0 - xa) * (1.0 - xa) - 3.0 * sin(f * 0.33))
           + step(18.0, f) * (16.0 * exp(-since / 2.0) * vec2(sin(f * 2.4), cos(f * 3.3)) + 28.0 * exp(-since / 0.7) * vec2(cos(since * 9.0), sin(since * 11.0)));
    c = clamp(c, vec2(vh * 8.0 / 9.0, vh * 0.5), vec2(1920.0 - vh * 8.0 / 9.0, 1080.0 - vh * 0.5));
    float roll = 0.014 * (1.0 - xa) * (1.0 - step(18.0, f)) + step(18.0, f) * 0.012 * exp(-since / 1.5) * sin(since * 2.2);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    if (f < 22.0) return scene(q, e, t, f);

    // ---- the break: every wedge between the cracks is a shard with its own fall ----
    int sel = -1; vec2 pSel = q; float tauSel = 1e4; float scSel = 0.0;
    for (int i = 0; i < 3 * NRAY; i++) {
        int s = i - (i / NRAY) * NRAY;
        int b = i / NRAY;
        float fi = float(i);
        vec3 h = hash32(vec2(fi * 1.31 + 2.0, fi * 0.77 + 5.0));
        float h4 = hash11(fi * 2.9 + 11.0);
        float ti = 22.0 + 1.6 * float(b) + 1.8 * h.x;          // the centre blows out first, the edges peel later
        float tau = max(f - ti, 0.0);
        float am = radians(sectorMid(s));
        vec2 dir = vec2(cos(am), sin(am));
        float rc = b == 0 ? 200.0 : (b == 1 ? 0.5 * (RR + outerR0(s)) : outerR0(s) + 170.0);
        vec2 cen = C + rc * dir;
        float nearK = b == 2 ? 1.7 : (b == 1 ? 1.0 : 0.6);
        vec2 T = dir * (14.0 + 26.0 * h.y) * nearK * tau + vec2(0.0, 5.5 * (0.5 + h.z) * nearK * tau * tau);
        float sc = b == 2 ? 1.0 + (0.03 + 0.03 * h4) * tau : 1.0 / (1.0 + 0.085 * (0.6 + h4) * tau + 0.006 * tau * tau);
        float th = (h.z < 0.5 ? -1.0 : 1.0) * (0.05 + 0.10 * abs(h.z - 0.5)) * (0.6 + 0.6 * nearK) * tau;
        vec2 p = cen + rot2(-th) * ((q - cen - T) / sc);
        if (p.x < 0.0 || p.y < 0.0 || p.x > PIC.x || p.y > PIC.y) continue;
        if (shardOf(p) != i) continue;
        if (sc > scSel) { sel = i; pSel = p; tauSel = tau; scSel = sc; }
    }
    vec3 lin = vec3(1.0);
    if (sel >= 0) {
        lin = scene(pSel, e / scSel, t, f);
        float tilt = 0.5 + 0.5 * sin(float(sel) * 2.4 + tauSel * 0.9);
        lin = mix(lin, vec3(1.0), 0.22 * tilt * smoothstep(0.0, 2.0, tauSel));     // glassy sheen as it turns
        lin = mix(lin, vec3(1.0), ramp(tauSel, 5.0, 10.0));                         // and it goes into the white
    }
    lin = mix(lin, vec3(1.0), ramp(f, 30.0, 32.6));             // full white held for the last 3+ frames
    return lin;
}
