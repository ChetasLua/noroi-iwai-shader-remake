// c3 p2: nails. She punches the fist at the lens, the three nails fan out of the grip and ring, the hammer arm
// cocks back against it, head and hair follow late; glint on f9.
#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.3
const vec2 WR = vec2(1400.0, 880.0);
const vec2 HA = vec2(1100.0, 195.0), TA = vec2(1262.0, 545.0);
const vec2 HB = vec2(1387.0, 92.0),  TB = vec2(1375.0, 712.0);
const vec2 HC = vec2(1675.0, 190.0), TC = vec2(1490.0, 520.0);
const vec2 HW = vec2(200.0, 1010.0);     // hammer wrist
const vec2 NECK = vec2(840.0, 255.0);
float segD(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a, ba = b - a; return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0)); }
float nailSel(vec2 p, vec2 h, vec2 t) { vec2 pa = p - h, ba = t - h; float k = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0); float r = mix(95.0, 40.0, k); return 1.0 - smoothstep(r - 8.0, r, length(pa - ba * k)); }
float ell(vec2 p, vec2 c, vec2 r) { return 1.0 - smoothstep(0.65, 1.0, length((p - c) / r)); }
float star(vec2 v, float sz) {
    v = abs(v) / sz;
    float r = length(v);
    return exp(-r * r * 6.0) * 1.6 + exp(-v.x * 0.9) * exp(-v.y * 14.0) + exp(-v.y * 0.9) * exp(-v.x * 14.0)
         + 0.5 * exp(-abs(v.x - v.y) * 10.0) * exp(-r * 2.5);
}
// A nail drawn in the art's own flat cel: tapered shaft in two greys, a tilted disc head, thin ink line.
vec4 nail(vec2 p, vec2 h, vec2 t, float e) {
    vec2 ax = t - h; float L = max(length(ax), 1.0); ax /= L;
    vec2 r = p - h;
    float u = dot(r, ax), v = ax.x * r.y - ax.y * r.x;
    float k = clamp(u / L, 0.0, 1.0);
    float w = mix(23.5, 0.6, pow(k, 0.9));
    float ds = max(abs(v) - w, max(-u - 4.0, u - L)) * 0.98;
    vec3 sc = mix(vec3(0.118, 0.137, 0.157), vec3(0.278, 0.304, 0.341), smoothstep(-1.0, 1.0, v - 0.12 * w));
    sc = mix(sc, vec3(0.52, 0.56, 0.62), (1.0 - smoothstep(0.8, 2.0, abs(v - 0.62 * w))) * step(0.04, k) * (1.0 - smoothstep(0.55, 0.8, k)));   // the thin light line down the steel
    sc = mix(sc, vec3(0.075, 0.085, 0.10), (1.0 - smoothstep(10.0, 30.0, u)) * 0.8);                                                        // shadow under the head
    vec4 o = celShape(ds, sc, vec3(0.035, 0.04, 0.055), 3.2, e);
    vec2 hr = vec2(23.0, 63.0);
    vec2 qh = vec2(u + 5.0, v);
    float k0 = length(qh / hr), k1 = length(qh / (hr * hr));
    float dhd = k0 * (k0 - 1.0) / max(k1, 1e-4);
    vec2 qt = vec2(u + 10.0, v), tr = vec2(16.0, 56.0);
    float t0 = length(qt / tr), t1 = length(qt / (tr * tr));
    float dtp = t0 * (t0 - 1.0) / max(t1, 1e-4);
    vec3 hc = mix(vec3(0.125, 0.130, 0.155), vec3(0.345, 0.365, 0.415), 1.0 - smoothstep(-1.0, 1.0, dtp));
    hc = mix(hc, vec3(0.60, 0.63, 0.69), (1.0 - smoothstep(-1.0, 1.0, dtp + 3.5)) * smoothstep(-1.0, 1.0, -(u + 12.0) - 0.10 * v) * step(0.0, v + 20.0));
    vec4 hd = celShape(dhd, hc, vec3(0.035, 0.04, 0.055), 3.2, e);
    return vec4(mix(o.rgb, hd.rgb, hd.a), max(o.a, hd.a));
}
vec2 bodyBase(vec2 q, float f) {
    float lean = snap(f - 1.5, 0.0, 8.0);
    vec2 p = turn(q, vec2(900.0, 1080.0), -0.030 * lean + 0.004 * sin(f * 0.5) + 0.006 * jiggle(f, 9.0, 2.0, 5.0), 1.0);       // torso gives against the punch
    return stretch(p, vec2(900.0, 1080.0), vec2(1.0, 1.0 + 0.006 * sin(f * 0.35 + 0.6)), 1.0);
}
vec3 shot(vec2 fragCoord, float t, float f) {
    f += 0.4;      // this part starts on output frame 23 of the shot = 18.4 shot frames (see RIG.md, frame count)
    float push = ramp(f, 0.0, 7.0);
    float gl = step(9.0, f) * exp(-(f - 9.0) / 2.6);
    float drift = ramp(f, 9.0, 18.0);
    vec2 c = mix(vec2(960.0, 540.0), vec2(1205.0, 412.0), push) + vec2(-14.0, 0.0) * drift;
    float vh = mix(1040.0, 790.0, push) * (1.0 - 0.04 * gl);
    c += 2.0 * gl * vec2(sin(f * 2.7), cos(f * 3.3)) + 2.5 * vec2(fbm(vec2(f * 0.12, 2.0), 2), fbm(vec2(f * 0.12, 8.0), 2));
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);
    vec3 cyan = srgbToLinear(vec3(0.25, 0.85, 1.0));
    vec3 blue = srgbToLinear(vec3(0.05, 0.45, 0.95));

    // ---- timing
    float th = snap(f, 0.0, 6.5);                      // the punch
    float fan = snap(f, 2.5, 6.0);                     // nails spread out of the grip, late
    float grip = bump(f, 8.0, 4.0);
    // ---- fist: comes up from low and small, wrist rolls in
    float sF = mix(0.76, 1.0, th) * (1.0 + 0.012 * grip + 0.004 * sin(f * 1.4));
    vec2 off = (1.0 - th) * vec2(-70.0, 120.0);
    float aWr = 0.10 * (1.0 - snap(f, 0.5, 8.0)) + 0.008 * sin(f * 1.7);
    vec2 pf = turn(WR + (q - off - WR) / sF, WR, aWr, 1.0);
    vec2 pfi = stretch(pf, vec2(1330.0, 600.0), vec2(1.0 - 0.018 * grip, 1.0 + 0.010 * grip), ell(pf, vec2(1330.0, 560.0), vec2(420.0, 380.0)));
    float cl = snap(f, 3.0, 5.5) - 1.0 + 0.55 * grip;                                          // -1 fingers loose .. 0 closed .. + squeezing
    pfi = slide(pfi, vec2(1250.0, 650.0), vec2(150.0, 115.0), vec2(16.0, -13.0) * cl);         // thumb pushes up and in
    pfi = slide(pfi, vec2(1305.0, 520.0), vec2(105.0, 120.0), vec2(15.0, 7.0) * (snap(f, 3.6, 5.5) - 1.0 + 0.55 * grip));    // index closes on the centre nail
    pfi = slide(pfi, vec2(1445.0, 590.0), vec2(100.0, 115.0), vec2(-14.0, 6.0) * (snap(f, 4.2, 5.5) - 1.0 + 0.55 * grip));   // middle finger, a frame later
    pfi = slide(pfi, vec2(1560.0, 520.0), vec2(120.0, 130.0), vec2(-11.0, 8.0) * (snap(f, 4.8, 5.5) - 1.0 + 0.5 * grip));    // ring finger last
    pfi = slide(pfi, vec2(1190.0, 380.0), vec2(120.0, 110.0), vec2(0.0, -9.0) * grip);          // knuckle rises in the squeeze
    // ---- nails: A and C swing out about their tips, B is pushed up through the fingers; all three ring
    float aA = 0.26 * (1.0 - fan) + 0.020 * jiggle(f, 6.5, 4.5, 5.0);
    float aC = -0.26 * (1.0 - fan) - 0.018 * jiggle(f, 7.0, 5.3, 5.0);
    vec2 dB = normalize(TB - HB) * 60.0 * (1.0 - fan);
    vec2 pA = turn(pf, TA, aA, 1.0);
    vec2 pB = turn(pf - dB, TB, 0.012 * jiggle(f, 6.0, 6.1, 5.0), 1.0);
    vec2 pC = turn(pf, TC, aC, 1.0);
    float dn = min(segD(pA, HA, TA), min(segD(pB, HB, TB), segD(pC, HC, TC))) * sF;

    // ---- wall
    vec3 lin = srgbToLinear(vec3(0.008, 0.240, 0.287));   // the wall is one flat teal in the art; its painted glow is redone below so it follows the nails
    lin *= 1.0 + 0.07 * sin((q.x * 0.6 + q.y) * 0.006 - f * 0.45) + 0.05 * fbm(q * 0.004 + vec2(0.0, -f * 0.08), 3);
    float pulse = 0.55 + 0.45 * exp(-mod(f, 9.0) / 3.5) + 0.6 * gl;
    float flick = 0.85 + 0.3 * fbm(vec2(q.x * 0.01, q.y * 0.01 - f * 0.25), 3);
    lin += (blue * 0.55 * exp(-dn / 85.0) + cyan * 0.75 * exp(-dn / 26.0)) * pulse * flick * smoothstep(0.0, 0.6, fan);

    // ---- body: lean, reaching sleeve, head tips toward the fist late, hair later still
    vec2 pb = bodyBase(q, f);
    pb = stretch(pb, vec2(1560.0, 1080.0), vec2(mix(0.92, 1.0, th)), ell(pb, vec2(1450.0, 880.0), vec2(430.0, 340.0)));
    float hm = (1.0 - smoothstep(170.0, 275.0, pb.y)) * (1.0 - smoothstep(1190.0, 1300.0, pb.x));
    float tilt = 0.034 * snap(f - 3.0, 0.0, 8.0) + 0.006 * sin(f * 0.5 + 1.0);
    pb = turn(pb, NECK, tilt, hm);
    pb = slide(pb, vec2(810.0, 70.0), vec2(240.0, 190.0), vec2(7.0, 3.0) * snap(f - 2.0, 0.0, 7.0) + vec2(0.0, 7.0) * snap(f, 9.0, 4.0));   // chin dips on the glint
    pb = jaw(pb, vec2(820.0, 146.0), vec2(46.0, 9.0), 1.0 - 0.45 * snap(f, 8.5, 3.0));                // the mouth sets
    float hL = 0.20 * jiggle(f, 2.0, 1.5, 2.6) + 0.05 * fbm(vec2(f * 0.22, 4.0), 2) - 0.04 * ramp(f, 4.0, 12.0) - 0.05 * jiggle(f, 10.0, 2.2, 5.0);
    float hR = -0.22 * jiggle(f, 3.2, 1.9, 3.0) + 0.05 * fbm(vec2(f * 0.27, 11.0), 2) + 0.05 * jiggle(f, 10.6, 2.6, 5.0);
    pb = sway(pb, vec2(470.0, 20.0), 300.0, hL, ell(pb, vec2(360.0, 150.0), vec2(260.0, 215.0)));
    pb = sway(pb, vec2(1100.0, 0.0), 150.0, hR, ell(pb, vec2(1130.0, 50.0), vec2(150.0, 110.0)));
    vec4 b = paintLayer(L_BODY, pb, e);
    b.rgb += cyan * 0.10 * pulse * smoothstep(900.0, 1500.0, q.x) * (1.0 - smoothstep(200.0, 900.0, q.y));
    lin = over(lin, b);

    // ---- hammer arm: cocks back as the fist goes out, keeps creeping, a twitch on the beat
    float aH = 0.10 - 0.19 * snap(f, 1.0, 8.0) - 0.04 * ramp(f, 9.0, 18.0) + 0.014 * jiggle(f, 9.0, 3.0, 6.0);
    vec2 ph = turn(bodyBase(q, f), HW, aH, 1.0);
    vec4 hmr = paintLayer(L_HAMMER, ph, e);
    hmr.rgb += vec3(1.0) * 0.25 * gl * ell(ph, vec2(520.0, 520.0), vec2(180.0, 120.0)) * step(0.25, luminance(hmr.rgb));
    lin = over(lin, hmr);

    // ---- fist and nails
    vec4 h = paintLayer(L_FIST, pfi, e / sF);
    h.a *= paintLayer(L_CORE, pfi, e / sF).a;
    h.a *= 1.0 - paintLayer(L_NAILS, pfi, e / sF).a * (1.0 - smoothstep(-6.0, 6.0, pfi.y - (290.0 + 0.4 * max(pfi.x - 1450.0, 0.0))));   // no under-paint where the art's nails stood clear of the hand            // under-paint only inside the hand
    float dh = layerDist(L_CORE, pfi);
    h.rgb += cyan * 0.30 * pulse * smoothstep(-14.0, 0.0, dh) * exp(-dn / 120.0);
    lin = over(lin, h);
    vec4 nA = nail(pA, HA, TA, e / sF);
    vec4 nB = nail(pB, HB, TB, e / sF);
    vec4 nC = nail(pC, HC, TC, e / sF);
    vec4 n = nA;
    n = vec4(mix(n.rgb, nC.rgb, nC.a), max(n.a, nC.a));
    n = vec4(mix(n.rgb, nB.rgb, nB.a), max(n.a, nB.a));
    n.rgb += vec3(1.0) * gl * 0.55 * exp(-min(segD(pA, HA, TA), min(segD(pB, HB, TB), segD(pC, HC, TC))) / 5.0);   // light runs down the steel
    lin = over(lin, n);

    // glints on the three heads, f9 (positions follow the posed nails)
    mat2 rw = rot2(aWr);
    vec2 a = off + WR + sF * (rw * (TA + rot2(aA) * (HA - TA) - WR));
    vec2 bb = off + WR + sF * (rw * (HB + dB - WR));
    vec2 cc = off + WR + sF * (rw * (TC + rot2(aC) * (HC - TC) - WR));
    float g = star(q - bb, 150.0) * exp(-max(f - 9.0, 0.0) / 2.6)
            + star(q - a, 110.0) * exp(-max(f - 10.0, 0.0) / 2.4) * smoothstep(9.6, 10.0, f)
            + star(q - cc, 110.0) * exp(-max(f - 11.0, 0.0) / 2.4) * smoothstep(10.6, 11.0, f);
    lin += mix(cyan, vec3(1.0), 0.7) * 1.25 * g * smoothstep(8.6, 9.0, f);
    // the flash frame, as a drawn exposure: lights burn out to cyan-white, darks stay dark
    float fx = exp(-max(f - 9.0, 0.0) / 0.8) * step(9.0, f);
    float lm = luminance(lin);
    lin = mix(lin, lin * (1.0 + 1.3 * smoothstep(0.06, 0.45, lm)) * vec3(0.92, 1.0, 1.06), fx) * (1.0 - 0.30 * fx * (1.0 - smoothstep(0.01, 0.10, lm)));
    // sparks shed by the nails, rising
    for (int i = 0; i < 12; i++) {
        float h1 = hash11(float(i) * 3.17 + 1.0), h2 = hash11(float(i) * 7.31 + 2.0), h3 = hash11(float(i) * 5.07 + 4.0);
        float age = mod(f * (0.6 + 0.5 * h3) + 18.0 * h1, 14.0);
        vec2 sp = vec2(1080.0 + 620.0 * h2 + 14.0 * sin(f * 0.6 + 6.0 * h1), 420.0 - 34.0 * age - 120.0 * h3);
        vec2 dv = (q - sp) * vec2(1.0, 0.45);
        lin += cyan * 1.6 * exp(-dot(dv, dv) / (10.0 + 14.0 * h3)) * (1.0 - age / 14.0) * smoothstep(0.2, 1.0, fan) * (0.5 + 0.5 * sin(f * 2.0 + 9.0 * h2));
    }
    return lin;
}
