// a1  MAHORAGA'S WHEEL (provided image 2). The film's opening. Rig and acting plan: RIG.md.
// 0-9: black, mist, a flint struck twice; the second strike catches. 9-45: eight strokes of light draw the wheel
// clockwise from the top, one spoke per half beat; every arriving stroke clicks the wheel forward and throws embers.
// 35-47 the camera tilts down and settles; 38-50 the light runs down the creature and wakes it on a held camera
// (chest inhales first, the head lifts after it, wings rise root first and tips last). 46-48.5 the wheel winds back
// and trembles wound for 2.5 frames while the head looks up at it; 51-54 it turns one notch (45 degrees, 3 smear
// frames); 54 it lands: the blow drives the head down and travels out through shoulders, wings (tips late), jaw,
// tail, tassels, mist and dust, each late and on its own curve; the wheel overshoots and rocks back; 58 and 65 it
// chuckles; 62-72 it slowly raises and cocks its head. Nothing is at rest on the last frame.

#define SHOT_GRAIN 0.026
#define SHOT_VIGNETTE 0.30

const vec2 HUB = vec2(463.2, 734.0);
const float PI = 3.14159265;
// measured orb centres, clockwise from the top (reference pixels)
const vec2 ORB[8] = vec2[8](vec2(468.3, 549.1), vec2(598.7, 601.1), vec2(645.3, 742.8), vec2(600.0, 864.9),
                            vec2(480.0, 925.2), vec2(344.3, 863.1), vec2(276.6, 748.0), vec2(338.9, 618.4));
const vec3 COLD = vec3(0.90, 0.96, 1.08);
// cel tones, sRGB, measured from the art (forehead, brow plates, shadowed cheek, ink)
const vec3 CEL_SHADOW = vec3(0.085, 0.095, 0.130);
const vec3 CEL_LIGHT = vec3(0.180, 0.195, 0.245);
const vec3 CEL_HIGH = vec3(0.300, 0.335, 0.370);
const vec3 CEL_INK = vec3(0.030, 0.034, 0.046);
const float T0 = 9.0;        // first stroke
const float STEP = 4.5;      // frames per spoke
const vec2 NECK = vec2(462.0, 1480.0);
const vec2 STERN = vec2(462.0, 1640.0);
const vec2 MOUTH = vec2(468.0, 1405.0);
const vec2 TASSEL[5] = vec2[5](vec2(318.0, 1505.0), vec2(378.0, 1540.0), vec2(462.0, 1592.0), vec2(553.0, 1540.0),
                               vec2(608.0, 1503.0));

float strokeStart(int i) { return T0 + STEP * float(i); }
float orbLit(int i, float f) { return clamp((f - strokeStart(i) - 3.3) / 1.2, 0.0, 1.0); }
// every arrival is its own event: later ones brighter and faster, the last one the biggest
float flareAmp(int i) { return 0.70 + 0.07 * float(i) + (i == 7 ? 0.75 : 0.0) + 0.15 * hash11(float(i) * 7.0 + 3.0); }
float flareDecay(int i) { return 3.7 - 0.24 * float(i) + 0.9 * hash11(float(i) * 5.0 + 11.0) + (i == 7 ? 1.6 : 0.0); }
float orbFlare(int i, float f) { float s = f - strokeStart(i) - 4.0; return s < 0.0 ? 0.0 : flareAmp(i) * exp(-s / flareDecay(i)); }
float att(float f, float a, float n) { return 1.0 - exp(-max(f - a, 0.0) / n); }

float litFraction(float f) {
    float L = 0.0;
    for (int i = 0; i < 8; i++) L += orbLit(i, f);
    return L / 8.0;
}

// Wheel angle at the hub: every arriving stroke clicks it 4.3 degrees (spring: overshoot, settle); 46-48.5 it winds
// back 10 degrees and trembles there; 51-54 it turns through the notch accelerating (3 smear frames); 54 it lands
// hard and rocks: over at 55, back at 57.5, over again at 60.
float wheelAngle(float f) {
    float a = -0.60;
    for (int i = 0; i < 8; i++) a += 0.075 * spring(f, strokeStart(i) + 4.0, 3.0, 7.0);
    // wind-back: 10 degrees, arrives with an overshoot, held and trembling for a beat
    float wound = -0.175 * snap(f, 45.8, 3.2) + 0.012 * sin(f * 5.3) * ramp(f, 48.0, 48.8) * (1.0 - ramp(f, 51.0, 51.6));
    float x = clamp((f - 51.4) / 2.6, 0.0, 1.0);
    float s = max(f - 54.0, 0.0);
    // lands on one sharp frame at 54: a short overshoot, rock back, settle
    return a + mix(wound, 0.25 * PI, x * x * x) + step(54.0, f) * 0.085 * exp(-s / 2.2) * sin(1.6 * s);
}

// ---------------------------------------------------------------- the creature's curves (frames in, pose out)
// It sleeps bowed; the chest wakes first (42), the head after it (44), wings root first, tips 3 frames later.
float chuckle(float f) { return jiggle(f, 58.0, 3.0, 2.2) + 0.6 * jiggle(f, 65.0, 2.6, 2.0); }
float hitCurve(float f) {                                    // 0 -> 1 in about a frame at 54, rebounds past rest at 57.6
    float x = max(f - 54.0, 0.0) / 24.0;
    return att(f, 54.0, 0.6) * exp(-4.0 * x) * cos(10.5 * x);
}
float breath(float f) {
    return ramp(f, 42.0, 50.0) + 0.30 * ramp(f, 47.0, 51.0) - 0.55 * att(f, 54.0, 0.7) * exp(-max(f - 54.0, 0.0) / 3.5)
         - 1.25 * ramp(f, 56.0, 66.0) + 0.45 * ramp(f, 66.0, 75.0) + 0.12 * chuckle(f - 0.5);
}
// chuckle mouth key: closed grin 0 .. open chuckle 1; "heh-heh" flutter inside each laugh, settles back closed
float laughKey(float f) {
    float k1 = ramp(f, 57.4, 58.4) * (1.0 - ramp(f, 60.4, 62.2));
    float k2 = 0.8 * ramp(f, 64.6, 65.5) * (1.0 - ramp(f, 67.2, 69.4));
    return (k1 + k2) * (0.78 + 0.22 * cos((f - 58.0) * 2.6));
}
// looking up at the wound wheel, before the notch
float lookUp(float f) { return ramp(f, 45.8, 48.0) * (1.0 - ramp(f, 53.2, 54.0)); }
float headDrop(float f) {                                   // px down
    return 40.0 * (1.0 - ramp(f, 45.0, 52.5)) - 16.0 * lookUp(f)
         + 60.0 * hitCurve(f) - 10.0 * ramp(f, 62.0, 72.0) + 2.5 * sin(0.13 * f + 1.0) + 3.0 * chuckle(f - 1.0)
         - 5.0 * laughKey(f - 0.7);
}
// + rolls the head clockwise on screen. The slow cock of 62-72 is about 9 degrees.
float headRoll(float f) {
    return 0.006 * sin(0.07 * f + 0.4) - 0.02 * lookUp(f)
         + 0.05 * jiggle(f, 54.2, 1.2, 3.0) + 0.155 * ramp(f, 61.0, 71.5) + 0.012 * chuckle(f - 1.5);
}
float headX(float f) {
    return 3.0 * sin(0.05 * f + 2.0) - 4.0 * lookUp(f) + 9.0 * jiggle(f, 54.3, 1.1, 3.0) + 14.0 * ramp(f, 61.5, 72.0);
}
// whole torso rocks about a point below the frame: leads everything, slow, takes the blow
float torso(float f) { return 0.006 * sin(0.045 * f + 0.8) + 0.004 * sin(0.11 * f + 2.1) + 0.012 * jiggle(f, 54.0, 0.8, 2.0); }
// wings: + lifts the left wing, - lifts the right one. Droop asleep, rise awake, lift more while the wheel is wound,
// get slammed down 1 frame after the head, spring back up past rest, each on its own spring
float wingL(float f) {
    return -0.10 * (1.0 - ramp(f, 44.5, 51.0)) + 0.055 * ramp(f, 47.0, 50.5) * (1.0 - ramp(f, 53.5, 54.6))
         - 0.15 * jiggle(f, 54.9, 1.6, 2.6) + 0.007 * sin(0.21 * f) + 0.03 * ramp(f, 62.0, 72.0)
         + 0.03 * jiggle(f, 44.0, 3.2, 6.0);                 // twitch as the light front passes it
}
float wingR(float f) {
    return 0.08 * (1.0 - ramp(f, 45.5, 52.5)) - 0.045 * ramp(f, 48.0, 51.0) * (1.0 - ramp(f, 53.8, 55.0))
         + 0.12 * jiggle(f, 55.7, 1.25, 2.2) - 0.025 * jiggle(f, 44.4, 2.7, 5.0) - 0.022 * bump(f, 63.0, 5.0) - 0.006 * sin(0.23 * f + 1.7) - 0.018 * ramp(f, 64.0, 72.0);
}
float shoulderL(float f) {
    return 1.35 * ramp(f, 42.5, 51.0) * (1.0 - spring(f, 55.8, 1.3, 4.0)) - 0.9 * jiggle(f, 55.8, 1.6, 3.0) + 0.5 * laughKey(f - 0.6);
}
float shoulderR(float f) {
    return 1.15 * ramp(f, 44.0, 52.5) * (1.0 - spring(f, 56.4, 1.0, 3.2)) - 0.8 * jiggle(f, 56.4, 1.3, 2.6) + 0.45 * laughKey(f - 1.4);
}
float jawOpen(float f) {
    return 0.72 + 0.28 * ramp(f, 44.0, 51.0) - 0.16 * ramp(f, 48.0, 50.5) * (1.0 - ramp(f, 53.0, 54.2))
         + 0.55 * snap(f, 54.3, 5.0) * (1.0 - 0.55 * ramp(f, 59.0, 68.0)) + 0.16 * chuckle(f);
}
float tailCurl(float f) {
    return 0.030 * sin(0.11 * f + 0.6) + 0.016 * sin(0.047 * f + 2.0) - 0.06 * ramp(f, 46.0, 50.5) * (1.0 - ramp(f, 53.0, 55.0))
         + 0.13 * jiggle(f, 54.2, 1.25, 2.3);
}

// Head = everything above the shoulder line (face, ridges, wings, tail, and the wheel that floats over it).
float headW(vec2 p) {
    float yc = 1475.0 - 115.0 * smoothstep(110.0, 340.0, abs(p.x - 462.0));
    return 1.0 - smoothstep(yc - 70.0, yc + 70.0, p.y);
}
// chest breathes (pivot at the bottom of the picture), the head rides it, then nods, rolls and takes the blow
vec2 bodyInv(vec2 p, float f) {
    float b = breath(f);
    p = turn(p, vec2(462.0, 2400.0), torso(f), 1.0);
    p = stretch(p, vec2(462.0, 2000.0), vec2(1.0 + 0.012 * max(b, 0.0), 1.0 + 0.038 * b), 1.0);
    float hw = headW(p);
    // the head is not one slab: the brow wings hear of every head move late, the tips later still
    // (no delay on the crest, the crescent and the wheel, which ride the skull)
    float ax = abs(p.x - 462.0);
    float dly = (2.0 * smoothstep(70.0, 210.0, ax) + 2.0 * smoothstep(210.0, 420.0, ax)) * smoothstep(420.0, 480.0, length(p - HUB));
    float fh = f - dly;
    // the cock of the head shears the neck and reaches the crown and the wheel only in part
    float rw = hw * (0.35 + 0.65 * smoothstep(960.0, 1220.0, p.y));
    p = turn(p, NECK, headRoll(fh), rw);
    p -= vec2(headX(fh), headDrop(fh)) * hw;
    return p;
}
// where a point of the head ends up on screen (forward of bodyInv, roll ignored): for things thrown off the wheel
vec2 bodyFwd(vec2 a, float f) {
    a.y = 2000.0 + (a.y - 2000.0) * (1.0 + 0.038 * breath(f));
    return a + vec2(headX(f), headDrop(f));
}
// the tail curled into a crescent: curls about the hub, more toward the tip, and the tip hears of it 6 frames late
vec2 tailInv(vec2 p, float f) {
    vec2 d = p - HUB;
    float r = length(d);
    float u = mod(1.510 - atan(d.y, d.x + 1e-5), 2.0 * PI) / 5.646;       // 0 root .. 1 tip, > 1 in the gap
    float rOut = u > 1.0 ? 350.0 : mix(430.0, 360.0, smoothstep(0.8, 1.0, u));
    float w = smoothstep(236.0, 264.0, r) * (1.0 - smoothstep(rOut - 20.0, rOut + 30.0, r));
    if (w <= 0.0) return p;
    float sh = (u < 1.0 ? u * u : 1.0 - smoothstep(1.0, 1.112, u)) * w;
    float fl = f - 6.0 * min(u, 1.0);
    float a = tailCurl(fl) * sh;
    float b = 0.014 * sin(0.09 * fl + 2.0) * sh;
    return HUB + rot2(-a) * d / (1.0 + b);
}
float gCav = 0.0, gTeeth = 0.0;
vec2 creatureInv(vec2 q, float f) {
    vec2 p = bodyInv(q, f);
    float hw = headW(p);
    // shoulders: left leads, right follows
    float below = (1.0 - hw) * (1.0 - smoothstep(1760.0, 1960.0, p.y));
    p = turn(p, STERN, 0.034 * shoulderL(f), below * smoothstep(90.0, 330.0, 462.0 - p.x));
    p = turn(p, STERN, -0.028 * shoulderR(f), below * smoothstep(90.0, 330.0, p.x - 462.0));
    // tassels hang from the necklace: each swings on its own frequency after the blow, outer ones outward first
    for (int k = 0; k < 5; k++) {
        float fk = float(k);
        float sg = k < 2 ? 1.0 : (k == 2 ? 0.6 : -1.0);
        float m = ellipseMask(p, TASSEL[k] + vec2(0.0, 36.0), vec2(26.0, 50.0), 14.0);
        if (m > 0.0) {
            float fd = f - 5.0;                                   // they hear of the chest 5 frames late
            // the blow: each swings wide on its own frequency and comes to rest in 6-8 frames
            float ang = sg * (0.05 * sin(0.15 * fd + fk * 1.3) * ramp(fd, 40.0, 48.0)
                              + 0.60 * jiggle(f, 54.8 + 0.45 * abs(fk - 2.0), 2.4 + 0.25 * fk, 7.5 + 0.6 * fk)
                              + 0.12 * jiggle(f, 58.6 + 0.3 * fk, 2.8, 8.0) + 0.10 * jiggle(f, 65.6 + 0.3 * fk, 2.6, 8.0));
            p = sway(p, TASSEL[k], 70.0, ang, m);
        }
    }
    // brow wings: turn at the root, outer half drags 3 frames behind
    float aL = wingL(f), aR = wingR(f);
    float yl = p.y - (1235.0 - (400.0 - p.x) * 0.283);
    float wl = (1.0 - smoothstep(330.0, 410.0, p.x)) * (1.0 - smoothstep(-22.0, 22.0, yl))
             * smoothstep(-12.0, 12.0, p.y - (953.0 + (p.x - 50.0) * 0.636));
    float rl = (1.0 - smoothstep(340.0, 430.0, p.x)) * smoothstep(-22.0, 22.0, yl) * (1.0 - smoothstep(70.0, 140.0, yl));
    float yr = p.y - (1228.0 - (p.x - 560.0) * 0.30);
    float wr = smoothstep(540.0, 620.0, p.x) * (1.0 - smoothstep(-22.0, 22.0, yr))
             * smoothstep(-10.0, 10.0, p.y - (1139.0 - (p.x - 625.0) * 0.607));
    float rr = smoothstep(500.0, 590.0, p.x) * smoothstep(-22.0, 22.0, yr) * (1.0 - smoothstep(70.0, 140.0, yr));
    float outL = 1.0 - smoothstep(170.0, 290.0, p.x), outR = smoothstep(660.0, 780.0, p.x);
    p = turn(p, vec2(390.0, 1185.0), aL, wl);
    p = turn(p, vec2(220.0, 1110.0), 1.0 * (wingL(f - 3.0) - aL), wl * outL);
    p = turn(p, vec2(575.0, 1190.0), aR, wr);
    p = turn(p, vec2(740.0, 1110.0), 1.0 * (wingR(f - 3.5) - aR), wr * outR);
    // the ridges under them follow late and less
    p = turn(p, vec2(410.0, 1275.0), 0.5 * wingL(f - 2.0), rl);
    p = turn(p, vec2(520.0, 1275.0), 0.5 * wingR(f - 2.5), rr);
    // face: features slide after the head, the grin widens, the jaw drops
    float nod = 9.0 * (1.0 - ramp(f, 45.0, 52.5)) - 6.0 * ramp(f, 47.5, 50.5) * (1.0 - ramp(f, 53.0, 54.5))
              + 9.0 * hitCurve(f - 0.6) - 3.0 * ramp(f, 63.0, 72.0);
    p = slide(p, vec2(465.0, 1330.0), vec2(230.0, 210.0), vec2(0.0, nod));
    // acting: brows and eye ridges turn up to the wheel; on a laugh the cheeks push up and the eyes squeeze
    float lk = laughKey(f), lu = lookUp(f);
    float flinch = 6.0 * jiggle(f, 45.4, 3.0, 5.0);                      // the light reaches the face
    p = slide(p, vec2(395.0, 1270.0), vec2(95.0, 55.0), vec2(4.0, -11.0 * lu + 8.0 * lk + flinch));
    p = slide(p, vec2(535.0, 1268.0), vec2(95.0, 55.0), vec2(-4.0, -11.0 * lu + 8.0 * lk + flinch));
    p = slide(p, vec2(372.0, 1352.0), vec2(85.0, 62.0), vec2(5.0 * lk, -11.0 * lk));
    p = slide(p, vec2(560.0, 1346.0), vec2(85.0, 62.0), vec2(-5.0 * lk, -11.0 * lk));
    float grin = snap(f, 55.0, 6.0) * (1.0 - 0.3 * ramp(f, 63.0, 74.0)) + 0.9 * lk;
    p = stretch(p, MOUTH, vec2(1.0 + 0.07 * grin, 1.0 + 0.04 * lk), ellipseMask(p, MOUTH, vec2(115.0, 60.0), 50.0));
    p = jaw(p, MOUTH, vec2(60.0, 24.0), 1.0 - 0.25 * lu);                // clenched while it looks up
    // the open mouth is drawn (README 2b): the upper teeth stay, a dark cavity opens under them, the lower lip
    // and chin travel down, and the lower teeth are the art's own upper row, mirrored
    float dx = p.x - 468.0;
    float yT = 1404.0 - 0.0034 * dx * dx;
    float gap = (17.0 * snap(f, 54.3, 5.0) * (1.0 - ramp(f, 57.0, 60.5)) + 15.0 * lk) * pow(max(1.0 - dx * dx / 6800.0, 0.0), 0.7);
    gCav = 0.0; gTeeth = 0.0;
    if (gap > 0.2 && p.y > yT - 2.0 && p.y < yT + 120.0) {
        float y = p.y - yT;
        if (y < gap) {
            gCav = fillAA(-min(y, gap - y), 1.0);                         // 1 inside, soft at the lips
            gTeeth = smoothstep(gap - 9.0, gap - 6.0, y);                 // lower teeth row along the bottom
            p.y = yT - (y - (gap - 1.0)) - 1.0;                           // mirror of the upper teeth
        } else {
            p.y = yT + (y - gap) * 120.0 / (120.0 - gap);
        }
    }
    return tailInv(p, f);
}

// a spark thrown at s = 0 from org with velocity v (px per frame): drag, gravity, a short streak along its path
float flySpark(vec2 q, vec2 org, vec2 v, float s, float g, float life) {
    if (s <= 0.0 || s > life * 5.0) return 0.0;
    vec2 pos = org + v * 5.0 * (1.0 - exp(-s / 5.0)) + vec2(0.0, 0.5 * g * s * s);
    vec2 vel = v * exp(-s / 5.0) + vec2(0.0, g * s);
    vec2 tail = pos - vel * 1.6;
    float dd = sdSegment(q, pos, tail);
    float along = clamp(dot(q - tail, pos - tail) / max(dot(pos - tail, pos - tail), 1e-3), 0.0, 1.0);   // 0 tail .. 1 head
    float wd = 0.35 + 0.75 * along;                                    // tapers to nothing behind it
    return exp(-dd * dd / (2.0 * wd * wd)) * (0.25 + 0.75 * along * along) * exp(-s / life);
}
// embers jumping off each orb as it catches, and sparks flung along the tangent when the notch lands
float embers(vec2 q, float f) {
    float a = 0.0;
    for (int i = 0; i < 8; i++) {
        vec2 o = ORB[i] - HUB;
        vec2 dir = normalize(o);
        float ta = strokeStart(i) + 4.0;
        float s = f - ta;
        if (s > 0.0 && s < 40.0) {
            vec2 org = bodyFwd(HUB + rot2(wheelAngle(ta)) * o, ta - 2.0);
            if (length(q - org) < 260.0)
                for (int k = 0; k < 4; k++) {
                    vec3 h = hash32(vec2(float(i) * 7.0 + float(k), 3.0));
                    a += flySpark(q, org, rot2((h.x - 0.5) * 2.4) * dir * (9.0 + 14.0 * h.y), s, 0.30, 5.0 + 6.0 * h.z);
                }
        }
        float s2 = f - 54.3;
        if (s2 > 0.0) {
            vec2 o2 = rot2(0.25 * PI) * o;
            vec2 org = bodyFwd(HUB + o2, 54.3);
            vec2 tg = vec2(-o2.y, o2.x) / max(length(o2), 1.0);
            for (int k = 0; k < 3; k++) {
                vec3 h = hash32(vec2(float(i) * 5.0 + float(k), 11.0));
                a += 1.3 * flySpark(q, org, tg * (10.0 + 16.0 * h.x) + normalize(o2) * (3.0 + 9.0 * h.y), s2, 0.25, 6.0 + 7.0 * h.z);
            }
        }
    }
    return a;
}
// the flint: strike at 1.5 (dies), strike at 5.0 (catches, swells unevenly), hands over to the hub ember at 9
float flint(vec2 q, float f, out float glow) {
    float s1 = f - 1.5, s2 = f - 5.0;
    float sp = s1 > 0.0 ? exp(-s1 / 0.7) + 0.06 * exp(-s1 / 3.0) : 0.0;
    float fk = 0.0;
    if (s2 > 0.0) {
        fk = 0.9 * exp(-s2 / 0.9);
        sp += fk + 0.40 * ramp(f, 5.0, 9.0) * (0.6 + 0.4 * valueNoise(vec2(f * 1.9, 4.0)));
    }
    sp *= 1.0 - ramp(f, 9.0, 11.5);
    glow = sp;
    if (sp <= 0.0) return 0.0;
    vec2 c = HUB + 2.5 * vec2(valueNoise(vec2(f * 1.3, 1.0)) - 0.5, valueNoise(vec2(f * 1.1, 7.0)) - 0.5);
    vec2 d = q - c;
    float r2 = dot(d, d);
    float hot = (s1 > 0.0 ? exp(-s1 / 0.5) : 0.0) + fk;                   // the strike itself: a streak
    float a = sp * (1.5 * exp(-r2 / (2.0 * 4.0 * 4.0)) + 0.22 * exp(-r2 / (2.0 * 26.0 * 26.0)));
    vec2 sd = rot2(-0.5) * d;
    a += 0.9 * hot * exp(-abs(sd.y) / 1.1) * exp(-abs(sd.x) / 20.0);
    for (int k = 0; k < 3; k++) {
        vec3 h = hash32(vec2(float(k), 23.0));
        vec3 h2 = hash32(vec2(float(k), 41.0));
        a += 0.9 * flySpark(q, HUB, rot2(-0.5 + (h.x - 0.5) * 1.2) * vec2(11.0 + 12.0 * h.y, 0.0) * (k == 1 ? -1.0 : 1.0), s1, 0.45, 2.5 + 2.5 * h.z);
        a += 1.1 * flySpark(q, HUB, rot2(-0.5 + (h2.x - 0.5) * 1.6) * vec2(12.0 + 14.0 * h2.y, 0.0) * (k == 2 ? -1.0 : 1.0), s2, 0.45, 3.0 + 3.0 * h2.z);
    }
    return a;
}

// The wheel and its own light at head-space position q, shutter time fs. rgb = wheel paint (already masked by the
// stroke reveal), a = additive light (bloom, stroke heads, flares). The turn reaches the rim late (the spokes
// bend, the orbs drag 1.4 frames behind the hub), a fast turn pulls the orbs outward, and every orb swells as it
// catches and rocks about its own centre. Each stroke is a tapered, ragged brush tip: it reveals along its spoke
// first and spreads sideways behind the tip, so no sector ever shows a straight radial cut.
float strokeR(float pr) { return 262.0 * (1.0 - (1.0 - pr) * (1.0 - pr) * (1.0 - 0.6 * pr)); }
vec4 wheelAt(vec2 q, float fs, float f, float e, float L) {
    float r0 = length(q - HUB);
    float lagK = 1.4 - 1.15 * ramp(f, 50.5, 51.5) * (1.0 - ramp(f, 56.0, 60.0));   // the notch lands as one piece
    float ang = wheelAngle(fs - lagK * pow(min(r0 / 262.0, 1.15), 1.5));
    float spd = min(abs(wheelAngle(fs) - wheelAngle(fs - 1.0)), 0.6);
    vec2 p = HUB + rot2(-ang) * (q - HUB) / (1.0 + 0.12 * spd * smoothstep(110.0, 262.0, r0));
    vec2 d = p - HUB;
    float r = length(d);
    float th = atan(d.y, d.x + 1e-5);
    float add = 0.0;
    float vis = 0.0;
    if (r < 300.0) {
        for (int i = 0; i < 8; i++) {
            vec2 o = ORB[i] - HUB;
            float da = abs(mod(th - atan(o.y, o.x) + PI, 2.0 * PI) - PI);
            float pr = clamp((f - strokeStart(i)) / STEP, 0.0, 1.0);
            if (pr <= 0.0) continue;
            float Rv = strokeR(pr) + 190.0 * pr * pr;                               // reveal front along the spoke
            float rag = 16.0 * (valueNoise(vec2(th * 34.0, float(i) * 3.1)) - 0.5);
            float rr = r + 300.0 * da + rag;                                         // pointed brush tip
            float win = 1.0 - smoothstep(0.30, 0.56, da);
            vis = max(vis, win * (1.0 - smoothstep(Rv - 26.0, Rv, rr)));
        }
        float any = step(T0, f);
        vis = mix(any, vis, smoothstep(26.0, 64.0, r));
        // the hub is an ember that grows as orbs light
        float ember = exp(-pow(r / (12.0 + 34.0 * L), 2.0));
        vis *= mix(mix(ember, 1.0, L * L), 1.0, smoothstep(70.0, 112.0, r));
    }
    vec4 w = vec4(0.0);
    if (vis > 0.001) {
        vec2 pw = p;
        int near = 0;
        float nd = 1e9;
        for (int i = 0; i < 8; i++) { float dd = length(p - ORB[i]); if (dd < nd) { nd = dd; near = i; } }
        if (nd < 62.0) {
            float fi = float(near);
            float m = 1.0 - smoothstep(26.0, 60.0, nd);
            float spin = (0.30 + 0.05 * fi) * sin(f * (0.19 + 0.027 * fi) + fi * 1.7)
                       + (near % 2 == 0 ? 0.35 : -0.35) * jiggle(f, 54.3, 0.9 + 0.07 * fi, 2.2);
            pw = turn(pw, ORB[near], spin, m);
            pw = stretch(pw, ORB[near], vec2(1.0 + 0.22 * min(orbFlare(near, f), 1.3)), m);
        }
        w = paintLayer(L_WHEEL, pw, e);
        // the traced hub disc is a stack of flat grey bands: keep its bright linework only, the bloom below
        // supplies the smooth glow
        float hz = 1.0 - smoothstep(92.0, 128.0, r);
        w.rgb *= mix(1.0, smoothstep(0.40, 0.85, luminance(w.rgb)), hz);
    }
    vec3 col = w.rgb * w.a * vis;
    float mark = ramp(f, 44.5, 47.0) * (0.75 + 0.25 * sin(f * 1.7));     // the top orb stays brighter: follow it
    for (int i = 0; i < 8; i++) {
        vec2 o = ORB[i] - HUB;
        float ol = length(o);
        vec2 dir = o / ol;
        vec2 pd = p - ORB[i];
        float lit = orbLit(i, f);
        float fl = orbFlare(i, f);
        float fi = float(i);
        float bs = 40.0 * (0.80 + 0.06 * fi + (i == 7 ? 0.35 : 0.0));
        add += (0.09 * lit + 0.8 * fl) * exp(-dot(pd, pd) / (2.0 * bs * bs));            // bloom
        add += 1.3 * fl * exp(-dot(pd, pd) / (2.0 * 13.0 * 13.0));
        if (i == 0) add += mark * (0.30 * exp(-dot(pd, pd) / (2.0 * 34.0 * 34.0)) + 0.5 * exp(-dot(pd, pd) / (2.0 * 10.0 * 10.0)));
        // flare streaks along and across the spoke, their length varies per orb
        float al = dot(pd, dir), ac = dot(pd, vec2(-dir.y, dir.x));
        float sl = 60.0 * (0.7 + 0.6 * hash11(fi * 13.0 + 1.0)) * (i == 7 ? 1.6 : 1.0);
        add += 0.6 * fl * (exp(-abs(ac) / 2.2) * exp(-abs(al) / sl) + exp(-abs(al) / 2.2) * exp(-abs(ac) / (0.75 * sl)));
        // the travelling head of the stroke, with a tapering comet trail down the spoke
        float pr = (f - strokeStart(i)) / STEP;
        if (pr > 0.0 && pr < 1.0) {
            float Rh = min(strokeR(pr), ol);
            vec2 hp = dir * Rh, tp = dir * max(Rh - 80.0, 0.0);
            float dd = sdSegment(d, tp, hp);
            float along = clamp((dot(d, dir) - (Rh - 80.0)) / 80.0, 0.0, 1.0);
            vec2 hd = d - hp;
            float fade = smoothstep(0.0, 0.12, pr) * (1.0 - smoothstep(0.82, 1.0, pr));
            add += fade * (1.3 * exp(-dd * dd / (2.0 * 5.0 * 5.0)) * (0.15 + 0.85 * along * along)
                         + 0.9 * exp(-dot(hd, hd) / (2.0 * 8.0 * 8.0)) + 0.30 * exp(-dot(hd, hd) / (2.0 * 34.0 * 34.0)));
        }
    }
    // the notch: 2-3 drawn smear frames. Each orb leaves an arc of its own light behind it along the rim,
    // broken into dry-brush speed lines, thick at the orb and tapering to nothing
    float dth = wheelAngle(fs) - wheelAngle(fs - 1.0);
    if (dth > 0.06) {
        float sm = smoothstep(0.06, 0.16, dth) * step(51.4, fs) * (1.0 - step(53.98, fs));   // the notch only; 54 lands sharp
        for (int i = 0; i < 8; i++) {
            vec2 o = ORB[i] - HUB;
            float ol = length(o);
            float da = mod(th - atan(o.y, o.x) + PI, 2.0 * PI) - PI;          // < 0 behind the orb
            float u = clamp(-da / max(dth, 1e-3), 0.0, 1.0);                 // 0 at the orb .. 1 where it was
            float inArc = step(-dth, da) * step(da, 0.02);
            float wdt = 34.0 * (1.0 - u) + 3.0;
            float rd = abs(r - ol);
            float lines = smoothstep(0.35, 0.65, valueNoise(vec2(r * 0.22, float(i) * 5.0 + 3.0)));
            float brush = 0.55 + 0.45 * valueNoise(vec2(th * 60.0, r * 0.05));
            add += sm * inArc * (1.0 - smoothstep(wdt - 4.0, wdt, rd)) * (0.35 + 0.65 * lines) * brush * (1.0 - u) * 0.9;
        }
    }
    // hub bloom and eight thin rays
    float any = step(T0, f);
    add += any * (0.12 + 0.24 * L) * exp(-r * r / (2.0 * pow(30.0 + 48.0 * L, 2.0)));
    float rays = pow(abs(cos(4.0 * (th + 0.028))), 60.0);
    add += L * 0.16 * rays * exp(-r / 120.0);
    return vec4(col, add);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float L = litFraction(f);
    float sN = f - 54.0;
    float clack = sN < 0.0 ? 0.0 : exp(-sN / 2.6);                 // the notch landing
    float flick = 1.0 + 0.035 * sin(t * 23.0) + 0.025 * sin(t * 37.0 + 1.3);

    // ---- camera: creeps in on the spark, pulls back while the wheel is drawn, tilts down to the face 41-54,
    //      jolts on 54; hand-held drift throughout; follows the bowed head until the tilt ----
    float pull = ramp(f, 9.0, 40.0);
    float tilt = ramp(f, 35.0, 43.0);
    float vh = mix(520.0, 610.0, pull) + 44.0 * (1.0 - ramp(f, 0.0, 9.0)) + 560.0 * tilt - 35.0 * ramp(f, 48.0, 76.0);
    vec2 c = vec2(HUB.x, mix(HUB.y - 6.0, HUB.y + 14.0, pull) + 300.0 * tilt + headDrop(f - 2.0) * (1.0 - tilt)
                         + 8.0 * hitCurve(f - 1.5));
    c += vec2(6.0 * fbm(vec2(t * 0.55, 3.1), 2), 5.0 * fbm(vec2(t * 0.47, 9.4), 2)) * (1.0 + tilt);
    vh *= 1.0 - 0.045 * clack;
    c.y += 20.0 * clack * cos(sN * 2.4);
    c.x += 7.0 * clack * sin(sN * 3.1);
    float roll = 0.016 * clack * cos(sN * 2.0) + 0.005 * fbm(vec2(t * 0.4, 20.0), 2);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    // ---- the creature, posed; only what the wheel's light has reached, from the top down ----
    float Ls = L * L * (3.0 - 2.0 * L);
    // after the camera has settled, a light front runs down the forms 43 -> 50.5 at an even pace: a clear lit
    // edge with a bright rim, not an overall brightening
    float run = clamp((f - 43.0) / 7.5, 0.0, 1.0);
    float D = 40.0 + 210.0 * Ls + 980.0 * run + 400.0 * ramp(f, 54.0, 64.0);
    float dA = length((q - HUB) * vec2(0.55, 1.0)) + 40.0 * fbm(q * 0.006 + vec2(0.0, t * 0.25), 3);
    float reach = 1.0 - smoothstep(D - 70.0, D, dA);
    float rim = exp(-pow((dA - D + 45.0) / 38.0, 2.0)) * step(42.5, f) * (1.0 - ramp(f, 50.0, 52.0));
    // the crescent catches the light along its length, from the root on the crown round to the tip
    vec2 cd = q - HUB;
    float cr = length(cd);
    float cu = mod(1.510 - atan(cd.y, cd.x + 1e-5), 2.0 * PI) / 5.646;
    float band = smoothstep(225.0, 255.0, cr) * (1.0 - smoothstep(440.0, 480.0, cr)) * (1.0 - smoothstep(880.0, 990.0, q.y));
    float prog = 1.25 * ramp(f, 20.0, 46.0) - 0.1;
    float sweep = 1.0 - smoothstep(prog - 0.12, prog, cu);
    float sweepFront = exp(-pow((cu - prog + 0.04) / 0.05, 2.0)) * step(cu, 1.05) * (1.0 - ramp(f, 44.0, 48.0));
    reach = mix(reach, max(sweep, reach * step(50.0, f)), band);
        float gain = (0.25 + 0.75 * Ls) * flick * (1.0 + 0.45 * clack * smoothstep(380.0, 430.0, length(q - HUB))) * (1.0 + 1.4 * smoothstep(1000.0, 1380.0, q.y));
    vec2 pc = creatureInv(q, f);
    float cav = gCav, teeth = gTeeth;
    vec3 art = paintLayer(L_BG, pc, e).rgb;
    // the crescent's dim outer halo traced into blocky steps: keep only its lit body there
    float halo = smoothstep(335.0, 360.0, length(pc - HUB)) * (1.0 - smoothstep(900.0, 990.0, pc.y));
    art *= mix(1.0, smoothstep(0.012, 0.06, luminance(art)), halo);
    // cel pass on the body (below the crescent): the traced grey islands become one shadow and one highlight
    // shape per mass (thresholds on the art's local average tone, so the shapes follow the forms), the ink stays
    float bodyW = smoothstep(930.0, 1010.0, pc.y) * smoothstep(250.0, 330.0, length(pc - HUB));
    bodyW *= 1.0 - ellipseMask(pc, MOUTH + vec2(0.0, -8.0), vec2(92.0, 34.0), 16.0);   // the teeth keep their own drawing
    if (bodyW > 0.0) {
        float lr = luminance(art), ls = 0.0;
        for (int k = 0; k < 8; k++) {
            float a = float(k) * 0.7853982 + 0.39;
            ls += luminance(paintLayer(L_BG, pc + 15.0 * vec2(cos(a), sin(a)), e).rgb);
        }
        ls = 0.6 * ls / 8.0 + 0.4 * lr;
        float tone = pow(max(ls, 0.0), 0.4545);
        float ink = 1.0 - smoothstep(0.35, 0.70, lr / max(ls, 1e-4));
        vec3 cel = mix(CEL_SHADOW, CEL_LIGHT, smoothstep(0.125, 0.150, tone));
        cel = mix(cel, CEL_HIGH, smoothstep(0.300, 0.325, tone));
        cel = mix(cel, CEL_INK, ink);
        art = mix(art, srgbToLinear(cel) * 0.55, bodyW);
    }
    // the open mouth: dark cavity, lower teeth from the art's own row, ink at the lips
    art = mix(art, mix(srgbToLinear(CEL_INK) * 0.15, art * 1.5, teeth), cav);
    // the bust closes into mist at the bottom and the sides instead of ending on the picture's edges
    float sn = fbm(pc * 0.008 + vec2(0.0, t * 0.12), 3);
    // the shoulders slope away into the dark: the side margin widens downward, so the bust tapers like a figure
    float mg = 25.0 + 0.62 * max(pc.y - 1230.0, 0.0) + 110.0 * sn;
    float sil = (1.0 - smoothstep(1640.0, 1830.0, pc.y + 90.0 * sn))
              * smoothstep(mg, mg + 150.0, pc.x) * smoothstep(mg, mg + 150.0, REF_SIZE.x - pc.x);
    // the blow's light pulse runs out along the ridge tops, root to tip
    float rAx = abs(pc.x - 462.0);
    float ridgeTop = smoothstep(960.0, 1040.0, pc.y) * (1.0 - smoothstep(1120.0, 1230.0, pc.y)) * smoothstep(90.0, 180.0, rAx);
    float pT = 55.0 + 2.5 * smoothstep(120.0, 440.0, rAx);
    float pulse = exp(-pow((f - pT) / 1.1, 2.0)) * ridgeTop;
    vec3 lin = art * reach * sil * gain * (1.0 + 1.8 * sweepFront * band + 2.2 * rim * sil + 2.5 * pulse);

    // ---- the wheel floats over the head two frames behind it; shutter samples while it turns ----
    vec2 qw = bodyInv(q, f - 2.0);
    vec4 w = wheelAt(qw, f, f, e, L);
    lin = max(lin, w.rgb * flick * (1.0 + 0.12 * clack));
    lin += COLD * w.a * flick;

    // ---- the flint, the embers ----
    float sparkGlow;
    lin += COLD * flint(qw, f, sparkGlow);
    lin += COLD * 2.4 * embers(q, f);
    // dust kicked off the ridge tops 2-3 frames after the blow: a lit puff and grit thrown up and out
    for (int j = 0; j < 2; j++) {
        float sg = j == 0 ? -1.0 : 1.0;
        float sk = f - 56.2 - 0.6 * float(j);
        if (sk > 0.0 && sk < 20.0) {
            vec2 o = bodyFwd(vec2(462.0 + sg * 200.0, 1075.0), 56.0) + vec2(sg * 14.0 * sk / (1.0 + 0.15 * sk), -6.0 * sk / (1.0 + 0.1 * sk));
            vec2 dq = (q - o) / vec2(70.0 + 16.0 * sk, 32.0 + 8.0 * sk);
            float puff = exp(-dot(dq, dq)) * smoothstep(0.35, 0.8, 0.5 + 0.5 * fbm(q * 0.018 + vec2(float(j) * 7.0, -t * 0.9), 3));
            lin += COLD * 0.16 * puff * (1.0 - exp(-sk / 0.8)) * exp(-sk / 6.0);
            for (int k = 0; k < 5; k++) {
                vec3 h = hash32(vec2(float(j) * 9.0 + float(k), 31.0));
                lin += COLD * 0.9 * flySpark(q, o, vec2(sg * (4.0 + 10.0 * h.x), -(8.0 + 10.0 * h.y)), sk, 0.35, 4.0 + 4.0 * h.z);
            }
        }
    }

    // ---- mist: breath in the dark, lit by the spark and then the wheel; the blow pushes it outward ----
    vec2 hq = q - HUB;
    float hr = length(hq);
    vec2 away = hq / max(hr, 1.0);
    float blast = sN < 0.0 ? 0.0 : (1.0 - exp(-sN / 5.0)) * exp(-hr / 700.0);
    // the blow: a ripple front runs out through the mist from the creature, then the mist eases back
    float wave = sN < 0.0 ? 0.0 : exp(-pow((hr - 220.0 - 140.0 * sN) / 170.0, 2.0)) * exp(-sN / 7.0);
    vec2 qm = q - away * (90.0 * blast + 120.0 * wave);
    vec2 mq = qm * 0.0042 + vec2(t * 0.055, -t * 0.085);
    float m = 0.5 + 0.5 * fbm(mq + 0.7 * vec2(fbm(mq * 1.7 + 3.1, 3), fbm(mq * 1.3 - 5.2, 3)), 5);
    m = smoothstep(0.30, 0.95, m);
    float breathing = 0.65 + 0.35 * sin(t * 2.1 - 0.6);
    float wheelGlow = step(T0, f) * (0.05 + 0.95 * Ls) * (1.0 + 0.3 * clack);
    float mistLight = (0.011 + 0.03 * wave) * breathing + 0.035 * sparkGlow * exp(-hr / 120.0)
                    + wheelGlow * (0.060 * exp(-hr / 210.0) + 0.016 * exp(-hr / 620.0));
    lin += COLD * m * mistLight;

    // ---- its breath leaves the grin after the blow, rolls down and thins ----
    float sB = f - 56.0;
    if (sB > 0.0) {
        vec2 bc = MOUTH + vec2(0.0, headDrop(f) + 16.0 + 5.0 * sB);
        vec2 bd = (q - bc) / vec2(70.0 + 9.0 * sB, 34.0 + 6.0 * sB);
        float puff = exp(-dot(bd, bd)) * (0.5 + 0.5 * fbm(q * 0.02 + vec2(0.0, -t * 1.2), 3));
        lin += COLD * 0.045 * puff * (1.0 - exp(-sB / 1.5)) * exp(-sB / 9.0);
    }

    // ---- dust drifting in the light, thrown outward by the blow ----
    float kick = sN < 0.0 ? 0.0 : (1.0 - exp(-sN / 1.6)) * exp(-hr / 900.0);
    vec2 qd = q - away * 260.0 * kick + vec2(0.0, 18.0 * max(sN - 3.0, 0.0) * step(0.0, sN));
    for (int k = 0; k < 2; k++) {
        float sc = k == 0 ? 54.0 : 31.0;
        vec2 mp = (qd + vec2(t * 7.0 * float(k + 1), t * (11.0 + 9.0 * float(k)))) / sc + float(k) * 13.7;
        mp.x += 0.25 * sin(mp.y * 1.7 + t * 1.3 + float(k));
        vec2 cid = floor(mp);
        vec3 rnd = hash32(cid + 17.0);
        vec2 mo = mp - cid - 0.2 - 0.6 * rnd.xy;
        float rr = 0.020 + 0.030 * rnd.z;
        lin += COLD * wheelGlow * 0.55 * exp(-dot(mo, mo) / (rr * rr)) * step(0.62, rnd.x) * exp(-hr / 330.0)
               * (0.45 + 0.55 * sin(t * 5.0 + 6.28 * rnd.y));
    }

    // ---- the clack: a white pulse out of the hub on 54 ----
    float ring = sN < 0.0 ? 0.0 : exp(-pow((hr - 290.0 - 150.0 * sN) / (26.0 + 10.0 * sN), 2.0)) * exp(-sN / 3.0);
    lin += COLD * (0.06 * clack * exp(-hr / 140.0) + 0.09 * ring + 0.0);
    return lin;
}
