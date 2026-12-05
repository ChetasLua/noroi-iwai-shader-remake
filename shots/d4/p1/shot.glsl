// d4 p1 (shot f0-35)  Yuji leaps the last stride at us, stomps (f9), and in slow motion coils for the punch.
// Rig and timeline: ../RIG.md. Parts: legb, arml, armr, torso, legf, head (+ aura); everything else is drawn here.

#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.30

const vec2 VP = vec2(975.0, 845.0);      // vanishing point of the street; the figure scales about it as he comes
const vec2 FOOT = vec2(880.0, 1010.0);   // where the shoe breaks the road
const vec2 ANK = vec2(862.0, 832.0);
const vec2 HIPF = vec2(880.0, 430.0);
const vec2 HIPB = vec2(1030.0, 462.0);
const vec2 HIPC = vec2(930.0, 450.0);
const vec2 WAIST = vec2(965.0, 410.0);
const vec2 NECK = vec2(1040.0, 312.0);
const vec2 SH_L = vec2(822.0, 175.0);
const vec2 EL_L = vec2(712.0, 245.0);
const vec2 WR_L = vec2(672.0, 338.0);
const vec2 FIST_L = vec2(680.0, 400.0);
const vec2 SH_R = vec2(1215.0, 215.0);
const vec2 EL_R = vec2(1365.0, 285.0);
const vec2 WR_R = vec2(1300.0, 385.0);
const vec2 EYE_L = vec2(1004.0, 208.0);
const vec2 EYE_R = vec2(1090.0, 214.0);
const vec2 MOUTH = vec2(1037.0, 278.0);
const vec3 CYAN = vec3(0.10, 0.78, 1.00);
const vec3 SKIN = vec3(0.953, 0.769, 0.659);
const vec3 INK = vec3(0.05, 0.04, 0.06);
const vec3 ROAD = vec3(0.243, 0.265, 0.350);

const float TS = 4.4;                    // the legs exchange here: stride 1 is the mirrored stance
const float MX = 955.0;                  // body centre line for the mirrored legs
#define C_PEL vec2(20.0, 34.0)
#define C_K 0.16
#define C_ROLL 0.22
#define C_SHL 0.62
#define C_ELL 0.85
#define C_WRL 0.30
#define C_SHIFTL vec2(58.0, -18.0)
#define C_ARMK 0.30
#define C_RK 0.36
#define C_SHR 0.20
#define C_ELR 0.38
#define C_SHIFTR vec2(-45.0, 14.0)
#define C_HEAD 24.0
#define C_JAW 0.45
// the figure's own clock: real time until f14, then slow motion (22 %)
float figClock(float f) { float x = max(f - 14.0, 0.0); return f - x + 0.30 * x + 1.2 * (1.0 - exp(-x / 2.5)); }
// the run: footfalls at figure clock 0, 4.5 and 9 (the stomp). dCon = frames from the nearest footfall; the legs are drawn mirrored for the middle one
float dCon(float tau) { return tau - 4.5 * floor(tau / 4.5 + 0.5); }
float isMir(float tau) { return step(2.25, tau) * (1.0 - step(6.75, tau)); }
float pumpM(float tau) { return 0.5 * (1.0 - cos(3.1416 * clamp(tau, 0.0, 9.0) / 4.5)); }   // 0 = arms as drawn (lead fist forward), 1 = exchanged

// ---- pose curves (figure pixels / radians), all functions of the figure clock so followers can read them late ----
vec2 pelvis(float tau) {
    if (tau < 9.0) {                                                                          // contact (mirrored stride), push off, flight
        float a = abs(sin(3.1416 * tau / 4.5));
        float dc = dCon(tau - 0.5);                                                         // the body is lowest just after each footfall
        return vec2(12.0 * cos(3.1416 * tau / 4.5) * (1.0 - tau / 9.0), -46.0 * pow(a, 0.8) + 20.0 * exp(-dc * dc / 0.7));
    }
    float u = tau - 9.0;
    return vec2(C_PEL.x * ramp(tau, 10.0, 21.0), 58.0 * (1.0 - exp(-u / 0.8)) * exp(-u / 7.0) + C_PEL.y * ramp(tau, 11.0, 19.0));   // drops fast, recovers slowly, then sinks into the coil
}
float bodyK(float tau) { return 1.0 + C_K * ramp(tau, 9.5, 21.0); }                      // the chest comes over the planted foot, toward the lens
float bodyRoll(float tau) { return 0.12 - 0.26 * ramp(tau, 0.5, 4.5) + 0.14 * ramp(tau, 5.0, 9.0) + 0.045 * bump(tau, 9.0, 4.0) + C_ROLL * ramp(tau, 11.5, 21.0); }
vec2 torsoInv(vec2 p, float tau) {
    p -= pelvis(tau);
    p = HIPC + (p - HIPC) / bodyK(tau);
    return turn(p, WAIST, bodyRoll(tau), 1.0);
}
vec2 torsoFwd(vec2 p, float tau) {
    p = WAIST + rot2(bodyRoll(tau)) * (p - WAIST);
    p = HIPC + (p - HIPC) * bodyK(tau);
    return p + pelvis(tau);
}
// blue-fist arm (image left): trails back in the leap, dips on the landing, then cocks up and out
float aShL(float tau) { return -0.22 + 0.66 * ramp(tau, 0.5, 4.5) - 0.44 * ramp(tau, 5.0, 9.0) - 0.12 * bump(tau, 9.0, 4.0) + C_SHL * ramp(tau, 12.0, 20.5); }
float aElL(float tau) { return 0.30 - 0.72 * ramp(tau, 0.5, 4.5) + 0.42 * ramp(tau, 5.0, 9.0) - 0.16 * bump(tau, 9.2, 4.0) + C_ELL * ramp(tau, 12.5, 21.0); }
vec2 shiftL(float tau) { return C_SHIFTL * ramp(tau, 11.0, 21.0); }                // that shoulder goes back as the chest twists
vec2 armLInv(vec2 p, float tau, float trem) {
    p = torsoInv(p, tau - 0.6) - shiftL(tau) - vec2(26.0, 34.0) * pumpM(tau);
    p = SH_L + (p - SH_L) / ((1.0 - C_ARMK * ramp(tau, 11.0, 21.0)) * (1.0 + 0.30 * pumpM(tau)));                       // the cocked arm is further from the lens
    p = turn(p, SH_L, aShL(tau) + trem, 1.0);
    p = bend(p, EL_L, WR_L - EL_L, aElL(tau - 0.5), 46.0);
    p = bend(p, WR_L, vec2(0.1, 1.0), C_WRL * ramp(tau, 13.0, 21.0) - 0.12 * bump(tau, 9.4, 3.0), 22.0);
    return p;
}
vec2 fistLFwd(float tau) {
    vec2 p = FIST_L;
    p = WR_L + rot2(C_WRL * ramp(tau, 13.0, 21.0) - 0.12 * bump(tau, 9.4, 3.0)) * (p - WR_L);
    p = EL_L + rot2(aElL(tau - 0.5)) * (p - EL_L);
    p = SH_L + rot2(aShL(tau)) * (p - SH_L) * (1.0 - C_ARMK * ramp(tau, 11.0, 21.0)) * (1.0 + 0.30 * pumpM(tau));
    return torsoFwd(p + shiftL(tau) + vec2(26.0, 34.0) * pumpM(tau), tau - 0.6);
}
// lead arm (image right): fist high in the leap, swings down through the landing, then drives out at the lens
float aElR(float tau) { return -0.30 + 1.00 * ramp(tau, 0.5, 4.5) - 0.70 * ramp(tau, 5.0, 9.0) - 0.22 * bump(tau, 8.5, 5.0) + C_ELR * ramp(tau, 13.0, 21.0); }
float aShR(float tau) { return 0.14 - 0.32 * ramp(tau, 0.5, 4.5) + 0.18 * ramp(tau, 5.0, 9.0) + 0.07 * bump(tau, 9.0, 4.0) + C_SHR * ramp(tau, 12.0, 21.0); }
vec2 armRInv(vec2 p, float tau) {
    p = torsoInv(p, tau - 0.9) - C_SHIFTR * ramp(tau, 11.0, 21.0) - vec2(22.0, -30.0) * pumpM(tau);
    p = SH_R + (p - SH_R) / (1.0 - 0.30 * pumpM(tau) + C_RK * ramp(tau, 12.0, 21.0) - 0.05 * bump(tau, 9.0, 4.0));
    p = turn(p, SH_R, aShR(tau), 1.0);
    p = bend(p, EL_R, WR_R - EL_R, aElR(tau - 0.6), 50.0);
    return p;
}
vec2 headInv(vec2 p, float tau) {
    p = torsoInv(p, tau - 1.3);                                                             // the head arrives after the chest
    p.y -= 24.0 * bump(tau, 9.3, 3.5) + C_HEAD * ramp(tau, 12.0, 21.0) + 10.0 * exp(-pow(dCon(tau - 1.2), 2.0) / 0.6) * (1.0 - step(9.0, tau));                         // nod on the landing, chin tucks for the coil
    p = turn(p, NECK, -0.8 * bodyRoll(tau - 1.3) - 0.05 * bump(tau, 9.5, 4.0), 1.0);        // eyes stay level on the target
    return p;
}

// a small flat-grey road chip with an ink edge
vec4 chip(vec2 q, vec2 c, float ang, vec2 sz, float e) {
    vec2 d = rot2(ang) * (q - c);
    float sd = max(abs(d.x) / sz.x + abs(d.y) / sz.y - 1.0, abs(d.y + 0.3 * d.x) / sz.y - 0.75) * min(sz.x, sz.y);
    vec3 fill = d.y < -0.1 * sz.y ? vec3(0.50, 0.52, 0.60) : vec3(0.27, 0.29, 0.37);
    return celShape(sd, fill, INK, 2.2, e);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float tau = figClock(f);
    float air = 1.0 - step(9.0, tau);                         // in the air before the stomp
    float E = 0.30 * ramp(f, 10.4, 13.0) + 0.70 * ramp(f, 16.0, 36.0);                            // energy build
    float land = max(tau - 9.0, 0.0);
    float brk = max(f - 10.2, 0.0);                           // the road breaks as the stomp frame clears
    float stomp = step(9.0, f) * exp(-(f - 9.0) / 2.4);
    float flick = 0.75 + 0.5 * hash11(floor(f / 1.6) + 11.0);

    // ---- camera ----
    float push = ramp(f, 17.0, 36.0);
    vec2 fistNow = fistLFwd(tau);
    vec2 c = mix(vec2(960.0, 548.0), vec2(850.0, 350.0), push);                              // does not follow the fist: the fist travels in frame
    float vh = mix(1000.0, 690.0, push);
    c += air * vec2(5.0 * sin(f * 2.1), 7.0 * sin(f * 3.3 + 1.0));                           // hand-held while it backs away
    c += 18.0 * stomp * vec2(sin(f * 2.3), cos(f * 3.1));
    vh *= 1.0 - 0.04 * stomp;
    c += 1.6 * E * vec2(sin(f * 1.9), cos(f * 2.6));
    vec2 halfW = vec2(vh * 8.0 / 9.0, vh * 0.5) + 2.0;
    c = clamp(c, halfW, REF_SIZE - halfW);
    float roll = 0.010 * air * sin(f * 0.9) + 0.012 * stomp * sin(f * 2.0) - 0.018 * push;
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    // ---- background: the camera backs away up the street until he lands ----
    float back = pow(1.0 - clamp(tau / 9.0, 0.0, 1.0), 1.4);
    float zoom = 1.0 + 0.26 * back;
    vec3 lin = vec3(0.0);
    float jit = hash12(fragCoord + f * 7.0);
    float smear = 0.05 * back;
    for (int i = 0; i < 4; i++) {
        float z = zoom * (1.0 + smear * (float(i) + jit) / 4.0);
        lin += paintLayer(L_BG, VP + (q - VP) / z, e / z).rgb;
    }
    lin *= 0.25;
    vec2 pb = VP + (q - VP) / zoom;

    // ---- the road before he breaks it: clean asphalt, lane dashes streaming away under the retreating camera ----
    float edgeY = 846.0 + (pb.x < 975.0 ? 0.035 * (975.0 - pb.x) : 0.058 * (pb.x - 975.0));
    float onRoad = smoothstep(edgeY, edgeY + 5.0, pb.y);
    vec2 rf = (q - FOOT) * vec2(1.0, 2.4);
    float crackR = 1700.0 * (1.0 - exp(-brk / 2.4)) * (0.8 + 0.4 * valueNoise(vec2(atan(rf.y, rf.x + 1e-4) * 5.0, 3.0)));
    float cover = onRoad * (1.0 - step(10.2, f) * (1.0 - smoothstep(crackR - 60.0, crackR, length(rf))));
    if (cover > 0.0) {
        float dz = 60.0 / max(pb.y - 838.0, 1.0);                                             // depth along the road
        float flow = 2.2 * back * 9.0 / 1.4;                                                  // how far the camera has still to back away
        vec3 road = srgbToLinear(ROAD) * (0.96 + 0.08 * valueNoise(vec2((pb.x - VP.x) * dz * 0.05, (dz + flow) * 5.0)));
        float lx = pb.x - (978.0 + 0.40 * (pb.y - 838.0));
        float dashOn = step(fract((dz + flow) * 0.9 + 0.35), 0.55);
        float dash = (1.0 - smoothstep(0.050, 0.058, abs(lx) / max(pb.y - 838.0, 1.0))) * dashOn * step(840.0, pb.y);
        road = mix(road, srgbToLinear(vec3(0.82, 0.82, 0.85)), dash);
        lin = mix(lin, road, cover);
    }
    // speed lines out of the vanishing point while he is in the air
    vec2 rv = q - VP;
    float ang = atan(rv.y, rv.x + 1e-4);
    float cellA = floor(ang * 60.0);
    float hs = hash12(vec2(cellA, floor(f / 1.5)));
    float streak = step(0.90, hs) * smoothstep(380.0 + 400.0 * hash11(cellA + floor(f / 1.5)), 1000.0, length(rv)) * (1.0 - smoothstep(0.25, 0.4, abs(fract(ang * 60.0) - 0.5)));
    lin = mix(lin, vec3(0.50, 0.62, 0.95), 0.38 * streak * smoothstep(0.0, 0.3, back));

    // ---- figure space ----
    float s = tau < 9.0 ? 1.0 / (2.4 - 1.4 * tau / 9.0) : 1.0;
    vec2 pf = VP + (q - VP) / s;
    float ef = e / s;
    vec2 D = pelvis(tau);

    // his shadow races along the road under him and closes on the foot
    {
        float h = air * (1.0 - exp(-pow(dCon(tau), 2.0) / 0.9));                              // tight on each footfall, wide and pale in the air
        vec2 sc = VP + s * (vec2(895.0, 1052.0) - VP);
        float sd = length((q - sc) / (vec2(210.0, 26.0) * s * (1.0 + 0.5 * h)));
        lin *= 1.0 - 0.62 * (1.0 - 0.6 * h) * (1.0 - smoothstep(0.55, 1.0, sd)) * onRoad * (1.0 - smoothstep(9.0, 10.0, tau));
    }

    // ---- slabs: thrown up by the stomp, three groups on their own springs, then hanging in the slow motion ----
    for (int g = 0; g < 3; g++) {
        float fg = float(g);
        float t0 = 10.2 + 0.6 * fg;
        if (tau <= t0) continue;
        float ss = spring(tau, t0, 1.5 - 0.2 * fg, 6.0 + fg);
        float hang = ramp(tau, 10.5, 21.0);
        vec2 piv = g == 0 ? vec2(700.0, 1010.0) : (g == 1 ? vec2(1090.0, 1010.0) : FOOT);
        vec2 ps = q;
        ps.y += (g == 2 ? 46.0 : 9.0) * hang - 30.0 * (1.0 - ss) + (46.0 + 14.0 * fg) * bump(tau, t0, 5.5) + (10.0 + 8.0 * fg) * sin(3.1416 * clamp((f - 10.0) / (20.0 + 5.0 * fg), 0.0, 1.0));                             // rises out of the road, keeps drifting up
        ps.x -= (g == 2 ? 30.0 : 5.0) * hang * sign(q.x - FOOT.x);
        ps = turn(ps, piv, (g == 0 ? -0.035 : 0.04) * hang + 0.05 * jiggle(tau, t0, 2.0, 5.0) + (g == 0 ? -0.10 : 0.12) * bump(tau, t0, 6.5) + (g == 0 ? -0.004 : 0.005) * max(f - 10.0, 0.0), 1.0);
        ps = FOOT + (ps - FOOT) / max(mix(0.55, 1.0, ss), 0.3);
        float grp = g == 2 ? 1.0 - smoothstep(850.0, 858.0, ps.y) : smoothstep(850.0, 858.0, ps.y) * (g == 0 ? 1.0 - step(880.0, ps.x) : step(880.0, ps.x));
        vec4 sl = paintLayer(L_SLABS, ps, e);
        lin = over(lin, vec4(sl.rgb, sl.a * grp));
    }
    // chips and grit off the stomp: real-time burst, then they hang
    for (int i = 0; i < 16; i++) {
        float fi = float(i);
        float a = -3.1416 * (0.08 + 0.84 * hash11(fi * 3.0 + 1.0));
        float sp = 150.0 + 520.0 * hash11(fi * 5.0 + 2.0);
        float cl = 0.45 * land + 0.32 * brk;                                                  // chips keep falling through the slow motion
        float trav = 1.0 - exp(-cl / 3.2);
        vec2 pos = FOOT + vec2(cos(a) * 1.5, sin(a)) * sp * trav + vec2(0.0, (0.5 + 0.5 * hash11(fi + 21.0)) * cl * cl * 0.9);
        float sz = 6.0 + 15.0 * hash11(fi * 7.0 + 4.0);
        vec4 ch = chip(q, pos, a + cl * 1.6 * (hash11(fi + 60.0) - 0.5) * 0.9, vec2(sz, sz * 0.6), e);
        lin = over(lin, vec4(ch.rgb, ch.a * step(10.2, f)));
    }
    // dust off the landing: flat cel puffs rolling out along the road, thinning as they go
    for (int i = 0; i < 12; i++) {
        float fi = float(i);
        float sgn = i < 6 ? -1.0 : 1.0;
        float dl = 0.5 * land + 0.3 * brk;
        float trav = 1.0 - exp(-dl / (3.0 + 2.0 * hash11(fi + 3.0)));
        vec2 pc = FOOT + vec2(sgn * (90.0 + (260.0 + 420.0 * hash11(fi * 2.0 + 1.0)) * trav), 10.0 - (30.0 + 70.0 * hash11(fi * 4.0 + 2.0)) * trav - 14.0 * hash11(fi));
        float pr = (30.0 + 60.0 * hash11(fi * 6.0 + 5.0)) * (0.35 + 1.1 * trav);
        vec2 dv = (q - pc) * vec2(0.8, 1.7);                                                  // low and long, hugging the road
        float dd = min(length(dv) - pr, length(dv - vec2(sgn * 0.9 * pr, 0.25 * pr)) - 0.7 * pr);
        float soft = 1.0 - smoothstep(-0.7 * pr, 0.05 * pr, dd);
        lin = mix(lin, srgbToLinear(vec3(0.42, 0.45, 0.57)), soft * step(10.2, f) * (1.0 - smoothstep(4.0, 11.0, dl)) * 0.72);
    }

    // the world dims as the fist takes the light; its flicker reaches the street
    vec2 fistQ = VP + s * (fistNow - VP);
    lin *= mix(1.0, 0.40, E);
    lin += lin * CYAN * (1.6 * E + 0.7 * ramp(f, 9.5, 20.0)) * flick * exp(-length(q - fistQ) / 520.0);

    // ---- Yuji, part by part ----
    float figA = 0.0;
    #define LIT(col, pp) ((col) * mix(1.0, 0.60, E) * (1.0 + vec3(0.10, 0.95, 1.25) * E * flick * exp(-length((pp) - fistNow) / 260.0)))

    // back leg: trails long in the leap, heel kicks up on the landing, then the knee swings through
    {
        vec2 p = torsoInv(pf, tau - 0.4);
        float st1 = isMir(tau);
        float dcb = dCon(tau);
        if (st1 > 0.5) p.x = 2.0 * MX - p.x;
        float lB = (tau < 9.0 ? 0.92 + 0.40 * smoothstep(0.3, 2.25, abs(dcb)) : mix(1.38, 0.84, ramp(tau, TS, 10.5))) + 0.30 * ramp(tau, 12.0, 21.0);
        float wB = 1.0 + 0.12 * ramp(tau, 12.0, 21.0);
        p = HIPB + (p - HIPB) / vec2(wB, lB);
        p = turn(p, HIPB, (tau < 9.0 ? 0.05 * dcb : 0.0) - 0.06 * ramp(tau, 12.0, 21.0) + 0.03 * jiggle(tau, 9.0, 2.5, 5.0), 1.0);
        p = sway(p, vec2(1010.0, 600.0), 110.0, 0.10 * jiggle(tau, 9.6, 2.2, 4.0), step(600.0, p.y));        // the shoe flops late
        vec4 c4 = paintLayer(L_LEGB, p, ef);
        lin = over(lin, vec4(LIT(c4.rgb, pf) * 0.86, c4.a)); figA = max(figA, c4.a);
    }
    // arms sit behind the torso's dark side panels
    float trem = 0.010 * E * sin(f * 5.3) + 0.006 * E * sin(f * 8.1);
    vec2 pL = armLInv(pf, tau, trem);
    {
        float sq = 1.0 - 0.05 * ramp(tau, 13.0, 21.0) * (0.7 + 0.3 * sin(f * 4.0));                        // the fist clenches harder
        vec2 p = stretch(pL, FIST_L, vec2(sq, 1.0 / sq), ellipseMask(pL, FIST_L, vec2(62.0, 66.0), 20.0));
        vec4 c4 = paintLayer(L_ARML, p, ef);
        vec3 col = c4.rgb * mix(1.0, 0.60, E) * (1.0 + vec3(0.0, 0.30, 0.50) * E * flick);          // lit by its own fist, kept inside the cel range
        col += c4.rgb * CYAN * 0.15 * flick * exp(-length(pL - FIST_L) / 90.0);                // the fist's own glow on the skin
        lin = over(lin, vec4(col, c4.a)); figA = max(figA, c4.a);
    }
    {
        vec2 p = armRInv(pf, tau);
        vec4 c4 = paintLayer(L_ARMR, p, ef);
        lin = over(lin, vec4(LIT(c4.rgb, pf), c4.a)); figA = max(figA, c4.a);
    }
    float crawl0 = floor(f / 1.6);
    // tongues of the energy: born at the fist, travel up and back, thin out and die (each its own 5-7 frame life)
    for (int i = 0; i < 7; i++) {
        float fi = float(i);
        float life = 5.0 + 2.0 * hash11(fi + 3.0);
        float ph = fract(f / life + hash11(fi * 7.0 + 1.0));
        float gen = floor(f / life + hash11(fi * 7.0 + 1.0));
        float ta = -1.5708 + (hash11(fi * 3.0 + gen * 5.0) - 0.5) * 2.6 - 0.5;
        vec2 dir = vec2(cos(ta), sin(ta));
        vec2 a0 = FIST_L + dir * (46.0 + 150.0 * ph * (0.6 + 0.8 * E)) + vec2(-30.0, -60.0) * ph * ph;
        float len = (38.0 + 50.0 * hash11(fi + gen)) * (0.5 + 0.9 * E + 0.4 * air) * (1.0 - 0.6 * ph);
        vec2 dq = pL - a0;
        float h = clamp(dot(dq, dir) / len, 0.0, 1.0);
        vec2 side = vec2(-dir.y, dir.x);
        float dd = length(dq - dir * len * h - side * (16.0 * sin(h * 3.1416) * (hash11(gen + fi) - 0.5) * 2.0 + 5.0 * sin(h * 7.0 + gen + floor(f / 1.6)))) - 10.0 * pow(sin(3.1416 * clamp(0.08 + 0.92 * h, 0.0, 1.0)), 0.7) * (1.0 - h * 0.5) * (1.0 - ph) * (0.6 + 0.6 * E);
        vec4 tg = celShape(dd, vec3(0.16, 0.86, 0.98), vec3(0.02, 0.36, 0.70), 2.4, ef);
        lin = over(lin, vec4(tg.rgb * 1.2, tg.a * step(0.15, hash11(fi + gen * 3.0)) * smoothstep(0.0, 0.08, ph)));
    }
    // torso: chest heaves, the hood and the jacket hem follow late
    vec2 pT = torsoInv(pf, tau);
    {
        vec2 p = pT;
        float hoodM = max(ellipseMask(p, vec2(925.0, 190.0), vec2(75.0, 120.0), 40.0), ellipseMask(p, vec2(1140.0, 215.0), vec2(55.0, 95.0), 30.0));
        float aHood = (0.06 * sin(tau * 1.9 + 1.0) + 0.10 * sin(3.1416 * (tau - 1.6) / 4.5)) * air + 0.10 * jiggle(tau, 10.2, 1.7, 3.2) - 0.05 * (bodyRoll(tau) - bodyRoll(tau - 3.0)) * 20.0 + 0.012 * sin(f * 0.55);
        p = sway(p, vec2(1040.0, 330.0), 240.0, aHood, hoodM);
        p.y += 7.0 * hoodM * (pelvis(tau).y - pelvis(tau - 2.5).y) / 30.0;                                 // the hood is left behind when the body drops
        float hemM = smoothstep(340.0, 430.0, p.y);
        p = sway(p, vec2(960.0, 330.0), 150.0, 0.07 * jiggle(tau, 9.8, 2.0, 3.5) + 0.03 * sin(tau * 2.3) * air + 0.008 * sin(f * 0.7), hemM);
        p = stretch(p, vec2(1010.0, 400.0), vec2(1.0 + 0.012 * sin(f * 0.8), 1.0 + 0.02 * bump(tau, 9.0, 3.0)), 1.0 - hemM);
        vec4 c4 = paintLayer(L_TORSO, p, ef);
        lin = over(lin, vec4(LIT(c4.rgb, pf), c4.a)); figA = max(figA, c4.a);
    }
    // front leg: tucked high in the leap, shoots out, lands; then the ankle is nailed to the road and the knee takes the weight
    {
        vec2 p = pf;
        if (tau < 9.0) {
            p -= D;
            float dc = dCon(tau);
            if (isMir(tau) > 0.5) p.x = 2.0 * MX - p.x;        // the middle footfall is the other leg: drawn mirrored
            if (dc >= 0.0) {                                  // planted (full length, on the road), then pushes off and folds up behind him
                float po = ramp(dc, 0.5, 2.25);
                p = turn(p, HIPF, -0.10 * po, 1.0);
                p = HIPF + (p - HIPF) / vec2(1.0 - 0.08 * po, mix(1.0, 0.56, po));
            } else {                                          // comes through tucked and shoots out to the next footfall
                float ext = pow(1.0 + dc / 2.25, 2.0);
                p = turn(p, HIPF, 0.15 * (1.0 - ext), 1.0);
                p = HIPF + (p - HIPF) / vec2(mix(1.08, 1.0, ext), mix(0.52, 1.0, ext));
            }
        } else if (p.y < ANK.y) {
            vec2 Dh = D + vec2(0.0, 4.0 * ramp(tau, 11.5, 21.0));
            float ky = 1.0 - Dh.y / 402.0;
            float tt = clamp((ANK.y - p.y) / (402.0 * ky), 0.0, 1.4);
            p = vec2(p.x - Dh.x * tt, ANK.y + (p.y - ANK.y) / ky);
            float bulge = 1.0 + 0.9 * (1.0 / ky - 1.0) * sin(3.1416 * clamp(tt, 0.0, 1.0));           // the knee comes at us: wider where it folds
            p.x = 860.0 + (p.x - 860.0) / bulge;
            p.x += 7.0 * jiggle(tau, 9.0, 2.6, 4.5) * sin((ANK.y - p.y) / 70.0) * smoothstep(0.0, 0.2, tt);   // the shock runs up the loose trouser
        } else {
            p = stretch(p, vec2(880.0, 1048.0), vec2(1.0 + 0.05 * bump(tau, 9.0, 2.5), 1.0 - 0.05 * bump(tau, 9.0, 2.5)), 1.0);   // the shoe squashes
        }
        vec4 c4 = paintLayer(L_LEGF, p, ef);
        lin = over(lin, vec4(LIT(c4.rgb, pf), c4.a)); figA = max(figA, c4.a);
    }
    // head: hair spikes whip late, eyes wince on the hit and narrow, the jaw works
    {
        vec2 p = headInv(pf, tau);
        float hairM = (1.0 - smoothstep(150.0, 185.0, p.y)) ;
        float aHair = (0.04 * sin(tau * 2.6) + 0.07 * sin(3.1416 * (tau - 1.2) / 4.5)) * air + 0.13 * jiggle(tau, 10.4, 2.4, 3.6) + 0.012 * sin(f * 0.6 + 1.0);
        p = sway(p, vec2(1040.0, 190.0), 150.0, aHair, hairM);
        p = stretch(p, vec2(1040.0, 175.0), vec2(1.0, 1.0 + 0.06 * air * (0.6 + 0.4 * sin(tau * 3.1)) - 0.10 * bump(tau, 9.4, 3.0) + 0.03 * ramp(tau, 13.0, 21.0)), hairM);
        vec2 pe = p;                                                                               // face position before the mouth moves
        float jawO = 1.0 - 0.30 * bump(tau, 8.8, 3.2) + 0.22 * bump(tau, 1.0, 6.0) + C_JAW * ramp(tau, 13.0, 21.0);
        p = jaw(p, MOUTH, vec2(32.0, 14.0), jawO);
        p = slide(p, EYE_L, vec2(15.0, 10.0), vec2(-3.0, 2.5) * ramp(tau, 11.0, 14.0));           // the eyes drop to the target
        p = slide(p, EYE_R, vec2(14.0, 10.0), vec2(-3.0, 2.5) * ramp(tau, 11.0, 14.0));
        p = blink(p, EYE_L, vec2(22.0, 12.0), 1.0 - 0.30 * ramp(tau, 13.0, 20.0));
        p = blink(p, EYE_R, vec2(22.0, 12.0), 1.0 - 0.30 * ramp(tau, 13.0, 20.0));
        vec4 c4 = paintLayer(L_HEAD, p, ef);
        vec3 col = c4.rgb;
        float rim = c4.a * (1.0 - paintLayer(L_HEAD, pe + vec2(-9.0, 3.0), ef).a) * step(pe.y, 300.0);     // light of the fist on the near edge of hair and cheek
        col = mix(col, c4.rgb * vec3(0.5, 1.5, 1.9) + vec3(0.0, 0.10, 0.16), 0.75 * rim * E * flick);
        col += c4.rgb * CYAN * 0.55 * E * flick * (1.0 - smoothstep(930.0, 1050.0, pe.x));
        lin = over(lin, vec4(LIT(col, pf), c4.a)); figA = max(figA, c4.a);
    }

    // ---- energy: the drawn lightning rides the fist, crawls on twos, throws bigger arcs as it builds ----
    float crawl = floor(f / 1.6);
    vec2 pA = pL + 5.0 * (0.4 + E) * vec2(valueNoise(vec3(pL * 0.02, crawl)) - 0.5, valueNoise(vec3(pL * 0.02 + 9.0, crawl)) - 0.5);
    if (hash11(crawl * 2.3 + 4.0) > 0.55) pA.x = 2.0 * FIST_L.x - pA.x;                                        // a different drawing every step
    pA = FIST_L + rot2((hash11(crawl * 1.3 + 2.0) - 0.5) * 0.6) * (pA - FIST_L) / (0.92 + 0.22 * hash11(crawl + 8.0) + 0.14 * E);
    // in the leap the lightning streams off behind the fist
    pA.y += 0.25 * air * max(FIST_L.y - pA.y, 0.0) * (0.5 + 0.5 * sin(crawl * 2.0));
    vec4 au = paintLayer(L_AURA, pA, ef);
    float offHead = 1.0 - ellipseMask(headInv(pf, tau), vec2(1040.0, 190.0), vec2(150.0, 170.0), 50.0);
    au.a *= offHead * (1.0 - smoothstep(760.0, 836.0, pA.x));                                              // no straight cut where the art met the body
    float dA = layerDist(L_AURA, pA);
    float outA = max(dA, 0.0) + 100.0 * (1.0 - offHead);
    float rF = length(q - fistQ);
    lin += CYAN * (0.10 + 0.30 * E) * flick * exp(-rF * rF / (2.0 * 150.0 * 150.0 * s * s));               // one round soft glow
    lin += CYAN * 0.55 * exp(-outA / 4.0) * (1.0 - smoothstep(20.0, 40.0, outA));                           // tight rim on the arcs
    lin = over(lin, vec4(au.rgb * (0.9 + 0.3 * flick), au.a));
    // sparks drawn in toward the fist
    vec2 qf = q - fistQ;
    float sa = atan(qf.y, qf.x + 1e-4);
    float sid = floor(sa * 9.0);
    float sr = fract(hash11(sid + 40.0) - f / 14.0);
    float sd2 = abs(length(qf) - (40.0 + 300.0 * sr));
    float spark = exp(-sd2 * sd2 / 30.0) * (1.0 - abs(fract(sa * 9.0) - 0.5) * 2.0) * step(0.45, hash11(sid + 5.0));
    lin += CYAN * 1.6 * spark * E * (1.0 - sr);

    // ---- the stomp: ONE hard two-tone frame (ink needles behind him), then straight back ----
    float hit = step(9.0, f) * (1.0 - step(10.2, f));
    if (hit > 0.5) {
        vec2 r1 = q - FOOT;
        float an = atan(r1.y, r1.x + 1e-4);
        float needle = step(0.72, hash11(floor(an * 36.0))) * smoothstep(200.0, 480.0, length(r1) + 160.0 * hash11(floor(an * 36.0) + 9.0)) * (1.0 - smoothstep(0.15, 0.4, abs(fract(an * 36.0) - 0.5)));
        vec3 two = vec3(step(0.16, luminance(lin)));
        two = mix(two, vec3(0.75, 0.97, 1.0), au.a);
        lin = mix(mix(vec3(0.96, 0.98, 1.0), vec3(0.02, 0.02, 0.05), needle), two, max(figA, au.a));
    }
    return lin;
}
