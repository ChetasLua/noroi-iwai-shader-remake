// e5 p2  Rain. Close on the scream. The head whips back out of p1's rise, the jaw drops, he screams in shudders
// until the air is gone (f21), sags, catches a breath (f27-31), screams again, hoarser (f32-43), and is spent.
// Water runs: beads creep down the drawn streams, chin and hair drips swell, pinch off and fall.
// f18-31 the rain slows and stops, hangs as beads (f31-40), then rises and fans out (f40-54); f54-70 the frame
// bleeds to white from the lights down to the ink. See ../RIG.md.

#define SHOT_GRAIN 0.0
#define SHOT_VIGNETTE 0.0

const vec3 RAINC = vec3(0.62, 0.70, 0.82);
const vec2 NECK = vec2(960.0, 770.0);
const vec2 MOUTH = vec2(975.0, 465.0);
const vec2 MOUTH_R = vec2(135.0, 95.0);
const vec2 EYE_L = vec2(800.0, 262.0);      // image left
const vec2 EYE_R = vec2(1088.0, 240.0);
const vec2 NOSE = vec2(960.0, 288.0);

// ---------------- acting curves: the scream is played in sob PHRASES ----------------
// phrase 1: arrival f0-6, wide hold f6-15, push f15-20, breaking release f20-26 (two steps down)
// intake f26-30 (mouth narrows, shoulders lift, chin pulled down), anticipation f30-32 (closes a little more)
// phrase 2: snaps open f32-35 (chin tips up), hoarse hold f35-43, breaking release f43-50; small intake f50-53;
// last swell f53-60 into the white. Small tremble on 2s rides on top of the slow phrase, never the whole motion.
float amp(float f) { return ramp(f, 0.0, 3.0) * (1.0 - 0.7 * ramp(f, 20.0, 25.0) + 0.6 * ramp(f, 31.0, 34.0) - 0.5 * ramp(f, 43.0, 50.0)); }
// how hard he is pushing (holds, not spikes): squeezes the eyes, bunches the cheeks, presses the brows together
float peaks(float f) {
    return 0.7 * ramp(f, 1.0, 5.0) * (1.0 - ramp(f, 15.0, 17.0)) + ramp(f, 15.0, 17.0) * (1.0 - ramp(f, 20.0, 23.0))
         + ramp(f, 32.0, 35.0) * (1.0 - ramp(f, 43.0, 47.0)) + 0.55 * ramp(f, 53.0, 57.0);
}
// a random value held for two frames: tremble on 2s
float tr2(float f, float seed) { return 2.0 * hash12(vec2(on2s(f), seed)) - 1.0; }
float jawOpen(float f) {
    float o = 0.58 + 0.50 * snap(f, 0.5, 6.0)
            + 0.12 * ramp(f, 15.0, 17.0)                                                 // push
            - 0.30 * ramp(f, 20.0, 22.0) + 0.05 * bump(f, 21.5, 2.5) - 0.24 * ramp(f, 23.5, 26.0)   // breaks, two steps
            - 0.06 * bump(f, 29.5, 3.0)                                                  // anticipation: shuts a little more
            + 0.58 * snap(f, 32.0, 4.0)                                                  // second scream
            - 0.18 * ramp(f, 43.0, 45.0) - 0.18 * ramp(f, 47.0, 50.0)                    // breaks again
            + 0.12 * ramp(f, 53.0, 58.0);                                                // last swell
    float hold = clamp(peaks(f), 0.0, 1.0) * amp(f);
    o += 0.035 * tr2(f, 7.0) * hold;                                                     // tremble on 2s while held
    return clamp(o, 0.5, 1.24);
}
float catchB(float f) { return bump(f, 26.0, 5.0); }        // the breath in: mouth narrows
float headCore(float f) {      // head height, px, + = down (chin pulled in), - = thrown back (chin up)
    return 22.0 * (1.0 - spring(f, 0.0, 1.6, 6.0)) - 6.0 * ramp(f, 14.0, 17.0) + 18.0 * ramp(f, 20.0, 26.0) + 5.0 * catchB(f)
         + 4.0 * bump(f, 29.5, 3.0) - 30.0 * ramp(f, 31.5, 35.5) + 16.0 * ramp(f, 43.0, 52.0) - 6.0 * ramp(f, 53.0, 58.0);
}
float headTremY(float f) { return 1.6 * tr2(f, 3.0) * amp(f) * (0.3 + 0.7 * peaks(f)); }
float headTremX(float f) { return 1.8 * tr2(f, 5.0) * amp(f) * (0.3 + 0.7 * peaks(f)); }
float headDy(float f) { return headCore(f) + headTremY(f); }
float headRoll(float f) {      // small: the neck stays the anchor, sway follows the breath
    return -0.014 * (1.0 - spring(f, 0.0, 1.2, 5.0)) - 0.012 * ramp(f, 20.0, 26.0) + 0.026 * ramp(f, 31.5, 36.0)
         - 0.020 * ramp(f, 43.0, 55.0) + 0.0025 * tr2(f, 11.0) * amp(f);
}
float sobs(float f) {          // the chest hitches, on the breaks and the breath: each one jumps and rings down
    return 0.6 * jiggle(f, 10.5, 3.0, 5.0) + 1.3 * jiggle(f, 20.0, 2.8, 5.0) + 1.1 * jiggle(f, 23.5, 3.0, 5.0)
         + 1.6 * jiggle(f, 26.5, 3.0, 4.5) + 0.8 * jiggle(f, 38.0, 3.2, 5.0) + 1.2 * jiggle(f, 43.0, 2.6, 5.0)
         + 1.2 * jiggle(f, 47.0, 2.5, 5.0) + 0.9 * jiggle(f, 51.0, 2.5, 5.0);
}
float shBase(float f) {        // the shoulders' phrase, px, + = down
    return -14.0 * ramp(f, 0.0, 5.0) - 5.0 * ramp(f, 15.0, 17.0) + 24.0 * ramp(f, 20.0, 26.0) - 30.0 * snap(f, 26.0, 4.5)
         + 4.0 * bump(f, 29.5, 3.0) + 10.0 * ramp(f, 35.0, 42.0) + 18.0 * ramp(f, 43.0, 50.0) - 8.0 * bump(f, 50.0, 4.0);
}
// shoulders run 2.5 frames behind the head's phrase; hitches and a small tremble on 2s on top
float shDy(float f) { return shBase(f - 2.5) - 6.0 * sobs(f) + 1.4 * tr2(f, 13.0) * amp(f) * peaks(f); }
float squeeze(float f) { return clamp(0.5 * amp(f) + 0.55 * peaks(f) - 0.8 * bump(f, 25.5, 6.0), 0.0, 1.0); }

// ---------------- rain clocks (analytic integrals of the speeds) ----------------
// falls at full speed until f14, slows over 16 frames (long streak -> shorter -> tear -> bead), hangs f30-36,
// then lifts, accelerating, from f36.
float gI(float x) { x = clamp(x, 0.0, 1.0); return x * x * x - 0.5 * x * x * x * x; }   // integral of smoothstep
float phFall(float f) { return f - 16.0 * gI((f - 14.0) / 16.0) - max(f - 30.0, 0.0); }   // integral of 1 - ramp(14,30)
float phRise(float f) { return 14.0 * gI((f - 36.0) / 14.0) + max(f - 50.0, 0.0); }        // integral of ramp(36,50)
float rainVel(float f) { return 1.0 - ramp(f, 14.0, 30.0) - 0.8 * ramp(f, 36.0, 50.0); }

// a sheet of drops: streaks while fast, round hanging beads when stopped, the trail behind the direction of travel.
// returns (coverage, highlight)
vec2 rainDrops(vec2 uv, float cw, float len, float ph, float th, float seed, float dens, float stK, float dir, float hang, float t) {
    uv.x += uv.y * 0.27 + (dir < 0.0 ? 0.0 : 0.0);
    float col = floor(uv.x / cw);
    float r = hash12(vec2(col, seed));
    float r2 = hash12(vec2(col, seed + 31.0));
    float x = (fract(uv.x / cw) - 0.5) * cw - (r - 0.5) * cw * 0.6;
    float y = uv.y / len - ph * (0.75 + 0.5 * r2) + r * 23.0;
    float cy = floor(y);
    float ly = (fract(y) - 0.5) * len;
    float on = step(1.0 - dens, hash12(vec2(col + 7.0, cy + seed)));
    float rr = hash12(vec2(cy, col + seed));
    x += hang * 1.6 * sin(t * 6.0 + rr * 40.0);
    ly += hang * 1.2 * sin(t * 4.3 + rr * 25.0);
    // shape by speed: a long streak, shorter, a tear, then a round bead (bigger as it gathers when it hangs)
    float rad = th * mix(3.0, 0.55, sqrt(stK)) * (0.8 + 0.4 * rr);
    float tl = stK * len * (dir < 0.0 ? 0.16 : 0.42);
    // undo the slant so a bead is round, not a sheared boat; the trail runs along the slant
    vec2 a = vec2(x - 0.27 * ly, ly);
    vec2 sd = vec2(-0.26, 0.966);
    float h = clamp(-dir * dot(a, sd) / max(tl, 1e-3), 0.0, 1.0);
    vec2 cp = -dir * tl * h * sd;
    float d = length(a - cp) - mix(rad, 0.25 * rad, h);
    float cov = on * (1.0 - smoothstep(-0.7, 0.7, d));
    float hl = on * (1.0 - smoothstep(0.0, 0.42 * rad, length(a + vec2(0.32, 0.38) * rad))) * (1.0 - stK);
    return vec2(cov, hl);
}

// a water bead or a running head: round end at c, tail toward u (unit) of length L; water over what is under it,
// a thin dark lower rim and a white crescent, like the drawn drops
vec3 bead(vec3 lin, vec2 p, vec2 c, float r, vec2 u, float L, float e, float k) {
    vec2 x = p - c;
    if (dot(x, x) > (r + L + 4.0) * (r + L + 4.0) || k <= 0.0) return lin;
    float h = clamp(dot(x, u) / max(L, 1e-3), 0.0, 1.0);
    float rad = mix(r, 0.3 * r, h);
    float d = length(x - u * L * h) - rad;
    float cov = (1.0 - smoothstep(-e, e, d)) * k;
    vec3 body = mix(lin, vec3(0.66, 0.70, 0.76), 0.42) * 1.08;
    float rimSide = smoothstep(-0.2, 0.7, dot(normalize(x + vec2(1e-4)), vec2(0.5, 0.86)));
    float rim = (1.0 - smoothstep(0.0, 1.4 * e + 0.12 * r, abs(d + 0.6 * e))) * rimSide;
    body = mix(body, lin * 0.62, rim * 0.9);
    float hl = 1.0 - smoothstep(0.0, 0.32 * r + e, length(x + vec2(0.32, 0.38) * r));
    body = mix(body, vec3(0.95, 0.97, 1.0), hl * 0.9);
    return mix(lin, body, cov);
}

// stream paths over the face (source px): eye corner or brow -> drip tip. 5 streams x 4 points
vec2 streamPt(int s, int i) {
    int k = s * 4 + i;
    return k == 0 ? vec2(735.0, 305.0) : k == 1 ? vec2(742.0, 420.0) : k == 2 ? vec2(775.0, 590.0) : k == 3 ? vec2(837.0, 700.0)
         : k == 4 ? vec2(806.0, 300.0) : k == 5 ? vec2(812.0, 420.0) : k == 6 ? vec2(838.0, 560.0) : k == 7 ? vec2(878.0, 664.0)
         : k == 8 ? vec2(922.0, 600.0) : k == 9 ? vec2(905.0, 660.0) : k == 10 ? vec2(912.0, 720.0) : k == 11 ? vec2(931.0, 755.0)
         : k == 12 ? vec2(1100.0, 255.0) : k == 13 ? vec2(1106.0, 380.0) : k == 14 ? vec2(1128.0, 520.0) : k == 15 ? vec2(1133.0, 684.0)
         : k == 16 ? vec2(1092.0, 600.0) : k == 17 ? vec2(1080.0, 680.0) : k == 18 ? vec2(1056.0, 750.0) : vec2(1043.0, 797.0);
}
vec2 pathAt(int s, float u, out vec2 dirUp) {
    float x = clamp(u, 0.0, 0.999) * 3.0;
    int i = int(floor(x));
    vec2 a = streamPt(s, i);
    vec2 b = streamPt(s, i + 1);
    dirUp = normalize(a - b);
    return mix(a, b, fract(x));
}

// where a point of the head ends up (reference px) after the head pose: for things that leave it
vec2 headFwd(vec2 o, float dx, float dy, float roll) { return NECK + rot2(roll) * (o - NECK) + vec2(dx, dy); }

vec3 shot(vec2 fragCoord, float t, float f) {
    float phF = phFall(f);
    float phR = phRise(f);
    float ph = phF - 0.8 * phR;
    float vel = rainVel(f);
    float stretchK = clamp((abs(vel) - 0.06) / 0.94, 0.0, 1.0);   // streak length eases down with the speed
    float dir = vel >= 0.0 ? 1.0 : -1.0;
    float hang = 1.0 - smoothstep(0.0, 0.18, abs(vel));
    float a = amp(f);
    float lift = ramp(f, 36.0, 50.0);
    float spread = 0.28 * phR / 25.0;                  // rising drops fan out from the middle
    float tc = 0.7 * f + 0.3 * phF;                    // tears keep running, a little slower while time hangs

    // pose values, each part called a little later than the one that drives it
    float hy = headDy(f - 2.0);
    float hx = headTremX(f - 2.0);
    float hroll = headRoll(f - 2.0);
    float jo = jawOpen(f - 1.0);
    float sq = squeeze(f - 1.0);
    float pk = peaks(f - 1.0);

    // ---- camera: slow push toward the face, follows the head late, shakes with the scream ----
    float k = ramp(f, 0.0, 71.0) * 0.5 + 0.5 * f / 71.0;
    float vh = mix(1040.0, 860.0, k);
    vec2 c = vec2(960.0 + 6.0 * sin(t * 0.8) + 60.0 * headRoll(f - 5.0), mix(532.0, 470.0, k) + 0.35 * headCore(f - 4.5));
    c += (a * 1.6 + 1.6 * pk) * vec2(sin(t * 21.0), sin(t * 27.0 + 1.0));
    c.y = clamp(c.y, 0.5 * vh + 3.0, 1052.0 - 0.5 * vh);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // ---- sky: two cloud decks drifting at different speeds, a far veil of rain ----
    vec2 qs = q + vec2(-38.0 * t + 70.0, 0.0) + 16.0 * vec2(fbm(q * 0.003 + vec2(t * 0.12, 0.0), 3), fbm(q * 0.003 + 9.0, 3));
    qs.x = abs(qs.x);
    qs.x = REF_SIZE.x - abs(REF_SIZE.x - qs.x);
    qs = clamp(qs, vec2(1.0), REF_SIZE - 1.0);
    vec3 lin = paintLayer(L_BG, qs, e).rgb;
    float cl = fbm(vec2(q.x * 0.0016 + t * 0.09, q.y * 0.0030), 4);
    float cl2 = fbm(vec2(q.x * 0.0035 - t * 0.05, q.y * 0.006 + 4.0), 3);
    lin *= 0.86 + 0.20 * cl + 0.08 * cl2;
    float wx = 0.5 + 0.5 * sin(t * 1.7 + q.x * 0.002);
    lin = mix(lin, RAINC * 0.30, 0.05 * wx * (1.0 - lift));

    vec2 qr = vec2(960.0 + (q.x - 960.0) / (1.0 + spread) + 4.0 * phR, q.y);
    vec2 far = rainDrops(qr, 34.0, 210.0, ph * 0.105, 1.3, 1.0, 0.6, stretchK, dir, hang, t)
             + rainDrops(qr + 700.0, 23.0, 150.0, ph * 0.12, 1.0, 5.0, 0.55, stretchK, dir, hang, t);
    lin += RAINC * (0.20 * far.x + 0.25 * far.y);

    // ---- pose (inverse maps, body first, then head, then face) ----
    vec2 p = q;
    // shoulders heave on their own sides; the head has its own height; the neck stretches between them
    float side = smoothstep(520.0, 1400.0, q.x);
    float sh = mix(shDy(f), shDy(f - 1.4) + 3.0 * sobs(f - 0.8) - 2.0 * sobs(f), side);
    float wS = smoothstep(650.0, 880.0, q.y);
    p.y -= mix(hy, sh, wS);
    p.x -= hx * (1.0 - wS);
    p = turn(p, vec2(960.0, 1040.0), 0.012 * bump(f, 27.0, 9.0) - 0.008 * bump(f, 44.0, 14.0) + 0.004 * (shDy(f) - shDy(f - 1.4)) * 0.3, wS);
    // the hood rim answers the neck late
    float hood = boxMask(q, vec2(420.0, 690.0), vec2(1500.0, 900.0), 60.0) * (1.0 - ellipseMask(q, vec2(960.0, 800.0), vec2(170.0, 120.0), 40.0));
    p.y -= hood * (0.45 * (shDy(f - 3.0) - shDy(f)) + 0.12 * (headCore(f - 4.0) - headCore(f - 2.0)));
    // torn jacket flaps trail the shoulders, twitch on every sob and flutter, lift as the rain rises
    float flapL = ellipseMask(p, vec2(275.0, 925.0), vec2(95.0, 60.0), 30.0);
    float flapR = ellipseMask(p, vec2(1620.0, 930.0), vec2(120.0, 60.0), 30.0);
    float calm = ramp(f, 18.0, 40.0);
    p.y -= (flapL + flapR) * (0.4 * (shDy(f - 3.0) - shDy(f)));
    p += flapL * vec2((3.0 * sin(t * 5.0) + 2.0 * sin(t * 8.3 + 1.0)) * (1.0 - 0.6 * calm) + 5.0 * sobs(f - 2.0), 3.0 * sobs(f - 3.0));
    p += flapR * vec2(-(3.0 * sin(t * 4.3 + 2.0) + 2.0 * sin(t * 7.1)) * (1.0 - 0.6 * calm) - 4.0 * sobs(f - 2.6), 2.5 * sobs(f - 3.4));
    p.y += (flapL + flapR) * 7.0 * lift;
    // rain worries the torn cloth: small flutter held on 2s, more at the ragged edges
    p += (flapL + flapR) * vec2(2.2 * tr2(f, 21.0), 1.6 * tr2(f, 23.0)) * (1.0 - 0.7 * calm);
    // hood folds compress as the chin tips back and open as it comes down; they settle 3 frames late
    float hoodF = ellipseMask(p, vec2(960.0, 760.0), vec2(470.0, 120.0), 60.0) * (1.0 - ellipseMask(p, vec2(960.0, 790.0), vec2(150.0, 90.0), 40.0));
    p = stretch(p, vec2(960.0, 720.0), vec2(1.0 - 0.0008 * headCore(f - 3.0), 1.0 + 0.0028 * headCore(f - 3.0)), hoodF);
    // neck tendons tighten on the peaks
    p = stretch(p, vec2(960.0, 810.0), vec2(1.0 - 0.035 * pk, 1.0 + 0.015 * pk), ellipseMask(p, vec2(960.0, 800.0), vec2(150.0, 110.0), 50.0));
    // head rolls on the neck
    p = bend(p, NECK, vec2(0.0, -1.0), hroll, 240.0);
    // pitch: the features travel on the skull as the head comes forward or goes back
    p = slide(p, vec2(965.0, 400.0), vec2(360.0, 400.0), vec2(0.0, 0.42 * headCore(f - 2.0)));
    // wet hair clumps: they answer the head's tremble 2.5 frames late, side locks heavier and later still
    float hairW = clamp((1.0 - smoothstep(170.0, 240.0, p.y)) + ellipseMask(p, vec2(630.0, 320.0), vec2(120.0, 170.0), 40.0)
                + ellipseMask(p, vec2(1262.0, 300.0), vec2(105.0, 170.0), 40.0), 0.0, 1.0);
    p -= hairW * vec2(headTremX(f - 4.5) - hx, headTremY(f - 4.5) - headTremY(f - 2.0));
    float lagRoll = headRoll(f - 6.5) - hroll;
    float lagY = headCore(f - 6.5) - headCore(f - 2.0);
    float lockL = ellipseMask(p, vec2(630.0, 320.0), vec2(105.0, 155.0), 40.0);
    float lockR = ellipseMask(p, vec2(1262.0, 300.0), vec2(90.0, 160.0), 40.0);
    float gust = 0.010 * sin(t * 3.3) + 0.007 * sin(t * 7.7 + 1.0);
    p = sway(p, vec2(720.0, 190.0), 330.0, 1.6 * lagRoll + gust + 0.045 * lift + 0.0012 * lagY + 0.004 * sobs(f - 5.0), lockL);
    p = sway(p, vec2(1190.0, 170.0), 330.0, 1.6 * lagRoll + gust * 0.8 - 0.045 * lift - 0.0012 * lagY - 0.004 * sobs(f - 5.5), lockR);
    // fringe tips over the forehead shiver
    float fringe = boxMask(p, vec2(700.0, 120.0), vec2(1220.0, 215.0), 40.0);
    p.x += fringe * (2.0 * sin(p.x * 0.05 + t * 9.0) * a + 30.0 * lagRoll);
    // jaw; the mouth narrows on the breath catch
    p = stretch(p, MOUTH, vec2(1.0 - 0.10 * catchB(f - 1.0) + 0.03 * pk, 1.0), ellipseMask(p, MOUTH, MOUTH_R * vec2(1.35, 1.5), 40.0));
    p = jaw(p, MOUTH, MOUTH_R, jo);
    // nose and cheeks scrunch up when he squeezes; nostrils flare on every peak and on the gasp
    p = slide(p, vec2(960.0, 318.0), vec2(150.0, 60.0), vec2(0.0, -5.0 * sq + 3.0 * (jo - 1.0)));
    // the cheek and jaw mass stretch with the open mouth and bunch up under the eyes on every push
    float chL = ellipseMask(p, vec2(770.0, 450.0), vec2(140.0, 130.0), 50.0);
    float chR = ellipseMask(p, vec2(1160.0, 430.0), vec2(130.0, 125.0), 50.0);
    vec2 chS = vec2(1.0 + 0.05 * pk - 0.04 * (jo - 1.0), 1.0 + 0.12 * (jo - 1.0) - 0.06 * pk);
    p = stretch(p, vec2(770.0, 380.0), chS, chL);
    p = stretch(p, vec2(1160.0, 360.0), chS, chR);
    p = slide(p, vec2(770.0, 420.0), vec2(150.0, 120.0), vec2(4.0 * pk, -7.0 * pk));
    p = slide(p, vec2(1160.0, 400.0), vec2(140.0, 115.0), vec2(-4.0 * pk, -7.0 * pk));
    float fl = 0.07 * pk + 0.09 * catchB(f) + 0.015 * tr2(f, 19.0) * a;
    p = stretch(p, NOSE, vec2(1.0 + fl, 1.0 + 0.4 * fl), ellipseMask(p, NOSE, vec2(70.0, 34.0), 18.0));
    // cheeks push the lower lids up; the eyes screw shut harder on the peaks and flutter; brows press down
    float flut = 0.04 * tr2(f, 17.0) * a * peaks(f);
    p = slide(p, EYE_L + vec2(0.0, 42.0), vec2(120.0, 50.0), vec2(0.0, -7.0 * pk - 2.0 * sq));
    p = slide(p, EYE_R + vec2(0.0, 40.0), vec2(115.0, 48.0), vec2(0.0, -6.0 * pk - 2.0 * sq));
    float s = 1.0 - 0.30 * sq - 0.22 * pk + flut;
    p = stretch(p, EYE_L, vec2(1.0 + 0.04 * pk, s), ellipseMask(p, EYE_L, vec2(100.0, 34.0), 14.0));
    p = stretch(p, EYE_R, vec2(1.0 + 0.04 * pk, s - flut * 0.6), ellipseMask(p, EYE_R, vec2(100.0, 32.0), 14.0));
    p = slide(p, vec2(800.0, 212.0), vec2(120.0, 34.0), vec2(2.0 * sq + 7.0 * pk, 6.0 * sq + 6.0 * pk - 2.0 + 30.0 * flut));
    p = slide(p, vec2(1065.0, 198.0), vec2(120.0, 34.0), vec2(-2.0 * sq - 7.0 * pk, 6.0 * sq + 6.0 * pk - 2.0 - 20.0 * flut));
    // tears pooled on the lower lids quiver
    p.y += 1.2 * sin(t * 11.0 + p.x * 0.05) * (ellipseMask(p, vec2(760.0, 300.0), vec2(55.0, 16.0), 10.0) + ellipseMask(p, vec2(1105.0, 250.0), vec2(55.0, 14.0), 10.0));

    vec4 body = paintLayer(L_BODY, p, e);
    vec4 face = paintLayer(L_FACE, p, e);
    vec4 marks = paintLayer(L_MARKS, p, e);
    vec3 fig = over(body.rgb, face);
    float figA = max(body.a, face.a);
    fig = over(fig, marks);
    // highlights slide down the drawn streams (wet = pale, unsaturated paint on him, not teeth or eyes)
    float sat = max(fig.r, max(fig.g, fig.b)) - min(fig.r, min(fig.g, fig.b));
    float notFeat = 1.0 - max(ellipseMask(p, MOUTH, MOUTH_R * vec2(1.05, 1.1), 8.0), max(ellipseMask(p, EYE_L, vec2(70.0, 22.0), 6.0), ellipseMask(p, EYE_R, vec2(66.0, 20.0), 6.0)));
    float wet = smoothstep(0.42, 0.62, fig.b) * (1.0 - smoothstep(0.10, 0.24, sat)) * max(figA, marks.a) * notFeat;
    float run = 0.5 + 0.5 * sin(p.y * 0.045 - tc * 1.9 + 6.0 * valueNoise(vec2(p.x * 0.04, 0.0)));
    fig += vec3(0.55) * wet * pow(run, 4.0);
    fig *= 1.0 - 0.18 * wet * (1.0 - run);
    // water running: heads creep down each stream, new ones start at the eyes and brows; offset left and right
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        for (int j = 0; j < 2; j++) {
            float fj = float(j);
            // one tear: wells at the lid (grows, ~8 f), runs down the stream (accelerating, 6-10 f), beads at the
            // jaw and joins the chin drip. Each stream has its own period, so they never move together.
            float per = 20.0 + 9.0 * hash12(vec2(fi, fj + 3.0));
            float u = fract(tc / per + 0.53 * fj + 0.29 * fi + 0.17 * step(2.5, fi));
            float well = 0.36;
            float runU = clamp((u - well) / 0.42, 0.0, 1.0);
            float uu = runU * runU;                                                    // gathers speed as it runs
            vec2 dUp;
            vec2 hp = pathAt(i, uu, dUp);
            float r = (5.5 + 2.5 * hash12(vec2(fi + 9.0, fj))) * mix(0.35 + 0.65 * smoothstep(0.0, well, u), 1.0, step(well, u));
            r *= 1.0 + 0.12 * bump(u, well - 0.04, 0.10);                              // swells just before it lets go
            float kk = smoothstep(0.0, 0.06, u) * (1.0 - smoothstep(0.86, 0.96, u));
            hp.y += 3.0 * (1.0 - step(well, u)) * smoothstep(0.0, well, u);            // sags on the lid
            fig = bead(fig, p, hp, r, dUp, 2.0 + 46.0 * runU * (1.0 - 0.4 * runU), e, kk * max(figA, marks.a));
        }
    }
    // drips swell at the chin tips on the rain's clock and pinch off
    for (int i = 0; i < 4; i++) {
        vec2 tip = i == 0 ? vec2(837.0, 702.0) : i == 1 ? vec2(931.0, 757.0) : i == 2 ? vec2(1133.0, 686.0) : vec2(1043.0, 799.0);
        float per = i == 0 ? 11.0 : i == 1 ? 14.5 : i == 2 ? 12.5 : 16.0;
        float cyc = fract((phF + 3.1 * float(i) + 2.0) / per);
        float r = 3.0 + 5.0 * pow(cyc, 1.5);
        fig = bead(fig, p, tip + vec2(0.0, 1.0 + 7.0 * cyc * cyc), r, vec2(0.0, -1.0), 6.0 + 6.0 * cyc, e, 1.0);
    }
    lin = over(lin, vec4(fig, max(figA, marks.a)));

    // released drops: off the chin tips and the hair tips. They fall on the rain's clock, hang, rise and fan out
    for (int i = 0; i < 8; i++) {
        float fi = float(i);
        vec2 o = i == 0 ? vec2(837.0, 710.0) : i == 1 ? vec2(931.0, 765.0) : i == 2 ? vec2(1133.0, 694.0) : i == 3 ? vec2(1043.0, 807.0)
               : i == 4 ? vec2(545.0, 300.0) : i == 5 ? vec2(570.0, 492.0) : i == 6 ? vec2(1300.0, 326.0) : vec2(1305.0, 406.0);
        float per = i == 0 ? 11.0 : i == 1 ? 14.5 : i == 2 ? 12.5 : i == 3 ? 16.0 : 9.0 + 2.3 * fi - 8.0;
        float off = i < 4 ? 3.1 * fi + 2.0 : 1.7 * fi;
        float chin = i < 4 ? 1.0 : 0.0;
        o = headFwd(o, hx, hy + chin * (jo - 1.0) * 60.0, hroll);
        float nNow = floor((phF + off) / per);
        for (int j = 1; j <= 2; j++) {
            float rel = (nNow - float(j) + 1.0) * per - off;        // clock at which it let go
            float age = phF - rel;
            if (rel < -3.0 || age < 0.0) continue;
            vec2 pos = o + vec2(-0.25 * age * (1.0 - chin) * sign(o.x - 960.0) * -1.0, 2.4 * age * age);
            pos.y -= 7.0 * pow(phR, 1.5);
            pos.x = 960.0 + (pos.x - 960.0) * (1.0 + spread);
            float rr = mix(7.5, 5.5, smoothstep(0.0, 4.0, age)) * (chin > 0.5 ? 1.0 : 0.8);
            float stK = clamp(abs(vel) * smoothstep(1.0, 5.0, age), 0.0, 1.0);
            pos += hang * vec2(1.4 * sin(t * 5.0 + fi), 1.0 * sin(t * 3.7 + fi * 2.0));
            lin = bead(lin, q, pos, rr, vec2(0.0, -dir), 3.0 + 26.0 * stK, e, 1.0);
        }
    }

    // ---- grade into p1's rain palette: desaturated blue-grey; only skin and hair keep some warmth. The full
    // colour comes back just before the white-out (f50-58) ----
    {
        float gk = 1.0 - ramp(f, 50.0, 58.0);
        float warm = smoothstep(0.33, 0.50, lin.g / max(lin.r, 1e-4)) * step(lin.b, lin.r);   // skin / pink hair
        vec3 cool = vec3(luminance(lin)) * vec3(0.90, 0.96, 1.10);
        lin = mix(lin, cool, gk * mix(0.55, 0.22, warm));
        lin *= mix(1.0, 0.90, gk);
    }
    vec2 v = fragCoord / vec2(1920.0, 1080.0) - 0.5;
    lin *= 1.0 - 0.45 * dot(v, v);
    lin += 0.010 * (hash12(fragCoord + f * 17.0) - 0.5);

    // ---- f54-70: bleed to white from the lights down: teeth, tear lights and skin first, sky, then the ink and
    // the dark of the mouth last ----
    float x = clamp((f - 53.5) / 17.0, 0.0, 1.0);
    float L = clamp(luminance(lin) * 1.55, 0.0, 1.3);
    lin += vec3(0.9, 0.95, 1.0) * 0.6 * x * smoothstep(0.75, 1.2, L);              // lights bloom
    float thr = 1.25 - 1.42 * x;
    float b = smoothstep(thr - 0.25, thr + 0.05, L);
    b = mix(b, max(b, smoothstep(0.40, 0.90, x)), 1.0 - max(figA, marks.a));      // the sky lifts evenly, before his ink
    lin = mix(lin, vec3(1.0 + 0.4 * x), b);

    // near rain, over him, fixed to the lens; the beads stay visible into the white as cool rims
    vec2 sc = fragCoord;
    sc.y = 1080.0 - sc.y;
    sc.x = 960.0 + (sc.x - 960.0) / (1.0 + spread * 1.3) + 6.0 * phR;
    vec2 near = rainDrops(sc, 61.0, 420.0, ph * 0.075, 2.2, 11.0, 0.42, stretchK, dir, hang, t)
              + rainDrops(sc + 900.0, 97.0, 640.0, ph * 0.06, 3.4, 17.0, 0.4, stretchK, dir, hang, t);
    vec3 dropC = mix(RAINC * 0.26 + lin, vec3(0.70, 0.76, 0.86), smoothstep(0.3, 0.9, x));
    lin = mix(lin, dropC, clamp(near.x, 0.0, 1.0) * (1.0 - smoothstep(0.92, 1.0, x)) * mix(1.0, 0.8, x));
    lin += vec3(0.9) * near.y * 0.5 * (1.0 - x);
    lin = mix(lin, vec3(1.4), smoothstep(0.93, 1.0, x));
    return max(lin, 0.0);
}
