// h1  Ash.  Yuji, one knee down in the grey ruin, front view. Rig and acting plan in RIG.md.
// 0-36 white resolves into ash and a pale shape pressed low on a buckled arm, panting; 17-27 a push that fails.
// 36 colour snaps in; 38 blink; eyes up, then the head. 40-45.5 he pushes up off the fist; 44-50 the hips drive him
// up, the fist leaves the ground last, the kneeling knee lifts. 46.5-51 weight onto the back leg, the front foot lifts
// and slams down at 54 a step forward: impact frame, the ground breaks. 54-72 he settles into the stance, breathing.

#define SHOT_GRAIN 0.018

const vec2 HIPS = vec2(985.0, 700.0);
const vec2 NECK = vec2(950.0, 350.0);
const vec2 EYE_L = vec2(897.0, 231.0);
const vec2 EYE_R = vec2(987.0, 230.0);
const vec2 MOUTH = vec2(942.0, 306.0);
const vec2 SG0 = vec2(735.0, 300.0);     // planted arm: shoulder, elbow, wrist as drawn
const vec2 EG0 = vec2(752.0, 610.0);
const vec2 WG = vec2(790.0, 960.0);
const vec2 SK = vec2(1170.0, 215.0);     // knee arm: shoulder, elbow, wrist
const vec2 EK = vec2(1262.0, 418.0);
const vec2 WK = vec2(1308.0, 545.0);
const vec2 ANKLE = vec2(1180.0, 885.0);
const vec2 FKNEE = vec2(1190.0, 600.0);   // front shin pivot (knee under the trouser)
const vec2 FOOT = vec2(1215.0, 1034.0);
const float T_LIFT = 100.0;              // chest rise when he stands
const float P_LIFT = 80.0;              // pelvis rise
const float K_LIFT = 60.0;               // kneeling knee off the ground

float breath(float f) { float x = f * 0.40; return sin(x + 0.6 * sin(x)); }
// after the step: deeper, slower, uneven
float breath2(float f) { float x = f * 0.33 + 0.4; return sin(x + 0.7 * sin(x)) * (0.8 + 0.2 * sin(f * 0.11)); }
float imp(float f) { float s = f - 54.0; return s < 0.0 ? 0.0 : (1.0 - exp(-s / 0.7)) * exp(-s / 4.5); }

// 1 = pressed low on the buckled arm, 0 = the key pose
float lowAt(float f) {
    float l = 1.0 + 0.32 * breath(f) * (1.0 - 0.7 * ramp(f, 34.0, 40.0));   // heavy panting while grey
    l -= 0.95 * ramp(f, 17.0, 22.5);                       // the failed push
    l += 1.05 * ramp(f, 23.0, 26.0) + 0.18 * jiggle(f, 26.0, 2.2, 6.0);
    l -= 0.12 * ramp(f, 28.0, 35.0);                       // he lifts a little as the ash clears
    l += 0.14 * ramp(f, 36.5, 39.5);                       // gathers
    l += 0.55 * ramp(f, 39.5, 42.2);                       // anticipation: the chest drops onto the fist
    l -= 1.80 * ramp(f, 42.2, 46.0);                       // pushes through the fist
    l += 0.025 * sin(f * 2.9) * bump(f, 17.0, 9.0) + 0.03 * sin(f * 2.6) * bump(f, 41.0, 5.0);   // strain
    return l;
}
// 0 = on the knee, 1 = up in the stance: hips lead 43.5-50, overshoot, settle
float riseAt(float f) {
    return ramp(f, 43.5, 50.0) + 0.06 * bump(f, 49.0, 4.0) - 0.04 * bump(f, 52.5, 3.0) - 0.05 * ramp(f, 57.0, 68.0);
}
// sideways weight shift (px): onto the back leg, then onto the stepping foot, then a settling shift in the hold
float shiftAt(float f) {
    return -20.0 * ramp(f, 47.5, 50.5) + 32.0 * ramp(f, 53.0, 55.0) - 14.0 * ramp(f, 57.0, 62.5) + 6.0 * ramp(f, 63.5, 70.0)
           + 3.0 * jiggle(f, 62.5, 1.2, 4.0);
}
// 1 = head hanging, 0 = as drawn
float bowAt(float f) {
    float b = 1.0 + 0.28 * breath(f - 2.5) * (1.0 - ramp(f, 33.0, 37.0));
    b -= 0.30 * ramp(f, 18.5, 23.5);
    b += 0.42 * ramp(f, 24.0, 27.5);
    b -= 0.28 * ramp(f, 28.0, 34.0);                       // lifts his head as the ash clears
    b -= 0.40 * snap(f, 34.5, 5.0);
    b += 0.35 * ramp(f, 39.5, 42.0) * (1.0 - ramp(f, 43.0, 46.0));   // anticipation: head down, eyes up
    b -= 0.55 * ramp(f, 43.0, 48.5) + 0.10 * bump(f, 46.0, 8.0);
    b += 0.55 * (riseAt(f - 1.5) - riseAt(f - 4.5));       // the head drags as the body shoots up
    b += 0.05 * ramp(f, 49.0, 53.0);
    b += 0.42 * imp(f - 0.8) - 0.10 * jiggle(f, 55.0, 2.2, 5.0);
    b -= 0.10 * ramp(f, 61.5, 64.5);                       // chin up, defiant, on the beat
    b += 0.04 * breath2(f - 2.0) * step(56.0, f);
    return b;
}
// front leg step: the knee lifts first (49-51.5), the foot follows (49.8-52.2), both slam down 52.4-54 (accelerating),
// heel first, toe slaps at 54; placed a step forward
float kneeUp(float f) { float d = clamp((f - 52.2) / 1.6, 0.0, 1.0); return ramp(f, 49.0, 51.5) * (1.0 - d * d); }
float footUp(float f) {
    float d = clamp((f - 52.6) / 1.4, 0.0, 1.0);
    return ramp(f, 49.8, 52.2) * (1.0 - d * d);
}
float footFwd(float f) { return smoothstep(50.0, 54.0, f); }

vec2 gS; float gAng; vec2 gOff;
void torsoPose(float f) {
    float L = lowAt(f), R = riseAt(f), sh = shiftAt(f);
    float br2 = step(56.0, f) * breath2(f);
    gS = vec2(1.0 + 0.012 * L + 0.015 * R, 1.0 - 0.05 * L + 0.035 * R + 0.018 * br2);
    gAng = -0.020 * L + 0.0016 * sh + 0.010 * imp(f) + 0.006 * sin(f * 0.21) * R;
    gOff = vec2(-5.0 * L + sh, 32.0 * L - T_LIFT * R + 36.0 * imp(f) - 8.0 * br2);
}
vec2 torsoFwd(vec2 x) { return HIPS + rot2(gAng) * ((x - HIPS) * gS) + gOff; }
vec2 torsoInv(vec2 q) { return HIPS + (rot2(-gAng) * (q - gOff - HIPS)) / gS; }
float h1Seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; return length(pa - ba * clamp(dot(pa, ba) / max(dot(ba, ba), 1e-6), 0.0, 1.0)); }
float ang2(vec2 v) { return atan(v.y, v.x + (abs(v.x) + abs(v.y) < 1e-5 ? 1e-5 : 0.0)); }

// one sheet of falling ash: irregular soft flakes that tumble (thin edge-on); returns (coverage, tone)
vec2 flakes(vec2 q, float t, float cell, float fall, float seed) {
    vec2 g = vec2(q.x + 30.0 * sin(t * 0.9 + q.y * 0.004 + seed), q.y - t * fall) / cell;
    vec2 id = floor(g);
    vec3 r = hash32(id + seed);
    if (r.z < 0.60) return vec2(0.0);
    vec2 o = (g - id - 0.25 - 0.5 * r.xy) * cell;
    o = rot2(r.x * 6.283 + t * (1.2 + 2.5 * r.y)) * o;
    float flip = 0.18 + 0.82 * abs(sin(t * (1.5 + 2.0 * r.z) + r.x * 9.0));
    o.y /= flip;
    float sz = cell * (0.022 + 0.055 * r.y * r.y);
    float a = atan(o.y, o.x + 1e-4);
    float rad = sz * (1.0 + 0.30 * sin(3.0 * a + r.x * 20.0) + 0.16 * sin(5.0 * a + r.y * 13.0));
    float d = length(o) - rad;
    float soft = 0.9 + cell * 0.010;
    float cov = (1.0 - smoothstep(-soft, soft, d)) * (0.70 + 0.30 * r.z);
    float tone = mix(0.50, 1.0, fract(r.x * 7.3 + r.y * 3.1)) * (0.85 + 0.15 * flip);
    return vec2(cov, tone);
}
vec3 ashOver(vec3 lin, vec2 fl) { return mix(lin, srgbToLinear(vec3(fl.y * 0.97)), fl.x); }

// cracks bursting over the ground from the foot; returns (dark line, light lip)
vec2 cracks(vec2 q, vec2 c, float grow) {
    vec2 g = (q - c) * vec2(1.0, 2.3);
    float r = length(g);
    float a = atan(g.y, g.x + 1e-4);
    float dark = 0.0, lip = 0.0;
    for (int i = 0; i < 14; i++) {
        float fi = float(i);
        float ai = fi * 0.5712 + 1.1 * (hash11(fi * 3.7 + 1.0) - 0.5);
        float len = (380.0 + 720.0 * hash11(fi * 9.1 + 4.0)) * grow;
        float da = a - ai;
        da = mod(da + 3.14159, 6.28318) - 3.14159;
        if (abs(da) > 1.2 || r > len) continue;
        float kink = 34.0 * (valueNoise(vec2(r * 0.016, fi * 7.3)) - 0.5) * smoothstep(0.0, 70.0, r)
                   + 9.0 * (valueNoise(vec2(r * 0.07, fi * 3.1)) - 0.5);
        float lat = r * sin(da) + kink;
        float w = 2.0 + 15.0 * (1.0 - r / max(len, 1.0)) * (1.0 - r / max(len, 1.0) * 0.4);
        dark = max(dark, 1.0 - smoothstep(w - 1.0, w + 1.0, abs(lat)));
        lip = max(lip, (1.0 - smoothstep(w, w + 7.0, abs(lat - w - 3.0))) * (1.0 - r / max(len, 1.0)));
    }
    return vec2(dark, lip);
}

// eyelid coming down over an eye of the art: skin above the lid line, one lash line at its edge.
// u = eye-local position / radii. Returns (skin cover, lash).
vec2 lidMask(vec2 p, vec2 c, vec2 r, float open, float e) {
    if (open > 0.985) return vec2(0.0);
    vec2 u = (p - c) / r;
    float ax = abs(u.x);
    if (ax > 1.15) return vec2(0.0);
    float arch = sqrt(max(1.0 - min(ax, 1.0) * min(ax, 1.0), 0.0));
    float yLid = mix(0.72 * arch, -1.0 * arch, clamp(open, 0.0, 1.0));
    float px = e / r.y;
    float skin = (1.0 - smoothstep(yLid - px, yLid + px, u.y)) * step(-1.55 * arch - 0.25, u.y) * (1.0 - smoothstep(1.0, 1.15, ax));
    float w = (0.13 + 0.10 * (1.0 - open)) * (0.4 + 0.6 * arch);
    float lash = (1.0 - smoothstep(w - px, w + px, abs(u.y - yLid))) * (1.0 - smoothstep(0.95, 1.12, ax)) * (1.0 - smoothstep(0.85, 0.985, open));
    return vec2(skin, lash);
}
float blinkOpen(float f, float f0) { float x = f - f0; return 1.0 - smoothstep(0.0, 0.8, x) * (1.0 - smoothstep(2.4, 3.4, x)); }

vec3 shot(vec2 fragCoord, float t, float f) {
    float lit = smoothstep(35.7, 36.3, f);
    float stomp = step(54.0, f) * exp(-max(f - 54.0, 0.0) / 3.0);
    float sf = max(f - 54.0, 0.0);
    float live = step(54.0, f);

    // ---- camera: slow push on the pale shape; punch in on the colour; tilt up with the rise; down and out to catch
    // the foot; shake on the step; then a slow tilt up and pull out on him standing ----
    vec2 c; float vh;
    if (f < 36.0) {
        float u = f / 36.0;
        c = vec2(mix(990.0, 962.0, u), mix(520.0, 500.0, u)); vh = mix(830.0, 775.0, u);
    } else {
        // punch in on the colour, then ONE eased move from 41 to 52: the top of frame climbs with his head while the
        // frame opens to take in the stepping foot; a slow settle in on the stance; shake only for 4 frames on 54
        float up = smoothstep(41.0, 52.0, f), k = ramp(f, 54.5, 66.0);
        c = vec2(mix(962.0, 960.0, up), mix(505.0, 470.0, up) + 6.0 * bump(f, 36.5, 4.0) - 30.0 * k);
        vh = mix(775.0, 720.0, 1.0 - exp(-(f - 36.0) / 1.6)) + 360.0 * up - 60.0 * k;
        vh = min(vh, 1080.0);
        float sk = step(54.0, f) * (1.0 - smoothstep(54.0, 57.5, f));
        c += 12.0 * sk * vec2(sin(f * 7.9), cos(f * 9.7));
        vh *= 1.0 - 0.015 * sk;
    }
#ifdef H1_DEBUGCAM
    c = vec2(960.0, 470.0); vh = 1080.0;
#endif
    c += vec2(2.6 * sin(t * 1.3) + 1.4 * sin(t * 3.1 + 1.0), 2.2 * sin(t * 1.7 + 2.0) + 1.2 * sin(t * 2.6));   // hand-held
    float hw = min(vh * 8.0 / 9.0, 960.0);
    c.x = clamp(c.x, hw, 1920.0 - hw);
    c.y = min(c.y, 1080.0 - 0.5 * vh);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.004 * sin(t * 1.1) + 0.008 * stomp * sin(f * 2.3), e);
    vec2 qc = clamp(q, vec2(0.5, 3.0), REF_SIZE - 0.5);

    // ---- background (above the image top: the fog sky continues) ----
    vec3 lin = paintLayer(L_BG, qc, e).rgb;
    lin = mix(lin, srgbToLinear(vec3(0.93, 0.93, 0.945)), smoothstep(0.0, 80.0, -q.y));
    vec3 ink = srgbToLinear(vec3(0.10, 0.09, 0.12));
    vec3 white = vec3(1.0);
    vec3 shade = srgbToLinear(vec3(0.27, 0.27, 0.31));

    // ================= poses =================
    float L = lowAt(f);
    float R = riseAt(f), Rt = riseAt(f - 1.5), Rk = riseAt(f - 1.0);
    float sh = shiftAt(f);
    float bow = bowAt(f);
    float br = breath(f) * (1.0 - step(56.0, f)) + 1.4 * breath2(f) * step(56.0, f);
    float fu = footUp(f), fw = footFwd(f);
    float pel = P_LIFT * R - 30.0 * imp(f);
    float kne = K_LIFT * Rk - 10.0 * imp(f - 0.5);
    float rel = ramp(f, 45.5, 48.5);                         // the fist leaves the ground

    // ---- contact shadows on the ground: front shoe, the fist, the kneeling knee ----
    {
        vec2 fc = vec2(1222.0, 1030.0 + 22.0 * fw);
        vec2 s = rot2(-0.22) * (q - fc);
        float sz = 1.0 + 0.05 * fw;
        float shd = 1.0 - smoothstep(0.55 - 0.25 * fu, 1.0, length(s / (vec2(118.0 - 30.0 * fu, 26.0 - 8.0 * fu) * sz)));
        lin = mix(lin, shade, (0.85 - 0.45 * fu) * shd);
        vec2 fistC = vec2(815.0 - 40.0 * rel, 1046.0);
        float shf = 1.0 - smoothstep(0.4 + 0.3 * rel, 1.0, length((q - fistC) / vec2(85.0 + 30.0 * rel, 16.0 + 6.0 * rel)));
        lin = mix(lin, shade, 0.75 * (1.0 - 0.55 * rel) * shf);
        vec2 kc = vec2(590.0, 1000.0);
        float shk = 1.0 - smoothstep(0.35, 1.0, length((q - kc) / vec2(120.0, 26.0)));
        lin = mix(lin, shade, 0.70 * smoothstep(0.0, 0.3, Rk) * (1.0 - 0.3 * Rk) * shk);
    }

    // ---- ground: cracks and a broken ring of dust from the landing foot ----
    vec2 FL = vec2(FOOT.x, FOOT.y + 22.0);
    float grow = live * (1.0 - exp(-(f - 53.6) / 1.4));
    vec2 ck = cracks(q, FL, grow) * live * smoothstep(700.0, 780.0, q.y);
    lin = mix(lin, srgbToLinear(vec3(0.93, 0.93, 0.95)), 0.8 * ck.y);
    lin = mix(lin, ink, 0.92 * ck.x);
    {
        vec2 rg = (q - FL) * vec2(1.0, 2.3);
        float rr = 60.0 + 80.0 * sf - 1.6 * sf * sf;
        float band = exp(-pow((length(rg) - rr) / (18.0 + 6.0 * sf), 2.0));
        float nzr = smoothstep(0.30, 0.75, 0.5 + 0.5 * fbm(vec2(atan(rg.y, rg.x + 1e-4) * 3.0, sf * 0.15 + length(rg) * 0.01), 3));
        lin = mix(lin, srgbToLinear(vec3(0.84, 0.84, 0.87)), 0.75 * live * band * nzr * exp(-sf / 6.0) * smoothstep(700.0, 780.0, q.y) * step(sf, 20.0));
    }

    // ---- far ash: the step throws it outward ----
    vec2 kick = normalize(q - FL + vec2(0.0, 1e-3)) * 110.0 * (1.0 - exp(-sf / 5.0)) * exp(-length(q - FL) / 700.0);
    vec2 qa = q - kick + vec2(26.0 * sin(t * 0.8) + 40.0 * t, 0.0);
    lin = ashOver(lin, flakes(qa + 300.0, t, 120.0, 95.0, 3.0) * vec2(0.85, 1.0));

    // ================= figure =================
    torsoPose(f - 1.5);                      // the chest follows the hips by a frame and a half

    // ---- front leg: the thigh rises with the pelvis; the foot unweights, lifts toe-up and comes down a step forward ----
    vec2 pL = q;
    float wTop = 1.0 - smoothstep(520.0, 880.0, q.y);
    pL.y += pel * wTop;
    pL.x -= 0.5 * sh * wTop + 9.0 * lowAt(f - 1.0) * (1.0 - smoothstep(470.0, 900.0, q.y));
    // the knee comes up first (the thigh lifts from the hip), the shin swings at the lens (larger), the foot follows
    float ku = kneeUp(f);
    pL.y += 58.0 * ku * smoothstep(330.0, 610.0, pL.y);
    pL.y += 44.0 * fu * smoothstep(610.0, 860.0, pL.y);
    pL.x += 10.0 * ku * smoothstep(330.0, 610.0, pL.y);
    float wl = smoothstep(540.0, 660.0, pL.y);
    pL = stretch(pL, FKNEE, vec2(1.0 + 0.07 * ku + 0.05 * fw), wl);
    float toe = -0.24 * ramp(f, 49.8, 51.6) * (1.0 - ramp(f, 53.7, 54.3));   // toe up in the air, heel lands first
    pL = bend(pL, ANKLE, vec2(0.35, 1.0), toe + 0.05 * imp(f), 34.0);
    pL = stretch(pL, vec2(1215.0, 1045.0), vec2(1.0 + 0.035 * imp(f), 1.0 - 0.05 * imp(f)), smoothstep(840.0, 900.0, pL.y));
    {   // trouser hem swings late
        float wHem = smoothstep(640.0, 800.0, pL.y) * (1.0 - smoothstep(832.0, 850.0, pL.y));
        float a = 0.05 * jiggle(f, 54.6, 2.6, 4.5) - 0.05 * (footUp(f - 2.5) - fu) + 0.006 * sin(t * 4.3);
        pL = sway(pL, vec2(1180.0, 560.0), 280.0, a, wHem);
    }
    vec4 legf = paintLayer(L_LEGF, pL, e);

    // ---- body: chest on the torso pose; pelvis, kneeling thigh and back shoe on their own lifts ----
    float yW = q.y + 0.5 * (pel + T_LIFT * Rt);
    float wW = 1.0 - smoothstep(590.0, 745.0, yW);
    vec2 pLow;
    {
        float wp = ellipseMask(q, vec2(940.0, 715.0 - pel), vec2(250.0, 105.0), 140.0);
        float wk = ellipseMask(q, vec2(585.0, 945.0 - kne), vec2(140.0, 95.0), 110.0);
        float ws = ellipseMask(q, vec2(905.0, 875.0), vec2(62.0, 95.0), 70.0);
        float lift = pel * wp + kne * wk * (1.0 - wp);
        float heel = 18.0 * Rk * clamp((955.0 - q.y) / 130.0, 0.0, 1.0);
        lift = mix(lift, heel, ws);
        pLow = q + vec2(-0.6 * sh * wp, lift);
    }
    vec2 pB = mix(pLow, torsoInv(q), wW);
    pB = turn(pB, vec2(600.0, 965.0), 0.012 * L, (1.0 - smoothstep(690.0, 800.0, pB.x)) * smoothstep(610.0, 700.0, pB.y));
    pB = stretch(pB, vec2(960.0, 480.0), vec2(1.0 + 0.022 * br, 1.0 + 0.016 * br), ellipseMask(pB, vec2(960.0, 470.0), vec2(190.0, 150.0), 90.0));
    {   // hood sides trail the head; torn knee cloth flutters and drags on the rise
        float hoodLag = bowAt(f - 3.0) - bow;
        float wHood = ellipseMask(pB, vec2(950.0, 250.0), vec2(190.0, 150.0), 60.0) * (1.0 - smoothstep(330.0, 380.0, pB.y));
        pB = sway(pB, vec2(950.0, 380.0), 240.0, 0.10 * hoodLag + 0.006 * sin(t * 3.3 + pB.x * 0.01), wHood);
        pB.y += 5.0 * wHood * breath2(f - 3.0) * step(56.0, f);      // the scarf rides the breath, late
        float wT = ellipseMask(pB, vec2(610.0, 790.0), vec2(75.0, 55.0), 40.0);
        pB += wT * (3.5 * vec2(fbm(vec2(pB.x * 0.03 + t * 3.0, pB.y * 0.03), 2), fbm(vec2(pB.y * 0.03 - t * 2.6, pB.x * 0.03 + 5.0), 2))
                    - vec2(0.0, 20.0 * (riseAt(f - 1.0) - riseAt(f - 5.0))));
    }
    vec4 body = paintLayer(L_BODY, pB, e);
    {   // under-paint where the fist was (skin-coloured, under the arm layer): once the fist leaves it, it is ground
        vec3 bs = linearToSrgb(body.rgb);
        float skinish = smoothstep(0.10, 0.20, bs.r - bs.b) * smoothstep(0.45, 0.60, bs.r) * (1.0 - smoothstep(0.25, 0.40, bs.r - bs.g));
        float zone = max(ellipseMask(pB, vec2(815.0, 1000.0), vec2(105.0, 95.0), 30.0), ellipseMask(q, vec2(815.0, 1010.0), vec2(105.0, 90.0), 30.0));
        body.a *= 1.0 - max(boxMask(pB, vec2(754.0, 985.0), vec2(900.0, 1075.0), 30.0), skinish * zone);
    }

    // ---- planted arm: two-bone IK from the shoulder (which the torso carries) to the wrist target: the fist stays on
    // the ground while he pushes, then leaves it and hangs, dragging behind the rise and swinging after the step ----
    vec2 S1 = torsoFwd(SG0) + vec2(1.5 * sin(f * 2.9), 0.0) * (bump(f, 17.0, 9.0) + bump(f, 40.0, 6.0));
    float L1 = length(SG0 - EG0), L2 = length(EG0 - WG);
    float sw = 0.06 * rel - 0.05 * (shiftAt(f - 3.0) / 18.0) * rel + 0.07 * jiggle(f, 48.3, 1.4, 3.0) + 0.06 * jiggle(f, 54.4, 1.7, 3.2)
             + (0.014 * breath2(f - 3.0) + 0.020 * (valueNoise(vec2(f * 0.13, 3.0)) - 0.5) + 0.0008 * (shiftAt(f - 2.5) - shiftAt(f))) * step(56.0, f);
    float drag = 0.05 * (riseAt(f - 1.5) - riseAt(f - 5.0)) + 0.02 + 0.01 * imp(f - 1.0);
    vec2 hangW = S1 + rot2(sw) * (WG - SG0) * (1.0 - drag);
    vec2 W1 = mix(WG, hangW, rel);
    vec2 v = W1 - S1;
    float d = clamp(length(v), 60.0, L1 + L2 - 0.2);
    float alpha = acos(clamp((L1 * L1 + d * d - L2 * L2) / (2.0 * L1 * d), -1.0, 1.0));
    float aU = ang2(v) + alpha;                                     // the elbow breaks outward (image left)
    vec2 E1 = S1 + L1 * vec2(cos(aU), sin(aU));
    vec2 W1c = S1 + d * normalize(v);
    float a1 = aU - ang2(EG0 - SG0);
    float a2 = ang2(W1c - E1) - ang2(WG - EG0) - a1;
    vec2 pG = turn(q - (S1 - SG0), SG0, a1, 1.0);
    pG = bend(pG, EG0, WG - EG0, a2, 70.0);
    float aWg = 0.16 * rel + 0.10 * jiggle(f, 48.8, 1.8, 3.5) + 0.08 * jiggle(f, 55.0, 2.0, 4.0);
    pG = bend(pG, WG, vec2(0.1, 1.0), aWg, 30.0);
    pG = stretch(pG, vec2(812.0, 1048.0), vec2(1.0 + 0.03 * clamp(L, 0.0, 1.2), 1.0 - 0.025 * clamp(L, 0.0, 1.2)), smoothstep(940.0, 985.0, pG.y) * (1.0 - rel));
    {   // shoulder tatters flutter and drag
        // tatters flutter as whole strips about where they hang from the sleeve (no loose shards), in the ash wind
        float wT = ellipseMask(pG, vec2(648.0, 400.0), vec2(58.0, 135.0), 40.0) * (1.0 - smoothstep(668.0, 700.0, pG.x));
        float gust = 0.6 + 0.4 * sin(t * 1.9 + 0.7);
        float aT = -0.06 * gust - 0.05 * gust * sin(t * 7.3 + pG.y * 0.03) - 0.10 * (riseAt(f - 1.5) - riseAt(f - 6.0)) + 0.06 * jiggle(f, 54.5, 2.4, 4.0);
        pG = sway(pG, vec2(690.0, pG.y - 10.0), 60.0, aT, wT);
    }
    vec4 armg = paintLayer(L_ARMG, pG, e);
    {   // the elbow bend folds far-away paint into stray shards beside the arm: keep only what lies on the posed bones
        vec2 Wd = W1c + normalize(W1c - E1) * 95.0;
        float dU = h1Seg(q, S1 + vec2(0.0, -40.0), E1) - 128.0;
        float dF = h1Seg(q, E1, Wd) - 100.0;
        armg.a *= 1.0 - smoothstep(-12.0, 4.0, min(dU, dF));
    }

    // ---- knee arm: rides the torso; limp while low, clenches on 36, cocks during the rise, whips on the step,
    // then hangs tense and sways on its own slower clock ----
    float Lk = lowAt(f - 1.5), Lf = lowAt(f - 4.0);
    float cock = ramp(f, 41.0, 49.0) * (1.0 - ramp(f, 52.6, 54.4));
    float post = step(56.0, f);
    float aS = -0.20 * Lk + 0.05 * cock - 0.05 * imp(f) + 0.03 * (riseAt(f - 4.0) - riseAt(f - 1.0)) + 0.035 * breath2(f - 1.0) * post;
    float aE = 0.17 * Lf + 0.05 * sin(f * 0.31 + 1.0) * (1.0 - lit) - 0.30 * cock + 0.16 * jiggle(f, 54.2, 2.8, 4.5) + (0.045 * breath2(f - 2.5) + 0.05 * (valueNoise(vec2(f * 0.11, 9.0)) - 0.5)) * post;
    float limp = 1.0 - snap(f, 35.5, 4.0);
    float aW = 0.24 * limp + 0.06 * sin(f * 0.27) * limp - 0.12 * cock + 0.10 * jiggle(f, 54.8, 3.0, 4.5) + (0.035 * breath2(f - 4.0) + 0.06 * (valueNoise(vec2(f * 0.17, 4.0)) - 0.5)) * post;
    vec2 pK = torsoInv(q);
    pK = turn(pK, SK, aS, 1.0);
    pK = bend(pK, EK, WK - EK, aE, 44.0);
    pK = bend(pK, WK, vec2(0.15, 1.0), aW, 26.0);
    float clench = 0.04 * bump(f, 36.0, 5.0) + 0.03 * bump(f, 61.0, 6.0);
    pK = stretch(pK, vec2(1318.0, 610.0), vec2(1.0 - 0.05 * limp + clench), smoothstep(555.0, 585.0, pK.y));
    {
        float wT = max(ellipseMask(pK, vec2(1212.0, 462.0), vec2(48.0, 36.0), 24.0), ellipseMask(pK, vec2(1312.0, 425.0), vec2(34.0, 44.0), 24.0));
        pK = sway(pK, vec2(1235.0, 370.0), 120.0, (0.05 + 0.07 * (0.6 + 0.4 * sin(t * 1.9 + 0.7))) * sin(t * 5.1 + pK.x * 0.05) + 0.25 * (lowAt(f - 6.0) - Lk) + 0.20 * (riseAt(f - 6.0) - riseAt(f - 1.5)), wT);
    }
    vec4 armk = paintLayer(L_ARMK, pK, e);

    // ---- head: hangs, eyes lead it up, the neck stretches as he stands; jaw works; hair drags and trails ----
    vec2 pH = torsoInv(q);
    pH.y -= 15.0 * bow - 8.0 * R;
    pH = turn(pH, NECK, -0.055 * bow + 0.012 * sin(f * 0.23) + 0.02 * jiggle(f, 55.0, 2.0, 4.0), 1.0);
    pH = stretch(pH, NECK, vec2(1.0, 1.0 - 0.055 * bow), 1.0);
    pH = slide(pH, vec2(940.0, 262.0), vec2(88.0, 100.0), vec2(-2.0, 10.0) * bow + vec2(-5.0, 0.0) * bump(f, 58.0, 12.0));
    {
        float hl = bowAt(f - 4.0) - bow;
        float wHair = 1.0 - smoothstep(150.0, 205.0, pH.y);
        float gust = 0.6 + 0.4 * sin(t * 1.9);
        pH.y -= wHair * 0.30 * T_LIFT * (riseAt(f - 1.5) - riseAt(f - 5.5));
        pH = sway(pH, vec2(945.0, 215.0), 170.0, 0.22 * hl + 0.030 * gust * sin(t * 6.1 + pH.x * 0.045) + 0.06 * jiggle(f, 55.5, 3.0, 4.0), wHair);
    }
    vec2 pHr = pH;                           // the face as slid: irises, lids and glints are drawn here
    vec2 look = vec2(-1.5, 3.2) * (1.0 - ramp(f, 39.5, 42.0)) + vec2(0.5, 2.4) * bump(f, 54.0, 7.0) + vec2(-1.2, 0.0) * bump(f, 58.0, 12.0);
    pH = slide(pH, EYE_L, vec2(17.0, 11.0), look);
    pH = slide(pH, EYE_R, vec2(17.0, 11.0), look);
    float jawO = 1.0 + 0.22 * max(breath(f + 2.0), 0.0) * bump(f, 38.0, 15.0) + 0.55 * imp(f) + 0.10 * jiggle(f, 56.0, 2.0, 5.0)
               + 0.16 * max(breath2(f + 1.5), 0.0) * step(57.0, f) - 0.12 * ramp(f, 42.0, 45.0) * (1.0 - ramp(f, 50.0, 53.0));
    pH = jaw(pH, MOUTH, vec2(26.0, 8.0), jawO);
    vec4 head = paintLayer(L_HEAD, pH, e);
    {   // the traced hair is mottled (many near-equal pinks): repaint it as cel paint, base + shadow + highlight
        vec3 hs = linearToSrgb(head.rgb);
        float pink = smoothstep(0.17, 0.22, hs.r - hs.g) * smoothstep(0.60, 0.68, hs.r) * smoothstep(0.36, 0.42, hs.g)
                   * (1.0 - smoothstep(205.0, 222.0, pHr.y));
        vec3 cel = mix(vec3(0.745, 0.445, 0.450), vec3(0.843, 0.573, 0.557), smoothstep(0.49, 0.51, hs.g));
        cel = mix(cel, vec3(0.930, 0.735, 0.640), smoothstep(0.69, 0.71, hs.g));
        head.rgb = mix(head.rgb, srgbToLinear(cel), pink);
    }
    {   // irises redrawn (the trace loses their brown), following the look; lids: a squint while he strains, blinks
        float open = min(blinkOpen(f, 38.0), blinkOpen(f, 64.4));
        open = min(open, 1.0 - 0.28 * ramp(f, 41.0, 44.0) * (1.0 - ramp(f, 50.0, 53.0)) - 0.35 * imp(f) * 1.4);
        vec2 lmL = lidMask(pHr, EYE_L, vec2(25.0, 13.0), open, e);
        vec2 lmR = lidMask(pHr, EYE_R, vec2(25.0, 13.0), open, e);
        vec2 iL = pHr - (vec2(898.0, 228.5) + look), iR = pHr - (vec2(984.0, 228.5) + look);
        float cL = step(223.4 + 0.31 * (pHr.x - 898.0), pHr.y) * (1.0 - lmL.x), cR = step(222.0 - 0.31 * (pHr.x - 984.0), pHr.y) * (1.0 - lmR.x);
        vec4 a = celShape(length(iL) - 5.5, vec3(0.50, 0.32, 0.25), vec3(0.12, 0.10, 0.10), 1.3, e);
        vec4 b = celShape(length(iR) - 5.5, vec3(0.50, 0.32, 0.25), vec3(0.12, 0.10, 0.10), 1.3, e);
        a.a *= cL; b.a *= cR;
        head.rgb = over(head.rgb, a); head.rgb = over(head.rgb, b);
        float pu = max(cL * (1.0 - smoothstep(1.5, 2.3, length(iL))), cR * (1.0 - smoothstep(1.5, 2.3, length(iR))));
        head.rgb = mix(head.rgb, srgbToLinear(vec3(0.12, 0.10, 0.10)), pu);
        vec3 skin = paintLayer(L_HEAD, vec2(910.0, 274.0), e).rgb;
        head.rgb = mix(head.rgb, skin, max(lmL.x, lmR.x));
        head.rgb = mix(head.rgb, srgbToLinear(vec3(0.12, 0.10, 0.11)), max(lmL.y, lmR.y));
    }

    // ---- composite: a pale shape with a ghost of the drawing before 36, the drawing after ----
    vec3 pale = srgbToLinear(vec3(0.70, 0.70, 0.755));
    vec3 art = pale;
    art = mix(art, legf.rgb, legf.a);
    art = mix(art, body.rgb, body.a);
    art = mix(art, armg.rgb, armg.a);
    art = mix(art, armk.rgb, armk.a);
    art = mix(art, head.rgb, head.a);
    float A = 1.0 - (1.0 - legf.a) * (1.0 - body.a) * (1.0 - armg.a) * (1.0 - armk.a) * (1.0 - head.a);
    float ghost = 0.20 + 0.16 * ramp(f, 22.0, 36.0);
    vec3 sil = mix(pale, vec3(luminance(art)) * 0.5 + pale * 0.5, ghost * 2.0);
    float appear = ramp(f, 4.0, 22.0);
    lin = mix(lin, mix(mix(vec3(0.86), sil, appear), art, lit), A);
    // eyes: glint when the colour lands
    vec2 e1 = pHr - EYE_L, e2 = pHr - EYE_R;
    float gl = 0.0;
    gl += exp(-abs(e1.y) / 1.6) * exp(-abs(e1.x) / 42.0) + exp(-abs(e1.x) / 1.6) * exp(-abs(e1.y) / 20.0) + 1.5 * exp(-dot(e1, e1) / 30.0);
    gl += exp(-abs(e2.y) / 1.6) * exp(-abs(e2.x) / 42.0) + exp(-abs(e2.x) / 1.6) * exp(-abs(e2.y) / 20.0) + 1.5 * exp(-dot(e2, e2) / 30.0);
    lin += vec3(1.0, 0.96, 0.9) * gl * lit * exp(-max(f - 36.0, 0.0) / 2.2) * 1.6 * head.a;

    // ---- grit falling off the fist as it leaves the ground ----
    for (int i = 0; i < 7; i++) {
        float fi = float(i);
        float s0 = f - 46.5 - 0.6 * hash11(fi * 3.1);
        if (s0 < 0.0 || s0 > 9.0) continue;
        vec2 gp = vec2(770.0 + 70.0 * hash11(fi * 1.7 + 0.4) - 40.0 * rel, 1040.0 - 120.0 * Rt * 0.9 + 0.5 * s0 * s0 * 2.2 + 6.0 * s0);
        gp.y = min(gp.y, 1048.0 + 8.0 * hash11(fi));
        float gs = 2.5 + 3.0 * hash11(fi * 5.5);
        float gd = length((q - gp) * vec2(1.0, 1.3)) - gs;
        lin = mix(lin, srgbToLinear(vec3(0.45, 0.45, 0.48)), lit * (1.0 - smoothstep(-1.0, 1.0, gd)) * (1.0 - smoothstep(6.0, 9.0, s0)));
    }

    // ---- dust skirt and rock chips from the step ----
    vec2 dq = q - vec2(FL.x, FL.y - 10.0);
    float spread = 140.0 + 620.0 * (1.0 - exp(-sf / 7.0));
    float hgt = 40.0 + 170.0 * (1.0 - exp(-sf / 9.0));
    float puff = exp(-pow(dq.x / spread, 2.0) * 1.6) * (1.0 - smoothstep(0.0, 1.0, -dq.y / hgt)) * step(dq.y, 40.0);
    float nz = 0.5 + 0.5 * fbm(vec2(q.x * 0.011 - sign(dq.x) * sf * 0.035, q.y * 0.018 + sf * 0.03), 4);
    float rim = smoothstep(0.25, 1.0, abs(dq.x) / spread + 0.45);
    float dust = live * puff * smoothstep(0.18, 0.60, nz * (0.6 + 0.6 * rim)) * exp(-sf / 13.0) * (1.0 - exp(-sf / 1.2));
    lin = mix(lin, srgbToLinear(vec3(0.83, 0.83, 0.86)), 0.85 * dust);
    for (int i = 0; i < 16; i++) {
        float fi = float(i);
        float h1 = hash11(fi * 5.3 + 2.0), h2 = hash11(fi * 2.9 + 7.0), h3 = hash11(fi * 8.1 + 1.0);
        float side = hash11(fi * 1.7) < 0.5 ? -1.0 : 1.0;
        vec2 vel = vec2(side * (5.0 + 16.0 * h1), -(8.0 + 17.0 * h2));
        float gy = FL.y + 8.0 + 40.0 * (h3 - 0.5);
        vec2 cp = FL + vec2(side * (70.0 + 80.0 * hash11(fi * 4.4)), -4.0) + vel * sf + vec2(0.0, 1.1 * sf * sf);
        float landed = step(gy, cp.y);
        cp.y = min(cp.y, gy);
        float spin = landed > 0.5 ? 0.0 : sf * (0.4 + 0.6 * h1) * side;
        vec2 o = rot2(spin + fi * 1.3) * (q - cp);
        float sz = 4.0 + 18.0 * h3 * h3;
        float dd = -1e3;
        for (int k = 0; k < 5; k++) {
            float ak = float(k) * 1.2566 + 0.5 * (hash11(fi * 11.0 + float(k)) - 0.5);
            dd = max(dd, dot(o, vec2(cos(ak), sin(ak))) - sz * (0.75 + 0.35 * hash11(fi * 7.0 + float(k) * 1.9)));
        }
        vec3 fillc = mix(vec3(0.66, 0.66, 0.69), vec3(0.44, 0.44, 0.48), step(0.0, o.y + 0.3 * o.x));
        vec4 cs = celShape(dd, fillc, vec3(0.13, 0.12, 0.15), 1.4, e);
        float a = live * step(1.0, sf) * (1.0 - smoothstep(12.0, 17.0, sf));
        lin = over(lin, vec4(cs.rgb, cs.a * a));
    }

    // ---- near ash in front of him ----
    vec2 qn = (q - 1.4 * kick) * 0.8 + vec2(77.0 + 70.0 * t, 77.0);
    lin = ashOver(lin, flakes(qn, t, 210.0, 150.0, 11.0));
    lin = ashOver(lin, flakes(qa + 900.0, t, 160.0, 120.0, 23.0));

    // ---- white: the open, the fog before colour, the colour hit ----
    float fog = (1.0 - lit) * mix(0.42, 0.20, ramp(f, 12.0, 36.0));
    lin = mix(lin, white, fog);
    lin = mix(lin, white, 1.0 - ramp(f, 0.0, 16.0));
    lin = mix(lin, white, 0.85 * step(36.0, f) * exp(-max(f - 36.0, 0.0) / 0.8));
    // the step: one inverted impact frame (dark becomes white, light becomes ink)
    float hit = step(53.95, f) * (1.0 - step(54.9, f));
    vec3 inv = mix(ink, vec3(0.95), step(luminance(lin), 0.16));
    lin = mix(lin, inv, hit);
    return lin;
}
