// b3 p2 (9 f)  Megumi and Nobara stare. He deflates: a sigh, shoulders drop, a slow half-lidded blink, a side-eye at
// her. She flinches: pupils shrink first, then the body leans away, the head snaps after it, the bob swings late, her
// mouth goes wavy, a brow jumps. Gloom lines fall at their own speeds. Rig and timeline: ../RIG.md
#define SHOT_GRAIN 0.012

const vec3 INK = vec3(0.13, 0.10, 0.085);
const vec3 SKIN_M = vec3(0.980, 0.839, 0.729);
const vec3 SKIN_N = vec3(0.980, 0.835, 0.753);
const vec2 M_NECK = vec2(505.0, 735.0);
const vec2 M_WAIST = vec2(500.0, 1320.0);
const vec2 N_NECK = vec2(1442.0, 772.0);
const vec2 N_WAIST = vec2(1445.0, 1320.0);

float sdCaps(vec2 p, vec2 a, vec2 b, float r) {
    vec2 pa = p - a, ba = b - a;
    return length(pa - ba * clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0)) - r;
}
float sdDrop(vec2 v, float r, float len) {
    float h = len * r;
    if (v.y > 0.0) return length(v) - r;
    float tt = clamp(-v.y / h, 0.0, 1.0);
    return max(abs(v.x) - r * (1.0 - tt), -v.y - h) * 0.93;
}
// a chibi dot eye with a lid that can come down over it (lid 0 open .. 1 shut = a flat line)
vec3 dotEye(vec3 col, vec2 p, vec2 c, float r, float lid, float e) {
    float y0 = c.y - r + 2.0 * r * lid;
    float d = max(length(p - c) - r, y0 - p.y);
    col = mix(col, srgbToLinear(INK), fillAA(d, e));
    float ln = sdCaps(p, vec2(c.x - r - 3.0, y0), vec2(c.x + r + 3.0, y0), 1.9);
    return mix(col, srgbToLinear(INK), fillAA(ln, e) * smoothstep(0.08, 0.3, lid));
}

// ---------------------------------------------------------------- Megumi: lets the air out, slow, heavy
float mSigh(float f) { return 1.0 - exp(-max(f + 0.3, 0.0) / 2.3); }                  // already going when we cut in
vec2 mBody(vec2 q, float f) {
    float s = mSigh(f);
    vec2 p = q - vec2(0.0, 19.0 * s - 5.0 * bump(f, -1.5, 4.0));                     // shoulders drop a long way
    p = turn(p, M_WAIST, -0.012 * s, 1.0);
    return stretch(p, vec2(500.0, 1090.0), vec2(1.0 + 0.04 * bump(f, -1.5, 6.0) - 0.022 * s, 1.0), 1.0);   // chest out, then empty
}
vec2 mHead(vec2 q, float f) {
    vec2 p = mBody(q, f - 1.2);
    p.y -= 8.0 * mSigh(f - 1.2) + 2.5 * jiggle(f, 4.5, 3.0, 6.0);                     // sinks into the collar
    return turn(p, M_NECK, 0.022 * mSigh(f - 1.0) + 0.012 * ramp(f, 5.0, 7.5), 1.0);
}

// ---------------------------------------------------------------- Nobara: flinches away, fast, all nerves
float nLean(float f) { return snap(f, 2.0, 4.0); }                                   // two frames behind him
vec2 nBody(vec2 q, float f) {
    float l = nLean(f) - 0.25 * bump(f, 0.0, 1.8);                                    // dips toward it first
    vec2 p = q - vec2(20.0 * l, -9.0 * l + 9.0 * mSigh(f - 2.0));                    // away from him; her shoulders sink too, later
    p = turn(p, N_WAIST, 0.032 * l, 1.0);
    return stretch(p, vec2(1445.0, 1090.0), vec2(1.0 - 0.012 * l, 1.0 + 0.03 * l), 1.0);   // shoulders hunch
}
vec2 nHead(vec2 q, float f) {
    vec2 p = nBody(q, f - 0.9);
    float l = nLean(f - 0.9) - 0.25 * bump(f, 0.0, 1.8);
    p -= vec2(6.0 * l, -3.0 * l) + vec2(1.1 * sin(f * 5.0), 0.0) * ramp(f, 3.0, 5.0);
    return turn(p, N_NECK, 0.065 * l, 1.0);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float x = f / 9.0;
    vec3 ink = srgbToLinear(INK);
    float e;
    vec2 c = mix(vec2(960.0, 548.0), vec2(963.0, 558.0), x) + vec2(1.5 * sin(f * 0.9), 1.2 * cos(f * 0.7));
    vec2 q = camera(fragCoord, c, mix(1040.0, 992.0, x * (2.0 - x)), 0.0, e);

    // ---- gloom lines fall down the yellow, every one at its own speed; more grow in behind them ----
    float band = floor((q.x + 15.0) / 62.0);
    float hb = hash11(band + 2.0);
    float drift = (5.0 + 9.0 * hb) * f + 14.0 * hb + 3.0 * sin(f * 1.3 + band);
    vec3 lin = paintLayer(L_BG, vec2(q.x, max(q.y - drift, 0.5)), e).rgb;
    vec3 lineC = srgbToLinear(vec3(0.53, 0.54, 0.66));
    float cx = floor(q.x / 47.0);
    float h = hash11(cx + 5.0);
    float lx = (cx + 0.25 + 0.5 * hash11(cx + 9.0)) * 47.0;
    float len = (40.0 + 230.0 * h) * smoothstep(0.0, 1.0, x * 1.5 - 0.5 * hash11(cx + 2.0)) + (6.0 + 6.0 * h) * f;
    float ln = fillAA(abs(q.x - lx) - 2.2, e) * step(q.y, len) * step(len - (120.0 + 200.0 * h), q.y) * step(0.45, h);
    lin = mix(lin, lineC, 0.9 * ln);
    lin *= mix(vec3(1.0), vec3(0.74, 0.76, 0.93), (0.25 + 0.5 * x) * (1.0 - smoothstep(0.0, 620.0, q.y)));
    float brow = 0.20 + 0.45 * x;

    // =============================== Megumi ===============================
    {
        vec2 pbm = mBody(q, f);
        vec4 bd = paintLayer(L_MBODY, pbm, e);
        bd.a *= 1.0 - fillAA(layerDist(L_MHEAD, pbm) - 1.0, 2.0) * (1.0 - step(0.2, bd.r - bd.b) * step(0.5, bd.r));   // under the head only neck skin is real
        lin = over(lin, bd);
        vec2 ph = mHead(q, f);
        // spikes sag after the head, each a little differently, and bounce when it stops
        vec2 hr = ph - vec2(490.0, 470.0);
        float th = atan(hr.y, hr.x + 1e-4);
        float wH = smoothstep(170.0, 290.0, length(hr)) * (1.0 - smoothstep(500.0, 570.0, ph.y));
        float sag = 0.06 * (mSigh(f - 3.0)) * sign(hr.x) + 0.035 * jiggle(f, 3.5, 2.6, 5.0) * (1.0 + 0.5 * sin(th * 5.0));
        float pick = 0.5 + 0.5 * sin(th * 3.0 + 1.0);
        sag += 0.045 * pick * pick * pick * sin(f * 3.3 + th * 2.0) * smoothstep(0.5, 2.0, f);          // a few spikes shiver
        ph = sway(ph, vec2(490.0, 480.0), 380.0, sag, wH);
        vec4 hd = paintLayer(L_MHEAD, ph, e);
        vec3 col = hd.rgb;
        vec3 skin = srgbToLinear(SKIN_M);
        // face, redrawn so it can act: lids come down slow and stay half shut, the eyes slide to her
        float cover = max(max(fillAA(length(ph - vec2(420.0, 539.0)) - 15.0, 1.5), fillAA(length(ph - vec2(592.0, 538.0)) - 15.0, 1.5)),
                          max(fillAA(sdCaps(ph, vec2(468.0, 660.0), vec2(548.0, 661.0), 8.0), 1.5), fillAA(sdCaps(ph, vec2(345.0, 512.0), vec2(345.0, 542.0), 15.0), 1.5)));
        col = mix(col, skin, cover);
        float lid = 0.95 * smoothstep(0.9, 2.3, f) * (1.0 - 0.55 * smoothstep(4.2, 5.6, f));
        vec2 look = vec2(7.0, 1.0) * ramp(f, 4.6, 6.4);
        col = dotEye(col, ph, vec2(420.0, 539.0) + look, 9.5, lid, e);
        col = dotEye(col, ph, vec2(592.0, 538.0) + look * 0.8, 9.5, lid, e);
        // mouth: the far corner pulls down
        float pull = ramp(f, 3.0, 6.0);
        float dm = min(sdCaps(ph, vec2(469.0, 660.0), vec2(520.0, 660.0 + 1.0 * pull), 1.9), sdCaps(ph, vec2(520.0, 660.0 + 1.0 * pull), vec2(548.0 - 4.0 * pull, 661.0 + 6.0 * pull), 1.9));
        col = mix(col, ink, fillAA(dm, e));
        // sweat: hangs, then lets go and runs, stretching
        float runM = 4.0 + 52.0 * x * x;
        float ddm = sdDrop(ph - vec2(345.0, 541.0 + runM), 9.0 - 1.5 * x, 3.2 + 1.6 * x);
        col = mix(col, ink, fillAA(ddm - 2.6, e) * hd.a);
        col = mix(col, vec3(0.93, 0.95, 0.93), fillAA(ddm, e));
        col *= mix(vec3(1.0), vec3(0.70, 0.72, 0.92), brow * (1.0 - smoothstep(380.0, 600.0, ph.y)));
        lin = over(lin, vec4(col, hd.a));
    }

    // =============================== Nobara ===============================
    {
        vec2 pbn = nBody(q, f);
        vec4 bd = paintLayer(L_NBODY, pbn, e);
        bd.a *= 1.0 - fillAA(layerDist(L_NHEAD, pbn) - 1.0, 2.0) * (1.0 - step(0.2, bd.r - bd.b) * step(0.5, bd.r));
        lin = over(lin, bd);
        vec2 ph = nHead(q, f);
        // the bob: curtains swing against the snap, then follow and settle; the fringe barely moves
        float side = smoothstep(120.0, 180.0, abs(ph.x - 1440.0));
        float ears = max(ellipseMask(ph, vec2(1222.0, 606.0), vec2(46.0, 66.0), 16.0), ellipseMask(ph, vec2(1650.0, 606.0), vec2(52.0, 70.0), 16.0));
        float wH = smoothstep(520.0, 720.0, ph.y) * side * (1.0 - ears);
        float lag = nLean(f - 3.2) - nLean(f - 0.9);
        float sw = 0.11 * lag + 0.035 * jiggle(f, 4.0, 2.8, 4.5);
        ph = sway(ph, vec2(1440.0, 330.0), 450.0, sw * (ph.x < 1440.0 ? 1.0 : 0.75), wH);
        vec4 hd = paintLayer(L_NHEAD, ph, e);
        vec3 col = hd.rgb;
        vec3 skin = srgbToLinear(SKIN_N);
        float cover = max(max(fillAA(length(ph - vec2(1365.0, 561.0)) - 15.0, 1.5), fillAA(length(ph - vec2(1530.0, 561.0)) - 15.0, 1.5)),
                          max(fillAA(sdCaps(ph, vec2(1412.0, 677.0), vec2(1488.0, 676.0), 8.0), 1.5), fillAA(sdCaps(ph, vec2(1592.0, 500.0), vec2(1592.0, 532.0), 16.0), 1.5)));
        col = mix(col, skin, cover);
        // eyes lead: the dots shrink to pin-points before anything else moves, then shiver
        float pin = 1.0 - 0.42 * smoothstep(0.2, 1.4, f);
        vec2 sh = vec2(1.4 * sin(f * 6.0), 1.0 * cos(f * 7.3)) * smoothstep(1.0, 2.5, f);
        col = dotEye(col, ph, vec2(1365.0, 561.0) + sh, 9.5 * pin, 0.0, e);
        col = dotEye(col, ph, vec2(1530.0, 561.0) + sh, 9.5 * pin, 0.0, e);
        // mouth: the flat line buckles into a wave
        float wob = smoothstep(1.2, 3.2, f);
        float tt = clamp((ph.x - 1412.0) / 76.0, 0.0, 1.0);
        float amp = 5.5 * wob * sqrt(max(sin(3.14159 * tt), 0.0));
        float wv = amp * sin(tt * 15.0 - f * 2.2);
        float slope = amp * 15.0 * cos(tt * 15.0 - f * 2.2) / 76.0;
        float dmo = abs(ph.y - 677.0 - wv) / sqrt(1.0 + slope * slope) - 1.9;
        col = mix(col, ink, fillAA(dmo, e) * step(1412.0, ph.x) * step(ph.x, 1488.0));
        // sweat
        float runN = 3.0 + 70.0 * smoothstep(0.0, 1.0, x) * x;
        float ddn = sdDrop(ph - vec2(1592.0, 532.0 + runN), 9.5 - 2.0 * x, 3.0 + 2.2 * x);
        col = mix(col, ink, fillAA(ddn - 2.6, e) * hd.a);
        col = mix(col, vec3(0.95), fillAA(ddn, e));
        col *= mix(vec3(1.0), vec3(0.70, 0.72, 0.92), brow * (1.0 - smoothstep(400.0, 620.0, ph.y)));
        lin = over(lin, vec4(col, hd.a));
    }
    return lin;
}
