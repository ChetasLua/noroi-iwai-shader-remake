// e1 p1: Gojo's bare face as the Prison Realm shuts round him. Rig and acting plan: ../RIG.md.
// Parts: head (hair + face + neck, with face and ink overlays), torso (collar and jacket), rib (loose bands).
// Panels land on f18 (left), f27 (right), f36 (top and bottom); black by f44.

#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.25

const float PX = 1.0 / 1080.0;
const vec2 NECK = vec2(975.0, 850.0);          // the head turns here, inside the collar
const vec2 HC = vec2(950.0, 420.0);            // skull centre: hair hangs round it
const vec2 FACE_C = vec2(965.0, 570.0);
const vec2 IRIS_L = vec2(805.0, 445.0);
const vec2 IRIS_R = vec2(1118.0, 430.0);

// clockwise turn on screen (y down) by a: where the paint comes from
vec2 spinSrc(vec2 p, vec2 c, float a) {
    vec2 v = p - c;
    float cs = cos(a), sn = sin(a);
    return c + vec2(v.x * cs + v.y * sn, -v.x * sn + v.y * cs);
}
float slam(float f, float f0) {                      // 0 -> 1 over the 4 frames before beat f0, small overshoot: lands on the beat
    float x = clamp((f - f0 + 4.0) / 4.0, 0.0, 1.0) - 1.0;
    return 1.0 + 2.2 * x * x * x + 1.2 * x * x;
}
float hit(float f, float f0, float tau) { return step(f0, f) * exp(-(f - f0) / tau); }

// ------------------------------------------------------------------ acting curves (all functions of time)
// air shoved by each panel: + is toward screen right
float windX(float f) { return jiggle(f, 18.0, 1.5, 4.5) - 1.1 * jiggle(f, 27.0, 1.7, 4.0); }
// the last slam squeezes the air: hair shudders
float press(float f) { return jiggle(f, 36.0, 2.6, 5.0); }
float breath(float f) { float x = fract((f + 6.0) / 31.0); return smoothstep(0.0, 0.42, x) * (1.0 - smoothstep(0.42, 1.0, x)); }
float bodyAng(float f) {
    return 0.005 * sin(f * 0.19 + 0.5) + 0.008 * jiggle(f, 18.0, 1.1, 5.0) - 0.009 * jiggle(f, 27.0, 1.25, 5.0);
}
// the glances: eyes go first (gaze), the head follows a few frames later (turnL / turnR)
float turnL(float f) { return ramp(f, 18.4, 21.2) * (1.0 - ramp(f, 22.6, 25.4)); }
float turnR(float f) { return ramp(f, 23.4, 26.2) * (1.0 - ramp(f, 28.4, 31.0)); }
float chin(float f) { return ramp(f, 28.6, 31.4); }                      // chin drops after the second wall
float grin(float f) { return ramp(f, 31.6, 34.2); }                      // the smile widens once, before the lid comes down
float headAng(float f) {
    float a = 2.0 * bodyAng(f - 2.0);
    a += -0.022 * (1.0 - ramp(f, 0.0, 11.0));                              // comes up out of a tilt: chin lifts
    a += -0.026 * turnL(f) + 0.026 * turnR(f);                             // leans toward each wall as it lands
    a += 0.024 * chin(f);                                                  // settles cocked, chin down
    return a;
}
vec2 headShift(float f) {
    vec2 d = vec2(0.0, 6.0 * (1.0 - ramp(f, 0.0, 10.0)));
    d.y += -2.2 * breath(f - 2.0);
    d.x += 5.0 * jiggle(f, 18.5, 1.3, 5.0) - 5.0 * jiggle(f, 27.5, 1.4, 5.0);
    d.x += -5.0 * turnL(f) + 5.0 * turnR(f);
    d.y += 3.0 * jiggle(f, 36.0, 1.5, 4.5) + 8.0 * chin(f);
    return d;
}
vec2 faceTurn(float f) {                         // features travel across the head
    float l = turnL(f), r = turnR(f);
    return vec2(-13.0 * l + 13.0 * r, 9.0 * chin(f) - 2.0 * (l + r));
}
vec2 gaze(float f) {                             // darts to the first wall as it arrives, swaps sides behind a blink, then back to us from under the brow
    float l = ramp(f, 15.6, 17.2) * (1.0 - step(22.8, f));
    float r = step(22.8, f) * (1.0 - ramp(f, 29.2, 30.6));
    return vec2(-11.0 * l + 11.0 * r, -1.0 * (l + r) - 2.5 * ramp(f, 29.2, 30.6));
}
// a blink drawn on ones: half shut for one output frame, shut for two, half for one (both eyes together)
float blinkStep(float f, float a) {
    return 0.55 * step(a, f) * (1.0 - step(a + 3.2, f)) + 0.45 * step(a + 0.8, f) * (1.0 - step(a + 2.4, f));
}
float lidShut(float f) {                         // 0 = as drawn, 1 = shut
    float c = max(blinkStep(f, 5.2), blinkStep(f, 21.2));
    return max(c, 0.12 * grin(f) + 0.20 * ramp(f, 38.0, 41.0));
}

// The shut eye, drawn from his own lid: the white lash band comes down as one piece and lands along the lower lid
// line (the curves below are measured from the art), the lid skin above it stretches, the eyeball is covered.
void eyeCurves(vec2 p, float side, out float yB, out float yL, out float fade, out float ySkin) {
    if (side < 0.5) {
        yB = 426.5 - 0.07 * (p.x - 790.0);
        yL = 465.0 - 0.0030 * (p.x - 800.0) * (p.x - 800.0);
        fade = smoothstep(703.0, 735.0, p.x) * (1.0 - smoothstep(880.0, 912.0, p.x));
        ySkin = 372.0;
    } else {
        yB = 409.0 - 0.06 * (p.x - 1100.0);
        yL = 447.0 - 0.0035 * (p.x - 1135.0) * (p.x - 1135.0);
        fade = smoothstep(1036.0, 1064.0, p.x) * (1.0 - smoothstep(1188.0, 1215.0, p.x));
        ySkin = 362.0;
    }
}
vec2 lidDrop(vec2 p, float side, float shut) {
    float yB, yL, fade, ySkin;
    eyeCurves(p, side, yB, yL, fade, ySkin);
    float yT = yB - 24.0;
    float d = shut * (max(yL - yB, 0.0) + 3.0) * fade;
    if (d < 0.02 || p.y >= yL + 5.0 || p.y <= ySkin) return p;
    float y = p.y;
    if (y > yB + d) return p;                           // the eyeball stays where it is: the lid covers it
    if (y > yT + d) y = y - d;
    else y = ySkin + (y - ySkin) * (yT - ySkin) / max(yT + d - ySkin, 1.0);
    return vec2(p.x, y);
}
// the iris looks around under the lash band, which stays put
vec2 irisSlide(vec2 p, float side, vec2 c, vec2 g) {
    float yB, yL, fade, ySkin;
    eyeCurves(p, side, yB, yL, fade, ySkin);
    return slide(p, c + vec2(0.0, 4.0), vec2(70.0, 23.0), g * smoothstep(yB - 2.0, yB + 5.0, p.y));
}

vec2 torsoSrc(vec2 q, float f) {
    vec2 p = spinSrc(q, vec2(960.0, 1250.0), bodyAng(f));
    float b = breath(f);
    p.y = 1080.0 + (p.y - 1080.0) / (1.0 + 0.011 * b);                               // chest fills, collar rises
    p.x = 960.0 + (p.x - 960.0) / (1.0 + 0.004 * b);
    p.y -= 3.0 * jiggle(f, 36.0, 1.6, 5.0);                                           // the lid coming down
    return p;
}

vec2 headSrc(vec2 q, float f) {
    vec2 p = torsoSrc(q, f - 1.0);                         // rides the chest, a frame late
    p = mix(p, q, 0.35);
    p = spinSrc(p, NECK, headAng(f));
    p -= headShift(f);
    vec2 base = p;
    // ---- hair: every lock hangs from the skull and answers late, tips last
    vec2 hr = base - HC;
    float hl = length(hr);
    float ang = atan(hr.y, hr.x + 1e-4);
    float lockA = valueNoise(vec2(ang * 5.0, 3.7));
    float lockB = valueNoise(vec2(ang * 9.0, 11.3));
    float skin = ellipseMask(base, vec2(962.0, 545.0), vec2(395.0, 205.0), 50.0);
    float wOut = smoothstep(235.0, 520.0, hl) * (1.0 - skin) * (1.0 - smoothstep(690.0, 760.0, base.y));
    float lag = 2.0 + 5.0 * smoothstep(250.0, 620.0, hl) + 2.5 * lockB;
    float inert = 1.1 * (headAng(f - lag) - headAng(f));
    vec2 tang = vec2(-hr.y, hr.x);
    vec2 dH = inert * tang;
    dH += windX(f - lag) * (11.0 + 12.0 * lockA) * vec2(1.0, 0.18 * sign(hr.x));
    dH += press(f - 0.6 * lag) * (5.0 + 5.0 * lockB) * hr / max(hl, 1.0);
    dH += (headShift(f - lag).y - headShift(f).y) * vec2(0.0, 0.8);
    float idle = sin(f * 0.23 - hl * 0.013 + 6.283 * lockA) + 0.5 * sin(f * 0.41 + 9.0 * lockB);
    dH += 2.6 * idle * tang / max(hl, 1.0);
    p -= wOut * dH;
    // the fringe over the brow: stirs with the same air, each lock on its own delay; eyes are left alone
    float eyes = max(ellipseMask(base, vec2(795.0, 432.0), vec2(105.0, 48.0), 30.0), ellipseMask(base, vec2(1125.0, 420.0), vec2(100.0, 48.0), 30.0));
    float lockF = valueNoise(vec2(base.x * 0.022, 1.3));
    float wFr = (1.0 - smoothstep(330.0, 430.0, abs(base.x - 950.0))) * smoothstep(150.0, 300.0, base.y) * (1.0 - smoothstep(520.0, 650.0, base.y)) * (1.0 - eyes);
    float hang = smoothstep(180.0, 600.0, base.y);
    p.x -= wFr * hang * ((4.0 + 6.0 * lockF) * windX(f - 2.0 - 3.0 * lockF) + 1.6 * sin(f * 0.27 + 7.0 * lockF + base.y * 0.008));
    p.y -= wFr * hang * 2.5 * press(f - 1.0 - 2.0 * lockF);
    // ---- the face: features slide for the turn and the nod, the smile pulls up at one corner
    p = slide(p, FACE_C, vec2(330.0, 320.0), faceTurn(f));
    // the smile: both corners pull up and out, his left one further
    float gr = grin(f);
    float wM = ellipseMask(p, vec2(990.0, 708.0), vec2(165.0, 46.0), 40.0);
    float mx = (p.x - 990.0) / 110.0;
    p.y += wM * gr * (8.0 * clamp(abs(mx), 0.0, 1.3) + 3.0 * smoothstep(0.0, 1.0, mx) - 2.0);
    p.x = 990.0 + (p.x - 990.0) / (1.0 + 0.10 * gr * wM);
    // brows: up with the first dart, down into the grin
    float brow = -4.0 * ramp(f, 15.6, 17.2) * (1.0 - ramp(f, 28.6, 31.0)) + 3.0 * gr;
    p = slide(p, vec2(800.0, 388.0), vec2(125.0, 20.0), vec2(0.0, brow));
    p = slide(p, vec2(1130.0, 376.0), vec2(120.0, 20.0), vec2(0.0, brow));
    // ---- eyes
    float sh = lidShut(f);
    p = lidDrop(p, 0.0, sh);
    p = lidDrop(p, 1.0, sh);
    vec2 g = gaze(f);
    p = irisSlide(p, 0.0, IRIS_L, g);
    p = irisSlide(p, 1.0, IRIS_R, g);
    return p;
}

// cel colour: skin, skin shadow and hair each sit on one flat tone (the trace split them into mottled neighbours)
vec3 flatCel(vec3 c) {
    vec3 s = pow(max(c, vec3(0.0)), vec3(1.0 / 2.2));
    vec3 P0 = vec3(0.969, 0.782, 0.729), P1 = vec3(0.688, 0.515, 0.525), P2 = vec3(0.953, 0.938, 0.968);
    float d0 = length(s - P0), d1 = length(s - P1), d2 = length(s - P2);
    vec3 P = P0; float d = d0;
    if (d1 < d) { d = d1; P = P1; }
    if (d2 < d) { d = d2; P = P2; }
    return mix(c, srgbToLinear(P), 1.0 - smoothstep(0.05, 0.10, d));
}
// the pupil, drawn: only on the blue of the iris, so lids, lashes and hair still cover it
float pupilMask(vec2 ph, vec3 under, float e) {
    float blue = smoothstep(0.18, 0.30, under.b - under.r);
    float dl = length((ph - vec2(808.0, 432.0)) / vec2(6.0, 7.5));
    float dr = length((ph - vec2(1127.0, 416.0)) / vec2(6.0, 7.5));
    float d = min(dl, dr);
    return blue * (1.0 - smoothstep(1.0 - e / 6.0, 1.0 + e / 6.0, d));
}

vec2 ribSrc(vec2 q, float f) {
    vec2 p = mix(q, torsoSrc(q, f), 0.6);
    float side = sign(q.x - 960.0);
    float away = smoothstep(120.0, 760.0, abs(q.x - 960.0));           // free length grows away from the chest
    float fl = f - 1.0 - 3.0 * away;
    // a wave runs out along each band; the walls' air snaps them, the last slam pulls them taut
    float taut = 1.0 - 0.75 * ramp(f, 35.0, 37.5);
    float wave = sin(q.x * 0.0105 * side - f * 0.36 + 1.3 * side) + 0.45 * sin(q.x * 0.023 + f * 0.52);
    float snapL = jiggle(fl, 18.0, 2.2, 4.0) * step(q.x, 960.0) * 1.0 + jiggle(fl, 27.0, 2.0, 4.5) * step(960.0, q.x);
    float cross = 0.5 * (jiggle(fl, 27.0, 1.6, 4.0) * step(q.x, 960.0) + jiggle(fl, 18.0, 1.6, 4.0) * step(960.0, q.x));
    p.y -= (0.25 + 0.75 * away) * taut * (5.5 * wave + 13.0 * snapL + 6.0 * cross);
    p.x -= away * 7.0 * windX(fl);
    p.y -= 6.0 * away * jiggle(f, 36.5, 3.0, 5.0);
    return p;
}

// ------------------------------------------------------------------ the box
// closed eyelid with lashes; d in screen units, w = half width. Returns ink coverage.
float eyeMark(vec2 d, float w, float o) {
    float x = clamp(d.x / w, -1.0, 1.0);
    float yc = 0.34 * w * (1.0 - x * x);
    float slope = 0.68 * x;
    float dist = abs(d.y - yc) / sqrt(1.0 + slope * slope);
    dist = max(dist, abs(d.x) - w);
    float th = w * (0.012 + 0.040 * (1.0 - x * x) * (1.0 - 0.6 * o));
    float ink = 1.0 - smoothstep(th, th + 1.5 * PX, dist);
    for (int i = 0; i < 9; i++) {
        float xi = -0.84 + 0.21 * float(i);
        vec2 a = vec2(xi * w, 0.34 * w * (1.0 - xi * xi));
        vec2 b = a + w * (0.30 - 0.12 * abs(xi)) * normalize(vec2(0.75 * xi + 0.12, 1.0));
        ink = max(ink, 1.0 - smoothstep(0.012 * w, 0.012 * w + 1.5 * PX, sdSegment(d, a, b)));
    }
    return ink;
}
// the lid lifts off that line: a dull eye underneath that looks at him. o = 0 shut .. 1 wide.
vec4 boxEye(vec2 d, float w, float o, vec2 look) {
    float x = clamp(d.x / w, -1.0, 1.0);
    float prof = 1.0 - x * x;
    float yc = 0.34 * w * prof;
    float yu = yc - o * 0.62 * w * prof;
    float inside = step(abs(d.x), w) * smoothstep(yu - PX, yu + PX, d.y) * (1.0 - smoothstep(yc - PX, yc + PX, d.y)) * smoothstep(0.02, 0.08, o);
    vec3 col = srgbToLinear(vec3(0.70, 0.63, 0.55));
    col *= 0.55 + 0.45 * smoothstep(yu, yu + 0.10 * w, d.y);                      // the lid's shadow on the ball
    vec2 ic = vec2(0.0, 0.34 * w - 0.31 * w * o) + look * w * 0.16;
    float ri = length(d - ic);
    vec3 iris = mix(srgbToLinear(vec3(0.50, 0.13, 0.10)), srgbToLinear(vec3(0.20, 0.05, 0.05)), smoothstep(0.10 * w, 0.21 * w, ri));
    col = mix(col, iris, 1.0 - smoothstep(0.215 * w - PX, 0.215 * w + PX, ri));
    col = mix(col, vec3(0.003), (1.0 - smoothstep(0.012 * w, 0.012 * w + 2.0 * PX, abs(ri - 0.215 * w))));
    col = mix(col, vec3(0.003), 1.0 - smoothstep(0.075 * w - PX, 0.075 * w + PX, ri));
    col = mix(col, vec3(0.55, 0.50, 0.45), 1.0 - smoothstep(0.028 * w - PX, 0.028 * w + PX, length(d - ic - w * vec2(0.07, -0.08))));
    float slope = 2.0 * x * (0.34 - 0.62 * o);
    float lidLine = (1.0 - smoothstep(0.020 * w, 0.020 * w + 1.5 * PX, abs(d.y - yu) / sqrt(1.0 + slope * slope))) * step(abs(d.x), w) * smoothstep(0.02, 0.08, o);
    col = mix(col, vec3(0.003), lidLine);
    return vec4(col, max(inside, lidLine));
}

// One panel. u.x = depth inside the panel from its leading edge (screen units), u.y = along the edge.
vec4 panel(vec2 u, vec2 dMark, float seed, float dark, float o, vec2 look, float crease) {
    float cov = smoothstep(-PX, PX, u.x);
    vec3 a = srgbToLinear(vec3(0.185, 0.150, 0.140));
    vec3 b = srgbToLinear(vec3(0.120, 0.098, 0.100));
    float n = 0.5 + 0.5 * fbm(u * 5.0 + seed * 13.0, 4);
    vec3 col = mix(b, a, n);
    // hide buckles while it travels and when it stops: folds run back from the leading edge
    float fold = sin(u.y * 34.0 + 9.0 * seed + 3.0 * fbm(u * 3.0 + seed, 2)) * exp(-max(u.x, 0.0) / 0.22);
    col *= 1.0 + 0.30 * crease * fold;
    col *= 0.78 + 0.22 * ellipseMask(dMark, vec2(0.0), vec2(0.17, 0.12), 0.12);      // the worn round patch under the eye
    col *= 1.0 - 0.45 * exp(-max(u.x, 0.0) / 0.012);                                            // fold at the seam
    // stitches looping over the seam
    float cell = u.y / 0.062 + seed;
    float fy = (fract(cell) - 0.5) * 0.062;
    float sd = sdSegment(vec2(u.x, fy), vec2(0.004, -0.004), vec2(0.036, 0.004)) - 0.0050;
    vec3 thread = srgbToLinear(vec3(0.62, 0.52, 0.40)) * (0.75 + 0.25 * hash11(floor(cell) + seed * 7.0));
    col = mix(col, vec3(0.004), 1.0 - smoothstep(0.0, 0.004, sd));
    col = mix(col, thread, 1.0 - smoothstep(-0.0030, -0.0015, sd));
    col = mix(col, vec3(0.004), 1.0 - smoothstep(0.0015, 0.0035, u.x));               // ink line on the edge
    vec4 eye = boxEye(dMark, 0.085, o, look);
    col = mix(col, eye.rgb, eye.a);
    col = mix(col, vec3(0.003), eyeMark(dMark, 0.085, o));
    return vec4(col * dark, cov);
}
// a panel's eye: cracks open two frames after it lands, watches him, blinks once, shuts as the box closes
float boxLid(float f, float f0, float blinkAt) {
    float o = 0.80 * snap(f, f0 + 2.0, 5.0) * step(f0 + 2.0, f);
    o *= 1.0 - 0.9 * (smoothstep(blinkAt, blinkAt + 1.2, f) - smoothstep(blinkAt + 2.0, blinkAt + 3.4, f));
    return o * (1.0 - ramp(f, 38.5, 41.0));
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float thud = hit(f, 18.0, 2.2) + hit(f, 27.0, 2.2) + 1.3 * hit(f, 36.0, 2.2);

    // camera: a slow push toward the eyes that breathes a little; each panel lands with a knock from its own side
    float k = ramp(f, 0.0, 44.0);
    vec2 c0 = vec2(960.0, mix(535.0, 492.0, k));
    float vh = mix(1050.0, 944.0, k);
    vec2 drift = vec2(5.0 * sin(f * 0.11 + 0.4), 3.0 * sin(f * 0.17 + 1.9)) * (1.0 - 0.5 * k);
    vec2 knock = vec2(7.0 * jiggle(f, 18.0, 3.0, 9.0) - 7.0 * jiggle(f, 27.0, 3.0, 9.0), 6.0 * jiggle(f, 36.0, 3.2, 8.0));
    vec2 c = c0 + drift + knock;
    float roll = 0.004 * sin(f * 0.13) + 0.006 * jiggle(f, 18.0, 2.0, 7.0) - 0.006 * jiggle(f, 27.0, 2.0, 7.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);
    vec2 s = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;         // screen: x -0.889..0.889, y -0.5..0.5 (down)
    s.y = -s.y;

    // ---- the picture
    vec3 lin = paintLayer(L_BG, q, e).rgb;
    lin *= 1.0 + 0.05 * fbm(q * 0.004 + vec2(t * 0.15, 0.0), 3);
    vec2 ph = headSrc(q, f);
    vec2 pt = torsoSrc(q, f);
    vec2 pr = ribSrc(q, f);
    // his own shadow on the wall behind: follows the posed head
    float dHead = layerDist(L_HEAD, headSrc(q - vec2(26.0, 18.0), f));
    lin *= 1.0 - 0.16 * (1.0 - smoothstep(-6.0, 30.0, dHead));
    vec4 head = paintLayer(L_HEAD, ph, e);
    vec4 fc = paintLayer(L_FACE, ph, e);
    head.rgb = flatCel(mix(head.rgb, fc.rgb, fc.a));
    head.a = max(head.a, fc.a);
    // shut means shut: no blue may show under the lash band on the two closed frames
    head.rgb = mix(head.rgb, srgbToLinear(vec3(0.953, 0.938, 0.968)), smoothstep(0.18, 0.30, head.b - head.r) * step(0.9, lidShut(f)));
    head.rgb = mix(head.rgb, vec3(0.004, 0.006, 0.014), pupilMask(ph, head.rgb, e));
    lin = over(lin, head);
    // ink: the traced hairlines come out broken, so each is thickened by a pixel to run unbroken
    vec4 ink = paintLayer(L_INK, ph, e);
    for (int i = 0; i < 4; i++) {
        vec2 o = 0.7 * vec2(i < 2 ? 1.0 : -1.0, (i & 1) == 0 ? 1.0 : -1.0);
        vec4 t = paintLayer(L_INK, ph + o, e);
        if (t.a > ink.a) ink = t;
    }
    ink.a *= smoothstep(7.0, 12.0, length(ph - vec2(1088.0, 408.0)));          // a trace speck beside the iris that read as a second pupil
    lin = over(lin, ink);
    vec4 torso = paintLayer(L_TORSO, pt, e);
    // the chin's shadow rides on the collar
    float dChin = layerDist(L_HEAD, headSrc(q - vec2(0.0, 14.0), f));
    torso.rgb *= 1.0 - 0.22 * (1.0 - smoothstep(-2.0, 16.0, dChin)) * (1.0 - smoothstep(880.0, 960.0, q.y));
    lin = over(lin, torso);
    // where a band has moved off its drawn place the jacket under it is in shadow
    lin = mix(lin, srgbToLinear(vec3(0.085, 0.065, 0.135)), paintLayer(L_RIB, pt, e).a * torso.a);
    vec4 rib = paintLayer(L_RIB, pr, e);
    // a band's shadow on the jacket under it
    float ribSh = paintLayer(L_RIB, ribSrc(q - vec2(5.0, 9.0), f), e).a;
    lin *= 1.0 - 0.20 * ribSh * torso.a * (1.0 - rib.a);
    lin = over(lin, rib);

    // ---- the box takes the light away as it closes
    float shut = 0.30 * slam(f, 18.0) + 0.25 * slam(f, 27.0) + 0.25 * slam(f, 36.0);
    vec2 dl = (ph - IRIS_L) * vec2(1.0, 1.8), dr = (ph - IRIS_R) * vec2(1.0, 1.8);
    float eyeGlow = exp(-dot(dl, dl) / 1500.0) + exp(-dot(dr, dr) / 1500.0);
    vec3 cold = vec3(0.55, 0.60, 0.95);
    lin = mix(lin, lin * cold * 0.42, shut * (1.0 - 0.75 * min(eyeGlow, 1.0)));
    // light from the side still open slides across him: left wall up -> lit from the right, and so on
    float sideL = slam(f, 18.0) * (1.0 - slam(f, 27.0));
    lin *= 1.0 + 0.08 * sideL * smoothstep(-0.3, 0.7, s.x) - 0.10 * sideL * (1.0 - smoothstep(-0.6, 0.2, s.x));

    // ---- panel edges (screen space). Each is soft hide: its edge bows while it travels and wobbles when it stops.
    // The face stays as it is and is covered: the slit drops to a band across both eyes, the right wall sweeps over
    // one eye, and the last thing left is his other eye, whole, before the seam shuts on it.
    vec2 eyeS = (vec2(806.0, 443.0) - c0) / vh;
    float cl1 = ramp(f, 37.0, 39.2), cl2 = ramp(f, 38.8, 40.6), cl3 = ramp(f, 41.4, 43.0);
    float xl = -0.96 + 0.46 * slam(f, 18.0) + 0.07 * slam(f, 27.0) + 0.11 * slam(f, 36.0);
    float xr = 0.96 - 0.47 * slam(f, 27.0) - 0.16 * slam(f, 36.0);
    float yt = -0.56 + 0.30 * slam(f, 36.0);
    float yb = 0.56 - 0.30 * slam(f, 36.0);
    xl = mix(xl, eyeS.x - 0.125, cl1); xr = mix(xr, 0.30, cl1);
    xl = mix(xl, eyeS.x - 0.115, cl2); xr = mix(xr, eyeS.x + 0.115, cl2);
    yt = mix(yt, eyeS.y - 0.062, cl1); yb = mix(yb, eyeS.y + 0.058, cl1);
    yt = mix(yt, eyeS.y + 0.002, cl3); yb = mix(yb, eyeS.y - 0.002, cl3);
    float profV = 1.0 - 4.0 * s.y * s.y;                       // along a side panel's edge
    float profH = 1.0 - s.x * s.x / 0.79;
    float bowL = 0.014 * bump(f, 13.5, 4.5) * step(f, 18.0) - 0.008 * jiggle(f, 18.0, 2.4, 5.0) - 0.008 * jiggle(f, 27.0, 2.8, 6.0) - 0.012 * jiggle(f, 36.0, 3.0, 6.0);
    float bowR = 0.014 * bump(f, 22.5, 4.5) * step(f, 27.0) - 0.008 * jiggle(f, 27.0, 2.2, 5.0) - 0.012 * jiggle(f, 36.0, 2.7, 6.0);
    float bowT = 0.012 * bump(f, 31.5, 4.5) * step(f, 36.0) - 0.007 * jiggle(f, 36.0, 2.5, 5.0);
    float bowB = 0.012 * bump(f, 31.8, 4.2) * step(f, 36.0) - 0.007 * jiggle(f, 36.0, 2.9, 5.5);
    float flat_ = 1.0 - cl1;
    float rip = 0.002 * flat_;
    float exl = xl + flat_ * bowL * profV + rip * sin(s.y * 23.0 + f * 0.5) * (0.4 + abs(jiggle(f, 18.0, 2.0, 3.0)));
    float exr = xr - flat_ * bowR * profV - rip * sin(s.y * 19.0 - f * 0.45 + 2.0) * (0.4 + abs(jiggle(f, 27.0, 2.0, 3.0)));
    float eyt = yt + flat_ * bowT * profH + rip * sin(s.x * 17.0 + f * 0.55);
    float eyb = yb - flat_ * bowB * profH - rip * sin(s.x * 21.0 - f * 0.5 + 1.0);
    float dark = 1.0 - ramp(f, 41.2, 43.6);

    // shadow the panels throw on him
    float dE = min(min(s.x - exl, exr - s.x), min(s.y - eyt, eyb - s.y));           // how far inside the window
    lin *= 1.0 - 0.40 * (1.0 - smoothstep(0.020 - 2.0 * PX, 0.020 + 2.0 * PX, dE)) - 0.14 * exp(-max(dE, 0.0) / 0.08);

    // the eyes on the panels look at his face
    vec2 tgt = vec2(0.0, -0.06);
    vec2 mL = vec2(xl - 0.21, 0.02 + 0.012 * jiggle(f, 18.0, 2.0, 5.0));
    vec2 mR = vec2(xr + 0.21, -0.03 - 0.012 * jiggle(f, 27.0, 2.0, 5.0));
    vec2 mT = vec2(-0.05, yt - 0.150);
    vec2 mB = vec2(0.06, yb + 0.105);
    float crL = abs(bowL) * 60.0 + 0.25, crR = abs(bowR) * 60.0 + 0.25, crT = abs(bowT) * 60.0 + 0.25, crB = abs(bowB) * 60.0 + 0.25;
    lin = over(lin, panel(vec2(exl - s.x, s.y), s - mL, 0.13, dark, boxLid(f, 18.0, 29.0), normalize(tgt - mL), crL));
    lin = over(lin, panel(vec2(s.x - exr, s.y + 0.02), s - mR, 0.57, dark, boxLid(f, 27.0, 33.5), normalize(tgt - mR), crR));
    lin = over(lin, panel(vec2(eyt - s.y, s.x), s - mT, 0.31, dark, 0.7 * boxLid(f, 35.5, 60.0), normalize(tgt - mT), crT));
    lin = over(lin, panel(vec2(s.y - eyb, s.x + 0.03), s - mB, 0.83, dark, 0.7 * boxLid(f, 35.0, 60.0), normalize(tgt - mB), crB));

    // each slam: a short dull flash, and dust shaken off the seam drifts down
    lin *= 1.0 + 0.09 * (hit(f, 18.0, 0.8) + hit(f, 27.0, 0.8) + hit(f, 36.0, 0.8));
    for (int i = 0; i < 14; i++) {
        float fi = float(i);
        float f0 = i < 7 ? 18.0 : 27.0;
        float age = f - f0;
        if (age < 0.0) continue;
        float edge = i < 7 ? xl : xr;
        float dir = i < 7 ? 1.0 : -1.0;
        vec2 o = vec2(edge + dir * (0.01 + 0.012 * age * hash11(fi * 3.1 + 1.0)) + dir * 0.02 * hash11(fi + 9.0), -0.45 + 0.9 * hash11(fi * 7.7) + 0.0006 * age * age + 0.003 * age);
        float r = 0.0035 + 0.003 * hash11(fi * 1.9);
        float a = exp(-age / 6.0) * (1.0 - smoothstep(r - PX, r + PX, length(s - o)));
        lin = mix(lin, srgbToLinear(vec3(0.42, 0.36, 0.33)) * dark, 0.8 * a);
    }
    return lin * (1.0 - step(43.5, f)) * (1.0 - ramp(f, 42.0, 44.0));
}
