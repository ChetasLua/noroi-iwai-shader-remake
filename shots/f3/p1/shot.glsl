// f3 p1  CUTS: the sliced city (f3a), 45 f. Hits on f0, 18, 36. See ../RIG.md.
// On each hit a white slash crosses the frame. Every tower lets go on its own delay: its slab above the cut sticks,
// slips fast, then creeps in stick-slip jerks and lists about its own cut; later hits shove the earlier slabs on.
// Dust squirts out of each cut seam and falls, chips drop from the seams under gravity, the shock reaches the street
// two frames later: the dust bank heaves, rocks hop, lamp posts whip. Layers: bg (towers, sky, street), dust.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.28

const float PI = 3.14159265;
const vec2 PA = vec2(960.0, 257.5);   // cut A: the upper white scar in the art
const vec2 PB = vec2(960.0, 585.0);   // cut B: the lower scar
const vec2 PC = vec2(960.0, 455.0);   // cut C: a new one, crossing the other two
const vec3 DUST_L = vec3(0.643, 0.608, 0.588);
const vec3 DUST_D = vec3(0.33, 0.32, 0.32);

// seven towers across the frame: each gets its own share of the slip, its own delay and its own list
const float XB[6] = float[6](405.0, 585.0, 770.0, 1200.0, 1375.0, 1700.0);
const float XC[7] = float[7](200.0, 495.0, 680.0, 985.0, 1290.0, 1540.0, 1810.0);
const float MUL[7] = float[7](1.0, 0.78, 1.25, 0.9, 1.3, 0.75, 1.1);
const float DLY[7] = float[7](0.0, 1.3, 0.5, 0.2, 1.7, 0.8, 2.1);
const float TLT[7] = float[7](0.0045, -0.003, 0.006, -0.0025, 0.005, 0.004, -0.004);

void tower(float x, int k, out float mul, out float dly, out float tlt, out float xc) {
    int j = (3 * k) % 7;
    mul = MUL[j]; dly = DLY[j]; tlt = TLT[j]; xc = XC[0];
    for (int i = 0; i < 6; i++) {
        float w = smoothstep(XB[i] - 32.0, XB[i] + 32.0, x);
        int n = (i + 1 + 3 * k) % 7;
        mul = mix(mul, MUL[n], w); dly = mix(dly, DLY[n], w); tlt = mix(tlt, TLT[n], w); xc = mix(xc, XC[i + 1], w);
    }
}

float hitT(float f, float h, float tau) { return step(h, f) * exp(-max(f - h, 0.0) / tau); }
float cov(float d, float e) { return 1.0 - smoothstep(-e, e, d); }
float above(vec2 p, vec2 P, vec2 d) { return dot(p - P, vec2(d.y, -d.x)); }
float lineY(vec2 P, vec2 d, float x) { return P.y + (x - P.x) * d.y / d.x; }

// slip of a slab that let go `a` frames ago: sticks, slides out fast, then creeps in jerks
float slipT(float a) {
    if (a <= 0.0) return 0.0;
    float r = a / 6.5;
    float rat = floor(r) + smoothstep(0.7, 1.0, fract(r));
    // a hard jolt on the hit, then gravity takes it: an ease-in slide toward a steady slip, with small catches
    return 7.0 * (1.0 - exp(-a / 0.5)) + 1.45 * (a - 5.0 * (1.0 - exp(-a / 5.0))) + 1.4 * rat;
}
float shove(float a) { return a <= 0.0 ? 0.0 : 9.0 * (1.0 - exp(-a / 2.0)); }

// one cut: the picture above the line slides along it and lists about the tower's own point on the cut
vec2 cut(vec2 p, vec2 qx, vec2 P, vec2 d, float sgn, int k, float f, float h, float h2, float h3, out float slip) {
    float mul, dly, tlt, xc;
    tower(qx.x, k, mul, dly, tlt, xc);
    float a = f - h - dly;
    slip = mul * (slipT(a) + shove(f - h2 - dly) + shove(f - h3 - dly));
    float up = step(0.0, above(p, P, d));
    vec2 piv = vec2(xc, lineY(P, d, xc));
    float lean = tlt * min(slipT(a) / 22.0, 2.2) * (1.0 + 0.35 * jiggle(f, h + dly + 0.5, 2.0, 5.0));
    p = turn(p, piv, lean, up);
    return p + sgn * d * slip * up;
}

// the slash itself: a tapered blade of light along the cut, thick on the hit frame, a hairline afterwards
float slashP(vec2 q, vec2 P, vec2 d, float f, float h, float e, float pad) {
    if (f < h) return 0.0;
    float a = f - h;
    float u = dot(q - P, d) / 1040.0;
    float taper = clamp(1.0 - u * u, 0.0, 1.0);
    float w = (20.0 * exp(-a / 1.1) + 1.4) * (0.35 + 0.65 * taper) + pad;
    float dist = abs(above(q, P, d));
    return (1.0 - smoothstep(w - e, w + e, dist)) * (1.0 - smoothstep(1.2, 3.2, a));      // gone within 2-4 frames
}
float slash(vec2 q, vec2 P, vec2 d, float f, float h, float e) { return slashP(q, P, d, f, h, e, 0.0); }

float puffD(vec2 q, vec2 c, float r, float spin, float seed) {
    float d = length(q - c) - r * 0.72;
    for (int i = 0; i < 5; i++) {
        float an = spin + 6.2831853 * (float(i) + 0.37 * hash11(seed + float(i))) / 5.0;
        float rr = r * (0.42 + 0.22 * hash11(seed + 9.0 + float(i)));
        d = min(d, length(q - c - r * 0.62 * vec2(cos(an), sin(an))) - rr);
    }
    return d;
}

// dust bursting out of a cut seam on the hit: each cloud billows up and out, grows, then thins and breaks apart
vec3 seamDust(vec3 lin, vec2 q, vec2 P, vec2 d, float sgn, float f, float h, float seed, float e) {
    for (int i = 0; i < 9; i++) {
        float x0 = 150.0 + 207.0 * float(i) + 60.0 * (hash11(seed + float(i)) - 0.5);
        float a = f - h - 0.3 - 1.2 * hash11(seed + 20.0 + float(i));
        if (a <= 0.0 || a > 24.0) continue;
        vec3 r = hash32(vec2(seed + float(i), 3.0));
        vec2 s0 = vec2(x0, lineY(P, d, x0));
        vec2 v = normalize(vec2((r.x - 0.5) * 1.4, -1.0)) * (14.0 + 14.0 * r.y);
        vec2 c = s0 + v * 4.5 * (1.0 - exp(-a / 4.0)) + sgn * d * 22.0 * (1.0 - exp(-a / 6.0)) - vec2(0.0, 0.8 * a);
        float R = (16.0 + 20.0 * r.z) * (0.35 + 1.15 * (1.0 - exp(-a / 5.0)));
        float spl = 1.0 - exp(-a / 7.0);                        // the cloud splits into three as it ages
        float thin = smoothstep(8.0, 22.0, a);
        float dd = 1e9, dl = 1e9;
        for (int j = 0; j < 3; j++) {
            float an = 6.2831853 * (float(j) / 3.0 + r.x);
            vec2 cj = c + spl * R * 0.85 * vec2(cos(an), sin(an) * 0.7);
            float Rj = R * (0.78 - 0.12 * float(j) * spl);
            dd = min(dd, puffD(q, cj, Rj, 0.05 * a * (r.y - 0.5) + float(j), seed + 7.0 * float(i) + float(j)));
            dl = min(dl, puffD(q, cj + Rj * vec2(-0.13, -0.17), Rj * 0.86, 0.05 * a * (r.y - 0.5) + float(j), seed + 7.0 * float(i) + float(j)));
        }
        dd += thin * R * (0.35 + 0.9 * valueNoise(q * 0.035 + vec2(seed + float(i), 0.25 * a)));
        if (dd > 2.0) continue;
        vec3 org = paintLayer(L_BG, vec2(x0, lineY(P, d, x0) + 7.0), 2.0).rgb;       // only where the seam crosses a tower
        if (abs(luminance(org) - 0.085) < 0.05 && org.r > 2.0 * org.g) continue;
        float lit = cov(dl, e);
        lin = mix(lin, srgbToLinear(mix(DUST_D, DUST_L, lit)), cov(dd, e));
    }
    return lin;
}

// chips breaking off a seam: each falls on its own arc, tumbling
vec3 seamChips(vec3 lin, vec2 q, vec2 P, vec2 d, float f, float h, float seed, float e) {
    float a = f - h - 0.4;
    if (a <= 0.0 || a > 24.0) return lin;
    for (int L = 0; L < 2; L++) {
        float cw = 52.0 + 23.0 * float(L);
        float id = floor(q.x / cw);
        for (int n = -1; n <= 1; n++) {
            float ci = id + float(n);
            vec3 r = hash32(vec2(ci, seed + 5.0 * float(L)));
            if (r.y < 0.5) continue;
            float al = a - 3.0 * r.z;
            if (al <= 0.0) continue;
            float x0 = (ci + 0.2 + 0.6 * r.x) * cw;
            vec2 c = vec2(x0, lineY(P, d, x0)) + vec2((r.x - 0.5) * 9.0 * al, -5.0 * r.z * al + 0.85 * al * al);
            if (c.y > 930.0) continue;
            vec2 o = rot2(al * (r.z - 0.5) * 1.4 + r.x * 6.0) * (q - c);
            float sz = 3.5 + 7.0 * r.z * r.y;
            float dB = max(abs(o.x) - sz, abs(o.y) - sz * 0.55);
            lin = mix(lin, r.x > 0.6 ? srgbToLinear(vec3(0.93, 0.88, 0.84)) : (r.x < 0.18 ? srgbToLinear(vec3(0.78, 0.86, 0.90)) : vec3(0.012)), cov(dB, e));     // concrete, glass, shadow
        }
    }
    return lin;
}

// lamp post whipping about its foot
vec2 lamp(vec2 p, vec2 base, float hgt, float arm, float ang) {
    float w = max(boxMask(p, vec2(base.x - 15.0, base.y - hgt - 22.0), vec2(base.x + 17.0, base.y), 12.0),
                  boxMask(p, vec2(base.x - 15.0, base.y - hgt - 26.0), vec2(base.x + arm + 12.0, base.y - hgt + 16.0), 12.0));
    return sway(p, base, hgt, ang, w);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    vec2 dA = normalize(vec2(1920.0, -455.0));
    vec2 dB = normalize(vec2(1920.0, -430.0));
    vec2 dC = normalize(vec2(1920.0, 520.0));

    float h0 = hitT(f, 0.0, 2.6), h1 = hitT(f, 18.0, 2.6), h2 = hitT(f, 36.0, 2.6);
    float hit = h0 + h1 + h2;
    // the shock reaches the street two frames after each cut
    float shock = jiggle(f, 2.0, 3.2, 6.0) + jiggle(f, 20.0, 3.2, 6.0) + 1.3 * jiggle(f, 38.0, 3.2, 6.0);
    float heave = spring(f, 2.0, 1.2, 4.0) + spring(f, 20.0, 1.2, 4.0) + spring(f, 38.0, 1.2, 4.0);

    // ---- camera: hand-held from the street, tilting up the towers and pushing in; knocked on every hit ----
    float push = f / 45.0;
    float vh = mix(1000.0, 925.0, push) * (1.0 - 0.035 * hit);
    vec2 c = vec2(mix(960.0, 978.0, push), mix(552.0, 506.0, push * push * (3.0 - 2.0 * push)));
    c += vec2(3.0 * sin(f * 0.29 + 0.4) + 1.6 * sin(f * 0.77), 2.4 * sin(f * 0.23 + 1.0) + 1.4 * sin(f * 0.67));
    c += dA * 9.0 * h0 * cos(f * 2.3) + dB * 9.0 * h1 * cos((f - 18.0) * 2.3) + dC * 11.0 * h2 * cos((f - 36.0) * 2.3);
    c.y += 5.0 * shock;
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.004 * hit * sin(f * 1.9) + 0.0025 * sin(f * 0.21), e);
    q = clamp(q, vec2(0.5), REF_SIZE - 0.5);

    // ---- the street answers the shock: ground jolt, lamp posts whip (each on its own delay), rocks hop ----
    vec2 qs = q;
    qs.y += 3.5 * shock * smoothstep(900.0, 1000.0, q.y);
    for (int i = 0; i < 3; i++) {
        float hh = 18.0 * float(i) + 2.0;
        float amp = i == 2 ? 1.3 : 1.0;
        qs = lamp(qs, vec2(42.0, 1012.0), 335.0, 112.0, 0.030 * amp * jiggle(f, hh, 1.7, 3.2));
        qs = lamp(qs, vec2(445.0, 1022.0), 192.0, 78.0, -0.034 * amp * jiggle(f, hh + 0.6, 2.1, 3.6));
        qs = lamp(qs, vec2(1020.0, 1012.0), 148.0, 56.0, 0.038 * amp * jiggle(f, hh + 0.3, 2.5, 4.0));
        qs = lamp(qs, vec2(1422.0, 1012.0), 104.0, 40.0, -0.040 * amp * jiggle(f, hh + 0.9, 2.8, 4.2));
        qs = lamp(qs, vec2(1715.0, 1012.0), 88.0, 34.0, 0.040 * amp * jiggle(f, hh + 1.2, 3.0, 4.4));
        // rocks: thrown up, fall back, one small second bounce
        float a = f - hh - 0.4;
        if (a > 0.0) {
            float b1 = max(sin(PI * a / 5.0), 0.0) * step(a, 5.0) + 0.3 * max(sin(PI * (a - 5.0) / 2.6), 0.0) * step(5.0, a) * step(a, 7.6);
            float b2 = max(sin(PI * (a - 0.7) / 4.2), 0.0) * step(0.7, a) * step(a, 4.9) + 0.3 * max(sin(PI * (a - 4.9) / 2.2), 0.0) * step(4.9, a) * step(a, 7.1);
            qs = slide(qs, vec2(150.0, 955.0), vec2(125.0, 105.0), vec2(0.0, -11.0 * amp * b1));
            qs = slide(qs, vec2(337.0, 978.0), vec2(80.0, 62.0), vec2(2.0 * b2, -14.0 * amp * b2));
            qs = slide(qs, vec2(590.0, 968.0), vec2(95.0, 72.0), vec2(-2.0 * b1, -9.0 * amp * b1));
            qs = slide(qs, vec2(965.0, 968.0), vec2(82.0, 64.0), vec2(0.0, -13.0 * amp * b2));
            qs = slide(qs, vec2(1322.0, 978.0), vec2(70.0, 50.0), vec2(1.5 * b1, -10.0 * amp * b1));
        }
    }

    // ---- the cuts ----
    float sA, sB, sC;
    vec2 p = qs;
    p = cut(p, q, PC, dC, -1.0, 2, f, 36.0, 99.0, 99.0, sC);      // upper piece slides down-right
    p = cut(p, q, PB, dB, 1.0, 1, f, 18.0, 36.0, 99.0, sB);       // upper piece slides down-left
    p = cut(p, q, PA, dA, 1.0, 0, f, 0.0, 18.0, 36.0, sA);
    p = clamp(p, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, p, e).rgb;

    // a fresh cut glows red under the slab that moved, like the cuts drawn in the art
    float towers = smoothstep(0.02, 0.10, abs(luminance(lin) - 0.085)) * (1.0 - smoothstep(820.0, 900.0, q.y));     // not on the flat red sky
    vec3 red = srgbToLinear(vec3(0.95, 0.08, 0.05));
    float gC = above(q, PC, dC), gB = above(q, PB, dB), gA = above(q, PA, dA);
    lin = mix(lin, red, towers * 0.85 * (1.0 - smoothstep(0.0, 0.35 * sC + 0.01, -gC)) * step(gC, 0.0) * step(0.5, sC));
    lin = mix(lin, red, towers * 0.6 * (1.0 - smoothstep(0.0, 0.22 * sB + 0.01, -gB)) * step(gB, 0.0) * step(0.5, sB));
    lin = mix(lin, red, towers * 0.6 * (1.0 - smoothstep(0.0, 0.18 * sA + 0.01, -gA)) * step(gA, 0.0) * step(0.5, sA));

    // ---- dust and chips from the seams ----
    lin = seamDust(lin, q, PA, dA, -1.0, f, 0.0, 100.0, e);
    lin = seamDust(lin, q, PB, dB, -1.0, f, 18.0, 300.0, e);
    lin = seamDust(lin, q, PC, dC, 1.0, f, 36.0, 500.0, e);
    lin = seamChips(lin, q, PA, dA, f, 0.0, 11.0, e);
    lin = seamChips(lin, q, PB, dB, f, 18.0, 23.0, e);
    lin = seamChips(lin, q, PC, dC, f, 36.0, 37.0, e);

    // ---- street dust: a far bank that climbs behind, and the drawn bank rolling and heaving on each shock ----
    float swell = 0.05 * push + 0.15 * heave + 0.05 * (f > 38.0 ? spring(f, 38.0, 1.2, 4.0) : 0.0);
    vec2 wob = vec2(fbm(q * 0.006 + vec2(0.0, t * 0.9), 3), fbm(q * 0.006 + vec2(7.3, t * 0.9), 3));
    vec2 wob2 = vec2(fbm(q * 0.017 + vec2(3.0, t * 1.5), 2), fbm(q * 0.017 + vec2(9.1, t * 1.5), 2));
    vec2 pf = qs + 9.0 * wob;
    pf.x = pf.x * 0.80 + 330.0 + 14.0 * t;
    pf.y = 1010.0 + (pf.y - 1010.0) / (1.32 + 2.6 * swell);
    pf.x = REF_SIZE.x - abs(mod(pf.x, 2.0 * REF_SIZE.x) - REF_SIZE.x);
    vec4 far = paintLayer(L_DUST, pf, e);
    far.rgb *= 0.50;
    far.a *= smoothstep(0.02, 0.2, swell) * step(q.y, 1004.0);
    lin = over(lin, far);

    float hgt = 1.0 - smoothstep(760.0, 1010.0, q.y);
    vec2 pd = qs + (2.0 + 9.0 * hgt) * wob + 4.0 * hgt * wob2;
    pd.x -= 4.0 * t * hgt;
    pd.x += 10.0 * shock * hgt * sin(q.x * 0.011 + 1.0) + 26.0 * heave * hgt * sin(q.y * 0.018 + q.x * 0.004 + f * 0.35);   // the bank rolls after each hit
    pd.y = 1010.0 + (pd.y - 1010.0) / (1.0 + swell * step(q.y, 1010.0));
    lin = over(lin, paintLayer(L_DUST, pd, e));

    // ---- slashes ----
    float sl = max(slash(q, PA, dA, f, 0.0, e), max(slash(q, PB, dB, f, 18.0, e), slash(q, PC, dC, f, 36.0, e)));
    // hit frame: ONE frame of hard black-and-white, the slash drawn on it with a black edge; then straight back to colour
    float imp = 0.0;
    for (int k = 0; k < 3; k++) { float hh = 18.0 * float(k); imp += step(hh, f) * (1.0 - step(hh + 0.8, f)); }
    lin = mix(lin, vec3(smoothstep(0.15, 0.19, luminance(lin))), imp);
    float slw = max(slashP(q, PA, dA, f, 0.0, e, 3.0), max(slashP(q, PB, dB, f, 18.0, e, 3.0), slashP(q, PC, dC, f, 36.0, e, 3.0)));
    lin = mix(lin, vec3(0.0), clamp(slw - sl, 0.0, 1.0) * imp);
    lin = mix(lin, vec3(1.0, 0.97, 0.93), sl);
    lin += srgbToLinear(vec3(0.9, 0.05, 0.04)) * 0.05 * hit * (1.0 - imp);
    return lin;
}
