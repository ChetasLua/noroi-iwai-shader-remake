// d3 p1  TODO weeps and claps (63 f).  Rigged: torso / head / two upper arms / two forearm+hand layers (see ../RIG.md).
// Canvas = 4 tiles of 1920x1080 stacked: 0 background plate, 1 head + forearms, 2 torso, 3 upper arms.
// f0-17 two sobs (wail, gulp), f17-25.5 the wind-up, CLAP on 27, 36, 45, 54 (and the slam into the cut at 63).
// After each clap the picture is mirrored and reframed (plan): right third / left third / face / wide.

#define SHOT_GRAIN 0.012

const vec2 PIC = vec2(1920.0, 1080.0);
const vec2 PELVIS = vec2(960.0, 1060.0);
const float DROP = 36.0;       // the whole figure stands this much lower than drawn, so his head has room to rise
const vec2 NECK = vec2(960.0, 342.0);
const vec2 SH_L = vec2(600.0, 470.0), SH_R = vec2(1320.0, 470.0);
const vec2 EL_L = vec2(430.0, 800.0), EL_R = vec2(1490.0, 800.0);
const vec2 WR_L = vec2(745.0, 705.0), WR_R = vec2(1175.0, 705.0);
const vec2 KN_L = vec2(775.0, 530.0), KN_R = vec2(1140.0, 530.0);
const vec2 EYE_L = vec2(913.0, 177.0), EYE_R = vec2(1003.0, 177.0);
const vec2 MOUTH = vec2(958.0, 280.0);
const vec2 KNOT = vec2(955.0, 80.0);
const vec3 SKIN = vec3(0.955, 0.755, 0.560), SHADE = vec3(0.600, 0.440, 0.306), INK = vec3(0.07, 0.05, 0.06);
const int NS = 14;
const vec4 STARS[NS] = vec4[NS](
    vec4(734.0, 98.0, 20.0, 28.0), vec4(1236.0, 164.0, 42.0, 58.0), vec4(649.0, 231.0, 61.0, 75.0), vec4(1152.0, 224.0, 18.0, 24.0),
    vec4(750.0, 290.0, 17.0, 24.0), vec4(532.0, 308.0, 20.0, 31.0), vec4(1413.0, 327.0, 23.0, 33.0), vec4(1332.0, 354.0, 18.0, 24.0),
    vec4(1480.0, 450.0, 38.0, 50.0), vec4(428.0, 454.0, 26.0, 41.0), vec4(317.0, 856.0, 35.0, 48.0), vec4(1555.0, 866.0, 32.0, 42.0),
    vec4(606.0, 955.0, 26.0, 34.0), vec4(1277.0, 978.0, 36.0, 48.0));

// ------------------------------------------------------------------------------------------------ timeline
float sob(float f);
float jiggleHit(float f);
float sinceClap(float f) { return f < 27.0 ? 99.0 : mod(f - 27.0, 9.0); }
float clapNo(float f) { return f < 27.0 ? -1.0 : min(floor((f - 27.0) / 9.0), 3.0); }
float sel4(float k, float a, float b, float c, float d) { return k < 0.5 ? a : (k < 1.5 ? b : (k < 2.5 ? c : d)); }
// Every clap is its own clap (k = the clap that just landed, 0..3):
//   after 1: palms stay pressed, then a quick small wind-up with the hands thrown HIGH
//   after 2: they part at once into a big slow wind-up, the right hand well behind the left
//   after 3 (face close-up): hands sag low and barely open: the head and shoulders carry it
//   after 4 (wide): the longest hold, then the whole body rocks back into the biggest wind-up
float holdT(float k) { return sel4(k, 2.1, 0.7, 1.5, 2.9); }
float openT(float k) { return sel4(k, 5.3, 6.2, 5.6, 6.7); }
float slamD(float k) { return sel4(k, 1.2, 1.7, 1.0, 1.9); }
float windAmp(float k) { return k < -0.5 ? 0.90 : sel4(k, 0.60, 1.05, 0.72, 1.25); }
float riseK(float k) { return k < -0.5 ? 1.0 : sel4(k, 2.0, 1.1, 0.5, 1.7); }
float lagR(float k) { return k < -0.5 ? 0.45 : sel4(k, 0.30, 0.95, 0.20, 0.50); }
float hitAmp(float k) { return sel4(k, 1.0, 0.85, 0.75, 1.30); }
float slamStart(float f) { return f < 27.0 ? 25.5 : 9.0 - slamD(clapNo(f)); }
// hands: 1 = fingertips together, 0 = as drawn, negative = flung apart. `lag` delays only the rebound.
float closure(float f, float lag) {
    if (f < 27.0) {
        float c = 0.10 * ramp(f, 7.0, 12.0) + 0.025 * sin(f * 2.3) * (1.0 - ramp(f, 15.0, 19.0));
        c = mix(c, -0.90, ramp(f - lag, 16.5, 24.2));
        c -= 0.07 * ramp(f, 24.0, 25.5);
        float x = clamp((f - 25.5) / 1.5, 0.0, 1.0);
        return mix(c, 1.0, pow(x, 2.3));
    }
    float u = sinceClap(f), k = clapNo(f), A = windAmp(k);
    float h = holdT(k), o = openT(k), d = slamD(k);
    float x = clamp((u - lag - h) / max(o - h, 0.5), 0.0, 1.0);
    float c = mix(1.0, -A, 1.0 - pow(1.0 - x, 2.6));
    c -= 0.08 * ramp(u, o, 9.0 - d);
    float y = clamp((u - (9.0 - d)) / d, 0.0, 1.0);
    return mix(c, 1.0, pow(y, 2.3));
}
// where the palms meet differs per clap: 2nd off-centre and up, 3rd high under the chin (it opens the close-up)
vec2 offK(float k) { return k < 0.5 ? vec2(0.0) : (k < 1.5 ? vec2(-34.0, -36.0) : (k < 2.5 ? vec2(0.0, -70.0) : vec2(0.0))); }
vec2 clapOff(float f) {
    if (f < 27.0) return vec2(0.0);
    float k = clapNo(f), u = sinceClap(f);
    float kn = f >= 54.0 ? 4.0 : k + 1.0;
    return mix(offK(k), offK(kn), smoothstep(holdT(k) + 0.2, openT(k) + 1.0, u));
}
float windUp(float f) { return max(-closure(f, 0.0), 0.0); }
// the jolt of a clap: fast in, slow out
float hitEnv(float f, float tau) { float u = sinceClap(f); return u > 50.0 ? 0.0 : hitAmp(clapNo(f)) * (1.0 - exp(-u / 0.45)) * exp(-u / tau); }
float jiggleHit(float f) { float u = sinceClap(f); return u > 50.0 ? 0.0 : exp(-u / 1.6) * sin(u * 1.9) * step(0.8, u); }
float wob(float f, float hz, float damp) { float u = sinceClap(f); return u > 50.0 ? 0.0 : exp(-damp * u / 24.0) * sin(6.2831853 * hz * u / 24.0); }
// a sob: sharp hiccup upward, slow sag; irregular
float sob(float f) {
    float a = pow(abs(sin(f * 0.47 + 0.3)), 5.0), b = pow(abs(sin(f * 0.83 + 1.9)), 7.0);
    return a + 0.6 * b;
}
float sel5(float k, float a, float b, float c, float d, float e_) { return k < -0.5 ? a : (k < 0.5 ? b : (k < 1.5 ? c : (k < 2.5 ? d : e_))); }

// before the fourth clap the whole body rocks back
float rockBack(float f) { float k = clapNo(f), u = sinceClap(f); return k > 2.5 ? ramp(u, 2.6, 6.4) * (1.0 - ramp(u, 7.4, 8.6)) : 0.0; }
// chest: pixels the shoulder line rises (breath in on the wind-up, dropped by the clap, sobs heave it)
float liftPx(float f) {
    float pre = (9.0 - 30.0 * ramp(f, 5.5, 10.5) + 30.0 * ramp(f, 15.5, 21.0)) * (1.0 - step(27.0, f));
    float hic = 20.0 * (bump(f, 11.6, 2.2) + 0.8 * bump(f, 14.2, 2.0)) + 9.0 * bump(f, 1.5, 3.0);        // sniffs after the gulp
    return pre + hic + 26.0 * windUp(f - 0.8) - 44.0 * hitEnv(f - 0.2, 2.0) + 16.0 * rockBack(f) + (f < 17.0 ? 16.0 : 10.0) * sob(f);
}
// shoulder girdle: + = chest open, shoulders pulled back and apart; - = shoulders snapped forward and in
float openAmt(float f) {
    float pre = (0.25 - 0.75 * ramp(f, 5.5, 10.5) + 0.5 * ramp(f, 15.5, 20.0)) * (1.0 - step(27.0, f));
    return pre + 0.85 * windUp(f - 0.5) - 1.15 * hitEnv(f, 1.5) + 0.45 * jiggleHit(f) + (f < 17.0 ? 0.55 : 0.22) * sob(f - 0.6) + 0.35 * (bump(f, 11.6, 2.2) + bump(f, 14.2, 2.0));
}
float swayAng(float f) {
    float k = clapNo(f - 1.0), u = sinceClap(f - 1.0);
    float a = sel5(k, -0.012, 0.014, -0.016, 0.004, 0.012), b = sel5(k + 1.0, -0.012, 0.014, -0.016, 0.004, 0.012);
    float tgt = k < -0.5 ? -0.012 * ramp(f, 4.0, 24.0) + 0.016 * bump(f, 6.0, 12.0) : mix(a, b, ramp(u, 2.0, 7.5));
    return tgt + 0.006 * sin(f * 0.31 + 1.0) + 0.010 * wob(f - 1.0, 2.6, 5.0);
}
// head: x = pitch (+ chin down), y = roll (rad, + clockwise), z = yaw (px the features slide)
vec3 headAct(float f) {
    float k = clapNo(f), u = sinceClap(f);
    if (k < -0.5) {
        float p = -0.90 + 2.30 * ramp(f, 5.0, 10.0) - 0.95 * (bump(f, 11.2, 2.4) + bump(f, 13.8, 2.2)) - 2.40 * ramp(f, 16.5, 24.0);
        float r = 0.075 * sin(f * 0.75) * (1.0 - ramp(f, 4.0, 7.0)) + 0.150 * ramp(f, 5.5, 10.5) - 0.230 * ramp(f, 17.0, 24.5) + 0.05 * (bump(f, 11.2, 2.4) - bump(f, 13.8, 2.2));
        return vec3(p, r, -7.0 * ramp(f, 5.5, 10.5) + 10.0 * ramp(f, 17.0, 24.0));
    }
    float pA = sel5(k - 1.0, -1.0, -0.55, -1.15, 0.25, -1.25), pB = sel5(k, -1.0, -0.55, -1.15, 0.25, -1.25);
    float rA = sel5(k - 1.0, -0.100, 0.110, -0.090, 0.03, 0.100), rB = sel5(k, -0.100, 0.110, -0.090, 0.03, 0.100);
    float rH = sel5(k, 0.0, 0.120, -0.110, 0.02, 0.070);
    float s = 1.0 - exp(-u * 1.5) * cos(u * 1.2);                    // snaps forward with a little overshoot
    float back = ramp(u, holdT(k) + 0.6, 7.0);
    pB -= 0.5 * rockBack(f);
    float p = mix(mix(pA, 1.25, s), pB, back);
    float r = mix(mix(rA, rH, s), rB, back);
    float shake = k > 1.5 && k < 2.5 ? 1.0 : 0.25;                    // the close-up: he shakes his head, bawling
    float yaw = shake * 11.0 * sin(u * 1.75 + 0.6) * smoothstep(0.8, 2.5, u) * (1.0 - smoothstep(7.0, 8.6, u));
    // between claps he throws the head back on each sob (inhale) and pitches it forward on the wail
    float rock = (0.30 - 0.75 * sob(f + 0.6)) * smoothstep(1.6, 3.0, u) * (1.0 - smoothstep(7.2, 8.4, u));
    return vec3(p + rock, r + 0.004 * yaw + 0.03 * sin(f * 0.9 + k), yaw);
}
float jawOpen(float f) {
    float pre = (0.14 - 0.66 * ramp(f, 6.0, 9.5) * (1.0 - ramp(f, 15.5, 18.5)) + 0.22 * (bump(f, 11.2, 2.4) + bump(f, 13.8, 2.2))) * (1.0 - step(27.0, f));
    return 1.0 + pre + 0.24 * windUp(f - 1.5) - 0.50 * hitEnv(f - 0.6, 1.4) + 0.045 * sin(f * 4.3) + 0.06 * sob(f);
}
float eyeOpen(float f) {
    float u = sinceClap(f), k = clapNo(f);
    float shut = ramp(f, 6.5, 8.5) * (1.0 - ramp(f, 16.0, 18.0)) * (1.0 - step(27.0, f));
    shut = max(shut, (1.0 - smoothstep(2.4, 4.2, u)) * step(u, 50.0));
    if (k > 1.5 && k < 2.5) shut = max(shut, 1.0 - smoothstep(6.6, 8.0, u));       // squeezed shut through the head shake
    if (k > 0.5 && k < 1.5) shut = max(shut, 1.0 - smoothstep(5.0, 6.5, u));
    return 1.0 - clamp(1.6 * shut, 0.0, 1.0);
}

// ------------------------------------------------------------------------------------------------ rig
struct Body { float sway; float lift; float open; };
const float GIRDLE = 0.042;                    // the shoulder line widens / narrows by this share per unit of open
Body bodyAt(float f) { return Body(swayAng(f), liftPx(f), openAmt(f)); }
// reference position of the torso paint for screen-reference position q
vec2 torsoInv(vec2 q, Body b) {
    vec2 p = turn(q, PELVIS, b.sway, 1.0);
    float y0 = 905.0, y1 = 420.0, Y1 = y1 - b.lift;
    if (p.y < Y1) p.y += b.lift; else if (p.y < y0) p.y = y0 - (y0 - p.y) * (y0 - y1) / max(y0 - Y1, 1.0);
    float wy = 1.0 - smoothstep(430.0, 905.0, p.y);
    p.x = 960.0 + (p.x - 960.0) / (1.0 + GIRDLE * b.open * wy);
    return p;
}
// things that ride the shoulder girdle rigidly (head, arms)
vec2 girdleInv(vec2 q, Body b) { vec2 p = turn(q, PELVIS, b.sway, 1.0); p.y += b.lift; return p; }
vec2 girdleFwd(vec2 p, Body b) { p.y -= b.lift; return PELVIS + rot2(b.sway) * (p - PELVIS) + vec2(0.0, DROP); }

struct Arm { vec2 S; vec2 E0; vec2 W0; vec2 E1; vec2 W1; float aSh; float aH; float aF; vec2 KN; float side; };
// side = +1 for the picture-left arm (its hand travels +x to clap), -1 for the right one
Arm armAt(float f, float side) {
    float lag = side > 0.0 ? 0.0 : 0.45;
    float c = closure(f, lag), w = max(-c, 0.0), k = max(c, 0.0);
    float u = sinceClap(f);
    Arm a;
    a.side = side;
    a.S = side > 0.0 ? SH_L : SH_R; a.E0 = side > 0.0 ? EL_L : EL_R; a.W0 = side > 0.0 ? WR_L : WR_R; a.KN = side > 0.0 ? KN_L : KN_R;
    float kk = clapNo(f);
    lag = side > 0.0 ? 0.0 : lagR(kk);
    c = closure(f, lag); w = max(-c, 0.0); k = max(c, 0.0);
    float g = openAmt(f - 1.0);
    float shrug = 15.0 * max(-closure(f - 0.4, lag), 0.0) + 17.0 * hitEnv(f, 1.1) + (f < 17.0 ? 17.0 : 9.0) * sob(f - 1.0) + 10.0 * (bump(f, 11.7, 2.2) + bump(f, 14.3, 2.0));
    float reach = side > 0.0 ? 132.0 : 138.0;
    float rise = (side > 0.0 ? 44.0 : 62.0) * riseK(kk);                           // each clap winds up at its own height
    vec2 trem = (f < 20.0 ? 4.6 : 1.0) * vec2(sin(f * 5.1 + side), cos(f * 6.3 + 2.0 * side)) * (1.0 - k);
    a.W1 = a.W0 + vec2(side * reach * c, -rise * pow(w, 1.3) + 10.0 * k - shrug * 0.6) + trem;
    a.W1 += vec2(-side * 5.0, 6.0) * wob(f, 3.0, 9.0) + clapOff(f);
    a.W1.y += (f < 17.0 ? 9.0 : 0.0) * sob(f - 2.2 - 0.5 * side);
    float gulp = ramp(f, 5.5 + lag, 10.5 + lag) * (1.0 - ramp(f, 15.5, 20.0));
    a.W1 += vec2(side * 6.0, side > 0.0 ? 30.0 : 22.0) * gulp - vec2(0.0, 13.0) * (bump(f, 11.8 + lag, 2.2) + bump(f, 14.4 + lag, 2.0)) - vec2(0.0, 10.0) * bump(f, 0.5 + lag, 5.0);
    // elbow: the upper arm turns about the shoulder so that upper arm and forearm keep their drawn lengths
    vec2 S1 = a.S + vec2(-side * 360.0 * GIRDLE * g, -shrug);
    vec2 v0 = a.E0 - a.S;
    float L1 = length(v0), L2 = length(a.W0 - a.E0);
    vec2 sw = a.W1 - S1;
    float dd = clamp(length(sw), 80.0, L1 + L2 - 4.0);
    vec2 us = sw / max(length(sw), 1.0), ns = vec2(-us.y, us.x);
    float cA = clamp((L1 * L1 + dd * dd - L2 * L2) / (2.0 * L1 * dd), -1.0, 1.0);
    vec2 ek = L1 * (cA * us + side * sqrt(max(1.0 - cA * cA, 0.0)) * ns);
    float del = atan(v0.x * ek.y - v0.y * ek.x, dot(v0, ek) + 1e-4);
    if (dot(rot2(del) * v0, ek) < dot(rot2(-del) * v0, ek)) del = -del;
    a.aSh = clamp(0.80 * del, -0.36, 0.42) + side * 0.045 * wob(f - 0.8, 3.2, 6.0);
    a.E1 = S1 + rot2(a.aSh) * v0;
    a.aH = side * (-0.30 * w + 0.05 * k + 0.16 * gulp) + side * 0.05 * wob(f, 3.4, 8.0);          // wrists cock back on the wind-up, droop on the gulp
    a.aF = side * (-0.16 * w * (kk > 0.5 && kk < 1.5 ? 1.5 : 1.0) + 0.20 * exp(-u / 1.2) * step(u, 50.0));               // fingers spread back, splay on the hit
    return a;
}
vec2 upperInv(vec2 pg, Arm a, float f) {
    vec2 p = pg + vec2(0.0, a.S.y - a.S.y);
    vec2 sh = a.E1 - (a.S + rot2(a.aSh) * (a.E0 - a.S));                            // the shrug
    p = turn(p - sh, a.S, a.aSh, 1.0);
    // the bicep and deltoid bulge when he clenches, and wobble after the hit
    float flex = 0.035 * max(closure(f, 0.0), 0.0) + 0.030 * wob(f - 1.0, 3.6, 6.5);
    return stretch(p, a.S + vec2(-a.side * 40.0, 120.0), vec2(1.0 + flex, 1.0 - 0.5 * flex), 1.0);
}
vec2 foreInv(vec2 pg, Arm a) {
    vec2 d0 = a.W0 - a.E0, d1 = a.W1 - a.E1;
    float L0 = length(d0), L1 = max(length(d1), 40.0);
    vec2 u0 = d0 / L0, u1 = d1 / L1;
    vec2 n0 = vec2(-u0.y, u0.x), n1 = vec2(-u1.y, u1.x);
    float al = dot(pg - a.E1, u1), bl = dot(pg - a.E1, n1);
    float s = L1 / L0;
    vec2 pFore = a.E0 + u0 * (al < 0.0 ? al : al / s) + n0 * bl;
    vec2 pHand = a.W0 + rot2(-a.aH) * (pg - a.W1);
    float wH = smoothstep(L1 - 50.0, L1 + 8.0, al);
    vec2 p = mix(pFore, pHand, wH);
    vec2 dirF = a.side > 0.0 ? vec2(0.22, -1.0) : vec2(-0.22, -1.0);
    return bend(p, a.KN, dirF, a.aF, 46.0);
}

struct Head { vec2 off; float roll; float pitch; float yaw; };
Head headAt(float f) {
    vec3 h = headAct(f);
    Head H;
    H.pitch = h.x; H.roll = h.y; H.yaw = h.z;
    H.off = vec2(0.35 * h.z + 60.0 * h.y, (h.x > 0.0 ? 23.0 : 15.0) * h.x + 20.0 * hitEnv(f, 1.5));
    return H;
}
vec2 headFwd(vec2 src, Head H, Body b) { return girdleFwd(NECK + rot2(H.roll) * (src - NECK) + H.off, b); }

vec4 part(int L, vec2 p, float tileNo, float e) {
    if (p.x < 0.0 || p.y < 0.0 || p.x >= PIC.x || p.y >= PIC.y) return vec4(0.0);
    return paintLayer(L, p + vec2(0.0, 1080.0 * tileNo), e);
}
float partDist(int L, vec2 p, float tileNo) {
    if (p.x < 1.0 || p.y < 1.0 || p.x >= PIC.x - 1.0 || p.y >= PIC.y - 1.0) return 60.0;
    return layerDist(L, p + vec2(0.0, 1080.0 * tileNo));
}
const vec2 SCA[10] = vec2[10](vec2(988.0, 98.0), vec2(1034.0, 98.0), vec2(1038.0, 112.0), vec2(1030.0, 119.0), vec2(1034.0, 131.0),
    vec2(1023.0, 142.0), vec2(993.0, 142.0), vec2(998.0, 129.0), vec2(985.0, 120.0), vec2(992.0, 109.0));
const vec2 SCB[7] = vec2[7](vec2(1000.0, 187.0), vec2(1014.0, 184.0), vec2(1020.0, 204.0), vec2(1026.0, 240.0), vec2(1017.0, 243.0), vec2(1010.0, 217.0), vec2(1003.0, 201.0));
float sdPolyA(vec2 p) {
    float d = dot(p - SCA[0], p - SCA[0]), s = 1.0;
    for (int i = 0, j = 9; i < 10; j = i, i++) {
        vec2 ed = SCA[j] - SCA[i], w = p - SCA[i];
        vec2 b = w - ed * clamp(dot(w, ed) / dot(ed, ed), 0.0, 1.0);
        d = min(d, dot(b, b));
        bvec3 c = bvec3(p.y >= SCA[i].y, p.y < SCA[j].y, ed.x * w.y > ed.y * w.x);
        if (all(c) || all(not(c))) s = -s;
    }
    return s * sqrt(d);
}
float sdPolyB(vec2 p) {
    float d = dot(p - SCB[0], p - SCB[0]), s = 1.0;
    for (int i = 0, j = 6; i < 7; j = i, i++) {
        vec2 ed = SCB[j] - SCB[i], w = p - SCB[i];
        vec2 b = w - ed * clamp(dot(w, ed) / dot(ed, ed), 0.0, 1.0);
        d = min(d, dot(b, b));
        bvec3 c = bvec3(p.y >= SCB[i].y, p.y < SCB[j].y, ed.x * w.y > ed.y * w.x);
        if (all(c) || all(not(c))) s = -s;
    }
    return s * sqrt(d);
}
// forearm + hand in the body's own drawing style: ink line round the silhouette, a hard shadow shape down the outer edge of the hand
vec4 foreStyled(int L, vec2 pf, vec2 E0, vec2 W0, float side, float e) {
    vec4 c = part(L, pf, 1.0, e);
    float d = partDist(L, pf, 1.0);
    float past = smoothstep(150.0, 230.0, length(pf - E0));                  // not across the elbow cut
    float handW = 1.0 - smoothstep(W0.y - 10.0, W0.y + 60.0, pf.y);
    float dS = partDist(L, pf + vec2(-side * 15.0, 9.0), 1.0);
    float core = smoothstep(-3.0, 0.0, dS) * smoothstep(0.42, 0.55, luminance(c.rgb)) * handW;
    c.rgb = mix(c.rgb, srgbToLinear(SHADE), 0.9 * core);
    float ink = (1.0 - smoothstep(2.6 - e, 2.6 + e, d)) * past;
    float inside = 1.0 - smoothstep(-e, e, d);
    vec4 o = vec4(mix(srgbToLinear(INK), c.rgb, inside * c.a), max(c.a, ink));
    return o;
}
float star4(vec2 d, vec2 r) { return pow(abs(d.x) / r.x, 0.62) + pow(abs(d.y) / r.y, 0.62); }

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- beat state ----
    float seg = clapNo(f) + 1.0;                    // 0 intro, 1..4 after each clap
    float u = sinceClap(f);                         // frames since the last clap (99 before the first)
    float hit = exp(-u / 1.6);
    bool mirrored = (seg > 0.5 && seg < 1.5) || (seg > 2.5 && seg < 3.5);
    Body B = bodyAt(f - 1.0);
    Head HD = headAt(f - 2.2);

    // ---- camera: follows his weight a little, punches in on every clap ----
    vec2 c; float vh;
    vec2 follow = vec2(-560.0 * B.sway, -0.12 * B.lift);
    if (seg < 0.5) { float x = f / 27.0; c = mix(vec2(960.0, 540.0), vec2(960.0, 474.0), x * x * (3.0 - 2.0 * x)); vh = mix(1080.0, 840.0, x) + 30.0 * windUp(f - 1.0); }
    else if (seg < 1.5) { c = vec2(1178.0 + 2.5 * u, 428.0); vh = 770.0 - 90.0 * hit; }
    else if (seg < 2.5) { c = vec2(742.0 - 2.5 * u, 428.0); vh = 770.0 - 90.0 * hit; }
    else if (seg < 3.5) { c = vec2(960.0, 352.0 - 1.2 * u) + 0.22 * HD.off; vh = 560.0 - 70.0 * hit - 3.0 * u; }
    else { c = vec2(960.0, 536.0); vh = 1046.0 - 130.0 * hit; }
    c += follow;
    c += 16.0 * hit * vec2(sin(f * 7.3 + 1.0), cos(f * 5.1));
    c += 1.6 * vec2(sin(t * 2.3), cos(t * 1.7));
    vec2 half_ = 0.5 * vec2(vh * 16.0 / 9.0, vh);
    c = clamp(c, half_ + 1.0, PIC - half_ - 1.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);
    if (mirrored) q.x = PIC.x - q.x;

    Arm AL = armAt(f, 1.0), AR = armAt(f, -1.0);
    vec2 cOff = clapOff(f);
    vec2 clapC = girdleFwd(vec2(960.0, 540.0) + cOff, B);

    // ---- background: the clap's shock ring runs out through it, grass and bushes shiver, the river glitters ----
    vec2 cd = q - clapC;
    float rr = length(cd);
    float ang = atan(cd.y, cd.x + 1e-4);
    float ringR = 120.0 + 250.0 * u;
    float ring = exp(-pow((rr - ringR) / 110.0, 2.0)) * exp(-u / 3.5) * step(u, 50.0);
    vec2 qb = q + cd / max(rr, 1.0) * (-26.0 * ring);
    float green = smoothstep(585.0, 610.0, qb.y) * (1.0 - smoothstep(735.0, 745.0, qb.y)) + smoothstep(838.0, 850.0, qb.y);
    float after = smoothstep(ringR + 60.0, ringR - 120.0, rr) * exp(-u / 6.0) * step(u, 50.0);
    qb.x += green * (1.3 * sin(t * 4.0 + qb.x * 0.021 + qb.y * 0.05) + 5.0 * after * sin(u * 2.4 + qb.x * 0.03));
    float water = smoothstep(742.0, 750.0, qb.y) * (1.0 - smoothstep(832.0, 842.0, qb.y));
    qb.x += water * (5.0 * sin(qb.y * 0.9 + t * 7.0) + 2.5 * sin(qb.y * 0.37 - t * 4.3 + qb.x * 0.01) + 14.0 * after * sin(qb.y * 0.5 + u * 2.0));
    vec3 lin = paintLayer(L_BG, clamp(qb, vec2(0.5), PIC - 0.5), e).rgb;
    float gl = valueNoise(vec2(qb.x * 0.035 - t * 1.6, qb.y * 0.33 + 3.0)) * valueNoise(vec2(qb.x * 0.011 + t * 0.7, qb.y * 0.21));
    lin = mix(lin, srgbToLinear(vec3(0.78, 0.92, 1.0)), water * smoothstep(0.36, 0.46, gl) * 0.75);
    lin += 0.10 * ring * vec3(1.0, 0.95, 0.7);
    // ripple rings run out over the river from under him, and a pale band of bent blades through the grass
    if (u < 50.0) {
        vec2 rd = (q - vec2(clapC.x, 800.0)) * vec2(1.0, 4.2);
        float rl = length(rd);
        for (int i = 0; i < 3; i++) {
            float Ri = (210.0 + 40.0 * seg) * (u - 0.9 * float(i)) + 120.0;
            float wv = sin(atan(rd.y, rd.x + 1e-4) * 9.0 + float(i) * 2.0 + u * 0.6);
            float lineW = (9.0 - 2.0 * float(i)) * (0.6 + 0.4 * wv) * (0.9 + 0.35 * seg);
            float a = (1.0 - smoothstep(lineW, lineW + 3.0, abs(rl - Ri))) * step(0.9 * float(i), u) * (1.0 - smoothstep(5.5, 8.8, u)) * smoothstep(-0.55, -0.25, wv);
            lin = mix(lin, srgbToLinear(vec3(0.86, 0.95, 1.0)), 0.95 * a * water);
        }
        float gb = (1.0 - smoothstep(0.0, 34.0, abs(rr - ringR))) * (1.0 - smoothstep(3.0, 6.0, u)) * green;
        lin = mix(lin, lin * 1.35 + vec3(0.02, 0.04, 0.0), 0.7 * gb);
    }
    // every clap throws something up: spray off the river on claps 1-2 (growing), dust off the ground on the wide
    if (u < 50.0 && (seg < 2.5 || seg > 3.5)) {
        bool wide = seg > 3.5;
        float grow = wide ? 1.0 : 0.62 + 0.26 * seg;
        for (int i = 0; i < 10; i++) {
            float fi = float(i);
            float sd = mod(fi, 2.0) < 0.5 ? -1.0 : 1.0;
            vec3 rn = hash32(vec2(fi, 7.0 + seg));
            float born = 0.3 * rn.x * 3.0;
            float uu = max(u - born, 0.0);
            float go = 1.0 - exp(-uu / 2.2);
            vec2 pc = wide ? vec2(960.0 + sd * (300.0 + 90.0 * rn.y + (150.0 + 130.0 * rn.z) * go), 1010.0 - 40.0 * rn.x - (40.0 + 70.0 * rn.y) * go + 3.0 * uu)
                           : vec2(960.0 + sd * (560.0 + 150.0 * rn.y + 110.0 * rn.z * go), 800.0 - 26.0 * rn.x - (50.0 + 80.0 * rn.y) * grow * go + 1.6 * uu * uu);
            float rad = (26.0 + 30.0 * rn.z) * (wide ? 1.0 : 0.62 * grow) * smoothstep(0.0, 1.0, uu) * (1.0 - smoothstep(4.0, 8.6, uu));
            if (rad > 1.0) {
                float dP = min(length(q - pc) - rad, min(length(q - pc - vec2(0.75, 0.2) * rad) - 0.72 * rad, length(q - pc - vec2(-0.7, 0.3) * rad) - 0.62 * rad));
                vec4 puff = celShape(dP, wide ? vec3(0.93, 0.86, 0.74) : vec3(0.95, 0.98, 1.0), wide ? vec3(0.62, 0.525, 0.431) : vec3(0.30, 0.52, 0.80), 2.0, e);
                puff.rgb = mix(puff.rgb, srgbToLinear(wide ? vec3(0.859, 0.749, 0.612) : vec3(0.70, 0.86, 0.97)), smoothstep(-0.2 * rad, 0.5 * rad, (q.y - pc.y)) * 0.8);
                lin = over(lin, puff);
            }
        }
    }

    // clap burst behind him: rays for three frames
    float burst = exp(-u / 1.15) * step(u, 50.0);
    float nRay = seg < 1.5 ? 14.0 : (seg < 2.5 ? 10.0 : (seg < 3.5 ? 18.0 : 22.0));
    float rays = smoothstep(-0.25, 0.25, sin(ang * nRay + f * 0.9 + seg * 1.3));
    vec3 yel = srgbToLinear(vec3(1.0, 0.90, 0.22)), wht = vec3(1.0);
    lin = mix(lin, mix(yel, wht, rays), clamp(1.25 * burst, 0.0, 1.0) * 0.92);
    float sl = valueNoise(vec2(ang * 40.0, floor(f * 1.25) * 3.0));
    float slm = smoothstep(0.72, 0.9, sl) * smoothstep(380.0 + 60.0 * u, 700.0 + 60.0 * u, rr) * (1.0 - smoothstep(4.5, 6.0, u));
    lin = mix(lin, wht, 0.85 * slm);

    // ---- sparkles: each twinkles on its own clock, all pop on a clap and are pushed out by the ring ----
    for (int i = 0; i < NS; i++) {
        vec4 s = STARS[i];
        float fi = float(i);
        vec2 sc = s.xy + normalize(s.xy - clapC) * 22.0 * hit + 3.0 * vec2(sin(t * 1.3 + fi * 1.7), cos(t * 1.1 + fi * 2.9));
        float tw = 0.74 + 0.30 * sin(t * (6.0 + 1.3 * mod(fi, 4.0)) + fi * 2.4) + 0.50 * hit;
        vec2 d = rot2(0.25 * sin(t * (3.0 + 0.7 * mod(fi, 3.0)) + fi) + 1.2 * hit) * (q - sc);
        float v = star4(d, s.zw * tw * 1.08);
        float w = 2.0 * e / (min(s.z, s.w) * tw);
        float a = 1.0 - smoothstep(1.0 - w, 1.0 + w, v);
        vec3 col = mix(srgbToLinear(vec3(1.0, 0.99, 0.72)), srgbToLinear(vec3(1.0, 0.93, 0.30)), smoothstep(0.25, 0.8, v));
        col = mix(col, srgbToLinear(vec3(0.93, 0.78, 0.16)), smoothstep(1.0 - 5.0 * w, 1.0 - 2.0 * w, v));
        lin = mix(lin, col, a);
    }

    // ---- torso: breath, sob hiccups, sway over the planted hips, pecs and belly bounce after each hit ----
    vec2 qf = q - vec2(0.0, DROP);
    vec2 pt = torsoInv(qf, B);
    float pj = wob(f - 1.3, 3.4, 6.5);
    pt = slide(pt, vec2(800.0, 560.0), vec2(170.0, 120.0), vec2(3.0, 9.0) * pj + vec2(0.0, -4.0) * windUp(f - 1.2));
    pt = slide(pt, vec2(1120.0, 560.0), vec2(170.0, 120.0), vec2(-3.0, 9.0) * wob(f - 1.6, 3.1, 6.0) + vec2(0.0, -4.0) * windUp(f - 1.2));
    pt = slide(pt, vec2(960.0, 790.0), vec2(170.0, 130.0), vec2(0.0, 6.0) * wob(f - 2.0, 2.8, 5.5) + vec2(0.0, f < 17.0 ? 11.0 : 3.0) * sob(f - 1.5));
    // contact: pecs are squashed together, traps bunch up under the ears; they follow the head a frame late
    float he = hitEnv(f - 0.4, 1.3);
    pt = slide(pt, vec2(820.0, 560.0), vec2(190.0, 130.0), vec2(25.0 * he, -6.0 * he));
    pt = slide(pt, vec2(1100.0, 560.0), vec2(190.0, 130.0), vec2(-25.0 * he, -6.0 * he));
    Head HT = headAt(f - 3.4);
    float trapY = -10.0 * hitEnv(f - 0.3, 1.2) + 0.30 * HT.off.y - 5.0 * windUp(f - 1.0);
    pt = slide(pt, vec2(800.0, 415.0), vec2(150.0, 62.0), vec2(0.4 * HT.off.x, trapY));
    pt = slide(pt, vec2(1120.0, 415.0), vec2(150.0, 62.0), vec2(0.4 * HT.off.x, trapY));
    // the waistband takes the hit a little later: pushed down, belly over it, and it jiggles
    pt = slide(pt, vec2(960.0, 945.0), vec2(380.0, 62.0), vec2(7.0 * wob(f - 1.6, 3.0, 5.0), 11.0 * hitEnv(f - 1.2, 1.6) + 7.0 * wob(f - 2.2, 2.7, 4.5) - (f < 17.0 ? 11.0 : 4.0) * sob(f - 2.6)));
    // hakama pleats swing under the belt
    pt = sway(pt, vec2(960.0, 1005.0), 90.0, 0.10 * wob(f - 3.0, 2.2, 4.0) - 2.2 * B.sway, smoothstep(1000.0, 1016.0, pt.y));
    vec4 torso = part(L_TORSO, pt, 2.0, e);
    // the hands throw their shadow on the chest
    vec2 qg = girdleInv(qf, B);
    vec2 pfl = foreInv(qg, AL), pfr = foreInv(qg, AR);
    vec2 so = vec2(0.0, -32.0);
    float shL = 1.0 - smoothstep(-2.0, 2.0, partDist(L_FARML, foreInv(qg + so + vec2(-20.0, 0.0), AL), 1.0));
    float shR = 1.0 - smoothstep(-2.0, 2.0, partDist(L_FARMR, foreInv(qg + so + vec2(20.0, 0.0), AR), 1.0));
    float sh = max(shL, shR) * boxMask(qg, vec2(690.0, 380.0), vec2(1230.0, 800.0), 60.0);
    torso.rgb = mix(torso.rgb, min(torso.rgb, srgbToLinear(SHADE)), 0.95 * sh);
    lin = over(lin, torso);

    // ---- upper arms ----
    lin = over(lin, part(L_UARML, upperInv(qg, AL, f), 3.0, e));
    lin = over(lin, part(L_UARMR, upperInv(qg, AR, f), 3.0, e));

    // ---- head: eyes lead, the head is thrown about the neck, jaw wails, the top knot follows late ----
    vec2 ph = turn(qg - HD.off, NECK, HD.roll, 1.0);
    ph = stretch(ph, NECK, vec2(1.0 + 0.03 * hitEnv(f - 2.0, 1.6), 1.0 - 0.035 * abs(HD.pitch) - 0.04 * hitEnv(f - 2.0, 1.6)), 1.0);
    Head HK = headAt(f - 3.9);                                                   // where the head was: the knot is still catching up
    float knotA = clamp(4.5 * (HD.roll - HK.roll) + 0.02 * (HD.yaw - HK.yaw) + 0.50 * wob(f - 3.0, 2.6, 4.0) + 0.012 * (HD.off.y - HK.off.y), -0.55, 0.55);
    float wKnot = ellipseMask(ph, vec2(955.0, 40.0), vec2(82.0, 46.0), 14.0);
    ph += wKnot * 0.45 * (HD.off - HK.off);
    ph = sway(ph, KNOT, 62.0, knotA, wKnot);
    float kst = clamp(0.012 * (HD.off.y - HK.off.y) + 0.14 * wob(f - 2.6, 3.0, 4.5), -0.3, 0.35);
    ph = stretch(ph, KNOT, vec2(1.0 - 0.4 * kst, 1.0 + kst), wKnot);
    // the face travels across the skull with pitch and yaw
    ph = slide(ph, vec2(958.0, 235.0), vec2(118.0, 150.0), vec2(HD.yaw, 11.0 * HD.pitch));
    float look = -2.2 * clamp(headAct(f - 0.4).x, -1.2, 1.2);                    // the eyes get there first
    ph = slide(ph, EYE_L, vec2(15.0, 8.0), vec2(0.25 * HD.yaw, -look));
    ph = slide(ph, EYE_R, vec2(15.0, 8.0), vec2(0.25 * HD.yaw, -look));
    float eo = eyeOpen(f - 1.2);
    float brow = 5.0 * (1.0 - eo) - 4.0 * windUp(f - 1.6);
    ph = slide(ph, vec2(900.0, 150.0), vec2(52.0, 22.0), vec2(0.0, brow));
    ph = slide(ph, vec2(1016.0, 150.0), vec2(52.0, 22.0), vec2(0.0, brow));
    vec2 pEye = ph;
    ph = jaw(ph, MOUTH, vec2(47.0, 45.0), jawOpen(f - 1.6));
    vec4 head = part(L_HEAD, ph, 1.0, e);
    head.rgb = eyelid(head.rgb, pEye, EYE_L, vec2(25.0, 9.5), 0.10, eo, SKIN, INK, e);
    head.rgb = eyelid(head.rgb, pEye, EYE_R, vec2(25.0, 9.5), -0.10, eo, SKIN, INK, e);
    // the scar, redrawn clean: two flat tones, rides the brow; ink (brow, hair) and tears stay on top of it
    {
        float skinOnly = smoothstep(0.05, 0.10, luminance(head.rgb)) * (1.0 - smoothstep(0.02, 0.06, head.b - head.r)) * head.a;
        float wipe = max(boxMask(pEye, vec2(978.0, 97.0), vec2(1044.0, 144.0), 2.0), boxMask(pEye, vec2(994.0, 182.0), vec2(1032.0, 247.0), 2.0));
        head.rgb = mix(head.rgb, srgbToLinear(SKIN), wipe * skinOnly);
        float dA = sdPolyA(pEye), dB = sdPolyB(pEye);
        vec3 sc1 = srgbToLinear(vec3(0.725, 0.455, 0.410)), sc2 = srgbToLinear(vec3(0.835, 0.585, 0.530));
        float hiA = (1.0 - smoothstep(4.0, 6.0, abs(pEye.x - 1012.0 - 0.25 * (pEye.y - 100.0)))) * (1.0 - smoothstep(122.0, 126.0, pEye.y));
        float hiB = 1.0 - smoothstep(1.5, 3.0, abs(pEye.x - 1011.0 - 0.33 * (pEye.y - 200.0)));
        head.rgb = mix(head.rgb, mix(sc1, sc2, hiA), (1.0 - smoothstep(-e, e, dA)) * skinOnly);
        head.rgb = mix(head.rgb, mix(sc1, sc2, hiB), (1.0 - smoothstep(-e, e, dB)) * skinOnly);
    }
    // tears stream: bands of light run down every tear-coloured patch of the face
    float tearish = smoothstep(0.02, 0.07, head.b - head.r) * smoothstep(0.30, 0.45, luminance(head.rgb))
        * boxMask(ph, vec2(858.0, 170.0), vec2(1062.0, 345.0), 6.0);
    float band = 0.5 + 0.5 * sin(ph.y * 0.17 - t * 26.0 + 2.0 * sin(ph.x * 0.2));
    head.rgb = mix(head.rgb, mix(srgbToLinear(vec3(0.55, 0.80, 0.95)), vec3(1.0), band), 0.6 * tearish);
    lin = over(lin, head);

    // ---- flying tears: thrown from the cheeks with the head's own motion, harder on every clap ----
    Body Bn = bodyAt(f - 1.0);
    for (int i = 0; i < 16; i++) {
        float fi = float(i);
        float side = mod(fi, 2.0) < 0.5 ? -1.0 : 1.0;
        float per = 9.0 + mod(fi * 1.37, 4.0);
        float life = fract((f + fi * 2.71) / per);
        float cyc = floor((f + fi * 2.71) / per);
        float T = life * per;
        float fb = f - T;                                                         // when this drop left the face
        vec3 rn = hash32(vec2(fi, cyc));
        Head Hb = headAt(fb - 2.2);
        vec2 o = headFwd(vec2(960.0 + side * (62.0 + 18.0 * rn.z), 318.0), Hb, bodyAt(fb - 1.0));
        float kick = 1.0 + 1.3 * exp(-sinceClap(fb) / 2.0) * step(sinceClap(fb), 50.0);
        vec2 v0 = vec2(side * (7.0 + 12.0 * rn.x) + 1.4 * (Hb.yaw), -(5.0 + 10.0 * rn.y)) * kick;
        vec2 pos = o + v0 * T + vec2(0.0, 1.15 * T * T);
        vec2 vel = v0 + vec2(0.0, 2.3 * T);
        vec2 dir = vel / max(length(vel), 1e-3);
        vec2 dd = q - pos;
        float along = dot(dd, dir), across = dot(dd, vec2(-dir.y, dir.x));
        float r = (5.0 + 6.0 * rn.z) * (1.0 - 0.5 * life);
        float dr = length(vec2(along < 0.0 ? along * 0.40 : along, across)) - r;       // teardrop: tail trails behind
        float a = (1.0 - smoothstep(-e, e, dr - 2.2)) * smoothstep(0.02, 0.08, life);
        vec3 col = mix(srgbToLinear(vec3(0.80, 0.94, 1.0)), srgbToLinear(vec3(0.16, 0.42, 0.72)), smoothstep(-2.0, 0.0, dr));
        col = mix(col, vec3(1.0), 1.0 - smoothstep(0.0, r * 0.45, length(dd - vec2(-0.3, -0.3) * r)));
        lin = mix(lin, col, a);
    }

    // ---- impact star between the palms ----
    float nSp = seg < 1.5 ? 10.0 : (seg < 2.5 ? 7.0 : (seg < 3.5 ? 12.0 : 14.0));
    float tri = abs(fract(ang * nSp / 6.2831853 + 0.13 + 0.37 * seg) - 0.5) * 2.0;
    float spikes = 0.42 + 0.58 * tri * tri;
    float R = (150.0 + 150.0 * (1.0 - exp(-u / 0.8))) * spikes * (seg < 1.5 ? 1.0 : (seg < 2.5 ? 0.82 : (seg < 3.5 ? 0.7 : 1.3)));
    float thick = mix(1.0, 0.10, smoothstep(0.3, 1.1, u));
    float starA = (1.0 - smoothstep(R - 3.0, R + 3.0, rr)) * smoothstep(R * (1.0 - thick) - 3.0, R * (1.0 - thick) + 3.0, rr + 0.001) * (1.0 - smoothstep(1.3, 2.4, u));
    lin = mix(lin, mix(wht, yel, smoothstep(R * 0.72, R, rr)), starA);

    // ---- forearms and hands: IK from the elbow to where the hand must be; multiples while they slam ----
    float speed = abs(closure(f, 0.0) - closure(f - 0.5, 0.0));
    float slamming = f < 27.0 ? step(25.6, f) : step(slamStart(f) + 0.1, u);
    if (speed > 0.10 && slamming > 0.5) {
        // the smear: everything the forearm and hand swept through since the last drawing, as ONE opaque skin shape
        // with the ink line round it, a dry-brush trailing edge and speed streaks along the path
        for (int sdI = 0; sdI < 2; sdI++) {
            float side = sdI == 0 ? -1.0 : 1.0;
            Arm A0 = armAt(f, side), A1 = armAt(f - 0.8, side);
            vec2 h0 = A0.W1 + (A0.KN - A0.W0), h1 = A1.W1 + (A1.KN - A1.W0);      // hand centre now and one drawing ago
            vec2 mv = h0 - h1;
            float len = max(length(mv), 1.0);
            vec2 mdir = mv / len, mper = vec2(-mdir.y, mdir.x);
            float al = dot(qg - h1, mdir), acr = dot(qg - h1, mper);
            // no smear shape (it tore, then read as a card): four ink speed lines trail each hand and the flash carries the hit
            float T = min(len, 150.0);
            for (int i = 0; i < 4; i++) {
                float fi = float(i);
                float a0 = len - T - 44.0 - 22.0 * mod(fi * 1.7, 2.0), l = 70.0 + 45.0 * mod(fi * 2.3 + seg, 2.0);
                float dl = length(vec2(al - clamp(al, a0 - l, a0), acr + 6.0 - (-110.0 + 73.0 * fi))) - 1.6 * smoothstep(a0 - l, a0, al) - 0.3;
                float la = (1.0 - smoothstep(-e, e, dl)) * smoothstep(45.0, 95.0, len);
                lin = mix(lin, srgbToLinear(INK), 0.9 * la);
            }
        }
    }
    // palms flatten against each other on the hit
    float sq = 0.10 * exp(-u / 1.0) * step(u, 50.0);
    vec2 qs = stretch(qg, vec2(960.0, 560.0) + cOff, vec2(1.0 - sq, 1.0 + 0.5 * sq), ellipseMask(qg, vec2(960.0, 540.0) + cOff, vec2(230.0, 260.0), 80.0));
    if (sq > 0.002) { pfl = foreInv(qs, AL); pfr = foreInv(qs, AR); }
    lin = over(lin, foreStyled(L_FARMR, pfr, EL_R, WR_R, -1.0, e));
    lin = over(lin, foreStyled(L_FARML, pfl, EL_L, WR_L, 1.0, e));

    float flash = (0.10 + 0.50 * exp(-rr / 300.0)) * exp(-u / 0.55) * step(u, 50.0);
    float inkKeep = smoothstep(0.035, 0.16, luminance(lin));                    // an impact cel: fills burn out, line work stays black
    lin = mix(lin, mix(wht, srgbToLinear(vec3(1.0, 0.97, 0.80)), 0.5), flash * inkKeep);
    return lin;
}
