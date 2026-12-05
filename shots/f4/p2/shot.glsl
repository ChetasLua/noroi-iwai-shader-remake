// f4 p2  tight on Sukuna lunging right, RIGGED (see ../RIG.md). f0 he arrives from the left already moving: hips
// lead, the head whips back then drives in, the claw trails then reaches with the fingers splayed. f9 snap in on
// the grin and the claw: eyes go to Mahoraga (off frame right), he laughs twice (jaw, squint, chest), the claw
// tightens finger by finger. Hair, scarf and sleeves blow back late. Mahoraga's layers are not painted here.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.3

const vec2 HIP = vec2(150.0, 1000.0);
const vec2 NECK = vec2(470.0, 590.0);
const vec2 FACE = vec2(555.0, 470.0);
const vec2 EYE = vec2(595.0, 462.0);
const vec2 MOUTH = vec2(565.0, 528.0);
const vec2 WRIST = vec2(625.0, 690.0);
const vec2 K_I = vec2(740.0, 585.0);
const vec2 K_M = vec2(770.0, 622.0);
const vec2 K_R = vec2(785.0, 650.0);
const vec2 K_T = vec2(705.0, 722.0);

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

const vec2 BITE = vec2(578.0, 524.0);
const float BITE_TILT = 0.58;

float headAng(float f) { return -0.07 * bump(f, 0.0, 5.0) + 0.025 * snap(f, 3.5, 4.0) + 0.01 * sin(f * 0.8); }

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

vec3 skyAt(vec2 q, float e, float f) {
    vec3 c = vec3(0.0);
    for (int i = 0; i < 6; i++) {
        vec2 p = q + vec2(f * 95.0 + float(i) * 34.0, 0.0);
        p.x = REF_SIZE.x - abs(mod(p.x, 2.0 * REF_SIZE.x) - REF_SIZE.x);      // mirror-wrap the scrolling sky
        p = clamp(p, vec2(0.5), REF_SIZE - 0.5);
        c += paintLayer(L_BG, p, e).rgb;
    }
    return c / 6.0;
}

// body pose (inverse): arrival offset, pitch about the hips, laugh heave, cloth in the wind
vec2 bodyPose(vec2 q, float f0, float f, float off, float laugh) {      // f0: now (travel), f: late (pose)
    vec2 p = q - vec2(off, 2.5 * sin(f0 * 1.1));
    float aB = -0.04 * exp(-f / 1.5) + 0.035 * snap(f, 1.5, 4.0) - 0.012 * laugh + 0.006 * sin(f * 0.9);
    p = turn(p, HIP, aB, 1.0);
    p = stretch(p, vec2(300.0, 900.0), vec2(1.0, 1.0 + 0.014 * laugh), 1.0 - smoothstep(500.0, 650.0, p.x));
    return p;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    f += 0.4; t += 0.4 / 24.0;     // this cut starts half an output frame late: 90 frames = 23 + 22 + 23 + 22 (last frame dropped)
    float close = step(9.0, f);
    float g = f - 9.0 * close;
    float hit = exp(-g / 1.6);

    // he arrives: far left -> past his mark -> settles, then keeps driving right
    float arrive = -250.0 * exp(-f / 1.5) + 26.0 * exp(-f / 4.0) * sin(f * 1.1);
    float drive = -60.0 + 60.0 * clamp(f / 17.0, 0.0, 1.0);
    float off = min(arrive + drive, 0.0);
    float laugh = bump(f, 10.0, 3.5) + 0.85 * bump(f, 13.6, 3.6);
    float wind = 0.55 + 0.45 * exp(-f / 3.0) + 0.3 * close * exp(-g / 3.0);

    vec2 c; float vh;
    if (close < 0.5) { c = vec2(mix(500.0, 560.0, f / 9.0), 440.0); vh = mix(540.0, 500.0, f / 9.0); }
    else             { c = vec2(mix(600.0, 690.0, ramp(g, 0.0, 9.0)), mix(455.0, 470.0, g / 9.0)); vh = mix(360.0, 318.0, ramp(g, 0.0, 9.0)); }
    vh *= 1.0 + 0.09 * hit;
    c += (3.0 + 11.0 * hit) * vec2(sin(f * 2.9 + 0.3), cos(f * 3.7)) + 3.0 * vec2(sin(f * 0.7), cos(f * 0.9));
    c.x = max(c.x, vh * 8.0 / 9.0 + 1.0);
    c.y = clamp(c.y, vh * 0.5 + 1.0, REF_SIZE.y - vh * 0.5 - 1.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, -0.02 + 0.015 * sin(f * 1.3), e);

    vec3 lin = skyAt(q, e, f);
    lin = mix(lin, srgbToLinear(vec3(0.03, 0.0, 0.01)), 0.8 * lines(q, f, 0.42));
    lin += srgbToLinear(vec3(1.0, 0.22, 0.18)) * 0.55 * lines(q + vec2(0.0, 517.0), f * 1.4, 0.2);

    // ---- body: robe, scarf, sleeves ----
    vec2 pB = bodyPose(q, f, f, off, laugh);
    vec2 pB0 = pB;
    float wSl = (1.0 - smoothstep(160.0, 430.0, pB0.x)) * (1.0 - smoothstep(560.0, 720.0, pB0.y));
    pB += wSl * wind * vec2(5.0 * sin(f * 1.2 + pB0.y * 0.02), 6.0 * sin(f * 1.5 + pB0.x * 0.012));
    float drag = 34.0 * exp(-max(f - 0.5, 0.0) / 1.6) - 14.0 * jiggle(f, 2.5, 2.2, 3.5) - 8.0 * jiggle(f, 9.0, 2.6, 4.0);
    float tipW = wSl * (1.0 - smoothstep(60.0, 420.0, pB0.x));                         // sleeve ends drag most
    pB += tipW * vec2(drag, -0.35 * drag);
    float wSc = ellipseMask(pB0, vec2(380.0, 500.0), vec2(105.0, 150.0), 40.0) * smoothstep(400.0, 600.0, pB0.y);
    pB.x += wSc * wind * 4.5 * sin(pB0.y * 0.035 - f * 1.5);
    pB = sway(pB, vec2(420.0, 420.0), 220.0, -0.05 * drag / 34.0, wSc);              // scarf end trails
    vec4 sB = paintLayer(L_S_BODY, pB, e);
    float dB = layerDist(L_S_BODY, pB);

    // ---- head: rides the body, whiplash, eyes lead, laughs ----
    float aH = headAng(f) + 0.018 * laugh;
    vec2 pK0 = turn(bodyPose(q, f, f - 1.0, off, laugh), NECK, aH, 1.0);
    vec2 pK = slide(pK0, FACE, vec2(110.0, 120.0), vec2(4.0, 1.0) * ramp(f, 9.5, 12.5));          // head turns into him
    pK = slide(pK, EYE, vec2(19.0, 14.0), vec2(2.5, 1.0) * ramp(f, 7.5, 9.5));                   // eyes lead
    pK = blink(pK, EYE + vec2(0.0, 2.0), vec2(21.0, 15.0), 1.0 - 0.22 * laugh);                   // squint with the laugh
    float scowl = snap(f, 1.2, 3.0) * (1.0 - 0.7 * ramp(f, 8.0, 10.5)) + 0.35 * laugh;
    pK = slide(pK, vec2(592.0, 438.0), vec2(36.0, 17.0), vec2(-1.5, 5.5) * scowl);               // brow drops
    pK = blink(pK, EYE + vec2(0.0, 2.0), vec2(21.0, 15.0), 1.0 - 0.18 * scowl);
    float roar = 13.0 * snap(f, 1.8, 3.0) * (1.0 - 0.75 * ramp(f, 6.5, 9.0)) + 11.0 * laugh;
    vec3 gapI;
    pK = mouthOpen(pK, BITE, BITE_TILT, 30.0, 55.0, roar, gapI);
    pK = stretch(pK, BITE, vec2(1.0 + 0.10 * clamp(roar / 13.0, 0.0, 1.0), 1.0), ellipseMask(pK, BITE, vec2(42.0, 30.0), 14.0));
    float wHair = ellipseMask(pK0, vec2(470.0, 320.0), vec2(210.0, 115.0), 60.0) * (1.0 - smoothstep(385.0, 425.0, pK0.y));
    float aHair = -0.05 * wind - 0.04 * jiggle(f, 4.0, 2.4, 3.0) + 1.4 * (headAng(f - 2.5) - headAng(f)) + 0.025 * sin(pK0.x * 0.045 + f * 1.6) + 0.03 * close * bump(g, 0.0, 5.0);
    pK = sway(pK, vec2(520.0, 420.0), 230.0, aHair, wHair);
    vec4 sK = paintLayer(L_S_HEAD, pK, e);
    sK.rgb = paintMouth(sK.rgb, gapI, e);

    // ---- claw hand: trails on arrival, reaches, splays, then tightens finger by finger ----
    vec2 pP = bodyPose(q, f, f - 1.5, off, laugh);
    float reach = -26.0 * exp(-f / 2.0) + 22.0 * snap(f, 2.5, 4.0) + 6.0 * close * ramp(g, 0.0, 8.0);
    pP -= reach * vec2(0.99, -0.12);
    pP += vec2(0.0, 2.5 * sin(f * 1.1)) - vec2(1.5, 4.0) * sin(f * 1.7 + 1.3);
    pP = turn(pP, WRIST, -0.22 * exp(-f / 2.2) + 0.05 * snap(f, 3.0, 4.0) + 0.012 * sin(f * 2.1), 1.0);
    float splay = bump(f, 2.0, 6.0);
    float tr = 0.012 * sin(f * 4.3);
    float aI = -0.24 * splay + 0.34 * snap(f, 9.0, 3.5) + tr;
    float aM = -0.20 * splay + 0.32 * snap(f, 9.8, 3.5) - tr;
    float aR = -0.14 * splay + 0.26 * snap(f, 10.6, 3.5);
    float aT = 0.20 * splay - 0.22 * snap(f, 11.4, 3.5);
    vec2 pF = pP;
    pF = mix(pF, bend(pP, K_I, vec2(0.96, -0.27), aI, 22.0), ellipseMask(pP, vec2(808.0, 562.0), vec2(105.0, 42.0), 18.0));
    pF = mix(pF, bend(pP, K_M, vec2(1.0, 0.0), aM, 22.0), ellipseMask(pP, vec2(828.0, 626.0), vec2(90.0, 30.0), 16.0));
    pF = mix(pF, bend(pP, K_R, vec2(0.6, 0.8), aR, 18.0), ellipseMask(pP, vec2(812.0, 672.0), vec2(40.0, 40.0), 14.0));
    pF = mix(pF, bend(pP, K_T, vec2(0.95, 0.3), aT, 22.0), ellipseMask(pP, vec2(775.0, 735.0), vec2(85.0, 35.0), 16.0));
    vec4 sP = paintLayer(L_S_HAND, pF, e);
    float dP = layerDist(L_S_HAND, pF);

    // smear trail behind him while he arrives
    float trail = clamp(-arrive / 120.0, 0.0, 1.0);
    for (int i = 1; i <= 3; i++) {
        vec4 gh = paintLayer(L_S_BODY, pB + vec2(float(i) * 55.0 * trail, 0.0), e);
        lin = mix(lin, mix(gh.rgb, vec3(1.0), 0.5), gh.a * trail * 0.35 / float(i));
    }
    vec3 rim = srgbToLinear(vec3(1.0, 0.3, 0.25));
    lin += rim * 0.35 * exp(-max(dB, 0.0) / 14.0) * (0.4 + hit);
    lin += rim * 0.30 * exp(-max(dP, 0.0) / 12.0) * (0.3 + 0.7 * close);
    lin = over(lin, sB);
    lin = over(lin, sK);
    lin = over(lin, sP);

    // a few streaks cross in front of him; cut flash
    lin += vec3(0.95) * 0.75 * lines(q + vec2(0.0, 233.0), f * 1.8, 0.05);
    return lin;
}
