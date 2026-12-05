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
