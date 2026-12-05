// g3  SPRING HILL: the sleeping heap, Nanami with his newspaper, one white butterfly (ref/gen/g3.png).
// Every sleeper is its own layer with its own breath and its own business (see RIG.md for the timeline): gust 15-30,
// Todo pats Itadori 27/32, Itadori nuzzles, 36 Nanami turns a page, 45 Nobara curls up, 54 the butterfly lands on
// Gojo's hair and Gojo and Nanami answer. Beats are 9 frames; f is fractional (30 fps sampling).

#define SHOT_GRAIN 0.012
#define SHOT_VIGNETTE 0.16

const float PI = 3.14159265;
const vec2 B_ANCH = vec2(1114.0, 148.0);       // butterfly: its body in the key art
const vec2 B_LAND = vec2(412.0, 506.0);        // where it lands on Gojo's hair
// newspaper
const vec2 SP_T = vec2(1510.0, 568.0);
const vec2 SP_B = vec2(1500.0, 700.0);
const vec2 PG_RT = vec2(1631.0, 497.0);
const vec2 PG_RB = vec2(1592.0, 652.0);
const vec2 PG_LT = vec2(1384.0, 550.0);
const vec2 PG_LB = vec2(1402.0, 668.0);

float cross2(vec2 a, vec2 b) { return a.x * b.y - a.y * b.x; }

// signed distance to a quad (any winding)
float sdQuad(vec2 p, vec2 a, vec2 b, vec2 c, vec2 d) {
    vec2 v[4] = vec2[4](a, b, c, d);
    float dist = 1e9;
    float sgn = 1.0;
    float neg = 0.0, pos = 0.0;
    for (int i = 0; i < 4; i++) {
        vec2 s = v[i], e2 = v[(i + 1) % 4];
        dist = min(dist, sdSegment(p, s, e2));
        float cr = cross2(e2 - s, p - s);
        if (cr < 0.0) neg += 1.0; else pos += 1.0;
    }
    if (neg > 3.5 || pos > 3.5) sgn = -1.0;
    return dist * sgn;
}


// ---------------------------------------------------------------------------------------------------------------
// clocks and curves
// ---------------------------------------------------------------------------------------------------------------
// one breath, x in cycles: quick inhale (40%), slow exhale (60%); 0 = empty, 1 = full
float breath(float x) {
    x = fract(x);
    return x < 0.4 ? 0.5 - 0.5 * cos(PI * x / 0.4) : 0.5 + 0.5 * cos(PI * (x - 0.4) / 0.6);
}
// something lands at frame a: 0, a fast press, a slow release
float press(float f, float a) { return smoothstep(a - 1.2, a, f) * exp(-max(f - a, 0.0) / 3.5); }
// the gust front: reaches x = 300 at frame 15 and travels right; rises in 3 frames, dies slowly
float gst(float x, float f) {
    float u = f - 15.0 - (x - 300.0) / 170.0;
    return smoothstep(0.0, 3.0, u) * exp(-max(u - 3.0, 0.0) / 7.0);
}
// steady breeze, about -1..1, never a pure sine
float wind(float t, float ph) { return 0.5 * sin(t * 3.7 + ph) + 0.3 * sin(t * 6.3 + ph * 1.7) + 0.2 * sin(t * 9.7 + ph * 2.3); }
// the gust's push on hair rooted at x: a shove that swings back and settles
float gustSwing(float x, float f) {
    float g = gst(x, f);
    float u = max(f - 15.0 - (x - 300.0) / 170.0, 0.0);
    return g * (0.65 + 0.35 * cos(u * 0.9));
}
// Todo's sleepy pats: the fist is up while this is > 0; it lands on 27 and 32, and a small third on 35.5
// the page leaf's angle over the spine (0 flat on the right, PI on the left)
float leafTh0(float f) {
    float up = ramp(f, 33.5, 38.5);                                          // carried up by the hand
    float x = clamp((f - 38.2) / 3.8, 0.0, 1.0);
    return PI * (0.5 * up + 0.5 * x * x * (1.6 - 0.6 * x));                  // flops down, accelerating
}
float patUp(float f) { return bump(f, 23.5, 3.5) + 0.8 * bump(f, 28.5, 3.5) + 0.35 * bump(f, 33.0, 2.5); }
float patHit(float f) { return press(f, 27.0) + 0.8 * press(f, 32.0) + 0.3 * press(f, 35.5); }

// ---------------------------------------------------------------------------------------------------------------
// TODO: the pillow. Deep slow breath lifts the chest, the head follows late, the jaw drops on the inhale.
// ---------------------------------------------------------------------------------------------------------------
float todoChestW(vec2 q) { return ellipseMask(q, vec2(930.0, 380.0), vec2(300.0, 240.0), 200.0); }
float todoRise(vec2 q, float f) {
    float sigh = 1.0 + 0.35 * ramp(f, 58.0, 64.0);
    return 14.0 * sigh * breath((f + 5.8) / 52.0) * todoChestW(q);
}
vec2 poseTodo(vec2 q, float t, float f) {
    vec2 p = q;
    float b = breath((f + 5.8) / 52.0);
    float bh = breath((f + 2.8) / 52.0);
    float wC = todoChestW(q);
    p.y += todoRise(q, f);
    p = stretch(p, vec2(960.0, 420.0), vec2(1.0 + 0.035 * b, 1.0 + 0.012 * b), wC);
    // the arm mound gives when the fist lands, lifts a little with it
    p += (vec2(1.5, 4.0) * patUp(f) - vec2(0.0, 2.5) * patHit(f)) * ellipseMask(q, vec2(725.0, 330.0), vec2(70.0, 45.0), 40.0);
    // head: rides late, rolls back as the chest fills
    float wH = ellipseMask(q, vec2(830.0, 285.0), vec2(150.0, 135.0), 60.0);
    p.y += 5.0 * bh * wH;
    p = turn(p, vec2(870.0, 385.0), 0.024 * (bh - 0.4), wH);
    p = jaw(p, vec2(858.0, 324.0), vec2(22.0, 5.0), 1.0 + 0.35 * bh);
    // bun: stiff little knot, shivers in the breeze, bends in the gust
    float aB = 0.045 * wind(t, 1.3) + 0.16 * gustSwing(740.0, f);
    p = sway(p, vec2(748.0, 246.0), 85.0, aB, ellipseMask(q, vec2(735.0, 205.0), vec2(88.0, 70.0), 24.0));
    // the one visible foot: a dream kick on 41, settles
    float aF = 0.15 * bump(f, 41.0, 3.5) - 0.07 * bump(f, 44.5, 4.0) + 0.05 * jiggle(f, 48.0, 2.0, 5.0) + 0.012 * sin(t * 2.3);
    p = turn(p, vec2(1222.0, 672.0), aF, ellipseMask(q, vec2(1258.0, 696.0), vec2(62.0, 50.0), 14.0));
    return p;
}
// his fist on Itadori's hair: rides the wrist, lifts and drops (the pats), squashes on landing
vec2 poseFist(vec2 q, float t, float f) {
    vec2 p = q;
    p.y += todoRise(vec2(745.0, 345.0), f - 1.0);
    float up = patUp(f - 0.6);
    float hit = patHit(f);
    p += vec2(5.0, 16.0) * up - vec2(0.0, 2.5) * hit;
    p.x += 2.2 * sin((f - 23.0) * 1.15) * smoothstep(23.0, 25.0, f) * (1.0 - smoothstep(34.0, 38.0, f));
    p = turn(p, vec2(742.0, 336.0), -0.17 * up + 0.06 * hit, 1.0);
    p = stretch(p, vec2(745.0, 338.0), vec2(1.0 + 0.06 * hit, 1.0 - 0.07 * hit), 1.0);
    return p;
}

// ---------------------------------------------------------------------------------------------------------------
// ITADORI: gets patted, nuzzles into his sleeve
// ---------------------------------------------------------------------------------------------------------------
float itaSmack(float f) { return 0.55 * bump(f, 10.5, 2.5) + 0.40 * bump(f, 13.5, 2.0) + 0.25 * bump(f, 16.0, 2.0); }   // lip smack in his sleep
float itaNuzzle(float f) { return ramp(f, 33.0, 38.5) * (1.0 - 0.55 * ramp(f, 46.0, 62.0)); }
vec2 poseItadori(vec2 q, float t, float f) {
    vec2 p = q;
    float b = breath((f + 11.0) / 30.0);
    float bHd = breath((f + 8.0) / 30.0);                                      // the head follows the shoulder 3 f late
    float wHd = ellipseMask(q, vec2(605.0, 455.0), vec2(165.0, 125.0), 60.0);
    p.y += 5.0 * b * ellipseMask(q, vec2(720.0, 560.0), vec2(130.0, 90.0), 70.0);          // shoulder and sleeve
    p.y += 4.5 * bHd * wHd;
    p = turn(p, vec2(665.0, 525.0), 0.012 * (bHd - 0.5), wHd);
    float wrinkle = bump(f, 55.5, 5.5) + 0.45 * bump(f, 61.5, 3.5);           // the butterfly lands next to him: nose wrinkle
    p = slide(p, vec2(600.0, 492.0), vec2(40.0, 22.0), vec2(0.0, -2.2) * (bump(f, 33.0, 6.0) + 0.6 * bump(f, 40.0, 5.0)) + vec2(0.8, -3.6) * wrinkle);   // nose scrunch: the cheek lifts
    p = slide(p, vec2(560.0, 492.0), vec2(24.0, 14.0), vec2(0.5, 2.2) * wrinkle);            // the near eye squeezes
    // the pats press the head down; it comes back slowly
    float hit = patHit(f);
    p.y -= 7.5 * hit * wHd;
    p = stretch(p, vec2(700.0, 470.0), vec2(1.0 + 0.045 * hit, 1.0 - 0.12 * hit), ellipseMask(q, vec2(725.0, 395.0), vec2(95.0, 60.0), 40.0));
    // nuzzle: the head rolls into the sleeve, the features travel
    float nz = itaNuzzle(f) + 0.25 * bump(f, 30.0, 3.0);
    p = turn(p, vec2(665.0, 525.0), 0.055 * nz, wHd);
    p = slide(p, vec2(600.0, 485.0), vec2(95.0, 72.0), vec2(5.5, 3.0) * nz);
    p = jaw(p, vec2(602.0, 515.0), vec2(17.0, 7.0), 1.0 + 0.7 * bump(f, 35.5, 5.0) + 0.5 * bump(f, 41.5, 4.0) + 0.25 * b + itaSmack(f));
    // hair: short spikes, shiver, bend in the gust, spring after each pat
    float aH = 0.022 * wind(t - length(q - vec2(615.0, 445.0)) * 0.002, 4.1) + 0.085 * gustSwing(610.0, f)
             + 0.05 * jiggle(f, 27.0, 3.2, 6.0) - 0.04 * jiggle(f, 32.0, 3.2, 6.0)
             + 0.012 * sin(atan(q.y - 445.0, q.x - 615.0 + 1e-3) * 7.0 + t * 5.0);
    p = sway(p, vec2(615.0, 448.0), 125.0, aH, 1.0 - smoothstep(470.0, 520.0, q.y - 0.15 * (q.x - 600.0)));
    return p;
}

// ---------------------------------------------------------------------------------------------------------------
// GOJO: flat on his back and pleased with himself
// ---------------------------------------------------------------------------------------------------------------
float gojoRise(vec2 q, float f) { return 11.0 * breath((f + 31.6) / 44.0) * ellipseMask(q, vec2(720.0, 815.0), vec2(270.0, 135.0), 150.0); }
float gojoGrin(float f) { return ramp(f, 55.5, 60.0) * (1.0 - 0.45 * ramp(f, 64.0, 72.0)); }
float gojoHeadRock(float f) { return 2.4 * jiggle(f, 34.5, 1.9, 5.0); }
vec2 poseGojo(vec2 q, float t, float f) {
    vec2 p = q;
    float bl = breath((f + 28.6) / 44.0);
    p.y += gojoRise(q, f);
    float wHd = ellipseMask(q, vec2(520.0, 665.0), vec2(250.0, 150.0), 90.0);
    float land = jiggle(f, 54.0, 2.4, 4.5);
    p.y += 3.4 * bl * wHd;
    p.x -= gojoHeadRock(f) * wHd;                                   // Itadori's fist drags across the blindfold
    p = turn(p, vec2(650.0, 730.0), 0.012 * land + 0.02 * bump(f, 56.0, 9.0), wHd);
    p = slide(p, vec2(595.0, 655.0), vec2(30.0, 18.0), vec2(1.5, -2.5) * gojoGrin(f));          // cheek and mouth corner lift
    // hair: long locks, each on its own phase; the wave runs root to tip; the gust; the landing
    vec2 hr = vec2(545.0, 665.0);
    float hd = length(q - hr);
    float ha = atan(q.y - hr.y, q.x - hr.x + 1e-3);
    float wHair = (1.0 - ellipseMask(q, vec2(600.0, 695.0), vec2(200.0, 112.0), 40.0)) * boxMask(q, vec2(200.0, 440.0), vec2(600.0, 800.0), 24.0);
    float aG = 0.030 * wind(t - hd * 0.0022, 0.4) + 0.016 * sin(ha * 6.0 + t * 4.6) + 0.085 * gustSwing(420.0, f) * sin(ha * 2.0 + 0.6)
             + 0.030 * land;
    p = sway(p, hr, 290.0, aG, wHair);
    float dip = (smoothstep(53.0, 55.0, f) * (0.55 + 0.45 * exp(-max(f - 55.0, 0.0) / 3.0)) + 0.6 * jiggle(f, 55.0, 2.6, 4.0)) * step(53.0, f);
    p.y -= 5.0 * dip * ellipseMask(q, vec2(405.0, 512.0), vec2(55.0, 34.0), 30.0);     // the butterfly's weight on the lock
    
    // flung arm: forearm rolls a little, fingers curl (9-14), flex after the landing
    float fl = bump(f, 8.0, 5.0) - 0.35 * bump(f, 13.0, 4.0) + 0.7 * bump(f, 31.0, 4.5) + bump(f, 56.5, 3.5) - 0.55 * bump(f, 60.0, 4.5) + 0.45 * bump(f, 66.0, 5.0);
    float wArm = boxMask(q, vec2(360.0, 780.0), vec2(640.0, 900.0), 30.0);
    float blA = breath((f + 26.0) / 44.0);                                     // the arm rides the chest 2.6 f late
    p.y += 3.0 * blA * wArm * smoothstep(380.0, 620.0, q.x);
    p = mix(p, bend(p, vec2(590.0, 838.0), vec2(-1.0, 0.08), 0.035 * sin(t * 1.7 + 0.5) + 0.10 * fl - 0.02 * blA, 70.0), wArm);
    p = mix(p, bend(p, vec2(466.0, 852.0), vec2(-1.0, 0.05), -0.42 * fl, 26.0), wArm);
    p = stretch(p, vec2(420.0, 856.0), vec2(1.0 - 0.11 * fl, 1.0 + 0.08 * fl), ellipseMask(q, vec2(418.0, 856.0), vec2(42.0, 38.0), 14.0));
    // boots: a lazy waggle early (left, then right, different lengths), a twitch after the landing
    float wagL = bump(f, 5.0, 8.0) - 0.75 * bump(f, 13.0, 7.0) + 0.4 * bump(f, 20.0, 9.0) + 1.1 * bump(f, 56.0, 3.2) - 0.6 * bump(f, 59.2, 4.5) + 0.25 * jiggle(f, 63.5, 2.2, 5.0);
    float wagR = -0.7 * bump(f, 9.0, 10.0) + 0.5 * bump(f, 19.0, 11.0) - 0.6 * bump(f, 57.5, 4.5) + 0.3 * bump(f, 62.0, 6.0) + 0.1 * sin(t * 1.9);
    wagL += 0.5 * bump(f, 36.0, 6.0);                                         // a slow roll of the foot mid-shot
    wagR += 0.45 * bump(f, 44.0, 7.0);
    p = mix(p, bend(p, vec2(765.0, 926.0), vec2(0.05, 1.0), 0.27 * wagL, 30.0), boxMask(q, vec2(690.0, 880.0), vec2(850.0, 1060.0), 24.0));
    p = mix(p, bend(p, vec2(918.0, 898.0), vec2(0.25, 1.0), 0.22 * wagR, 28.0), boxMask(q, vec2(872.0, 858.0), vec2(1020.0, 1020.0), 22.0));
    return p;
}
// Itadori's fist and sleeve on Gojo's head: rides the head, drags toward his face when he nuzzles, grips
vec2 poseIhand(vec2 q, float t, float f) {
    vec2 p = q;
    float nz = itaNuzzle(f);
    p.y += 3.4 * breath((f + 28.6) / 44.0) + 2.4 * breath((f + 11.0) / 30.0) * smoothstep(620.0, 760.0, q.x);
    p -= vec2(2.0, -1.0) * nz * (1.0 - 0.5 * smoothstep(660.0, 800.0, q.x));
    p.y -= 2.0 * patHit(f) * smoothstep(640.0, 780.0, q.x);
    float grip = bump(f, 34.0, 5.0) + 0.6 * bump(f, 40.0, 5.0);
    p = bend(p, vec2(662.0, 566.0), vec2(-1.0, 0.1), 0.16 * grip - 0.05 * nz, 24.0);
    p = stretch(p, vec2(648.0, 566.0), vec2(1.0 - 0.08 * grip, 1.0 + 0.05 * grip), ellipseMask(q, vec2(622.0, 566.0), vec2(44.0, 38.0), 14.0));
    return p;
}

// ---------------------------------------------------------------------------------------------------------------
// MEGUMI: light sleeper; head on Todo's chest
// ---------------------------------------------------------------------------------------------------------------
vec2 poseMegumi(vec2 q, float t, float f) {
    vec2 p = q;
    float b = breath((f + 20.0) / 34.0);
    float bS = breath((f + 18.5) / 34.0);                                      // shoulder 1.5 f after the chest
    float bH = breath((f + 17.0) / 34.0);                                      // head 3 f after
    p.y += todoRise(q, f - 2.0) * mix(0.15, 0.55, 1.0 - smoothstep(470.0, 650.0, q.y));
    p = stretch(p, vec2(1000.0, 680.0), vec2(1.0 + 0.030 * b, 1.0 + 0.060 * b), ellipseMask(q, vec2(1000.0, 640.0), vec2(180.0, 140.0), 110.0));
    p.y += 6.0 * bS * ellipseMask(q, vec2(1010.0, 560.0), vec2(120.0, 70.0), 60.0);          // the shoulder lifts
    p.y += 2.5 * bH * ellipseMask(q, vec2(888.0, 445.0), vec2(160.0, 120.0), 55.0);
    float cu = ramp(f, 20.0, 25.0) * (1.0 - 0.8 * ramp(f, 31.0, 52.0));
    float wHd = ellipseMask(q, vec2(888.0, 445.0), vec2(160.0, 120.0), 55.0);
    float rub = bump(f, 6.0, 4.0) - 0.8 * bump(f, 10.0, 4.0) + 0.6 * bump(f, 14.0, 4.5) + 0.7 * bump(f, 41.0, 5.0) - 0.4 * bump(f, 46.0, 4.0);
    p = turn(p, vec2(945.0, 535.0), -0.050 * cu + 0.030 * rub, wHd);
    p = slide(p, vec2(880.0, 490.0), vec2(80.0, 60.0), vec2(-3.0, 3.5) * cu + vec2(3.5, -1.5) * rub);
    p = stretch(p, vec2(930.0, 470.0), vec2(1.0 + 0.03 * max(rub, 0.0), 1.0 - 0.03 * max(rub, 0.0)), ellipseMask(q, vec2(935.0, 480.0), vec2(50.0, 40.0), 25.0));   // cheek squashes on Todo
    p = jaw(p, vec2(882.0, 519.0), vec2(11.0, 5.0), 1.0 - 0.5 * cu + 0.5 * bump(f, 50.0, 6.0));
    // the brow knits (eyes squeeze down toward the cheek) while he tucks in, then eases
    float knit = cu + 0.5 * bump(f, 61.0, 6.0);
    p = slide(p, vec2(900.0, 474.0), vec2(30.0, 16.0), vec2(-1.0, 2.6) * knit);
    p = slide(p, vec2(842.0, 506.0), vec2(26.0, 15.0), vec2(1.0, 2.2) * knit);
    vec2 hr = vec2(890.0, 458.0);
    float ha = atan(q.y - hr.y, q.x - hr.x + 1e-3);
    float aH = 0.026 * wind(t - length(q - hr) * 0.002, 2.6) + 0.018 * sin(ha * 5.0 - t * 6.1) + 0.11 * gustSwing(890.0, f);
    p = sway(p, hr, 140.0, aH, 1.0 - smoothstep(428.0, 468.0, q.y));
    // feet rub together late in the shot
    float rubF = bump(f, 59.0, 4.0) - 0.7 * bump(f, 62.5, 4.0) + 0.5 * bump(f, 66.0, 4.5);
    float wFt = ellipseMask(q, vec2(1168.0, 780.0), vec2(58.0, 72.0), 16.0);
    p = turn(p, vec2(1132.0, 762.0), 0.075 * rubF + 0.01 * sin(t * 2.9), wFt);
    p = turn(p, vec2(1150.0, 800.0), -0.10 * rubF, ellipseMask(q, vec2(1162.0, 815.0), vec2(46.0, 30.0), 12.0));
    return p;
}

// ---------------------------------------------------------------------------------------------------------------
// NOBARA: on Gojo's chest; curls up on 45
// ---------------------------------------------------------------------------------------------------------------
float nobCurl(float f) { return snap(f, 45.0, 8.0) * (1.0 - 0.35 * ramp(f, 57.0, 72.0)) - 0.22 * bump(f, 41.5, 3.5); }
vec2 poseNobara(vec2 q, float t, float f) {
    vec2 p = q;
    float b = breath((f + 3.0) / 27.0);
    float cl = nobCurl(f);
    float clLate = nobCurl(f - 2.5);
    float bH = breath((f + 0.5) / 27.0);
    p.y += 0.55 * gojoRise(q, f - 1.5);
    p = stretch(p, vec2(880.0, 800.0), vec2(1.0 + 0.02 * b, 1.0 + 0.085 * b), ellipseMask(q, vec2(880.0, 750.0), vec2(150.0, 85.0), 80.0));
    p.y += 3.0 * bH * ellipseMask(q, vec2(795.0, 655.0), vec2(160.0, 115.0), 55.0);
    // legs draw in about the hip; the skirt is dragged after them, later
    float wLeg = smoothstep(915.0, 965.0, q.x) * smoothstep(815.0, 852.0, q.y - 0.05 * (q.x - 950.0));
    float wSkirt = smoothstep(940.0, 1100.0, q.x) * smoothstep(735.0, 830.0, q.y) * (1.0 - wLeg);
    p = turn(p, vec2(955.0, 852.0), -0.105 * cl, wLeg);
    p = turn(p, vec2(955.0, 852.0), -0.060 * clLate, wSkirt);
    float toe = 0.16 * bump(f, 20.5, 2.5) - 0.06 * bump(f, 23.0, 2.5) + 0.12 * bump(f, 64.0, 2.5) + 0.07 * bump(f, 67.0, 2.0);   // toe twitches
    p = mix(p, bend(p, vec2(1098.0, 884.0), vec2(1.0, 0.35), -0.16 * cl + 0.10 * jiggle(f, 51.0, 2.2, 5.0) + toe, 26.0), boxMask(q, vec2(1050.0, 835.0), vec2(1215.0, 990.0), 20.0) * wLeg);
    // head burrows; mouth moves
    float wHd = ellipseMask(q, vec2(795.0, 655.0), vec2(160.0, 115.0), 55.0);
    p = turn(p, vec2(805.0, 745.0), 0.030 * clLate, wHd);
    p = slide(p, vec2(760.0, 690.0), vec2(80.0, 55.0), vec2(-3.0, 2.0) * clLate);
    p = jaw(p, vec2(752.0, 708.0), vec2(13.0, 7.0), 1.0 + 0.7 * bump(f, 48.0, 5.0) + 0.5 * bump(f, 53.5, 4.0));
    // hair ends and the hem in the breeze and the gust
    float g = gustSwing(900.0, f);
    p = sway(p, vec2(840.0, 590.0), 130.0, 0.030 * wind(t, 5.2) + 0.10 * g, ellipseMask(q, vec2(912.0, 645.0), vec2(42.0, 62.0), 26.0));
    p = sway(p, vec2(700.0, 610.0), 150.0, 0.022 * wind(t, 3.3) + 0.06 * gustSwing(690.0, f), ellipseMask(q, vec2(678.0, 705.0), vec2(30.0, 62.0), 22.0));
    p = sway(p, vec2(1010.0, 745.0), 130.0, 0.02 * wind(t, 6.6) + 0.07 * gustSwing(1090.0, f) * sin(t * 13.0), ellipseMask(q, vec2(1088.0, 806.0), vec2(52.0, 42.0), 26.0) * (1.0 - wLeg));
    return p;
}

// ---------------------------------------------------------------------------------------------------------------
// NANAMI: awake, reading. Scans lines, taps a toe, turns the page on 36, notices the butterfly land.
// ---------------------------------------------------------------------------------------------------------------
float nanLook(float f) { return snap(f, 57.0, 7.0); }
float nanScan(float f) {                                    // along a line slowly, back fast; lines of different lengths
    float a = fract((f + 4.0) / 13.0);
    float s = a < 0.8 ? a / 0.8 : 1.0 - (a - 0.8) / 0.2;
    s = s * s * (3.0 - 2.0 * s);
    return (s - 0.5) * (1.0 - smoothstep(29.0, 33.0, f));
}
vec2 poseNanBody(vec2 q, float t, float f, float flick) {   // returns the paper and body WITHOUT the hand holds
    vec2 p = q;
    float b = breath((f + 15.0) / 38.0);
    float look = nanLook(f);
    float up = 1.0 - smoothstep(590.0, 770.0, q.y);
    p.y += 4.5 * b * up;
    p = stretch(p, vec2(1440.0, 620.0), vec2(1.0 + 0.010 * b, 1.0), up);
    float arm = bump(f, 26.0, 6.0) * 0.4 + bump(f, 31.0, 9.0);                // right arm works the page
    p.y += 3.5 * arm * boxMask(q, vec2(1500.0, 500.0), vec2(1640.0, 640.0), 40.0);
    p = turn(p, vec2(1450.0, 700.0), 0.012 * arm - 0.010 * bump(f, 38.0, 8.0), up);
    // paper and both hands: tremble of a held sheet, a lift before the turn, sinks when he looks away
    float wPap = boxMask(q, vec2(1362.0, 470.0), vec2(1665.0, 705.0), 44.0);
    wPap *= 1.0 - boxMask(q, vec2(1385.0, 460.0), vec2(1505.0, 532.0), 30.0);                 // the collar stays with the chest
    float lift = bump(f, 30.0, 7.0);
    p.y += (3.0 * lift - 6.0 * look + 0.8 * sin(t * 5.1) + 0.5 * sin(t * 8.3)) * wPap;
    p = turn(p, vec2(1500.0, 690.0), 0.012 * lift - 0.02 * look, wPap);
    // the leaf lands on the left page: the whole paper dips and recovers, the left page springs
    p.y -= 3.5 * press(f, 42.0) * wPap;
    float wPageL = (1.0 - smoothstep(1470.0, 1505.0, q.x)) * boxMask(q, vec2(1380.0, 540.0), vec2(1510.0, 690.0), 12.0);
    p = turn(p, SP_B, 0.022 * jiggle(f, 42.0, 3.0, 5.0), wPageL);
    // the gust catches the free corner
    float g = gst(1560.0, f);
    p = sway(p, vec2(1545.0, 600.0), 125.0, (g * (0.05 + 0.05 * sin(t * 21.0)) + 0.008 * wind(t, 7.7)) * (1.0 - step(29.0, f)), boxMask(q, vec2(1535.0, 470.0), vec2(1660.0, 585.0), 26.0));
    // toe taps, irregular
    float tap = bump(f, 2.0, 4.5) + bump(f, 8.5, 4.5) + 0.7 * bump(f, 22.0, 5.0) + bump(f, 46.0, 4.5) + bump(f, 52.0, 4.5);
    p = turn(p, vec2(1528.0, 786.0), 0.07 * tap, ellipseMask(q, vec2(1476.0, 795.0), vec2(60.0, 34.0), 12.0));
    return p;
}
vec2 poseNanHead(vec2 q, float t, float f, float flick) {
    vec2 p = q;
    float bl = breath((f + 12.5) / 38.0);
    float look = nanLook(f);
    float lookE = nanLook(f + 1.5);                             // the face leads the skull
    float sc = nanScan(f);
    float nod = ramp(f, 32.0, 37.0) * (1.0 - ramp(f, 45.0, 55.0));
    float lift = bump(f, 29.0, 8.0);
    p.y += 4.5 * bl + 2.5 * lift - 3.5 * nod;
    vec2 neck = vec2(1452.0, 502.0);
    float trk = leafTh0(f - 1.0) / PI * (1.0 - ramp(f, 46.0, 53.0));          // the head follows the leaf, 1 f late
    float trE = leafTh0(f + 0.5) / PI * (1.0 - ramp(f, 45.0, 52.0));          // the eyes lead it
    float toR = bump(f, 27.0, 9.0) * (1.0 - step(36.0, f));                    // looks to his right hand first
    p = turn(p, neck, 0.016 * sc - 0.030 * lift + 0.075 * nod - 0.055 * look + 0.006 * sin(t * 1.3) - 0.040 * toR + 0.075 * trk, 1.0);
    p = slide(p, vec2(1462.0, 448.0), vec2(105.0, 72.0), vec2(3.5 * sc + 7.0 * toR - 14.0 * trE + 2.0 * bump(f, 30.0, 5.0), 4.5 * nod - 2.0 * lift + 2.5 * sin(PI * trE)) + vec2(-10.0, -2.5) * lookE);
    vec2 hr = vec2(1430.0, 398.0);
    float wH = max(1.0 - smoothstep(372.0, 410.0, q.y), 1.0 - smoothstep(1334.0, 1352.0, q.x));
    float aH = 0.018 * wind(t - length(q - hr) * 0.002, 8.8) + 0.10 * gustSwing(1430.0, f) + 0.03 * jiggle(f, 60.0, 2.5, 6.0);
    p = sway(p, hr, 140.0, aH, wH);
    return p;
}


// ---------------------------------------------------------------------------------------------------------------
// THE PAGE TURN. The leaf is the right page of the art itself, resampled: its point (s along the spine, w out to
// the edge) stands up and goes over the spine by angle th (0 flat on the right, PI flat on the left); the outer
// edge leads or trails by L * w^2, which bows the sheet. Drawn front = the art's right page, back = the art's left
// page turned upside down (a new spread), with the art's own print and an ink edge.
// ---------------------------------------------------------------------------------------------------------------
const vec2 RH_C = vec2(1592.0, 628.0);   // his right hand on the page
const vec2 LH_C = vec2(1406.0, 650.0);   // his left hand
float leafL(float f) {
    return 0.42 * ramp(f, 29.5, 33.5) * (1.0 - ramp(f, 34.0, 36.5))       // the thumb peels the corner up
         + 0.40 * bump(f, 33.5, 5.5)                                         // the hand leads the edge up
         - 0.50 * bump(f, 38.5, 4.0)                                         // falling, the free edge trails (drag)
         - 0.30 * bump(f, 41.8, 2.4) - 0.11 * bump(f, 44.0, 2.2) - 0.03 * bump(f, 46.0, 1.8);   // lands, bounces, settles
}
float leafTh(float w, float th0, float L) { return clamp(th0 + L * w * w, 0.0, PI); }
vec2 spineAt(float s) { return mix(SP_T, SP_B, s); }
vec2 leafP(float s, float w, float th) {
    vec2 sp = spineAt(s);
    vec2 vR = mix(PG_RT, PG_RB, s) - sp;
    vec2 vL = mix(PG_LT, PG_LB, s) - sp;
    float c = cos(th);
    vec2 hz = c >= 0.0 ? c * vR : -c * vL;
    return sp + w * (hz + sin(th) * vec2(-10.0, -64.0));
}
// which leaf point lies under p: scans lines of constant w from the outer edge in; s, w and the pixel distance to
// the nearest free edge come out
bool leafHit(vec2 p, float th0, float L, out float s, out float w, out float dEdge) {
    float prevC = 0.0;
    vec2 pA = vec2(0.0), pB = vec2(0.0);
    s = 0.0; w = 0.0; dEdge = 0.0;
    float dOut = 0.0;
    for (int i = 0; i <= 40; i++) {
        float wi = 1.0 - float(i) / 40.0;
        float th = leafTh(wi, th0, L);
        vec2 A = leafP(0.0, wi, th);
        vec2 B = leafP(1.0, wi, th);
        float c = cross2(B - A, p - A) / max(length(B - A), 1e-3);
        if (i == 0) dOut = abs(c);
        if (i > 0 && c * prevC <= 0.0) {
            float den = prevC - c;
            float k = abs(den) > 1e-5 ? prevC / den : 0.0;
            float ww = 1.0 - (float(i - 1) + k) / 40.0;
            vec2 Am = mix(pA, A, k), Bm = mix(pB, B, k);
            vec2 ab = Bm - Am;
            float len = max(length(ab), 1e-3);
            float ss = dot(p - Am, ab) / (len * len);
            if (ss >= 0.0 && ss <= 1.0) {
                s = ss; w = ww;
                dEdge = min(min(ss * len, (1.0 - ss) * len), i <= 2 ? dOut : 1e3);
                return true;
            }
        }
        prevC = c; pA = A; pB = B;
    }
    return false;
}
// a point on the art's right / left page, from page coordinates
vec2 rightPage(float s, float w) { return mix(spineAt(s), mix(PG_RT, PG_RB, s), w); }
vec2 leftPage(float s, float w) { return mix(spineAt(s), mix(PG_LT, PG_LB, s), w); }
// print of the leaf's front: the right page, with the paper above his thumb standing in for the thumb
vec4 leafFront(float s, float w, float e) {
    vec2 src = rightPage(mix(0.03, 0.97, s), 0.96 * w);
    src.y -= 62.0 * ellipseMask(src, RH_C, vec2(30.0, 40.0), 10.0);
    return paintLayer(L_NBODY, src, e);
}
// print of the leaf's back (and the new left page): the art's left page upside down, the left thumb taken out
vec4 leafBack(float s, float w, float e) {
    vec2 src = leftPage(mix(0.95, 0.06, s), mix(0.03, 0.95, w));
    src.x += 48.0 * ellipseMask(src, LH_C, vec2(34.0, 38.0), 10.0);
    return paintLayer(L_NBODY, src, e);
}
// the next right page: the art's right page upside down, the thumb taken out
vec4 newRight(float s, float w, float e) {
    vec2 src = rightPage(mix(0.93, 0.07, s), 0.94 * w);
    src.x -= 50.0 * ellipseMask(src, RH_C, vec2(32.0, 42.0), 10.0);
    return paintLayer(L_NBODY, src, e);
}
// his skin, sleeve and ink inside a hand ellipse (repainted over the leaf so the thumbs stay on top)
float handKey(vec3 c) {
    float lum = dot(c, vec3(0.2126, 0.7152, 0.0722));
    float skin = smoothstep(0.22, 0.30, c.r - c.b) * (1.0 - smoothstep(-0.02, 0.04, c.g - c.r));
    return max(max(skin, smoothstep(0.08, 0.14, c.b - c.r)), 1.0 - smoothstep(0.07, 0.13, lum));
}
const vec2 WR_R = vec2(1599.0, 646.0);   // his right wrist (behind the knee in the art)
// the right forearm, drawn: sleeve from behind the knee up to the wrist, a strip of blue shirt cuff, the art's ink
vec4 forearm(vec2 p, vec2 wr, float e) {
    vec2 el = vec2(1630.0, 712.0);
    vec2 ax = normalize(wr - el);
    float h = clamp(dot(p - el, ax), 0.0, length(wr - el) + 4.0);
    float d = length(p - (el + ax * h)) - mix(16.0, 12.5, h / max(length(wr - el), 1.0));
    float u = dot(p - wr, ax);                                               // 0 at the wrist, < 0 toward the elbow
    vec3 fill = mix(vec3(0.80, 0.725, 0.665), vec3(0.68, 0.62, 0.57), smoothstep(-2.0, 6.0, dot(p - el, vec2(ax.y, -ax.x))));
    vec3 cuff = mix(vec3(0.30, 0.44, 0.56), vec3(0.38, 0.57, 0.72), smoothstep(-3.0, 3.0, dot(p - el, vec2(-ax.y, ax.x))));
    fill = mix(fill, cuff, smoothstep(-6.5, -5.5, u));                        // the shirt cuff
    vec4 c = celShape(d, srgbToLinear(fill), srgbToLinear(vec3(0.12, 0.10, 0.09)), 1.8, e);
    float cuffLine = (1.0 - smoothstep(0.7, 0.7 + e, abs(u + 6.0))) * step(d, 0.0);   // the sleeve's edge over the cuff
    c.rgb = mix(c.rgb, srgbToLinear(vec3(0.12, 0.10, 0.09)), cuffLine);
    return c;
}

// A drawn open mouth hanging under a sleeper's mouth line: c = middle of the line, hw = half width, tilt = the
// line's slope, open 0..1. Dark mouth, a touch of tongue, the art's red-brown line.
vec4 mouthOpen(vec2 p, vec2 c, float hw, float tilt, float open, float e) {
    if (open < 0.02) return vec4(0.0);
    vec2 l = rot2(-tilt) * (p - c);
    float h = max(open * hw * 0.85, 0.4);
    vec2 r = vec2(hw * (0.62 + 0.30 * open), 0.5 * h);
    vec2 u = l - vec2(0.0, 0.5 * h);
    float d = sdEllipse(u, r);
    d = max(d, -l.y - 0.6);                                          // flat top: the drawn line is its lip
    vec3 inside = mix(vec3(0.42, 0.14, 0.13), vec3(0.86, 0.47, 0.46), smoothstep(0.15, 0.95, u.y / max(r.y, 0.3)) * smoothstep(0.3, 0.7, open));
    vec4 m = celShape(d, inside, vec3(0.29, 0.13, 0.10), 1.3, e);
    m.a *= smoothstep(0.03, 0.22, open);
    return m;
}

// one petal of the painting's blossom: local coordinates (petal along +x), size rr, tumble 0..1 (1 = flat on)
vec4 petalShape(vec2 l, float rr, float tumble, float e) {
    float ry = rr * 0.48 * max(tumble, 0.12);
    float d = (length(l / vec2(rr, ry)) + 0.22 * l.x / rr - 1.0) * ry;
    d = max(d, -(length(l - vec2(rr * 1.02, 0.0)) - 0.24 * rr));     // the notch at the tip
    vec3 fill = mix(vec3(0.99, 0.86, 0.89), vec3(0.96, 0.66, 0.75), 1.0 - smoothstep(-0.9, 0.3, l.x / rr));
    fill = mix(fill, fill * vec3(0.93, 0.88, 0.90), (1.0 - tumble) * 0.6);   // edge-on: the shaded side
    return celShape(d, fill, vec3(0.80, 0.45, 0.55), 0.9, e);
}

// the white butterfly, taken from the key art: position b, heading a, wing opening fl (1 = as drawn), size sc
vec4 butterfly(vec2 q, vec2 b, float a, float fl, float sc, float e) {
    vec2 l0 = rot2(a) * (q - b) / sc;
    if (abs(l0.x) > 70.0 || abs(l0.y) > 90.0) return vec4(0.0);
    vec2 l = vec2(l0.x / fl, l0.y);
    vec4 w = paintLayer(L_BUTTERFLY, B_ANCH + l, e / sc);
    w.rgb *= mix(0.74, 1.0, smoothstep(0.30, 0.75, fl));                   // half-open and edge-on: the shaded underside
    vec2 sp = B_ANCH + l0;                                                  // body, antennae: as drawn
    float dB = sdSegment(sp, vec2(1086.0, 139.5), vec2(1154.0, 153.0));
    vec4 bd = paintLayer(L_BUTTERFLY, sp, e / sc);
    float dark = 1.0 - smoothstep(0.10, 0.30, dot(bd.rgb, vec3(0.2126, 0.7152, 0.0722)));
    bd.a *= dark * (1.0 - smoothstep(4.0, 6.0, dB));
    float A = bd.a + w.a * (1.0 - bd.a);
    return vec4((bd.rgb * bd.a + w.rgb * w.a * (1.0 - bd.a)) / max(A, 1e-3), A);
}

// one sheet of drifting petals; cs = cell size, r = petal size. Slow spin and tumble so 30 fps reads smooth.
vec4 petals(vec2 q, float t, float cs, float r, vec2 vel, float seed, float e, float dens) {
    vec2 pq = q - vel * t;
    vec2 u = pq / cs;
    float wav = 0.18 * sin(u.x * 1.7 + seed);
    u.y += wav;
    vec2 id = floor(u);
    vec3 rnd = hash32(id + seed);
    if (rnd.z > dens) return vec4(0.0);
    float hh = hash12(id + seed + 31.7);
    vec2 c = (id + 0.25 + 0.5 * rnd.xy) * cs;
    pq.y += wav * cs;
    c += vec2(0.06 * cs * sin(t * (1.1 + hh) + 4.0 * hh), 0.12 * cs * sin(t * (1.3 + hh) + 6.0 * hh));
    float spin = t * (0.8 + 0.9 * hh) * (rnd.x > 0.5 ? 1.0 : -1.0) + 6.28 * rnd.x;
    float tumble = 0.25 + 0.75 * abs(cos(t * (1.0 + 0.9 * rnd.y) + 6.28 * hh));
    float rr = r * (0.75 + 0.5 * hh);
    return petalShape(rot2(spin) * (pq - c), rr, tumble, e);
}
// a petal that comes down and stays on someone: pos = its fall path (q space) until it lands at frame fl, then it
// rides the posed layer coordinate pp at rest point rest
vec4 restingPetal(vec2 q, vec2 pp, vec2 rest, vec2 from, float fl, float ang, float rr, float f, float e) {
    float k = ramp(f, fl - 2.5, fl);
    float x = clamp((fl - f) / 22.0, 0.0, 1.0);                           // 1 .. 0 over the last 22 frames of the fall
    vec2 pos = rest + from * x + vec2(22.0 * sin(x * 7.0), 10.0 * sin(x * 11.0)) * x;
    vec2 l = mix(q - pos, pp - rest, k);
    float a = mix(ang + 2.6 * x + 0.5 * sin(x * 9.0), ang, k);
    float tb = mix(0.3 + 0.7 * abs(cos(x * 6.0)), 1.0, k);
    vec4 c = petalShape(rot2(a) * l, rr, tb, e);
    c.a *= smoothstep(fl - 22.0, fl - 19.0, f);                           // fades in high up at the start of its path
    return c;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- beats ----
    float flick = ramp(f, 29.5, 33.5) * (1.0 - ramp(f, 34.0, 38.0));           // the thumb peels the page
    float th0 = leafTh0(f);
    float L = leafL(f);
    float thE = leafTh(1.0, th0, L);                                           // the outer edge's angle
    float turning = step(29.5, f);
    float landed = step(54.0, f);
    float landK = landed * exp(-(f - 54.0) / 5.0);

    // ---- camera: a small eased push toward the heap, so the breathing reads; handheld breath; a lean on 54 ----
    float cu = ramp(f, -4.0, 66.0);
    vec2 c = mix(vec2(962.0, 552.0), vec2(938.0, 574.0), cu);
    float vh = mix(1000.0, 948.0, cu);
    c += vec2(2.6 * sin(t * 1.3) + 1.2 * sin(t * 2.9), 2.0 * sin(t * 1.9 + 1.0) + 0.8 * sin(t * 3.7));
    vh *= 1.0 - 0.012 * landK;
    float roll = 0.0035 * sin(t * 0.9);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);
    q = clamp(q, vec2(0.5), REF_SIZE - 0.5);

    // ---- poses ----
    vec2 pT = poseTodo(q, t, f);
    vec2 pI = poseItadori(q, t, f);
    vec2 pF = poseFist(q, t, f);
    vec2 pM = poseMegumi(q, t, f);
    vec2 pG = poseGojo(q, t, f);
    vec2 pIh = poseIhand(q, t, f);
    vec2 pNo = poseNobara(q, t, f);
    vec2 pN0 = poseNanBody(q, t, f, flick);
    vec2 pNh = poseNanHead(q, t, f, flick);
    // his hands: the right thumb rides the leaf's edge up and lets go; the left reaches in and pins the landed page
    float hold = ramp(f, 30.0, 31.5) * (1.0 - ramp(f, 36.8, 39.8));
    vec2 offR = (leafP(0.5, 1.0, thE) - leafP(0.5, 1.0, 0.0)) * hold * turning;
    offR *= min(1.0, 24.0 / max(length(offR), 1e-3));
    offR += vec2(3.0, -2.5) * bump(f, 25.5, 5.0) + vec2(0.0, 3.0) * jiggle(f, 39.5, 2.2, 5.0);   // the wrist cocks; drops back and settles
    float angR = 0.14 * bump(f, 25.5, 5.0) - 0.42 * hold * smoothstep(0.0, 1.2, thE) + 0.06 * jiggle(f, 39.5, 2.2, 5.0);
    vec2 pHand = turn(q - offR, WR_R, angR, 1.0);
    float grip = bump(f, 41.8, 4.0) - 0.3 * bump(f, 45.5, 3.0);                // the left hand re-grips as the page lands
    vec2 offL = vec2(9.0, -4.0) * bump(f, 38.0, 4.0) + vec2(4.0, 1.5) * ramp(f, 41.0, 42.3) * (1.0 - ramp(f, 47.0, 55.0)) + vec2(0.0, 1.5) * grip;
    vec2 pLh = stretch(turn(q - offL, vec2(1395.0, 680.0), 0.06 * grip, 1.0), vec2(1400.0, 650.0), vec2(1.0 - 0.05 * grip, 1.0 + 0.04 * grip), 1.0);
    vec2 pN = pN0;
    vec2 pHs = pHand + (pN0 - q);                                              // the moved hand's source point
    float handMoved = smoothstep(0.02, 0.25, hold);                          // carrying the leaf: drawn whole, on top
    pN = mix(pN, pHs, ellipseMask(pHand, RH_C, vec2(30.0, 40.0), 12.0) * (1.0 - handMoved));   // small moves: warp in place
    float mRest = ellipseMask(pN0, RH_C + vec2(2.0, -4.0), vec2(27.0, 33.0), 2.0) * handMoved;
    bool grassSide = cross2(PG_RB - PG_RT, pN0 - PG_RT) < 0.0;                // the paper side is under the lifted leaf
    pN = mix(pN, pLh + (pN0 - q), ellipseMask(pLh, LH_C, vec2(32.0, 38.0), 12.0));
    float nearFig = max(ellipseMask(q, vec2(780.0, 600.0), vec2(520.0, 400.0), 120.0), ellipseMask(q, vec2(1480.0, 560.0), vec2(190.0, 280.0), 80.0));

    // ---- the hill: wind waves bend the grass, the gust front rolls across as a bright band, flowers nod ----
    float hillY = 85.0 + 0.165 * (q.x - 420.0) + 0.00012 * pow(max(q.x - 1300.0, 0.0), 2.0);
    float grass = smoothstep(0.0, 60.0, q.y - hillY);
    float tree = 1.0 - 0.6 * boxMask(q, vec2(-50.0, -50.0), vec2(640.0, 215.0), 40.0);
    float nearK = 0.75 + 1.1 * smoothstep(620.0, 1080.0, q.y);
    vec2 wd = normalize(vec2(1.0, 0.30));
    float nz = fbm(q * 0.0034 + vec2(3.0, 0.0), 3);
    float ph = dot(q, wd) * 0.0105 - t * 3.4 + 2.4 * nz;
    float ph2 = dot(q, vec2(0.8, -0.6)) * 0.027 - t * 5.3 + 3.0 * nz;
    float calm = mix(1.0, 0.45, nearFig);
    float gq = gst(q.x - 0.25 * (q.y - 600.0), f);
    float amp = grass * tree * calm * nearK * (1.0 + 2.6 * gq);
    vec2 qb = q + amp * (vec2(4.6, 1.0) * sin(ph) + vec2(1.4, -0.9) * sin(ph2)) + grass * calm * nearK * vec2(7.0, 1.5) * gq;
    qb += vec2(74.0, -14.0) * ellipseMask(q, vec2(1116.0, 122.0), vec2(40.0, 40.0), 14.0);   // the art's butterfly leaves the sky
    float treeM = boxMask(q, vec2(-80.0, -80.0), vec2(690.0, 232.0), 70.0);
    float sky = (1.0 - smoothstep(-70.0, -10.0, q.y - hillY)) * (1.0 - treeM);
    qb.x -= sky * (14.0 * f / 72.0 - 3.0);
    qb += treeM * smoothstep(0.0, 500.0, q.x) * vec2(1.5 * wind(t, 2.2) + 6.0 * gst(300.0, f + 4.0), 3.0 * wind(t - q.x * 0.002, 0.9) + 6.0 * gst(300.0, f + 3.0) * sin(t * 6.0));
    qb = clamp(qb, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    float crest = sin(ph - 0.9);
    lin *= 1.0 + grass * (0.070 * crest + 0.028 * sin(ph2)) * (1.0 + 0.8 * gq) + 0.10 * grass * gq * (0.6 + 0.4 * crest);
    float streak = pow(max(crest, 0.0), 6.0) * smoothstep(0.1, 0.6, valueNoise(vec2(dot(q, wd) * 0.02 - t * 2.0, dot(q, vec2(-wd.y, wd.x)) * 0.11)));
    lin += srgbToLinear(vec3(0.82, 0.95, 0.52)) * (0.050 + 0.08 * gq) * streak * grass * calm;

    // ---- the pile, back to front, each with its own drawn mouth ----
    vec4 lay = paintLayer(L_TODO, pT, e);
    lin = over(lin, lay);
    {
        float bT = breath((f + 5.8) / 52.0);
        float op = 0.75 * (1.0 - smoothstep(0.12, 0.55, bT)) + 0.35 * bump(f, 58.0, 12.0);
        vec4 m = mouthOpen(pT, vec2(858.0, 323.0), 9.0, 0.05, op, e); m.a *= lay.a; lin = over(lin, m);
        vec4 pe = restingPetal(q, pT, vec2(1012.0, 318.0), vec2(-170.0, -250.0), 30.0, 0.7, 10.0, f, e); pe.a *= lay.a; lin = over(lin, pe);
    }
    vec4 ita = paintLayer(L_ITADORI, pI, e);
    lin = over(lin, ita);
    {
        vec4 m = mouthOpen(pI, vec2(601.0, 515.0), 7.0, -0.25, 0.8 * bump(f, 35.0, 4.5) + 0.55 * bump(f, 41.0, 4.0) + 0.6 * itaSmack(f), e); m.a *= ita.a; lin = over(lin, m);
        // a petal rests on his cheek; the gust lifts it off at 17
        float fr = 34.0 - f;
        vec4 pe = restingPetal(q, pI, vec2(662.0, 470.0), vec2(180.0, -200.0), 17.0, -0.4, 9.0, fr, e);
        pe.a *= mix(ita.a, 1.0, step(17.5, f)) * (1.0 - smoothstep(36.0, 39.0, f));
        vec4 pes = restingPetal(q - vec2(2.5, 4.0), pI - vec2(2.5, 4.0), vec2(662.0, 470.0), vec2(180.0, -200.0), 17.0, -0.4, 9.0, fr, 3.0 * e);
        lin *= 1.0 - 0.20 * pes.a * ita.a * (1.0 - smoothstep(36.0, 39.0, f));
        lin = over(lin, pe);
        vec2 sp = (q - vec2(748.0, 392.0)) / vec2(46.0, 30.0);                 // the lifted fist's shadow on his hair
        lin *= 1.0 - 0.22 * clamp(patUp(f), 0.0, 1.0) * exp(-dot(sp, sp)) * ita.a;
    }
    lin = over(lin, paintLayer(L_TFIST, pF, e));
    lin = mix(lin, srgbToLinear(vec3(0.114, 0.114, 0.13)), ellipseMask(q, vec2(818.0, 547.0), vec2(44.0, 22.0), 5.0));
    lay = paintLayer(L_MEGUMI, pM, e);
    lin = over(lin, lay);
    { vec4 m = mouthOpen(pM, vec2(882.0, 520.0), 6.0, -0.1, 0.6 * bump(f, 49.0, 6.0) + 0.3 * bump(f, 60.0, 5.0), e); m.a *= lay.a; lin = over(lin, m); }
    lay = paintLayer(L_GOJO, pG, e);
    lin = over(lin, lay);
    {
        // a chin under the smile: a short soft jaw line with its shadow, so the face reads as a face and not a snout
        float dc = sdSegment(pG, vec2(598.0, 697.0), vec2(622.0, 694.0));
        dc = min(dc, sdSegment(pG, vec2(622.0, 694.0), vec2(642.0, 684.0)));
        float side = smoothstep(-1.0, 3.0, pG.y - (697.0 - 0.25 * (pG.x - 598.0)));
        float shd = (1.0 - smoothstep(0.0, 9.0, dc)) * side * ellipseMask(pG, vec2(620.0, 700.0), vec2(34.0, 14.0), 6.0);
        float ln = (1.0 - smoothstep(0.7, 0.7 + 1.2 * e, dc)) * 0.85;
        vec3 c0 = mix(lin, lin * srgbToLinear(vec3(0.93, 0.80, 0.76)), shd * lay.a);
        lin = mix(c0, srgbToLinear(vec3(0.52, 0.30, 0.26)), ln * lay.a);
        // the slack mouth opens at the smile's inner corner, above the chin
        vec4 m = mouthOpen(pG, vec2(590.0, 657.5), 11.0, -0.36, 0.75 * gojoGrin(f), e); m.a *= lay.a; lin = over(lin, m);
    }
    lin = over(lin, paintLayer(L_IHAND, pIh, e));
    lay = paintLayer(L_NOBARA, pNo, e);
    lin = over(lin, lay);
    {
        vec4 m = mouthOpen(pNo, vec2(754.0, 709.0), 6.0, -0.35, 0.7 * bump(f, 47.5, 5.0) + 0.5 * bump(f, 53.0, 4.0), e); m.a *= lay.a; lin = over(lin, m);
        vec4 pe = restingPetal(q, pNo, vec2(858.0, 598.0), vec2(-150.0, -260.0), 47.0, 2.2, 10.0, f, e); pe.a *= lay.a; lin = over(lin, pe);
    }

    // ---- Nanami ----
    vec4 nan = paintLayer(L_NBODY, pN, e);
    nan.a *= mix(smoothstep(494.0, 500.0, pN.y), 1.0, smoothstep(1555.0, 1570.0, pN.x));
    if (grassSide) nan.a *= 1.0 - mRest;                                      // the moved hand leaves grass behind
    lin = over(lin, nan);
    float sR, wR, dR;
    if (turning > 0.5 && leafHit(pN0, 0.0, 0.0, sR, wR, dR)) {                  // the next page shows where the leaf has left
        vec4 np = newRight(sR, wR, e);
        float a = smoothstep(0.08, 0.13, thE) * smoothstep(0.02, 0.05, sR) * (1.0 - smoothstep(0.95, 0.98, sR)) * (1.0 - smoothstep(0.93, 0.96, wR));
        lin = over(lin, vec4(np.rgb, a * np.a));
    }
    {   // his collar comes up under the left jaw, so no grass shows between head and body at any turn
        vec2 A = vec2(1333.0, 536.0), B = vec2(1341.0, 492.0), C = vec2(1376.0, 474.0), D = vec2(1412.0, 503.0);
        float dq = sdQuad(pN0, A, B, C, D);
        float dOut = sdSegment(pN0, A, B + vec2(1.5, -6.0));                   // the new outer contour
        vec3 jk = mix(vec3(0.855, 0.78, 0.729), vec3(0.70, 0.635, 0.585), 1.0 - smoothstep(484.0, 506.0, pN0.y));   // the head's shadow on the collar
        float a = 1.0 - smoothstep(-0.5 * e, 0.5 * e, dq);
        vec3 col = mix(srgbToLinear(jk), srgbToLinear(vec3(0.12, 0.10, 0.09)), 1.0 - smoothstep(1.0, 1.0 + 1.2 * e, dOut));
        lin = over(lin, vec4(col, a));
    }
    {   // his neck, drawn, in the shadow of the chin
        float dn = sdSegment(0.5 * (pNh + pN0), vec2(1408.0, 494.0), vec2(1474.0, 496.0)) - 16.0;
        lin = over(lin, vec4(srgbToLinear(vec3(0.88, 0.72, 0.62)), (1.0 - smoothstep(-1.0, 1.0, dn)) * (1.0 - smoothstep(504.0, 508.0, pN0.y))));
    }
    vec4 nh = paintLayer(L_NHEAD, pNh, e);
    {   // a glint crosses his lenses as the head turns toward the pile
        float sweep = clamp((f - 57.0) / 7.0, 0.0, 1.0);
        float lens = max(ellipseMask(pNh, vec2(1437.0, 461.0), vec2(24.0, 12.0), 3.0), ellipseMask(pNh, vec2(1511.0, 445.0), vec2(18.0, 12.0), 3.0));
        float band = pNh.x + 0.8 * (pNh.y - 450.0) - mix(1395.0, 1560.0, sweep);
        float gl = (1.0 - smoothstep(4.0, 9.0, abs(band))) * lens * smoothstep(56.5, 57.5, f) * (1.0 - smoothstep(63.5, 64.5, f));
        nh.rgb = mix(nh.rgb, vec3(1.0), 0.75 * gl);
    }
    {   // the jaw line, drawn in the head's own space
        float dj = min(min(sdSegment(pNh, vec2(1396.0, 498.0), vec2(1427.0, 503.5)), sdSegment(pNh, vec2(1427.0, 503.5), vec2(1465.0, 505.5))),
                       min(sdSegment(pNh, vec2(1465.0, 505.5), vec2(1490.0, 499.5)), sdSegment(pNh, vec2(1490.0, 499.5), vec2(1507.0, 491.0))));
        dj = min(dj, sdSegment(pNh, vec2(1507.0, 491.0), vec2(1523.0, 470.0)));
        float ja = 1.0 - smoothstep(1.0, 1.0 + 1.2 * e, dj);
        nh = vec4(mix(nh.rgb, srgbToLinear(vec3(0.13, 0.10, 0.09)), ja), max(nh.a, ja));
    }
    lin = over(lin, nh);

    // ---- his right forearm comes out from behind the knee while the hand carries the page ----
    {
        float show = handMoved;
        if (show > 0.0) {
            vec4 fa = forearm(pN0, WR_R + offR, e);
            fa.a *= show * (1.0 - smoothstep(-1.0, 1.0, pN0.y - (649.0 + 0.5 * (pN0.x - 1600.0))));
            lin = over(lin, fa);
        }
    }

    // ---- the leaf ----
    if (turning > 0.5) {
        float sL, wL, dL;
        // its shadow on the paper below while it is up
        float sS, wS, dS;
        if (th0 + L > 0.05 && th0 < PI - 0.02 && leafHit(pN0 + vec2(-9.0, -11.0) * sin(clamp(thE, 0.0, PI)), th0, L, sS, wS, dS))
            lin *= 1.0 - 0.20 * sin(clamp(thE, 0.0, PI)) * nan.a;
        if (leafHit(pN0, th0, L, sL, wL, dL)) {
            float th = leafTh(wL, th0, L);
            float ct = cos(th);
            vec4 pg = ct >= 0.0 ? leafFront(sL, wL, e) : leafBack(sL, wL, e);
            vec3 col = pg.rgb * (0.80 + 0.20 * abs(ct)) * (0.95 + 0.07 * wL);
            float inkA = smoothstep(0.06, 0.25, abs(sin(th)) + step(PI - 0.05, th0));
            float ink = (1.0 - smoothstep(1.6, 1.6 + 1.2 * e, dL)) * inkA;
            col = mix(col, srgbToLinear(vec3(0.12, 0.11, 0.10)), ink);
            float a = smoothstep(0.0, 0.08, thE) * smoothstep(-0.5 * e, 0.6 * e, dL + 0.5);
            lin = over(lin, vec4(col, a));
        }
        // thumbs over the paper
        vec4 hR = paintLayer(L_NBODY, pN, e);
        float kL = handKey(hR.rgb) * ellipseMask(pN, LH_C, vec2(30.0, 36.0), 6.0) * hR.a;
        lin = over(lin, vec4(hR.rgb, kL));
    }
    if (handMoved > 0.0) {   // his right hand, whole, with its own ink, on top of the leaf and its forearm
        vec4 hh = paintLayer(L_NBODY, pHs, e);
        float m = ellipseMask(pHs, RH_C + vec2(2.0, -4.0), vec2(26.0, 32.0), 3.0) * (1.0 - smoothstep(643.0, 647.0, pHs.y));
        lin = over(lin, vec4(hh.rgb, handKey(hh.rgb) * m * hh.a));
    }

    // ---- light: warm sun from the upper left, one soft cloud shadow crossing the hill ----
    float cl = smoothstep(0.05, 0.50, fbm((q - vec2(t * 95.0 - 420.0, t * 30.0)) * 0.0017, 3));
    lin *= mix(vec3(1.0), vec3(0.86, 0.91, 0.96), 0.50 * cl * smoothstep(-30.0, 60.0, q.y - hillY));
    float sun = dot(q - vec2(960.0, 540.0), normalize(vec2(-0.6, -0.8))) / 900.0;
    lin *= mix(vec3(0.975, 0.985, 1.01), vec3(1.045, 1.02, 0.955), smoothstep(-1.0, 1.0, sun));

    // ---- butterfly: flutters down from the sky over the heap, brakes, lands on Gojo's hair on 54 and folds ----
    {
        vec2 lp = poseGojo(B_LAND, t, f);
        vec2 land = B_LAND + (B_LAND - lp);
        float ph = 6.2831853 * (min(f, 46.0) / 4.4 + max(f - 46.0, 0.0) / 5.6 + 0.05 * sin(f * 0.4));
        float beat = 0.5 + 0.5 * cos(ph);                                     // 1 = wings up and open
        float x = clamp((f - 1.0) / 53.0, 0.0, 1.0);
        float u = 0.45 * x + 0.55 * x * x * (3.0 - 2.0 * x);                  // steady glide, brakes into the landing on 54
        vec2 P0 = B_ANCH, P1 = vec2(820.0, 70.0), P2 = vec2(500.0, 310.0);
        float v = 1.0 - u;
        vec2 b = v * v * v * P0 + 3.0 * v * v * u * P1 + 3.0 * v * u * u * P2 + u * u * u * land;
        float free = 1.0 - smoothstep(0.86, 1.0, u);
        b += free * sin(PI * u) * vec2(26.0 * sin(f * 0.33 + 0.4) + 8.0 * sin(f * 0.8), 18.0 * sin(f * 0.52 + 1.3));
        b.y += free * (6.0 * sin(ph + 0.9) + 20.0 * bump(f, 17.0, 6.0) - 6.0 * bump(f, 23.0, 5.0) + 14.0 * bump(f, 37.0, 5.5));   // each beat lifts it; two stalls
        b.y += 2.5 * jiggle(f, 54.0, 3.0, 6.0) + 5.0 * ramp(f, 52.0, 59.0);                                 // touchdown on the springy lock
        float fl = 0.30 + 0.70 * beat;
        float fold = ramp(f, 52.0, 59.0);
        fl = mix(fl, 0.30, fold);
        fl += 0.55 * bump(f, 63.0, 8.0) * fold;                                 // one slow open and close at rest
        float head = mix(-0.30 * sin(PI * u) + 0.15 * sin(f * 0.37) + 0.06 * sin(ph), 0.12 + 0.03 * jiggle(f, 54.0, 2.0, 4.0), fold);
        float sz = mix(1.0, 1.3, u);
        // shadow: on the grass in flight, a small contact shade on the hair once down
        vec2 sp = (q - b - vec2(16.0, 46.0) * (1.0 - fold) - vec2(2.0, 13.0) * fold) / vec2(mix(20.0 * max(fl, 0.4), 10.0, fold), mix(8.0, 4.0, fold));
        lin *= 1.0 - mix(0.13 * grass, 0.12, fold) * exp(-dot(sp, sp));
        lin = over(lin, butterfly(q, b, head, fl, sz, e));
    }

    // ---- petals: two sheets drifting down-wind, the near one bigger and faster; they speed up in the gust ----
    {
        vec2 vel = vec2(110.0, 40.0);
        float tg = t + 0.35 * (smoothstep(14.0, 24.0, f) + smoothstep(18.0, 40.0, f));   // the gust carries them faster
        // each petal casts a soft shadow on whatever it crosses (a face, a sleeve), so it reads in depth, not as a dot
        float onFig = max(ita.a, max(lay.a, nan.a));
        vec4 pfs = petals(q - vec2(4.0, 6.0), tg, 230.0, 8.0, vel, 3.0, 3.0 * e, 0.40);
        lin *= 1.0 - 0.16 * pfs.a * (0.4 + 0.6 * onFig);
        vec4 pf = petals(q, tg, 230.0, 8.0, vel, 3.0, e, 0.40);
        lin = over(lin, vec4(pf.rgb, pf.a * 0.95));
        vec4 pns = petals(q - vec2(7.0, 10.0), tg + 4.0, 420.0, 14.0, vel * 1.7, 11.0, 4.0 * e, 0.50);
        lin *= 1.0 - 0.18 * pns.a * (0.4 + 0.6 * onFig);
        vec4 pn = petals(q, tg + 4.0, 420.0, 14.0, vel * 1.7, 11.0, e, 0.50);
        lin = over(lin, pn);
    }
    return lin;
}
