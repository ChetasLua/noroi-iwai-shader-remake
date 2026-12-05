// b5 p2 (18 f)  the watch insert (b5b). The wrist is still arriving when we cut in: the forearm swings up about the
// elbow (off frame right) and settles, the sleeve a beat behind it, the wrist rolls the dial square to us, the
// fingers close and ease. The chest behind is its own layer: it sinks as he stops and breathes. A red second hand
// is drawn and ticks every 6 frames (f0, 6, 12), each tick with an overshoot, a jolt of the wrist and of the frame.

#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.26

const float RS = 2.0;
const vec2 ART = vec2(1920.0, 1080.0);
vec4 paintRef(int L, vec2 p, float e) { return paintLayer(L, p * RS, e * RS); }

const vec2 HUB = vec2(1040.0, 657.0);
const float DIAL_R = 123.0;
const vec2 ELBOW = vec2(2300.0, 880.0);

float segDist(vec2 p, vec2 a, vec2 b) {
    vec2 ab = b - a;
    float h = clamp(dot(p - a, ab) / max(dot(ab, ab), 1e-6), 0.0, 1.0);
    return length(p - a - ab * h);
}
// The insert was painted in another palette (tan suit, pale shirt, steel bracelet). It is brought to p1's Nanami
// here: each flat colour family is recognised by its hue and scaled to the colour the street shot uses, ink and
// anti-aliased edges scale with it. Suit -> the grey-beige jacket, shirt -> the dark blue, skin -> p1's skin.
vec3 toP1(vec3 c) {
    float rb = c.r / max(c.b, 1e-3);
    float suit = smoothstep(1.45, 1.75, rb) * (1.0 - smoothstep(2.45, 2.85, rb));
    float skin = smoothstep(2.45, 2.85, rb);
    float shirt = 1.0 - smoothstep(0.45, 0.70, rb);
    vec3 g = vec3(1.0);
    g = mix(g, srgbToLinear(vec3(0.765, 0.686, 0.639)) / srgbToLinear(vec3(0.698, 0.604, 0.51)), suit);
    g = mix(g, srgbToLinear(vec3(0.89, 0.741, 0.62)) / srgbToLinear(vec3(0.898, 0.671, 0.529)), skin);
    g = mix(g, srgbToLinear(vec3(0.145, 0.345, 0.545)) / srgbToLinear(vec3(0.482, 0.588, 0.808)), shirt);
    return c * g;
}
// a watch hand: tapered, pointed, from the hub along dir
float handD(vec2 r, vec2 dir, float len, float w) {
    float h = clamp(dot(r, dir) / len, -0.12, 1.0);
    return length(r - dir * len * h) - w * (1.0 - 0.8 * smoothstep(0.72, 1.0, h));
}
// 1 while the arm is still on its way up, through 0 (a little past), settling at 0
float arrive(float f) { return 1.0 - spring(f, -0.5, 1.5, 6.0); }

vec3 shot(vec2 fragCoord, float t, float f) {
    f += 0.4; t += 0.4 / 24.0;        // the cut falls between two 30 fps samples: this part starts 0.4 f in (22 frames kept)
    float n = floor(f / 6.0);
    float ft = f - 6.0 * n;                                   // frames since the last tick
    float tick = exp(-ft / 1.1);

    float x = f / 18.0;
    float vh = mix(1000.0, 860.0, x) * (1.0 - 0.012 * tick);
    vec2 c = mix(vec2(975.0, 560.0), vec2(1015.0, 628.0), x) + vec2(0.0, 2.5 * tick) + vec2(1.6 * sin(t * 4.3), 1.2 * cos(t * 3.7));
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 1.0, ART - half_ - 1.0);
    float e;
    vec2 q = camera(fragCoord, c * RS, vh * RS, 0.0, e) / RS;
    e /= RS;

    // night plate, a little farther away, its windows flickering
    vec2 qb = clamp(vec2(960.0, 540.0) + (q - vec2(960.0, 540.0)) * 0.985 + vec2(6.0 * x, 0.0), vec2(0.5), ART - 0.5);
    vec3 lin = paintRef(L_BG, qb, e).rgb;
    lin *= 1.0 + smoothstep(0.05, 0.3, lin.r - lin.b) * (0.10 * sin(t * 8.0) + 0.04 * sin(t * 29.0));

    // the chest: sinks as he comes to a stop and comes back, breathes, leans a hair away from the rising arm
    float settle = jiggle(f, 0.0, 1.0, 3.6);
    float br = sin(6.2832 * (f + 18.0) / 58.0 + 0.6);
    vec2 pt = q + vec2(-2.5 * settle + 2.0 * arrive(f - 1.0), -5.0 * settle);
    pt = stretch(pt, vec2(1100.0, 1300.0), vec2(1.0 + 0.006 * br, 1.0 + 0.009 * br), 1.0);
    pt = turn(pt, vec2(1100.0, 1500.0), 0.004 * settle, 1.0);
    vec4 torso = paintRef(L_TORSO, pt, e);
    torso.rgb = toP1(torso.rgb);
    lin = over(lin, torso);

    // the arm
    float wS = smoothstep(1250.0, 1750.0, q.x);
    float aArm = -0.024 * mix(arrive(f), arrive(f - 2.2), wS);            // the sleeve follows the wrist late
    vec2 p = turn(q, ELBOW, aArm, 1.0);
    p.y -= 1.5 * tick * (1.0 - wS);                                       // each tick knocks the wrist
    float roll = 1.0 - 0.075 * arrive(f - 1.0);                           // the wrist rolls the dial toward us
    p = stretch(p, vec2(1040.0, 655.0), vec2(1.0, roll), 1.0 - smoothstep(1180.0, 1420.0, p.x));
    float grip = bump(f, 3.0, 11.0);
    p = bend(p, vec2(335.0, 700.0), vec2(-1.0, 0.25), 0.040 * grip - 0.012 * arrive(f), 120.0);   // the fingers close, ease
    p = bend(p, vec2(330.0, 880.0), vec2(-0.3, 1.0), -0.030 * bump(f, 5.0, 12.0), 70.0);          // thumb side tucks under
    vec4 arm = paintRef(L_ARM, p, e);
    // the art has both hands on the 6: that strip of dial is cloned from beside it, and the hands drawn again below
    vec2 r0 = p - HUB;
    float strip = (1.0 - smoothstep(12.0, 14.0, abs(r0.x))) * smoothstep(9.0, 11.0, r0.y) * (1.0 - smoothstep(104.0, 108.0, r0.y));
    if (strip > 0.0) arm.rgb = mix(arm.rgb, paintRef(L_ARM, p + vec2(30.0, 0.0), e).rgb, strip);
    arm.rgb = toP1(arm.rgb);
    // steel bracelet -> the black leather strap he wears in the street shot (case, lugs' ink and crown stay steel)
    float grey = 1.0 - smoothstep(0.10, 0.22, abs(arm.r / max(arm.b, 1e-3) - 1.0));
    float band = grey * smoothstep(150.0, 158.0, length(r0)) * smoothstep(118.0, 132.0, abs(r0.y)) * (1.0 - smoothstep(150.0, 170.0, abs(r0.x)));
    float lumA = luminance(arm.rgb);
    vec3 leather = srgbToLinear(vec3(0.16, 0.17, 0.18)) * (0.55 + 1.5 * lumA) + srgbToLinear(vec3(0.30, 0.31, 0.33)) * smoothstep(0.55, 0.8, lumA);
    arm.rgb = mix(arm.rgb, leather, band);

    // contact shadow of the arm on the chest, a little below it, riding the arm
    vec2 ps = turn(q + vec2(10.0, -16.0), ELBOW, aArm, 1.0);
    float sh = paintRef(L_ARM, ps, e).a * (1.0 - arm.a);
    lin *= 1.0 - 0.22 * sh;

    // ---- second hand, in the arm's own space ----
    vec2 r = p - HUB;
    float rl = length(r);
    float inDial = 1.0 - smoothstep(DIAL_R - 1.5, DIAL_R + 1.5, rl);
    float ang = radians(48.0 + 6.0 * n) + radians(2.4) * exp(-ft / 0.9) * cos(ft * 2.6);
    vec2 dir = vec2(sin(ang), -cos(ang));
    vec2 tip = HUB + dir * 104.0;
    vec2 tail = HUB - dir * 26.0;
    float aa = max(e, 0.6);
    float dHand = min(segDist(p, tail, tip) - 1.5, segDist(p, tail, HUB - dir * 12.0) - 3.2);
    float dSh = min(segDist(p - vec2(3.0, 4.0), tail, tip) - 1.5, segDist(p - vec2(3.0, 4.0), tail, HUB - dir * 12.0) - 3.2);
    vec3 red = srgbToLinear(vec3(0.74, 0.13, 0.10));
    vec3 col = arm.rgb;
    // hour and minute hands: 7:22, late for a man who hates overtime
    float aH = radians(30.0 * (7.0 + 22.0 / 60.0));
    float aM = radians(6.0 * 22.0);
    float dHM = min(handD(r, vec2(sin(aH), -cos(aH)), 72.0, 5.6), handD(r, vec2(sin(aM), -cos(aM)), 106.0, 4.2));
    float dHMs = min(handD(r - vec2(2.5, 3.5), vec2(sin(aH), -cos(aH)), 72.0, 5.6), handD(r - vec2(2.5, 3.5), vec2(sin(aM), -cos(aM)), 106.0, 4.2));
    col *= 1.0 - 0.22 * (1.0 - smoothstep(-1.0, 3.0, dHMs));
    col = mix(col, srgbToLinear(vec3(0.20, 0.19, 0.20)), 1.0 - smoothstep(-0.6 - e, 0.6 + e, dHM));
    col = mix(col, srgbToLinear(vec3(0.09, 0.094, 0.106)), (1.0 - smoothstep(0.0, 1.0 + e, abs(dHM) - 0.7)));
    col *= 1.0 - 0.28 * inDial * (1.0 - smoothstep(-1.0, 4.0, dSh));
    col = mix(col, red, inDial * (1.0 - smoothstep(-aa, aa, dHand)));
    col = mix(col, red, 1.0 - smoothstep(-aa, aa, rl - 6.5));
    col = mix(col, srgbToLinear(vec3(0.10, 0.09, 0.10)), 1.0 - smoothstep(-aa, aa, rl - 2.4));
    // highlight crossing the glass as the wrist rolls, and a blink of light on each tick
    float sweep = dot(r, normalize(vec2(1.0, -0.55))) - mix(-170.0, 170.0, ramp(f, 0.0, 15.0));
    col += vec3(1.0, 0.98, 0.94) * inDial * (0.16 * exp(-sweep * sweep / 700.0) + 0.05 * tick);
    vec2 gl = p - vec2(962.0, 560.0);
    col += vec3(1.0, 0.97, 0.9) * 0.5 * tick * exp(-dot(gl, gl) / 60.0) * (1.0 + 3.0 * exp(-abs(gl.x) / 1.0) * exp(-abs(gl.y) / 16.0) + 3.0 * exp(-abs(gl.y) / 1.0) * exp(-abs(gl.x) / 16.0)) * 0.4;
    lin = over(lin, vec4(col, arm.a));
    return lin;
}
