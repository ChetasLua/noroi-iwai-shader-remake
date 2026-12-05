// b3 p3 (9 f)  Extreme close: the cheek mouth cackles. Two HAs: the jaw snaps open and sags shut, the tongue is thrown
// by each one and whips late, spit flies on arcs, the cheek around it bulges, Yuji's own face trembles above it,
// the print of his palm glows on the skin. Rig and timeline: ../RIG.md
#define SHOT_GRAIN 0.015

const vec2 MC = vec2(950.0, 555.0);
const vec2 MO = vec2(872.0, 532.0);
const vec2 MR = vec2(1037.0, 462.0);
const vec2 MA = vec2(0.921, -0.391);
const vec2 MN = vec2(0.391, 0.921);
const vec2 LIPC = vec2(968.8, 555.1);
const float LIPR = 68.1;
const vec2 TROOT = vec2(967.0, 533.0);
const vec2 TDIR = vec2(0.12, 0.993);
const vec2 EYE_R = vec2(852.0, 352.0);
const vec2 EYE_L = vec2(602.0, 428.0);
const float ETILT = -0.295;
const vec2 SLAPU = vec2(-0.914, -0.406);
const vec3 SKIN = vec3(0.990, 0.796, 0.645);
const vec3 SKIN_SH = vec3(0.733, 0.498, 0.384);
const vec3 INK = vec3(0.085, 0.063, 0.060);

float sdCaps(vec2 p, vec2 a, vec2 b, float r) {
    vec2 pa = p - a, ba = b - a;
    return length(pa - ba * clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0)) - r;
}
float sdRBox(vec2 p, vec2 h, float r) {
    vec2 d = abs(p) - h + r;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r;
}
float sdDrop(vec2 v, float r) {
    float h = 2.7 * r;
    if (v.y > 0.0) return length(v) - r;
    float tt = clamp(-v.y / h, 0.0, 1.0);
    return max(abs(v.x) - r * (1.0 - tt), -v.y - h) * 0.93;
}
float sdPalm(vec2 v) {
    float d = sdRBox(v - vec2(0.0, -8.0), vec2(96.0, 98.0), 40.0);
    d = min(d, sdCaps(v, vec2(-70.0, 70.0), vec2(-96.0, 196.0), 25.0));
    d = min(d, sdCaps(v, vec2(-24.0, 80.0), vec2(-34.0, 232.0), 26.0));
    d = min(d, sdCaps(v, vec2(24.0, 80.0), vec2(28.0, 240.0), 26.0));
    d = min(d, sdCaps(v, vec2(70.0, 70.0), vec2(86.0, 214.0), 25.0));
    d = min(d, sdCaps(v, vec2(84.0, -50.0), vec2(168.0, 46.0), 27.0));
    return d;
}

// one HA: the jaw is thrown open fast and sags shut slowly
float haP(float x) { return x < 0.0 ? 0.0 : (1.0 - exp(-x * 2.6)) * exp(-x / 2.1) * 1.75; }
float ha(float f) { return haP(f + 4.1) + haP(f - 0.2) + haP(f - 4.7); }

vec3 cheekMouth(vec3 col, vec2 ph, float e, float o, float L, float a1, float a2, float f) {
    vec3 ink = srgbToLinear(INK);
    float aM = smoothstep(0.03, 0.22, o);
    vec2 rel = ph - MC;
    vec2 pm = MC + MA * (dot(rel, MA) / mix(0.84, 1.0, clamp(o, 0.0, 1.0))) + MN * dot(rel, MN);
    float d = dot(pm - MO, MN);
    float d0 = -12.0;
    float dd = d > d0 ? d0 + (d - d0) / max(o, 0.03) : d;
    vec2 pmo = pm + MN * (dd - d);
    float e2 = e * max(1.0, 1.0 / max(o, 0.2));
    float td = layerDist(L_TONGUE, pmo);
    float under = fillAA(td - 2.0, 1.5) * aM;
    float lipd = length(pmo - LIPC) - LIPR;
    col = mix(col, srgbToLinear(vec3(0.251, 0.129, 0.137)), under * fillAA(lipd, e2));
    col = mix(col, ink, under * fillAA(abs(lipd) - 1.9, e2) * step(LIPC.y + 18.0, pmo.y));
    vec4 m = paintLayer(L_MOUTH, pmo, e2);
    m.a *= aM * (1.0 - fillAA(td - 12.0, 3.0) * step(0.0, lipd) * step(LIPC.y, pmo.y));   // no rim where the tongue lay on the cheek
    col = over(col, m);
    vec2 pt = pm - MN * (o - 1.0) * 12.0;
    vec2 r = pt - TROOT;
    float k = clamp(dot(r, TDIR) / 150.0, 0.0, 1.0);
    r = rot2(-(a1 * k + a2 * k * k)) * r;
    float along = dot(r, TDIR);
    float side = dot(r, vec2(TDIR.y, -TDIR.x));
    float Lk = max(L, 0.06);
    along = along > 0.0 ? along / Lk : along;
    side /= mix(1.0, 1.0 / sqrt(Lk), 0.5);
    pt = TROOT + TDIR * along + vec2(TDIR.y, -TDIR.x) * side;
    vec4 tg = paintLayer(L_TONGUE, pt, e);
    tg.a *= aM * smoothstep(2.0, 10.0, dot(pm - MO, MN));
    col = over(col, tg);
    // glints: always on the same two teeth, blinking on twos
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        vec2 gv = pmo - (MO + MA * (46.0 + 62.0 * fi) + MN * 15.0);
        gv.y *= max(o, 0.3);
        float on = step(fract(f / 3.2 + 0.5 * fi), 0.5);
        float R = 13.0 - 3.0 * fi;
        float dg = sqrt(abs(gv.x)) + sqrt(abs(gv.y)) - sqrt(R);
        col = mix(col, vec3(1.0), on * aM * fillAA(dg * 6.0, e));
    }
    return col;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    vec3 ink = srgbToLinear(INK);
    vec3 skin = srgbToLinear(SKIN);
    float h0 = ha(f), h1 = ha(f - 0.7), h2 = ha(f - 1.5);

    // ---- camera: creeps in, punched by every HA, hand-held ----
    vec2 c = MC + vec2(4.0, 10.0) + 3.5 * vec2(fbm(vec2(f * 0.9, 3.0), 2), fbm(vec2(7.0, f * 0.9), 2)) - MN * 6.0 * h1;
    float vh = mix(436.0, 384.0, f / 9.0) * (1.0 - 0.03 * h0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.010 * sin(f * 1.45) + 0.008 * (h0 - 0.6), e);

    vec3 lin = paintLayer(L_BG, q, e).rgb;
    // ---- shoulders shake a beat behind the laugh ----
    vec2 pb = q - vec2(3.0 * sin(f * 2.1), -5.0 * h2);
    vec4 body = paintLayer(L_BODY, pb, e);
    float inUnder = fillAA(layerDist(L_HEAD, pb) - 9.0, 2.0);                            // also the strip of jaw ink left on the neck
    float darkU = 1.0 - smoothstep(0.018, 0.028, luminance(body.rgb));
    float redU = step(2.2 * body.g, body.r) * step(0.02, body.r);                       // hood under the chin stays
    body.rgb = mix(body.rgb, srgbToLinear(mix(SKIN_SH, SKIN, smoothstep(1090.0, 1150.0, pb.x))), inUnder * max(darkU, 1.0 - redU));
    lin = over(lin, body);

    // ---- head: shoved by the jaw under it, the cheek swells with each HA and ripples outward ----
    vec2 ph = q - MN * 5.0 * h1 - vec2(1.6 * sin(f * 5.3), 1.2 * cos(f * 6.1));
    float dMC = length(q - MC);
    ph = stretch(ph, MC, vec2(1.0 + 0.05 * ha(f - 0.4 - dMC / 260.0)), 1.0 - smoothstep(120.0, 420.0, dMC));
    ph = sway(ph, vec2(1160.0, 520.0), 140.0, 0.06 * (h2 - 0.6), ellipseMask(ph, vec2(1160.0, 430.0), vec2(90.0, 120.0), 30.0));   // ear twitches
    vec4 head = paintLayer(L_HEAD, ph, e);
    vec3 col = head.rgb;
    col = mix(col, skin, fillAA(layerDist(L_COVER, ph), 1.5));
    // the print of his palm
    vec2 hp = ph - vec2(955.0, 560.0);
    float psc = 0.82 * (1.0 + 0.035 * sin(f * 2.4));                                    // it throbs
    vec2 v = vec2(dot(hp, vec2(0.406, -0.914)), dot(hp, SLAPU)) / psc;
    float dp = sdPalm(v) * psc;
    vec3 sore = srgbToLinear(vec3(0.925, 0.50, 0.455));                                 // a flat, opaque print with its own line
    col = mix(col, srgbToLinear(vec3(0.74, 0.30, 0.31)), fillAA(dp - 2.4, 1.6));
    col = mix(col, mix(sore, srgbToLinear(vec3(0.96, 0.56, 0.50)), 0.5 + 0.5 * sin(f * 2.4)), fillAA(dp, 1.2));
    // his eye above: a blank disc that shivers
    vec2 uR = rot2(-ETILT) * (ph - EYE_R);
    col = mix(col, skin, fillAA(sdEllipse(uR - vec2(0.0, 14.0), vec2(116.0, 83.0)), 2.0));
    float sqz = 1.0 + 0.18 * sin(f * 2.6) + 0.15 * (h1 - 0.6);                         // > < eyes, screwed tighter on each HA
    col = mix(col, ink, fillAA(min(sdCaps(uR, vec2(-32.0, 0.0), vec2(40.0, -28.0 * sqz), 4.0), sdCaps(uR, vec2(-32.0, 0.0), vec2(40.0, 28.0 * sqz), 4.0)), e));
    vec2 uL = rot2(-ETILT) * (ph - EYE_L);
    col = mix(col, skin, fillAA(sdEllipse(uL - vec2(0.0, 8.0), vec2(76.0, 61.0)), 2.0));
    col = mix(col, ink, fillAA(min(sdCaps(uL, vec2(24.0, 0.0), vec2(-30.0, -22.0 * sqz), 3.4), sdCaps(uL, vec2(24.0, 0.0), vec2(-30.0, 22.0 * sqz), 3.4)), e));
    // his own mouth: a line that will not hold still
    float cv = min(sdCaps(ph, vec2(650.0, 630.0), vec2(852.0, 576.0), 26.0), sdCaps(ph, vec2(690.0, 662.0), vec2(800.0, 646.0), 28.0));
    col = mix(col, skin, fillAA(cv, 2.0));
    vec2 A = vec2(676.0, 626.0), B = vec2(832.0, 590.0);
    vec2 ab = B - A;
    float tt = dot(ph - A, ab) / dot(ab, ab);
    float nn = dot(ph - A, normalize(vec2(-ab.y, ab.x)));
    float amp = (8.0 + 3.0 * h1) * sqrt(max(sin(3.14159 * clamp(tt, 0.0, 1.0)), 0.0));
    float wv = amp * sin(tt * 21.0 - f * 2.3);
    float slope = amp * 21.0 * cos(tt * 21.0 - f * 2.3) / length(ab);
    col = mix(col, ink, fillAA(abs(nn - wv) / sqrt(1.0 + slope * slope) - 2.5, e) * step(0.0, tt) * step(tt, 1.0));
    // sweat runs down the jaw
    float run = 70.0 * (f / 9.0) * (f / 9.0);
    float ds = min(sdDrop(ph - vec2(1085.0, 560.0 + run), 9.0), sdDrop(ph - vec2(760.0, 700.0 + 0.6 * run), 8.0));
    col = mix(col, ink, fillAA(ds - 2.0, e));
    col = mix(col, srgbToLinear(vec3(0.86, 0.94, 1.0)), fillAA(ds, e));
    col = mix(col, ink, fillAA(abs(layerDist(L_HEAD, ph) + 1.6) - 1.6, max(e, 1.0)) * step(520.0, ph.y) * step(ph.x, 1100.0));
    lin = over(lin, vec4(col, head.a));

    // ---- menace: the world sinks into violet ----
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
    float rr = length(uv);
    float men = 0.50 + 0.40 * smoothstep(0.2, 0.75, rr) + 0.06 * (h0 - 0.6);
    vec3 world = mix(lin, lin * vec3(0.50, 0.36, 0.62), men);

    // ---- the mouth: bounces and rolls as one thing, jaw on the HA curve, tongue thrown and whipping late ----
    float o = 0.52 + 0.78 * h0;
    float sc = 1.06 + 0.07 * h0;
    vec2 pmr = MC + rot2(-0.05 * sin(f * 1.45 + 0.6) - 0.03 * (h0 - 0.6)) * (ph - MC) / sc;
    float L = 1.02 + 0.16 * h1;
    float a1 = 0.26 * sin(f * 1.5 + 0.5) - 0.30 * (h0 - 0.6);
    float a2 = 0.50 * sin((f - 1.5) * 1.5 + 0.5) - 0.45 * (h2 - 0.6);
    vec3 withMouth = cheekMouth(lin, pmr, e, o, L, a1, a2, f);
    float isMouth = smoothstep(0.004, 0.03, length(withMouth - lin)) * head.a;
    lin = mix(world, withMouth, isMouth * smoothstep(0.03, 0.12, length(withMouth - skin)));
    lin = mix(lin, mix(withMouth, withMouth * vec3(0.50, 0.36, 0.62), men), isMouth * (1.0 - smoothstep(0.03, 0.12, length(withMouth - skin))));
    // creases dig in beside it on every HA
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        vec2 a = MR + vec2(26.0 + 13.0 * fi, -6.0 + 16.0 * fi);
        vec2 b = a + vec2(8.0 + 3.0 * fi, 34.0 + 12.0 * h1);
        lin = mix(lin, ink, smoothstep(0.75, 1.1, h1) * fillAA(sdCaps(ph, a, b, 1.3), e) * head.a);
    }

    // ---- spit: thrown by each HA, falls on an arc ----
    for (int i = 0; i < 12; i++) {
        float fl = float(i);
        float born = (i < 4 ? -4.1 : (i < 8 ? -0.2 : 4.7)) + 0.5 + 0.6 * hash11(fl + 5.0);
        float age = f - born;
        if (age < 0.0 || age > 7.0 || i - 2 * (i / 2) == 1) continue;
        vec2 dir = normalize(vec2(hash11(fl * 7.0 + 1.0) - 0.35, -0.35 - 0.6 * hash11(fl * 3.0 + 2.0)));
        vec2 v0 = dir * (22.0 + 10.0 * hash11(fl + 9.0));
        vec2 sp = MC + vec2(8.0, 6.0) + dir * 105.0 + v0 * age + vec2(0.0, 1.1) * age * age;
        vec2 vel = v0 + vec2(0.0, 2.2) * age;
        vec2 sv = q - sp;
        vec2 vn = normalize(vel);
        float dsp = length(vec2(dot(sv, vn) / (1.0 + 0.05 * length(vel)), dot(sv, vec2(-vn.y, vn.x)))) - 5.0 * (1.0 - age / 7.0);
        lin = mix(lin, ink, fillAA(dsp - 1.3, e));
        lin = mix(lin, srgbToLinear(vec3(0.86, 0.94, 1.0)), fillAA(dsp, e));
    }

    // ---- speed lines rush inward, redrawn on twos ----
    float a = atan(uv.y, uv.x + 1e-5);
    float fi2 = floor(f / 1.6);
    float seg = floor(a * 90.0 / 6.2832);
    float hsl = hash11(seg + fi2 * 13.0);
    float inner = 0.30 + 0.30 * hash11(seg * 1.7 + fi2 * 5.0) - 0.10 * fract(f / 1.6) - 0.05 * h0;
    float wedge = 1.0 - abs(fract(a * 90.0 / 6.2832) - 0.5) * 2.0;
    float lineA = step(0.70, hsl) * smoothstep(inner, inner + 0.25, rr) * smoothstep(0.0, 0.5, wedge);
    lin = mix(lin, mix(vec3(1.0), vec3(0.02, 0.01, 0.04), step(0.85, hsl)), lineA);
    return lin;
}
