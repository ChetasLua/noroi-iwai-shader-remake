// h2 p2: Yuji vs Sukuna, four blows on f0, 9, 18, 27 (36 frames, f fractional at 30 fps sampling).
// Each blow: Yuji coils (hips first, then chest, then the arm) and snaps the punch out exactly on the beat; the fist
// lands on Sukuna's raised forearm, which gives and springs back. Both bodies recoil apart with their own weight
// and come back in. Blow 3 Sukuna counters (pushes back, Yuji is knocked further). Blow 4 they lock and grind.
// Camera: wide, close on Yuji, close on Sukuna, tight on the fists (cuts on the beats), shake on every hit.
// Rig and acting plan: ../RIG.md.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.25

const vec2 HIT = vec2(1045.0, 500.0);

// ---- Yuji (left, 3/4 profile facing right) ----
const vec2 Y_HIP   = vec2(230.0, 1060.0);
const vec2 Y_WAIST = vec2(330.0, 770.0);
const vec2 Y_NECK  = vec2(470.0, 505.0);
const vec2 Y_SH    = vec2(535.0, 585.0);
const vec2 Y_EL    = vec2(760.0, 540.0);
const vec2 Y_FIST  = vec2(975.0, 505.0);
const vec2 Y_BFW   = vec2(140.0, 812.0);      // back fist: wrist (cuff) pivot
const vec2 Y_EYE   = vec2(548.0, 358.0);
const vec2 Y_MOUTH = vec2(548.0, 455.0);
const vec2 Y_HAIR  = vec2(440.0, 300.0);
// ---- Sukuna (right, 3/4 profile facing left) ----
const vec2 S_HIP   = vec2(1560.0, 1080.0);
const vec2 S_WAIST = vec2(1500.0, 800.0);
const vec2 S_NECK  = vec2(1495.0, 455.0);
const vec2 S_EL    = vec2(1085.0, 630.0);
const vec2 S_WR    = vec2(1190.0, 285.0);
const vec2 S_CW    = vec2(1890.0, 735.0);     // claw wrist (in the sleeve)
const vec2 S_KN    = vec2(1775.0, 690.0);     // claw knuckles
const vec2 S_EYE   = vec2(1420.0, 302.0);
const vec2 S_MOUTH = vec2(1445.0, 388.0);
const vec2 S_HAIR  = vec2(1470.0, 245.0);

// ------------------------------------------------------------------ timing (every pose is a function of time)
// One blow (tb = frames since the beat): contact on the beat, held tb 0..3 (fist pressed on the forearm, the forearm
// gives); recoil tb 3..4.5 (torso thrown back, head snaps, the arm bounces off with the elbow bending), settles
// over 4-6 frames; wind-up tb 4.4..7.2 (hips and shoulder back, elbow cocked); a 2-frame smear into the next contact.
// Blow 4 does not release: they lock and grind to the end.
float tbOf(float f) { return f - 9.0 * floor(f / 9.0); }
int kOf(float f) { return int(clamp(floor(f / 9.0), 0.0, 3.0)); }
float hitP(float f) { return f < 0.0 ? 0.0 : exp(-tbOf(f) / 1.1); }
float holdOf(float f) { return (kOf(f) == 3 && f >= 27.0) ? 1.0 : 1.0 - smoothstep(2.6, 3.6, tbOf(f)); }
float smearOf(float f) { if (kOf(f) == 3 && f >= 27.0) return 0.0; float x = clamp((tbOf(f) - 7.2) / 1.8, 0.0, 1.0); return x * x; }
float contactOf(float f) { return clamp(holdOf(f) + smearOf(f), 0.0, 1.0); }
float recOf(float f) {
    if (kOf(f) == 3 && f >= 27.0) return 0.0;
    float tb = tbOf(f);
    return smoothstep(2.6, 4.2, tb) * (1.0 - smoothstep(4.6, 8.6, tb));
}
float windOf(float f) {
    if (kOf(f) == 3 && f >= 27.0) return 0.0;
    float tb = tbOf(f);
    return smoothstep(4.4, 7.0, tb) * (1.0 - smoothstep(7.2, 8.5, tb));
}
float bounceOf(float f) { if (kOf(f) == 3 && f >= 27.0) return 0.0; return bump(tbOf(f), 2.8, 3.2); }   // arm bounces off
float kiai(float f) { return windOf(f) + 0.6 * bounceOf(f); }                                         // yells as he coils
float laughEnv(float f) { return ramp(f, 10.5, 12.5) * (1.0 - ramp(f, 16.0, 18.5)) + 0.6 * ramp(f, 29.0, 31.0); }
float grind(float f) { return ramp(f, 28.0, 31.0); }

// Sukuna takes each hit through the forearm: pressed back while the fist is on it, springs back on release.
float giveOf(float f) {
    int k = kOf(f);
    float g = k == 0 ? 0.06 : (k == 1 ? 0.09 : (k == 2 ? 0.03 : 0.12));
    float tb = tbOf(f);
    float press = smoothstep(0.0, 0.9, tb) * holdOf(f);
    float rel = (kOf(f) == 3 && f >= 27.0) ? 0.0 : jiggle(tb, 3.0, 2.4, 4.0);
    return f < 0.0 ? 0.0 : g * (press + 0.7 * rel);
}
float sGuard(float f) {                                  // forearm turn at the elbow (+ = pushed back, clockwise)
    float a = giveOf(f);
    a -= 0.05 * ramp(f, 18.0, 20.0) * (1.0 - ramp(f, 24.0, 27.0));          // blow 3: drives back into Yuji
    a -= 0.025 * windOf(f + 0.5);                                           // braces as the fist comes
    a += 0.010 * sin(6.2831853 * f / 0.9) * grind(f);                       // grinding tremble
    return a;
}
float sRecX(float f) {                                   // Sukuna's body, pushed by the hit (blow 3: he pushes INTO it)
    int k = kOf(f);
    float s = k == 0 ? 16.0 : (k == 1 ? 26.0 : (k == 2 ? -14.0 : 12.0));
    float tb = tbOf(f);
    float push = (kOf(f) == 3 && f >= 27.0) ? smoothstep(0.0, 1.5, tb) : smoothstep(0.0, 1.2, tb) * (1.0 - smoothstep(3.2, 7.5, tb));
    return f < 0.0 ? 0.0 : s * push;
}
vec3 sRoot(float f) {
    float L = laughEnv(f);
    float idle = sin(6.2831853 * f / 23.0 + 1.0) + 0.4 * sin(6.2831853 * f / 9.7);
    float r = sRecX(f);
    float dx = r + 5.0 * idle - 5.0 * grind(f);
    float dy = 3.0 * idle + 3.5 * L * sin(6.2831853 * f / 3.1) - 0.15 * abs(r);
    float ln = 0.0012 * r + 0.004 * idle - 0.012 * L - 0.008 * grind(f);
    return vec3(dx, dy, ln);
}
// where the hit lands on the forearm (reference px): the art's contact point, carried by Sukuna's give
const vec2 CONTACT = vec2(1050.0, 492.0);
float followX(float f) { return sRoot(f).x + 118.0 * sGuard(f); }
vec2 hitPos(float f) { return CONTACT + vec2(followX(f), sRoot(f).y); }

// Yuji whole-body: x, y offset and lean (+ = clockwise = forward). On contact he is pressed in against the forearm.
const float LUNGE = 18.0;
vec3 yRoot(float f) {
    int k = kOf(f);
    float R = k == 0 ? 50.0 : (k == 1 ? 64.0 : (k == 2 ? 92.0 : 0.0));
    float c = contactOf(f + 0.6), r = recOf(f), w = windOf(f + 1.0), h = hitP(f);       // hips lead
    float br = sin(6.2831853 * f / 11.0 + 0.4);
    float dx = (LUNGE + followX(f)) * c - R * r - 34.0 * w + 4.0 * grind(f);
    float dy = 16.0 * w - 9.0 * r + 3.0 * br + 7.0 * h * c;
    float ln = -0.05 * w - 0.045 * r + 0.008 * grind(f);
    return vec3(dx, dy, ln);
}
float yChest(float f) { return -0.07 * windOf(f + 0.5) - 0.05 * recOf(f - 1.0) + 0.006 * sin(f * 0.57); }
float yHeadA(float f) { return 0.05 * hitP(f) * contactOf(f) - 0.11 * recOf(f) - 0.04 * windOf(f) - 0.03 * kiai(f) + 0.012 * sin(f * 0.43 + 1.0); }

float sChest(float f) { return 0.0011 * sRecX(f - 1.5) + 0.006 * sin(f * 0.31 + 2.0) - 0.02 * laughEnv(f - 1.0) * (0.6 + 0.4 * sin(6.2831853 * f / 3.1)); }
float sHeadA(float f) {
    float L = laughEnv(f);
    return 0.0035 * sRecX(f) + 0.04 * hitP(f) - 0.05 * L - 0.02 * L * sin(6.2831853 * f / 3.1) - 0.03 * ramp(f, 18.5, 22.0) * (1.0 - ramp(f, 26.0, 29.0));
}
// Sukuna's forearm source position for screen point q (used twice: behind Yuji, and over his fist at the contact)
vec2 sArmSrc(vec2 q, float f) {
    vec3 R = sRoot(f);
    vec2 sp = S_HIP + rot2(-R.z) * (q - R.xy - S_HIP);
    vec2 sc = bend(sp, S_WAIST, vec2(-0.15, -1.0), sChest(f), 160.0);
    vec2 p = turn(sc, S_EL, sGuard(f), 1.0);
    p = bend(p, S_WR, vec2(0.25, -1.0), 0.6 * (sGuard(f - 1.5) - sGuard(f)) - 0.05 * ramp(f, 19.0, 22.0) * (1.0 - ramp(f, 25.0, 28.0)), 24.0);
    // the forearm squashes where the fist presses (pushed in at the contact, a little fatter around it)
    float sq = holdOf(f) * (0.06 + 0.05 * hitP(f));
    p = stretch(p, CONTACT + vec2(40.0, 0.0), vec2(1.0 - sq, 1.0 + 0.5 * sq), ellipseMask(p, CONTACT + vec2(30.0, 0.0), vec2(70.0, 90.0), 50.0));
    return p;
}

// a drawn eyelid closing over a traced eye: flat cel skin (the layer's own colour) down to one lash line
vec3 lid(vec3 col, vec2 p, vec2 c, vec2 r, float tilt, float open, vec3 skin, vec3 ink, float e) {
    if (open > 0.98) return col;
    vec2 u = (rot2(-tilt) * (p - c)) / r;
    float ax = abs(u.x);
    if (ax > 1.25 || abs(u.y) > 1.8) return col;
    float arch = sqrt(max(1.0 - min(ax, 1.0) * min(ax, 1.0), 0.0));
    float top = -1.05 * arch - 0.35;
    float yl = mix(0.75 * arch, top + 0.3, clamp(open, 0.0, 1.0));
    float px = e / r.y;
    float amt = 1.0 - smoothstep(0.9, 0.98, open);
    float side = 1.0 - smoothstep(1.0, 1.2, ax);
    float cover = (1.0 - smoothstep(yl - px, yl + px, u.y)) * smoothstep(top - px, top + px, u.y) * side * amt;
    col = mix(col, skin, cover);
    float w = (0.12 + 0.10 * (1.0 - open)) * (0.5 + 0.5 * arch);
    float ln = (1.0 - smoothstep(w - px, w + px, abs(u.y - yl))) * (1.0 - smoothstep(0.95, 1.12, ax)) * amt;
    return mix(col, ink, ln);
}

float starR(vec2 d, float R, float seed) {
    float a = (abs(d.x) + abs(d.y) > 1e-4) ? atan(d.y, d.x) : 0.0;
    float n = 13.0;
    float kk = (a / 6.28318 + 0.5) * n + seed;
    float id = mod(floor(kk), n);
    float fr = abs(fract(kk) - 0.5) * 2.0;
    float len = 0.35 + 0.65 * hash11(id * 1.37 + seed * 9.1);
    return R * (0.20 + 0.80 * len * pow(1.0 - fr, 2.4));
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float tb = tbOf(f);
    float hit = floor(f / 9.0);
    float k9 = tb / 9.0;
    int K = kOf(f);
    vec2 HP = hitPos(f);
    bool impact = f >= 0.0 && tb < 0.9;                  // the impact frame: 1-2 output frames per blow

    // ---- camera: a new framing on every blow, a slow push, kicked by each hit (it does NOT follow the figures) ----
    vec2 c; float vh;
    if (K == 0)      { c = vec2(960.0, 540.0); vh = 965.0; }
    else if (K == 1) { c = vec2(mix(640.0, 610.0, k9), 445.0); vh = 640.0; }
    else if (K == 2) { c = vec2(mix(1290.0, 1320.0, k9), 420.0); vh = 640.0; }
    else             { c = vec2(1050.0, mix(500.0, 488.0, k9)); vh = 540.0; }
    vh *= (1.0 - 0.06 * exp(-tb / 1.3)) * mix(1.0, 0.97, k9);
    float amp = (K == 0 ? 18.0 : 24.0) * exp(-max(tb - 0.9, 0.0) / 0.9) * step(0.9, tb) + 4.0 * grind(f);
    c += amp * (vh / 965.0 + 0.3) * vec2(cos(f * 7.3 + hit), sin(f * 5.1 + 1.0));
    float roll = 0.02 * exp(-tb / 1.6) * (mod(hit, 2.0) < 0.5 ? 1.0 : -1.0) * step(0.5, hit) + 0.004 * sin(f * 0.4);
    vec2 half_ = vec2(vh * 8.0 / 9.0, vh * 0.5) + 2.0 + abs(roll) * vh;
    c = clamp(c, half_, REF_SIZE - half_);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    // ---- the fire: licks upward and flickers on its own; a heat ring and a blast blow out from every hit ----
    vec2 dh = q - HP;
    float rr = length(dh);
    vec2 dn = rr > 1.0 ? dh / rr : vec2(0.0);
    float burst = f < 0.0 ? 0.0 : exp(-tb / 0.9);
    vec2 wq = q * vec2(0.0045, 0.0030);
    vec2 warp = vec2(fbm(wq + vec2(0.0, -t * 3.2), 3), fbm(wq + vec2(7.0, -t * 3.6), 3)) - 0.5;
    vec2 qb = q + vec2(26.0, 44.0) * warp;
    qb.y += 16.0 * sin(q.x * 0.011 + t * 9.0 + 3.0 * warp.x) + 10.0 * sin(q.x * 0.023 - t * 13.0);   // tongues lick and waver
    float ring = f < 0.0 ? 0.0 : sin(rr * 0.045 - tb * 5.0) * exp(-abs(rr - 160.0 * tb - 40.0) / 90.0) * exp(-tb / 3.0);
    qb -= dn * (70.0 * exp(-tb / 2.0) * step(0.0, f) * exp(-rr / 700.0) + 14.0 * ring);
    qb = clamp(qb, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    // the paint under the two moving arms is only a blur: show the fire from beside it instead
    {
        vec2 a0 = vec2(540.0, 590.0), a1 = vec2(1045.0, 490.0);
        vec2 ba = a1 - a0;
        float hY = clamp(dot(qb - a0, ba) / dot(ba, ba), 0.0, 1.0);
        float mY = (1.0 - smoothstep(118.0, 150.0, length(qb - a0 - ba * hY))) * (1.0 - smoothstep(1040.0, 1075.0, qb.x));
        if (mY > 0.0) lin = mix(lin, paintLayer(L_BG, clamp(qb + vec2(-200.0 * hY, 330.0), vec2(0.5), REF_SIZE - 0.5), e).rgb, mY);
        float mS = boxMask(qb, vec2(1050.0, 150.0), vec2(1290.0, 640.0), 60.0) * (1.0 - smoothstep(1240.0, 1300.0, qb.x + 0.4 * (qb.y - 300.0)));
        if (mS > 0.0) lin = mix(lin, paintLayer(L_BG, clamp(qb + vec2(-230.0, 0.0), vec2(0.5), REF_SIZE - 0.5), e).rgb, mS);
    }
    float flick = fbm(vec2(q.x * 0.004, q.y * 0.003 + t * 4.0), 2);
    lin *= 0.86 + 0.32 * flick + 0.08 * sin(t * 23.0 + q.x * 0.01);
    lin *= 1.0 + 0.25 * ring;
    float ang = rr > 1e-3 ? atan(dh.y, dh.x) : 0.0;
    float ray = step(0.52, hash11(floor((ang + 3.14159) * 34.0) + hit * 13.0 + floor(tb) * 5.0));
    float rayFade = smoothstep(120.0, 420.0 + 300.0 * tb, rr);
    lin = mix(lin, vec3(1.0, 0.97, 0.9), 0.75 * exp(-max(tb - 0.9, 0.0) / 0.7) * step(0.9, tb) * ray * rayFade);
    lin += srgbToLinear(vec3(1.0, 0.75, 0.3)) * 0.5 * burst * exp(-rr / 300.0);

    vec3 INK = srgbToLinear(vec3(0.086, 0.078, 0.07));
    vec3 rimC = srgbToLinear(vec3(1.0, 0.52, 0.12)) * (0.20 + 0.08 * sin(t * 19.0));     // the fire behind them
    vec3 hotC = srgbToLinear(vec3(1.0, 0.86, 0.6));
    float lit = exp(-max(tb - 0.9, 0.0) / 1.2) * step(0.9, tb) * step(0.0, f);           // light pulse after the impact frame
    float aS = 0.0, aY = 0.0, aYi = 0.0;

    // =========================================================== SUKUNA (behind)
    {
        vec3 R = sRoot(f);
        vec2 sp = S_HIP + rot2(-R.z) * (q - R.xy - S_HIP);                         // whole body
        vec2 sc = bend(sp, S_WAIST, vec2(-0.15, -1.0), sChest(f), 160.0);          // chest over the waist
        vec4 su = vec4(0.0);

        // forearm guard: rides the chest, gives at the elbow under the fist, the fist tips at the wrist late
        {
            vec4 a = paintLayer(L_SARM, sArmSrc(q, f), e);
            su = vec4(over(su.rgb, a), max(su.a, a.a));
        }
        // head: rides the chest, turns late; grins wider on each hit, laughs, blinks, eyes track Yuji's fist
        {
            float aH = sHeadA(f - 2.0);
            vec2 p = turn(sc, S_NECK, aH, 1.0);
            float hairW = 1.0 - smoothstep(215.0, 265.0, p.y);
            float ha = 1.6 * (sHeadA(f - 5.0) - aH) + 0.025 * fbm(vec2(f * 0.45, p.x * 0.01), 2);
            p = sway(p, S_HAIR, 190.0, ha, hairW);
            float L = laughEnv(f - 1.0);
            float open = 1.0 + 0.30 * hitP(f - 1.0) + L * (0.18 + 0.16 * (0.5 + 0.5 * sin(6.2831853 * f / 3.1)));
            p = jaw(p, S_MOUTH, vec2(48.0, 22.0), open);
            p = slide(p, S_MOUTH + vec2(-40.0, -6.0), vec2(30.0, 22.0), vec2(5.0, 3.0) * hitP(f - 1.0));        // the grin pulls back at the corner
            float look = windOf(f + 1.0);
            p = slide(p, S_EYE, vec2(26.0, 15.0), vec2(-2.5 * look + 1.5 * hitP(f), 1.2 * look));
            p = slide(p, vec2(1420.0, 330.0), vec2(110.0, 110.0), vec2(-5.0 * look, 3.0 * L));     // face leans to the fist
            vec4 a = paintLayer(L_SHEAD, p, e);
            float bl = 1.0 - bump(f, 13.0, 3.2) - bump(f, 31.5, 3.0);                   // two blinks, 1-2-1
            a.rgb = lid(a.rgb, p, S_EYE, vec2(29.0, 16.0), -0.5, clamp(bl, 0.0, 1.0), paintLayer(L_SHEAD, vec2(1470.0, 350.0), e).rgb, INK, e);
            su = vec4(over(su.rgb, a), max(su.a, a.a));
        }
        // body: sleeves (and the scarf ends with them) whip late after each hit
        {
            vec2 p = sc;
            float slW = ellipseMask(p, vec2(1030.0, 840.0), vec2(120.0, 220.0), 80.0);
            p = sway(p, vec2(1120.0, 560.0), 380.0, -0.09 * jiggle(tbOf(f - 1.5), 0.0, 2.0, 3.5) * step(1.5, f) + 0.012 * sin(f * 0.8), slW);
            float sl2 = ellipseMask(p, vec2(1880.0, 900.0), vec2(120.0, 200.0), 80.0);
            p = sway(p, vec2(1820.0, 650.0), 300.0, 0.06 * jiggle(tbOf(f - 2.5), 0.0, 1.8, 3.5) + 0.01 * sin(f * 0.6 + 1.0), sl2);
            vec4 a = paintLayer(L_SBODY, p, e);
            su = vec4(over(su.rgb, a), max(su.a, a.a));
        }
        // claw: the fingers flex on their own clock and clench on each hit; the hand rises after blow 3, ready
        {
            float flex = 0.10 * sin(6.2831853 * f / 13.0 + 0.7) + 0.06 * sin(6.2831853 * f / 5.3) + 0.12 * ramp(f, 19.0, 24.0) + 0.16 * hitP(f - 0.7);
            vec2 p = turn(sc, S_CW, -0.06 * ramp(f, 20.0, 25.0) + 0.03 * jiggle(tbOf(f - 1.0), 0.0, 2.2, 5.0), 1.0);
            p = bend(p, S_KN, vec2(-1.0, -0.15), -flex, 46.0);
            p = bend(p, vec2(1700.0, 660.0), vec2(-1.0, 0.2), -0.7 * flex, 30.0);
            vec4 a = paintLayer(L_SCLAW, p, e);
            su = vec4(over(su.rgb, a), max(su.a, a.a));
        }
        float dS = layerDist(L_SBODY, sc);
        float rimS = smoothstep(-14.0, -2.0, dS) * (1.0 - smoothstep(-2.0, 2.0, dS)) * smoothstep(-0.2, 0.6, -dot(normalize(q - vec2(1500.0, 600.0) + 1e-3), vec2(0.0, 1.0)));
        su.rgb += rimC * rimS;
        su.rgb = mix(su.rgb, hotC, 0.22 * lit * exp(-rr / 500.0));
        aS = su.a;
        lin = over(lin, su);
    }

    // =========================================================== YUJI (front)
    {
        vec3 R = yRoot(f);
        vec2 yp = Y_HIP + rot2(-R.z) * (q - R.xy - Y_HIP);
        vec2 yc = bend(yp, Y_WAIST, vec2(0.35, -1.0), yChest(f), 170.0);
        vec4 yu = vec4(0.0);

        // head: rides the chest, snaps back on the recoil; grits, yells while he coils, squints on the hit; hair whips after
        {
            float aH = yHeadA(f - 1.5);
            vec2 p = turn(yc, Y_NECK, aH, 1.0);
            float hairW = 1.0 - smoothstep(285.0, 330.0, p.y + 0.15 * (p.x - 450.0));
            float ha = 2.0 * (yHeadA(f - 4.5) - aH) + 0.03 * fbm(vec2(f * 0.5 + 4.0, p.x * 0.012), 2);
            p = sway(p, Y_HAIR, 210.0, ha, hairW);
            float ki = kiai(f - 1.0);
            float open = 1.0 - 0.12 * hitP(f - 0.5) + 0.75 * ki;
            p = jaw(p, Y_MOUTH, vec2(32.0, 15.0), open);
            float sq = hitP(f - 0.3);
            p = slide(p, vec2(560.0, 335.0), vec2(40.0, 14.0), vec2(0.0, -4.0 * sq - 3.0 * ki + 3.0 * recOf(f)));   // brow clamps, lifts on the recoil
            p = slide(p, vec2(500.0, 390.0), vec2(120.0, 110.0), vec2(5.0 * windOf(f - 1.0), -4.0 * ki));
            vec4 a = paintLayer(L_YHEAD, p, e);
            a.a *= 1.0 - boxMask(p, vec2(600.0, 414.0), vec2(720.0, 540.0), 4.0);       // a sliver of collar line in the head cut
            float op = 1.0 - (0.5 * sq + 0.3 * ki) * step(0.0, f);
            a.rgb = lid(a.rgb, p, Y_EYE, vec2(24.0, 17.0), 0.35, clamp(op, 0.0, 1.0), paintLayer(L_YHEAD, vec2(470.0, 350.0), e).rgb, INK, e);
            yu = vec4(over(yu.rgb, a), max(yu.a, a.a));
        }
        // body (coat): chest breathes, the hood whips late
        {
            vec2 p = stretch(yc, vec2(330.0, 900.0), vec2(1.0, 1.0 + 0.012 * sin(6.2831853 * f / 11.0)), 1.0);
            float hoodW = ellipseMask(p, vec2(150.0, 420.0), vec2(150.0, 140.0), 90.0);
            p = sway(p, vec2(330.0, 520.0), 260.0, -0.06 * jiggle(tbOf(f - 2.5), 0.0, 2.2, 4.0) * step(2.5, f) + 0.05 * recOf(f - 2.5) + 0.03 * windOf(f - 3.0), hoodW);
            vec4 a = paintLayer(L_YBODY, p, e);
            a.a *= 1.0 - boxMask(p, vec2(615.0, 395.0), vec2(1075.0, 462.0), 4.0);      // the sleeve's top line belongs to the arm, not the coat
            yu = vec4(over(yu.rgb, a), max(yu.a, a.a));
        }
        // back fist: pushes forward as the punch coils, yanks back to the hip as it fires
        {
            float w = windOf(f - 0.5), h = hitP(f - 0.5);
            vec2 p = yc - vec2(30.0 * w - 18.0 * h, -12.0 * w + 4.0 * h);
            p = turn(p, Y_BFW, 0.18 * w - 0.09 * h, 1.0);
            vec4 a = paintLayer(L_YFIST, p, e);
            yu = vec4(over(yu.rgb, a), max(yu.a, a.a));
        }
        // punching arm: shoulder back and elbow cocked in the wind-up; straight on contact; bounces off with the
        // elbow bending on the recoil; the fist squashes against the forearm while it is held there
        {
            float w = windOf(f), r = recOf(f), b = bounceOf(f), h = hitP(f) * holdOf(f);
            float aSh = 0.32 * w + 0.10 * r + 0.06 * b;
            float aEl = -(0.90 * w + 0.45 * b);
            vec2 ax = normalize(Y_FIST - Y_SH);
            vec2 p = turn(yc, Y_SH, aSh, 1.0);
            p = bend(p, Y_EL, vec2(1.0, -0.12), aEl, 60.0);
            float fs = 1.0 - 0.12 * w;
            p = Y_SH + (p - Y_SH) - ax * dot(p - Y_SH, ax) * (1.0 / fs - 1.0);
            p = stretch(p, Y_FIST + vec2(55.0, 0.0), vec2(1.0 - 0.07 * h, 1.0 + 0.05 * h), ellipseMask(p, Y_FIST, vec2(90.0, 70.0), 40.0));
            vec4 a = paintLayer(L_YARM, p, e);
            yu = vec4(over(yu.rgb, a), max(yu.a, a.a));
        }
        float dY = layerDist(L_YBODY, yc);
        float rimY = smoothstep(-14.0, -2.0, dY) * (1.0 - smoothstep(-2.0, 2.0, dY)) * smoothstep(-0.2, 0.6, -dot(normalize(q - vec2(400.0, 700.0) + 1e-3), vec2(0.0, 1.0)));
        yu.rgb += rimC * rimY;
        yu.rgb = mix(yu.rgb, hotC, 0.22 * lit * exp(-rr / 500.0));
        aY = yu.a;
        aYi = max(yu.a, 1.0 - smoothstep(4.0, 14.0, dY));          // closes the hairline seam between coat and arm
        lin = over(lin, yu);
    }

    // ---- the forearm stays in front where the fist meets it: the fist presses against its side, never through ----
    if (aY > 0.0) {
        vec2 ps = sArmSrc(q, f);
        float m = boxMask(q, HP + vec2(-40.0, -110.0), HP + vec2(140.0, 110.0), 6.0) * aY;
        if (m > 0.0) {
            vec4 a = paintLayer(L_SARM, ps, e);
            float inside = paintLayer(L_SARM, ps + vec2(7.0, -2.0), e).a;           // just inside the forearm's edge
            float edge = inside * (1.0 - a.a);                                       // the arm's ink line, drawn on the fist
            float cs = holdOf(f) * exp(-max(0.0, length(q - HP) - 20.0) / 22.0);     // a contact shadow in the fist
            lin = mix(lin, lin * 0.5, cs * (1.0 - a.a) * m * 0.8);
            lin = mix(lin, INK, edge * m);
            lin = mix(lin, a.rgb, a.a * m);
        }
    }

    // ---- the impact frame: flat black silhouettes on white, black rays, then a hard return to colour ----
    if (impact) {
        float fig = smoothstep(0.12, 0.45, max(aS, aYi));          // no seams between the parts
        vec3 paper = vec3(1.0, 0.97, 0.92);
        vec3 bgI = mix(paper, INK, ray * rayFade * 0.85);
        lin = mix(bgI, INK, fig);
    }
    // ---- white star flash at the contact (gold rim) ----
    if (tb < 3.0 && f >= 0.0) {
        float R = (tb < 0.9 ? 430.0 : (tb < 1.8 ? 250.0 : 120.0)) * clamp(vh / 965.0 * 1.35, 0.5, 1.0);
        float seed = hit * 3.3 + floor(tb / 0.9) * 1.7;
        float r1 = starR(dh, R, seed);
        float r0 = starR(dh, R * 1.16, seed);
        vec3 edgeC = impact ? INK : srgbToLinear(vec3(1.0, 0.80, 0.25));
        lin = mix(lin, edgeC, (1.0 - smoothstep(-e, e, rr - r0 - 6.0)) * 0.95);
        lin = mix(lin, vec3(1.0), 1.0 - smoothstep(-e, e, rr - r1));
    }
    // embers and sparks blown outward from the hit, then falling
    if (tb >= 0.9 && tb < 8.0) {
        for (int i = 0; i < 20; i++) {
            float h1 = hash11(float(i) * 5.7 + hit * 11.0);
            float h2 = hash11(float(i) * 9.1 + hit * 3.0 + 4.0);
            float a = 6.28318 * h1;
            vec2 dir = vec2(cos(a), sin(a));
            float dist = (120.0 + 420.0 * h2) * (1.0 - exp(-tb / 2.0)) + 50.0;
            vec2 sp = dh - dir * dist - vec2(0.0, 3.0 * tb * tb);
            float al = dot(sp, dir);
            float ac = dot(sp, vec2(-dir.y, dir.x));
            float life = 1.0 - smoothstep(4.0 + 3.0 * h2, 8.0, tb);
            float L = 30.0 * exp(-tb / 2.0) + 5.0;
            float m = (1.0 - smoothstep(L * 0.6, L, abs(al))) * (1.0 - smoothstep(1.5, 3.5, abs(ac)));
            lin = mix(lin, srgbToLinear(mix(vec3(1.0, 0.95, 0.7), vec3(1.0, 0.6, 0.15), h1 * step(2.0, tb))), m * life);
        }
    }
    return lin;
}
