// d2 p1  NOBARA, RIGGED (see ../RIG.md). She lifts her nails out of her open hand, rears back over the rear leg
// (f0-16), drives off it and brings the hammer down across her body onto the nail heads on f18, and holds the
// follow-through while the five nails streak away in blue fire (f18-35). Feet stay planted: the legs are solved
// from the moving pelvis to the fixed ankles.
#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.26

const vec2 WAIST = vec2(470.0, 522.0), NECK = vec2(478.0, 300.0);
const vec2 S0 = vec2(388.0, 308.0), E0 = vec2(290.0, 212.0), WR0 = vec2(322.0, 150.0), HH0 = vec2(462.0, 68.0);
const vec2 SF0 = vec2(572.0, 345.0), EF0 = vec2(705.0, 347.0), WF0 = vec2(858.0, 352.0), PALM0 = vec2(905.0, 350.0);
const vec2 HB0 = vec2(405.0, 640.0), KB0 = vec2(222.0, 802.0), AB0 = vec2(118.0, 958.0);
const vec2 HF0 = vec2(520.0, 640.0), KF0 = vec2(748.0, 792.0), AF0 = vec2(952.0, 960.0);
const vec3 SKIN = vec3(0.973, 0.812, 0.733), LASH = vec3(0.10, 0.07, 0.06);
const float HIT_F = 18.0;

vec2 clampC(vec2 c, float vh, float m) {
    vec2 h = 0.5 * vec2(vh * 16.0 / 9.0, vh) + m;
    return clamp(c, min(h, 0.5 * REF_SIZE), max(REF_SIZE - h, 0.5 * REF_SIZE));
}
vec2 rF(vec2 P, vec2 piv, float a) { return piv + rot2(a) * (P - piv); }          // pose a point (forward)

// ---------------------------------------------------------------- acting curves (f = frame, fractional) ---------
const float STOP = 0.55;                                    // hit-stop: the body holds the contact pose this long
const float LAUNCH = HIT_F + STOP;                           // the nails leave when the hold lets go
float hs(float f) { return f - clamp(f - HIT_F, 0.0, STOP); }
float strikeA(float f) {                                    // the hammer arm's swing: whips into the hit, is braked by it
    float x = clamp((f - 16.5) / 1.5, 0.0, 1.0);
    return 0.66 * x * x + 0.34 * (1.0 - exp(-max(f - HIT_F, 0.0) / 2.0));
}
vec2 pel(float f) {                                         // pelvis: back and down over the rear leg (it keeps coiling to f16.4), the lunge, the slow recovery
    f = hs(f);
    float px = 8.0 - 34.0 * ramp(f, 0.0, 10.0) - 20.0 * ramp(f, 9.0, 16.4) + 83.0 * snap(f, 16.0, 5.0) - 30.0 * ramp(f, 21.0, 34.5);
    float py = 15.0 * ramp(f, 0.0, 10.0) + 11.0 * ramp(f, 9.5, 16.3) - 4.0 * ramp(f, 16.2, 18.2) + 5.0 * jiggle(f, 18.0, 2.4, 7.0) + 8.0 * bump(f, 18.6, 7.0) - 14.0 * ramp(f, 22.0, 35.0);
    return vec2(px, py);
}
float lean(float f) {                                       // chest about the waist, a beat behind the hips
    f = hs(f);
    return 0.03 - 0.12 * ramp(f, 0.5, 10.5) - 0.07 * ramp(f, 10.0, 16.6) + 0.33 * snap(f, 16.8, 5.5) + 0.035 * jiggle(f, 18.5, 2.0, 7.0) - 0.11 * ramp(f, 22.0, 35.0);
}
float breath(float f) { return sin(f * 0.42) * (0.35 + 0.65 * ramp(f, 20.0, 24.0)); }
float aS(float f) { f = hs(f); return 0.30 - 0.52 * ramp(f, 0.5, 11.0) - 0.24 * ramp(f, 10.0, 16.5) + 3.392 * strikeA(f) + 0.10 * jiggle(f, 19.5, 1.8, 6.0) - 0.16 * ramp(f, 23.0, 35.0) + 0.012 * sin(f * 2.9) * ramp(f, 9.0, 13.0) * (1.0 - step(16.4, f)); }
float aE(float f) { f = hs(f); return 0.30 * ramp(f, 0.5, 11.0) + 0.18 * ramp(f, 11.0, 16.4) - 1.40 * ramp(f, 16.9, 18.0) - 0.20 * ramp(f, 18.0, 19.6) + 0.12 * ramp(f, 19.6, 25.0) + 0.10 * ramp(f, 25.0, 35.0) + 0.09 * jiggle(f, 19.6, 2.0, 6.0); }
float aW(float f) { f = hs(f); return -0.25 * ramp(f, 2.0, 12.0) - 0.12 * ramp(f, 12.0, 16.3) - 0.08 * ramp(f, 16.4, 17.4) + 0.55 * ramp(f, 17.6, 18.5) - 0.70 * ramp(f, 18.8, 21.5) + 0.16 * jiggle(f, 20.5, 2.3, 5.5) + 0.16 * ramp(f, 24.0, 34.0); }
// the open hand: held out under the nails, thrown forward with the lunge, knocked by the blow, then it sinks and relaxes
float aSF(float f) { f = hs(f); return 0.08 * ramp(f, 0.0, 10.0) + 0.05 * ramp(f, 10.0, 16.6) - 0.33 * snap(f, 16.6, 5.0) + 0.07 * jiggle(f, 18.0, 2.6, 6.0) + 0.15 * ramp(f, 22.5, 36.0); }
float aEF(float f) { f = hs(f); return 0.10 - 0.14 * ramp(f, 0.0, 9.0) + 0.16 * bump(f, 15.0, 3.2) - 0.10 * jiggle(f, 18.0, 2.2, 5.0) + 0.08 * ramp(f, 24.0, 35.0); }
float aWF(float f) { f = hs(f); return -0.10 + 0.14 * ramp(f, 1.0, 8.0) + 0.08 * bump(f, 9.5, 6.5) - 0.22 * bump(f, 17.6, 4.0) + 0.06 * jiggle(f, 19.0, 3.0, 6.0) + 0.13 * ramp(f, 23.0, 34.0); }
float spreadF(float f) { f = hs(f); return 0.84 + 0.16 * ramp(f, 0.5, 7.0) - 0.09 * bump(f, 9.5, 6.0) + 0.02 * sin(f * 3.3) * ramp(f, 8.0, 12.0) * (1.0 - step(18.0, f)) + 0.10 * bump(f, 17.5, 5.0) - 0.12 * ramp(f, 22.0, 34.0); }
float aHead(float f) {                                      // the head keeps the eyes on the nails: it counters the chest, late; chin tucks in the coil
    return -0.50 * lean(f - 1.6) + 0.02 + 0.06 * ramp(f, 11.0, 16.4) * (1.0 - ramp(f, 16.6, 17.6)) + 0.09 * bump(f, 17.2, 4.5) - 0.07 * ramp(f, 20.5, 25.0) - 0.03 * ramp(f, 26.0, 34.0) + 0.02 * sin(f * 0.37 + 1.0);
}
float headWorld(float f) { return lean(f) + aHead(f); }

vec2 shO(float f) {                                         // the hammer shoulder: hiked up and back in the wind-up, rolled forward and down by the blow, then it breathes
    f = hs(f);
    return vec2(-9.0, -12.0) * ramp(f, 2.0, 15.5) * (1.0 - ramp(f, 16.4, 17.4)) + vec2(17.0, 15.0) * ramp(f, 16.8, 18.3) + vec2(-3.0, 4.0) * jiggle(f, 18.3, 2.2, 6.0) + vec2(0.0, -3.5) * breath(f) * ramp(f, 20.0, 24.0);
}
vec2 torsoF(vec2 P, float f) { return rF(P, WAIST, lean(f)) + pel(f); }
vec2 torsoI(vec2 q, float f) { return turn(q - pel(f), WAIST, lean(f), 1.0); }
vec2 hamHeadF(float f) { vec2 X = rF(HH0, WR0, aW(f)); X = rF(X, E0, aE(f)); X = rF(X, S0, aS(f)) + shO(f); return torsoF(X, f); }
vec2 palmF(float f) { vec2 X = rF(PALM0, WF0, aWF(f)); X = rF(X, EF0, aEF(f)); X = rF(X, SF0, aSF(f)); return torsoF(X, f); }

// forearm + fist + hammer, and the upper arm: source positions at frame f
void armI(vec2 q, float f, out vec2 pU, out vec2 pFa) {
    pU = turn(torsoI(q, f) - shO(f), S0, aS(f), 1.0);
    pFa = turn(pU, E0, aE(f), 1.0);
    pFa = bend(pFa, WR0, vec2(0.41, -0.91), aW(f), 26.0);
}

// The upper sleeve once the arm has come over: the art only has it raised (its bag hangs the wrong way when turned),
// so it is drawn: a tube from shoulder to elbow in the uniform's three flat tones, belly down, ink outline.
vec4 sleeve(vec2 pU, float e) {
    vec2 u0 = normalize(E0 - S0);
    vec2 n0 = vec2(-u0.y, u0.x);
    float L = length(E0 - S0);
    vec2 d = pU - S0;
    float a = dot(d, u0), s = dot(d, n0);
    float t = clamp(a / L, 0.0, 1.0);
    float cy = 9.0 * sin(3.14159 * t);
    float r = mix(41.0, 44.0, t) + 3.0 * sin(3.14159 * t);
    float dist = length(vec2(a - t * L, s - cy)) - r;
    float sn = (s - cy) / r;
    float px = 1.5 * e / r;
    float zig = abs(fract(t * 2.3 + 0.15) - 0.5) * 2.0;
    vec3 col = vec3(0.2, 0.204, 0.376);
    col = mix(col, vec3(0.15, 0.165, 0.286), smoothstep(-px, px, sn - (0.34 + 0.30 * zig)));
    float w1 = max(t - 0.22, 0.0) * 0.30;
    col = mix(col, vec3(0.063, 0.086, 0.125), (1.0 - smoothstep(w1 - px, w1 + px, abs(sn - (-0.42 + 0.55 * (t - 0.22))))) * step(0.22, t) * step(a, L + 10.0));
    float w2 = max(0.62 - t, 0.0) * 0.22;
    col = mix(col, vec3(0.063, 0.086, 0.125), (1.0 - smoothstep(w2 - px, w2 + px, abs(sn - (0.62 - 0.5 * t)))) * step(t, 0.62) * step(-6.0, a));
    return celShape(dist, col, vec3(0.03, 0.035, 0.06), 2.6, e);
}

// A leg from the moved hip H to its planted ankle: two bones of fixed length, knee on the side it has in the art.
// Below the ankle nothing moves at all (the shoe is on the ground).
vec2 legI(vec2 q, vec2 H0, vec2 K0, vec2 A0, vec2 H, float side) {
    float l1 = length(K0 - H0), l2 = length(A0 - K0);
    vec2 D = A0 - H;
    float dist = max(length(D), 1.0);
    // most of a change in hip-to-ankle distance is the knee coming toward us (the leg foreshortens), the rest bends it sideways
    float sc = clamp(mix(1.0, dist / length(A0 - H0), 0.75), 0.88, 1.10);
    sc = max(sc, dist / (l1 + l2 - 0.3));
    l1 *= sc; l2 *= sc;
    float a = (l1 * l1 - l2 * l2 + dist * dist) / (2.0 * dist);
    float h = sqrt(max(l1 * l1 - a * a, 0.0));
    vec2 u = D / dist;
    vec2 K = H + u * a + vec2(-u.y, u.x) * side * h;
    vec2 ut = normalize(K - H), ut0 = normalize(K0 - H0);
    vec2 v = q - H;
    vec2 pt = H0 + ut0 * dot(v, ut) / sc + vec2(-ut0.y, ut0.x) * dot(v, vec2(-ut.y, ut.x));
    vec2 us = normalize(K - A0), us0 = normalize(K0 - A0);
    v = q - A0;
    vec2 ps = A0 + us0 * dot(v, us) / sc + vec2(-us0.y, us0.x) * dot(v, vec2(-us.y, us.x));
    float s = dot(q - K, normalize(normalize(A0 - K) - normalize(H - K)));
    vec2 p = mix(pt, ps, smoothstep(-45.0, 45.0, s));
    return mix(p, q, smoothstep(A0.y - 40.0, A0.y - 8.0, q.y));
}

// a nail drawn in the art's steel: tapered shaft, flat head. local x runs along the nail, the head is at -45.
vec4 nailShape(vec2 l, float e) {
    l /= 1.3;
    float taper = mix(4.4, 0.5, smoothstep(-40.0, 47.0, l.x));
    float d = sdSegment(l, vec2(-40.0, 0.0), vec2(47.0, 0.0)) - taper;
    d = min(d, sdBox(l - vec2(-43.5, 0.0), vec2(2.6, 10.5)) - 1.6);
    vec3 fill = l.y < -0.6 ? vec3(0.30, 0.38, 0.47) : vec3(0.06, 0.08, 0.14);
    return vec4(celShape(d, fill, vec3(0.012, 0.02, 0.05), 1.3, e / 1.3).rgb, d * 1.3);
}

const vec2 ND[5] = vec2[5](vec2(1750.0, 92.0), vec2(1770.0, 250.0), vec2(1757.0, 407.0), vec2(1657.0, 560.0), vec2(1507.0, 700.0));
const float NS[5] = float[5](-0.226, -0.139, 0.0, 0.130, 0.300);          // slope of each nail in the art
const float NT[5] = float[5](4.3, 3.6, 3.1, 3.9, 4.7);                    // how quickly each one gets away
const float NV[5] = float[5](50.0, 64.0, 78.0, 56.0, 44.0);               // and the speed it keeps: none of them ever stops
const vec2 SPLIT[6] = vec2[6](vec2(0.0, -1.0e4), vec2(-0.1968, 509.1), vec2(-0.0354, 390.4), vec2(0.1159, 290.5), vec2(0.3317, 118.4), vec2(0.0, 1.0e4));

vec3 shot(vec2 fragCoord, float t, float f) {
    float hit = step(HIT_F, f);
    float hf = f - HIT_F;
    float charge = ramp(f, 1.0, 15.0) * (1.0 - hit);
    vec3 blue = srgbToLinear(vec3(0.16, 0.62, 1.00));
    vec3 cyan = srgbToLinear(vec3(0.45, 0.90, 1.00));
    vec2 HIT = hamHeadF(HIT_F);
    float hitN = step(LAUNCH, f);
    float hn = max(f - LAUNCH, 0.0);

    // ---- camera: creep in on the wind-up, thrown back and shaken by the blow, then it leans after the nails ----
    float u1 = ramp(f, 0.0, 15.0);
    vec2 c = mix(vec2(940.0, 556.0), vec2(800.0, 478.0), u1);
    float vh = mix(1050.0, 900.0, u1);
    float back = snap(f, 16.4, 4.5);
    c = mix(c, vec2(968.0, 540.0), back);
    vh = mix(vh, 1022.0, back);
    float drift = ramp(f, 20.0, 36.0);
    c += vec2(64.0, -8.0) * drift;
    vh -= 84.0 * drift;
    vh *= 1.0 - 0.035 * hit * exp(-hf / 2.2);
    c += 3.0 * vec2(fbm(vec2(f * 0.11, 3.0), 2), fbm(vec2(7.0, f * 0.13), 2));
    c += 15.0 * hit * exp(-hf / 3.2) * vec2(sin(f * 2.3), cos(f * 3.1));
    float roll = 0.012 * hit * exp(-hf / 3.0) * sin(f * 2.0);
    c = clampC(c, vh, 14.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    // ---- nails after the blow: where each one is ----
    vec2 NP[5];
    for (int i = 0; i < 5; i++) {
        vec2 dir = normalize(vec2(1.0, NS[i]));
        float A = (ND[i].x - HIT.x) / dir.x;
        vec2 start = ND[i] - dir * A;
        vec2 from = HIT + vec2(0.0, (float(i) - 2.0) * 21.0);
        NP[i] = ND[i] - dir * (A * exp(-hn / NT[i]) - NV[i] * hn) + (from - start) * exp(-hn / 1.3);
    }

    // ---- forest: canopy stirs, the blow sends a ring through it and lays the grass over ----
    vec2 qb = q;
    float gust = hit * exp(-max(hf - 1.0, 0.0) / 7.0) * (1.0 - exp(-hf / 1.5));
    qb.x -= (1.6 + 5.0 * gust) * fbm(q * 0.006 + vec2(f * 0.05, 0.0), 2) * (1.0 - smoothstep(520.0, 640.0, q.y));
    qb.x -= 9.0 * gust * (0.6 + 0.4 * sin(q.x * 0.02 + f * 1.1)) * clamp((792.0 - q.y) / 90.0, 0.0, 1.0) * step(q.y, 792.0) * smoothstep(640.0, 700.0, q.y);
    vec2 dh = q - HIT;
    float rh = length(dh);
    float ring = hit * exp(-hf / 4.0) * exp(-pow((rh - 70.0 - 150.0 * hf) / 70.0, 2.0));
    qb -= 16.0 * ring * dh / max(rh, 1.0);
    float wake = 0.0;                                           // the nails drag the leaves they pass
    for (int i = 0; i < 5; i++) { vec2 dn = q - NP[i]; wake += hitN * exp(-dot(dn, dn) / 70000.0); }
    qb += vec2(-13.0, 5.0 * sin(q.x * 0.05 + f * 2.0)) * min(wake, 1.0) * (0.6 + 0.4 * fbm(q * 0.02 + vec2(f * 0.3, 0.0), 2));
    vec3 lin = paintLayer(L_BG, clamp(qb, vec2(0.5), REF_SIZE - 0.5), e).rgb;
    float light = charge * (0.75 + 0.25 * sin(f * 2.7)) * exp(-rh * rh / 150000.0);
    light += 0.34 * wake;
    light += 0.65 * hit * exp(-hf / 2.5) * exp(-rh * rh / 520000.0);
    lin *= 1.0 - 0.30 * charge;
    lin *= 1.0 + 2.2 * light;
    lin += blue * 0.10 * light;
    lin += vec3(0.5, 0.8, 1.0) * 0.10 * ring;
    // the flash throws her shadow long to the left; it shrinks back as the light dies
    float shp = hit * exp(-hf / 2.6);
    vec2 sd = (q - vec2(430.0 - 230.0 * shp, 994.0)) / vec2(360.0 + 260.0 * shp, 30.0 + 8.0 * shp);
    lin *= 1.0 - 0.58 * shp * (1.0 - smoothstep(0.55, 1.0, length(sd)));

    // ---- nails after the blow: each on its own line and speed, flame trailing and whipping behind it ----
    if (hitN > 0.5) {
        for (int i = 0; i < 5; i++) {
            vec2 dir = normalize(vec2(1.0, NS[i]));
            vec2 nrm = vec2(-dir.y, dir.x);
            vec2 from = HIT + vec2(0.0, (float(i) - 2.0) * 21.0);
            vec2 rel = q - NP[i];
            rel = rot2(0.07 * sin(hn * 1.1 + float(i) * 2.3) * exp(-max(-dot(rel, dir), 0.0) / 200.0)) * rel;    // each nail yaws a little as it flies
            float along = -dot(rel, dir);
            float lat = dot(rel, nrm);
            float gone = length(NP[i] - from);
            float tailW = smoothstep(90.0, 520.0, along);
            float st = 1.0 + 1.1 * exp(-hn / 2.4) + 0.5 * ramp(hn, 3.0, 9.0);                  // the flame stretches ...
            float thin = 1.0 + 1.8 * ramp(hn, 3.5, 10.0) * tailW;                              // ... then thins ...
            float wob = fbm(vec2(along * 0.011 - f * 0.34, float(i) * 9.1), 3);
            vec2 ps = ND[i] - dir * (along > 0.0 ? along / st : along) + nrm * (lat * thin - 11.0 * wob * tailW * (1.0 + 2.0 * exp(-hn / 3.0)));
            float reg = step(SPLIT[i].x * ps.x + SPLIT[i].y, ps.y) * step(ps.y, SPLIT[i + 1].x * ps.x + SPLIT[i + 1].y);
            float show = reg * (1.0 - smoothstep(gone - 60.0, gone + 10.0, along));
            float bk = 0.5 + fbm(vec2(along * 0.013 - f * 0.22, lat * 0.06 + 0.5 * wob + float(i) * 7.3 + 2.0), 2) + 0.5 * smoothstep(150.0, 800.0, along);
            float thr = mix(1.7, 0.0, ramp(hn, 4.0, 11.5));                                    // ... and breaks up from the far end
            show *= 1.0 - smoothstep(60.0, 200.0, along) * smoothstep(thr - 0.2, thr, bk);
            vec4 nl = paintLayer(L_NAILS, ps, e);
            float dN = max(layerDist(L_NAILS, ps), 0.0);
            float flick = 0.78 + 0.22 * sin(f * 1.6 + along * 0.03 + float(i));
            lin += blue * show * flick * (0.50 * exp(-dN / 24.0) + 0.45 * exp(-dN / 6.0)) * (1.0 - nl.a);
            nl.rgb += cyan * 0.32 * exp(-hn / 3.5) * smoothstep(0.05, 0.3, nl.b);
            lin = over(lin, vec4(nl.rgb, nl.a * show));
            // embers left hanging in the air along each path: they drift on slowly, rise, twinkle and go out
            float A = (ND[i].x - HIT.x) / dir.x;
            float aw = dot(q - ND[i], dir) + A;
            float lw = dot(q - ND[i], nrm);
            vec2 g = vec2(aw - hn * 2.5, lw + 1.6 * hn + 6.0 * wob) / vec2(52.0, 15.0);
            vec2 id = floor(g);
            float hv = hash12(id + float(i) * 17.0);
            vec2 sp = (fract(g) - 0.5) * vec2(52.0, 15.0) - (hash22(id + 3.0) - 0.5) * vec2(30.0, 8.0);
            float spark = step(0.78, hv) * exp(-dot(sp, sp) / (5.0 + 14.0 * hv)) * smoothstep(40.0, 120.0, aw) * (1.0 - smoothstep(gone - 70.0, gone - 20.0, aw)) * (1.0 - smoothstep(24.0, 44.0 + 2.0 * hn, abs(lw)));
            lin += cyan * 1.3 * spark * (0.55 + 0.45 * sin(f * 1.7 + hv * 40.0)) * (1.0 - 0.8 * ramp(hn, 9.0, 17.0));
        }
    }

    // ---- the body ----
    float ln = lean(f);
    vec2 pl = pel(f);
    float tilt = 0.3 * ln;
    vec2 pT = torsoI(q, f);
    float br = breath(f);
    vec2 pTs = stretch(pT, vec2(470.0, 440.0), vec2(1.0 + 0.020 * br, 1.0 + 0.013 * br), 1.0 - smoothstep(470.0, 520.0, pT.y));
    float tailA = 1.5 * (lean(f - 3.0) - ln) + 0.05 * jiggle(f, 19.0, 2.0, 5.0) + 0.06 * jiggle(f, 21.0, 1.1, 3.0);
    pTs = sway(pTs, vec2(556.0, 440.0), 75.0, tailA, boxMask(pTs, vec2(536.0, 442.0), vec2(612.0, 516.0), 18.0));
    vec4 torso = paintLayer(L_TORSO, pTs, e);
    torso.rgb = mix(torso.rgb, srgbToLinear(vec3(0.74, 0.55, 0.46)), paintLayer(L_HEAD, pTs, e).a * (1.0 - smoothstep(318.0, 330.0, pTs.y)));

    vec2 pP = turn(q - pl, WAIST, tilt, 1.0);
    float lag = mix(5.0, 3.0, smoothstep(380.0, 560.0, pP.x));
    float skA = 0.0034 * (pl.x - pel(f - lag).x) + 0.055 * jiggle(f, 19.0 + 0.3 * lag, 1.5, 4.5) + 0.06 * jiggle(f, 20.5 + 0.4 * lag, 0.8, 2.4) + 0.010 * fbm(vec2(f * 0.35, pP.x * 0.01), 2) * (0.4 + charge);
    float skF = 1.0 + 0.010 * clamp(pl.y - pel(f - 3.0).y, -4.0, 4.0);
    vec2 pSk = sway(pP, vec2(470.0, 535.0), 320.0, skA, smoothstep(545.0, 610.0, pP.y));
    pSk = stretch(pSk, vec2(470.0, 545.0), vec2(skF, 1.0), smoothstep(560.0, 700.0, pSk.y));
    vec4 skirt = paintLayer(L_PELVIS, pSk, e);

    vec4 legb = paintLayer(L_LEGB, legI(q, HB0, KB0, AB0, rF(HB0, WAIST, tilt) + pl, 1.0), e);
    vec4 legf = paintLayer(L_LEGF, legI(q, HF0, KF0, AF0, rF(HF0, WAIST, tilt) + pl, -1.0), e);

    // open hand
    vec2 pA = turn(pT, SF0, aSF(f), 1.0);
    pA = bend(pA, EF0, vec2(1.0, 0.02), aEF(f), 70.0);
    pA = bend(pA, WF0, vec2(1.0, 0.0), aWF(f), 26.0);
    pA = stretch(pA, PALM0, vec2(spreadF(f)), smoothstep(26.0, 64.0, length(pA - PALM0)));
    vec4 armf = paintLayer(L_ARMF, pA, e);

    // head: neck, then hair late, then the face
    float hw = headWorld(f);
    vec2 pH = bend(pT, vec2(486.0, 292.0), vec2(0.35, -1.0), aHead(f), 34.0);
    float flut = fbm(vec2(f * 0.5, pH.y * 0.02), 2) * (0.25 + 0.75 * max(charge, gust));
    float hA1 = 1.7 * (headWorld(f - 3.0) - hw) + 0.0042 * (pl.x - pel(f - 3.0).x) + 0.022 * flut + 0.05 * jiggle(f, 19.5, 1.9, 4.5) + 0.09 * jiggle(f, 21.0, 1.0, 2.8);
    float hA2 = 2.3 * (headWorld(f - 4.5) - hw) + 0.0060 * (pl.x - pel(f - 4.5).x) + 0.035 * flut + 0.08 * jiggle(f, 20.0, 1.6, 4.0) + 0.13 * jiggle(f, 21.6, 0.9, 2.6);
    pH = sway(pH, vec2(500.0, 150.0), 190.0, hA1, (1.0 - smoothstep(452.0, 505.0, pH.x)) * smoothstep(140.0, 215.0, pH.y));
    pH = sway(pH, vec2(612.0, 172.0), 125.0, hA2, smoothstep(596.0, 620.0, pH.x) * smoothstep(168.0, 215.0, pH.y));
    float jo = 0.50 + 0.06 * sin(f * 1.9) * ramp(f, 9.0, 12.0) + 0.80 * snap(f, 16.3, 3.5) - 0.42 * ramp(f, 22.5, 27.0) + 0.10 * sin(f * 0.84) * ramp(f, 26.0, 28.0);
    pH = jaw(pH, vec2(547.0, 277.0), vec2(24.0, 25.0), jo);
    vec2 look = vec2(-1.2 + 3.4 * ramp(f, 18.3, 20.5), 0.6 - 0.9 * ramp(f, 18.3, 20.5));
    pH = slide(pH, vec2(524.0, 215.0), vec2(13.0, 10.0), look);
    pH = slide(pH, vec2(581.0, 229.0), vec2(9.0, 9.0), look * 0.8);
    vec4 head = paintLayer(L_HEAD, pH, e);
    float lid = 1.0 - 0.9 * bump(f, 27.6, 4.4);
    head.rgb = eyelid(head.rgb, pH, vec2(523.0, 215.0), vec2(18.0, 11.0), 0.12, lid, SKIN, LASH, e);
    head.rgb = eyelid(head.rgb, pH, vec2(581.0, 229.5), vec2(11.0, 10.5), 0.25, lid, SKIN, LASH, e);

    torso.a *= 1.0 - paintLayer(L_HEAD, pTs, e).a * (1.0 - head.a) * (1.0 - smoothstep(318.0, 334.0, pTs.y));

    // hammer arm; during the swing, earlier positions of the forearm and hammer are left behind as a smear
    vec2 pU, pFa;
    armI(q, f, pU, pFa);
    vec4 uarm = paintLayer(L_UARM, pU, e);
    vec4 farm = paintLayer(L_FARM, pFa, e);
    float front = step(16.6, f);
    float sweep = step(16.7, f) * (1.0 - step(19.7, f));
    float drawn = smoothstep(16.7, 17.5, f);                    // traced raised sleeve -> drawn lowered sleeve, inside the smear
    vec4 slv = sleeve(pU, e);
    uarm = vec4(mix(uarm.rgb, slv.rgb, drawn), mix(uarm.a, slv.a, drawn));
    farm.a *= mix(1.0, smoothstep(-2.0, 22.0, dot(pFa - vec2(232.0, 224.0), vec2(-0.227, -0.974))), drawn);
    vec4 arm = vec4(mix(uarm.rgb, farm.rgb, mix(1.0 - uarm.a, farm.a, drawn)), max(farm.a, uarm.a));
    arm.a = max(arm.a, 0.0);
    float overHead = step(17.0, f) * (1.0 - step(18.9, f));

    // the energy lights her
    vec3 tint = blue * (0.30 * light);
    float dimF = 1.0 - 0.16 * charge;
    vec3 fig = lin;
    fig = mix(fig, arm.rgb, arm.a * (1.0 - front));
    fig = over(fig, legb);
    fig = over(fig, legf);
    fig = over(fig, torso);
    fig = over(fig, skirt);
    fig = over(fig, armf);
    fig = mix(fig, arm.rgb, arm.a * front * (1.0 - overHead));
    fig = over(fig, head);
    fig = mix(fig, arm.rgb, arm.a * front * overHead);
    float figA = max(max(max(arm.a, legb.a), max(legf.a, torso.a)), max(max(skirt.a, armf.a), head.a));
    fig = mix(lin, fig * dimF + tint, figA);
    lin = mix(lin, fig, step(0.001, figA));

    // dust: a scuff where the rear foot pushes off, then a bank of it where the front foot takes the lunge
    for (int i = 0; i < 6; i++) {
        float k = float(i < 4 ? i : i - 4);
        float df = i < 4 ? f - 17.2 - 0.5 * k : f - 16.2 - 0.6 * k;
        if (df > 0.0 && df < 14.0) {
            vec2 cp = i < 4 ? vec2(1010.0 + 30.0 * k + (9.0 + 3.0 * k) * df, 1000.0 - (4.0 + 2.6 * k) * df + 0.17 * df * df - 7.0 * k)
                            : vec2(84.0 - 26.0 * k - (7.0 + 3.0 * k) * df, 1000.0 - (3.5 + 2.0 * k) * df + 0.16 * df * df);
            float rr = (i < 4 ? 24.0 + 8.0 * k : 17.0 + 6.0 * k) * (1.0 - exp(-df / 2.0)) * (1.0 - smoothstep(7.0, 14.0, df));
            float pd = length((q - cp) * vec2(1.0, 1.25)) - rr + 10.0 * fbm(q * 0.028 + k, 2);
            vec3 dc = mix(srgbToLinear(vec3(0.12, 0.42, 0.44)), srgbToLinear(vec3(0.06, 0.29, 0.33)), smoothstep(-0.2 * rr, 0.5 * rr, q.y - cp.y));
            lin = mix(lin, dc * (1.0 + 1.2 * light), 0.55 * fillAA(pd, e) * step(1.0, rr));
        }
    }

    // ---- nails before the blow: lifted out of her palm, turning, lining up heads toward the hammer ----
    if (f < LAUNCH) {
        vec2 palm = palmF(f);
        vec2 base = palm + (HIT - palmF(HIT_F));
        float dmin = 1e3;
        for (int i = 0; i < 5; i++) {
            float k = float(i);
            float sg = mod(k, 2.0) < 0.5 ? 1.0 : -1.0;
            float rise = ramp(f, 0.3 + 0.7 * k, 5.5 + 0.8 * k);                 // up out of the palm
            float al = ramp(f, 9.5 + 0.7 * k, 14.2 + 0.6 * k);                             // then called into the row, one after another
            vec2 bob = vec2(sin(f * 0.6 + k * 2.3), sin(f * 0.47 + k * 1.7));
            vec2 hov = palm + vec2(18.0 + 17.0 * (k - 2.0), -92.0 - 14.0 * sin(k * 2.4)) + vec2(5.0, 7.0) * bob;       // a loose cluster turning over her fingers
            vec2 row = base + vec2(60.0 + 6.0 * sin(k * 2.1), (k - 2.0) * 21.0) + vec2(1.5, 2.0) * bob + vec2(7.0, 0.0) * jiggle(f, 13.6 + 0.6 * k, 3.0, 8.0);
            vec2 pos = mix(palm + vec2(4.0, -12.0), hov, rise) + (1.0 - rise) * rise * vec2(-24.0, -40.0);
            pos = mix(pos, row, al);
            float ang = (1.0 - al) * ((1.0 - rise) * (2.2 + 0.9 * k) * sg + sg * (0.5 + 0.25 * k) + 0.6 * sin(f * 0.35 + k * 1.9)) + 0.05 * sin(f * 3.1 + k * 2.0) * charge;
            pos.x += (13.0 + 3.0 * sin(k * 1.9)) * hit;                         // the blow: shoved and squashed for the held frame
            vec2 l = rot2(-ang) * (q - pos);
            l.x /= 1.0 - 0.18 * hit;
            vec4 n = nailShape(l, e);
            float vis = smoothstep(0.0, 0.08, rise);
            dmin = min(dmin, mix(1e3, n.a, vis));
            lin = mix(lin, n.rgb, fillAA(n.a - 0.75, e) * vis);
        }
        float aura = (0.25 + 0.75 * max(charge, hit)) * (0.8 + 0.2 * sin(f * 4.1 + q.x * 0.05));
        lin += blue * aura * (0.34 * exp(-max(dmin, 0.0) / 20.0) + 0.30 * exp(-max(dmin, 0.0) / 3.5)) * smoothstep(-1.5, 1.0, dmin);
        float lick = smoothstep(0.1, 0.7, fbm(vec2(q.x * 0.03, q.y * 0.03 + f * 0.45), 3)) * exp(-max(dmin, 0.0) / 28.0) * smoothstep(-10.0, 40.0, dmin);
        lin += cyan * 0.35 * charge * lick;
    }

    // ---- hammer smear: a white sweep along the path the hammer head has just travelled ----
    if (sweep > 0.5) {
        float sm = 0.0;
        vec2 a = hamHeadF(f);
        for (int j = 1; j <= 8; j++) {
            float fj = max(f - 0.17 * float(j), 16.5);
            vec2 b = hamHeadF(fj);
            float w = mix(22.0, 3.0, float(j) / 8.0);
            sm = max(sm, (1.0 - smoothstep(0.35 * w, w, sdSegment(q, a, b))) * pow(1.0 - float(j) / 9.0, 1.5));
            a = b;
        }
        float amt = smoothstep(16.7, 17.3, f) * (1.0 - smoothstep(18.6, 19.7, f));
        lin = mix(lin, vec3(0.92, 0.97, 1.0) * 1.1, 0.85 * sm * amt);
    }

    // ---- the blow: star at the nail heads, white-blue frame ----
    vec2 dst = q - (HIT + vec2(20.0, 0.0));
    float rst = length(dst);
    float ah = atan(dst.y, dst.x + 1e-4);
    float star = exp(-rst / (34.0 + 250.0 * pow(abs(cos(ah * 3.0 + 0.4)), 10.0)));
    lin += vec3(0.9, 0.97, 1.0) * 2.3 * star * hit * exp(-hf / 1.0);
    lin += vec3(0.6, 0.85, 1.0) * 0.3 * hit * exp(-hf / 2.0) * exp(-pow((rh - 40.0 - 120.0 * hf) / 26.0, 2.0));

    // speed lines ahead of her, dying away
    vec2 uv = fragCoord / iResolution.xy;
    float ly = floor(uv.y * 70.0);
    float h1 = hash11(ly + floor(f * 0.8) * 13.0);
    float lx = fract(uv.x * 0.6 - f * 0.21 * (0.5 + h1) + hash11(ly * 7.1));
    float line = step(0.91, h1) * smoothstep(0.0, 0.55, lx) * (1.0 - smoothstep(0.55, 0.58, lx)) * smoothstep(HIT.x - 40.0, HIT.x + 160.0, q.x);
    lin += vec3(0.45, 0.78, 1.0) * 0.5 * line * hit * exp(-hf / 5.0);

    lin = mix(lin, vec3(0.80, 0.93, 1.0), 0.10 * hit * (1.0 - smoothstep(0.35, 0.75, hf)) + 0.07 * hit * exp(-hf / 1.2));
    return lin;
}
