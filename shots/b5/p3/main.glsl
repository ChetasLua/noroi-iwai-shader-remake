// b5 p3 (36 f)  closer on Nanami (b5a). The bakery front is slid 420 px to the right behind him so its glass shares
// the frame with his face. Three students pass as reflections in the glass, one after another, each on their own
// stride. He notices (brow, face, then the head lifts and turns), lets the watch arm fall out of frame, the
// shoulders drop and settle. f18: a glint crosses the lenses, the mouth corner lifts, the camera pushes in. The
// arm now hangs at his side: that arm is drawn (rig.glsl armHang), the art has only the folded one.
#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.30
//RIG
const float SHIFT = 420.0;
// The right-hand end of the bakery in the art: the wall's corner (x 824), the awning's end rail running down and
// out past it, the valance's short end with the trim's tip, then the wall again below.
float seamX(float y) {
    if (y < 232.0) return max(824.0, 797.0 + 0.68 * (y - 150.0));
    if (y < 314.0) return 853.0;
    return 812.0;
}
vec3 paintPlate(vec2 q, float e, float t, out float glass) {
    vec2 qs = q - vec2(SHIFT, 0.0);
    float side = qs.x - seamX(q.y);
    glass = 0.0;
    vec3 shop = vec3(0.0);
    vec3 street = vec3(0.0);
    if (side < e) {
        shop = paintRef(L_BG, qs, e).rgb;
        float w = warmth(shop);
        glass = smoothstep(0.0, 0.035, shop.r - shop.b) * smoothstep(0.015, 0.05, luminance(shop)) * (1.0 - smoothstep(556.0, 566.0, qs.x));
        shop *= 1.0 + w * (1.0 - smoothstep(575.0, 610.0, qs.x)) * (0.13 * sin(t * 7.0) + 0.03 * sin(t * 31.0 + 1.0));
    }
    if (side > -e) {
        float canopy = boxMask(q, vec2(830.0, -40.0), vec2(1335.0, 185.0), 50.0);
        vec2 qq = q + canopy * vec2(1.6 * sin(t * 3.1 + q.x * 0.021 + q.y * 0.013), 0.9 * sin(t * 2.3 + q.x * 0.017));
        street = paintRef(L_BG, qq, e).rgb;
        // Where the folded arm stood the plate has only a blurred fill. The tree beside it is carried across
        // (mirrored about x 1775, swaying a little) so that foliage, not a smear, is behind the hanging arm.
        if (q.x > 1560.0 && q.x < 1775.0 && q.y > 240.0 && q.y < 600.0) {
            vec2 qm = vec2(min(3550.0 - q.x, 1917.0) + 1.6 * sin(t * 2.7 + q.y * 0.02), q.y + 1.0 * sin(t * 2.1 + q.x * 0.02));
            vec3 tr = paintRef(L_BG, qm, e).rgb;
            float leaf = 1.0 - smoothstep(2.5, 2.9, tr.b / max(tr.g, 1e-3));
            float core = boxMask(q, vec2(1560.0, 296.0), vec2(1790.0, 548.0), 3.0);
            if (leaf < 0.5) tr = mix(tr, srgbToLinear(vec3(0.086, 0.133, 0.196)), core);
            street = mix(street, tr, max(core, leaf));
        }
    }
    float m = smoothstep(-e, e, side);
    glass *= 1.0 - m;
    vec3 c = mix(shop, street, m);
    // the end is finished like the rest of the art: ink on the edge, the pale trim carried round the valance's
    // end, a lit return on the wall's corner
    float inVal = step(232.0, q.y) * step(q.y, 314.0);
    float inWall = 1.0 - step(190.0, q.y) * step(q.y, 314.0);
    c = mix(c, srgbToLinear(vec3(0.56, 0.55, 0.60)), inVal * smoothstep(-6.2, -5.2, side) * (1.0 - smoothstep(-0.5, 0.5, side)));
    c = mix(c, srgbToLinear(vec3(0.40, 0.40, 0.50)), inWall * smoothstep(-7.5, -6.5, side) * (1.0 - smoothstep(-0.5, 0.5, side)));
    c = mix(c, srgbToLinear(vec3(0.05, 0.06, 0.12)), max(1.0 - smoothstep(0.7, 1.7, abs(side)), 0.9 * (inVal + inWall) * (1.0 - smoothstep(0.5, 1.3, abs(side + 6.6)))) * 0.92);
    return c;
}

// A schoolkid seen as a reflection, from the chest up and down to the sill. p is relative to the head centre.
// kind 0: short spiky hair, broad shoulders, hood. 1: tall wild spikes, narrow, hands in pockets. 2: bob to the
// jaw, small, a bag strap arm swinging. lean tips the body, sw swings the near arm, hd turns the hair.
// Returns the distance; hair = 1 on the head (painted darker).
float sdPerson(vec2 p, float kind, float lean, float sw, float hd, out float hair) {
    p.x -= lean * p.y * 0.05;
    vec2 ph = p - vec2(hd * 3.0, 0.0);
    float a = atan(ph.y, ph.x + 1e-4) + 0.10 * hd;
    float top = 1.0 - smoothstep(-0.2, 0.5, ph.y / 36.0);
    float s0 = 1.0 - abs(sin(a * 5.0));
    float s1 = 1.0 - abs(sin(a * 3.5 + 0.5));
    float head;
    if (kind < 0.5) head = length(ph * vec2(1.0, 0.92)) - (32.0 + 8.0 * s0 * s0 * top);
    else if (kind < 1.5) head = length(ph * vec2(1.06, 0.86)) - (30.0 + 13.0 * s1 * top);
    else head = min(length(ph * vec2(1.0, 0.95)) - 31.0, length(max(abs(ph - vec2(-2.0 - 2.0 * hd, 14.0)) - vec2(24.0, 22.0), 0.0)) - 13.0 + 3.0 * sin(ph.x * 0.4 + hd));
    float shw = kind < 0.5 ? 64.0 : (kind < 1.5 ? 47.0 : 42.0);
    float shy = kind < 0.5 ? 92.0 : (kind < 1.5 ? 100.0 : 84.0);
    // shoulders slope from the neck, the trunk narrows to the waist
    float sl = sdSegment(p, vec2(-shw, shy + 8.0 + 3.0 * sw), vec2(shw, shy + 8.0 - 3.0 * sw)) - 20.0;
    vec2 b = abs(p - vec2(0.0, shy + 250.0)) - vec2(shw * 0.78, 250.0);
    float body = min(sl, length(max(b, 0.0)) + min(max(b.x, b.y), 0.0) - 10.0);
    if (kind < 0.5) body = min(body, sdSegment(p, vec2(-24.0, 56.0), vec2(24.0, 58.0)) - 17.0);      // the hood behind his neck
    float neck = max(abs(p.x) - (kind > 1.5 ? 9.0 : 12.0), abs(p.y - 46.0) - 26.0);
    vec2 sh = vec2(-shw, shy + 14.0);
    float bendK = kind < 1.5 && kind > 0.5 ? 0.25 : 1.6;                 // hands in pockets: the elbow hardly opens
    vec2 el = sh + (kind > 1.5 ? 78.0 : 98.0) * vec2(sin(sw), cos(sw));
    vec2 ha = el + 86.0 * vec2(sin(sw * bendK + (kind < 1.5 && kind > 0.5 ? 0.55 : -0.35)), cos(sw * bendK - 0.35));
    float arm = min(sdSegment(p, sh, el), sdSegment(p, el, ha)) - (kind > 1.5 ? 12.0 : 15.0);
    hair = 1.0 - smoothstep(-2.0, 2.0, head);
    return min(min(min(head, body), neck), arm);
}

// chin lifts off the watch toward the glass, a little past, back; then a little more with the smile
float nodAt(float f) { return UP * (0.125 * ramp(f, 5.5, 11.5) + 0.035 * ramp(f, 18.0, 26.0)) - UP * 0.026 * jiggle(f, 11.5, 1.4, 5.0) + UP * 0.010 * sin(f * 1.3) * (1.0 - ramp(f, 3.0, 6.0)); }
float armDown(float f) { return ramp(f, 7.0, 15.5); }

vec3 shot(vec2 fragCoord, float t, float f) {
    float a = ramp(f, 18.0, 35.0);
    float x0 = clamp(f / 18.0, 0.0, 1.0);
    float vh = mix(mix(604.0, 584.0, x0), 425.0, a);
    vec2 c = mix(mix(vec2(1046.0, 338.0), vec2(1066.0, 330.0), x0), vec2(1432.0, 238.0), a) + vec2(1.6 * sin(t * 4.1), 1.2 * cos(t * 3.3));
    c.x = max(c.x, SHIFT + 2.0 + 0.5 * vh * 16.0 / 9.0);
    float e;
    vec2 q = cameraRef(fragCoord, c, vh, e);

    float glass;
    vec3 lin = paintPlate(q, e, t, glass);

    // Three reflections cross the glass right to left, one entering after another (f1, f5, f11), each with their
    // own height, pace, step and carriage. The old glass bends them (the outline ripples as it slides), each pane
    // throws its own slightly shifted image so they break at the mullion, the bright lamp light washes them out
    // and the darker glass shows them.
    float pane = step(SHIFT + 392.0, q.x);
    vec2 qg = q + vec2(3.2 * sin(q.y * 0.043 + 1.3) + 1.6 * sin(q.y * 0.117 + q.x * 0.01), 0.0) + pane * vec2(15.0, -5.0);
    float refl = 0.0;
    float hairK = 0.0;
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        float cyc = i == 0 ? 7.5 : (i == 1 ? 9.5 : 11.5);
        float spd = i == 0 ? 31.0 : (i == 1 ? 26.5 : 23.0);
        float xs = i == 0 ? 1040.0 : (i == 1 ? 1150.0 : 1270.0);
        float top = i == 0 ? 384.0 : (i == 1 ? 338.0 : 410.0);
        float ph0 = f / cyc + 0.37 * fi;
        float st = abs(sin(3.14159 * ph0));
        float bounce = pow(st, 0.7);                                       // sharp at the footfall, floats over the step
        float hurry = i == 2 ? 26.0 * ramp(f, 14.0, 19.0) : (i == 1 ? -9.0 * bump(f, 8.0, 8.0) : 0.0);   // the last one skips to catch up; the tall one eases off
        vec2 hc = vec2(xs - spd * f - hurry + (i == 0 ? 3.0 : 2.0) * sin(6.2832 * ph0), top - (i == 0 ? 10.0 : (i == 1 ? 7.0 : 12.0)) * bounce);
        float lean = (i == 1 ? 0.9 : (i == 0 ? 0.3 : 0.55)) + 0.35 * sin(6.2832 * ph0 + 0.4);
        float hd = i == 0 ? sin(f * 0.42 + 0.5) : (i == 1 ? -0.4 + 0.5 * ramp(f, 10.0, 14.0) : 1.2 * sin(f * 0.3 + 2.0));   // heads turn: he talks back over his shoulder
        float hk;
        float d = sdPerson(qg - hc, fi, lean, (i == 1 ? 0.14 : (i == 0 ? 0.46 : 0.36)) * sin(3.14159 * ph0 + 0.6), hd, hk);
        float m = 1.0 - smoothstep(-1.0, 1.0 + 2.0 * e, d);
        float fade = 1.0 - 0.55 * smoothstep(150.0, 330.0, qg.y - hc.y);     // the image thins toward the sill
        hairK = mix(hairK, hk, step(refl, m * fade));
        refl = max(refl, m * fade);
    }
    float lum = luminance(lin);
    float vis = glass * mix(0.76, 0.36, smoothstep(0.22, 0.70, lum));        // strong on dim glass, faint across the lamp-lit bread
    vec3 night = srgbToLinear(mix(vec3(0.23, 0.27, 0.42), vec3(0.12, 0.14, 0.26), hairK));
    lin = mix(lin, night + lin * 0.18, refl * vis * (0.85 + 0.15 * hairK));

    Pose P;
    float dn = armDown(f);
    float out_ = 1.0 - ramp(f, 12.0, 23.0);                               // 1 before he breathes out
    P.root = vec2(0.0);
    P.scale = 1.0;
    P.drop = 5.0 * ramp(f, 11.0, 17.0) - 2.6 * jiggle(f, 15.5, 1.3, 4.5) - 1.5 * a;     // the arm's weight lands in the shoulders; he straightens with the smile
    P.lean = -0.022 * ramp(f, 6.0, 14.0) - 0.008 * jiggle(f, 14.0, 1.1, 4.0);         // back and up from the watch
    P.breath = sin(6.2832 * (f + 20.0) / 34.0 + 0.6) * (0.55 + 0.45 * out_) - 0.9 * (1.0 - out_);
    // the arm lets go: shoulder first, the elbow opens and the forearm swings down and out of frame, wrist loose
    P.shR = 0.50 * ramp(f, 6.5, 15.0);
    P.elR = -2.25 * dn + 0.014 * sin(f * 0.8) * (1.0 - dn);
    P.wrR = -0.40 * bump(f, 8.0, 9.0) + 0.03 * sin(f * 1.1 + 1.0) * (1.0 - dn);
    P.shrug = 2.5 * (1.0 - ramp(f, 6.0, 12.0)) - 5.5 * ramp(f, 8.0, 15.0) + 3.0 * jiggle(f, 15.0, 1.3, 4.5);
    P.twist = 0.45 * (1.0 - ramp(f, 6.0, 15.0)) - 0.12 * jiggle(f, 15.0, 1.1, 4.5);       // chest squares up as the arm leaves it
    P.shade = 1.0 - ramp(f, 7.5, 10.0);
    P.hang = ramp(f, 13.5, 15.5);
    P.hangA = 0.060 * jiggle(f, 15.0, 1.25, 3.4) - 0.012 * a;                // it swings on after the drop and settles
    P.shL = 0.014 * sin(6.2832 * f / 31.0 + 1.0) + 0.035 * jiggle(f, 14.0, 1.0, 3.6);
    P.elL = 0.035 * jiggle(f, 15.5, 1.0, 3.6);
    P.bag = 0.05 * sin(6.2832 * f / 27.0) + 0.10 * jiggle(f, 16.0, 1.0, 3.0);
    P.nod = nodAt(f);
    P.look = vec2(-9.5, -2.5) * ramp(f, 3.5, 8.5) + vec2(2.5, -1.0) * ramp(f, 20.0, 30.0);   // the face leads the head toward the glass
    P.brow = 4.2 * ramp(f, 2.5, 6.5) - 1.6 * ramp(f, 10.0, 16.0) + 1.2 * ramp(f, 18.0, 23.0);   // brows jump, ease, then stay unknotted
    P.smile = ramp(f, 18.5, 23.5) * (1.0 + 0.18 * jiggle(f, 23.5, 1.2, 5.0));
    P.hairA = 1.8 * (nodAt(f - 2.5) - nodAt(f)) + 0.012 * sin(t * 5.3);
    P.hairB = 1.5 * (nodAt(f - 3.5) - nodAt(f)) + 0.010 * sin(t * 4.1 + 2.0);
    P.tie = 0.030 * jiggle(f, 9.0, 1.5, 4.0) + 0.012 * jiggle(f, 15.5, 1.3, 4.0);
    vec2 ph; float ha;
    lin = figure(lin, q, e, P, ph, ha);

    // The glasses. While he turns, a small hard window light sits on each lens and slips across. f18: the glint,
    // a hard-edged bar of warm white that crosses each lens in about four frames (the far lens a beat later),
    // thins and is gone; the eyes show again behind it. Nothing spills onto the skin.
    vec3 warm = srgbToLinear(vec3(1.0, 0.93, 0.70));
    vec2 n = normalize(vec2(1.0, 0.42));
    float aa = 0.5 + 1.2 * e;
    float la = 1.0 - smoothstep(-aa, aa, length((ph - LENS_A) / vec2(12.2, 9.4)) * 9.4 - 9.4);
    float lb = 1.0 - smoothstep(-aa, aa, length((ph - LENS_B) / vec2(10.8, 9.8)) * 9.8 - 9.8);
    float turnHi = -6.0 + 8.0 * ramp(f, 3.5, 11.5);
    float small_ = (1.0 - smoothstep(-aa, aa, abs(dot(ph - LENS_A, n) - turnHi) - 1.3)) * la + (1.0 - smoothstep(-aa, aa, abs(dot(ph - LENS_B, n) - turnHi) - 1.2)) * lb;
    lin = mix(lin, warm, ha * 0.55 * small_ * (1.0 - ramp(f, 16.5, 18.0)));
    float ga = clamp((f - 18.0) / 4.2, 0.0, 1.0);
    float gb = clamp((f - 18.7) / 4.2, 0.0, 1.0);
    float wa = 5.5 * sin(3.14159 * ga);
    float wb = 5.0 * sin(3.14159 * gb);
    float barA = (1.0 - smoothstep(-aa, aa, abs(dot(ph - LENS_A, n) - mix(-15.0, 15.0, ga)) - wa)) * step(0.001, ga) * step(ga, 0.999);
    float barB = (1.0 - smoothstep(-aa, aa, abs(dot(ph - LENS_B, n) - mix(-14.0, 14.0, gb)) - wb)) * step(0.001, gb) * step(gb, 0.999);
    float thin = (1.0 - smoothstep(-aa, aa, abs(dot(ph - LENS_A, n) - mix(-15.0, 15.0, ga) + wa + 3.2) - 0.9)) * la * step(0.001, ga) * step(ga, 0.999)
               + (1.0 - smoothstep(-aa, aa, abs(dot(ph - LENS_B, n) - mix(-14.0, 14.0, gb) + wb + 3.0) - 0.8)) * lb * step(0.001, gb) * step(gb, 0.999);
    lin = mix(lin, warm * 1.1, ha * clamp(barA * la + barB * lb + thin, 0.0, 1.0));
    return lin;
}
