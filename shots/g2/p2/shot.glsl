// g2 p2  The three faces (g2b). Rig and acting plan: shots/g2/RIG.md.
// 0-18 the camera tilts up from the coats to the faces in cool pre-dawn light: Yuji laugh-cries, Megumi glances at
// him and turns his head, Nobara watches. 18 (shot frame 72) the sun comes over the ridge and a gust lifts their
// hair one after another. 24-31 Yuji sniffs and throws his head back laughing. 30-36 Nobara winds up and shoulders
// him; he is knocked into Megumi (39), who rocks, blinks and huffs a laugh. 45-54 they settle against each other.

#define SHOT_GRAIN 0.016
#define SHOT_VIGNETTE 0.20

const vec2 SUN = vec2(665.0, 632.0);

float nz(float x, float seed) { return 2.0 * valueNoise(vec2(x, seed * 17.3)) - 1.0; }
float gust(float g) {
    float a = max(g - 18.0, 0.0);
    float b = max(g - 41.0, 0.0);
    return step(18.0, g) * (1.0 - exp(-a / 2.5)) * exp(-a / 14.0) + 0.45 * step(41.0, g) * (1.0 - exp(-b / 3.0)) * exp(-b / 10.0)
         + 0.12 + 0.10 * sin(g * 0.21);
}
float blinkAt(float f, float a) { float x = f - a; return 1.0 - smoothstep(0.0, 1.3, x) * (1.0 - smoothstep(2.7, 4.4, x)); }

// ---------------- Megumi: quiet; watches Yuji, is bumped by him at 39 ----------------
float mPush(float g) { return -12.0 * jiggle(g, 39.0, 1.3, 4.2) + 3.0 * ramp(g, 44.0, 51.0); }
float mTurn(float f) { return ramp(f, 9.0, 15.0) - 0.75 * ramp(f, 25.0, 30.0) + 0.75 * ramp(f, 45.0, 51.0); }
float mHead(float f) {
    return 0.026 * mTurn(f) + 0.007 * sin(f * 0.19 + 1.0) + (mPush(f - 2.5) - mPush(f)) / 300.0 + 0.010 * gust(f);
}
vec2 poseM(vec2 q, float f) {
    vec2 p = q;
    float br = sin(f * 0.157 + 0.5 + 0.4 * sin(f * 0.157));
    float chuck = 3.2 * jiggle(f, 40.0, 4.0, 5.0);
    p.y = 1080.0 - (1080.0 - p.y) / (1.0 + 0.0065 * br + chuck / 420.0);
    p = turn(p, vec2(300.0, 1380.0), mPush(f) / 700.0 + 0.003 * sin(f * 0.13 + 0.4), 1.0);
    float wH = 1.0 - smoothstep(600.0, 700.0, q.y);
    float tn = mTurn(f);
    p = turn(p, vec2(350.0, 655.0), mHead(f), wH);
    p.y -= (-1.2 * br + 4.5 * bump(f, 39.3, 5.0) - 2.0 * tn) * wH;
    // hair: long spikes, each on its own clock; the gust, the head turn and the bump all arrive late
    vec2 hr = q - vec2(375.0, 450.0);
    float wHair = wH * smoothstep(185.0, 300.0, length(hr)) * (1.0 - smoothstep(470.0, 560.0, q.y));
    float an = atan(hr.y, hr.x + 1e-4);
    float hA = (0.050 * gust(f - 1.0 - 0.6 * sin(an * 2.0)) + 0.013 * nz(f * 0.22 + an * 1.3, 71.0)
              + 1.5 * (mHead(f - 3.5) - mHead(f))) * (0.75 + 0.35 * sin(an * 5.0 + 1.0));
    p = sway(p, vec2(345.0, 310.0), 340.0, hA, wHair);
    // the face travels across the head as he turns it toward Yuji
    p = slide(p, vec2(385.0, 470.0), vec2(180.0, 175.0), vec2(7.5 * tn, 2.0 * tn));
    // eyes lead the head: to Yuji at 7, away at 24, back at 44
    float look = 3.2 * (ramp(f, 6.5, 9.0) - ramp(f, 23.5, 26.0) + ramp(f, 44.0, 46.5));
    p = slide(p, vec2(310.0, 392.0), vec2(26.0, 10.0), vec2(look, 0.3 * look));
    p = slide(p, vec2(468.0, 425.0), vec2(26.0, 10.0), vec2(look, 0.3 * look));
    float lidsDown = 0.30 * ramp(f, 31.0, 35.0) * (1.0 - ramp(f, 38.5, 41.0)) + 0.30 * ramp(f, 44.0, 50.0);
    float op = (1.0 - 0.55 * (1.0 - min(blinkAt(f, 20.5), blinkAt(f, 40.0)))) * (1.0 - lidsDown);
    p = blink(p, vec2(305.0, 392.0), vec2(46.0, 11.0), op);
    p = blink(p, vec2(478.0, 426.0), vec2(44.0, 11.0), op);
    float sm = 0.5 * tn + 0.5 * ramp(f, 40.0, 46.0) + 0.45 * ramp(f, 31.5, 35.5) * (1.0 - 0.5 * ramp(f, 38.0, 42.0));
    // the far corner of his mouth lifts (reaction to Yuji's laugh at 27.5-30, again after the bump)
    float corner = 4.5 * ramp(f, 31.5, 35.0) * (1.0 - 0.4 * ramp(f, 38.0, 41.0)) + 2.5 * ramp(f, 41.0, 46.0);
    p = slide(p, vec2(420.0, 580.0), vec2(48.0, 26.0), vec2(1.0, -corner));
    p = slide(p, vec2(300.0, 566.0), vec2(36.0, 22.0), vec2(0.0, -0.4 * corner));
    p = stretch(p, vec2(372.0, 548.0), vec2(1.0 + 0.09 * sm, 1.0), ellipseMask(q, vec2(380.0, 549.0), vec2(95.0, 30.0), 14.0));
    return p;
}

// ---------------- Yuji: laughing and crying with his whole chest; shouldered by Nobara at 36 ----------------
float yLf(float g) {
    return 0.45 + 0.12 * sin(g * 0.2) - 0.40 * bump(g, 23.0, 5.5) + 0.55 * ramp(g, 27.5, 30.0)
         + 0.30 * step(36.0, g) * exp(-max(g - 36.0, 0.0) / 6.0) - 0.50 * ramp(g, 43.0, 52.0);
}
float yShake(float g) { float x = g * 1.37 + 0.7 * sin(g * 0.29); return sin(x) + 0.3 * sin(2.0 * x + 1.0); }
float yBounce(float g) { return 5.5 * yLf(g) * yShake(g) + 7.0 * bump(g, 23.0, 5.0); }
float yPush(float g) { return -20.0 * jiggle(g, 36.0, 1.2, 3.8) - 6.0 * (ramp(g, 36.0, 39.0) - ramp(g, 45.0, 52.0)); }
float yBack(float f) { return ramp(f, 27.5, 30.5) - ramp(f, 43.0, 51.0); }
float yHead(float f) {
    return 0.012 * sin(f * 0.23 + 1.0) + 0.007 * yLf(f - 1.5) * yShake(f - 1.5) + 0.020 * bump(f, 23.5, 5.0)
         + 0.035 * yBack(f) + (yPush(f - 2.5) - yPush(f)) / 300.0 + 0.008 * gust(f - 1.5);
}
vec2 poseY(vec2 q, float f) {
    vec2 p = q;
    p.y = 1080.0 - (1080.0 - p.y) / (1.0 + yBounce(f) / 380.0 + 0.004 * sin(f * 0.2));
    // the sniff draws the shoulders up (23), they drop late
    float shrug = 9.0 * bump(f, 22.3, 6.0) + 4.0 * bump(f, 33.0, 4.0);
    p.y += shrug * smoothstep(620.0, 760.0, q.y) * (1.0 - boxMask(q, vec2(860.0, 640.0), vec2(1110.0, 760.0), 40.0) * 0.6);
    p = turn(p, vec2(985.0, 1400.0), yPush(f) / 700.0 + 0.003 * sin(f * 0.17 + 2.0), 1.0);
    // the scarf rides each heave late
    float wS = boxMask(q, vec2(690.0, 650.0), vec2(1290.0, 960.0), 50.0);
    p.y += (yBounce(f - 2.5) - yBounce(f)) * 0.55 * wS;
    float wH = 1.0 - smoothstep(630.0, 720.0, q.y);
    p = turn(p, vec2(985.0, 700.0), yHead(f), wH);
    float back = yBack(f);
    float nod = 3.0 * yLf(f - 1.5) * yShake(f - 1.5) + 6.0 * bump(f, 24.0, 4.5) - 7.0 * back;
    p.y -= nod * wH;
    // short stiff hair: shivers with the laugh, a beat behind the skull
    vec2 hr = q - vec2(965.0, 440.0);
    float wHair = wH * smoothstep(170.0, 265.0, length(hr)) * (1.0 - smoothstep(380.0, 470.0, q.y));
    float an = atan(hr.y, hr.x + 1e-4);
    float hA = (0.030 * yLf(f - 3.5) * yShake(f - 3.5) + 0.040 * gust(f - 2.5) + 0.010 * nz(f * 0.25 + an * 1.7, 81.0)
              + 1.3 * (yHead(f - 3.0) - yHead(f))) * (0.75 + 0.35 * sin(an * 6.0 + 2.0));
    p = sway(p, vec2(960.0, 320.0), 270.0, hA, wHair);
    // face: drops for the sniff, tips back for the laugh, is left behind by the shove
    p = slide(p, vec2(965.0, 455.0), vec2(190.0, 185.0),
              vec2(0.35 * (yPush(f - 2.5) - yPush(f)), 5.0 * bump(f, 24.0, 4.5) - 8.0 * back - 1.5 * yLf(f - 1.0) * yShake(f - 1.0)));
    float bw = -3.0 * yLf(f - 0.5) * max(yShake(f - 0.5), 0.0) - 2.5 * back + 3.0 * bump(f, 23.5, 5.0);
    p = slide(p, vec2(855.0, 325.0), vec2(75.0, 22.0), vec2(0.0, bw));
    p = slide(p, vec2(1050.0, 335.0), vec2(75.0, 20.0), vec2(0.0, bw));
    // jaw: the grin opens and shuts with every "ha"
    float trem = 0.035 * sin(f * 3.3) * yLf(f) + 0.02 * nz(f * 1.7, 88.0);
    float jo = 0.84 + 0.46 * yLf(f) * (0.5 + 0.5 * yShake(f - 0.6)) + 0.20 * back - 0.30 * bump(f, 23.0, 4.5) + trem;
    // the cheeks ride up with the grin and squeeze the shut eyes
    float chk = 5.5 * yLf(f - 0.3) * (0.6 + 0.4 * yShake(f - 0.8)) + 3.0 * back - 4.0 * bump(f, 23.0, 4.5);
    p = slide(p, vec2(870.0, 455.0), vec2(70.0, 55.0), vec2(0.0, -chk));
    p = slide(p, vec2(1085.0, 445.0), vec2(70.0, 55.0), vec2(0.0, -chk));
    // the grin widens at the crest
    p = stretch(p, vec2(975.0, 515.0), vec2(1.0 + 0.05 * yLf(f) * max(yShake(f - 0.6), 0.0) + 0.05 * back, 1.0),
                ellipseMask(q, vec2(975.0, 515.0), vec2(125.0, 50.0), 18.0));
    vec2 mc = vec2(980.0, 497.0);
    vec2 u = rot2(0.146) * (p - mc);
    u = jaw(u + mc, mc, vec2(112.0, 36.0), jo) - mc;
    p = mc + rot2(-0.146) * u;
    return p;
}

// ---------------- Nobara: smirks, eyes him, winds up and shoulders him at 36, laughs ----------------
float nLean(float g) {
    float x = clamp((g - 32.5) / 3.5, 0.0, 1.0);
    return 6.0 * ramp(g, 29.5, 32.3) - 25.0 * x * x + 9.0 * ramp(g, 36.3, 41.0) - 6.0 * jiggle(g, 36.0, 1.5, 4.5);
}
float nLaugh(float g) { return ramp(g, 36.5, 38.0) * (1.0 - ramp(g, 43.0, 48.0)); }
float nHead(float f) {
    return 0.009 * sin(f * 0.21 + 3.0) + 0.014 * bump(f, 3.0, 9.0) - 0.030 * ramp(f, 36.0, 40.0)
         + 0.9 * (nLean(f - 2.2) - nLean(f)) / 330.0 - 0.006 * gust(f - 3.0);
}
vec2 poseN(vec2 q, float f) {
    vec2 p = q;
    float br = sin(f * 0.203 + 2.0);
    float lb = 3.5 * nLaugh(f) * sin(f * 1.12 + 0.5);
    p.y = 1080.0 - (1080.0 - p.y) / (1.0 + 0.006 * br + lb / 330.0);
    p = turn(p, vec2(1640.0, 2400.0), nLean(f) / 1630.0 + 0.0012 * sin(f * 0.15 + 4.0), 1.0);
    float wH = 1.0 - smoothstep(690.0, 800.0, q.y);
    p = turn(p, vec2(1640.0, 780.0), nHead(f), wH);
    p.y -= (-1.0 * br + 2.2 * nLaugh(f - 1.0) * sin((f - 1.0) * 1.12 + 0.5) + 3.0 * bump(f, 36.0, 4.0)) * wH;
    // the bob: side locks hang from the crown and swing like pendulums, well behind the head
    vec2 hr = q - vec2(1585.0, 480.0);
    float wHair = smoothstep(200.0, 300.0, length(hr)) * (1.0 - smoothstep(740.0, 820.0, q.y));
    float side = smoothstep(-60.0, 60.0, q.x - 1590.0) * 2.0 - 1.0;
    float hA = -0.060 * gust(f - 3.5 - 0.8 * side) + 0.012 * nz(f * 0.2 + side * 3.0 + q.y * 0.004, 91.0)
             - 1.6 * (nLean(f - 5.0) - nLean(f - 1.0)) / 520.0 + 1.2 * (nHead(f - 3.5) - nHead(f));
    p = sway(p, vec2(1590.0, 250.0), 520.0, hA, wHair);
    float tw = ramp(f, 33.0, 38.0);
    p = slide(p, vec2(1585.0, 500.0), vec2(180.0, 180.0), vec2(-5.0 * tw + 2.0 * bump(f, 29.5, 3.5), tw));
    float lk = -3.6 * (ramp(f, 20.5, 22.5) - ramp(f, 47.0, 49.5));
    p = slide(p, vec2(1618.0, 438.0), vec2(28.0, 13.0), vec2(lk, -0.2 * lk));
    float op = min(min(blinkAt(f, 6.5), blinkAt(f, 21.0)), blinkAt(f, 47.5)) * (1.0 - 0.55 * nLaugh(f));
    p = blink(p, vec2(1612.0, 437.0), vec2(50.0, 15.0), op);
    p = stretch(p, vec2(1585.0, 576.0), vec2(1.0 + 0.07 * nLaugh(f) + 0.03 * tw, 1.0), ellipseMask(q, vec2(1585.0, 576.0), vec2(90.0, 45.0), 14.0));
    return p;
}

float pk(float x, float c, float w) { float u = max(1.0 - abs(x - c) / w, 0.0); return u * u * (3.0 - 2.0 * u); }
float mtnBase(float x) {
    return 672.0 - 120.0 * pk(x, 70.0, 230.0) - 46.0 * pk(x, 330.0, 150.0) - 40.0 * pk(x, 545.0, 120.0)
         - 30.0 * pk(x, 860.0, 160.0) - 36.0 * pk(x, 1300.0, 190.0) - 70.0 * pk(x, 1850.0, 240.0) - 30.0 * pk(x, 1600.0, 140.0)
         ;
}
float mtnRidge(float x) { return mtnBase(x) - 7.0 * pk(fract(x / 95.0) * 95.0, 47.0, 47.0) - 2.0 * sin(x * 0.11); }
vec4 mountains(vec2 b, float sunL, float e) {
    float r = mtnRidge(b.x);
    float a = smoothstep(r - 0.8 * e - 0.5, r + 0.8 * e + 0.5, b.y);
    float sg = 665.0 - b.x;
    float xs = b.x - 0.7 * max(b.y - r, 0.0) * sign(sg);          // the light/shade line runs diagonally off each peak
    float slope = (mtnBase(xs + 6.0) - mtnBase(xs - 6.0)) / 12.0;
    float lit = smoothstep(-0.04, 0.04, slope * sign(sg)) * smoothstep(0.02, 0.10, abs(slope));
    // snow gullies run down the slope, not straight down
    float snow = smoothstep(0.15, 0.35, fbm(vec2((b.x - 1.6 * sign(slope) * (b.y - r)) * 0.020, (b.y - r) * 0.004), 2))
               * (1.0 - smoothstep(15.0, 70.0, b.y - r));
    vec3 shade = srgbToLinear(vec3(0.53, 0.53, 0.71));
    vec3 face = mix(srgbToLinear(vec3(0.72, 0.72, 0.87)), srgbToLinear(vec3(0.98, 0.80, 0.64)), sunL);
    vec3 col = mix(shade, face, clamp(0.85 * lit + 0.30 * snow, 0.0, 1.0));
    col = mix(col, srgbToLinear(vec3(0.74, 0.72, 0.86)), 0.45 * smoothstep(10.0, 150.0, b.y - r));
    return vec4(col, a);
}

float snowfall(vec2 q, float t, float cellS, float rMin, float rMax, float speed, float seed, float wind) {
    vec2 g = (q + vec2(-wind * speed * t, -speed * t)) / cellS;
    vec2 id = floor(g);
    vec3 rnd = hash32(id + seed);
    if (rnd.z < 0.55) return 0.0;
    vec2 c = 0.24 + 0.52 * rnd.xy;
    c.x += 0.12 * sin(t * (1.4 + 1.6 * rnd.x) + 6.28 * rnd.y);
    vec2 d = (g - id - c) * cellS;
    float r = mix(rMin, rMax, fract(rnd.z * 7.3));
    return 1.0 - smoothstep(r - 1.6, r + 0.6, length(d * vec2(1.0, 0.85)));
}

float star(vec2 d, float s) {
    d = rot2(0.35) * d;
    return exp(-abs(d.x) / (0.12 * s)) * exp(-abs(d.y) / s) + exp(-abs(d.y) / (0.12 * s)) * exp(-abs(d.x) / s) + 0.8 * exp(-dot(d, d) / (0.12 * s * s));
}

// A breath in the cold: leaves the mouth at o, rolls up and downwind, thins out. age in frames.
float puff(vec2 q, vec2 o, float age, float size) {
    if (age < 0.0 || age > 20.0) return 0.0;
    vec2 ctr = o + vec2(14.0 + 6.5 * age - 0.08 * age * age, -8.0 - 3.2 * age);
    float R = size * (0.45 + 0.11 * age);
    vec2 dd = q - ctr;
    float n = fbm(dd * 0.022 + vec2(o.x * 0.01, age * 0.07), 3);
    float d = length(dd * vec2(1.0, 1.25)) + R * 0.55 * n;
    return (1.0 - smoothstep(0.5 * R, R, d)) * smoothstep(0.0, 3.0, age) * (1.0 - smoothstep(7.0, 20.0, age)) * 0.42;
}

// A tear rolling down Yuji's cheek along a b c d; returns colour + coverage. off = how the face has moved.
vec4 tear(vec2 q, vec2 a, vec2 b, vec2 c, vec2 d, float age, vec2 off, float e) {
    if (age < 0.0 || age > 19.0) return vec4(0.0);
    float u = age / 19.0;
    u = u * (0.45 + 0.55 * u);                        // gathers, then runs
    vec2 P = u < 0.3 ? mix(a, b, u / 0.3) : (u < 0.6 ? mix(b, c, (u - 0.3) / 0.3) : mix(c, d, (u - 0.6) / 0.4));
    float u0 = max(u - 0.10, 0.0);
    vec2 P0 = u0 < 0.3 ? mix(a, b, u0 / 0.3) : (u0 < 0.6 ? mix(b, c, (u0 - 0.3) / 0.3) : mix(c, d, (u0 - 0.6) / 0.4));
    P += off; P0 += off;
    float fade = 1.0 - smoothstep(0.86, 1.0, u);
    vec2 r = q - P;
    float dd = length(vec2(r.x, r.y * (r.y < 0.0 ? 0.55 : 0.95))) - 3.7;
    vec4 s = celShape(dd, vec3(0.95, 0.96, 0.98), vec3(0.58, 0.63, 0.73), 1.3, e);
    s.rgb = mix(s.rgb, vec3(1.0), 1.0 - smoothstep(1.0, 1.9, length(r - vec2(-1.3, -0.5))));
    float trail = (1.0 - smoothstep(0.7, 1.7, sdSegment(q, P0, P))) * 0.35;
    vec4 o = vec4(vec3(0.93, 0.95, 1.0), trail * fade);
    o.rgb = mix(o.rgb, s.rgb, s.a);
    o.a = max(o.a, s.a * fade);
    return o;
}

// Snow shaken loose: a clump that tips off, falls and breaks in two. o = where it sat, age in frames.
vec4 clump(vec2 q, vec2 o, float age, float r, float vx) {
    if (age < 0.0 || age > 26.0) return vec4(0.0);
    vec2 P = o + vec2(vx * age, -2.2 * age + 0.42 * age * age);
    float sp = 0.5 * age;
    float d = min(length(q - P - vec2(-sp, 0.0)) - r, length(q - P - vec2(sp, 0.25 * sp + 3.0)) - 0.62 * r);
    d += 1.8 * fbm(q * 0.14 + o * 0.1, 2);
    float a = (1.0 - smoothstep(-1.0, 0.8, d)) * smoothstep(0.0, 1.0, age) * (1.0 - smoothstep(20.0, 26.0, age));
    vec3 col = mix(vec3(0.97, 0.98, 1.0), vec3(0.74, 0.78, 0.92), smoothstep(-0.2 * r, 0.6 * r, q.y - P.y));
    return vec4(col, a);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    f += 0.4;                                                   // this part starts 0.4 frame into shot frame 54 (30 fps join)
    t += 0.4 / 24.0;
    float sun = ramp(f, 18.0, 38.0);
    float rise = ramp(f, 18.0, 36.0);
    float burst = smoothstep(17.0, 21.0, f) * exp(-max(f - 21.0, 0.0) / 8.0);

    // ---- camera: tilt up to the faces, ease back to hold all three with the sunrise; hand-held ----
    float tilt = ramp(f, 0.0, 19.0);
    float back = ramp(f, 16.0, 58.0);
    vec2 c = vec2(960.0, mix(mix(712.0, 454.0, tilt), 522.0, back));
    float vh = mix(880.0, 1010.0, back);
    c += vec2(nz(f * 0.09, 41.0), nz(f * 0.09, 42.0)) * 2.8 + vec2(-2.2, 0.8) * jiggle(f, 36.0, 2.2, 6.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.002 * nz(f * 0.07, 43.0), e);

    // ---- sky and mountains: parallax behind the figures, the clouds drift ----
    vec2 qb = q + vec2(0.0, -0.085 * (c.y - 522.0)) + (q - vec2(960.0, 540.0)) * 0.012 * (1.0 - back);
    qb.x -= 0.42 * f * (1.0 - smoothstep(540.0, 640.0, qb.y));
    qb.y = qb.y < 16.0 ? 32.0 - qb.y : qb.y;
    qb = clamp(qb, vec2(0.5), vec2(1919.5, 1079.5));
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    // round the heads the plate is an inpaint (streaky): take the sky from 90 px higher there
    float d0 = min(layerDist(L_MEGUMI, qb), min(layerDist(L_YUJI, qb), layerDist(L_NOBARA, qb)));
    float zone = (1.0 - smoothstep(34.0, 56.0, d0)) * (1.0 - smoothstep(500.0, 590.0, qb.y));
    lin = mix(lin, paintLayer(L_BG, vec2(qb.x, qb.y - 92.0 < 16.0 ? 32.0 - (qb.y - 92.0) : qb.y - 92.0), e).rgb, zone);
    vec2 qf = q + vec2(0.0, -0.085 * (c.y - 522.0));            // un-drifted, for the sun
    float hgt = clamp((690.0 - qf.y) / 800.0, 0.0, 1.0);
    float sunL = ramp(f, 17.0 + 9.0 * hgt, 31.0 + 9.0 * hgt);   // the warm light climbs from the horizon up
    vec2 sq = qf - SUN;
    float sd = length(sq);
    vec3 warmSky = srgbToLinear(vec3(0.99, 0.74, 0.50));
    vec3 sunCol = srgbToLinear(vec3(1.0, 0.97, 0.80));
    vec3 skyAbove = paintLayer(L_BG, clamp(vec2(qb.x, qb.y - 108.0 < 16.0 ? 32.0 - (qb.y - 108.0) : qb.y - 108.0), vec2(0.5), vec2(1919.5, 1079.5)), e).rgb;
    lin = mix(lin, mix(skyAbove, warmSky, 0.85 * sun), 1.0 - smoothstep(50.0, 88.0, length(qb - SUN)));
    lin = mix(lin, mix(skyAbove, warmSky, 0.85 * sun), (1.0 - smoothstep(50.0, 88.0, sd)) * (1.0 - smoothstep(660.0, 680.0, qf.y)));
    vec2 sp = qf - (SUN + vec2(0.0, 62.0 * (1.0 - rise)));
    float ridge = mtnRidge(qb.x);
    float disc = (1.0 - smoothstep(43.0, 46.5, length(sp))) * (1.0 - smoothstep(ridge - 1.0, ridge + 1.0, qb.y)) * smoothstep(17.0, 18.5, f);
    lin = mix(lin, sunCol * 1.15, disc);
    vec4 mt = mountains(qb, sunL, e);
    lin = mix(lin, mt.rgb, mt.a);
    float ang = atan(sq.y, sq.x + 1e-4);
    float rays = 0.5 + 0.5 * fbm(vec2(ang * 5.0, t * 0.35 + 3.0), 3);
    float up = 1.0 - smoothstep(-40.0, 260.0, qf.y - SUN.y);
    vec3 glowC = srgbToLinear(vec3(1.0, 0.70, 0.36));
    lin += glowC * sun * up * (0.55 * exp(-sd / 150.0) + 0.24 * exp(-sd / 520.0) * (0.6 + 0.8 * rays)) + sunCol * 0.5 * burst * exp(-sd / 120.0) * up;
    lin += glowC * 0.16 * sunL * exp(-abs(qf.y - 690.0) / 150.0);

    // ---- the three of them ----
    vec2 pm = poseM(q, f);
    vec2 py = poseY(q, f);
    vec2 pn = poseN(q, f);
    float dm = layerDist(L_MEGUMI, pm);
    float dy = layerDist(L_YUJI, py);
    float dn = layerDist(L_NOBARA, pn);
    float d = min(dm, min(dy, dn));
    float facing = 0.25 + 0.75 * exp(-length(q - SUN) / 620.0);
    lin += glowC * sunL * 0.42 * facing * exp(-max(d, 0.0) / 11.0) * (1.0 - smoothstep(0.0, 34.0, d));

    vec4 fm = paintLayer(L_MEGUMI, pm, e);
    vec4 fy = paintLayer(L_YUJI, py, e);
    vec4 fn = paintLayer(L_NOBARA, pn, e);
    // Yuji's under-paint is for the shoulders only: never show it behind the others' heads
    fy.a *= 1.0 - max((1.0 - smoothstep(-2.0, 2.0, layerDist(L_MEGUMI, py))) * (1.0 - smoothstep(540.0, 620.0, py.y)),
                      (1.0 - smoothstep(-2.0, 2.0, layerDist(L_NOBARA, py))) * (1.0 - smoothstep(660.0, 740.0, py.y)));
    vec3 fig = fy.rgb;
    float fa = fy.a;
    // where one coat lies on another the lower one is in its shadow, and the shadow moves with the shove
    fig *= 1.0 - 0.22 * fy.a * max((1.0 - smoothstep(0.0, 16.0, dn)) * (1.0 - fn.a), (1.0 - smoothstep(0.0, 16.0, dm)) * (1.0 - fm.a)) * step(700.0, q.y);
    fig = mix(fig, fn.rgb, fn.a); fa = max(fa, fn.a);
    fig = mix(fig, fm.rgb, fm.a); fa = max(fa, fm.a);
    vec2 pf = fm.a > 0.5 ? pm : (fn.a > 0.5 ? pn : py);
    vec4 fc = paintLayer(L_FACES, pf, e);
    float own = fm.a > 0.5 ? fm.a : (fn.a > 0.5 ? fn.a : fy.a);
    fc.a *= smoothstep(0.35, 0.95, own);
    fig = mix(fig, fc.rgb, fc.a);

    // tears run down Yuji's cheeks (drawn; the art's two tears stay as their source)
    vec2 offA = vec2(838.0, 440.0) - poseY(vec2(838.0, 440.0), f);
    vec2 offB = vec2(1084.0, 428.0) - poseY(vec2(1084.0, 428.0), f);
    for (int i = 0; i < 2; i++) {
        float k = float(i);
        vec4 ta = tear(q, vec2(846.0, 400.0), vec2(838.0, 442.0), vec2(826.0, 480.0), vec2(806.0, 566.0), f - (2.0 + 27.0 * k), offA, e);
        vec4 tb = tear(q, vec2(1074.0, 380.0), vec2(1084.0, 428.0), vec2(1098.0, 500.0), vec2(1108.0, 590.0), f - (13.0 + 26.0 * k), offB, e);
        fig = mix(fig, ta.rgb, ta.a * fy.a);
        fig = mix(fig, tb.rgb, tb.a * fy.a);
    }

    // rim light inside the edge, strongest toward the sun
    vec2 toSun = normalize(SUN - q + vec2(1e-3));
    vec2 qo = q + 9.0 * toSun;
    float dS = min(layerDist(L_MEGUMI, poseM(qo, f)), min(layerDist(L_YUJI, poseY(qo, f)), layerDist(L_NOBARA, poseN(qo, f))));
    float sunSide = smoothstep(-2.0, 4.0, dS);
    float rim = smoothstep(-13.0, -1.5, d) * sunSide * (1.0 - fc.a * 0.6);
    vec3 gold = srgbToLinear(vec3(1.0, 0.76, 0.40));
    fig += gold * rim * sunL * (0.45 + 0.30 * burst) * facing;
    fig *= mix(vec3(1.0), vec3(1.07, 1.0, 0.92), sunL * sunSide * (1.0 - smoothstep(-60.0, 0.0, d)));

    // snow on hair and shoulders catches the light
    float white = smoothstep(0.62, 0.80, luminance(fig)) * (1.0 - smoothstep(0.05, 0.14, max(fig.r, max(fig.g, fig.b)) - min(fig.r, min(fig.g, fig.b))));
    white *= (1.0 - fc.a) * fa;
    vec2 cell = floor(q / 30.0);
    vec3 rnd = hash32(cell + 5.0);
    vec2 sc = (cell + 0.25 + 0.5 * rnd.xy) * 30.0;
    float tw = pow(0.5 + 0.5 * sin(t * (5.0 + 5.0 * rnd.z) + 40.0 * rnd.x), 6.0);
    float spark = star(q - sc, 7.0 + 5.0 * rnd.y) * tw * step(0.35, rnd.z);
    fig += sunCol * 1.7 * spark * white * sunL;
    fig += sunCol * 0.14 * white * sunL;

    lin = over(lin, vec4(fig, fa));

    // snow shaken off hair and shoulders by the laugh, the shove and the bump
    vec4 cl = clump(q, vec2(872.0, 168.0), f - 29.0, 9.0, -0.6);
    lin = over(lin, cl);
    cl = clump(q, vec2(1042.0, 128.0), f - 30.5, 8.0, 0.5);  lin = over(lin, cl);
    cl = clump(q, vec2(1150.0, 214.0), f - 36.8, 10.0, -1.4); lin = over(lin, cl);
    cl = clump(q, vec2(800.0, 688.0), f - 37.2, 9.0, -1.1);  lin = over(lin, cl);
    cl = clump(q, vec2(1500.0, 222.0), f - 36.4, 9.0, 1.2);  lin = over(lin, cl);
    cl = clump(q, vec2(1702.0, 214.0), f - 37.6, 8.0, 0.9);  lin = over(lin, cl);
    cl = clump(q, vec2(532.0, 214.0), f - 39.8, 9.0, -0.9);  lin = over(lin, cl);

    // a glint on each tear as the light reaches them
    float g1 = exp(-pow((f - 27.0) / 3.0, 2.0));
    float g2 = exp(-pow((f - 38.0) / 3.0, 2.0));
    vec2 tearA = 2.0 * vec2(836.0, 396.0) - poseY(vec2(836.0, 396.0), f);
    vec2 tearB = 2.0 * vec2(1083.0, 372.0) - poseY(vec2(1083.0, 372.0), f);
    lin += sunCol * (1.3 * g1 * star(q - tearA, 13.0) + 1.3 * g2 * star(q - tearB, 12.0));

    // ---- grade: cool before the sun, warm after ----
    float lum = luminance(lin);
    vec3 warmG = mix(vec3(0.70, 0.75, 0.98), vec3(1.07, 0.99, 0.88), smoothstep(0.04, 0.40, lum));
    lin *= mix(vec3(0.66, 0.73, 0.94), warmG, sunL);
    lin += glowC * 0.10 * burst * exp(-length(qf - SUN) / 260.0);

    // ---- breath in the cold air, each on their own rhythm ----
    vec3 brC = mix(vec3(0.62, 0.69, 0.90), vec3(1.0, 0.93, 0.84), sun);
    vec2 mM = 2.0 * vec2(402.0, 552.0) - poseM(vec2(402.0, 552.0), f);
    vec2 mY = 2.0 * vec2(985.0, 515.0) - poseY(vec2(985.0, 515.0), f);
    vec2 mN = 2.0 * vec2(1572.0, 585.0) - poseN(vec2(1572.0, 585.0), f);
    float pa = puff(q, mM, f - 3.0, 46.0) + puff(q, mM, f - 41.0, 54.0);
    pa += puff(q, mY, f - 7.0, 40.0);
    for (int i = 0; i < 3; i++) pa += puff(q, mY, f - (29.0 + 4.5 * float(i)), 36.0 + 5.0 * float(i % 2));
    pa += puff(q, mN, f - 11.0, 40.0) + puff(q, mN, f - 37.5, 46.0) + puff(q, mN, f - 43.0, 40.0);
    lin = mix(lin, brC, min(pa, 0.5) * (1.0 - 0.92 * fa));

    // ---- falling snow in front, three depths, pushed by the gust, lit warm once the sun is in ----
    float wind = 0.28 + 0.10 * sin(t * 0.8);
    float s0 = snowfall(q + 17.0, t, 92.0, 1.2, 2.3, 55.0, 23.0, wind);
    float s1 = snowfall(q, t, 240.0, 4.0, 7.5, 135.0, 3.0, wind);
    float s2 = snowfall(q + 53.0, t, 140.0, 2.0, 3.8, 85.0, 11.0, wind);
    vec3 snowC = mix(vec3(0.72, 0.78, 0.95), vec3(1.0, 0.96, 0.88), sun);
    lin = mix(lin, snowC * 0.9, 0.5 * s0);
    lin = mix(lin, snowC * 0.95, 0.7 * s2);
    lin = mix(lin, snowC, 0.9 * s1);
    return lin;
}
