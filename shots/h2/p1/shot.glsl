// h2 p1: Yuji sprints through the fire, side view, tracking camera. 36 frames, f fractional (30 fps sampling).
// The reference is doubled: rows 0..1080 are the key art (figure part layers), rows 1080..2160 the same plate with
// him painted out, which scrolls and wraps behind him.
// The figure is a jointed rig (see ../RIG.md): two-bone IK legs whose planted foot rides the ground exactly,
// rigid limb pieces with round joint caps, body bob/lean/twist, late head, hair, hood.
// Foot contacts on the beats: near foot f0, far f9, near f18, far f27. White slashes on 9, 18, 27.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.22

const float PW = 1920.0;
const float PH = 1080.0;
const float CYC = 18.0;                         // frames per full stride cycle (two steps)
const float ST = 0.28;                          // share of a leg's cycle spent on the ground
const float TRAVEL = 680.0;                     // figure px the planted foot rides back during stance
const float SC = 0.82;                          // the figure is drawn at this scale about G so he can run tall
const vec2  G = vec2(890.0, 1006.0);            // ground anchor of that scale
const float GH = 470.0;                         // hip height above the ankle line while running (art: 300, a deep lunge)
const float RAISE = 170.0;                      // so the body rides this much higher than drawn
const float VG = SC * TRAVEL / (ST * CYC);      // ground speed on screen, px per frame: the plate scrolls by exactly this

// skeleton, reference px (measured from the art, see RIG.md)
const vec2 HN = vec2(890.0, 625.0), KN = vec2(1170.0, 710.0), AN = vec2(1290.0, 925.0);     // near leg (drawn forward, planted)
const vec2 HF = vec2(895.0, 612.0), KF = vec2(650.0, 665.0),  AF = vec2(395.0, 705.0);      // far leg (drawn trailing)
const vec2 SN = vec2(1040.0, 275.0), EN = vec2(800.0, 265.0),  FN = vec2(640.0, 370.0);     // near arm (drawn back)
const vec2 SF = vec2(1165.0, 335.0), EF = vec2(1275.0, 515.0), FF = vec2(1405.0, 395.0);    // far arm (drawn forward)
const vec2 NECK = vec2(1262.0, 318.0);
const vec2 PELV = vec2(890.0, 620.0);
const vec2 WAIST = vec2(1010.0, 480.0);
const vec2 SPINE = vec2(0.774, -0.633);

// body state for this frame (set in shot())
vec2 gT; float gLean; float gWaist;

vec2 dirA(float a) { return vec2(cos(a), sin(a)); }
float angOf(vec2 v) { return atan(v.y, v.x + 1e-6); }

// inverse of a rigid piece: drawn joint P0 now sits at Pp, turned by rot (clockwise on screen), stretched by s along ax
vec2 rig(vec2 p, vec2 P0, vec2 Pp, float rot, vec2 ax, float s) {
    vec2 l = rot2(-rot) * (p - Pp);
    return P0 + l + ax * dot(l, ax) * (1.0 / s - 1.0);
}
// keep one side of the plane through joint J (normal n, side sgn) plus a round cap of radius R around the joint
float capMask(vec2 s, vec2 J, vec2 n, float R, float sgn) {
    float pl = smoothstep(-1.5, 1.5, sgn * dot(s - J, n));
    float cap = 1.0 - smoothstep(R - 1.5, R + 1.5, length(s - J));
    return max(pl, cap);
}
vec4 PL(int L, vec2 s, float e, vec4 bb) {
    if (s.x < bb.x || s.y < bb.y || s.x > bb.z || s.y > bb.w || s.y > PH - 0.6) return vec4(0.0);
    return paintLayer(L, s, e);
}
vec4 ov4(vec4 d, vec4 s) { return vec4(mix(d.rgb, s.rgb, s.a), d.a + s.a * (1.0 - d.a)); }

// ---------------------------------------------------------------- timing curves (all functions of time, called late)
float bobAt(float f) {
    float x = pow(fract(f / 9.0), 0.75);
    float A = 15.0 + 5.0 * ramp(f, 16.0, 24.0);
    return A * sin(6.28318 * x) + 3.0 * sin(12.56637 * x + 0.8) - 2.2;
}
float leanAt(float f) { return 0.030 * sin(6.28318 * (fract(f / 9.0) - 0.08)) + 0.045 * ramp(f, 25.0, 34.0); }
float waistAt(float f) { return 0.065 * sin(6.28318 * f / CYC + 0.5) + 0.012 * sin(6.28318 * f / 9.0 + 1.3); }
vec2 f2s(vec2 X) { return G + (X - G) * SC; }                 // figure space -> screen (reference) space
float armN(float f) { return 0.5 - 0.5 * cos(6.28318 * (f - 1.0) / CYC); }       // 0 = back (as drawn) .. 1 = forward
float armF(float f) { return 0.5 + 0.5 * cos(6.28318 * (f - 1.4) / CYC); }       // 1 = forward (as drawn) .. 0 = back

// chest point of the art -> where it is now
vec2 fwdChest(vec2 X) {
    X = WAIST + rot2(gWaist) * (X - WAIST);
    X = PELV + rot2(gLean) * (X - PELV);
    return X + gT;
}
vec2 fwdHip(vec2 X) { return PELV + rot2(gLean) * (X - PELV) + gT; }
// screen point -> body-layer source
vec2 invBody(vec2 p) {
    vec2 q = p - gT;
    q = PELV + rot2(-gLean) * (q - PELV);
    float w = smoothstep(-70.0, 70.0, dot(q - WAIST, SPINE));
    return WAIST + rot2(-gWaist * w) * (q - WAIST);
}

// ---------------------------------------------------------------- the stride: ankle path relative to the hip
const vec3 SK[11] = vec3[11](
    vec3(-218.5, 457.3, 0.10), vec3(-327.5, 391.6, 0.95), vec3(-420.0, 300.0, 1.50), vec3(-400.0, 215.0, 1.90),
    vec3(-290.0, 170.0, 1.80), vec3(-130.0, 190.0, 1.40), vec3(40.0, 250.0, 0.90),   vec3(190.0, 320.0, 0.35),
    vec3(265.0, 418.0, -0.12), vec3(235.0, 470.0, 0.0),   vec3(16.4, 470.0, 0.0));
// u = 0 contact (foot flat) .. ST toe-off .. 1 next contact. Returns ankle xy (x forward, y down from the hip) and
// the foot's angle (0 flat, + toes down). kick lifts the recovery higher.
vec3 legPath(float u, float kick) {
    if (u < ST) {
        float rf = 0.95 * smoothstep(0.6 * ST, ST, u);
        vec2 B = vec2(370.0 - TRAVEL * u / ST, GH + 75.0);                 // ball of the foot: on the ground, riding it
        return vec3(B + rot2(rf) * vec2(-135.0, -75.0), rf);
    }
    float x = (u - ST) / (1.0 - ST) * 8.0;
    int i = int(min(floor(x), 7.0));
    float t = x - float(i);
    vec3 p0 = SK[i], p1 = SK[i + 1], p2 = SK[i + 2], p3 = SK[i + 3];
    vec3 r = 0.5 * (2.0 * p1 + (p2 - p0) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (3.0 * p1 - p0 - 3.0 * p2 + p3) * t * t * t);
    float lift = sin(3.14159 * clamp((u - ST) / (1.0 - ST), 0.0, 1.0));
    r.y = GH - (GH - r.y) * (1.0 + kick * lift);
    return r;
}
void legIK(vec2 Hp, vec2 At, float L1, float L2, out float th1, out float th2, out vec2 Kp, out vec2 Ap) {
    vec2 dv = At - Hp;
    float d = clamp(length(dv), abs(L1 - L2) + 2.0, L1 + L2 - 1.0);
    float base = atan(dv.y, dv.x + 1e-6);
    float ca = clamp((L1 * L1 + d * d - L2 * L2) / (2.0 * L1 * d), -1.0, 1.0);
    th1 = base - acos(ca);                                             // knee to the front
    Kp = Hp + L1 * dirA(th1);
    Ap = Hp + d * dirA(base);
    th2 = angOf(Ap - Kp);
}
// A leg = thigh, shin, foot: three rigid pieces of one layer, round caps at knee and ankle.
vec4 paintLeg(int L, vec2 p, float e, vec4 bb, vec2 H0, vec2 K0, vec2 A0, float rf0, vec2 Hp, vec2 At, float rf,
              float s1, float s2, float Rk, float Ra, float flut) {
    vec2 a1 = normalize(K0 - H0), a2 = normalize(A0 - K0);
    float th1, th2; vec2 Kp, Ap;
    legIK(Hp, At, length(K0 - H0) * s1, length(A0 - K0) * s2, th1, th2, Kp, Ap);
    float r1 = th1 - angOf(a1), r2 = th2 - angOf(a2);
    vec4 col = vec4(0.0);
    // shin (with the torn cuff, which flutters late)
    vec2 s = rig(p, K0, Kp, r2, a2, s2);
    float along = dot(s - K0, a2) / length(A0 - K0);
    s = K0 + rot2(-flut * smoothstep(0.35, 1.0, along) * (1.0 - smoothstep(1.0, 1.15, along))) * (s - K0);
    vec4 c = PL(L, s, e, bb);
    c.a *= capMask(s, K0, a2, Rk, 1.0) * capMask(s, A0, a2, Ra, -1.0);
    col = ov4(col, c);
    // foot
    s = rig(p, A0, Ap, rf - rf0, a2, 1.0);
    c = PL(L, s, e, bb);
    c.a *= capMask(s, A0, a2, Ra, 1.0);
    col = ov4(col, c);
    // thigh over the knee
    s = rig(p, H0, Hp, r1, a1, s1);
    c = PL(L, s, e, bb);
    c.a *= capMask(s, K0, a1, Rk, -1.0);
    col = ov4(col, c);
    return col;
}
// Drawn under each traced leg (README 2b): a clean trouser leg, thigh and shin as tapered capsules in the art's flat
// trouser colour with a thin ink line, so the torn traced cloth sits on a readable leg with a clear knee bend.
float tcap(vec2 p, vec2 a, vec2 b, float ra, float rb) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    return length(pa - ba * h) - mix(ra, rb, h);
}
vec4 legUnder(vec2 p, float e, vec2 H0, vec2 K0, vec2 A0, vec2 Hp, vec2 At, float s1, float s2, float rk) {
    float th1, th2; vec2 Kp, Ap;
    legIK(Hp, At, length(K0 - H0) * s1, length(A0 - K0) * s2, th1, th2, Kp, Ap);
    vec2 Ak = Ap + 0.12 * (Kp - Ap);                                       // stop above the shoe
    float d = min(tcap(p, Hp, Kp, 62.0, rk), tcap(p, Kp, Ak, rk - 4.0, 36.0));
    return celShape(d, vec3(0.149, 0.127, 0.19), vec3(0.075, 0.066, 0.09), 4.0, e);
}
// An arm = sleeve (upper arm) over forearm + fist, round cap at the elbow.
vec4 paintArm(int L, vec2 p, float e, vec4 bb, vec2 S0, vec2 E0, vec2 F0, vec2 Sp, float th1, float th2, float Re) {
    vec2 a1 = normalize(E0 - S0), a2 = normalize(F0 - E0);
    vec2 Ep = Sp + length(E0 - S0) * dirA(th1);
    vec4 col = vec4(0.0);
    vec2 s = rig(p, E0, Ep, th2 - angOf(a2), a2, 1.0);
    vec4 c = PL(L, s, e, bb);
    c.a *= capMask(s, E0, a2, Re, 1.0);
    col = ov4(col, c);
    s = rig(p, S0, Sp, th1 - angOf(a1), a1, 1.0);
    c = PL(L, s, e, bb);
    c.a *= capMask(s, E0, a1, Re, -1.0);
    col = ov4(col, c);
    return col;
}

// a drawn eyelid over the traced eye: the face's own flat skin down to one lash line (no rim)
vec3 lid(vec3 col, vec2 p, vec2 c, vec2 r, float tilt, float open, vec3 skin, vec3 ink, float e) {
    if (open > 0.98) return col;
    vec2 u = (rot2(-tilt) * (p - c)) / r;
    float ax = abs(u.x);
    if (ax > 1.25 || abs(u.y) > 1.8) return col;
    float arch = sqrt(max(1.0 - min(ax, 1.0) * min(ax, 1.0), 0.0));
    float top = -1.05 * arch - 0.35;
    float yl = mix(0.75 * arch, top + 0.3, clamp(open, 0.0, 1.0));
    float px = e / r.y;
    float amt = 1.0 - smoothstep(0.9, 0.98, open);
    float side = 1.0 - smoothstep(1.0, 1.2, ax);
    float cover = (1.0 - smoothstep(yl - px, yl + px, u.y)) * smoothstep(top - px, top + px, u.y) * side * amt;
    col = mix(col, skin, cover);
    float w = (0.12 + 0.10 * (1.0 - open)) * (0.5 + 0.5 * arch);
    float ln = (1.0 - smoothstep(w - px, w + px, abs(u.y - yl))) * (1.0 - smoothstep(0.95, 1.12, ax)) * amt;
    return mix(col, ink, ln);
}

vec3 plateTap(float x, float y, float e) {
    x = mod(x, PW);
    vec3 a = paintLayer(L_BG, vec2(clamp(x, 0.5, PW - 0.5), y + PH), e).rgb;
    float w = smoothstep(0.0, 160.0, x) * (1.0 - smoothstep(PW - 160.0, PW, x));
    if (w < 0.999) {
        float x2 = mod(x + 0.5 * PW, PW);
        a = mix(paintLayer(L_BG, vec2(clamp(x2, 0.5, PW - 0.5), y + PH), e).rgb, a, w);
    }
    return a;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float tb = mod(f, 9.0);
    float beat = floor(f / 9.0);
    float hitOn = step(0.5, beat);
    float land = exp(-tb / 1.3);                       // every foot contact

    // ---- body state ----
    gT = vec2(0.0, bobAt(f) - RAISE);
    gLean = leanAt(f);
    gWaist = waistAt(f - 1.5);
    float uN = fract(f / CYC);
    float uF = fract(f / CYC + 0.5);
    float kick = 0.10 * ramp(f, 14.0, 22.0);
    float amp = mix(0.86, 1.0, ramp(f, 14.0, 22.0));

    // ---- camera: wide tracking, whip in on the third beat, push to the face on the fourth ----
    float s1 = ramp(f, 17.4, 19.4);
    float s2 = ramp(f, 26.6, 36.0); s2 = s2 * (0.4 + 0.6 * s2);
    vec2 c = vec2(mix(940.0, 885.0, f / 18.0), 566.0);                // the camera falls behind: he gains on the frame
    float vh = mix(985.0, 930.0, clamp(f / 18.0, 0.0, 1.0));
    c = mix(c, vec2(1050.0 - 2.5 * (f - 18.0), 440.0), s1); vh = mix(vh, 650.0 - 3.0 * (f - 18.0), s1);
    c = mix(c, vec2(1150.0, 360.0), s2);                   vh = mix(vh, 600.0, s2);
    float tight = vh / 1000.0;
    c.y += (0.30 + 0.35 * s2) * SC * bobAt(f - 1.0);
    vh *= 1.0 - 0.045 * exp(-tb / 1.4) * hitOn;
    c += (2.0 + 8.0 * land) * tight * vec2(sin(f * 2.3 + 1.0), cos(f * 3.1));
    vec2 hw = vec2(vh * 8.0 / 9.0, vh * 0.5) + 3.0;
    c = clamp(c, hw, vec2(PW, PH) - hw);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.006 * sin(f * 0.35) * (1.0 - s2), e);
    q = clamp(q, vec2(0.5), vec2(PW - 0.5, PH - 0.5));
    vec2 qf = G + (q - G) / SC;                                       // the same point in figure space
    float ef = e / SC;
    vec2 uv = fragCoord / iResolution.xy;

    // ---- the fire and the road streak past, blurred along the run. The road moves at exactly VG ----
    float gnd = smoothstep(884.0, 912.0, q.y);
    float speed = mix(0.58 * VG, VG, gnd);
    float y = clamp(q.y, 1.5, PH - 0.5);
    vec3 lin = vec3(0.0);
    for (int i = 0; i < 5; i++) {
        float o = (float(i) - 2.0 + hash12(fragCoord + f) - 0.5) / 5.0;
        lin += plateTap(q.x + speed * (f + 0.5 * o) + 300.0, y, e);
    }
    lin /= 5.0;
    // flames lick upward and flare behind him on each landing
    lin *= 1.0 + (0.10 + 0.10 * land) * sin(q.y * 0.012 - t * 14.0 + 2.0 * fbm(vec2(q.x * 0.004 + f * 0.3, q.y * 0.004), 2)) * (1.0 - gnd);

    // ---- legs: where the hips are, where the ankles must be ----
    vec2 hipN = fwdHip(HN) + vec2(9.0 * cos(6.28318 * uN), 0.0);
    vec2 hipF = fwdHip(HF) + vec2(9.0 * cos(6.28318 * uF), 0.0);
    vec2 nomN = HN - vec2(0.0, RAISE), nomF = HF - vec2(0.0, RAISE);
    vec3 pn = legPath(uN, kick);
    vec3 pf = legPath(uF, kick * 0.7);
    float swN = smoothstep(ST, ST + 0.12, uN) * (1.0 - smoothstep(0.90, 1.0, uN));
    float swF = smoothstep(ST, ST + 0.12, uF) * (1.0 - smoothstep(0.90, 1.0, uF));
    vec2 tgtN = nomN + pn.xy + (hipN - nomN) * swN;                   // planted: no body motion in it at all
    vec2 tgtF = nomF + pf.xy + (hipF - nomF) * swF;

    // ---- shadows on the road: a tight one fused to each planted sole, a soft one under the body ----
    float plantN = step(uN, ST) * (1.0 - smoothstep(0.7 * ST, ST, uN));
    float plantF = step(uF, ST) * (1.0 - smoothstep(0.7 * ST, ST, uF));
    float air = 1.0 - max(step(uN, ST), step(uF, ST));
    vec2 dS = (q - vec2(G.x + 50.0, 1003.0)) / vec2(300.0 - 60.0 * air, 18.0 - 6.0 * air);
    lin *= 1.0 - (0.34 - 0.14 * air) * exp(-dot(dS, dS)) * gnd;
    dS = (q - f2s(vec2(nomN.x + mix(370.0 - TRAVEL * uN / ST, pn.x + 70.0, 0.5) , 1008.0))) / vec2(125.0, 13.0);
    lin *= 1.0 - 0.9 * plantN * (1.0 - smoothstep(0.5, 1.0, dot(dS, dS)));
    dS = (q - f2s(vec2(nomF.x + mix(370.0 - TRAVEL * uF / ST, pf.x + 70.0, 0.5), 993.0))) / vec2(115.0, 12.0);
    lin *= 1.0 - 0.86 * plantF * (1.0 - smoothstep(0.5, 1.0, dot(dS, dS)));

    // ---- embers ----
    for (int i = 0; i < 2; i++) {
        float sc = i == 0 ? 90.0 : 55.0;
        vec2 g = vec2(q.x + (120.0 + 60.0 * float(i)) * f, q.y + 9.0 * f) / sc;
        vec2 id = floor(g);
        vec3 r = hash32(id + 31.0 * float(i));
        vec2 o = (g - id - 0.2 - 0.6 * r.xy) * vec2(0.16, 1.0);
        float m = exp(-dot(o, o) / (0.0016 + 0.003 * r.z)) * step(0.86, r.z);
        lin += srgbToLinear(vec3(1.0, 0.86, 0.35)) * m * 0.9 * (1.0 - gnd);
    }

    // ---- the road answers: dust torn up at every contact (behind the feet), left behind with the ground ----
    for (int k = -1; k < 4; k++) {
        float fc = 9.0 * float(k);
        float a = f - fc;
        if (a < 0.0 || a > 9.0) continue;
        bool nearFoot = (k & 1) == 0;
        vec2 c0 = f2s(vec2((nearFoot ? HN.x : HF.x) + 300.0, nearFoot ? 1006.0 : 993.0));
        // a low wedge of dust torn off the road, two tones, left behind
        for (int j = 0; j < 3; j++) {
            float fj = float(j);
            vec3 h = hash32(vec2(fj * 7.3 + 1.0, float(k) * 3.1 + 5.0));
            vec2 pc = c0 + vec2(-VG * a * (0.72 + 0.09 * fj) - 30.0 * fj, -(5.0 + 7.0 * fj) * (1.0 - exp(-a / 2.5)) - 2.0);
            float r = (16.0 + 9.0 * fj + 8.0 * h.x) * (1.0 - exp(-a / 1.0)) * (1.0 - 0.6 * smoothstep(3.0, 8.0, a));
            vec2 dd = (q - pc) / vec2(2.6, 1.0);
            float d = length(dd) - r + 2.5 * sin(dd.x * 0.5 + fj * 2.0 + float(k));
            float al = (1.0 - smoothstep(-1.0, 1.0, d)) * (1.0 - smoothstep(3.5, 7.5, a)) * step(q.y, 1010.0);
            lin = mix(lin, srgbToLinear(mix(vec3(0.42, 0.40, 0.44), vec3(0.30, 0.29, 0.34), step(0.0, dd.y + 0.3 * r))), al * 0.85);
        }
    }

    // ---- far arm (behind everything) ----
    vec3 farTint = vec3(0.80, 0.76, 0.84);
    {
        float sw = armF(f) , sl = armF(f - 1.2);
        float th1 = radians(58.6 + 76.0 * amp * (1.0 - sw));
        float th2 = th1 + radians(-101.0 + 31.0 * (1.0 - sl));
        vec2 Sp = fwdChest(SF) + vec2(11.0 * cos(6.28318 * (f - 1.5) / CYC), 0.0);
        vec4 a = paintArm(L_FARM, qf, ef, vec4(1150.0, 320.0, 1475.0, 585.0), SF, EF, FF, Sp, th1, th2, 46.0);
        a.rgb *= farTint;
        lin = over(lin, a);
    }
    // ---- far leg ----
    {
        float fl = 0.10 * sin(f * 1.9 + 1.0) + 0.12 * sin(6.28318 * (uF - 0.12));
        vec4 u = legUnder(qf, ef, HF, KF, AF, hipF, tgtF, 1.14, 0.97, 50.0);
        u.rgb *= farTint;
        lin = over(lin, u);
        vec4 a = paintLeg(L_FLEG, qf, ef, vec4(170.0, 540.0, 1000.0, 870.0), HF, KF, AF, 2.0, hipF, tgtF, pf.z, 1.14, 0.97, 46.0, 32.0, fl);
        a.rgb *= farTint;
        lin = over(lin, a);
    }
    // pelvis: trouser cloth that always joins the two thigh roots under the jacket
    {
        vec2 pc = fwdHip(vec2(885.0, 612.0));
        float d = length((qf - pc) / vec2(1.0, 0.85)) - 52.0;
        lin = mix(lin, srgbToLinear(vec3(0.157, 0.133, 0.196)), 1.0 - smoothstep(-1.0, 1.0, d));
    }
    // ---- near leg ----
    {
        float fl = 0.09 * sin(f * 2.1) + 0.12 * sin(6.28318 * (uN - 0.12));
        lin = over(lin, legUnder(qf, ef, HN, KN, AN, hipN, tgtN, 1.0, 1.0, 56.0));
        vec4 a = paintLeg(L_NLEG, qf, ef, vec4(715.0, 470.0, 1545.0, 1048.0), HN, KN, AN, 0.0, hipN, tgtN, pn.z, 1.0, 1.0, 56.0, 30.0, fl);
        lin = over(lin, a);
    }

    // ---- head: rides the chest late, stays level, jaw works with the breath, yells on the last beat ----
    {
        float fh = f - 2.5;
        float xs = fract(fh / 9.0);
        float yell = ramp(f, 26.5, 30.5);
        float nod = 0.065 * sin(6.28318 * (xs - 0.05)) + 0.02 * sin(6.28318 * f / 13.0) - 0.05 * yell;
        float aH = 0.35 * (leanAt(fh) + gWaist) + nod;
        vec2 Np = fwdChest(NECK) + vec2(7.0 * yell + 4.0 * sin(6.28318 * (xs + 0.2)), 0.6 * (bobAt(fh) - gT.y) + 0.6 * (bobAt(fh) - bobAt(f)) - 6.0 * max(0.0, sin(6.28318 * (xs - 0.1))));   // head lags the body: dips after contact, lifts at push-off
        vec2 s = NECK + rot2(-aH) * (qf - Np);
        // hair: roots late, tips later, wind flutter
        float hw1 = 1.0 - smoothstep(205.0, 250.0, s.y + 0.25 * (s.x - 1300.0));
        float hs = 0.07 * sin(6.28318 * fract((f - 4.5) / 9.0)) + 0.035 * fbm(vec2(f * 0.55, s.x * 0.02), 2) - 0.03;
        s = sway(s, vec2(1300.0, 240.0), 110.0, hs, hw1);
        // jaw: gritted, opening on each push, wide for the yell
        float open = 1.0 + 0.22 * max(0.0, sin(6.28318 * (xs - 0.1))) + 0.6 * yell;
        s = jaw(s, vec2(1342.0, 309.0), vec2(18.0, 10.0), open);
        // eye: a glance down the road, then locked ahead; brow drops for the yell
        s = slide(s, vec2(1352.0, 258.0), vec2(11.0, 9.0), vec2(1.6, 1.2) * bump(f, 10.0, 6.0));
        s = slide(s, vec2(1356.0, 243.0), vec2(30.0, 12.0), vec2(0.0, 2.2 * yell));
        vec4 a = PL(L_HEAD, s, ef, vec4(1180.0, 110.0, 1435.0, 390.0));
        float bl = clamp(1.0 - bump(f, 14.5, 3.2), 0.0, 1.0);            // one blink between the second and third steps
        a.rgb = lid(a.rgb, s, vec2(1351.0, 259.0), vec2(15.0, 13.0), 0.12, bl, paintLayer(L_HEAD, vec2(1360.0, 285.0), ef).rgb,
                    srgbToLinear(vec3(0.106, 0.086, 0.106)), ef);
        lin = over(lin, a);
    }

    // ---- body: bob, lean, counter-twist at the waist; hood and jacket tails trail and flap ----
    float dBody;
    {
        vec2 s = invBody(qf);
        float hoodW = ellipseMask(s, vec2(1150.0, 262.0), vec2(78.0, 150.0), 50.0) * (1.0 - smoothstep(1215.0, 1245.0, s.x));
        float ha = 0.14 * sin(6.28318 * fract((f - 6.0) / 9.0)) + 0.07 * fbm(vec2(f * 0.5 + 3.0, s.y * 0.015), 2) + 0.05;
        s = sway(s, vec2(1228.0, 345.0), 230.0, ha, hoodW);
        float tailW = ellipseMask(s, vec2(775.0, 540.0), vec2(85.0, 55.0), 40.0);
        s = sway(s, vec2(870.0, 505.0), 150.0, 0.17 * sin(6.28318 * fract((f - 5.0) / 9.0)) + 0.07 * sin(f * 2.3) - 0.04, tailW);
        vec4 a = PL(L_BODY, s, ef, vec4(680.0, 130.0, 1310.0, 730.0));
        dBody = (s.y < PH - 1.0) ? layerDist(L_BODY, s) : 60.0;
        lin = over(lin, a);
    }

    // ---- near arm: swings against the near leg, forearm follows through ----
    {
        float sw = armN(f), sl = armN(f - 1.3);
        float th1 = radians(182.4 - 114.4 * amp * sw);
        float th2 = th1 + radians(-35.7 - 59.3 * sl);
        vec2 Sp = fwdChest(SN) - vec2(11.0 * cos(6.28318 * (f - 1.5) / CYC), 0.0);
        vec4 a = paintArm(L_NARM, qf, ef, vec4(575.0, 170.0, 1092.0, 440.0), SN, EN, FN, Sp, th1, th2, 50.0);
        lin = over(lin, a);
    }

    // ---- chips kicked up at every contact, thrown back and falling ----
    for (int k = -1; k < 4; k++) {
        float fc = 9.0 * float(k);
        float a = f - fc;
        if (a < 0.0 || a > 9.0) continue;
        bool nearFoot = (k & 1) == 0;
        vec2 c0 = f2s(vec2((nearFoot ? HN.x : HF.x) + 300.0, nearFoot ? 1006.0 : 993.0));
        for (int j = 0; j < 10; j++) {
            float fj = float(j);
            vec3 h = hash32(vec2(fj * 3.7 + 2.0, float(k) * 5.3 + 1.0));
            vec2 v = vec2(-VG * 0.45 + 70.0 * h.x, -(22.0 + 24.0 * h.y));
            vec2 pc = c0 + vec2(30.0, -6.0) + v * a + vec2(0.0, 3.6 * a * a);
            vec2 dq = rot2(a * (0.8 + h.z) + fj) * (q - pc);
            float d = max(abs(dq.x) - (4.0 + 4.0 * h.z), abs(dq.y) + 0.5 * dq.x - (2.5 + 2.5 * h.x));
            float al = (1.0 - smoothstep(-1.0, 1.0, d)) * step(pc.y, 1012.0) * (1.0 - smoothstep(6.5, 8.0, a));
            lin = mix(lin, srgbToLinear(j >= 6 ? vec3(1.0, 0.8, 0.3) : mix(vec3(0.075, 0.067, 0.09), vec3(0.314, 0.31, 0.357), step(0.0, -dq.y - 1.0) * 0.8)), al);   // the last four are embers
        }
    }

    // fire light on his back edge, pulsing with the flames
    lin += srgbToLinear(vec3(1.0, 0.45, 0.08)) * 0.10 * smoothstep(-10.0, -1.0, dBody) * step(dBody, 0.0) * (0.6 + 0.4 * sin(t * 20.0));

    // ---- white slashes on the beats ----
    if (beat > 0.5 && tb < 4.0) {
        float s = 0.0;
        for (int i = 0; i < 6; i++) {
            float h1 = hash11(float(i) * 7.13 + beat * 17.7);
            float h2 = hash11(float(i) * 3.71 + beat * 5.3 + 2.0);
            float y0 = 0.08 + 0.84 * fract(h1 + 0.17 * float(i));
            float head = 0.80 - (tb + 0.5) * (0.36 + 0.25 * h2);
            float len = 0.55 + 0.5 * h1;
            float along = (uv.x - head) / len;
            float yy = uv.y - y0 - 0.16 * (uv.x - 0.5) * (h2 - 0.2);
            float th = 0.012 * (0.45 + h2) * sin(3.14159 * clamp(along, 0.0, 1.0));
            s += (1.0 - smoothstep(th * 0.7, th + 1e-5, abs(yy))) * step(0.0, along) * step(along, 1.0);
        }
        lin = mix(lin, vec3(1.0), clamp(s, 0.0, 1.0));
        lin *= 1.0 + 0.22 * exp(-tb / 0.8);
    }
    return lin;
}
