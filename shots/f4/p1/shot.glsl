// f4 p1  the blade sweep and the duck, RIGGED (see ../RIG.md). f0-8 wide: Mahoraga's whole body whips the blade
// round (hips -> chest -> shoulder -> elbow -> blade, head and wheel late), the white arc trails it (f2-7);
// Sukuna drops under it, hand slapping flat, balance arm flung up. f9 cut: close on Sukuna watching the arc thin
// overhead and laughing.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.28

const vec2 AC = vec2(950.0, 500.0);            // centre of the arc's ellipse
#define HALF (REF_SIZE * 0.5)      // the key art is traced at 2x so thin ink survives; the shot works in 1x pixels
#define paintLayer(L, p, e) paintLayer(L, (p) * 2.0, e)
#define layerDist(L, p) (0.5 * layerDist(L, (p) * 2.0))

// Mahoraga skeleton
const vec2 M_WAIST = vec2(1470.0, 600.0);
const vec2 M_NECK = vec2(1490.0, 445.0);
const vec2 M_MOUTH = vec2(1488.0, 402.0);
const vec2 M_WROOT = vec2(1490.0, 300.0);
const vec2 M_SH_R = vec2(1335.0, 385.0);
const vec2 M_EL_R = vec2(1120.0, 352.0);
const vec2 M_WR_R = vec2(880.0, 345.0);
const vec2 M_SH_L = vec2(1655.0, 385.0);
const vec2 M_EL_L = vec2(1760.0, 425.0);
const vec2 M_WR_L = vec2(1795.0, 480.0);
// Sukuna skeleton
const vec2 S_HIP = vec2(420.0, 960.0);
const vec2 S_NECK = vec2(450.0, 748.0);
const vec2 S_EYE = vec2(468.0, 688.0);
const vec2 S_MOUTH = vec2(505.0, 712.0);
const vec2 S_SH_B = vec2(345.0, 615.0);
const vec2 S_EL_B = vec2(220.0, 605.0);
const vec2 S_WR_B = vec2(125.0, 665.0);
const vec2 S_PALM = vec2(455.0, 1030.0);

// A mouth opened by drawing: the lower teeth, lip and chin drop away from the upper row along the bite line
// (c = centre of the bite line, tilt = its slope, hw = half its length, chin = how far below the skin takes up the
// drop, d = the drop in pixels at the middle). The gap that opens is painted as the inside of the mouth in
// paintMouth(): dark throat, tongue low, an ink edge along both rows.
vec2 mouthOpen(vec2 p, vec2 c, float tilt, float hw, float chin, float d, out vec3 gapInfo) {
    vec2 u = rot2(-tilt) * (p - c);
    float lens = sqrt(max(1.0 - (u.x / hw) * (u.x / hw), 0.0));
    float dl = d * pow(lens, 0.7);
    gapInfo = vec3(0.0, 0.0, dl);
    if (dl < 0.05 || u.y < 0.0) return p;
    if (u.y < dl) { gapInfo = vec3(1.0, u.y / max(dl, 1e-3), dl); return p; }
    float y2 = u.y - dl * (1.0 - clamp((u.y - dl) / chin, 0.0, 1.0));
    return c + rot2(tilt) * vec2(u.x, y2);
}
vec3 paintMouth(vec3 col, vec3 gapInfo, float e) {
    if (gapInfo.x < 0.5) return col;
    float y = gapInfo.y * gapInfo.z;                           // pixels below the upper row
    float edge = min(y, gapInfo.z - y);
    vec3 inside = mix(srgbToLinear(vec3(0.17, 0.03, 0.05)), srgbToLinear(vec3(0.55, 0.15, 0.18)), smoothstep(0.55, 1.0, gapInfo.y) * smoothstep(4.0, 10.0, gapInfo.z));
    inside = mix(srgbToLinear(vec3(0.08, 0.035, 0.045)), inside, smoothstep(0.9, 0.9 + 1.2 * e, edge));
    return mix(col, inside, smoothstep(0.0, 0.8, gapInfo.z));
}

float lines(vec2 q, float f, float dens) {
    float row = floor(q.y / 8.0);
    float r = hash12(vec2(row, 5.0));
    float r2 = hash12(vec2(row, 13.0));
    float on = step(1.0 - dens, r);
    float ph = fract(q.x / (420.0 + 800.0 * r2) + r * 7.0 + f * (0.30 + 0.30 * r2));
    float body = smoothstep(0.0, 0.3, ph) * (1.0 - smoothstep(0.36, 0.40, ph));
    float th = 1.0 - smoothstep(0.08 + 0.28 * r2, 0.12 + 0.32 * r2, abs(fract(q.y / 8.0) - 0.5));
    return on * body * th;
}

// Mahoraga's swing: -1 wound back .. +1 swung through, with overshoot. Each part reads it late.
float maSw(float x) {
    float wound = ramp(x, -8.0, -3.5) + 0.18 * bump(x, -2.0, 3.5);      // already wound at f0, coils deeper, then whips
    float whip = snap(x, 1.5, 3.5);
    return mix(-wound, 1.0, whip);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float close = step(9.0, f);
    float g = f - 9.0 * close;

    // sweep progress: the blade tip runs round the ellipse from angle 0 to 3.55
    float sweep = clamp((f - 2.0) / 5.0, 0.0, 1.0);
    sweep = sweep * sweep * (3.0 - 2.0 * sweep);
    float head = 3.26 * sweep;                     // ends at the blade tip, never curls past it
    float tail = close * 3.6 * clamp((g - 1.0) / 6.5, 0.0, 1.0);
    float swing = exp(-abs(f - 4.5) / 1.6);

    // camera: wide on the swing (drifts with the blade, shakes on the strike), close and handheld after the cut
    vec2 c; float vh;
    if (close < 0.5) {
        vh = mix(1030.0, 950.0, ramp(f, 0.0, 8.0));
        c = vec2(960.0 - 45.0 * ramp(f, 2.0, 7.0), 540.0 + 14.0 * ramp(f, 3.0, 6.0));
        c += (2.0 + 12.0 * swing) * vec2(sin(f * 2.7), cos(f * 3.3));
    } else {
        vh = mix(560.0, 500.0, ramp(g, 0.0, 9.0)) * (1.0 + 0.10 * exp(-g / 1.5));
        c = vec2(mix(500.0, 535.0, g / 9.0), mix(770.0, 785.0, g / 9.0));
        c += 4.0 * vec2(sin(f * 0.9), cos(f * 1.3)) + 8.0 * exp(-g / 2.0) * vec2(sin(f * 2.7), cos(f * 3.3));
    }
    c = clamp(c, vec2(vh * 8.0 / 9.0 + 1.0, vh * 0.5 + 1.0), HALF - vec2(vh * 8.0 / 9.0 + 1.0, vh * 0.5 + 1.0));
    float e;
    vec2 q = 0.5 * camera(fragCoord, c * 2.0, vh * 2.0, close * (0.03 * (1.0 - g / 12.0) + 0.006 * sin(f * 0.8)), e);
    float e1 = 0.5 * e;

    // ruins
    // the background trace kept a white slab of the arm at 680-1000 x 310-375: fill it from the sky just above
    float slab = boxMask(q, vec2(702.0, 300.0), vec2(1016.0, 386.0), 28.0);
    vec3 lin = paintLayer(L_BG, clamp(q, vec2(0.5), HALF - 0.5), e).rgb;
    if (slab > 0.0) lin = mix(lin, paintLayer(L_BG, clamp(vec2(q.x, 2.0 * 282.0 - q.y), vec2(0.5), HALF - 0.5), e).rgb, slab);
    lin = mix(lin, srgbToLinear(vec3(0.02, 0.0, 0.01)), 0.6 * lines(q, f, 0.10 + 0.25 * swing + 0.2 * close) * (1.0 - smoothstep(600.0, 900.0, q.y)));

    // ---------------- Mahoraga ----------------
    float ovS = jiggle(f, 4.2, 1.6, 3.5), ovE = jiggle(f, 5.2, 1.8, 3.5), ovW = jiggle(f, 6.2, 2.0, 3.5);
    float sH = maSw(f), sC = maSw(f - 1.0), sS = maSw(f - 1.5), sE = maSw(f - 2.5), sW = maSw(f - 3.5);
    float sHd = maSw(f - 3.0), sWh = maSw(f - 4.5);
    float sink = 13.0 * bump(f, 2.0, 7.0) + 2.5 * sin(f * 0.55);                  // knees give into the strike
    vec2 hip = vec2(-9.0 * sH - 3.0, sink);                                       // hips shift toward Sukuna
    // legs, pants, sash: hips move, feet stay planted
    float wLeg = 1.0 - smoothstep(690.0, 945.0, q.y);
    float twist = 0.10 * max(-sH, 0.0) - 0.07 * max(sH, 0.0) - 0.05 * jiggle(f, 4.5, 1.4, 3.0);
    vec2 pL = q - hip * wLeg;
    pL = turn(pL, M_WAIST, 0.6 * twist, wLeg);                                                    // hips twist over planted feet
    float hem = smoothstep(720.0, 860.0, q.y) * (1.0 - smoothstep(880.0, 950.0, q.y));
    pL.x += hem * (14.0 * sin(q.y * 0.03 - f * 0.9) * bump(f, 2.5, 9.0) - 16.0 * (maSw(f - 4.0) - maSw(f - 1.0)) + 2.0 * sin(f * 0.7 + q.x * 0.01));
    float wSash = boxMask(q, vec2(1415.0, 615.0), vec2(1540.0, 800.0), 40.0);
    pL = sway(pL, vec2(1475.0, 612.0), 175.0, -0.20 * maSw(f - 5.0) + 0.10 * jiggle(f, 6.0, 2.0, 3.0) + 0.03 * sin(f * 0.6), wSash);
    // upper body rides the hips, the chest turns about the waist, breathes
    vec2 pU = q - hip;
    float twC = 0.12 * max(-sC, 0.0) - 0.06 * max(sC, 0.0) - 0.07 * jiggle(f, 3.5, 1.5, 3.0);
    vec2 pT = turn(pU, M_WAIST, twC + 0.008 * sin(f * 0.45), 1.0);
    pT = stretch(pT, M_WAIST, vec2(1.0 - 0.05 * max(-sC, 0.0) + 0.03 * max(sC, 0.0), 1.0), 1.0 - smoothstep(560.0, 620.0, pT.y));   // chest turns: narrows wound, broadens through
    pT = stretch(pT, M_WAIST, vec2(1.0, 1.0 + 0.012 * sin(f * 0.5 + 1.0)), 1.0 - smoothstep(560.0, 620.0, pT.y));
    // head: late, turns toward Sukuna, jaw bares wider on the strike
    vec2 pH0 = turn(pT, M_NECK, 0.10 * max(-sHd, 0.0) - 0.07 * max(sHd, 0.0) - 0.05 * jiggle(f, 5.5, 1.6, 3.0), 1.0);
    vec2 pH = slide(pH0, vec2(1490.0, 385.0), vec2(95.0, 75.0), vec2(9.0 * max(-sHd, 0.0) - 10.0 * max(sHd, 0.0), 4.0 * max(sHd, 0.0)));
    pH = jaw(pH, M_MOUTH, vec2(32.0, 12.0), 1.0 + 0.38 * bump(f, 2.0, 8.0) + 0.05 * sin(f * 0.9));
    // wheel: rides the head, lags and wobbles
    vec2 pW = turn(pH0, M_WROOT, 0.08 * max(-sWh, 0.0) - 0.03 * max(sWh, 0.0) + 0.08 * jiggle(f, 6.0, 2.2, 2.8), 1.0);
    // blade arm: shoulder raised and foreshortened while wound, unrolls, elbow and blade trailing
    float aS = 0.30 * max(-sS, 0.0) - 0.05 * ovS;
    vec2 pA = turn(pT, M_SH_R, aS, 1.0);
    pA = stretch(pA, M_SH_R, vec2(1.0 - 0.26 * max(-sS, 0.0), 1.0), 1.0);
    pA = bend(pA, M_EL_R, vec2(-1.0, 0.05), 0.40 * max(-sE, 0.0) - 0.05 * ovE, 60.0);
    pA = bend(pA, M_WR_R, vec2(-1.0, 0.1), 0.24 * max(-sW, 0.0) - 0.06 * ovW, 40.0);
    // claw arm: flung back against the swing, claws flex
    vec2 pC = turn(pT, M_SH_L, 0.08 * max(-sS, 0.0) - 0.10 * ovS + 0.02 * sin(f * 0.6), 1.0);
    pC = bend(pC, M_EL_L, vec2(0.4, 0.9), -0.12 * max(-sE, 0.0) + 0.12 * ovE, 50.0);
    pC = bend(pC, M_WR_L, vec2(0.15, 1.0), 0.22 * bump(f, 2.5, 7.0) - 0.05 + 0.03 * sin(f * 1.1), 30.0);

    vec4 mW = paintLayer(L_M_WHEEL, pW, e);
    vec4 mT = paintLayer(L_M_TORSO, pT, e);
    vec4 mL = paintLayer(L_M_LOW, pL, e);
    vec4 mC = paintLayer(L_M_ARML, pC, e);
    vec4 mH = paintLayer(L_M_HEAD, pH, e);
    vec4 mA = paintLayer(L_M_ARMR, pA, e);

    // ---------------- Sukuna ----------------
    float drop = spring(f, 3.3, 2.0, 4.0);                                         // overshoots below, bounces
    float up = 30.0 * (1.0 - drop) + 9.0 * bump(f, 1.6, 2.0);                      // anticipation rise f2-3.5
    float squash = bump(f, 3.9, 3.2) + 0.35 * bump(f, 7.0, 2.5);
    float wv = 1.0 - smoothstep(800.0, 985.0, q.y);                               // feet planted
    vec2 pB = q + vec2(0.0, up * wv);
    pB = turn(pB, S_HIP, -0.05 * (1.0 - drop) + 0.02 * jiggle(f, 5.0, 1.8, 4.0), wv);
    float laugh = close * (bump(g, 0.8, 3.2) + 0.8 * bump(g, 4.3, 3.2));
    pB = stretch(pB, S_HIP, vec2(1.0, 1.0 + 0.012 * laugh + 0.006 * sin(f * 0.7)), wv);
    pB = stretch(pB, vec2(400.0, 985.0), vec2(1.0 + 0.04 * squash, 1.0 - 0.11 * squash), 1.0);      // knees and robe compress
    float wHem = smoothstep(820.0, 930.0, q.y) * (1.0 - smoothstep(940.0, 985.0, q.y));
    pB.y += wHem * (16.0 * bump(f, 3.4, 3.0) + 6.0 * jiggle(f, 6.0, 2.4, 3.5) + 1.5 * sin(f * 1.3 + q.x * 0.02));
    pB.x += wHem * 3.0 * sin(q.x * 0.02 - f * 1.1) * (1.0 - smoothstep(250.0, 400.0, q.x));
    // head: ducks chin-down late, then lifts to watch the arc; laughs
    float tuck = bump(f, 3.4, 4.5);
    float aHd = 0.22 * tuck - 0.11 * ramp(f, 7.5, 13.0) + 0.03 * laugh + 0.015 * sin(f * 0.8);
    vec2 pK0 = turn(pB + vec2(3.0, -12.0) * tuck, S_NECK, aHd, 1.0);               // head sinks into hunched shoulders
    // eyes track the blade passing overhead (left to right), the grin widens as it misses, he laughs open-mouthed
    vec2 look = vec2(-1.6 + 3.6 * ramp(f, 8.0, 15.0), -2.4 * ramp(f, 5.0, 8.0));
    vec2 pK = slide(pK0, S_EYE, vec2(13.0, 7.0), look);
    pK = jaw(pK, S_MOUTH, vec2(22.0, 9.0), 1.0 - 0.15 * tuck);
    float grin = ramp(f, 9.0, 12.0);
    pK = stretch(pK, vec2(500.0, 708.0), vec2(1.0 + 0.14 * grin, 1.0 + 0.04 * grin), ellipseMask(pK, vec2(500.0, 708.0), vec2(30.0, 14.0), 8.0));
    vec3 gapI;
    pK = mouthOpen(pK, vec2(503.0, 712.0), -0.10, 15.0, 22.0, 6.5 * laugh, gapI);
    float wHair = ellipseMask(pK0, vec2(448.0, 630.0), vec2(88.0, 46.0), 30.0);
    float aHair = -0.09 * bump(f, 3.5, 4.5) + 0.09 * jiggle(f, 6.0, 2.6, 3.2) + 0.02 * sin(f * 1.7);
    pK = sway(pK, vec2(455.0, 668.0), 85.0, aHair, wHair);
    pK += wHair * (0.8 + 1.4 * swing) * vec2(sin(pK0.y * 0.16 + f * 1.9), cos(pK0.x * 0.13 + f * 2.3));
    // balance arm: low before the drop, flung up with it, elbow and wrist late
    float aArm = 0.17 * spring(f, 3.6, 1.4, 4.0) - 0.09 + 0.015 * sin(f * 0.9);
    vec2 pQ = turn(pB, S_SH_B, aArm, 1.0);
    pQ = bend(pQ, S_EL_B, vec2(-1.0, 0.3), -0.05 + 0.14 * jiggle(f, 5.0, 2.0, 3.0), 40.0);
    pQ = bend(pQ, S_WR_B, vec2(-0.5, 0.8), 0.10 + 0.28 * jiggle(f, 5.8, 2.2, 3.0) - 0.12 * (1.0 - drop), 25.0);
    // planted hand: in the air with the body, slaps flat at contact, splays, then stays
    float lift = max(up - 2.0, 0.0);
    vec2 pP = q + vec2(-0.25 * lift, 0.9 * lift);
    float slap = bump(f, 4.4, 4.0);
    pP = stretch(pP, S_PALM, vec2(1.0 + 0.10 * slap - 0.04 * min(lift / 20.0, 1.0), 1.0 - 0.06 * slap), 1.0);
    vec4 sP = paintLayer(L_S_HAND, pP, e);
    vec4 sB = paintLayer(L_S_BODY, pB, e);
    vec4 sQ = paintLayer(L_S_ARMB, pQ, e);
    vec4 sK = paintLayer(L_S_HEAD, pK, e);
    sK.rgb = paintMouth(sK.rgb, gapI, e1);

    // contact shadow under the planted hand, dust where he lands
    float ground = 1.0 - smoothstep(0.0, 18.0, lift);
    float sh = ellipseMask(q, vec2(455.0, 1048.0), vec2(78.0, 11.0), 10.0) * ground;
    lin = mix(lin, lin * 0.35, 0.8 * sh);
    float dust = fbm(vec2(q.x * 0.012 - f * 0.25, q.y * 0.03 + f * 0.1), 4) * 0.5 + 0.5;
    float dmask = exp(-pow((q.y - 990.0) / 50.0, 2.0)) * exp(-pow((q.x - 430.0) / 360.0, 2.0)) * smoothstep(4.4, 5.2, f) * exp(-max(f - 5.0, 0.0) / 7.0);

    // the arc, revealed by angle
    vec2 da = q - AC;
    float ang = mod(atan(da.y, da.x + 1e-4) + 6.2832, 6.2832);
    if (ang > 5.0) ang -= 6.2832;
    vec4 ar = paintLayer(L_ARC, q, e);
    float dar = layerDist(L_ARC, q);
    float shown = (1.0 - smoothstep(head - 0.10, head, ang)) * smoothstep(tail - 0.5, tail, ang);
    float thin = close * clamp(g / 8.0, 0.0, 1.0);
    ar.a *= shown * (1.0 - smoothstep(-6.0 * (1.0 - thin) - 1.0, 0.0, dar) * thin);
    float tip = exp(-abs(ang - head) * 5.0) * step(0.01, sweep) * (1.0 - step(0.999, sweep));

    // composite back to front
    lin = over(lin, mW);
    lin = over(lin, mT);
    lin = over(lin, mL);
    lin = over(lin, mC);
    lin = over(lin, mH);
    lin = over(lin, mA);
    lin = over(lin, sP);
    lin = over(lin, sB);
    lin = over(lin, sQ);
    lin = over(lin, sK);
    lin = mix(lin, srgbToLinear(vec3(0.62, 0.55, 0.56)), 0.55 * dmask * smoothstep(0.35, 0.75, dust));
    lin += vec3(1.0, 0.92, 0.9) * (0.55 + 0.6 * swing) * shown * exp(-max(dar, 0.0) / (7.0 + 14.0 * swing)) * (1.0 - 0.8 * thin) * (1.0 - smoothstep(12.0, 27.0, dar));
    lin = over(lin, vec4(vec3(1.25), ar.a));
    lin += vec3(1.4) * tip * exp(-max(dar, 0.0) / 9.0) * (1.0 - smoothstep(12.0, 27.0, dar));

    // streaks, flashes on the cut and the strike
    lin += vec3(0.95) * 0.7 * lines(q + vec2(0.0, 233.0), f * 1.8, 0.03 + 0.05 * close + 0.05 * swing);
    return lin;
}
