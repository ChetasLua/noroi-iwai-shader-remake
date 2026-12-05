// e2 p1  NANAMI, a black shape walking through embers. A full walk cycle (36 f, heel strikes on f0 and f18)
// solved by two-bone IK from planted feet; the ground scrolls under him at stride speed. Torso, head, hair,
// coat tails and both arms follow late. From f27 the embers turn white and he lifts his head; white by f35.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.30

const float PI = 3.14159265;
const float GROUND = 1040.0;
const float CYC = 36.0;                  // frames per full cycle (two steps)
const float STRIDE = 520.0;              // ground covered per cycle, reference px
const float XC = 905.0;                  // middle of the stance, under the hips
const float TOE = 0.42;                  // heel-up pitch at toe-off
const float LIFT = 20.0;
const vec2 PELV = vec2(925.0, 612.0);
const vec2 NECK = vec2(978.0, 190.0);
const vec2 SHO = vec2(965.0, 248.0);
const vec2 ELB = vec2(1016.0, 398.0);
const vec2 WRI = vec2(1056.0, 552.0);
const float EMBER_H = 1010.0;
const vec3 INK = vec3(0.0018);
const vec3 RIM = vec3(1.0, 0.36, 0.05);

struct Leg { vec2 H; vec2 K; vec2 A; vec2 HL; vec2 TO; float ph; float hy; };
struct Pose { vec2 hip; vec2 ank; float aH; float aK; float aF; float lift; float fx; };
// far leg (drawn in front in the art) and near leg (drawn behind): hip, knee, ankle, heel and toe contact points
const Leg LEG_A = Leg(vec2(945.0, 612.0), vec2(995.0, 800.0), vec2(1050.0, 985.0), vec2(1047.0, 1040.0), vec2(1160.0, 1022.0), 0.0, 0.0);
const Leg LEG_B = Leg(vec2(905.0, 612.0), vec2(818.0, 790.0), vec2(735.0, 975.0), vec2(695.0, 1028.0), vec2(838.0, 1040.0), 0.5, -17.0);

vec2 rv(vec2 v, float a) { float c = cos(a), s = sin(a); return vec2(v.x * c - v.y * s, v.x * s + v.y * c); }
float fwd(vec2 v) { return atan(v.x, v.y); }                    // angle forward of straight down

// ---- gait curves (ph = 0 heel strike, 0.6 toe-off, 1 next heel strike) ----
float footPitch(float ph) {                                     // + toe up, - heel up
    float st = 0.16 * (1.0 - smoothstep(0.0, 0.08, ph)) - TOE * pow(clamp((ph - 0.36) / 0.24, 0.0, 1.0), 2.0);
    float s = clamp((ph - 0.6) / 0.4, 0.0, 1.0);
    float sw = -TOE + (TOE + 0.24) * smoothstep(0.08, 0.85, s) - 0.08 * smoothstep(0.85, 1.0, s);
    return ph < 0.6 ? st : sw;
}
float footX(float ph) {                                         // where the flat foot's ankle is, body frame
    float s = clamp((ph - 0.6) / 0.4, 0.0, 1.0);
    float p0 = -0.3 * STRIDE, p1 = 0.3 * STRIDE, m = -0.4 * STRIDE;
    float s2 = s * s, s3 = s2 * s;
    float sw = (2.0 * s3 - 3.0 * s2 + 1.0) * p0 + (s3 - 2.0 * s2 + s) * m + (-2.0 * s3 + 3.0 * s2) * p1 + (s3 - s2) * m;
    return XC + (ph < 0.6 ? STRIDE * (0.3 - ph) : sw);
}
float footLift(float ph) { float s = clamp((ph - 0.6) / 0.4, 0.0, 1.0); return LIFT * pow(max(sin(PI * s), 0.0), 1.4); }
// the hips: sink fast onto the landing foot, climb slowly over it; the second landing (f18) is heavier
vec2 pelvis(float f) {
    float u = fract((f - 1.0) / 18.0);
    float up = sin(PI * pow(u, 1.3));
    float d = f - 19.5;
    return vec2(2.0 * sin(2.0 * PI * (f - 5.0) / 18.0), 9.0 - 18.0 * up * up + 3.0 * exp(-d * d / 5.0));
}
// impact pulses after each heel strike
float hit(float f) {
    float a = max(f + 0.5, 0.0) / 3.0, b = max(f - 18.5, 0.0) / 3.2;
    return a * exp(1.0 - a) + 1.35 * b * exp(1.0 - b);
}
float rise(float f) { return ramp(f, 22.5, 33.0); }             // he lifts toward the light
float lean(float f) { return 0.022 + 0.034 * hit(f) - 0.055 * rise(f); }
float nod(float f) { return 0.105 * hit(f) - 0.20 * rise(f) + 0.012 * sin(f * 0.61); }
// near arm: forward of the drawn pose at f2 (-0.10), well back at f20 (+0.46); plain pendulum, a little uneven
float armSw(float f) { float x = 0.5 - 0.5 * cos(2.0 * PI * (f - 2.0) / CYC); return -0.10 + 0.56 * pow(x, 0.85) + 0.025 * sin(f * 0.5); }
float twist(float f) { return cos(2.0 * PI * (f - 3.5) / CYC); }   // shoulders against the hips: + near shoulder forward

Pose solve(Leg L, float f) {
    Pose P;
    float ph = fract(f / CYC + L.ph);
    float psi = footPitch(ph);
    vec2 v = L.TO - L.HL;
    float b0 = atan(v.y, v.x);
    vec2 fl = rv(L.A - L.HL, -b0);                              // ankle from the heel, foot flat
    float X = footX(ph);
    vec2 c = psi > 0.0 ? vec2(X - fl.x, GROUND) : vec2(X - fl.x + length(v), GROUND);
    vec2 c0 = psi > 0.0 ? L.HL : L.TO;
    float r = -psi - b0;
    P.lift = footLift(ph);
    P.fx = X;
    P.ank = c + rv(L.A - c0, r) - vec2(0.0, P.lift);
    P.hip = PELV + pelvis(f) + vec2(0.0, L.hy);
    float L1 = length(L.K - L.H), L2 = length(L.A - L.K);
    vec2 d = P.ank - P.hip;
    float D = clamp(length(d), 60.0, L1 + L2 - 0.5);
    float al = acos(clamp((L1 * L1 + D * D - L2 * L2) / (2.0 * L1 * D), -1.0, 1.0));
    float kap = PI - acos(clamp((L1 * L1 + L2 * L2 - D * D) / (2.0 * L1 * L2), -1.0, 1.0));
    float th1 = fwd(d) + al;
    float th1r = fwd(L.K - L.H), th2r = fwd(L.A - L.K);
    P.aH = -(th1 - th1r);
    P.aK = kap - (th1r - th2r);
    P.aF = r - P.aH - P.aK;
    return P;
}
vec2 legSrc(vec2 q, Leg L, Pose P) {
    vec2 p = L.H + rv(q - P.hip, -P.aH);
    p = bend(p, L.K, L.A - L.K, P.aK, 80.0);
    // the foot: everything below the ankle along the sole's own axis, and the toe box ahead of the shin
    vec2 ax = normalize(L.TO - L.HL);
    vec2 dn = vec2(-ax.y, ax.x);
    vec2 s = p;
    for (int i = 0; i < 4; i++) {
        vec2 r = s - L.A;
        float w = max(smoothstep(-44.0, 18.0, dot(r, dn)), smoothstep(22.0, 50.0, dot(r, ax)) * smoothstep(-60.0, -30.0, dot(r, dn)));
        s = L.A + rot2(-P.aF * w) * (p - L.A);
    }
    return s;
}
// A leg, relit: the art lights the edges that face away from the other leg, so the rim is rebuilt from the posed
// silhouette's normal every frame (the traced rim is kept where it is still lit).
float hemY(float x) { return x < 925.0 ? mix(565.0, 606.0, clamp((x - 812.0) / 113.0, 0.0, 1.0)) : 604.0; }
// cover = coat / pelvis alpha here: the thigh top shows only under them. ov = the other leg's alpha here (for
// the near leg): where the legs overlap, the near leg keeps a lit contour so they never fuse into one slab.
vec4 paintLeg(int Lid, vec2 q, Leg L, Pose P, float side, float dim, float cover, float ov, float e, out float dist) {
    vec2 p = legSrc(q, L, P);
    vec4 c = paintLayer(Lid, p, e);
    dist = layerDist(Lid, p);
    // the old mask took a strip of ground with each shoe: cut the layer at the sole
    float sole = L.ph < 0.25 ? 1040.0 - 0.5 * max(p.x - 1105.0, 0.0) : 1040.0 - 0.4 * max(725.0 - p.x, 0.0);
    c.a *= 1.0 - smoothstep(sole - 1.0, sole + 0.5, p.y);
    float hy = hemY(p.x);
    c.a *= mix(1.0, cover, 1.0 - smoothstep(hy + 4.0, hy + 30.0, p.y));
    if (c.a <= 0.0) return c;
    const float G = 10.0;
    vec2 g = vec2(layerDist(Lid, legSrc(q + vec2(G, 0.0), L, P)) - layerDist(Lid, legSrc(q - vec2(G, 0.0), L, P)),
                  layerDist(Lid, legSrc(q + vec2(0.0, G), L, P)) - layerDist(Lid, legSrc(q - vec2(0.0, G), L, P)));
    vec2 n = g / max(length(g), 1e-3);
    float lit = smoothstep(-0.10, 0.55, n.x * side + (1.0 - abs(side)) * abs(n.x));
    lit *= 1.0 - smoothstep(0.3, 0.7, n.y);
    lit = max(lit, smoothstep(0.55, 0.9, -n.y) * smoothstep(P.ank.y - 14.0, P.ank.y + 6.0, q.y));   // top of the shoe
    lit = max(lit, 0.8 * ov * smoothstep(0.35, 0.8, abs(n.x)));
    lit *= smoothstep(hy + 20.0, hy + 60.0, p.y);                // no light along the cut under the coat
    float wv = 0.75 + 0.25 * sin(p.y * 0.021 + p.x * 0.008);
    float W = 5.2 * lit * wv;
    float band = (1.0 - smoothstep(W - 1.0, W + 0.8, -dist)) * smoothstep(0.04, 0.3, lit);
    vec3 col = mix(INK, srgbToLinear(RIM), band * dim);
    return vec4(col, c.a);
}

vec2 torsoSrc(vec2 q, float f) {
    vec2 p = q - pelvis(f);
    p = turn(p, PELV, lean(f - 1.5), 1.0);
    p = bend(p, vec2(935.0, 330.0), vec2(0.05, -1.0), 0.6 * lean(f - 2.8), 180.0);    // the upper back slumps later
    // shoulders turn against the hips: the chest slides forward with the near shoulder and the back fills out
    float up = (1.0 - smoothstep(300.0, 560.0, p.y)) * mix(0.35, 1.0, smoothstep(185.0, 250.0, p.y));
    p.x -= 6.5 * twist(f - 1.0) * up;
    p = stretch(p, vec2(940.0, 340.0), vec2(1.0 - 0.035 * twist(f - 1.0), 1.0), up);
    return p;
}
vec2 bodySrc(vec2 q, float f, float t) {
    vec2 p = torsoSrc(q, f);
    // coat: back tail and front skirt swing late, each on its own
    float tail = 0.105 * sin(2.0 * PI * (f - 6.5) / 18.0) + 0.035 * sin(2.0 * PI * (f - 2.0) / 9.0) + 0.07 * jiggle(f, 19.0, 2.3, 4.0);
    float wT = smoothstep(400.0, 540.0, p.y) * (1.0 - smoothstep(870.0, 935.0, p.x));
    p = sway(p, vec2(888.0, 380.0), 210.0, tail, wT);
    float skirt = -0.085 * sin(2.0 * PI * (f - 4.0) / 18.0) - 0.045 * jiggle(f, 18.5, 2.6, 5.0);
    float wS = smoothstep(450.0, 560.0, p.y) * smoothstep(930.0, 975.0, p.x);
    p = sway(p, vec2(985.0, 420.0), 190.0, skirt, wS);
    // head hangs from the neck, drops on each landing, then lifts; hair tips trail it
    p = bend(p, NECK, vec2(0.15, -1.0), nod(f - 3.0), 36.0);
    vec2 hc = vec2(1022.0, 112.0);
    float wH = smoothstep(30.0, 58.0, length(p - hc)) * (1.0 - smoothstep(150.0, 185.0, p.y));
    float ha = 0.9 * (nod(f - 7.5) - nod(f - 3.0)) + 0.035 * sin(t * 5.3 + p.x * 0.05) + 0.02 * sin(t * 8.9 + p.y * 0.08);
    p = sway(p, hc, 62.0, ha, wH);
    return p;
}
vec2 armSrc(vec2 q, float f, float sx, float aSh, float aEl, float aWr) {
    vec2 p = torsoSrc(q - vec2(sx, 0.0), f);
    p = turn(p, SHO, aSh, 1.0);
    p = bend(p, ELB, vec2(0.25, 1.0), aEl, 56.0);
    p = bend(p, WRI, vec2(0.05, 1.0), aWr, 24.0);
    return p;
}
float chestEdge(float y) {
    return y < 300.0 ? mix(1006.0, 1013.0, (y - 214.0) / 86.0) : (y < 400.0 ? mix(1013.0, 1014.0, (y - 300.0) / 100.0)
         : (y < 520.0 ? mix(1014.0, 1003.0, (y - 400.0) / 120.0) : mix(1003.0, 999.0, (y - 520.0) / 86.0)));
}

vec3 emberTint(vec3 c, float w) { return mix(c, vec3(1.0) * (1.0 + 3.0 * w), w); }
float mirrorX(float x) { float m = mod(x, 2.0 * REF_SIZE.x); return clamp(m < REF_SIZE.x ? m : 2.0 * REF_SIZE.x - m, 0.5, REF_SIZE.x - 0.5); }

// Procedural sparks: one per grid cell, rising, swaying, flickering. Returns intensity.
float sparks(vec2 q, float t, float cell, float speed, float seed, float size) {
    vec2 g = vec2(q.x + 14.0 * sin(q.y * 0.012 + t * 1.3 + seed), q.y + t * speed) / cell;
    vec2 id = floor(g);
    vec3 r = hash32(id + seed);
    vec2 o = g - id - 0.2 - 0.6 * r.xy;
    float rad = size * (0.4 + 0.9 * r.z) / cell;
    float tw = 0.55 + 0.45 * sin(t * (4.0 + 5.0 * r.x) + 6.28 * r.y);
    return step(0.45, r.z) * tw * exp(-dot(o, o) / (rad * rad));
}
// Embers drawn out into rising streaks of light (the white-out).
float streaks(vec2 q, float t, float cell, float speed, float seed, float size, float len) {
    vec2 cs = vec2(cell, cell * 2.6);
    vec2 g = vec2(q.x + 9.0 * sin(q.y * 0.006 + seed), q.y + t * speed) / cs;
    vec2 id = floor(g);
    vec3 r = hash32(id + seed);
    vec2 o = (g - id - 0.2 - 0.6 * r.xy) * cs;
    float sy = size * (1.0 + len * (6.0 + 10.0 * r.x));
    return step(0.35, r.z) * exp(-o.x * o.x / (size * size) - o.y * o.y / (sy * sy));
}
// A heel strike at frame f0 bursts sparks off the ground at x0: thrown out ahead and behind, low, fast, on arcs;
// dead in 5-7 frames. The origin stays with the ground. Painted behind the legs.
float kick(vec2 q, float f, float f0, float x0, float seed) {
    float a = f - f0;
    if (a < 0.0 || a > 9.0) return 0.0;
    float v = STRIDE / CYC;
    float s = 0.0;
    for (int i = 0; i < 12; i++) {
        vec3 r = hash32(vec2(float(i) * 17.3 + seed * 7.1, seed * 3.7 + float(i) * 5.37));
        float sg = (i & 1) == 0 ? 1.0 : -1.0;
        float el = mix(0.12, 0.95, r.x * r.x);
        float trav = mix(40.0, 150.0, r.y) * (1.0 - exp(-a / 2.6));
        vec2 c = vec2(x0 - v * a + sg * (18.0 + cos(el) * trav) + (sg > 0.0 ? 40.0 : 0.0), GROUND - 2.0 - sin(el) * trav + 0.55 * a * a);
        float life = 1.0 - smoothstep(2.5 + 3.0 * r.z, 4.5 + 3.5 * r.z, a);
        float rad = 1.3 + 1.7 * r.z;
        vec2 o = q - c;
        o.x /= 1.0 + 1.6 * exp(-a / 2.0);                       // drawn out along the throw while fast
        s += life * exp(-dot(o, o) / (rad * rad));
    }
    return s * step(q.y, GROUND + 4.0);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float white = ramp(f, 27.5, 35.6);
    float turnW = ramp(f, 26.0, 31.0);                          // embers lose their orange
    float wx = STRIDE / CYC * f;                                // how far the world has gone by

    // camera: starts on the legs, tilts up and pulls back to the whole man; it rides his steps late and softly
    float pull = ramp(f, -6.0, 40.0);
    float vh = mix(1034.0, 1080.0, pull);                        // the whole man from the first frame; a slow pull back
    vec2 c = vec2(mix(985.0, 928.0, ramp(f, -8.0, 44.0)), 541.0 + 0.35 * pelvis(f - 2.5).y);
    c += vec2(1.6 * sin(t * 1.3), 1.1 * sin(t * 1.9 + 0.7));
    c.y = clamp(c.y, 0.5 * vh, 1080.0 - 0.5 * vh);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    Pose PA = solve(LEG_A, f), PB = solve(LEG_B, f);

    // night and ground glow; the ground runs under him at exactly the speed of his planted feet
    vec3 lin = paintLayer(L_BG, vec2(mirrorX(q.x + wx), clamp(q.y, 0.5, REF_SIZE.y - 0.5)), e).rgb;
    float heat = 0.9 + 0.1 * sin(t * 2.3) + 0.06 * sin(t * 5.1 + q.x * 0.004);
    lin *= mix(1.0, heat, smoothstep(520.0, 1000.0, q.y));

    // the painted embers rise (wrapping inside their own band) in two depths, and fall behind as he walks
    float rise_ = 2.6 * f;
    vec2 pe = vec2(mod(q.x + 7.0 * sin(q.y * 0.011 + t * 1.6) + 0.55 * wx, REF_SIZE.x), mod(q.y + rise_, EMBER_H));
    vec4 em = paintLayer(L_EMBERS, pe, e) * step(q.y, EMBER_H);
    float de = layerDist(L_EMBERS, pe);
    vec2 pf = vec2(mod((q.x - 960.0) * 1.6 + 700.0 + 5.0 * sin(q.y * 0.02 + t * 1.2) + 0.45 * wx, REF_SIZE.x),
                   mod((q.y - 540.0) * 1.6 + 300.0 + 1.9 * f, EMBER_H));
    vec4 emFar = paintLayer(L_EMBERS, pf, e * 1.6) * step(q.y, EMBER_H);
    float flick = 0.85 + 0.15 * sin(t * 7.0 + pe.x * 0.05 + pe.y * 0.03);
    float aFar = emFar.a * smoothstep(0.02, 0.07, emFar.g);
    float core = (1.0 - smoothstep(-10.0, -6.5, de)) * em.a;
    em.rgb = mix(em.rgb, srgbToLinear(vec3(1.0, 0.86, 0.36)), core);
    float aEm = em.a * smoothstep(0.02, 0.07, em.g);
    lin = over(lin, vec4(emberTint(emFar.rgb * 0.5, turnW), aFar * 0.6));
    vec3 glowCol = mix(srgbToLinear(vec3(1.0, 0.36, 0.06)), vec3(1.0), turnW);
    float halo = 4.0;
    lin += glowCol * (0.22 + 0.5 * white) * exp(-max(de + 4.0, 0.0) / halo) * step(q.y, EMBER_H + 40.0)
           * smoothstep(0.0, 50.0, pe.x) * smoothstep(0.0, 50.0, REF_SIZE.x - pe.x) * smoothstep(0.0, 50.0, pe.y) * smoothstep(0.0, 50.0, EMBER_H - pe.y);
    lin = over(lin, vec4(emberTint(em.rgb * flick * 1.1, turnW), aEm));
    float sp = 0.9 * sparks(q + vec2(0.8 * wx, 0.0), t, 64.0, 70.0, 3.0, 2.6) + 0.7 * sparks(q + vec2(0.6 * wx, 0.0), t, 41.0, 46.0, 11.0, 1.7);
    lin += glowCol * sp * (1.0 + 3.0 * white);

    // contact shadows, fused to each sole while it bears weight
    float gy = smoothstep(GROUND - 8.0, GROUND + 2.0, q.y) * (1.0 - smoothstep(GROUND + 10.0, GROUND + 26.0, q.y));
    float shA = (1.0 - smoothstep(0.0, 9.0, PA.lift)) * exp(-(q.x - PA.fx - 42.0) * (q.x - PA.fx - 42.0) / 11000.0);
    float shB = (1.0 - smoothstep(0.0, 9.0, PB.lift)) * exp(-(q.x - PB.fx - 42.0) * (q.x - PB.fx - 42.0) / 11000.0);
    lin *= 1.0 - 0.8 * gy * max(shA, shB);

    // heel sparks burst off the ground, behind him
    float kk = kick(q, f, 0.0, 1050.0, 1.0) + 1.3 * kick(q, f, 18.0, 1030.0, 2.0);
    lin += glowCol * 1.8 * kk;
    vec3 bgLin = lin;

    // ---- the walker ----
    float sideA = clamp((PA.ank.x - PB.ank.x) / 110.0, -1.0, 1.0);
    float tw = twist(f);
    float aSh = armSw(f);                                       // near arm: forward at f2, back at f20 (against the near leg)
    float aEl = -0.20 + 0.50 * (armSw(f - 3.5) + 0.10);         // elbow bent when forward, straightens late on the way back
    float aWr = 1.5 * (armSw(f - 5.5) - armSw(f - 2.0));        // the hand trails
    // far arm: opposite, further from us: smaller, darker, no rim; its hand shows ahead of the chest f13-27
    float fSh = 0.30 - 0.78 * (armSw(f - 1.0) + 0.10);
    vec2 qf = SHO + (q - SHO - vec2(-6.0 * tw, 6.0)) / 0.93;
    vec4 farArm = paintLayer(L_ARM, armSrc(qf, f, 0.0, fSh, -0.02 - 0.30 * (armSw(f - 4.0) + 0.10), 1.5 * (armSw(f - 2.0) - armSw(f - 5.5))), e);
    farArm.rgb = INK;
    lin = over(lin, farArm);

    vec2 hipC = PELV + pelvis(f) + vec2(0.0, 6.0);
    float dPel = length((q - hipC) / vec2(56.0, 36.0)) - 1.0;
    float pelA = 1.0 - smoothstep(-0.03, 0.03, dPel);
    lin = mix(lin, INK, pelA);

    vec2 pb = bodySrc(q, f, t);
    vec4 body = paintLayer(L_BODY, pb, e);
    float dBody = layerDist(L_BODY, pb);
    float cover = max(body.a, pelA);

    float dA, dB;
    vec4 la = paintLeg(L_LEGA, q, LEG_A, PA, sideA, 0.72, cover, 0.0, e, dA);
    lin = over(lin, la);
    vec4 lb = paintLeg(L_LEGB, q, LEG_B, PB, -sideA, 1.0, cover, la.a, e, dB);
    lin = over(lin, lb);
    lin = over(lin, body);
    // the front of the coat the hanging arm hides in the art: drawn, with its lit edge, for when the arm swings back
    vec2 pt = torsoSrc(q, f);
    float dC = pt.x - chestEdge(clamp(pt.y, 214.0, 606.0));
    float cIn = boxMask(pt, vec2(940.0, 214.0), vec2(1100.0, 606.0), 2.0);
    float rimW = 5.0 * (0.55 + 0.45 * sin(pt.y * 0.031 + 1.0));
    vec3 chestCol = mix(INK, srgbToLinear(RIM), smoothstep(-rimW - 0.7, -rimW + 0.7, dC) * smoothstep(225.0, 300.0, pt.y));
    float chestA = (1.0 - smoothstep(-0.7, 0.7, dC)) * cIn;
    lin = mix(lin, chestCol, chestA);

    vec4 arm = paintLayer(L_ARM, armSrc(q, f, 5.0 * tw, aSh, aEl, aWr), e);
    arm.rgb = mix(INK, arm.rgb, smoothstep(0.05, 0.25, arm.r - arm.b));
    lin = over(lin, arm);

    // ember light spilling round him
    float ds = min(min(dA, dB), dBody);
    float figA = max(max(max(la.a, lb.a), max(body.a, arm.a)), max(max(farArm.a, pelA), chestA));
    lin += srgbToLinear(vec3(1.0, 0.30, 0.05)) * 0.10 * heat * exp(-max(ds, 0.0) / 9.0) * (1.0 - white) * (1.0 - figA);

    // white-out. Light floods up from the horizon; the embers draw out into rising streaks and merge with it. He
    // stays solid black and is eaten from his edges inward (thin parts first, from the ground up), then is gone.
    float hgt = clamp(q.y / 1080.0, 0.0, 1.0);
    float eat = -3.0 + 88.0 * pow(clamp((f - 29.0) / 5.5, 0.0, 1.0), 1.5) * mix(0.80, 1.20, hgt) + 7.0 * white * (fbm(q * 0.02 + vec2(0.0, 0.2 * f), 3) - 0.5);
    float keepD = smoothstep(eat - 2.5, eat + 2.5, -ds);
    float keep = keepD;
    keep = max(keep, 1.0 - smoothstep(29.0, 31.0, f));       // arm, hand and drawn pieces outside the distance fields go first
    lin = mix(lin, bgLin, clamp(figA * (1.0 - keep), 0.0, 1.0));
    float solid = figA * keep;
    float near = sparks(q + vec2(300.0 + 1.25 * wx, 300.0), t, 150.0, 120.0, 29.0, 5.0);
    lin += glowCol * near * (0.9 + 3.0 * white);
    float st = streaks(q, t, 46.0, 520.0, 7.0, 2.2, white) + 0.7 * streaks(q + 77.0, t, 29.0, 380.0, 19.0, 1.5, white);
    float bloom = 3.4 * white * white * smoothstep(-0.35, 1.0, hgt + 2.3 * white - 1.15);
    lin += vec3(1.0, 0.97, 0.92) * (bloom + 2.2 * white * st) * (1.0 - solid);
    lin += vec3(1.0, 0.95, 0.85) * 1.6 * white * figA * keepD * smoothstep(0.0, 5.0, eat) * (1.0 - smoothstep(eat + 1.0, eat + 9.0, -ds));   // his edge burns
    lin = mix(lin, vec3(6.0), smoothstep(0.80, 1.0, white) * (1.0 - solid));
    return lin;
}
