// c4 p4  the Divine Dog's eye (c4c.png), 9 frames. One traced layer, posed with warps (the fur is flat black, so
// regions can move against each other). Wide dark pupil drifting -> snaps to the target and pinches to a slit ->
// brow drops, muzzle wrinkles up, lip lifts off the teeth, the coat bristles outward in a wave, the head lunges.
#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.22

const vec2 EC = vec2(1000.0, 480.0);       // eye centre
const vec2 PUPC = vec2(988.0, 500.0);      // slit pupil
const vec2 LA = vec2(1000.0, 440.0);       // upper lid edge
const vec2 LN = vec2(0.335, 0.942);
const vec2 MUZ = vec2(380.0, 860.0);

vec3 shot(vec2 fragCoord, float t, float f) {
    f += 0.2;                                                   // this part starts 0.2 frame after its cut at 30 fps
    float sac = clamp((f - 2.3) / 1.1, 0.0, 1.0); sac = 1.0 - (1.0 - sac) * (1.0 - sac) * (1.0 - sac);
    vec2 look = mix(vec2(-40.0 - 3.0 * f, 9.0), vec2(0.0), sac) + vec2(11.0, -3.0) * bump(f, 3.2, 2.6);
    float slit = mix(2.5 + 0.12 * sin(f * 2.0), 0.58, ramp(f, 2.5, 3.9)) - 0.16 * bump(f, 3.9, 2.2);
    float sn = ramp(f, 2.6, 4.4) * (1.0 + 0.18 * bump(f, 3.8, 2.0)) - 0.20 * bump(f, 1.2, 2.0);   // the snarl: eye widens first, then the brow drops over two frames
    float snL = ramp(f, 3.3, 5.0) * (1.0 + 0.15 * bump(f, 4.6, 2.0)) * (1.0 - 0.25 * ramp(f, 6.2, 8.6));
    float lunge = spring(f, 3.4, 2.2, 5.0);
    float growl = smoothstep(4.0, 5.0, f);

    // ---- camera: the head thrusts at the lens and shakes with the growl ----
    float vh = mix(1050.0, 985.0, 1.0 - exp(-f * 0.8)) * (1.0 - 0.085 * lunge);
    vec2 c = vec2(975.0, 545.0) + vec2(-14.0, 10.0) * lunge + vec2(0.0, 30.0) * max(sn, 0.0) + (growl * 2.6 + 2.0 * exp(-f / 2.0)) * vec2(sin(f * 8.3), cos(f * 6.9));
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 24.0, REF_SIZE - half_ - 24.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, -0.006 - 0.022 * lunge, e);

    vec2 p = q;
    float eyeM = ellipseMask(q, EC, vec2(390.0, 215.0), 130.0);
    float muzM = ellipseMask(q, MUZ + vec2(40.0, 80.0), vec2(560.0, 330.0), 200.0);
    // ---- the coat: each tuft wags across its root, a bristle wave runs out from the muzzle, hackles stay up ----
    vec2 rd = q - EC; float rl = max(length(rd), 1.0); vec2 rn = rd / rl; vec2 tn = vec2(-rn.y, rn.x);
    float an = atan(rd.y, rd.x + 1e-4);
    float furM = (1.0 - eyeM) * (1.0 - 0.85 * muzM);
    // the bristle starts at the brow and runs outward: tufts by the eye first, the outer coat one to two frames late
    float wave = exp(-pow((rl - 150.0 - 330.0 * max(f - 3.2, 0.0)) / 210.0, 2.0)) * step(3.2, f);
    p -= tn * furM * ((9.0 * sin(an * 7.0 + f * 1.7 + rl * 0.004) + 5.0 * sin(an * 13.0 - f * 2.6)) * (0.5 + 0.5 * growl + wave) + 16.0 * wave * sin(an * 11.0 + 1.0));
    p -= rn * furM * (40.0 * wave + 18.0 * snL * (0.6 + 0.4 * sin(an * 9.0)));
    // ---- brow comes down over the eye (its tufts ride with it) ----
    float sL = dot(p - LA, LN);
    float wl = smoothstep(-300.0, -30.0, sL) * (1.0 - smoothstep(10.0, 110.0, sL)) * smoothstep(520.0, 760.0, p.x) * (1.0 - smoothstep(1300.0, 1500.0, p.x));
    float D = 46.0 * sn;
    p -= LN * D * wl;
    // lower lid tightens
    p.y += 18.0 * snL * ellipseMask(p, vec2(1010.0, 640.0), vec2(360.0, 70.0), 60.0);
    // ---- the eye: slit pupil looks, then pinches ----
    p = slide(p, EC + vec2(0.0, 10.0), vec2(250.0, 135.0), look);
    p = stretch(p, PUPC, vec2(slit, 1.0 + 0.05 * (slit - 1.0)), ellipseMask(p, PUPC, vec2(120.0, 150.0), 110.0));
    // ---- muzzle: the nose wrinkles up, the lip peels off the teeth ----
    p.y += 30.0 * max(sn, 0.0) * ellipseMask(p, vec2(360.0, 800.0), vec2(360.0, 150.0), 140.0);
    p = stretch(p, vec2(360.0, 760.0), vec2(1.0 + 0.04 * max(sn, 0.0), 1.0 - 0.09 * max(sn, 0.0)), ellipseMask(p, vec2(360.0, 800.0), vec2(330.0, 130.0), 120.0));
    p = stretch(p, vec2(450.0, 1085.0), vec2(1.0, 1.0 + 0.36 * snL + 0.02 * growl * sin(f * 5.0)), boxMask(p, vec2(-50.0, 905.0), vec2(960.0, 1200.0), 60.0));
    p = clamp(p, vec2(1.0), REF_SIZE - 1.0);

    vec3 lin = paintLayer(L_BG, p, e).rgb;

    // the eye is dull in the dark, then blazes as it locks on; its light spills on the fur
    float lum = luminance(lin);
    float isEye = smoothstep(0.35, 0.7, lum) * ellipseMask(q, EC, vec2(330.0, 175.0), 30.0);
    float blaze = ramp(f, 3.3, 4.7);                             // the light comes with the bristle
    lin = mix(lin, lin * mix(vec3(0.50, 0.50, 0.66), vec3(1.0), blaze), isEye);
    vec2 ue = rot2(0.34) * (q - EC - vec2(0.0, 12.0 * sn)) / vec2(315.0, 100.0);
    float gd = max(length(ue) - 1.0, 0.0);
    vec3 glow = srgbToLinear(vec3(0.72, 0.74, 1.0));
    lin += glow * (1.0 - isEye) * exp(-gd * 7.0) * (0.03 + 0.13 * blaze + 0.26 * exp(-max(f - 3.9, 0.0) * 0.9) * step(3.9, f));
    // the mark on its brow burns
    float red = smoothstep(0.08, 0.3, lin.r - max(lin.g, lin.b));
    lin = mix(lin, lin * (1.0 + 0.9 * blaze + 0.3 * sin(f * 3.0)), red);

    if (f < 0.6) lin = pow(1.0 - pow(clamp(lin, 0.0, 1.0), vec3(1.0 / 2.2)), vec3(2.2));   // the cut lands on one inverted frame
    return lin;
}
