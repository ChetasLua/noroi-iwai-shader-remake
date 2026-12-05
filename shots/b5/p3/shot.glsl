// b5 p3 (36 f)  closer on Nanami (b5a). The bakery front is slid 420 px to the right behind him so its glass shares
// the frame with his face. Three students pass as reflections in the glass, one after another, each on their own
// stride. He notices (brow, face, then the head lifts and turns), lets the watch arm fall out of frame, the
// shoulders drop and settle. f18: a glint crosses the lenses, the mouth corner lifts, the camera pushes in. The
// arm now hangs at his side: that arm is drawn (rig.glsl armHang), the art has only the folded one.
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
