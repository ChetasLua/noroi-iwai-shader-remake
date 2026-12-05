// g2 p1  Hands (g2a). Rig and acting plan: shots/g2/RIG.md.
// Atlas, three 1080-tall panels: 0 = empty snow field, 1 = the original picture (the two helping hands and the
// snowflake are traced from it), 2 = the open hand and forearm with the other hands painted out.
// 0-9 a flake see-saws down and the fingers open to catch it; 9 it lands, the fingers flinch; 12-30 it melts to a
// drop while the tired arm sags and the fingers cup; 24-36 the left hand reaches in, thumb open, fingers going
// round the back of the wrist, and grips on 36 (the open hand is lifted and flops, the drop wobbles); 33-45 the
// right hand comes down, heel first, fingers laying one after another (lands on 45); 45-54 all three hold.

#define SHOT_GRAIN 0.016
#define SHOT_VIGNETTE 0.16

const float PAN1 = 1080.0;
const float PAN2 = 2160.0;
const float PI_ = 3.14159265;
const vec2 FLAKE = vec2(995.0, 395.0);
const vec2 HWL = vec2(430.0, 790.0);        // left hand: its wrist
const vec2 HWR = vec2(1410.0, 925.0);       // right hand: its wrist

float nz(float x, float seed) { return 2.0 * valueNoise(vec2(x, seed * 17.3)) - 1.0; }

vec4 panel(int L, vec2 p, float off, float e) {
    if (p.x < 0.0 || p.x >= 1920.0 || p.y < 0.5 || p.y > 1079.5) return vec4(0.0);
    return paintLayer(L, p + vec2(0.0, off), e);
}
float panelDist(int L, vec2 p, float off) {
    if (p.x < 0.0 || p.x >= 1920.0 || p.y < 0.5 || p.y > 1079.5) return 60.0;
    return layerDist(L, p + vec2(0.0, off));
}
float arrive(float f, float a, float n) { float x = clamp((f - a) / n, 0.0, 1.0); return 1.0 - pow(1.0 - x, 2.6); }

// One finger inside a layer: from knuckle b to tip tp, half width r. curl shortens it toward the knuckle (the tip
// comes at the lens; rm / rp = half width on its left / right, seen from the knuckle), splay turns it about the knuckle (+ = clockwise on screen).
vec2 finger(vec2 q, vec2 b, vec2 tp, float rm, float rp, float curl, float splay) {
    vec2 d = tp - b;
    float L = length(d);
    vec2 a = d / L;
    vec2 n = vec2(-a.y, a.x);
    vec2 rel = q - b;
    float u = dot(rel, a);
    float v = dot(rel, n);
    float r = v < 0.0 ? rm : rp;
    float w = smoothstep(-0.05 * L, 0.45 * L, u) * (1.0 - smoothstep(1.16 * L, 1.36 * L, u)) * (1.0 - smoothstep(r, r + 18.0, abs(v)));
    float uu = u / max(1.0 - curl * w, 0.4);
    vec2 p = b + a * uu + n * v;
    return turn(p, b, splay, w);
}

// ---------------- the open hand (panel 2) ----------------
vec2 handShift(float f) {       // how far the hand (not the forearm, which leaves the frame) is displaced, px
    float tire = 0.45 + 0.55 * ramp(f, 4.0, 30.0);
    float held = 1.0 - 0.78 * ramp(f, 36.0, 41.0);
    vec2 trem = vec2(nz(f * 0.75, 1.0), nz(f * 0.75, 2.0)) * 2.2 * tire * held
              + vec2(nz(f * 0.13, 3.0), nz(f * 0.13, 4.0)) * 4.5 * held;
    float sag = 14.0 * ramp(f, 11.0, 35.5) - 11.0 * spring(f, 36.0, 1.6, 5.0)
              + 5.0 * jiggle(f, 45.0, 1.9, 5.0) + 2.5 * ramp(f, 45.0, 50.0);
    float pushX = 17.0 * jiggle(f, 36.0, 1.5, 4.5) + 4.0 * ramp(f, 36.0, 39.0) - 5.0 * jiggle(f, 45.0, 1.7, 5.0);
    return trem + vec2(pushX, sag);
}
float wristAng(float f) {
    return 0.020 * sin(f * 0.21 + 1.0) + 0.012 * nz(f * 0.3, 5.0) + 0.022 * ramp(f, 12.0, 34.0)
         + 0.060 * jiggle(f - 1.2, 36.0, 1.9, 4.5) - 0.024 * jiggle(f - 1.0, 45.0, 2.2, 5.0) - 0.03 * ramp(f, 37.0, 50.0);
}
float fCurl(float g) {
    return -0.05 * bump(g, 3.0, 7.0) + 0.10 * bump(g, 9.0, 6.0) + 0.10 * ramp(g, 13.0, 30.0)
         + 0.075 * jiggle(g, 36.5, 2.6, 5.0) + 0.035 * jiggle(g, 45.5, 2.8, 6.0) + 0.06 * ramp(g, 38.0, 46.0)
         + 0.11 * ramp(g, 48.5, 54.0) + 0.025 * bump(g, 47.0, 2.5);   // answers the squeeze: the fingers close a little
}
float squeeze(float f) { return bump(f, 45.8, 4.2) * (1.0 - 0.35 * ramp(f, 48.0, 50.0)) + 0.35 * ramp(f, 47.0, 50.0); }
float fSplay(float g) {
    return 0.050 * bump(g, 3.0, 7.0) - 0.030 * ramp(g, 13.0, 30.0) + 0.035 * jiggle(g, 36.5, 2.2, 4.5) - 0.022 * ramp(g, 38.0, 53.0);
}
vec2 poseOpen(vec2 q, float f) {
    float up = 1.0 - smoothstep(640.0, 1060.0, q.y);
    vec2 p = q - handShift(f) * up;
    // the bandage gives under the helping thumbs as they press (contact, then the squeeze on 46)
    float press = 0.035 * ramp(f, 35.0, 37.0) + 0.045 * squeeze(f);
    p = stretch(p, vec2(760.0, 705.0), vec2(1.0 + 0.4 * press, 1.0 - press), ellipseMask(q, vec2(760.0, 705.0), vec2(70.0, 55.0), 30.0));
    p = bend(p, vec2(905.0, 625.0), vec2(0.08, -1.0), wristAng(f), 150.0);
    float gT = f - 2.6;
    float thumbIn = -0.07 * bump(gT, 3.0, 7.0) + 0.11 * ramp(gT, 13.0, 30.0) + 0.05 * jiggle(gT, 36.5, 2.0, 4.5)
                  + 0.06 * ramp(gT, 38.0, 53.0) + 0.010 * nz(f * 0.33, 21.0);
    p = finger(p, vec2(790.0, 380.0), vec2(712.0, 140.0), 240.0, 66.0, 0.5 * fCurl(gT), thumbIn);
    p = finger(p, vec2(912.0, 262.0), vec2(990.0, 22.0), 64.0, 56.0, fCurl(f - 0.8), -fSplay(f - 0.8) + 0.008 * nz(f * 0.31, 22.0));
    p = finger(p, vec2(1032.0, 275.0), vec2(1150.0, 22.0), 56.0, 56.0, 0.9 * fCurl(f), 0.2 * fSplay(f) + 0.008 * nz(f * 0.27, 23.0));
    p = finger(p, vec2(1125.0, 312.0), vec2(1237.0, 98.0), 50.0, 50.0, 1.1 * fCurl(f - 1.0), 0.6 * fSplay(f - 1.0) + 0.008 * nz(f * 0.29, 24.0));
    p = finger(p, vec2(1198.0, 378.0), vec2(1292.0, 192.0), 50.0, 240.0, 1.25 * fCurl(f - 2.0), fSplay(f - 2.0) + 0.010 * nz(f * 0.36, 25.0));
    // the torn sleeve flutters in the wind and is shaken by the grip
    float wt = boxMask(q, vec2(520.0, 735.0), vec2(815.0, 1100.0), 40.0);
    float flut = 0.045 * nz(f * 0.42 - q.y * 0.004, 31.0) + 0.028 * sin(f * 0.9 + q.y * 0.02) + 0.06 * jiggle(f - 2.0, 36.0, 2.0, 4.0);
    p = sway(p, vec2(805.0, 850.0), 290.0, flut, wt);
    return p;
}

// ---------------- the left hand (panel 1): reaches in from the left and takes the wrist ----------------
vec2 offL(float f) {
    float s = arrive(f, 24.0, 12.0);
    return (1.0 - s) * vec2(-860.0, 170.0) + vec2(0.0, -85.0) * sin(PI_ * s) * (1.0 - 0.5 * s)
         + vec2(9.0, 3.0) * jiggle(f, 36.0, 1.5, 4.5) + vec2(0.0, 4.0) * jiggle(f, 36.5, 1.4, 4.0)
         + vec2(0.0, 2.5) * jiggle(f, 45.0, 1.8, 5.0) + vec2(0.8 * sin(f * 0.262), 1.7 * sin(f * 0.262 + 0.5));
}
vec2 poseL0(vec2 q, float f) {      // forearm, sleeve and wrist: everything but the thumb
    float s = arrive(f, 24.0, 12.0);
    vec2 p = q - offL(f);
    p = turn(p, HWL, -0.24 * (1.0 - s) * (1.0 - s), 1.0);      // swings in on an arc, wrist leading
    float wr = -0.30 * (1.0 - ramp(f, 30.0, 36.5)) + 0.055 * jiggle(f, 36.0, 2.2, 6.0) + 0.010 * sin(f * 0.262 + 1.0);
    p = bend(p, HWL, vec2(1.0, 0.05), wr, 120.0);
    // the loose sleeve arrives late and swings on
    float ws = 1.0 - smoothstep(360.0, 470.0, p.x);
    p = sway(p, HWL, 520.0, 0.05 * jiggle(f - 2.0, 36.0, 1.6, 4.0) + 0.006 * nz(f * 0.3, 51.0), ws);
    return p;
}
vec2 poseL(vec2 q, float f) {
    vec2 p = poseL0(q, f);
    float th = -0.52 * (1.0 - ramp(f, 32.5, 36.5)) + 0.05 * bump(f, 36.5, 5.0)
             + 0.012 * sin((f - 45.0) * 0.55) * ramp(f, 44.0, 48.0) + 0.06 * squeeze(f);
    float wth = smoothstep(600.0, 700.0, p.x) * max(1.0 - smoothstep(730.0, 760.0, p.y), smoothstep(745.0, 765.0, p.x));
    return turn(p, vec2(640.0, 700.0), th, wth);
}
// The four fingers the drawing hides behind the wrist: drawn here in the hand's shadow tone, painted UNDER the
// open arm so they go round the back of the wrist as the hand closes.
vec4 fingersL(vec2 p, float f, float e) {
    vec3 skin = vec3(0.635, 0.475, 0.428);
    vec3 lit = vec3(0.780, 0.616, 0.557);
    vec3 ink = vec3(0.085, 0.075, 0.095);
    vec4 acc = vec4(0.0);
    vec4 c = celShape(sdSegment(p, vec2(712.0, 772.0), vec2(600.0, 985.0)) - 27.0, skin, ink, 1.8, e);
    acc = c;
    for (int i = 3; i >= 0; i--) {
        float k = float(i);
        // the fingers close one after another, index first, and tighten again on the squeeze
        float grip = ramp(f, 31.6 + 0.9 * k, 34.6 + 0.9 * k) + 0.10 * squeeze(f - 0.4 * k);
        vec2 b = mix(vec2(708.0, 778.0), vec2(596.0, 972.0), k / 3.0);
        float len = (i == 0 ? 78.0 : (i == 1 ? 90.0 : (i == 2 ? 84.0 : 66.0))) * mix(1.0, 0.82, grip);
        vec2 d1 = normalize(vec2(1.0, 0.16 + 0.07 * k));
        vec2 m = b + d1 * len * 0.58;
        vec2 d2 = rot2(-0.30 - 0.55 * grip - 0.08 * sin(f * 0.6 + k)) * d1;
        vec2 tip = m + d2 * len * 0.42;
        float r = 25.0 - 1.6 * k;
        float d = min(sdSegment(p, b, m), sdSegment(p, m, tip)) - r;
        vec4 s = celShape(d, skin, ink, 1.8, e);
        // a lit upper edge, like the two-tone thumb beside it
        vec2 ax = normalize(m - b);
        float side = dot(p - b, vec2(-ax.y, ax.x));
        s.rgb = mix(s.rgb, srgbToLinear(lit), (1.0 - smoothstep(-0.50 * r, -0.36 * r, side)) * step(d, -1.6));
        acc.rgb = mix(acc.rgb, s.rgb, s.a);
        acc.a = max(acc.a, s.a);
    }
    return acc;
}

// ---------------- the right hand (panel 1): comes down on the forearm, heel first, fingers after ----------------
vec2 offR(float f) {
    float s = arrive(f, 33.0, 12.0);
    return (1.0 - s) * vec2(700.0, 240.0) + vec2(0.0, -75.0) * sin(PI_ * s) * (1.0 - 0.5 * s)
         + vec2(-3.0, 5.0) * jiggle(f, 45.0, 1.7, 5.0) + vec2(0.6 * sin(f * 0.21 + 2.0), 1.4 * sin(f * 0.21 + 2.6));
}
vec2 poseR(vec2 q, float f) {
    float s = arrive(f, 33.0, 12.0);
    vec2 p = q - offR(f);
    p = turn(p, HWR, 0.24 * (1.0 - s) * (1.0 - s), 1.0);
    float wr = 0.34 * (1.0 - ramp(f, 39.0, 45.5)) - 0.045 * jiggle(f, 45.0, 2.4, 6.0) + 0.008 * sin(f * 0.21) - 0.025 * squeeze(f - 1.0);
    p = bend(p, HWR, vec2(-1.0, -0.05), wr, 110.0);
    float ws = smoothstep(1440.0, 1540.0, p.x);
    p = sway(p, HWR, 520.0, -0.045 * jiggle(f - 2.0, 45.0, 1.6, 4.0) + 0.006 * nz(f * 0.3, 61.0), ws);
    // index finger, then middle and ring together: lifted and spread in the air, laid down one after another
    float cI = -0.16 * (1.0 - ramp(f, 44.0, 48.0)) + 0.05 * jiggle(f, 47.5, 2.0, 5.0) + 0.035 * ramp(f, 48.5, 53.0);
    float sI = 0.20 * (1.0 - ramp(f, 43.5, 48.0)) - 0.012 * ramp(f, 48.5, 53.0);
    float cB = -0.15 * (1.0 - ramp(f, 42.0, 46.0)) + 0.05 * jiggle(f, 45.5, 2.0, 5.0) + 0.045 * ramp(f, 48.0, 53.0);
    float sB = -0.10 * (1.0 - ramp(f, 42.0, 46.0)) - 0.02 * squeeze(f - 1.5);
    p = finger(p, vec2(1240.0, 850.0), vec2(958.0, 872.0), 44.0, 120.0, cI, sI);
    p = finger(p, vec2(1235.0, 960.0), vec2(932.0, 975.0), 120.0, 52.0, cB, sB);
    return p;
}
vec4 paintR(vec2 p, float e) {
    vec4 s = panel(L_RHAND, p, PAN1, e);
    // the patch of sleeve drawn between the fingers belongs to the arm underneath, not to this hand
    float navy = step(1.85 * s.r, s.b) * step(0.008, s.b);
    s.a *= 1.0 - navy * boxMask(p, vec2(1000.0, 885.0), vec2(1245.0, 950.0), 6.0);
    return s;
}

// ---------------- snow field ----------------
float tuft(float f, float i) { return 0.085 * nz(f * 0.16 + i * 3.1, 9.0) + 0.05 * sin(f * 0.33 + i * 1.7) + 0.03; }
vec2 poseSnow(vec2 q, float f) {
    vec2 p = q;
    p = sway(p, vec2(120.0, 108.0), 110.0, tuft(f, 0.0), boxMask(q, vec2(-20.0, -20.0), vec2(250.0, 114.0), 14.0));
    p = sway(p, vec2(468.0, 294.0), 85.0, tuft(f, 1.0), boxMask(q, vec2(405.0, 205.0), vec2(540.0, 300.0), 12.0));
    p = sway(p, vec2(1808.0, 170.0), 115.0, tuft(f, 2.0), boxMask(q, vec2(1725.0, 40.0), vec2(1915.0, 177.0), 14.0));
    p = sway(p, vec2(1806.0, 470.0), 140.0, tuft(f, 3.0), boxMask(q, vec2(1715.0, 315.0), vec2(1905.0, 478.0), 14.0));
    return p;
}
// Drifting snow in reference space; returns coverage. Each flake see-saws on its own clock.
float snowfall(vec2 q, float t, float cellS, float rMin, float rMax, float speed, float seed) {
    float wind = 0.32 + 0.16 * sin(t * 0.9 + seed);
    vec2 g = (q + vec2(wind * speed * t, -speed * t)) / cellS;
    vec2 id = floor(g);
    vec3 rnd = hash32(id + seed);
    if (rnd.z < 0.62) return 0.0;
    vec2 c = 0.24 + 0.52 * rnd.xy;
    c.x += 0.13 * sin(t * (1.6 + 1.8 * rnd.x) + 6.28 * rnd.y);
    vec2 d = (g - id - c) * cellS;
    float r = mix(rMin, rMax, fract(rnd.z * 7.3));
    d = rot2(0.5 + 1.2 * sin(t * (1.0 + rnd.y) + 6.28 * rnd.x)) * d;
    d.y *= 0.70;
    return 1.0 - smoothstep(r - 1.6, r + 0.6, length(d));
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- camera: lean in on the palm, open up as the hands arrive; hand-held, and it feels the two contacts ----
    float push = ramp(f, 0.0, 26.0);
    float pull = ramp(f, 23.0, 43.0);
    vec2 c = mix(mix(vec2(985.0, 410.0), vec2(990.0, 462.0), push), vec2(960.0, 540.0), pull);
    float vh = mix(mix(730.0, 610.0, push), 1062.0, pull) - 26.0 * ramp(f, 43.0, 56.0);
    c += (vec2(nz(f * 0.10, 41.0), nz(f * 0.10, 42.0)) - vec2(nz(0.0, 41.0), nz(0.0, 42.0))) * (4.0 - 2.2 * pull) * ramp(f, 0.0, 6.0)
       + vec2(2.5, 1.5) * jiggle(f, 36.0, 2.4, 6.0) + vec2(-1.5, 2.0) * jiggle(f, 45.0, 2.4, 6.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0025 * nz(f * 0.08, 43.0), e);

    // ---- snow field: grass tufts lean in the wind, spindrift runs over the ground ----
    vec2 qs = clamp(poseSnow(q, f), vec2(0.5), vec2(1919.5, 1079.0));
    vec3 lin = panel(L_BG, qs, 0.0, e).rgb;
    float drift = fbm(vec2(q.x * 0.0035 - f * 0.045, q.y * 0.016 + f * 0.006), 3);
    lin = mix(lin, vec3(0.90, 0.95, 1.0), 0.16 * smoothstep(0.08, 0.55, drift));

    float sL = arrive(f, 24.0, 12.0);
    float sR = arrive(f, 33.0, 12.0);

    // ---- shadows on the snow: the open hand, and the two hands coming down toward the ground plane ----
    vec2 po = poseOpen(q, f);
    po.y = min(po.y, 1079.0);
    vec2 pso = poseOpen(q - vec2(16.0, 22.0), f);
    float dsh = panelDist(L_OPEN, vec2(pso.x, min(pso.y, 1079.0)), PAN2);
    lin *= mix(vec3(1.0), vec3(0.80, 0.86, 0.95), 0.55 * (1.0 - smoothstep(-6.0, 20.0, dsh)));

    // ---- the left hand's fingers, behind the arm ----
    if (f > 23.5) {
        vec4 acc = vec4(0.0);
        float sh = 0.14 * (1.0 - smoothstep(0.92, 1.0, sL));
        for (int i = 0; i < 6; i++) {
            float fi = f - sh * float(i) / 6.0;
            vec4 s = fingersL(poseL0(q, fi), fi, e);
            acc += vec4(s.rgb * s.a, s.a);
        }
        acc /= 6.0;
        lin = over(lin, vec4(acc.rgb / max(acc.a, 1e-4), acc.a));
    }

    // ---- the open hand ----
    vec4 oh = panel(L_OPEN, po, PAN2, e);
    oh.a *= 1.0 - smoothstep(-2.6, -1.4, panelDist(L_OPEN, po, PAN2));
    vec3 ohc = oh.rgb;

    // the flake: see-saws down 0-9, tumbling; sits; melts 12-30 into a drop
    vec2 ride = FLAKE - poseOpen(FLAKE, f);
    float h = 1.0 - clamp(f / 9.0, 0.0, 1.0);
    float hh = h * (0.55 + 0.45 * h);
    vec2 air = vec2(30.0 * hh + 44.0 * sin(hh * 7.5) * hh, -240.0 * hh);
    vec2 fc = FLAKE + ride + air;
    float melt = ramp(f, 12.0, 30.0);
    float sc = mix(1.0, 1.16, h) * mix(1.0, 0.36, melt);
    float tumble = mix(1.0, 0.30 + 0.70 * abs(cos(hh * 5.2)), smoothstep(0.0, 0.2, hh));
    float rotF = -0.9 * sin(hh * 7.5 + 0.6) * hh - 1.2 * hh - 0.5 * melt + 0.10 * jiggle(f, 9.0, 2.5, 7.0);
    vec2 lf = rot2(-rotF) * (q - fc) / sc;
    lf.x /= tumble;
    vec2 pf = FLAKE + lf;
    vec4 fl = panel(L_FLAKE, pf, PAN1, e / sc);
    float rr = length(pf - FLAKE) + 7.0 * melt * fbm(pf * 0.11 + 5.0, 2);
    float eaten = 1.0 - smoothstep(mix(70.0, 4.0, melt) - 10.0, mix(70.0, 4.0, melt), rr);
    fl.a *= eaten * (1.0 - smoothstep(0.82, 1.0, melt));
    // its shadow on the palm tightens as it comes down
    vec2 sd = q - (FLAKE + ride) - vec2(-0.10, 0.14) * (-air.y) - vec2(0.3, 0.0) * air.x;
    ohc *= 1.0 - 0.10 * (1.0 - smoothstep(10.0, 18.0 + 14.0 * h, length(sd))) * (1.0 - melt) * (1.0 - smoothstep(0.15, 0.40, h));
    // melt water: a wet patch spreads, pulls together into one drop; the drop wobbles when the arm is taken and
    // creeps down the crease of the palm afterwards
    float creep = ramp(f, 38.0, 54.0);
    vec2 dropC = FLAKE + ride + vec2(-2.0, 13.0) * creep;
    vec2 dq = q - (FLAKE + ride);
    float wetR = 30.0 * ramp(f, 12.0, 22.0) * (1.0 - 0.72 * ramp(f, 22.0, 31.0));
    float wn = 3.0 * fbm(dq * 0.09 + 3.0, 3);
    float wet = (1.0 - smoothstep(wetR - 2.5, wetR, length(dq * vec2(1.0, 1.25)) + wn)) * step(0.5, wetR);
    float trail = (1.0 - smoothstep(3.0, 5.5, sdSegment(q, FLAKE + ride, dropC))) * step(38.0, f);
    ohc = mix(ohc, ohc * vec3(0.90, 0.93, 0.98) + vec3(0.012, 0.02, 0.03), 0.75 * max(wet, 0.8 * trail));
    float dropR = 17.0 * ramp(f, 20.0, 31.0);
    float wob = 0.22 * jiggle(f, 37.0, 3.0, 5.0) + 0.10 * jiggle(f, 45.5, 3.0, 6.0);
    vec2 dd = (q - dropC) * vec2(0.84 * (1.0 + wob), 1.0 - wob);
    dd.x += 0.25 * wob * dd.y;
    float dl = length(dd);
    if (dropR > 0.5) {
        float inside = 1.0 - smoothstep(dropR - 1.2, dropR, dl);
        vec3 water = ohc * vec3(0.93, 0.97, 1.04) + vec3(0.03, 0.05, 0.08) * smoothstep(-dropR, dropR, -dd.y);
        water = mix(water, ohc * 0.50, smoothstep(dropR - 3.2, dropR - 0.6, dl) * smoothstep(-0.9 * dropR, 0.5 * dropR, dd.y));
        vec2 hq = dd - dropR * vec2(-0.34 - 0.5 * wob, -0.38);
        water = mix(water, vec3(1.0), 1.0 - smoothstep(0.20 * dropR, 0.30 * dropR, length(hq * vec2(1.0, 1.5))));
        vec2 h2 = dd - dropR * vec2(0.38, 0.42);
        water = mix(water, vec3(0.95, 0.98, 1.0), 0.6 * (1.0 - smoothstep(0.08 * dropR, 0.16 * dropR, length(h2))));
        ohc = mix(ohc, water, inside);
    }
    ohc = over(ohc, fl);
    float gl = exp(-pow((f - 9.0) / 2.2, 2.0)) + 0.7 * exp(-pow((f - 31.0) / 2.5, 2.0)) + 0.5 * exp(-pow((f - 38.5) / 1.8, 2.0));
    vec2 gq = rot2(0.4 + 0.05 * f) * (q - mix(fc, dropC + vec2(-3.0, -4.0), step(20.0, f)));
    float star = exp(-abs(gq.x) / 1.6) * exp(-abs(gq.y) / 16.0) + exp(-abs(gq.y) / 1.6) * exp(-abs(gq.x) / 16.0) + exp(-dot(gq, gq) / 40.0);
    lin = over(lin, vec4(ohc, oh.a));
    lin = over(lin, vec4(fl.rgb, fl.a * (1.0 - oh.a)));           // the flake is in the air over the snow at first
    lin += vec3(0.9, 0.95, 1.0) * gl * star;

    // ---- the two hands: each casts a shadow that closes in on it as it comes down ----
    if (f > 23.5) {
        vec2 so = vec2(10.0, 14.0) + (1.0 - sL) * vec2(34.0, 52.0);
        float shL = panelDist(L_LHAND, poseL(q - so, f), PAN1);
        lin *= mix(vec3(1.0), vec3(0.76, 0.80, 0.91), (0.30 + 0.24 * sL) * (1.0 - smoothstep(-4.0, 16.0 + 26.0 * (1.0 - sL), shL)));
        vec4 acc = vec4(0.0);
        float sh = 0.14 * (1.0 - smoothstep(0.92, 1.0, sL));
        for (int i = 0; i < 12; i++) {
            vec4 s = panel(L_LHAND, poseL(q, f - sh * float(i) / 12.0), PAN1, e);
            acc += vec4(s.rgb * s.a, s.a);
        }
        acc /= 12.0;
        lin = over(lin, vec4(acc.rgb / max(acc.a, 1e-4), acc.a));
    }
    if (f > 32.5) {
        vec2 so = vec2(-10.0, 14.0) + (1.0 - sR) * vec2(-30.0, 50.0);
        float shR = panelDist(L_RHAND, poseR(q - so, f), PAN1);
        lin *= mix(vec3(1.0), vec3(0.76, 0.80, 0.91), (0.30 + 0.24 * sR) * (1.0 - smoothstep(-4.0, 16.0 + 26.0 * (1.0 - sR), shR)));
        vec4 acc = vec4(0.0);
        float sh = 0.14 * (1.0 - smoothstep(0.92, 1.0, sR));
        for (int i = 0; i < 12; i++) {
            vec4 s = paintR(poseR(q, f - sh * float(i) / 12.0), e);
            acc += vec4(s.rgb * s.a, s.a);
        }
        acc /= 12.0;
        lin = over(lin, vec4(acc.rgb / max(acc.a, 1e-4), acc.a));
    }

    // ---- falling snow, three depths ----
    float s0 = snowfall(q + 19.0, t, 96.0, 1.2, 2.4, 60.0, 23.0);
    float s1 = snowfall(q, t, 250.0, 4.5, 8.5, 150.0, 3.0);
    float s2 = snowfall(q + 71.0, t, 150.0, 2.2, 4.2, 95.0, 11.0);
    lin = mix(lin, vec3(0.86, 0.91, 1.0), 0.5 * s0);
    lin = mix(lin, vec3(0.88, 0.93, 1.0), 0.75 * s2);
    lin = mix(lin, vec3(0.93, 0.96, 1.0), 0.9 * s1);

    // a little warmth as the three hands hold
    float warm = ramp(f, 36.0, 54.0);
    lin *= mix(vec3(1.0), vec3(1.035, 1.005, 0.965), warm);
    return lin;
}
