// h3 p1  Black Flash, four times (ref/gen/h3a.png, lightning cleaned off the figure: see src/prep.py and ../RIG.md).
// Yuji throws four punches at the lens, landing on f0, 9, 18 and 27. Every punch is ONE function of time, ext(f):
// hit-stop, recoil to the chamber, a dip of anticipation, launch. The torso reads it EARLY (the hips throw the
// punch), the fist on time, the head a little late, hood, hair and cloth later still. The speed lines, the lightning,
// the shards and the camera are all drawn here and all answer the same function.

#define SHOT_GRAIN 0.018
#define TWOPI 6.2831853
#define PI 3.14159265

const vec2 FISTC = vec2(1285.0, 585.0);     // centre of the fist as drawn (fully thrown)
const vec2 CHAMBER = vec2(985.0, 612.0);    // where the fist sits when it is drawn right back beside the jaw
const vec2 NECK = vec2(330.0, 590.0);
const vec2 HEADC = vec2(450.0, 335.0);      // middle of the skull: hair turns about it
const vec2 FACEC = vec2(470.0, 440.0);
const vec2 MOUTH = vec2(446.0, 540.0);
const float FTILT = 0.38;                   // the face's own "down" leans this far from the picture's
const vec2 EYEL = vec2(428.0, 362.0);
const vec2 EYER = vec2(576.0, 405.0);
const vec2 WAIST = vec2(360.0, 1230.0);     // below the frame: the trunk leans about it

const vec3 SKIN = vec3(0.973, 0.757, 0.600);
const vec3 SKIN_SH = vec3(0.675, 0.412, 0.325);
const vec3 INK = vec3(0.05, 0.035, 0.04);
const vec3 NAVY = vec3(0.216, 0.208, 0.388);
const vec3 NAVY_SH = vec3(0.067, 0.063, 0.102);
const vec3 BG_RED = vec3(0.62, 0.008, 0.047);
const vec3 BG_DARK = vec3(0.40, 0.0, 0.03);
const vec3 BOLT_RED = vec3(1.0, 0.06, 0.07);

// ---------------------------------------------------------------- time ----
float beatOf(float f) { return clamp(floor(f / 9.0), 0.0, 3.0); }
float sinceHit(float f) { f = max(f, 0.0); return f - 9.0 * beatOf(f); }
float hitE(float f, float tau) { return f < 0.0 ? 0.0 : exp(-sinceHit(f) / tau); }

// How far the punch is thrown: 1 = as drawn, 0 = fully chambered, above 1 = through the target.
float ext(float f) {
    f = max(f, 0.0);
    float k = beatOf(f);
    float u = f - 9.0 * k;
    float pop = 0.16 * exp(-u / 0.9);
    if (k > 2.5) return 1.0 + pop + 0.07 * ramp(u, 1.5, 9.0);                 // the last one drives through
    float r = k < 0.5 ? 0.52 : (k < 1.5 ? 0.34 : 0.17);                        // each recoil deeper than the last
    float back = ramp(u, 1.9, 5.4);                                             // rebounds off the target and is pulled back
    float dip = 0.10 * ramp(u, 4.4, 7.2);                                       // and keeps sinking: the chamber is never a hold
    float x = clamp((u - 7.0) / 2.0, 0.0, 1.0);
    float e0 = mix(1.0 + pop, r, back) - dip;
    return mix(e0, 1.0, pow(x, 3.0));                                          // the thrust: two drawn frames of travel, landing ON the beat                                          // the thrust: two frames, landing ON the beat
}
float coil(float f) { return 1.0 - clamp(ext(f), 0.0, 1.0); }
// how fast the fist is coming at the lens right now (0..1): drives the smear
float thrust(float f) { return beatOf(f) > 2.5 ? 0.0 : clamp(2.6 * (ext(f) - ext(f - 0.8)), 0.0, 1.0); }
// drawings held for two output frames (2.5 output frames per 2 of these): bolts, flicker
float held(float f) { return 1.6 * floor(f / 1.6); }

float zig(float u, float seed) {
    float i = floor(u), fr = fract(u);
    return mix(hash12(vec2(i, seed)), hash12(vec2(i + 1.0, seed)), fr) - 0.5;
}
// smooth wobble, -1..1, about `hz` changes per frame
float wob(float f, float hz, float seed) { return 2.0 * valueNoise(vec2(f * hz, seed)) - 1.0; }

// ---------------------------------------------------------------- the fist ----
struct Fist { vec2 pos; float s; float roll; };
float hitRoll(float k) { return k < 0.5 ? 0.0 : (k < 1.5 ? -0.105 : (k < 2.5 ? 0.085 : -0.055)); }
vec2 hitOff(float k) { return k < 0.5 ? vec2(0.0) : (k < 1.5 ? vec2(-34.0, 20.0) : (k < 2.5 ? vec2(26.0, -16.0) : vec2(-6.0, 12.0))); }
Fist fistAt(float f) {
    float E = ext(f);
    float Ec = clamp(E, 0.0, 1.0);
    Fist o;
    o.pos = mix(CHAMBER, FISTC, E);
    o.pos.y += 46.0 * sin(PI * Ec) * (1.0 - 0.5 * Ec);                         // it travels on an arc, low then up
    float kk = beatOf(f), uu = sinceHit(f);
    float nx = ramp(uu, 4.0, 8.2) * step(kk, 2.5);                               // the wrist re-sets while the fist is back
    o.pos += mix(hitOff(kk), hitOff(kk + 1.0), nx) * Ec;
    o.s = mix(0.47, 1.0, E) * (1.0 + 0.11 * exp(-uu / 0.8) + 0.035 * jiggle(f, 9.0 * kk + 0.4, 2.4, 4.0) * step(0.4, uu));
    o.pos.y += 34.0 * bump(uu, 5.3, 2.2) * step(kk, 2.5);                        // it drops as he winds up
    o.pos += 15.0 * exp(-uu / 1.7) * vec2(sin(uu * 5.2 + kk), cos(uu * 4.1 + 2.0 * kk)) * step(0.3, uu);   // the recoil shake, dying
    o.roll = -0.50 * (1.0 - Ec) + mix(hitRoll(kk), hitRoll(kk + 1.0), nx) + 0.05 * jiggle(f, 9.0 * beatOf(f), 3.2, 7.0) * step(0.0, f);   // corkscrews as it goes
    float k = beatOf(f), u = sinceHit(f);
    float trem = k > 2.5 ? smoothstep(1.0, 4.0, u) : (1.0 - smoothstep(0.0, 2.5, u)) * 0.6;
    o.pos += trem * 5.0 * vec2(wob(f, 0.9, 3.0), wob(f, 0.8, 7.0)) * o.s;
    o.roll += trem * 0.012 * wob(f, 0.7, 11.0);
    return o;
}
// reference position in the fist art for a picture position q
vec2 fistSrc(vec2 q, Fist F, float f) {
    vec2 p = FISTC + rot2(F.roll) * (q - F.pos) / F.s;
    float h = hitE(f, 1.6);
    float cl = 0.5 + 0.5 * sin(f * 0.55) + coil(f);                             // clench: tight in the chamber, tighter on impact
    float sm = thrust(f);
    p = stretch(p, FISTC, vec2(1.0 + 0.10 * sm, 1.0 - 0.05 * sm), 1.0);         // stretched along its way while it flies
    p = stretch(p, FISTC, vec2(1.0 + 0.085 * h, 1.0 - 0.075 * h), 1.0);         // knuckles squash flat on the hit
    p = slide(p, vec2(1330.0, 640.0), vec2(430.0, 380.0), vec2(16.0, -5.0) * (sm - 1.2 * h) + vec2(-9.0, 5.0) * coil(f));   // knuckle planes shift over the hand
    p = stretch(p, vec2(1285.0, 720.0), vec2(1.0, 1.0 - 0.022 * cl), 1.0 - smoothstep(560.0, 760.0, p.y));   // fingers curl in
    p = turn(p, vec2(900.0, 880.0), 0.035 * cl - 0.03 * h, ellipseMask(p, vec2(1130.0, 925.0), vec2(300.0, 120.0), 70.0));  // thumb presses
    return p;
}

// ---------------------------------------------------------------- the body ----
// The trunk: leans back and turns the punching shoulder away as it coils, drives forward as it throws.
vec2 bodyRig(vec2 q, float f) {
    float c = coil(f + 1.3);                                                     // the hips throw it: the trunk coils early
    float h = hitE(f, 2.6);                                                      // but takes the hit when it lands
    vec2 p = q;
    p -= vec2(42.0, 12.0) * h - vec2(16.0, 0.0) * c;                             // the lunge
    p += 2.6 * c * vec2(wob(f, 1.1, 71.0), wob(f, 1.0, 73.0));                   // straining while he holds it back
    p = turn(p, WAIST, 0.070 * c - 0.040 * h, 1.0);                              // lean back / drive in
    float wsh = smoothstep(260.0, 760.0, p.x);                                    // punching shoulder side
    p = stretch(p, vec2(230.0, 560.0), vec2(1.0 - 0.11 * c + 0.035 * h, 1.0 + 0.035 * c), wsh);
    p.y += 16.0 * c * wsh * (1.0 - smoothstep(600.0, 1000.0, p.y));              // that shoulder lifts as the elbow comes back
    p.y -= 12.0 * (h - 0.5 * c) * (1.0 - smoothstep(60.0, 420.0, p.x));          // the far shoulder drops back on the hit
    return p;
}
// Cloth on the trunk: hood, collar and the jacket's lower folds follow late and keep going.
vec2 bodyCloth(vec2 p, float f) {
    float lag = coil(f - 3.5) - coil(f - 0.5);
    float jig = jiggle(f, 9.0 * beatOf(f), 2.6, 5.0) * step(0.0, f);
    float hoodW = (1.0 - smoothstep(250.0, 340.0, p.x)) * (1.0 - smoothstep(520.0, 640.0, p.y));
    float flap = bump(sinceHit(f), 1.0, 3.6);                                    // one flap per hit, late
    p = sway(p, vec2(250.0, 600.0), 330.0, 0.21 * lag + 0.13 * jig - 0.11 * flap + 0.012 * wob(f, 0.5, 21.0), hoodW);
    p = stretch(p, vec2(250.0, 600.0), vec2(1.0 + 0.05 * flap, 1.0 + 0.07 * jig - 0.04 * lag + 0.06 * flap), hoodW);
    float colW = ellipseMask(p, vec2(390.0, 660.0), vec2(170.0, 80.0), 60.0);
    p = turn(p, vec2(270.0, 640.0), -0.10 * lag - 0.09 * jiggle(f, 9.0 * beatOf(f) + 0.8, 3.4, 6.0) + 0.07 * bump(sinceHit(f), 1.6, 3.0), colW);
    float low = smoothstep(700.0, 1020.0, p.y);
    float gust = 0.35 + 1.4 * hitE(f - 1.0, 4.0);
    p.x += low * gust * (7.0 * sin(p.y * 0.021 - f * 1.25 + p.x * 0.006) + 4.0 * sin(p.y * 0.047 + f * 0.83));
    p.y += low * gust * 4.0 * sin(p.x * 0.019 - f * 1.05);
    return p;
}

// ---------------------------------------------------------------- the head ----
// The face. Four hits, four different faces: every hit he flinches (teeth shut, eyes screwed up, brows crushed)
// for the flash, then the jaw drops WIDER than the time before; he sucks air while he winds up.
float roarOf(float k) { return k < 0.5 ? 0.74 : (k < 1.5 ? 0.90 : (k < 2.5 ? 1.16 : 1.42)); }
float clench(float f) { return f < 0.0 ? 0.0 : 1.0 - ramp(sinceHit(f), 2.1, 3.3); }
float jawOpen(float f) {
    float k = beatOf(max(f, 0.0)), u = sinceHit(f);
    float A = roarOf(k);
    float open = A * (1.0 + 0.16 * exp(-max(u - 3.3, 0.0) / 1.1)) * (1.0 - 0.24 * bump(u, 4.4, 3.2) * step(k, 2.5));
    if (k > 2.5) open += 0.05 * wob(f, 0.8, 5.0) + 0.06 * ramp(u, 4.0, 9.0);                         // the scream holds and shakes
    return mix(open, 0.36, clench(f));
}
vec2 headRig(vec2 q, float f) {
    float c = coil(f);
    float h = hitE(f, 2.2);
    vec2 p = bodyRig(q, f);
    float nod = 0.135 * c - 0.085 * h + 0.03 * jiggle(f, 9.0 * beatOf(f), 3.0, 6.5) * step(0.0, f);
    p = turn(p, NECK, nod, 1.0);                                                 // chin tucks back in the coil, head butts in on the hit
    p = stretch(p, NECK, vec2(1.0 + 0.060 * h - 0.02 * c), 1.0);                 // toward / away from the lens
    float us = sinceHit(f);
    p -= vec2(15.0, 6.0) * (exp(-us / 1.3) - 0.75 * bump(us, 1.4, 3.6)) * step(0.0, f);   // snaps into the hit, thrown back off it
    return p;
}
// the face and hair inside the head
vec2 headFace(vec2 p, float f) {
    float c = coil(f);
    float h = hitE(f, 2.2);
    // hair: every spike turns about the skull, late, each direction with its own delay, then rattles
    vec2 d = p - HEADC;
    float r = length(d);
    float up = smoothstep(-0.25, 0.3, -d.y / max(r, 1.0));
    float th = atan(d.y, d.x + 1e-4);
    float lagN = 1.5 + 3.0 * valueNoise(vec2(th * 3.0, 4.0));
    float hw = smoothstep(150.0, 300.0, r) * up;
    float lag = coil(f - 1.5 - lagN) - coil(f);
    float t0 = 9.0 * beatOf(f) + 0.5 + 0.45 * lagN;                               // each spike gets the hit 1-2 frames after the skull
    float rat = jiggle(f, t0, 2.9, 4.6) * step(0.0, f);
    float splay = sin(th * 5.0 + 1.7 * beatOf(f));                                // neighbours whip opposite ways
    float whip = (f < t0 ? 0.0 : exp(-(f - t0) / 1.5)) * (0.8 + 0.25 * beatOf(f));
    float tip = 0.55 + 0.9 * smoothstep(200.0, 330.0, r);                         // the tips go further than the roots
    p = turn(p, HEADC, (0.30 * lag + (0.13 + 0.09 * splay) * rat - 0.24 * whip + 0.035 * wob(f + 9.0 * lagN, 0.6, 3.0)) * hw * tip, 1.0);
    p = stretch(p, HEADC, vec2(1.0 + (0.12 * rat - 0.10 * lag + 0.13 * whip) * hw * tip), 1.0);
    // features travel across the skull toward the target on the hit, away in the coil
    p = slide(p, FACEC, vec2(190.0, 200.0), vec2(9.0, 4.0) * (h - 0.8 * c));
    // brows clamp down in the coil
    float cl = clench(f);
    float rage = beatOf(max(f, 0.0)) / 3.0;
    p = slide(p, vec2(480.0, 335.0), vec2(170.0, 55.0), vec2(2.0, 3.0 + 4.0 * c + 5.0 * rage + 9.0 * cl));
    // the brows' inner ends dig down toward the nose as it builds
    p = turn(p, vec2(505.0, 372.0), -(0.05 * rage + 0.10 * cl), ellipseMask(p, vec2(455.0, 318.0), vec2(80.0, 34.0), 26.0));
    p = turn(p, vec2(505.0, 372.0), (0.05 * rage + 0.10 * cl), ellipseMask(p, vec2(580.0, 362.0), vec2(56.0, 28.0), 22.0));
    // irises stay on the target while the head moves
    vec2 look = vec2(3.0, 1.2) * (c - 0.5 * h) + 0.8 * vec2(wob(f, 0.35, 31.0), wob(f, 0.3, 37.0));
    p = slide(p, EYEL + vec2(8.0, 0.0), vec2(26.0, 20.0), look);
    p = slide(p, EYER + vec2(-6.0, -6.0), vec2(22.0, 16.0), look);
    // eyes narrow in the coil (brow and lower lid close in together), flare wide on the hit
    float sq = (1.0 + 0.12 * rage) * (1.0 - 0.22 * smoothstep(0.1, 0.7, c)) * (1.0 - 0.50 * cl);
    p = stretch(p, EYEL + vec2(0.0, 8.0), vec2(1.0, sq), ellipseMask(p, EYEL, vec2(66.0, 46.0), 22.0));
    p = stretch(p, EYER + vec2(0.0, 6.0), vec2(1.0, sq), ellipseMask(p, EYER, vec2(52.0, 36.0), 18.0));
    // jaw, in the face's own tilted frame
    vec2 m = MOUTH + rot2(-FTILT) * (p - MOUTH);
    float jo = jawOpen(f);
    m = jaw(m, MOUTH, vec2(92.0, 64.0), jo);
    m = stretch(m, MOUTH, vec2(1.0 + 0.07 * cl - 0.05 * (jo - 1.0), 1.0), ellipseMask(m, MOUTH, vec2(130.0, 110.0), 50.0));   // lips pull wide on the clench
    p = MOUTH + rot2(FTILT) * (m - MOUTH);
    // cheeks ride up under the eyes when the teeth shut
    p.y += 7.0 * cl * ellipseMask(p, vec2(500.0, 470.0), vec2(150.0, 46.0), 40.0);
    return p;
}

// ---------------------------------------------------------------- the world ----
// Speed lines converging on the target: three sets of wedges that stab inward on every hit and are redrawn per beat.
float wedges(float a, float r, float n, float seed, float keep, float rin0, float rin1, float push, float f, float e) {
    float x = a * n;
    float i = floor(x);
    float fr = fract(x) - 0.5;
    vec3 h = hash32(vec2(i, seed));
    if (h.x > keep) return 0.0;
    float rin = mix(rin0, rin1, h.y) * (1.0 - push * (0.5 + 0.5 * h.z)) + 0.07 * rin1 * sin(f * (0.5 + 0.9 * h.z) + 40.0 * h.y);
    float hw = 0.5 * (0.25 + 0.75 * h.z) * clamp(1.0 - rin / max(r, 1.0), 0.0, 1.0);
    float px = (hw - abs(fr)) * (TWOPI * r / n);
    return smoothstep(-e, e, px);
}
vec3 world(vec2 q, vec2 vc, float f, float e, float sc, float negOn) {
    float k = beatOf(f);
    float h = hitE(f, 3.0);
    vec2 d = q - vc;
    float r = length(d);
    float a = atan(d.y, d.x + 1e-4) / TWOPI + 0.5 + 0.004 * sin(f * 0.4);
    vec3 col = srgbToLinear(BG_RED) * (1.0 + 0.5 * h * exp(-r / 520.0));
    float sd = 17.0 * k;
    float zs = mix(0.55, 1.0, smoothstep(0.4, 1.0, sc));
    col = mix(col, srgbToLinear(BG_DARK), wedges(a, r, 96.0, 3.0 + sd, 0.40, 170.0 * zs, 620.0 * zs, 0.45 * h, f, e));
    col = mix(col, vec3(0.004, 0.0, 0.0), wedges(a + 0.003, r, 53.0, 5.0 + sd, 0.70, 330.0 * zs, 900.0 * zs, 0.40 * h, f * 1.2, e));
    float fine = wedges(a, r, 173.0, 9.0 + sd, 0.42, 300.0 * zs, 1000.0 * zs, 0.5 * h, f * 0.8, e);
    col = mix(col, vec3(0.004, 0.0, 0.0), fine);
    // impact frame: bare paper and the thin lines only (written dark-on-light reversed: the negative turns it over)
    if (negOn > 0.5) return vec3(max(fine, wedges(a + 0.003, r, 53.0, 5.0 + sd, 0.30, 420.0 * zs, 900.0 * zs, 0.40 * h, f * 1.2, e)));
    // shock ring leaving the target
    float u = sinceHit(f);
    float R = 150.0 + 1500.0 * (1.0 - exp(-u / 3.2));
    float ring = (1.0 - smoothstep(0.0, 16.0 + 5.0 * u, abs(r - R))) * exp(-u / 2.4);
    col = mix(col, srgbToLinear(vec3(1.0, 0.55, 0.5)), ring * 0.9);
    return col;
}

// One bolt of the black lightning: jagged, pointed at the fist end (a), fat where it leaves the frame (b).
// Returns its distance field minus its width (negative = black core).
float boltD(vec2 q, vec2 a, vec2 b, float seed, float amp, float w, float grow) {
    vec2 ab = b - a;
    float len = max(length(ab), 1.0);
    vec2 dir = ab / len;
    vec2 n = vec2(-dir.y, dir.x);
    float u = dot(q - a, dir) / len;
    float v = dot(q - a, n);
    float uc = clamp(u, 0.0, grow);
    float jag = (zig(uc * 6.0, seed) + 0.5 * zig(uc * 15.0, seed + 3.7) + 0.22 * zig(uc * 41.0, seed + 8.1)) * amp * smoothstep(0.0, 0.12, uc);
    float d = abs(v - jag) * 0.82;
    float ends = max(max(-u, u - grow), 0.0) * len;
    float wd = w * (0.06 + 0.94 * pow(min(uc * 2.2, 1.0), 0.7)) * (0.75 + 0.5 * zig(uc * 23.0, seed + 1.3)) * smoothstep(0.0, 0.05, grow - uc + 0.02);
    return length(vec2(d, ends)) - wd;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float k = beatOf(f);
    float u = sinceHit(f);
    float hit = exp(-u / 2.2);
    Fist F = fistAt(f);
    float E = ext(f);
    float Ec = clamp(E, 0.0, 1.0);

    // ---- camera: a step closer on every hit; between hits it goes back with the fist toward Yuji, and creeps in
    float vh0 = k < 0.5 ? 1010.0 : (k < 1.5 ? 820.0 : (k < 2.5 ? 600.0 : 540.0));
    vec2 c0 = k < 0.5 ? vec2(985.0, 532.0) : (k < 1.5 ? vec2(1015.0, 545.0) : (k < 2.5 ? vec2(1215.0, 572.0) : vec2(1292.0, 612.0)));
    float follow = k < 0.5 ? 0.08 : (k < 1.5 ? 0.16 : (k < 2.5 ? 0.50 : 0.35));    // the fist travels IN the frame; the camera only leans after it
    float viewH = vh0 * (1.0 - (k > 2.5 ? 0.10 : 0.045) * ramp(u, 0.0, 9.0)) * (1.0 - 0.035 * exp(-u / 0.9));
    vec2 center = c0 + follow * (F.pos - mix(CHAMBER, FISTC, max(E, 1.0)));
    float sc = viewH / 1080.0;
    vec2 shake = 30.0 * sc * exp(-u / 2.3) * vec2(sin(u * 4.3 + 2.0 * k), cos(u * 5.6 + 1.3 * k))
               + 2.5 * sc * vec2(wob(f, 0.45, 51.0), wob(f, 0.4, 57.0));
    center += shake;
    float roll = 0.022 * exp(-u / 2.0) * sin(u * 3.4 + k) - 0.012 * (1.0 - Ec);
    vec2 half_ = vec2(viewH * 8.0 / 9.0, viewH * 0.5) * (1.0 + 0.9 * abs(roll));
    center = clamp(center, half_ + vec2(46.0, 14.0), vec2(1920.0, 1080.0) - half_ - vec2(8.0, 30.0));
    float e;
    vec2 q = camera(fragCoord, center, viewH, roll, e);

    // ---- the world behind: converges on where the punch lands
    float negOn = max(1.0 - step(1.5, u), step(34.3, f));                         // the two impact frames of each hit, and the last frame but one
    float lit = 1.0 - negOn;
    vec3 lin = world(q, FISTC + vec2(0.0, 6.0), f, e, viewH / 1080.0, negOn);

    // ---- Yuji's trunk (reads the punch 1.3 frames EARLY: the hips throw it)
    vec2 pb0 = bodyRig(q, f);
    vec2 pb = bodyCloth(pb0, f);
    vec4 body = paintLayer(L_BODY, pb, e);
    // what was left of a baked bolt on the sleeve beside the wrist (a red wedge, or a hole): flat jacket navy
    float patchW = ellipseMask(pb, vec2(792.0, 508.0), vec2(66.0, 62.0), 6.0);
    float isRed = max(step(body.a, 0.5), smoothstep(1.4, 2.0, body.r / max(body.b, 1e-3)));
    body = mix(body, vec4(srgbToLinear(NAVY), 1.0), patchW * isRed);
    // the fist's shadow falls across whatever it passes in front of
    vec2 psh = fistSrc(q - vec2(-34.0, 26.0) * F.s, F, f);
    float shD = (psh.x < 0.0 || psh.y < 0.0 || psh.x > 1920.0 || psh.y > 1080.0) ? 60.0 : layerDist(L_FIST, psh) * F.s;
    float shadow = (1.0 - smoothstep(-e, e, shD)) * 0.55 * smoothstep(0.02, 0.2, 1.0 - Ec);      // hard cel shadow
    body.rgb *= 1.0 - shadow;
    lin = over(lin, body);

    // ---- head (0.9 frames late), hair and face inside it
    float fh = f - 0.9;
    vec2 ph0 = headRig(q, fh);
    vec2 ph = headFace(ph0, fh);
    vec4 head = paintLayer(L_HEAD, ph, e);
    // the chin's shadow on the neck and collar travels with the jaw
    float hd = layerDist(L_HEAD, ph);
    float chinSh = (1.0 - smoothstep(0.0, 26.0, layerDist(L_HEAD, headFace(headRig(q - vec2(-10.0, 22.0), fh), fh)))) * step(430.0, q.y) * (1.0 - head.a);
    lin = mix(lin, lin * 0.62, chinSh * body.a * 0.8);
    head.rgb *= 1.0 - shadow * 0.9;
    // red light of the flash on the face's lens side
    head.rgb += srgbToLinear(BOLT_RED) * 0.12 * lit * step(1.5, u) * exp(-max(u - 1.5, 0.0) / 1.5) * step(520.0, ph.x + 0.3 * ph.y) * head.a;
    // a bolt at its brightest throws a hard red rim on the cheek that faces it
    float zap = 0.0;
    for (int i = 0; i < 9; i++) {
        float fi = float(i);
        float life = 3.4 + 2.2 * hash11(fi * 3.1 + 2.0);
        float tt = held(f) + fi * 2.37 + 20.0;
        float age = tt - floor(tt / life) * life;
        vec3 h2 = hash32(vec2(fi * 5.3 + 40.0, floor(tt / life) * 3.1 + 5.0));
        if (h2.z <= 0.42 + 0.5 * hitE(f - age + 0.6, 2.5)) zap += step(0.5, h2.x) * step(0.3, age) * (1.0 - smoothstep(1.3, 1.9, age));
    }
    zap = clamp(zap, 0.0, 1.0) * lit;
    float cheek = 1.0 - smoothstep(-e, e, hd + 8.0 + 4.0 * sin(ph.y * 0.05));
    head.rgb = mix(head.rgb, srgbToLinear(vec3(1.0, 0.30, 0.26)), 0.75 * zap * (1.0 - cheek) * smoothstep(-2.0, 0.0, -hd) * smoothstep(470.0, 560.0, ph.x + 0.35 * ph.y) * smoothstep(395.0, 430.0, ph.y) * step(ph.y, 640.0));
    lin = over(lin, head);

    // ---- sleeve cuff behind the fist: the fist's own outline, a size up, in the jacket's navy (seen when chambered).
    // It trails the fist by most of a frame. Flat two-tone, ink folds, and the fist's hard shadow across it.
    float back = 1.0 - Ec;
    float cuffA = 0.0;
    if (back > 0.02) {
        Fist C = fistAt(f - 0.8);
        C.s *= mix(0.98, 1.20, smoothstep(0.0, 0.6, back));
        C.pos += normalize(vec2(-1.0, 0.16)) * 92.0 * C.s * smoothstep(0.0, 0.5, back);
        vec2 pc = FISTC + rot2(C.roll) * (q - C.pos) / C.s;
        float dc = (pc.x < 0.0 || pc.y < 0.0 || pc.x > 1920.0 || pc.y > 1080.0) ? 60.0 : layerDist(L_FIST, pc) * C.s;
        float ang = atan(pc.y - FISTC.y, pc.x - FISTC.x + 1e-4);
        float tone = dot(pc - FISTC, vec2(0.30, 0.95)) - 70.0 + 46.0 * sin(ang * 5.0 + 0.7);
        vec3 nv = mix(NAVY, NAVY_SH, smoothstep(-e, e, tone));
        float sd = (psh.x < 0.0 || psh.y < 0.0 || psh.x > 1920.0 || psh.y > 1080.0) ? 60.0 : layerDist(L_FIST, psh) * F.s;
        nv = mix(nv, NAVY_SH, 1.0 - smoothstep(-e, e, sd));
        vec4 cuff = celShape(dc, nv, INK, 4.0, e);
        float fold = abs(sin(ang * 6.0 + 1.0 + 0.2 * sin(ang * 13.0))) * 60.0 / 6.0;      // creases running in under the hand
        float fw = 1.6 * smoothstep(-64.0, -14.0, dc / C.s) * step(0.35, fract(ang * 0.955 + 0.2));
        cuff.rgb = mix(cuff.rgb, srgbToLinear(INK), (1.0 - smoothstep(fw - e, fw + e, fold)) * step(0.2, fw));
        cuff.a *= smoothstep(0.02, 0.08, back);
        cuffA = cuff.a;
        lin = over(lin, cuff);
    }

    // ---- the fist. While it flies at the lens it is smeared: larger exposures of itself combed into streaks
    float sm = thrust(f);
    vec2 pf = fistSrc(q, F, f);
    vec4 fs = paintLayer(L_FIST, pf, e / F.s);
    float df = (pf.x < 0.0 || pf.y < 0.0 || pf.x > 1920.0 || pf.y > 1080.0) ? 60.0 : layerDist(L_FIST, pf) * F.s;
    vec3 red = srgbToLinear(BOLT_RED);
    if (sm > 0.22) {
        float angq = atan(q.y - F.pos.y, q.x - F.pos.x + 1e-4);
        float bin = angq * 15.0 + 0.6 * sin(angq * 4.0);
        float tri = 1.0 - abs(2.0 * fract(bin) - 1.0);
        float ln = hash11(floor(bin) + 3.0 * k + 11.0);
        Fist G = F;
        G.s = F.s * (1.0 + sm * 0.50 * ln * ln * ln * pow(tri, 1.6));                 // pointed streaks of the fist's own paint, each its own length
        G.pos = F.pos + vec2(10.0, -2.0) * sm * F.s;
        lin = over(lin, paintLayer(L_FIST, fistSrc(q, G, f), e / G.s));
    }
    float flick = 0.6 + 0.4 * hash11(held(f) * 1.7 + 9.0);
    float figA = max(max(body.a, head.a), cuffA);
    lin += lit * red * (0.10 + 0.7 * hit) * exp(-max(df, 0.0) / (16.0 * sc + 5.0)) * flick * (1.0 - fs.a) * (1.0 - figA);   // glow on the air behind it only
    fs.rgb += lit * red * (0.05 + 0.30 * hit) * exp(min(df, 0.0) / 22.0) * flick;                             // rim light on its edge
    fs.rgb = mix(fs.rgb, srgbToLinear(vec3(1.0, 0.30, 0.26)), 0.8 * zap * (1.0 - smoothstep(-e, e, -df - 11.0 * F.s - 5.0 * F.s * sin(pf.x * 0.03 + pf.y * 0.021))) * step(pf.y, 560.0 + 0.3 * (pf.x - 1285.0)));   // hard red rim on the knuckles when a bolt fires
    lin = over(lin, fs);

    // ---- black lightning: leaves the fist, crawls out of frame, forks, dies; a burst on every hit. Each drawing of a
    // bolt is held for two output frames.
    float fl = held(f);
    for (int i = 0; i < 9; i++) {
        float fi = float(i);
        float life = 3.4 + 2.2 * hash11(fi * 3.1 + 2.0);
        float tt = fl + fi * 2.37 + 20.0;
        float id = floor(tt / life);
        float age = tt - id * life;
        vec3 h1 = hash32(vec2(fi * 13.1 + 1.0, id * 7.7));
        vec3 h2 = hash32(vec2(fi * 5.3 + 40.0, id * 3.1 + 5.0));
        float born = f - age;
        float thr = 0.42 + 0.5 * hitE(born + 0.6, 2.5);
        if (h2.z > thr || age < 0.3) continue;
        // it starts ON a knuckle (six points on the drawn fist) and leaves the way that knuckle faces; two of the nine
        // crawl back over the wrist onto the sleeve instead
        int ki = int(mod(fi + 5.0 * id, 6.0));
        vec2 kl = ki == 0 ? vec2(1125.0, 318.0) : (ki == 1 ? vec2(1290.0, 262.0) : (ki == 2 ? vec2(1445.0, 258.0) : (ki == 3 ? vec2(1595.0, 315.0) : (ki == 4 ? vec2(1665.0, 690.0) : vec2(1480.0, 905.0)))));
        vec2 a = F.pos + rot2(-F.roll) * (kl - FISTC + (h2.xy - 0.5) * 50.0) * F.s;
        vec2 dir = normalize(rot2(-F.roll) * normalize(kl - FISTC) + 0.55 * (h1.xz - 0.5) + vec2(0.25, 0.0));
        vec2 b = a + dir * (1500.0 * mix(0.55, 1.0, sc));
        bool crawl = i >= 7;
        if (crawl) {
            a = F.pos + rot2(-F.roll) * (vec2(830.0, i == 7 ? 420.0 : 700.0) - FISTC) * F.s;
            b = i == 7 ? vec2(700.0, 330.0) + 60.0 * (h1.xz - 0.5) : vec2(640.0, 800.0) + 60.0 * (h1.xz - 0.5);
        }
        float grow = clamp((age + 0.4) / 1.6, 0.0, 1.0);
        float die = 1.0 - smoothstep(life - 1.6, life - 0.2, age);
        float fat = 1.0 + 0.9 * (1.0 - smoothstep(0.6, 2.2, age));                         // fattest as it strikes, then thins
        float w = (7.0 + 34.0 * h2.x * h2.x) * mix(0.6, 1.0, sc) * die * fat * (crawl ? 0.5 : 1.0);
        float seed = fi + id * 1.7 + 0.31 * floor(age / 1.6);
        float amp = 120.0 * mix(0.5, 1.0, sc) * (crawl ? 0.35 : 1.0);
        float d = boltD(q, a, b, seed, amp, w, grow);
        // a fork that leaves the bolt part-way and dies sooner
        if (h1.y > 0.35) {
            float ub = 0.25 + 0.3 * h2.y;
            vec2 ab = b - a;
            vec2 nb = normalize(vec2(-ab.y, ab.x));
            float jg = (zig(ub * 6.0, seed) + 0.5 * zig(ub * 15.0, seed + 3.7) + 0.22 * zig(ub * 41.0, seed + 8.1)) * amp;
            vec2 a2 = a + ab * ub + nb * jg;
            vec2 b2 = a2 + rot2(h1.z < 0.5 ? 0.55 : -0.55) * ab * (0.25 + 0.2 * h2.x);
            float g2 = clamp((age - 0.8) / 1.4, 0.0, 1.0) * (1.0 - smoothstep(life - 2.6, life - 1.4, age));
            if (g2 > 0.02) d = min(d, boltD(q, a2 - normalize(b2 - a2) * w * 0.5, b2, seed + 5.0, amp * 0.45, w * 0.55, g2));
        }
        float rimW = (3.0 + 4.0 * fat) * mix(0.7, 1.0, sc);
        float on = step(1.5, w);
        if (negOn > 0.5) { lin = mix(lin, vec3(1.0), (1.0 - smoothstep(-e, e, d)) * on * (1.0 - fs.a)); continue; }
        // its first drawing lights the skin and cloth it touches: a hard red patch round the root, a band beside the bolt
        float first = 1.0 - smoothstep(1.5, 1.7, age);
        float figAny = max(max(figA, fs.a), 0.0);
        // (on the skin only a rim: inside the fist's edge near the root, and the band beside the bolt)
        float patchL = (1.0 - smoothstep(-e, e, length(q - a) - 330.0 * F.s)) * (1.0 - smoothstep(-e, e, -df - 9.0 * F.s)) * (crawl ? 0.0 : fs.a);
        float bandL = (1.0 - smoothstep(-e, e, d - 1.7 * rimW)) * figAny;
        lin = mix(lin, lin * vec3(1.0, 0.42, 0.38) + red * 0.30, 0.9 * first * on * max(patchL, bandL));
        lin += red * 0.5 * die * exp(-max(d, 0.0) / (10.0 * sc + 3.0)) * on;
        lin = mix(lin, red * 1.2, (1.0 - smoothstep(rimW - e, rimW + e, d)) * on);
        lin = mix(lin, vec3(0.0), (1.0 - smoothstep(-e, e, d)) * on);
    }

    // ---- shards thrown off the impact
    for (int i = 0; i < 14; i++) {
        float fi = float(i);
        vec3 h = hash32(vec2(fi * 9.7 + 3.0, k * 5.0 + 1.0));
        float a0 = mix(-1.95, 2.45, h.x);
        vec2 dir = vec2(cos(a0), sin(a0));
        float dist = (540.0 + 120.0 * h.y) + (500.0 + 900.0 * h.z) * (1.0 - exp(-u / (3.0 + 2.0 * h.y))) * mix(0.5, 1.0, sc);
        vec2 c = FISTC + dir * dist + vec2(0.0, 5.0 * u * u * h.y * sc);
        float len = (26.0 + 40.0 * h.z) * sc * exp(-u / 6.0);
        vec2 ax = rot2(u * (h.y - 0.5) * 0.9) * dir;
        vec2 l = vec2(dot(q - c, ax), dot(q - c, vec2(-ax.y, ax.x)));
        float dd = abs(l.x) / max(len, 0.01) + abs(l.y) / max(len * 0.28, 0.01) - 1.0;
        float px = dd * len * 0.27;
        float life = (1.0 - smoothstep(5.0, 8.5, u));
        lin = mix(lin, red, (1.0 - smoothstep(3.0 * sc - e, 3.0 * sc + e, px)) * life * lit);
        lin = mix(lin, negOn > 0.5 ? vec3(1.0) : vec3(0.0), (1.0 - smoothstep(-e, e, px)) * life);
    }

    // ---- Black Flash: the hit itself is an impact drawing in two tones, black and paper white, for two frames; then
    // a hard cut straight back to colour. Skin, hair and the air turn over (ink lines come out white on black); the
    // jacket keeps its black ink and shadow shapes on white. No gradients, no tint, the same for all four hits.
    if (negOn > 0.5) {
        vec3 s = pow(clamp(lin, 0.0, 1.0), vec3(1.0 / 2.2));
        float l = dot(s, vec3(0.299, 0.587, 0.114));
        float cloth = max(body.a, cuffA) * (1.0 - head.a) * (1.0 - fs.a);
        float v = mix(1.0 - smoothstep(0.30, 0.36, l), smoothstep(0.125, 0.140, l), cloth);
        lin = vec3(v) * vec3(1.0, 0.985, 0.97);
    }
    // the last punch goes through the lens: one impact frame, then the bare white the next cut opens on
    if (f > 35.1) lin = vec3(1.0);
    return lin;
}
