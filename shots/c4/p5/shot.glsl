// c4 p5  Gojo's eyes (c4d.png), 36 frames. The blindfold is dragged up and off from the right (f0-12); the hair it
// pinned springs loose; heavy lids open, right eye first; the eyes come up to the lens, pupils pinch, brows lift;
// the Six Eyes pulse on the beat and from f18 the light builds to pure white at f35.
// Layers: bg (face, hair), halo (cyan on the eye-white), iris. See ../RIG.md.
#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.22

const vec2 EYE_L = vec2(469.6, 659.1);
const vec2 EYE_R = vec2(1469.8, 660.2);
const float IRIS_R = 126.0;
const float LID_Y0 = 395.0;                // skin above the lid stretches from here

// the upper lash line, measured: steeper toward the nose
float lidY(float x, vec2 c, float side) {
    float d = clamp(x - c.x, -300.0, 300.0);
    return 516.0 + (d * side > 0.0 ? 0.0038 : 0.0019) * d * d;
}
// how far each lid hangs below its drawn place
float lidDrop(float f, float side) {
    float t0 = side > 0.0 ? 7.0 : 5.6;                           // the right eye is uncovered first and opens first
    float open = clamp((f - t0) / 3.6, 0.0, 1.0); open = 1.0 - (1.0 - open) * (1.0 - open) * (1.0 - open);
    float d = 66.0 * (1.0 - open);
    d += (side > 0.0 ? 12.0 : 10.0) * bump(f, t0 + 3.6, 8.0);      // relax after opening wide
    d += 24.0 * step(21.0 + side, f) * bump(f, 21.0 + side, 3.4); // one real blink into the light
    d += (side > 0.0 ? 8.0 : 11.0) * ramp(f, side > 0.0 ? 26.0 : 24.5, 33.0);       // narrowing against the glare
    return d;
}
// where the eyes look (reference px)
vec2 gaze(float f, float side) {
    float up = clamp((f - (side > 0.0 ? 8.4 : 7.4)) / 1.6, 0.0, 1.0); up = 1.0 - (1.0 - up) * (1.0 - up);
    vec2 g = mix(vec2(-13.0, 15.0), vec2(0.0), up) + vec2(2.0, -4.5) * bump(f, 9.4, 3.0);
    g += vec2(5.0, 1.0) * step(15.6, f) * (1.0 - smoothstep(19.4, 20.0, f));       // a flick aside and back
    g += vec2(-3.0, 2.0) * step(23.8, f) * (1.0 - smoothstep(27.0, 27.6, f));
    return g + 0.7 * vec2(sin(f * 1.3 + side), cos(f * 1.7));
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float beat = exp(-3.2 * fract(f / 9.0));
    float build = clamp((f - 18.0) / 17.0, 0.0, 1.0);
    float xr = 0.0;

    // ---- camera: push in, a small roll that settles as the eyes open, a nudge on each beat ----
    float vh = (mix(1040.0, 850.0, 1.0 - exp(-f / 4.5)) - 0.6 * f) * (1.0 - 0.012 * beat);   // pushes past the drawn cloth: it is out of frame by f10
    vec2 c = vec2(960.0 + 8.0 * sin(f * 0.21), mix(560.0, 640.0, ramp(f, 0.0, 11.0))) + 2.0 * vec2(sin(t * 5.1), cos(t * 4.3));
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 16.0, REF_SIZE - half_ - 16.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.010 * (1.0 - ramp(f, 4.0, 14.0)) - 0.004 * sin(f * 0.3), e);
    xr = clamp(q.x / 1920.0, 0.0, 1.0);

    // ---- the blindfold edge: the right side is pulled first, the left trails ----
    // hooked and tugged (f0.4-2.6), then yanked: fast, slowing as it goes; the left trails two frames
    float sl = clamp((f - 2.6 - 2.0 * (1.0 - xr)) / 7.0, 0.0, 1.0);
    float slide_ = 1.0 - pow(1.0 - sl, 3.0);
    float xn = (q.x - 960.0) / 960.0;
    float speed = (1.0 - sl) * (1.0 - sl) * smoothstep(0.0, 0.08, sl);
    float yb = mix(905.0 + 40.0 * xn * xn, 60.0 + 185.0 * xn * xn, slide_) - 18.0 * xr * bump(f, 0.4, 2.2 + 2.0 * (1.0 - xr))
             + speed * (15.0 * sin(q.x * 0.013 - f * 1.6) + 6.0 * sin(q.x * 0.031 + f * 2.1));
    float vis = 1.0 - smoothstep(11.5, 12.5, f);
    float tRel = 4.4 + 2.0 * (1.0 - xr) + 1.4 * valueNoise(vec2(q.x * 0.011, 7.0));   // when the edge lets go of this lock

    // ---- face: hair, brows, lids ----
    float side = q.x < 960.0 ? 1.0 : -1.0;
    vec2 ec = side > 0.0 ? EYE_L : EYE_R;
    float eyeM = ellipseMask(q, ec, vec2(300.0, 170.0), 110.0);
    vec2 p = q;
    float free = smoothstep(tRel - 1.0, tRel + 1.0, f);
    float hang = free * (0.010 * sin(q.x * 0.006 + f * 0.55) + 0.006 * sin(q.x * 0.017 - f * 0.8))
               + 0.012 * jiggle(f, tRel, 2.6, 3.6) * (0.6 + 0.8 * valueNoise(vec2(q.x * 0.008, 4.0)))
               - 0.010 * build * xn;                              // the light pushes the fringe outward
    // pinned flat and splayed under the cloth; each lock pops up as the edge passes it, overshoots and rings
    float pin = 1.0 - spring(f, tRel, 2.4, 4.5);
    hang += 0.10 * pin * (valueNoise(vec2(q.x * 0.011, 9.0)) - 0.5);
    p = sway(p, vec2(q.x, 40.0), 820.0, hang, (1.0 - eyeM) * (1.0 - smoothstep(700.0, 880.0, q.y)));
    p.y -= 18.0 * pin * (1.0 - smoothstep(330.0, 540.0, q.y));
    // the light lifts hair and lashes away from the eyes, strongest beside them (summed over both eyes: no seam at the nose)
    float lite = pow(build, 1.3);
    vec2 dlv = q - EYE_L, drv = q - EYE_R;
    vec2 push = dlv / max(length(dlv), 1.0) * exp(-length(dlv) / 420.0) + drv / max(length(drv), 1.0) * exp(-length(drv) / 420.0);
    p -= push * (1.0 - eyeM) * lite * (30.0 + 7.0 * sin(f * 1.3 + q.x * 0.02));
    float D = lidDrop(f, side);
    float wideEye = 1.0 - smoothstep(0.0, 40.0, D);
    p.y += (10.0 * wideEye * (1.0 - 0.5 * ramp(f, 25.0, 33.0)) + 8.0 * lite) * ellipseMask(p, ec + vec2(0.0, -275.0), vec2(340.0, 75.0), 70.0);   // brows lift as the eyes open
    float d = D * (1.0 - smoothstep(240.0, 335.0, abs(q.x - ec.x)));
    float yL = lidY(q.x, ec, side);
    float edge = yL + d;
    if (p.y > LID_Y0 && q.y < edge) p.y = LID_Y0 + (p.y - LID_Y0) * (yL - LID_Y0) / max(edge - LID_Y0, 1.0);
    float clip = d > 0.5 ? smoothstep(edge - 1.5, edge + 1.5, q.y) : 1.0;
    float lidSh = d > 0.5 ? exp(-max(q.y - edge, 0.0) / 30.0) * clamp(d / 20.0, 0.0, 1.0) : 0.0;

    vec3 lin = paintLayer(L_BG, clamp(p, vec2(1.0), REF_SIZE - 1.0), e).rgb;
    vec4 hl = paintLayer(L_HALO, q, e);
    hl.a *= clip;
    lin = over(lin, hl);

    // ---- irises: look, pinch, swell with the pulse ----
    vec2 g = gaze(f, side);
    vec2 eo = ec + g;
    float pulse = 0.5 + 0.5 * sin(t * 9.0) * 0.35 + 0.65 * beat;
    float sc = 1.0 + 0.022 * beat + 0.05 * build * build;
    vec2 pI = ec + (q - eo) / sc;
    float pk = mix(1.55, 0.70, ramp(f, side > 0.0 ? 9.4 : 8.4, side > 0.0 ? 14.6 : 13.4)) + 0.10 * beat - 0.12 * build;   // the right pupil leads by a frame
    pI = stretch(pI, ec, vec2(pk), 1.0 - smoothstep(26.0, 78.0, length(pI - ec)));
    // paint out the drawn iris where the moved one no longer covers it, in the eye-white's own colour at that angle
    vec2 rim0 = ec + normalize(q - ec + vec2(1e-3)) * (IRIS_R + 9.0);
    vec4 hr = paintLayer(L_HALO, rim0, e);
    vec3 under = mix(paintLayer(L_BG, rim0, e).rgb, hr.rgb, hr.a);
    lin = mix(lin, under, clip * (1.0 - smoothstep(IRIS_R + 2.0, IRIS_R + 6.0, length(q - ec))));
    vec4 iris = paintLayer(L_IRIS, pI, e);
    iris.rgb *= (1.0 + 0.30 * pulse + 0.9 * build) * (1.0 - 0.40 * lidSh);
    iris.a *= clip;
    lin = mix(lin, lin * vec3(0.74, 0.76, 0.88), 0.7 * lidSh * clip * eyeM);
    lin = over(lin, iris);

    // glow: cyan halo hugging each iris, wider and hotter as the light builds
    vec3 cyan = srgbToLinear(vec3(0.36, 0.86, 1.00));
    vec3 blue = srgbToLinear(vec3(0.10, 0.52, 1.00));
    vec2 eL = EYE_L + gaze(f, 1.0), eR = EYE_R + gaze(f, -1.0);
    float dL = length(q - eL), dR = length(q - eR);
    float dd = min(dL, dR);
    float rim = max(dd - IRIS_R * sc, 0.0);
    float gw = 26.0 + 30.0 * pulse + 220.0 * build;
    float halo = exp(-rim / gw);
    float lidGate = mix(0.25, 1.0, clip);
    lin += lidGate * (mix(blue, cyan, halo) * halo * (0.16 + 0.34 * pulse + 1.2 * build)) * (dd > IRIS_R * sc ? 1.0 : 0.10 + 0.5 * build);
    float spill = exp(-dL / 420.0) + exp(-dR / 420.0);
    lin += cyan * spill * (0.05 * pulse + 0.30 * build);
    float flare = exp(-abs(q.y - eo.y) / (5.0 + 26.0 * build)) * (exp(-dL / (240.0 + 700.0 * build)) + exp(-dR / (240.0 + 700.0 * build)));
    lin += mix(cyan, vec3(1.0), 0.5) * flare * (0.25 * beat * step(12.0, f) + 1.3 * build);
    // rays turning out of each eye as the light builds
    vec2 rv = q - eo;
    float ra = atan(rv.y, rv.x + 1e-4);
    float rays = pow(0.5 + 0.5 * sin(ra * 7.0 + side * f * 0.16 + 2.0 * valueNoise(vec2(ra * 3.0, f * 0.2))), 3.0);
    lin += mix(cyan, vec3(1.0), 0.6) * rays * build * build * 1.4 * exp(-length(rv) / (300.0 + 900.0 * build)) * smoothstep(IRIS_R * 0.8, IRIS_R * 1.6, length(rv));

    // ---- the blindfold: black cloth with the art's lilac folds, dragged up; it shades the skin under its edge ----
    float aa = max(e, 0.75);
    float v = yb - q.y;                                          // > 0 inside the cloth
    float band = smoothstep(-aa, aa, v);
    lin *= 1.0 - 0.34 * vis * exp(-max(-v, 0.0) / 24.0);
    vec3 cloth = srgbToLinear(vec3(0.070, 0.075, 0.100));
    float pull = sin(3.14159 * sl);                               // folds deepen while it is being dragged
    float vv = v + 0.15 * (q.x - 960.0);                         // folds run on the diagonal toward the pulling hand
    float fn = valueNoise(vec2(q.x * 0.0016 + vv * 0.0012, vv * 0.030 + 3.0));   // woven into the cloth: they rise with its edge, never scroll
    float fold = smoothstep(0.66, 0.69, fn) * smoothstep(6.0, 34.0, v);
    cloth = mix(cloth, srgbToLinear(vec3(0.318, 0.290, 0.498)), fold * (0.75 + 0.25 * pull));
    vec2 g1 = (q - EYE_L) * vec2(1.0, 1.6), g2 = (q - EYE_R) * vec2(1.0, 1.6);
    cloth += blue * (0.10 + 0.22 * beat) * (exp(-dot(g1, g1) / 9000.0) + exp(-dot(g2, g2) / 9000.0));
    cloth += cyan * (0.10 + 0.25 * beat) * (exp(-dot(g1, g1) / 900.0) + exp(-dot(g2, g2) / 900.0));
    lin = mix(lin, cloth, band * vis);

    // ---- the light takes the frame: pure white at f35 ----
    // it grows out of the irises: a bloom, then a streak along the eye line, then the frame; full white on the last two frames
    float b2 = clamp((f - 24.0) / 10.4, 0.0, 1.0);
    float Rw = 1300.0 * pow(b2, 3.4);
    vec2 sq_ = vec2(mix(1.0, 0.28, bump(f, 27.5, 6.0)), 1.0);
    float dW = min(length((q - eL) * sq_), length((q - eR) * sq_));
    float w = (1.0 - smoothstep(0.30 * Rw, Rw + 1.0, dW)) * smoothstep(0.0, 0.1, b2);
    vec3 whiteCol = mix(mix(cyan, vec3(1.0), 0.55), vec3(1.0), smoothstep(0.3, 0.9, w));
    lin = mix(lin, whiteCol * 1.15, w) + vec3(4.0) * smoothstep(0.80, 1.0, w) * step(0.97, build);
    lin = mix(lin, vec3(5.0), step(34.2, f));
    return lin;
}
