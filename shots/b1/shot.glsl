// b1  [ひだまりで だれかが ねむる]  CHIBI GOJO ASLEEP on the painted hillside (provided image 4).
// Story (beats of 9 frames): he breathes every 2 beats, wind waves through the grass and his hair, a sleep bubble
// swells on each beat, a white butterfly lands on it at 45, it pops at 54, he flinches with his whole body, scratches
// his belly and sleeps on. The "GOJO" lettering is dropped (L_TEXT is never painted; the background is inpainted).
// Rig: head (hair, blindfold, knot), body, both arms, both legs are separate layers; see RIG.md.

#define SHOT_GRAIN 0.015
#define SHOT_VIGNETTE 0.22

const float PI = 3.14159265;
const vec2 BELLY = vec2(590.0, 1140.0);
const vec2 CHEST = vec2(600.0, 1090.0);
const vec2 HEADC = vec2(505.0, 995.0);
const vec2 HC = vec2(450.0, 960.0);       // skull centre: hair spikes radiate from here
const vec2 NECK = vec2(588.0, 1072.0);
const vec2 NOSE = vec2(574.0, 981.0);
const vec2 MOUTH = vec2(532.5, 993.5);
const vec2 SHL = vec2(627.0, 1068.0);
const vec2 SHLP = vec2(616.0, 1073.0);   // the arm turns about a point inside the jacket so its root stays tucked     // upper-right arm (his left): shoulder, elbow, wrist
const vec2 ELL = vec2(664.0, 1071.0);
const vec2 WRL = vec2(684.0, 1073.0);
const vec2 ARML_DIR = vec2(0.997, 0.07);
const vec2 SHR = vec2(506.0, 1163.0);     // lower-left arm (his right)
const vec2 ELR = vec2(486.0, 1176.0);
const vec2 WRR = vec2(464.0, 1188.0);
const vec2 ARMR_DIR = vec2(-0.9, 0.43);
const vec2 HIPA = vec2(700.0, 1150.0);    // upper-right leg, boot toe up
const vec2 KNEEA = vec2(722.0, 1150.0);
const vec2 ANKA = vec2(757.0, 1140.0);
const vec2 HIPB = vec2(630.0, 1182.0);    // lower leg, sole toward the lens
const vec2 SOLEB = vec2(638.0, 1218.0);
const vec2 WD = vec2(0.941, 0.339);       // wind direction
const vec2 HB = vec2(0.505, 0.863);       // head -> body direction (head sinks along it)

float win(float f, float a, float b, float s) { return smoothstep(a, a + s, f) * (1.0 - smoothstep(b - s, b, f)); }

// ---------------- wind: two gust fronts cross the hill left to right; lean springs back past rest ----------------
float gustEnv(float x, float t) {
    float a = (x - (250.0 + 380.0 * t)) / 190.0;
    float b = (x - (250.0 + 380.0 * (t - 1.5))) / 170.0;
    return exp(-a * a) + 0.8 * exp(-b * b);
}
float lean(vec2 pos, float t) { float x = dot(pos, WD); return gustEnv(x, t) - 0.45 * gustEnv(x, t - 0.28); }

// ---------------- acting curves (functions of time, so followers can call them late) ----------------
float breath(float f) {
    float u = fract(f / 18.0);
    float b = smoothstep(0.0, 0.55, u) * (1.0 - smoothstep(0.62, 1.0, u));
    return b * (1.0 + 0.45 * smoothstep(60.0, 64.0, f));
}
float fright(float f, float a, float att, float dec) { float k = max(f - a, 0.0); return step(a, f) * (1.0 - exp(-k / att)) * exp(-k / dec); }
// the startle: off the ground (toward the lens), held, falls, lands at 58.2, one small re-bounce and a smaller one
float lift(float f) {
    return smoothstep(54.15, 55.3, f) * (1.0 - smoothstep(56.9, 58.2, f))
         + 0.26 * bump(f, 59.4, 1.8) + 0.08 * bump(f, 62.0, 1.4);
}
float squash(float f) { return 0.7 * bump(f, 53.6, 0.9) + bump(f, 57.7, 2.2) + 0.4 * bump(f, 61.0, 1.6) + 0.12 * bump(f, 62.9, 1.2); }
float scrPh(float f) { float k = max(f - 62.0, 0.0); return k / 2.8 - 0.008 * k * k; }   // slowing strokes
float scr(float f) { return sin(2.0 * PI * scrPh(f)) * smoothstep(61.8, 63.0, f) * (1.0 - smoothstep(67.5, 71.0, f)); }
float bodyS(float f) {
    return 1.0 + 0.08 * breath(f) + 0.06 * fright(f, 54.0, 0.6, 3.2) - 0.012 * smoothstep(61.0, 62.5, f);
}
// the whole figure lifted toward the lens: higher on screen and larger about the belly
vec2 figBase(vec2 q, float f) { float L = lift(f); return BELLY + (q + vec2(0.0, 16.0 * L) - BELLY) / (1.0 + 0.06 * L); }
vec2 figFwd(vec2 x, float f) { float L = lift(f); return BELLY + (x - BELLY) * (1.0 + 0.06 * L) - vec2(0.0, 16.0 * L); }
// where a joint J on the trunk comes from: it rides the swelling chest and the lift
vec2 ride(vec2 q, vec2 J, float f) { return figBase(q, f) - (J - BELLY) * (bodyS(f) - 1.0) * 0.8; }

float headA(float f) {
    return 0.035 * breath(f - 3.0)
         - 0.045 * (ramp(f, 17.0, 23.0) + 0.25 * jiggle(f, 23.0, 2.0, 6.0))
         + 0.16 * fright(f, 54.3, 0.8, 2.4) - 0.05 * jiggle(f, 58.6, 2.6, 5.0)
         - 0.035 * ramp(f, 58.0, 66.0) + 0.02 * scr(f - 2.0);
}
float headSink(float f) { return 3.0 * squash(f - 1.0) + 1.5 * ramp(f, 63.0, 70.0) + 2.4 * breath(f - 4.0); }
// the face scrunches at the pop and relaxes over a few frames, a smaller wince on the landing
float scrunch(float f) { return smoothstep(54.05, 54.5, f) * (1.0 - smoothstep(55.2, 59.5, f)) + 0.35 * bump(f, 58.2, 2.4); }
const vec2 FACEC = vec2(525.0, 1030.0);
float mouthOpen(float f) {
    float u = fract((f - 2.0) / 18.0);
    float snore = 0.32 * smoothstep(0.15, 0.45, u) * (1.0 - smoothstep(0.55, 0.85, u)) * (1.0 - win(f, 53.0, 62.0, 1.0));
    float sm = sin(PI * (f - 19.5) / 2.6);
    float mumble = 0.5 * sm * sm * win(f, 19.5, 26.0, 1.5);
    float gasp = smoothstep(54.2, 55.0, f) * (1.0 - smoothstep(56.5, 59.0, f));
    float sk = sin(PI * (f - 59.0) / 3.0);
    float smack = 0.5 * sk * sk * win(f, 59.0, 67.5, 1.5);
    float tick = 0.3 * bump(f, 46.0, 4.0);
    return max(max(max(snore, mumble), max(gasp, smack)), tick);
}

// ---------------- poses (inverse maps) ----------------
vec2 headPose(vec2 q, float t, float f) {
    vec2 p = ride(q, NECK, f);                       // the head jerks first; shoulders 1 f later, arms, then legs
    p -= HB * headSink(f);
    float a = headA(f);
    p = turn(p, NECK, a, 1.0);
    p = stretch(p, NECK, vec2(1.0 + 0.035 * fright(f, 54.4, 0.8, 2.4)), 1.0);
    float sc = scrunch(f);
    p = stretch(p, FACEC, vec2(1.0 + 0.05 * sc, 1.0 - 0.08 * sc), ellipseMask(p, FACEC, vec2(80.0, 62.0), 30.0));
    // hair: every spike bends from its own root; the gust reaches the spikes one after another; tips bend most
    vec2 hr = p - HC;
    float r = length(hr);
    vec2 dir = hr / max(r, 1e-3);
    float wH = smoothstep(82.0, 122.0, r) * (1.0 - smoothstep(0.05, 0.35, dot(dir, vec2(0.6, 0.8))));
    float rest = 1.0 - 0.75 * smoothstep(0.15, 0.6, dir.y);       // the low back spikes lie on the grass
    float ha = atan(dir.y, dir.x + 1e-5);
    float lagS = 1.6 + 1.4 * sin(2.0 * ha + 0.5);                  // each spike its own delay
    vec2 root = HC + dir * 95.0;
    float fl = f - 4.5 - lagS;
    float inert = clamp(3.0 * (headA(fl) - headA(fl + 4.5)), -0.12, 0.12)
                + 0.20 * jiggle(fl, 54.6, 2.4, 3.4) - 0.12 * jiggle(fl, 58.4, 2.8, 4.0) + 0.05 * jiggle(fl, 61.4, 3.0, 5.0);
    float wind = 0.15 * lean(root, t - lagS / 24.0) + 0.025 * sin(t * 6.3 + ha * 4.0 + 0.3 * lagS);
    p = sway(p, root, 110.0, rest * (inert + wind), wH);
    // blindfold knot tails on the grass flutter on their own and whip last
    float wK = ellipseMask(q, vec2(398.0, 1098.0), vec2(50.0, 26.0), 14.0);
    p = sway(p, vec2(438.0, 1096.0), 60.0, 0.22 * lean(vec2(398.0, 1098.0), t) + 0.08 * sin(t * 11.0) + 0.06 * sin(t * 17.3 + 1.0)
             + 0.35 * jiggle(f, 56.0, 3.2, 3.5) - 0.2 * jiggle(f, 60.0, 3.0, 4.0), wK);
    return p;
}
vec2 noseNow(float f) {
    float a = headA(f);
    float s = 1.0 + 0.035 * fright(f, 54.4, 0.8, 2.4);
    vec2 x = NECK + rot2(a) * (NOSE - NECK) * s;
    x += HB * headSink(f);
    x += (NECK - BELLY) * (bodyS(f) - 1.0) * 0.8;
    return figFwd(x, f);
}
vec2 bodyPose(vec2 q, float f) {
    vec2 p = figBase(q, f - 1.0);
    float sq = squash(f);
    // belly swells first, the chest 2 f later; the landing flattens and widens the belly
    float wB = ellipseMask(q, BELLY + vec2(10.0, 10.0), vec2(100.0, 72.0), 50.0);
    p = stretch(p, BELLY, vec2(1.0 + 0.09 * breath(f) + 0.06 * fright(f, 54.0, 0.6, 3.2) + 0.08 * sq,
                               1.0 + 0.09 * breath(f) + 0.06 * fright(f, 54.0, 0.6, 3.2) - 0.025 * sq), wB);
    float wC = ellipseMask(q, CHEST, vec2(60.0, 32.0), 32.0);
    p = stretch(p, CHEST, vec2(1.0 + 0.06 * breath(f - 2.0)), wC);
    // the jacket drags under the scratching hand
    float wS = ellipseMask(q, vec2(626.0, 1128.0), vec2(34.0, 30.0), 22.0);
    p -= vec2(0.78, 0.63) * 4.0 * scr(f - 0.4) * wS;
    p -= vec2(0.0, 2.5) * win(f, 60.5, 71.0, 1.5) * wS;          // the hand's weight dents the belly
    return p;
}
float armLDown(float f) { return ramp(f, 58.8, 61.2) + 0.08 * jiggle(f, 61.2, 2.5, 6.0); }
float armLFling(float f) { return smoothstep(54.2, 55.1, f) * (1.0 - smoothstep(56.6, 59.2, f)); }
// His left arm is DRAWN (README 2b): the traced arm is a single side view and tore when it hinged onto the belly.
// Sleeve = two capsules (shoulder-elbow, elbow-cuff) in the jacket's two flat tones with the art's ink line, the
// fist an oval in skin with the art's red-brown skin line, a shade crescent and finger lines. At rest it sits
// exactly on the traced arm's place and size (fist 680-716 x 1055-1099, sleeve top 1056, cuff 682).
const vec3 JK_BASE = vec3(0.333, 0.282, 0.298);   // the traced jacket's base class
const vec3 JK_SHAD = vec3(0.255, 0.2235, 0.251);  // its shadow class
const vec3 INK = vec3(0.07, 0.05, 0.06);
const vec3 SKIN = vec3(0.99, 0.92, 0.82);
const vec3 SKIN_SH = vec3(0.86, 0.70, 0.60);
const vec3 SKIN_INK = vec3(0.30, 0.07, 0.05);
const vec2 SHD = vec2(634.0, 1081.0);             // the drawn shoulder, just inside the jacket's corner
const vec2 LDIR = vec2(-0.6, -0.8);               // toward the sun
vec2 perp(vec2 v) { return vec2(-v.y, v.x); }
vec2 dirA(float a) { return vec2(cos(a), sin(a)); }
struct ArmG { vec2 S; vec2 E; vec2 W; vec2 H; vec2 d1; vec2 d2; vec2 d3; float bend; float open; float ru; float rv; };
ArmG armLGeo(float f) {
    ArmG A;
    float fa = f - 1.6;                                  // rides the chest, after the head and the shoulders
    A.S = figFwd(SHD + (SHD - BELLY) * (bodyS(fa) - 1.0) * 0.8, fa);
    float dn = armLDown(f);
    // the flinch: shoulder flings up first, elbow 0.6 f later, the hand 1.2 f later and its fingers splay
    float a1 = -0.03 + 0.05 * breath(f - 2.5) - 0.78 * armLFling(f) + 1.12 * dn + 0.07 * scr(f) + 0.05 * jiggle(f, 58.3, 3.0, 5.0);
    float bend = 0.06 * breath(f - 3.5) - 0.40 * armLFling(f - 0.6) + 1.20 * ramp(f, 59.2, 61.6) + 0.12 * jiggle(f, 61.6, 3.0, 6.0)
               + 0.30 * scr(f - 0.6);
    float a3 = 0.22 * jiggle(f, 38.0, 3.0, 6.0) - 0.35 * armLFling(f - 1.2) + 0.20 * scr(f - 1.2) - 0.10 * ramp(f, 68.0, 71.0);
    A.d1 = dirA(a1);
    A.d2 = dirA(a1 + bend);
    A.d3 = dirA(a1 + bend + a3);
    A.E = A.S + A.d1 * 27.0;
    A.W = A.E + A.d2 * 21.0;
    A.bend = bend;
    // fingers: a twitch at 38, splayed in the flinch, open on each scratch stroke and curled between
    A.open = clamp(0.5 * bump(f, 38.0, 3.0) + 0.9 * armLFling(f - 1.2) + 0.9 * max(scr(f - 1.6), 0.0), 0.0, 1.0);
    A.ru = 17.0 + 4.5 * A.open;
    A.rv = 22.5 - 1.5 * A.open;
    A.H = A.W + A.d3 * (A.ru + 4.0);
    return A;
}
// signed distances (reference px): x = sleeve, y = hand
vec2 armLSd(vec2 q, ArmG A) {
    float d1 = sdSegment(q, A.S, A.E) - 18.5;
    float d2 = sdSegment(q, A.E, A.W) - 18.0;
    vec2 h = q - A.H;
    float dh = sdEllipse(vec2(dot(h, A.d3), dot(h, perp(A.d3))), vec2(A.ru, A.rv));
    return vec2(smin(d1, d2, 5.0), dh);
}
// the drawn arm: linear colour + coverage. bodyA = the jacket's coverage here (the root's line melts into it)
vec4 armLPaint(vec2 q, ArmG A, float f, float bodyA, float e) {
    if (length(q - A.S) > 110.0) return vec4(0.0);
    vec2 sd = armLSd(q, A);
    float inkW = 3.2;
    // hand: skin, shade crescent away from the sun, finger lines, red-brown skin line
    vec2 h = q - A.H;
    vec2 hl = vec2(dot(h, A.d3), dot(h, perp(A.d3)));
    vec3 hc = mix(SKIN, SKIN_SH, fillAA(dot(h, LDIR) + 0.42 * A.rv, e));
    float fing = 0.0;
    for (int i = 0; i < 2; i++) {
        float v0 = (float(i) - 0.5) * 12.0;
        float x0 = A.ru * (0.50 - 0.25 * A.open);
        float x1 = A.ru * (0.97 + 0.05 * A.open);
        fing = max(fing, fillAA(sdSegment(hl, vec2(x0, v0 * 0.85), vec2(x1, v0 * (1.0 + 0.25 * A.open))) - 0.8, e));
    }
    hc = mix(hc, SKIN_INK, fing);
    hc = mix(hc, SKIN_INK, fillAA(abs(sd.y + 0.5 * inkW) - 0.5 * inkW, e));
    vec4 hand = vec4(srgbToLinear(hc), fillAA(sd.y, e));
    // sleeve: two flat tones split on the side away from the sun, an elbow crease, the art's ink line
    float dA = sdSegment(q, A.S, A.E), dB = sdSegment(q, A.E, A.W);
    vec2 ax = dA < dB ? A.S + A.d1 * clamp(dot(q - A.S, A.d1), 0.0, 27.0) : A.E + A.d2 * clamp(dot(q - A.E, A.d2), 0.0, 21.0);
    vec3 sc = mix(JK_BASE, JK_SHAD, fillAA(dot(q - ax, LDIR) + 4.0, e));
    float bk = smoothstep(0.25, 0.7, abs(A.bend));
    vec2 bis = A.d2 - A.d1;
    bis = bis / max(length(bis), 1e-3);
    float crease = fillAA(sdSegment(q, A.E + bis * 3.0, A.E + bis * (3.0 + 10.0 * bk)) - 0.9, e) * bk;
    crease = max(crease, bk * fillAA(sdSegment(q, A.E + bis * 7.0 - A.d2 * 5.0, A.E + bis * 13.0 - A.d2 * 8.0) - 0.7, e));
    sc = mix(sc, INK, crease);
    float melt = 1.0 - bodyA * (1.0 - smoothstep(15.0, 24.0, length(q - A.S)));
    sc = mix(sc, INK, melt * fillAA(abs(sd.x + 0.5 * inkW) - 0.5 * inkW, e));
    vec4 slv = vec4(srgbToLinear(sc), fillAA(sd.x, e));
    float al = slv.a + hand.a * (1.0 - slv.a);
    return vec4((slv.rgb * slv.a + hand.rgb * hand.a * (1.0 - slv.a)) / max(al, 1e-4), al);
}
// cloth in two clean tones (base + one shadow shape) and ink: the traced jacket broke into blotchy classes
vec3 celCloth(vec3 c) {
    float Y = luminance(c);
    bool greenish = c.g > 1.25 * c.r && Y < 0.22;
    if ((Y > 0.125 && !greenish) || c.r > 2.5 * c.g) return c;
    vec3 o = mix(srgbToLinear(JK_SHAD), srgbToLinear(JK_BASE), smoothstep(0.045, 0.053, Y));
    o = mix(srgbToLinear(INK), o, smoothstep(0.007, 0.0105, Y));
    return greenish ? o : mix(o, c, smoothstep(0.10, 0.125, Y));
}
vec2 armRPose(vec2 q, float f) {
    vec2 p = ride(q, SHR, f - 1.6);
    float fl = fright(f, 54.5, 0.8, 4.0);
    float aSh = -0.06 * breath(f - 3.0) + 0.06 * jiggle(f, 21.0, 3.0, 6.0) + 0.32 * fl + 0.08 * jiggle(f, 58.4, 2.2, 4.0) + 0.04 * ramp(f, 64.0, 71.0);
    float aEl = 0.08 * breath(f - 4.5) - 0.18 * fl + 0.10 * jiggle(f, 58.8, 2.6, 4.5);
    float aWr = 0.14 * breath(f - 2.0) + 0.35 * jiggle(f, 20.5, 3.5, 5.5) + 0.28 * bump(f, 28.0, 6.0)
              - 0.30 * fright(f, 55.6, 0.9, 4.0) + 0.16 * ramp(f, 63.0, 70.0);
    p = turn(p, SHR, aSh, 1.0);
    p = bend(p, ELR, ARMR_DIR, aEl, 16.0);
    p = bend(p, WRR, ARMR_DIR, aWr, 14.0);
    return p;
}
float scrLeg(float f) { float s = 0.5 + 0.5 * sin(2.0 * PI * scrPh(f + 1.5) - 1.2); return s * s * smoothstep(62.5, 64.0, f) * (1.0 - smoothstep(68.0, 71.5, f)); }
vec2 legAPose(vec2 q, float f) {
    vec2 p = ride(q, HIPA, f - 2.0);
    float k = fright(f, 54.8, 0.8, 3.0);
    float dream = sin(2.0 * PI * (f - 9.0) / 4.6) * win(f, 9.0, 17.0, 2.0);
    float tickle = sin(2.0 * PI * (f - 47.0) / 3.4) * win(f, 46.5, 52.5, 1.5);
    float aHip = 0.04 * breath(f - 4.0) - 0.30 * k + 0.08 * jiggle(f, 58.4, 2.6, 4.5) - 0.05 * scrLeg(f - 1.5);
    float aKnee = 0.06 * breath(f - 4.5) + 0.05 * dream - 0.38 * k + 0.10 * jiggle(f, 58.6, 2.8, 4.5) - 0.12 * scrLeg(f - 1.5);
    float aAnk = 0.18 * breath(f - 3.5) + 0.30 * dream + 0.20 * tickle + 0.40 * fright(f, 55.6, 0.8, 3.0)
               + 0.25 * jiggle(f, 58.9, 3.0, 4.0) + 0.22 * scrLeg(f - 2.6);
    p = turn(p, HIPA, aHip, 1.0);
    p = bend(p, KNEEA, vec2(1.0, 0.0), aKnee, 26.0);
    p = bend(p, ANKA, vec2(0.2, -1.0), aAnk, 14.0);
    return p;
}
vec2 legBPose(vec2 q, float f) {
    vec2 p = ride(q, HIPB, f - 2.2);
    float k = fright(f, 55.3, 0.9, 4.2);
    float scrunch = bump(f, 30.0, 6.0);
    p = turn(p, HIPB, 0.03 * breath(f - 5.0) + 0.14 * k + 0.05 * sin(PI * (f - 30.0) / 3.0) * scrunch - 0.07 * ramp(f, 60.0, 68.0)
             + 0.06 * jiggle(f, 58.6, 2.4, 4.5), 1.0);
    p = stretch(p, HIPB, vec2(1.0 + 0.18 * k + 0.04 * scrunch - 0.04 * squash(f - 0.5)), 1.0);   // the sole kicks at the lens
    // the foot rolls on its own 26 f clock, larger on the out-breath
    float wF = ellipseMask(q, SOLEB, vec2(36.0, 42.0), 16.0);
    float roll = 0.09 * sin(2.0 * PI * (f - 2.0) / 26.0) * (0.5 + 0.5 * breath(f - 6.0)) + 0.15 * jiggle(f, 59.0, 3.2, 4.0);
    p = turn(p, SOLEB + vec2(-6.0, -18.0), roll, wF);
    return p;
}

float figAlpha(vec2 q, float t, float f, float e) {
    float a = paintLayer(L_HEAD, headPose(q, t, f), e).a;
    a = max(a, paintLayer(L_BODY, bodyPose(q, f), e).a);
    a = max(a, paintLayer(L_ARMR, armRPose(q, f), e).a);
    a = max(a, paintLayer(L_LEGA, legAPose(q, f), e).a);
    a = max(a, paintLayer(L_LEGB, legBPose(q, f), e).a);
    return a;
}

// ---------------- sleep bubble ----------------
float bubbleR(float f) {
    if (f < 54.0) {
        float n = floor(f / 9.0), u = fract(f / 9.0);
        float s = n + smoothstep(0.0, 0.5, u);
        float wob = 1.0 + 0.06 * exp(-u * 5.0) * sin(u * 20.0) * step(9.0, f);
        return (11.0 + 8.6 * s) * wob;
    }
    if (f < 63.0) return 0.0;
    return 9.5 * smoothstep(0.0, 0.5, (f - 63.0) / 9.0) * (1.0 + 0.08 * sin((f - 63.0) * 1.4) * exp(-(f - 63.0) / 4.0));
}
float bubbleSq(float f) { return 0.10 * jiggle(f, 45.0, 3.2, 5.5) + 0.05 * bump(f, 45.0, 2.0) + 0.02 * sin(f * 0.7); }
vec2 bubbleDir(float t, float f) { return rot2(0.10 * sin(t * 2.6 + 0.5) + 0.12 * jiggle(f, 45.0, 2.4, 4.5)) * vec2(0.70, -0.714); }
vec2 bubbleC(float t, float f, float R) {
    vec2 dip = vec2(0.0, 4.0 * bump(f, 45.0, 2.4) + 3.0 * jiggle(f, 46.4, 2.8, 4.5));   // dips and bobs under the butterfly
    return noseNow(f) + bubbleDir(t, f) * R * 0.96 + dip * step(f, 54.0);
}

float ell(vec2 p, vec2 c, vec2 r) { return length((p - c) / r); }

// white butterfly at b, size s, heading rotation a, wing opening fl (0 closed .. 1 flat)
vec4 butterfly(vec2 q, vec2 b, float s, float a, float fl, float e) {
    vec2 l = rot2(a) * (q - b) / s;
    float lx = abs(l.x) / max(fl, 0.16);
    vec2 w = vec2(lx, l.y);
    float k1 = ell(w, vec2(0.62, -0.38), vec2(0.66, 0.52));
    float k2 = ell(w, vec2(0.46, 0.40), vec2(0.46, 0.40));
    float k = min(k1, k2);
    float aa = 1.6 * e / s;
    float wing = 1.0 - smoothstep(1.0 - aa, 1.0 + aa, k);
    float inkEdge = smoothstep(0.80, 0.90, k);
    float body = 1.0 - smoothstep(0.065, 0.065 + aa, sdSegment(l, vec2(0.0, -0.45), vec2(0.0, 0.5)));
    vec2 la = vec2(abs(l.x), l.y);
    float ant = 1.0 - smoothstep(0.022, 0.022 + aa, sdSegment(la, vec2(0.0, -0.45), vec2(0.22, -0.86)));
    vec3 white = srgbToLinear(vec3(0.99, 0.985, 0.95));
    vec3 ink = srgbToLinear(vec3(0.17, 0.14, 0.17));
    vec3 col = mix(white, srgbToLinear(vec3(0.74, 0.80, 0.78)), inkEdge * 0.9);
    col = mix(col, ink, max(body, ant));
    return vec4(col, max(wing, max(body, ant)));
}

float ringAt(vec2 q, vec2 c, float k, float r0, float spd, float w, float dec) {
    float rl = length(q - c);
    return exp(-pow((rl - (r0 + spd * max(k, 0.0))) / w, 2.0)) * exp(-max(k, 0.0) / dec) * step(0.0, k);
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float popK = f - 54.0;
    float fr = fright(f, 54.0, 0.6, 3.2);
    float L = lift(f);
    float sqz = squash(f);

    // ---- camera: slow push toward him, a breathing hand-held drift, a jolt at the pop, a smaller one at the landing ----
    float cu = ramp(f, -24.0, 84.0);
    vec2 c = mix(vec2(540.0, 1012.0), vec2(551.0, 1002.0), cu);
    c += 2.5 * vec2(fbm(vec2(t * 0.55, 3.1), 2), fbm(vec2(7.7, t * 0.5), 2)) + vec2(0.0, 1.2) * sin(2.0 * PI * f / 18.0);
    c += vec2(1.0, -2.5) * jiggle(f, 54.0, 3.0, 7.0) + vec2(-1.0, 3.5) * jiggle(f, 58.2, 3.4, 8.0);
    float vh = mix(596.0, 508.0, cu) * (1.0 - 0.018 * fr);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.004 * sin(t * 0.9) + 0.006 * jiggle(f, 54.0, 3.4, 6.0), e);

    // ---- grass: gust fronts lean the blades and they spring back past rest; ripples at the pop and the landing ----
    float dC = min(min(layerDist(L_HEAD, q), layerDist(L_BODY, q)), min(layerDist(L_LEGA, q), layerDist(L_ARML, q)));
    float nz = fbm(q * 0.0042 + vec2(3.0, 0.0), 3);
    float gust = 0.65 + 0.35 * sin(t * 1.3 + 1.0);
    float ph = dot(q, WD) * 0.0125 - t * 3.3 + 2.2 * nz;
    float ph2 = dot(q, vec2(0.8, -0.6)) * 0.031 - t * 5.1 + 3.0 * nz;
    float ln = lean(q + 60.0 * nz, t);
    float fringe = 1.0 + 0.35 * (1.0 - smoothstep(0.0, 45.0, dC));   // the blades along his outline move most
    vec2 qb = q + fringe * (WD * (8.0 * ln + 2.0 * gust * sin(ph)) + vec2(0.6, -1.0) * 1.6 * gust * sin(ph2));
    float ring = ringAt(q, vec2(600.0, 1060.0), popK, 50.0, 36.0, 46.0, 5.0);
    float ring2 = ringAt(q, BELLY, f - 58.0, 90.0, 30.0, 40.0, 4.5);
    vec2 rp = q - vec2(600.0, 1060.0), rb = q - BELLY;
    qb -= rp / max(length(rp), 1.0) * 6.0 * ring + rb / max(length(rb), 1.0) * 10.0 * ring2;
    qb = clamp(qb, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    lin *= 1.0 - 0.07 * (1.0 - smoothstep(0.3, 1.0, length((q - vec2(722.0, 1106.0)) / vec2(30.0, 22.0))));
    float crest = sin(ph - 0.9);
    lin *= 1.0 + 0.10 * ln + gust * (0.05 * crest + 0.03 * sin(ph2)) + 0.10 * ring + 0.12 * ring2;
    float streak = pow(max(crest, 0.0), 6.0) * smoothstep(0.1, 0.6, valueNoise(vec2(dot(q, WD) * 0.02 - t * 2.0, dot(q, vec2(-WD.y, WD.x)) * 0.11)));
    lin += srgbToLinear(vec3(0.80, 0.93, 0.50)) * (0.04 + 0.05 * max(ln, 0.0)) * streak;
    // the art's baked contact shadow traced into blocky dark patches: within 42 px of him, a pixel darker than the
    // grass mirrored out across the band takes that grass instead; then one soft shadow is cast from the POSED parts
    // (it breathes, lifts off and spreads in the flinch, snaps back on the landing)
    ArmG AL = armLGeo(f);
    {
        float d0 = dC;
        if (d0 > -40.0 && d0 < 42.0) {
            vec2 gx = vec2(2.0, 0.0), gy = vec2(0.0, 2.0);
            vec2 gr = vec2(min(min(layerDist(L_HEAD, q + gx), layerDist(L_BODY, q + gx)), layerDist(L_LEGA, q + gx))
                         - min(min(layerDist(L_HEAD, q - gx), layerDist(L_BODY, q - gx)), layerDist(L_LEGA, q - gx)),
                           min(min(layerDist(L_HEAD, q + gy), layerDist(L_BODY, q + gy)), layerDist(L_LEGA, q + gy))
                         - min(min(layerDist(L_HEAD, q - gy), layerDist(L_BODY, q - gy)), layerDist(L_LEGA, q - gy)));
            vec2 nn = gr / max(length(gr), 1e-3);
            vec3 g2 = paintLayer(L_BG, clamp(qb + nn * (84.0 - 2.0 * d0), vec2(0.5), REF_SIZE - 0.5), e).rgb;
            g2 *= 1.0 + 0.10 * ln + gust * (0.05 * crest + 0.03 * sin(ph2)) + 0.10 * ring + 0.12 * ring2;
            float ratio = luminance(lin) / max(luminance(g2), 1e-4);
            float w = (1.0 - smoothstep(0.72, 0.92, ratio)) * (1.0 - smoothstep(32.0, 42.0, d0));
            lin = mix(lin, g2, w);
        }
        vec2 so = vec2(5.0, 7.0) + vec2(4.0, 6.0) * L;
        vec2 qs = q - so;
        float dS = min(min(layerDist(L_HEAD, headPose(qs, t, f)), layerDist(L_BODY, bodyPose(qs, f))), layerDist(L_LEGA, legAPose(qs, f)));
        vec2 lbp = legBPose(qs, f);
        dS = min(dS, (length((lbp - vec2(639.0, 1213.0)) / vec2(42.0, 40.0)) - 1.0) * 40.0);
        dS = min(dS, min(armLSd(qs, AL).x, armLSd(qs, AL).y));
        float soft = 5.0 + 12.0 * L;
        float sha = (1.0 - smoothstep(-soft, soft, dS - 2.0)) * (0.62 - 0.25 * L);
        lin = mix(lin, lin * vec3(0.50, 0.60, 0.66), sha);
    }

    // ---- the sleeper, back to front; his left arm: root under the jacket, the rest over it ----

    vec2 pH = headPose(q, t, f);
    vec4 head = paintLayer(L_HEAD, pH, e);
    {   // the mouth: the drawn smile line, and a round mouth that opens below it (snore, mumble, gasp, smack)
        float mo = mouthOpen(f);
        vec2 A = vec2(0.973, -0.23), D = vec2(0.23, 0.973);
        vec2 m = vec2(dot(pH - MOUTH, A), dot(pH - MOUTH, D));
        float sc = scrunch(f);
        float yu = (7.0 - 12.0 * sc) * (1.0 - (m.x / 28.0) * (m.x / 28.0));
        // the traced smile is too thin to survive tracing: clone skin over it and draw the line (one design, always)
        float skinPatch = (1.0 - smoothstep(0.75, 1.0, length(vec2(m.x / 33.0, (m.y - 7.0 * (1.0 - (m.x / 28.0) * (m.x / 28.0))) / 6.0))));
        vec3 skin = paintLayer(L_HEAD, pH + D * 13.0, e).rgb;
        head.rgb = mix(head.rgb, skin, skinPatch * head.a);
        vec2 oc = vec2(2.0, 34.0 + 3.0 * mo);
        float lineIn = smoothstep(0.0, 0.10, mo);
        float opn = smoothstep(0.06, 1.0, mo);
        vec2 orr = vec2(1.0 + 6.0 * lineIn + 3.0 * opn, 0.9 + 8.0 * opn);
        float od = (length((m - oc) / orr) - 1.0) * min(orr.x, orr.y);
        float oa = lineIn;
        vec4 mc = celShape(od, vec3(0.36, 0.13, 0.15), vec3(0.10, 0.08, 0.09), 1.8, e);
        float tongue = fillAA(length((m - oc - vec2(1.0, 0.55 * orr.y)) / (orr * vec2(0.6, 0.45))) - 1.0, e / max(orr.y, 1.0));
        mc.rgb = mix(mc.rgb, srgbToLinear(vec3(0.85, 0.45, 0.45)), tongue * (1.0 - fillAA(abs(od) - 0.9, e)));
        head.rgb = mix(head.rgb, mc.rgb, mc.a * oa * head.a);
        float taper = 1.25 + 0.5 * sc - 0.55 * abs(m.x) / 28.0;
        float lineD = max(abs(m.y - yu) - taper, abs(m.x) - 28.0);
        // wince ticks at both ends of the line while the face is scrunched
        vec2 mt = vec2(abs(m.x), m.y);
        lineD = min(lineD, sdSegment(mt, vec2(28.0, 0.0), vec2(28.0 + 7.0 * sc, -7.0 * sc)) - 1.0 * smoothstep(0.15, 0.4, sc));
        float hide = 0.0;
        head.rgb = mix(head.rgb, srgbToLinear(vec3(0.10, 0.08, 0.09)), fillAA(lineD, e) * head.a * (1.0 - hide));
        // wet glint left on the nose by the pop
        float glint = (1.0 - smoothstep(1.6, 2.6 + e, length(pH - NOSE - vec2(-14.0, 22.0)))) * win(f, 54.2, 61.0, 1.0);
        head.rgb = mix(head.rgb, vec3(1.0), 0.85 * glint * head.a);
        float wet = (1.0 - smoothstep(4.0, 9.0, length(pH - NOSE - vec2(-14.0, 24.0)))) * win(f, 54.2, 62.0, 1.5);
        head.rgb = mix(head.rgb, head.rgb * 1.08 + 0.02, wet * head.a);
    }
    vec4 body = paintLayer(L_BODY, bodyPose(q, f), e);
    body.rgb = celCloth(body.rgb);
    {   // the jacket bunches under the scratching hand: two short folds beside the fist
        float press = win(f, 60.5, 71.0, 1.5);
        if (press > 0.0) {
            vec2 h = q - AL.H, ax = AL.d3, pp = perp(AL.d3);
            float k = 0.0;
            for (int i = 0; i < 2; i++) {
                float sgn = float(i) * 2.0 - 1.0;
                vec2 c0 = pp * sgn * (AL.rv + 6.0) - ax * (3.0 + 2.0 * scr(f - 0.4) * sgn);
                k = max(k, fillAA(sdSegment(h, c0 - ax * 6.0 - pp * sgn * 2.0, c0 + ax * 7.0 + pp * sgn * 1.0) - 0.8, e));
            }
            body.rgb = mix(body.rgb, srgbToLinear(INK), k * press * body.a);
        }
    }
    vec4 fig = head;
    head.rgb = celCloth(head.rgb);
    vec4 ar = paintLayer(L_ARMR, armRPose(q, f), e);
    ar.rgb = celCloth(ar.rgb);
    fig = vec4(over(fig.rgb, ar), max(fig.a, ar.a));
    vec4 lb = paintLayer(L_LEGB, legBPose(q, f), e);
    lb.rgb = celCloth(lb.rgb);
    fig = vec4(over(fig.rgb, lb), max(fig.a, lb.a));
    vec4 la = paintLayer(L_LEGA, legAPose(q, f), e);
    la.rgb = celCloth(la.rgb);
    fig = vec4(over(fig.rgb, la), max(fig.a, la.a));
    fig = vec4(over(fig.rgb, body), max(fig.a, body.a));
    // one clean ink line round the whole posed figure (not at the cuts between parts): the union's silhouette
    if (fig.a > 0.0 && dC < 60.0) {
        float mn = 1.0;
        for (int i = 0; i < 6; i++) {
            float an = float(i) * 1.0472 + 0.3;
            mn = min(mn, figAlpha(q + 2.3 * vec2(cos(an), sin(an)), t, f, e));
        }
        fig.rgb = mix(fig.rgb, srgbToLinear(vec3(0.03, 0.03, 0.04)), 1.0 - mn);
    }
    lin = over(lin, fig);
    {   // his left arm, drawn, with its shadow on whatever is under it
        vec2 sh = armLSd(q - vec2(4.0, 6.0), AL);
        lin *= 1.0 - 0.32 * fillAA(min(sh.x, sh.y) - 1.0, 3.0);
        lin = over(lin, armLPaint(q, AL, f, body.a, e));
    }

    // ---- light: warm afternoon sun from the upper left, one cloud shadow drifting through ----
    float g = dot(q - vec2(540.0, 1000.0), normalize(vec2(-0.6, -0.8))) / 520.0;
    lin *= mix(vec3(0.95, 0.975, 1.02), vec3(1.10, 1.045, 0.90), smoothstep(-1.0, 1.0, g));
    float cl = smoothstep(0.02, 0.42, fbm((q - vec2(t * 70.0 - 250.0, t * 24.0)) * 0.0021, 3));
    lin *= mix(vec3(1.0), vec3(0.80, 0.87, 0.93), 0.55 * cl);

    // ---- seeds drifting on the wind, pushed by the gusts ----
    for (int i = 0; i < 9; i++) {
        float fi = float(i);
        vec2 s0 = vec2(hash11(fi * 3.7 + 1.0), hash11(fi * 5.3 + 2.0));
        float sp = 60.0 + 70.0 * hash11(fi + 9.0);
        vec2 mp = vec2(mod(s0.x * 1300.0 + t * sp * gust + 40.0 * sin(t * 1.1 + fi), 1300.0) - 110.0,
                       700.0 + s0.y * 640.0 + t * sp * 0.3 + 14.0 * sin(t * 2.3 + fi * 2.0));
        mp += WD * 30.0 * lean(mp, t);
        float d = length(q - mp);
        lin = mix(lin, srgbToLinear(vec3(0.97, 0.99, 0.90)), 0.55 * (1.0 - smoothstep(1.4, 2.6 + e, d)));
    }

    // ---- sleep bubble: hangs off his nose, follows his head, sways, dips under the butterfly ----
    float R = bubbleR(f);
    float sq = bubbleSq(f);
    vec2 bc = bubbleC(t, f, R);
    if (R > 0.5) {
        vec2 br = (q - bc) / vec2(1.0 + sq, 1.0 - sq);
        float bl = length(br);
        float x = bl / R;
        float aa = 1.2 * e;
        float inside = 1.0 - smoothstep(R - aa, R + aa, bl);
        vec3 pale = srgbToLinear(vec3(0.86, 0.96, 1.0));
        float a = inside * (0.20 + 0.30 * smoothstep(0.55, 1.0, x));
        lin = mix(lin, pale, a);
        float lw = clamp(R * 0.045, 1.2, 2.4);
        float line = 1.0 - smoothstep(lw - aa, lw + aa, abs(bl - R + lw));
        lin = mix(lin, srgbToLinear(vec3(0.33, 0.52, 0.62)), 0.85 * line);
        float ang = atan(br.y, br.x + 1e-4);
        float arc = (1.0 - smoothstep(0.045, 0.075, abs(x - 0.72))) * (1.0 - smoothstep(0.45, 0.6, abs(ang + 2.3)));
        float glint = (1.0 - smoothstep(0.06, 0.09, length(br / R - vec2(0.30, 0.52)))) * 0.6;
        lin = mix(lin, vec3(1.0), 0.92 * inside * max(arc, glint));
    }

    // ---- pop: broken uneven arcs that burst and are gone in 3 frames; droplets of mixed size fly out and fall ----
    if (popK >= 0.0 && popK < 9.0) {
        float R54 = bubbleR(53.9);
        vec2 pc = bubbleC(54.0 / 24.0, 53.9, R54);
        vec2 br = q - pc;
        float bl = length(br);
        vec2 bd = br / max(bl, 1e-3);
        float fade = 1.0 - smoothstep(0.0, 3.0, popK);
        float rr = R54 * (1.0 + 0.55 * sqrt(popK) + 0.12 * valueNoise(bd * 2.5 + 7.0));
        float arcs = smoothstep(0.42, 0.55, valueNoise(bd * 1.9 + vec2(3.3, 1.1)));
        float wA = 0.8 + 1.8 * valueNoise(bd * 3.1 + 11.0);
        float ringP = (1.0 - smoothstep(wA, wA + 1.2, abs(bl - rr))) * arcs * fade;
        float drop = 0.0;
        for (int i = 0; i < 9; i++) {
            float fi = float(i);
            float a0 = fi * (2.0 * PI / 9.0) + 0.6 * hash11(fi + 2.0);
            vec2 dir = vec2(cos(a0), sin(a0));
            float v = 0.6 + 0.8 * hash11(fi + 4.0);
            float sz = (1.4 + 2.8 * hash11(fi + 7.0)) * (1.0 - smoothstep(4.0, 9.0, popK));
            vec2 dp = dir * R54 * (1.0 + 0.30 * v * popK) + vec2(0.0, 0.55 * popK * popK);
            vec2 vel = normalize(dir * R54 * 0.30 * v + vec2(0.0, 1.1 * popK));
            drop = max(drop, 1.0 - smoothstep(sz, sz + 1.5 * e + 0.3, sdSegment(br, dp, dp + vel * 2.5 * sz)));
        }
        lin = mix(lin, srgbToLinear(vec3(0.93, 0.99, 1.0)), clamp(0.85 * ringP + 0.9 * drop, 0.0, 1.0));
        lin += vec3(0.10) * exp(-popK / 0.8) * exp(-bl / (R54 * 1.6));
    }

    // ---- butterfly: flutters in, lands on the bubble at 45 and rides its dip, hangs one frame at the pop with its
    //      wings flat open, is thrown up, tumbles, and flutters off on an erratic path ----
    {
        float fb = min(f, 53.9);
        float Rb = bubbleR(max(fb, 45.0));
        vec2 land = bubbleC(min(t, 53.9 / 24.0), max(fb, 45.0), Rb) + vec2(0.0, -Rb * (1.0 - bubbleSq(fb)) - 5.0);
        float flap = cos(f * 1.9);
        vec2 b; float fl, head, sz = 24.0;
        if (f < 45.0) {
            float u = clamp((f - 6.0) / 39.0, 0.0, 1.0);
            float eu = u * u * (3.0 - 2.0 * u);
            vec2 start = vec2(1130.0, 760.0);
            b = mix(start, land, eu);
            b += (1.0 - eu) * vec2(22.0 * sin(f * 0.47), 26.0 * sin(f * 0.83 + 1.0)) + vec2(0.0, -70.0 * sin(PI * eu) * (1.0 - eu));
            b.y += 5.0 * flap * (1.0 - eu);
            fl = 0.28 + 0.72 * abs(flap);
            head = 1.15 - 0.9 * eu + 0.2 * sin(f * 0.6);
        } else if (f < 54.0) {
            b = land;
            fl = 0.66 + 0.34 * cos((f - 45.0) * 0.75) - 0.25 * bump(f, 45.0, 2.5);
            head = 0.25 + 0.08 * jiggle(f, 45.0, 2.4, 4.5);
        } else {
            float k = max(f - 55.0, 0.0);
            float thrown = 1.0 - exp(-k / 1.6);
            b = land + vec2(-16.0, -58.0) * thrown + vec2(-6.0, -9.0) * k + vec2(0.0, 0.25 * k * k)
                + vec2(18.0 * sin(k * 0.9) + 8.0 * sin(k * 2.3), 6.0 * flap) * smoothstep(1.5, 4.0, k);
            float wFlat = 1.0 - smoothstep(1.5, 3.0, k);
            fl = mix(0.28 + 0.72 * abs(cos(f * 2.3)), 1.0, wFlat);
            head = 0.25 + 4.2 * thrown - 0.5 * smoothstep(3.0, 7.0, k) + 0.3 * sin(k * 1.3) * smoothstep(3.0, 5.0, k);
        }
        vec2 sp = (q - b - vec2(14.0, 30.0)) / vec2(12.0 * max(fl, 0.4), 6.0);
        lin *= 1.0 - 0.16 * exp(-dot(sp, sp));
        lin = over(lin, butterfly(q, b, sz, head, fl, e));
    }
    return lin;
}
