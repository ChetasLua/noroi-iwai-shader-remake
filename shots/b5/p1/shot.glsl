// b5 p1 (18 f)  Nanami comes to a stop on the wet street (b5a) and brings his watch up. Slow push toward him.
#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.30
const float UP = -1.0;
// ---- Nanami rig (shared by p1 and p3; see ../RIG.md). Key-art pixels, y down. ----------------------------------
// The plate is traced at twice the key art's size; the watch arm lives in an atlas strip ATLAS below the picture
// and the chest it hid is drawn into the plate (../cut.py), so the arm can leave the chest.
const float RS = 2.0;
const vec2 ART = vec2(1920.0, 1080.0);
const vec2 ATLAS = vec2(0.0, 800.0);
vec4 paintRef(int L, vec2 p, float e) { return paintLayer(L, p * RS, e * RS); }
vec2 cameraRef(vec2 fragCoord, vec2 c, float vh, out float e) {
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 1.0, ART - half_ - 1.0);
    float e2;
    vec2 q = camera(fragCoord, c * RS, vh * RS, 0.0, e2) / RS;
    e = e2 / RS;
    return q;
}
float warmth(vec3 c) { return smoothstep(0.02, 0.20, c.r - c.b); }

const vec2 PIV = vec2(1450.0, 1080.0);
const vec2 WAIST = vec2(1430.0, 760.0);
const vec2 NECK = vec2(1425.0, 262.0);
const vec2 NECK_N = vec2(0.65, -0.76);
const vec2 SHR = vec2(1632.0, 338.0);
const vec2 ELR = vec2(1745.0, 492.0);
const vec2 ELR_N = vec2(-0.544, 0.839);
const vec2 WRR = vec2(1528.0, 440.0);
const vec2 SHL = vec2(1236.0, 352.0);
const vec2 ELL = vec2(1222.0, 610.0);
const vec2 GRIP = vec2(1214.0, 925.0);
const vec2 MOUTH = vec2(1444.0, 252.5);
const vec2 LENS_A = vec2(1461.0, 194.0);
const vec2 LENS_B = vec2(1505.0, 203.0);

struct Pose {
    vec2 root; float scale; float drop; float lean; float breath;
    float shR; float elR; float wrR;          // watch arm: shoulder, elbow, wrist
    float shL; float elL; float bag;          // bag arm: shoulder, elbow, the bag on its handles
    float nod; vec2 look; float brow; float smile; float hairA; float hairB; float tie;
    float shrug; float twist;                 // watch-side shoulder lift (px), chest turned away from square (narrower)
    float shade; float hang; float hangA;     // forearm cast shadow 0..1; drawn hanging arm 0..1 and its swing
};

vec2 baseOf(vec2 q, Pose P) {
    vec2 p = PIV + (q - PIV - P.root) / P.scale;
    p.y -= P.drop;
    return bend(p, WAIST, vec2(0.0, -1.0), P.lean, 320.0);
}
vec2 chestOf(vec2 p, Pose P) {
    float w = 1.0 - smoothstep(400.0, 660.0, p.y);
    p.y += 3.4 * P.breath * w;
    p.x -= (p.x - 1430.0) * (0.008 * P.breath - 0.040 * P.twist) * w;
    p.x += 7.0 * P.twist * w;
    vec2 ds = (p - SHR) / vec2(150.0, 120.0);
    p.y += P.shrug * exp(-dot(ds, ds));
    return p;
}
// The elbow. It is folded tight (forearm and upper arm 40 degrees apart), so a half-plane bend() tears it. Here the
// turn is spread by ANGLE about the joint: nothing on the upper-arm side, all of it on the forearm side, a narrow
// blend in the crook and a wide one round the outside of the elbow (the cloth there stretches). The source angle
// is solved by bisection. When the elbow opens wide the crook would be a smear of stretched ink: ok = 0 there and
// the upper arm drawn underneath (armUnder) shows instead.
const vec2 ELR_B = vec2(-0.839, -0.544);
float elW(float th) {
    th = mod(th + 3.14159265, 6.2831853) - 3.14159265;
    float w = smoothstep(-0.06, 0.06, th);
    return th >= 0.0 ? w * (1.0 - 0.5 * smoothstep(2.2, 3.14159265, th)) : w + 0.5 * (1.0 - smoothstep(-3.14159265, -2.2, th));
}
vec2 armRSrc(vec2 q, Pose P, out float ok, out vec2 a) {
    a = turn(chestOf(baseOf(q, P), P), SHR, P.shR, 1.0);
    vec2 d = a - ELR;
    float td = atan(dot(d, ELR_N), dot(d, ELR_B) + 1e-5);
    float ang = P.elR;
    float lo = td - abs(ang) - 0.01;
    float hi = td + abs(ang) + 0.01;
    for (int i = 0; i < 12; i++) {
        float m = 0.5 * (lo + hi);
        if (m - ang * elW(m) < td) lo = m; else hi = m;
    }
    float w = elW(0.5 * (lo + hi));
    ok = 1.0 - smoothstep(0.0, 0.02, w) * (1.0 - smoothstep(0.98, 1.0, w)) * smoothstep(0.04, 0.09, abs(ang)) * step(abs(td), 1.6);
    vec2 p = ELR + rot2(-ang * w) * d;
    return bend(p, WRR, vec2(-1.0, -0.05), P.wrR, 18.0);
}
// the part of the upper arm the folded forearm hides: flat sleeve cloth with its ink edge, in the arm's own space
vec4 armUnder(vec2 a, float e) {
    float d = min(sdSegment(a, vec2(1636.0, 386.0), vec2(1696.0, 463.0)) - 32.0, sdSegment(a, vec2(1614.0, 398.0), vec2(1700.0, 498.0)) - 40.0);
    // it lies under the forearm, in the forearm's shadow: the jacket's shadow tone, thin ink
    return celShape(d, mix(vec3(0.56, 0.47, 0.41), vec3(0.765, 0.686, 0.639), smoothstep(-0.5, 0.5, a.x + 0.3 * a.y - 1785.0)), vec3(0.09, 0.094, 0.106), 1.9, e);
}
// The watch arm hanging at his side (p3, after he lets it fall): the art has no such arm, so it is drawn. In the
// shoulder's own space. Sleeve from the shoulder cap down past the frame, the jacket's flat colour and ink line,
// a hard form shadow down its inner side, two creases at the armpit and the fold of the elbow.
float hangTR(vec2 a) {                        // shoulder line carried on from the body's, round over the sleeve head, down the outside
    float dt = (303.0 + 0.24 * (a.x - 1575.0) - a.y) * 0.972;
    float dr = a.x - (1661.0 - 0.024 * (a.y - 340.0));
    vec2 u = vec2(dt, dr) + 34.0;
    return length(max(u, 0.0)) + min(max(u.x, u.y), 0.0) - 34.0;
}
float hangD(vec2 a) { return max(hangTR(a), 1563.0 - a.x); }
vec4 armHang(vec2 a, float e) {
    float dtr = hangTR(a);
    float d = max(dtr, 1563.0 - a.x);
    vec3 col = srgbToLinear(vec3(0.765, 0.686, 0.639));
    // hard shadow in the armpit, widening down the inside of the sleeve
    float wedge = 1563.0 + 15.0 * smoothstep(398.0, 480.0, a.y) + 3.0 * sin(a.y * 0.05);
    col = mix(col, srgbToLinear(vec3(0.56, 0.47, 0.41)), (1.0 - smoothstep(-e, e, a.x - wedge)) * smoothstep(-e, e, a.y - 398.0));
    // ink: the top and outer contour from where the body's own shoulder line stops; the inner edge only below the
    // armpit (above it sleeve and jacket are one flat colour, as in the art); thin folds
    float ink = (1.0 - smoothstep(0.85, 0.85 + e + 0.3, abs(dtr))) * smoothstep(1570.0, 1578.0, a.x);
    ink = max(ink, (1.0 - smoothstep(0.75, 0.75 + e + 0.3, abs(a.x - 1563.6))) * smoothstep(402.0, 416.0, a.y));
    float l = min(sdSegment(a, vec2(1566.0, 410.0), vec2(1589.0, 437.0)), sdSegment(a, vec2(1641.0, 350.0), vec2(1634.0, 392.0)));
    l = min(l, min(sdSegment(a, vec2(1654.0, 550.0), vec2(1622.0, 568.0)), sdSegment(a, vec2(1566.0, 590.0), vec2(1597.0, 577.0))));
    ink = max(ink, 1.0 - smoothstep(0.5, 0.5 + e + 0.3, l));
    col = mix(col, srgbToLinear(vec3(0.09, 0.094, 0.106)), ink);
    return vec4(col, 1.0 - smoothstep(-e, e, d - 0.85));
}
vec2 headSrc(vec2 q, Pose P) {
    vec2 p = chestOf(baseOf(q, P), P);
    p = bend(p, NECK, NECK_N, P.nod, 26.0);
    p = slide(p, vec2(1462.0, 205.0), vec2(62.0, 75.0), P.look);
    p = slide(p, vec2(1466.0, 171.0), vec2(36.0, 11.0), vec2(0.0, -P.brow));
    vec2 dm = (p - MOUTH) / vec2(11.0, 6.5);
    p.y += 3.6 * P.smile * exp(-dot(dm, dm));
    p = sway(p, vec2(1500.0, 105.0), 85.0, P.hairA, ellipseMask(p, vec2(1540.0, 152.0), vec2(34.0, 46.0), 14.0));
    p = sway(p, vec2(1410.0, 112.0), 70.0, P.hairB, ellipseMask(p, vec2(1362.0, 136.0), vec2(34.0, 26.0), 12.0));
    p = sway(p, vec2(1470.0, 125.0), 80.0, 0.6 * P.hairB, ellipseMask(p, vec2(1470.0, 64.0), vec2(70.0, 24.0), 14.0));
    return p;
}
float armShade(vec2 q, float e, Pose P) {
    float ok; vec2 a;
    vec2 s = armRSrc(q, P, ok, a);
    if (s.y < 280.0 || s.y > 570.0 || s.x < 1396.0) return 0.0;
    return ok * paintRef(L_ARMR, s + ATLAS, e).a * (1.0 - smoothstep(1585.0, 1640.0, s.x));
}
// Paint the whole figure over lin. ph = the head's source position (for the glasses), ha = head coverage.
vec3 figure(vec3 lin, vec2 q, float e, Pose P, out vec2 ph, out float ha) {
    vec2 b = baseOf(q, P);
    float es = e / P.scale;
    vec2 pb = chestOf(b, P);
    vec2 pc = pb;
    vec2 ah = turn(pc, SHR, P.hangA, 1.0);
    vec2 pt = sway(pb, vec2(1425.0, 335.0), 215.0, P.tie, 1.0);
    pb = mix(pb, pt, boxMask(pt, vec2(1397.0, 345.0), vec2(1449.0, 552.0), 6.0));
    vec4 body = paintRef(L_BODY, pb, es);
    if (body.a > 0.0 && pb.x > 1380.0 && pb.x < 1640.0 && pb.y > 380.0 && pb.y < 800.0) {
        // the forearm's cast shadow on the jacket, cast from where the arm is now
        float sh = P.shade > 0.0 ? P.shade * max(armShade(q + vec2(8.0, -34.0), e, P), armShade(q + vec2(18.0, -70.0), e, P)) : 0.0;
        // the hanging arm's hard shadow down the side of the jacket
        body.rgb *= mix(vec3(1.0), vec3(0.235, 0.265, 0.305), sh);
    }
    lin = over(lin, body);

    vec2 pl = turn(pb, SHL, P.shL, 1.0);
    pl = bend(pl, ELL, vec2(0.0, 1.0), P.elL, 60.0);
    pl = turn(pl, GRIP, P.bag, smoothstep(922.0, 946.0, pl.y));
    lin = over(lin, paintRef(L_ARML, pl, es));

    ph = headSrc(q, P);
    vec4 head = paintRef(L_HEAD, ph, es);
    ha = head.a;
    lin = over(lin, head);
    if (P.smile > 0.0) {
        // the mouth corner turns up: a short tick at the near corner and the cheek crease above it, in the face's ink
        float dt = min(sdSegment(ph, vec2(1442.5, 252.3), vec2(1438.6, 249.2)), 0.6 + sdSegment(ph, vec2(1433.2, 246.5), vec2(1431.6, 240.5)));
        lin = mix(lin, srgbToLinear(vec3(0.09, 0.094, 0.106)), ha * P.smile * (1.0 - smoothstep(0.55, 0.55 + 1.2 * es + 0.35, dt)));
    }

    float ok; vec2 ar0;
    vec2 pr = armRSrc(q, P, ok, ar0);
    float tr = 1.0 - P.hang;
    if (abs(P.elR) > 0.03) { vec4 un = armUnder(ar0, es); un.a *= tr * smoothstep(0.03, 0.07, -P.elR); lin = over(lin, un); }
    if (pr.y > 270.0 && pr.y < 580.0) { vec4 ar = paintRef(L_ARMR, pr + ATLAS, es); ar.a *= ok * tr; lin = over(lin, ar); }
    if (P.hang > 0.0) { vec4 hg = armHang(ah, es); hg.a *= P.hang; lin = over(lin, hg); }
    // the forearm's upper edge where it leaves the crook (the art's own line is folded into the elbow there)
    float thL = 0.06 - P.elR;
    vec2 dL = cos(thL) * ELR_B + sin(thL) * ELR_N;
    float dl = sdSegment(ar0, ELR + 62.0 * dL, ELR + 150.0 * dL);
    lin = mix(lin, srgbToLinear(vec3(0.09, 0.094, 0.106)), (1.0 - smoothstep(0.9, 0.9 + 1.5 * es + 0.6, dl)) * tr * smoothstep(0.14, 0.24, abs(P.elR)));
    return lin;
}

// The street plate with its lights alive. q is a reference position.
vec3 paintStreet(vec2 q, float e, float t) {
    float canopy = boxMask(q, vec2(830.0, -40.0), vec2(1235.0, 185.0), 50.0);
    // the canopy sways as a mass; one bough (the cluster over the lamp) lifts and drops on its own, later
    vec2 dc = (q - vec2(1085.0, 150.0)) / vec2(95.0, 60.0);
    float bough = exp(-dot(dc, dc));
    vec2 qs = q + canopy * vec2(4.2 * sin(t * 3.4 + q.x * 0.021 + q.y * 0.013), 2.2 * sin(t * 2.6 + q.x * 0.017))
                + bough * vec2(5.0 * sin(t * 5.2 - 0.9), 6.5 * sin(t * 4.1 - 1.6));
    vec3 c0 = paintRef(L_BG, qs, e).rgb;
    vec3 c = c0;
    float ground = smoothstep(700.0, 745.0, q.y) * smoothstep(640.0, 680.0, q.x);
    if (ground > 0.0) {
        // the lamps' reflections on the wet road: rows of the reflection slip sideways and break into bars
        // that travel toward us, the way light lies on moving water
        float row = floor(q.y / 5.0);
        float wob = 6.5 * sin(row * 1.9 + t * 8.0) + 3.5 * sin(q.y * 0.23 - t * 5.3 + q.x * 0.02);
        vec3 c1 = paintRef(L_BG, q + vec2(wob, 0.0), e).rgb;
        c = mix(c0, c1, ground * max(warmth(c0), warmth(c1)));
        float bars = smoothstep(0.15, 0.45, sin(q.y * 0.42 - t * 11.0 + 1.5 * sin(q.x * 0.03 + t * 2.0)));
        vec3 wet = paintRef(L_BG, q + vec2(26.0, 0.0), e).rgb;
        c = mix(c, mix(c * 0.45, min(c, wet), 0.5), ground * warmth(c) * bars * 0.8);
        c *= 1.0 + ground * warmth(c) * (0.30 * sin(t * 6.0 + q.y * 0.09) + 0.12 * sin(t * 11.0 + q.x * 0.05));
    }
    float inWin = (1.0 - smoothstep(575.0, 610.0, q.x)) * (1.0 - smoothstep(900.0, 960.0, q.y));
    c *= 1.0 + inWin * warmth(c0) * (0.22 * sin(t * 7.0) + 0.05 * sin(t * 31.0 + 1.0));
    vec3 lampCol = srgbToLinear(vec3(1.0, 0.80, 0.42));
    vec2 d0 = q - vec2(1030.0, 268.0);
    vec2 d1 = q - vec2(983.0, 497.0);
    vec2 d2 = q - vec2(945.0, 556.0);
    float fl0 = 0.72 + 0.34 * sin(t * 9.0) + 0.10 * sin(t * 37.0);
    float fl1 = 0.72 + 0.34 * sin(t * 8.0 + 2.0);
    float fl2 = 0.72 + 0.34 * sin(t * 10.0 + 4.0);
    c += lampCol * (0.34 * fl0 * exp(-dot(d0, d0) / 5200.0) + 0.26 * fl1 * exp(-dot(d1, d1) / 1150.0) + 0.24 * fl2 * exp(-dot(d2, d2) / 480.0));
    return c;
}

// head: up and ahead while he walks; it tips down to the wrist BEFORE the wrist arrives (f3-8.5), dips a little
// too far and comes back, then nods once more as he reads the dial (chin up = UP * angle)
float nodAt(float f) { return UP * 0.150 * (1.0 - ramp(f, 3.0, 8.5)) - UP * 0.030 * jiggle(f, 8.5, 1.4, 5.5) - UP * 0.022 * bump(f, 13.5, 4.0); }

vec3 shot(vec2 fragCoord, float t, float f) {
    float x = f / 18.0;
    float arr = 1.0 - ramp(f, 0.0, 7.0);                         // 1 = still in his last step
    float land = bump(f, 1.0, 8.0);
    float vh = mix(1040.0, 925.0, x);
    vec2 c = mix(vec2(975.0, 536.0), vec2(1078.0, 508.0), x) + vec2(2.0 * sin(t * 4.1), 1.4 * cos(t * 3.3) + 2.5 * land);
    float e;
    vec2 q = cameraRef(fragCoord, c, vh, e);
    vec3 lin = paintStreet(q, e, t);

    Pose P;
    float up = ramp(f, 1.0, 8.5);                                // the raise
    P.root = vec2(9.0 * arr, 0.0);
    P.scale = (1.0 + 0.030 * x) * (1.0 - 0.012 * arr);          // nearer than the street, and still arriving
    P.drop = 6.5 * land - 2.2 * jiggle(f, 8.0, 1.3, 5.0);       // the last step lands: down fast, back slowly
    P.lean = 0.026 * arr - 0.016 * jiggle(f, 6.0, 1.1, 4.5) + 0.006 * sin(6.2832 * f / 23.0);    // weight keeps shifting in the hold
    P.breath = sin(6.2832 * f / 34.0 + 0.6);
    // whole arm from the shoulder (rigid, keeps its volume), then the elbow; the wrist passes the pose and settles
    P.shR = 0.085 * (1.0 - ramp(f, 0.0, 7.5)) - 0.045 * jiggle(f, 7.8, 1.6, 5.5);
    P.elR = -0.44 * (1.0 - up) + 0.045 * jiggle(f, 8.3, 1.7, 5.5);
    P.wrR = -0.24 * (1.0 - ramp(f, 3.5, 10.5)) + 0.12 * jiggle(f, 10.0, 2.2, 6.0);   // the hand drags, then flicks the cuff clear
    P.shrug = 9.0 * bump(f, 1.5, 10.0) + 2.5 * ramp(f, 3.0, 8.0) - 2.0 * jiggle(f, 11.5, 1.5, 5.0);   // shoulder rises with the elbow, settles after
    P.twist = 0.55 * ramp(f, 2.0, 9.0) + 0.16 * jiggle(f, 9.0, 1.2, 4.5);                          // chest turns to the wrist
    P.shade = 1.0; P.hang = 0.0; P.hangA = 0.0;
    P.shL = 0.055 * jiggle(f, 2.0, 1.25, 3.2) - 0.020 * arr - 0.012 * ramp(f, 2.0, 9.0);          // bag arm: thrown forward by the stop
    P.elL = 0.075 * jiggle(f, 3.0, 1.25, 3.2);
    P.bag = -0.09 * (1.0 - ramp(f, 0.0, 5.0)) + 0.26 * jiggle(f, 4.2, 1.15, 2.6);                 // the bag a beat later, wider, slow to die
    P.nod = nodAt(f);
    P.look = vec2(-5.0, -7.0) * (1.0 - ramp(f, 2.0, 7.0));       // the eyes and face go first
    P.brow = 2.2 * (1.0 - ramp(f, 3.0, 8.0)) - 1.4 * bump(f, 12.5, 5.0);     // brows come down onto the dial, knit as he reads
    P.smile = 0.0;
    P.hairA = 1.6 * (nodAt(f - 2.5) - nodAt(f)) + 0.012 * sin(t * 5.3) + 0.03 * land;
    P.hairB = 1.3 * (nodAt(f - 3.5) - nodAt(f)) + 0.010 * sin(t * 4.1 + 2.0) - 0.02 * bump(f, 2.0, 9.0);
    P.tie = 0.022 * jiggle(f, 6.0, 1.6, 5.0) + 0.010 * jiggle(f, 2.0, 1.3, 4.0);
    vec2 ph; float ha;
    return figure(lin, q, e, P, ph, ha);
}
