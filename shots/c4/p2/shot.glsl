// c4 p2  Yuji's eye (c4a.png), 9 frames. Looking away -> the eye whips to the target -> the head follows ->
// the brow slams down into a glare, pupil pinches, hair arrives late. Layers: bg (face), eye (the white), iris.
#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.25

const vec2 LA = vec2(1064.0, 498.0);       // a point on the upper lid's lower edge
const vec2 LN = vec2(0.277, 0.961);        // its normal, pointing into the eye
const vec2 PUP = vec2(1046.0, 512.0);
const vec3 WHITE = vec3(0.941, 0.933, 0.945);

vec3 shot(vec2 fragCoord, float t, float f) {
    f += 0.6;                                                   // this part starts 0.6 frame after its cut at 30 fps
    // ---- acting curves ----
    float sac = clamp((f - 1.5) / 1.3, 0.0, 1.0); sac = 1.0 - (1.0 - sac) * (1.0 - sac) * (1.0 - sac);
    vec2 off = vec2(mix(-58.0 - 2.5 * f, 0.0, sac) + 9.0 * bump(f, 2.7, 2.8), 0.0);
    off.y = mix(5.0, 0.0, sac) - 0.32 * max(off.x, 0.0);
    off += vec2(-5.0, 1.5) * bump(f, 6.4, 1.3);                                       // one twitch in the hold
    float hd = spring(f, 2.5, 2.4, 6.0);                        // the head turns after the eye
    float glB = ramp(f, 2.5, 3.9) * (1.0 + 0.16 * bump(f, 3.5, 2.2)) + 0.16 * ramp(f, 5.0, 8.6);   // the brow leads
    float gl = ramp(f, 3.3, 4.7) * (1.0 + 0.16 * bump(f, 4.3, 2.2));                  // the lid, one frame behind
    float glLate = ramp(f, 3.7, 5.3) * (1.0 + 0.14 * bump(f, 4.9, 2.2));
    float pk = mix(1.14, 0.55, ramp(f, 3.6, 5.2));              // pupil pinches to a point, clear of the lid

    // ---- camera ----
    float vh = mix(1020.0, 880.0, 1.0 - exp(-f * 0.9)) * (1.0 - 0.045 * gl) * (1.0 - 0.02 * ramp(f, 5.0, 8.6));
    vec2 c = vec2(1000.0, 560.0) + vec2(26.0, -8.0) * hd + (0.4 + 2.0 * exp(-f / 2.0)) * vec2(sin(f * 6.1), cos(f * 7.7));
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 20.0, REF_SIZE - half_ - 20.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.014 * hd - 0.008, e);

    // ---- the face: hair lags the head turn, the brow comes down, the lower lid and nose bridge scrunch ----
    vec2 pw = q;
    float hang = 0.050 * jiggle(f, 3.6, 3.2, 3.5) + 0.020 * jiggle(f, 6.9, 3.5, 5.0) - 0.022 * (hd - spring(f, 4.3, 2.4, 6.0)) + 0.006 * sin(q.x * 0.011 + f * 0.9);
    hang *= 0.6 + 0.8 * valueNoise(vec2(q.x * 0.006, 2.0));                           // no two spikes swing alike
    pw = sway(pw, vec2(q.x - 60.0, -120.0), 640.0, hang, 1.0 - smoothstep(300.0, 560.0, q.y + 0.3 * (q.x - 960.0)));
    float sL = dot(pw - LA, LN);
    float wl = smoothstep(-330.0, -30.0, sL) * (1.0 - smoothstep(8.0, 125.0, sL)) * smoothstep(380.0, 640.0, pw.x);
    float D = 9.0 * gl;                                                              // the lid only narrows: the pupil stays in view
    pw -= LN * mix(D, 32.0 * glB, 1.0 - smoothstep(-150.0, -50.0, sL)) * wl;          // the brow comes down hard on it
    pw.y += 20.0 * glLate * ellipseMask(pw, vec2(1150.0, 810.0), vec2(620.0, 140.0), 110.0);   // lower lid and scarred cheek push up
    pw += vec2(-9.0, 5.0) * glLate * ellipseMask(pw, vec2(420.0, 640.0), vec2(300.0, 230.0), 200.0);

    vec3 lin = paintLayer(L_BG, clamp(pw, vec2(1.0), REF_SIZE - 1.0), e).rgb;
    vec4 ew = paintLayer(L_EYE, pw, e);
    lin = over(lin, ew);
    float hole = paintLayer(L_IRIS, pw, e).a;
    lin = mix(lin, srgbToLinear(WHITE), smoothstep(0.0, 0.6, hole));
    float clip = clamp(ew.a + hole, 0.0, 1.0);

    // ---- the iris ----
    vec2 pi = pw - off;                                                              // rides the face warp, so it always covers its own hole
    pi = stretch(pi, PUP + LN * 14.0, vec2(pk, mix(1.0, pk, 0.6)), ellipseMask(pi, PUP + vec2(0.0, 20.0), vec2(66.0, 96.0), 50.0));
    vec4 ir = paintLayer(L_IRIS, pi, e);
    ir.rgb *= 1.0 + 0.16 * gl;                                                        // it lights as it locks on
    float sh = exp(-max(dot(q - LA, LN) - D, 0.0) / 30.0);                            // the lid's shadow
    ir.rgb *= 1.0 - 0.42 * sh;
    lin = mix(lin, lin * vec3(0.70, 0.69, 0.80), clip * 0.75 * sh);
    ir.a *= clip;
    lin = over(lin, ir);

    // ---- ink concentration lines flicker at the frame edge ----
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
    float ang = atan(uv.y, uv.x + 1e-5);
    float seg = floor(ang * 60.0);
    float ray = step(0.80, hash12(vec2(seg, floor(f / 1.6))));
    float len = 0.62 + 0.25 * hash11(seg + 5.0) - 0.10 * gl;
    float wdt = 1.0 - smoothstep(0.10, 0.45, abs(fract(ang * 60.0) - 0.5) * (1.0 + 3.0 * max(len + 0.5 - length(uv), 0.0)));
    lin = mix(lin, vec3(0.012, 0.010, 0.012), ray * wdt * smoothstep(len, len + 0.30, length(uv)) * (0.35 + 0.65 * gl));

    return lin;
}
