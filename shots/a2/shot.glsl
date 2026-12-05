// a2  Sukuna's four eyes on charcoal paper. See RIG.md.
// Each eye is a rig: upper lid, lower lid, eyeball (iris + slit pupil), outer wing, inner tip, its splatter and its
// drips. Lids travel over a still eyeball, the eyeball looks around under them, the pupil answers the light.
// Beats: TL tears open f0, TR f9, BL f18, BR f27; f30 all four snap to the lens (punch + red flash).

#define SHOT_GRAIN 0.03
#define SHOT_VIGNETTE 0.38

const vec2  EC[4]   = vec2[4](vec2(423.7, 357.8), vec2(1486.2, 356.1), vec2(602.7, 827.3), vec2(1312.7, 829.8));   // aperture centre
const float EANG[4] = float[4](0.2555, -0.2653, 0.1637, -0.1431);                                                    // tilt of the eye's long axis
const float ELH[4]  = float[4](220.0, 225.1, 105.3, 104.4);                                                          // half length of the aperture
const vec2  PUPC[4] = vec2[4](vec2(444.0, 352.0), vec2(1470.0, 347.0), vec2(613.0, 827.0), vec2(1307.0, 822.0));
const vec2  PUPR[4] = vec2[4](vec2(44.0, 100.0), vec2(44.0, 100.0), vec2(26.0, 56.0), vec2(26.0, 56.0));
const float OUTER[4] = float[4](-1.0, 1.0, -1.0, 1.0);                                                               // which way the wing points along the axis
const float T0[4] = float[4](0.6, 9.0, 18.0, 27.8);   // BR's slit is lit on beat 27 and held; the lids snap at 27.8
const float ST[4] = float[4](30.0, 30.8, 33.2, 31.7);      // when each eye snaps to the lens: upper pair first, BL lags
const float TP[4] = float[4](2.6, 7.2, 1.7, 1.5);          // frames after T0 at which each eye is widest
// lid edges: height above / below the axis at 13 stations along it (make_masks.py)
const float HU[52] = float[52](
    0.0, 50.3, 66.8, 78.9, 84.2, 82.4, 88.7, 91.3, 85.8, 77.0, 59.0, 43.4, 0.0,
    0.0, 44.9, 61.6, 78.0, 87.4, 93.3, 93.8, 86.3, 87.6, 78.8, 67.1, 49.4, 0.0,
    0.0, 24.7, 34.6, 38.6, 43.2, 45.2, 47.4, 46.4, 42.7, 39.4, 31.7, 21.7, 0.0,
    0.0, 18.0, 24.8, 36.3, 42.1, 45.9, 47.7, 45.9, 45.6, 41.1, 36.8, 22.6, 0.0);
const float HL[52] = float[52](
    0.0, 25.8, 55.9, 73.9, 84.1, 89.8, 90.9, 89.3, 81.1, 66.1, 50.2, 31.6, 0.0,
    0.0, 31.9, 62.7, 64.3, 81.7, 93.8, 92.4, 91.9, 86.8, 76.4, 59.0, 25.3, 0.0,
    0.0, 15.5, 33.9, 38.4, 40.5, 44.4, 45.1, 45.8, 42.0, 35.2, 29.3, 17.9, 0.0,
    0.0, 18.0, 26.6, 33.0, 38.6, 45.7, 44.6, 42.8, 40.8, 36.8, 38.5, 22.2, 0.0);

// drawn drips: x, top y, tip y, eye
const int NDRIP = 7;
const vec4 DRIP[NDRIP] = vec4[NDRIP](
    vec4(270.3, 458.0, 535.0, 0.0), vec4(281.7, 460.0, 624.0, 0.0),
    vec4(1607.4, 462.0, 564.0, 1.0), vec4(1503.4, 482.0, 623.0, 1.0),
    vec4(539.8, 888.0, 1009.0, 2.0),
    vec4(1275.5, 878.0, 942.0, 3.0), vec4(1368.5, 888.0, 999.0, 3.0));
// where each drawn drip leaves the lid ink (measured on the masks): the run is hidden only below this, so the lid
// above keeps its whole brushed edge (cutting from the drip's top punched square notches into BR's lower lid)
const float DNECK[NDRIP] = float[NDRIP](488.0, 488.0, 520.0, 516.0, 920.0, 914.0, 916.0);
// the stare: each slit contracts on the flash one output frame (0.8 f) after the last, TL -> TR -> BL -> BR
const float CT[4] = float[4](30.1, 30.9, 31.7, 32.5);

const vec3 RED = vec3(0.93, 0.05, 0.07);
const vec3 HOT = vec3(1.0, 0.28, 0.20);
const vec3 DRIPC = vec3(0.80, 0.066, 0.078);

float lidH(int i, float n, bool up) {
    float x = clamp(n, 0.0, 1.0) * 12.0;
    int j = int(min(floor(x), 11.0));
    float fr = x - float(j);
    int b = i * 13;
    int j0 = b + max(j - 1, 0), j1 = b + j, j2 = b + j + 1, j3 = b + min(j + 2, 12);
    float p0 = up ? HU[j0] : HL[j0], p1 = up ? HU[j1] : HL[j1], p2 = up ? HU[j2] : HL[j2], p3 = up ? HU[j3] : HL[j3];
    float h = 0.5 * (2.0 * p1 + (p2 - p0) * fr + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * fr * fr + (3.0 * p1 - p0 - 3.0 * p2 + p3) * fr * fr * fr);
    return max(h, 0.0);
}

// ---- acting: how far each eye is open (0 shut .. 1 as drawn .. above 1 = wide) ----
float openOf(int i, float f) {
    float a = f - T0[i];
    if (a <= 0.0) return 0.0;
    float o;
    if (i == 0) {                       // TL: torn open, overshoots, later one slow blink and a squint at the newcomers
        o = a < 2.8 ? 1.14 * ramp(a, 0.3, 2.8) : 1.0 + 0.14 * exp(-(a - 2.8) / 1.6) * cos((a - 2.8) * 1.0);
        o *= 1.0 - 0.94 * ramp(f, 13.0, 14.3) * (1.0 - ramp(f, 15.3, 17.2));
        o *= 1.0 - 0.20 * ramp(f, 19.5, 21.5) * (1.0 - ramp(f, 25.0, 28.5));
    } else if (i == 1) {                // TR: lazy, heavy lid: half open, a held beat, then the rest; flinches when BL opens
        o = 0.44 * ramp(a, 0.2, 2.0) + 0.60 * ramp(a, 4.0, 7.4) - 0.04 * ramp(a, 7.4, 10.0);
        o *= 1.0 - 0.30 * bump(f, 18.6, 3.6);
    } else if (i == 2) {                // BL: flutters: open, twitches almost shut, open again
        o = 0.86 * ramp(a, 0.1, 1.7) - 0.62 * bump(a, 2.0, 2.8) + 0.20 * ramp(a, 3.8, 5.6) - 0.06 * ramp(a, 6.0, 9.0);
    } else {                            // BR: the last one snaps wide at once
        o = a < 1.3 ? 1.30 * ramp(a, 0.0, 1.3) : 1.0 + 0.30 * exp(-(a - 1.3) / 2.0) * cos((a - 1.3) * 0.9);
    }
    // the stare: each eye snaps on its own frame, widens, overshoots and settles to its own rest
    float d = ST[i];
    float st = ramp(f, d - 0.3, d + 0.7);
    float u = max(f - d, 0.0);
    float amp = i == 0 ? 0.16 : (i == 1 ? 0.10 : (i == 2 ? 0.24 : 0.14));
    float rest = i == 0 ? 0.98 : (i == 1 ? 0.93 : (i == 2 ? 1.05 : 1.0));
    o = mix(o, rest, st) + st * amp * exp(-u / (1.5 + 0.3 * float(i))) * cos(u * (0.9 + 0.25 * float(i)));
    o *= 1.0 + 0.010 * sin(f * (1.9 + 0.37 * float(i)) + float(i) * 1.7) * step(3.0, a);
    return max(o, 0.0);
}
float squintOf(int i, float f) {        // lower lid rise, share of the aperture
    float s = (i == 0 ? 0.075 : (i == 1 ? 0.02 : (i == 2 ? 0.0 : 0.05))) * ramp(f, ST[i] + 1.2, 36.0);
    if (i == 0) s += 0.10 * ramp(f, 19.5, 21.5) * (1.0 - ramp(f, 25.0, 28.5));
    if (i == 1) s += 0.07 * (1.0 - ramp(f, 13.0, 16.0));
    if (i == 2) s += 0.06 * bump(f, 24.0, 5.0);
    return s;
}
// where the eyes look: at the place the next eye will open, then at it, then at the lens
vec2 gazeOf(int i, float f) {
    float lag = 0.0 + 0.6 * float(i == 1) + 1.1 * float(i == 2) + 0.8 * float(i == 3);
    float g = f - lag;
    vec2 own = EC[i];
    vec2 P = own;
    P = mix(P, PUPC[1], ramp(g, 4.6, 6.0));
    P = mix(P, PUPC[2], ramp(g, 13.4, 14.8));
    P = mix(P, PUPC[3], ramp(g, 22.6, 23.9));
    float toLens = ramp(f, ST[i] - 0.6, ST[i] + 0.2);
    P = mix(P, own, toLens);
    vec2 d = P - own;
    float len = length(d);
    float gain = i < 2 ? 21.0 : 11.0;
    vec2 gz = d / max(len, 1.0) * min(len / 330.0, 1.0) * gain;
    // small saccades, each eye on its own clock
    float per = 4.3 + 1.3 * float(i);
    float k = floor(f / per), fr = fract(f / per);
    vec2 j0 = hash22(vec2(k, float(i) * 7.0 + 1.0)) - 0.5, j1 = hash22(vec2(k + 1.0, float(i) * 7.0 + 1.0)) - 0.5;
    gz += (i < 2 ? 5.0 : 3.0) * mix(j0, j1, smoothstep(0.75, 1.0, fr)) * (1.0 - 0.72 * toLens);
    // the stare trembles: a fine uneven shiver of the pupil, each eye on its own noise, harder on its clench
    float tq = ramp(f, CT[i] - 0.4, CT[i] + 0.3);
    vec2 tr = vec2(valueNoise(vec2(f * (2.3 + 0.35 * float(i)), float(i) * 5.0 + 3.0)),
                   valueNoise(vec2(f * (1.9 + 0.45 * float(i)), float(i) * 5.0 + 9.0))) - 0.5;
    gz += tq * (i < 2 ? 7.0 : 4.0) * tr * (1.0 + 1.5 * exp(-max(f - CT[i], 0.0) / 1.2));
    // rolls down from under the lid as it opens
    float a = f - T0[i];
    gz += vec2(0.0, -1.0) * (i < 2 ? 42.0 : 22.0) * exp(-max(a - 0.6, 0.0) / 1.3);
    return gz;
}
float pupilOf(int i, float f) {         // slit width, 1 = as drawn
    float a = f - T0[i];
    float tau = i == 1 ? 4.5 : (i == 3 ? 0.9 : 2.2);
    float pw = 1.0 + 1.1 * exp(-max(a - 1.0, 0.0) / tau);
    for (int j = 0; j < 4; j++) { float b = f - T0[j] - 1.2; if (j != i && b > 0.0) pw -= 0.30 * exp(-b / 2.0) * (1.0 - exp(-b / 0.5)); }   // another eye's flash pinches it
    pw += 0.07 * sin(f * 0.9 + float(i) * 2.1);
    float st = ramp(f, ST[i], ST[i] + 0.9);
    pw = mix(pw, 0.33 + 0.05 * float(i) + 0.20 * (1.0 - exp(-max(f - ST[i] - 0.5, 0.0) / (3.0 + float(i)))) + 0.03 * sin(f * 3.1 + float(i)), st);
    // the flash hits each slit in turn: it clenches to a hairline for about 1.5 output frames, then lets go a little
    // wider than before and keeps flickering on its own uneven clock
    float c = f - CT[i];
    float clench = c > 0.0 ? ramp(c, 0.0, 0.45) * (1.0 - ramp(c, 1.0, 1.9)) : 0.0;
    pw = mix(pw, 0.13 + 0.02 * float(i), clench) + 0.10 * ramp(c, 1.0, 1.9) * exp(-max(c - 1.9, 0.0) / 2.5);
    pw += 0.07 * (valueNoise(vec2(f * (1.7 + 0.3 * float(i)), float(i) * 13.0)) - 0.5) * ramp(c, 1.6, 2.6);
    return max(pw, mix(0.3, 0.12, ramp(f, CT[i] - 0.5, CT[i])));
}
// upper lid tension in the stare: drops about 5 % on the frame after the clench and holds, never still
float tenseOf(int i, float f) {
    float c = f - CT[i];
    float amt = i == 0 ? 0.055 : (i == 1 ? 0.045 : (i == 2 ? 0.07 : 0.05));
    return ramp(c, 0.4, 1.6) * (amt + 0.018 * (valueNoise(vec2(f * (1.3 + 0.4 * float(i)), 40.0 + float(i) * 7.0)) - 0.5));
}
// how much of the eye's paint is on the paper yet: a brush wipe from the middle of the lid out to the tips
float inkOn(int i, vec2 l, float a, vec2 q, float more) {
    float r = length(vec2(l.x / (2.0 * ELH[i]), l.y / (2.6 * ELH[i])));
    float sc = i < 2 ? 1.0 : 2.0;
    float streak = valueNoise(vec2(l.x * 0.012, l.y * 0.16) * sc + float(i) * 9.0) - 0.5;      // dry-brush streaks along the eye
    float rag = 0.10 * (valueNoise(q * 0.035) - 0.5) + 0.26 * streak;
    return smoothstep(0.0, 0.07, (a + 0.9) * (i == 0 ? 0.50 : 0.62) - r + rag + more);
}
// light each opening throws: swells with the lids, peaks on the widest frame, dies over about 5 output frames
float swellOf(int i, float f) {
    float a = f - T0[i];
    float s = ramp(a, 0.2, TP[i]) * exp(-max(a - TP[i], 0.0) / 2.0);
    if (i == 1) s = max(s, 0.5 * ramp(a, 0.2, 2.0) * exp(-max(a - 2.0, 0.0) / 2.0));
    return s;
}
float stareOf(int i, float f) { return ramp(f, ST[i] - 0.3, ST[i] + 0.4) * exp(-max(f - ST[i], 0.0) / 2.4); }

// a drip: (front y, progress 0..1 or -1 before it starts, bead radius, frames since it reached its tip)
vec4 dripState(int k, float f) {
    vec4 D = DRIP[k];
    int i = int(D.w);
    float h1 = hash11(float(k) + 3.0), h2 = hash11(float(k) + 11.0), h3 = hash11(float(k) + 23.0);
    float ad = f - T0[i] - 2.6 - 2.5 * h1 - (i == 2 ? 2.5 : 0.0);
    float hang = 1.4 + 2.0 * h3;                                  // the bead swells on the lid before it lets go
    float dur = (D.z - D.y) / (10.0 + 5.0 * h2);
    float u = clamp((ad - hang) / dur, 0.0, 1.0);
    // stick and slip: the run goes in 2 or 3 surges; in each the bead first hangs and swells, then lets go and
    // slides with acceleration, and stops when it has spent itself
    float nS = D.z - D.y > 110.0 ? 3.0 : 2.0;
    float sx = u * nS, sj = min(floor(sx), nS - 1.0), sf = sx - sj;
    float hold = 0.42 + 0.12 * hash11(float(k) * 7.0 + sj);
    float slip = clamp((sf - hold) / (1.0 - hold), 0.0, 1.0);
    float prog = (sj + slip * slip * (1.6 - 0.6 * slip)) / nS;
    float swell = u >= 1.0 ? 0.0 : ramp(sf, 0.0, hold) * (1.0 - slip);
    float rad = (3.4 + 3.6 * h3) * (ad < hang ? 0.35 + 0.65 * ramp(ad, 0.0, hang) : (0.80 + 0.35 * swell) * (1.0 - 0.3 * u));
    return vec4(D.y + (D.z - D.y) * clamp(prog, 0.0, 1.0), ad <= 0.0 ? -1.0 : u, rad, ad - hang - dur);
}

vec2 toLocal(int i, vec2 p) { return rot2(-EANG[i]) * (p - EC[i]); }
vec2 toRef(int i, vec2 l) { return EC[i] + rot2(EANG[i]) * l; }

vec3 shot(vec2 fragCoord, float t, float f) {
    float stareHold = smoothstep(29.6, 30.2, f);
    float stare = stareHold * exp(-max(f - 30.0, 0.0) / 2.6);

    // ---- camera: starts close on the first eye, whips to take in each newcomer, creeps in between, punches at 30 ----
    float s1 = spring(f, 7.6, 0.9, 7.0), s2 = spring(f, 16.6, 0.9, 7.0);
    vec2 c = vec2(708.0, 404.0);
    float vh = 764.0;
    c = mix(c, vec2(960.0, 508.0), s1); vh = mix(vh, 1004.0, s1);
    c = mix(c, vec2(960.0, 540.0), s2); vh = mix(vh, 1046.0, s2);
    float beatA = f - 9.0 * floor(f / 9.0);
    vh -= 16.0 * beatA / 9.0 * (1.0 - stareHold);
    vh += 40.0 * ramp(f, 28.2, 29.6);                             // pulls back before the punch
    float vhPre = vh;
    float punchIn = smoothstep(29.3, 30.5, f);
    float u2 = max(f - 30.3, 0.0);
    vh = mix(vh, 930.0 - 54.0 * exp(-u2 / 1.2) * cos(u2 * 1.3), punchIn);     // overshoots past the final size, settles
    c += vec2(0.0, 22.0) * stareHold;
    float jolt = exp(-max(beatA - 0.6, 0.0) / 1.3) * step(0.6, beatA) * (1.0 - stareHold);
    c += jolt * 7.0 * vec2(sin(f * 2.3 + 1.0), cos(f * 3.1));
    c += stare * 8.0 * vec2(sin(f * 2.9), cos(f * 2.2));
    c += vec2(3.0 * sin(t * 2.1) + 2.0 * sin(t * 3.7 + 1.0), 2.5 * sin(t * 1.7 + 2.0) + 1.5 * sin(t * 4.3));
    vec2 half_ = vec2(vh * 8.0 / 9.0, vh * 0.5) + 14.0;
    c = clamp(c, min(half_, 0.5 * REF_SIZE), max(REF_SIZE - half_, 0.5 * REF_SIZE));
    float roll = 0.004 * sin(t * 2.0) + 0.012 * stare * sin(f * 2.0) + 0.006 * jolt * sin(f * 1.7);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);
    q = clamp(q, vec2(0.5), REF_SIZE - 0.5);
    // the paper sits behind the eyes: it takes only part of the punch
    vec2 qP = clamp(c + (q - c) * mix(1.0, mix(vhPre, vh, 0.5) / vh, punchIn), vec2(0.5), REF_SIZE - 0.5);

    vec3 red = srgbToLinear(RED), hot = srgbToLinear(HOT);

    // ---- light each eye throws on the paper ----
    float lightE[4];
    vec3 paperL = vec3(0.36 + 0.10 * ramp(f, 0.0, 30.0) + 0.22 * stare);
    for (int i = 0; i < 4; i++) {
        float o = min(openOf(i, f), 1.0);
        lightE[i] = o * (0.62 + 0.05 * sin(t * 7.0 + float(i) * 2.4)) + 0.95 * swellOf(i, f) + 0.6 * stareOf(i, f) * o;
        float r = i < 2 ? 215.0 : 135.0;
        float d = length((q - EC[i]) * vec2(0.8, 1.0));
        paperL += lightE[i] * (vec3(0.40, 0.08, 0.07) * exp(-d / r) + vec3(0.05) * exp(-d / (2.2 * r)));
    }
    vec4 bg = paintLayer(L_BG, qP, e);
    float tooth = 0.75 + 0.5 * valueNoise(qP * 0.9) * valueNoise(qP * 0.23 + 7.0) * 2.0;      // paper tooth, so filled areas are not smooth
    vec3 lin = bg.rgb * mix(1.0, tooth, 0.35) * paperL;

    // miasma creeping up the paper, seen only where the eyes light it
    float mi = fbm(q * vec2(0.0035, 0.0026) + vec2(0.15 * sin(t * 0.7), t * 0.55), 4);
    lin += red * 0.020 * smoothstep(-0.1, 0.7, mi) * (paperL.r - 0.3);

    // the stare's flash is on the paper only: ink and eyes keep full contrast over it
    vec3 flash = (red * 0.26 + hot * 0.05) * exp(-max(f - 30.0, 0.0) / 1.3) * stareHold;
    lin += flash;

    // ---- splatter: thrown out of each eye as it tears, lands where it is drawn ----
    {
        int i = q.y < 660.0 ? (q.x < 960.0 ? 0 : 1) : (q.x < 960.0 ? 2 : 3);
        float a = f - T0[i] - 0.9;
        if (a > 0.0) {
            float k = 1.0 - (i == 3 ? 0.80 : 0.62) * exp(-a / (i == 3 ? 0.7 : 0.9));      // BR's burst is thrown hardest
            vec2 p = EC[i] + (q - EC[i]) / k;
            float same = step(abs(float(p.y < 660.0) - float(q.y < 660.0)) + abs(float(p.x < 960.0) - float(q.x < 960.0)), 0.5);
            vec4 sp = paintLayer(L_SPL, p, e);
            float redness = clamp((sp.r - max(sp.g, sp.b)) * 3.0, 0.0, 1.0);
            vec3 sc = sp.rgb * (1.0 + 0.9 * exp(-a / 1.5) + 0.5 * stare) ;
            sc = mix(sp.rgb * paperL + flash, sc, redness);
            lin = over(lin, vec4(sc, sp.a * same));
        }
    }

    // ---- eyes ----
    for (int i = 0; i < 4; i++) {
        float a = f - T0[i];
        if (a < -5.5) continue;
        vec2 ec = EC[i];
        float big = i < 2 ? 1.0 : 0.5;
        if (abs(q.x - ec.x) > 520.0 * big + 60.0 || abs(q.y - ec.y) > 360.0 * big + 80.0) continue;
        float Lh = ELH[i];
        float hz = 2.0 + 0.45 * float(i);

        // the whole eye: floats a little off the paper, kicks wider and flatter as it tears, recoils at the stare
        vec2 p = q - (1.5 + big) * vec2(sin(f * (0.23 + 0.03 * float(i)) + float(i) * 1.9), cos(f * (0.19 + 0.02 * float(i)) + float(i) * 2.3));
        float kick = step(0.0, a) * exp(-max(a, 0.0) / 1.4) * (i == 1 ? 0.4 : 1.0) + 0.7 * stare;
        p = stretch(p, ec, vec2(1.0 + 0.045 * kick, 1.0 - 0.03 * kick), 1.0);
        // outer wing whips late and settles; inner tip quivers on its own clock
        vec2 l0 = toLocal(i, p);
        float du = OUTER[i] * l0.x;
        float wig = jiggle(f, T0[i] + 1.4, hz, 4.0) * (i == 1 ? 0.5 : 1.0) + 0.55 * jiggle(f, 30.8 + 0.3 * float(i), hz + 0.6, 4.5);
        vec2 rootO = toRef(i, vec2(OUTER[i] * 0.80 * Lh, -0.25 * Lh));
        p = sway(p, rootO, 1.7 * Lh, OUTER[i] * (0.11 * wig + 0.012 * sin(f * 0.45 + float(i))), smoothstep(0.70 * Lh, 1.25 * Lh, du));
        vec2 rootI = toRef(i, vec2(-OUTER[i] * 0.95 * Lh, 0.2 * Lh));
        float wigI = jiggle(f, T0[i] + 2.0, hz + 1.1, 6.0) + 0.5 * jiggle(f, 31.2, hz + 1.5, 6.0);
        p = sway(p, rootI, 0.9 * Lh, -OUTER[i] * 0.08 * wigI, smoothstep(0.85 * Lh, 1.3 * Lh, -du));

        // lids, in the eye's own frame (u along the eye, v down)
        vec2 l = toLocal(i, p);
        float n = (l.x + Lh) / (2.0 * Lh);
        float hu = lidH(i, n, true), hl = lidH(i, n, false);
        float span = hu + hl;
        float o = openOf(i, f), oD = openOf(i, f - 2.2);
        float sq = squintOf(i, f);
        float vClose = 0.70 * hl;
        float tense = tenseOf(i, f);
        float vUe = mix(vClose, -hu, o * (1.0 - tense));
        float vUd = mix(vClose, -hu, oD * (1.0 - tenseOf(i, f - 2.2)));
        float vLe = max(mix(vClose, hl, min(o, 1.0)) - sq * span * min(o, 1.0), vUe);
        float v = l.y;
        // upper lid: the ink edge rides the lid; the brush strokes above it follow late
        float lagW = smoothstep(10.0, 80.0 * big + 20.0, vUe - v);
        float vUs = vUe + clamp(vUd - vUe, -34.0 * big, 34.0 * big) * 0.75 * lagW;
        vec2 srcU = toRef(i, vec2(l.x, v - (vUs + hu)));
        // lower lid
        float dL = clamp(hl - vLe, 0.0, 40.0);
        vec2 srcL = toRef(i, vec2(l.x, v + dL * (1.0 - smoothstep(0.0, 64.0, v - vLe))));
        // eyeball: still behind the lids; it turns to look, the slit answers the light
        float topS = max(vUe, -hu);
        float vI = topS + (v - vUe) * (vLe - topS) / max(vLe - vUe, 1e-3);
        vec2 gz = rot2(-EANG[i]) * gazeOf(i, f);
        vec2 li = slide(vec2(l.x, vI), toLocal(i, PUPC[i]), vec2(0.86 * Lh, i < 2 ? 104.0 : 54.0), gz);
        vec2 srcI = toRef(i, li);
        float pw = pupilOf(i, f);
        float wP = ellipseMask(srcI, PUPC[i], PUPR[i], 0.9 * PUPR[i].x);
        // the slit's squeeze stays on the iris: near the drawn lids it fades out, or it smears the lid's brush
        // strokes sideways into striped slabs (BR's lower lid at the stare, when the slit is thinnest)
        float nI = clamp((li.x + Lh) / (2.0 * Lh), 0.0, 1.0);
        wP *= (1.0 - smoothstep(lidH(i, nI, false) - 22.0 * big - 6.0, lidH(i, nI, false) - 6.0, li.y))
            * smoothstep(-lidH(i, nI, true) + 6.0, -lidH(i, nI, true) + 22.0 * big + 6.0, li.y);
        srcI.x = PUPC[i].x + (srcI.x - PUPC[i].x) / mix(1.0, pw, wP);

        int L = i + 1;
        float wU = clamp(0.5 - (v - vUe) / (1.4 * e), 0.0, 1.0);
        float wL = clamp(0.5 + (v - vLe) / (1.4 * e), 0.0, 1.0) * (1.0 - wU);
        float inAp = step(0.001, span);
        wU = mix(1.0, wU, inAp); wL *= inAp;
        vec4 eye = vec4(0.0);
        float wI = 1.0 - wU - wL;
        if (wI > 0.0) eye += wI * paintLayer(L, srcI, e);
        if (wU > 0.0) eye += wU * paintLayer(L, srcU, e);
        if (wL > 0.0) {
            vec4 cL = paintLayer(L, srcL, e);
            if (i == 3) {
                // BR's traced lower lid broke into striped blocks under the pupil (a trace fault in the layer, ref
                // x 1215-1355). Over that span the lid is redrawn from BL's own lower lid, mirrored end for end and
                // seated on BR's lid line: one continuous brushed lash line with the art's ragged ink edge.
                vec2 lL = toLocal(3, srcL);
                float nL = clamp((lL.x + Lh) / (2.0 * Lh), 0.0, 1.0);
                float yB = lL.y - lidH(3, nL, false) + lidH(2, 1.0 - nL, false);
                vec2 pB = toRef(2, vec2(-lL.x * ELH[2] / ELH[3], yB));
                float wC = smoothstep(0.0, 0.08, nL) * (1.0 - smoothstep(0.66, 0.76, nL))
                         * (1.0 - smoothstep(26.0, 36.0, lL.y - lidH(3, nL, false)));
                if (wC > 0.0) cL = mix(cL, paintLayer(L_BL, pB, e), wC);
            }
            eye += wL * cL;
        }

        // drips of this eye run down from the lid: hide what has not run yet
        float dripHide = 0.0;
        for (int k = 0; k < NDRIP; k++) {
            vec4 D = DRIP[k];
            if (int(D.w) != i) continue;
            vec4 S = dripState(k, f);
            float running = step(S.y, 1.0 - 1e-4);
            float full = ramp(S.w, 0.0, 5.0);
            float adx = abs(q.x - D.x);
            // the run is a hairline just behind the bead and fattens higher up, and later everywhere
            float wT = mix(1.5, 13.0, max(smoothstep(0.0, 80.0, S.x - q.y), full));
            float nk = DNECK[k];
            // the hidden column opens out from a point at the neck, so it never shows a square end
            float inCol = 1.0 - smoothstep(9.0, 12.0, adx + 10.0 * (1.0 - smoothstep(nk, nk + 14.0, q.y)));
            float below = smoothstep(max(S.x, nk) - 1.0, max(S.x, nk) + 1.0, q.y) * running;
            float outside = smoothstep(wT - 0.8, wT + 0.8, adx) * (1.0 - full);
            eye.a *= 1.0 - inCol * max(below, outside * smoothstep(nk, nk + 18.0, q.y));
            dripHide = max(dripHide, (1.0 - smoothstep(12.0, 95.0, adx)) * smoothstep(S.x - 25.0, S.x + 55.0, q.y) * running);
        }

        float vis = inkOn(i, l, a, q, 0.0);
        // rim light: a tight hot line on the paper that hugs the lids where they are NOW, never a fog
        float vMid = 0.5 * (vUe + vLe);
        float d = layerDist(L, v < vMid ? srcU : srcL);
        float sw = swellOf(i, f), stS = stareOf(i, f);
        float pulse = sw + 0.4 * stS;
        float rr = length(vec2(l.x / (1.12 * Lh), v / (0.74 * Lh)));          // 1 = just outside the lids
        float nearLid = 1.0 - smoothstep(0.78, 1.08, rr);
        // a drawn rim, not a bloom: two flat tones with ragged brushed edges that flare out on the opening and draw
        // back in. Width follows the pulse; nothing is shaded by distance, so there are no contour bands.
        float rimOn = smoothstep(0.10, 0.22, pulse);
        float jag = 2.6 * (valueNoise(vec2(l.x * 0.045, l.y * 0.03) + float(i) * 11.0) - 0.5)
                  + 1.2 * (valueNoise(q * 0.35) - 0.5);
        float w1 = (0.6 + 0.4 * big) * (1.5 + 6.0 * pulse) * rimOn;
        float w2 = w1 * 1.8 + 1.5 * rimOn;
        float gate = step(0.0, d) * inkOn(i, l, a, q, 0.16) * (1.0 - dripHide) * nearLid;
        float b1 = fillAA(d + jag - w1, max(e, 0.8)) * rimOn;
        float b2 = fillAA(d + jag - w2, max(e, 0.8)) * rimOn;
        vec3 rimCol = mix(red * 0.50, mix(red, hot, 0.5) * 1.05, b1 / max(b2, 1e-3));
        float rimCov = b2 * gate;

        float redness = clamp((eye.r - max(eye.g, eye.b)) * 3.0, 0.0, 1.0);
        vec3 ecol = eye.rgb * (1.0 + (0.20 + 0.05 * sin(t * 7.0 + float(i))) * redness) + hot * redness * (0.45 * sw + 0.12 * stS);
        ecol = mix(ecol, hot * 1.3, redness * ramp(a, 0.0, 0.8) * exp(-max(a, 0.0) / 0.9) * 0.8);       // tears open white-hot
        ecol = mix(ecol, eye.rgb * paperL, (1.0 - redness) * smoothstep(0.004, 0.012, luminance(eye.rgb)));   // carried paper sits at the paper's level
        float inkness = 1.0 - smoothstep(0.003, 0.008, luminance(eye.rgb));
        ecol += flash * (1.0 - redness) * smoothstep(0.85, 1.15, rr);        // the ink fringe out on the paper takes the flash with it; the lids stay black
        lin = over(lin, vec4(ecol, eye.a * vis));
        lin = mix(lin, rimCol, rimCov * (1.0 - eye.a * vis * max(redness, inkness)));

        // before it opens: a hairline seam where the lids will part, growing from the middle; then it thickens and
        // bulges in the middle (an ink-lipped slit with the iris showing through) before the lids let go
        if (a < 2.4 && o < 0.22) {
            float grow = i == 0 ? 0.30 + 0.25 * ramp(f, -1.0, 0.6) : 0.6 * ramp(a, -5.0, -0.4);
            float xs = clamp(abs(n - 0.5) / max(grow, 1e-3), 0.0, 1.0);
            float bul = i == 3 ? ramp(a, -2.6, -0.3) : ramp(a, -1.7, 0.5);     // BR: bulges early, holds, then snaps
            float vS = vClose + 1.5 * sin(f * 3.3 + l.x * 0.06) * (1.0 - bul);
            float taper = (1.0 - xs * xs) * (1.0 - 0.6 * xs);                  // both ends run out to a point
            float hB = (0.9 + 1.2 * grow + (i < 2 ? 9.0 : 5.5) * bul) * taper;
            float dS = abs(v - vS) - hB;
            float inL = (1.0 - smoothstep(0.82, 1.0, xs)) * step(abs(n - 0.5), grow) * inAp;
            float fade = 1.0 - smoothstep(0.03, 0.20, o);
            float lip = fillAA(dS - 2.4 * bul * taper, max(e, 0.8)) * bul;
            lin = mix(lin, vec3(0.003), 0.92 * lip * inL * fade * vis);
            float core = fillAA(dS, max(e, 0.8)) * inL * fade;
            vec3 scol = mix(hot, red * 1.25, 0.6 * bul) * (0.78 + 0.22 * sin(f * 5.0 + float(i)));
            lin = mix(lin, scol, core);
            lin += red * 0.20 * exp(-max(dS, 0.0) / (5.0 + 4.0 * bul)) * (1.0 - xs) * grow * fade * (1.0 - core);
        }
    }

    // ---- drips: a bead swells on the lid, runs and gathers speed; a drop hangs at the tip, swells, lets go ----
    for (int k = 0; k < NDRIP; k++) {
        vec4 D = DRIP[k];
        vec4 S = dripState(k, f);
        if (S.y < 0.0) continue;
        vec3 dc = srgbToLinear(DRIPC) * (1.0 + 0.3 * stare);
        if (S.y < 1.0) {
            float db = length((q - vec2(D.x, S.x - 0.6 * S.z)) * vec2(1.0, 0.72 + 0.2 * (1.0 - S.y))) - S.z;
            lin = mix(lin, dc, fillAA(db, max(e, 0.8)));
        }
        for (int r = 0; r < 2; r++) {
            float hk = hash11(float(k) * 5.0 + float(r) * 17.0 + 1.0);
            float wait = 0.8 + 3.0 * hk;
            float tr = r == 0 ? S.w - wait : f - (30.6 + 4.0 * hk);
            float radD = 2.6 + 3.4 * hk;
            float topY = r == 0 ? D.z : S.x;
            bool second = r == 1 && S.y >= 0.5 && hk <= 0.6;
            // the hanging bead: swells and sags at the tip, pinches off, snaps back when the drop leaves
            float sg = 0.0;
            if (r == 0 && S.w > 0.0) sg = tr < 0.0 ? ramp(S.w, 0.0, wait) : exp(-tr / 0.5);
            if (second) sg = tr < 0.0 ? ramp(tr, -1.8, 0.0) : exp(-tr / 0.5);
            if (sg > 0.02) {
                float dh = length((q - vec2(D.x, topY + 3.5 * sg)) * vec2(1.0, 1.0 - 0.3 * sg)) - (1.5 + (radD - 0.6) * sg);
                lin = mix(lin, dc, fillAA(dh, max(e, 0.8)));
            }
            if (tr <= 0.0 || (r == 1 && !second)) continue;
            float y = topY + 5.0 + 0.3 * tr + 3.4 * tr * tr;               // falls with real acceleration
            if (tr < 0.7) {                                                  // the neck it pinches off along
                float nd = sdSegment(q, vec2(D.x, topY + 3.0), vec2(D.x, y - 2.0)) - 1.3 * (1.0 - tr / 0.7);
                lin = mix(lin, dc, fillAA(nd, max(e, 0.8)));
            }
            float len = min(2.0 + 9.0 * tr, 40.0 * (0.5 + hk));
            vec2 pd = q - vec2(D.x + 0.6 * sin(float(k) * 3.0), y);
            float hgt = clamp(-pd.y / len, 0.0, 1.0);
            float dd = length(vec2(pd.x, pd.y + len * hgt)) - radD * (1.0 - 0.92 * hgt);
            if (hk > 0.45) dd = min(dd, length(pd + vec2(0.0, len + 9.0 + 4.0 * tr * tr)) - 1.5);     // a small one follows
            lin = mix(lin, dc, fillAA(dd, max(e, 0.8)) * (1.0 - smoothstep(1040.0, 1078.0, y)));
        }
    }

    // ---- the world answers the flash: three new drips well out of the lower lids, hang, swell, then run ----
    for (int k = 0; k < 3; k++) {
        int i = k == 0 ? 0 : (k == 1 ? 1 : 3);
        float nn = k == 0 ? 0.60 : (k == 1 ? 0.36 : 0.55);
        float t0 = 30.4 + (k == 0 ? 0.0 : (k == 1 ? 0.9 : 1.6));
        float ad = f - t0;
        if (ad <= 0.0) continue;
        float sc = i < 2 ? 1.0 : 0.6;
        vec2 top = toRef(i, vec2((2.0 * nn - 1.0) * ELH[i], lidH(i, nn, false) - 7.0 * sc));
        float hang = 1.6 + 0.5 * float(k);
        float run = max(ad - hang, 0.0);
        float front = top.y + 6.0 * sc * ramp(ad, 0.0, hang) + (9.0 + 2.0 * float(k)) * run * run * sc;
        float br = sc * (2.0 + 2.6 * ramp(ad, 0.0, hang)) * (1.0 - 0.25 * ramp(run, 0.0, 3.0));
        vec3 dc = srgbToLinear(DRIPC) * (1.0 + 0.3 * stare);
        float tw = sc * mix(2.6, 1.2, clamp((q.y - top.y) / max(front - top.y, 1.0), 0.0, 1.0));
        float dd = min(sdSegment(q, top, vec2(top.x, front - br)) - tw,
                       length((q - vec2(top.x, front - 0.5 * br)) * vec2(1.0, 0.75)) - br);
        lin = mix(lin, dc, fillAA(dd, max(e, 0.8)));
    }

    // ---- droplets flung off the lid as it tears: thrown up and out, pulled down, smeared along their path ----
    for (int k = 0; k < 26; k++) {
        int i = min(k / 5, 3);                                   // BR, the accent, throws 11 instead of 5
        float h1 = hash11(float(k) * 3.0 + 1.0), h2 = hash11(float(k) * 3.0 + 2.0), h3 = hash11(float(k) * 3.0 + 3.0);
        float tau = f - T0[i] - 0.9 - 0.8 * h3;
        if (tau <= 0.0 || tau > 13.0) continue;
        float big = i < 2 ? 1.0 : 0.55;
        float boost = i == 3 ? 1.6 : 1.0;
        vec2 P0 = toRef(i, vec2((2.0 * h1 - 1.0) * 1.0 * ELH[i], -150.0 * big + 60.0 * big * abs(2.0 * h1 - 1.0)));
        float angv = -1.5708 + (2.0 * h1 - 1.0) * 1.15 + 0.35 * (h2 - 0.5);
        vec2 V = (20.0 + 26.0 * h2) * big * boost * vec2(cos(angv), sin(angv));
        float drag = 1.0 - exp(-tau / 4.0);
        vec2 A = P0 + V * 4.0 * drag + vec2(0.0, 0.85 * tau * tau);
        float tb = max(tau - 0.45, 0.0);
        vec2 B = P0 + V * 4.0 * (1.0 - exp(-tb / 4.0)) + vec2(0.0, 0.85 * tb * tb);
        float rad = (2.2 + 3.0 * h3) * big * mix(1.0, 1.35, boost - 1.0) * (1.0 - smoothstep(7.0, 13.0, tau));
        float dd = sdSegment(q, A, B) - rad;
        lin = mix(lin, red * (0.8 + 0.6 * exp(-tau / 2.0)), fillAA(dd, max(e, 0.8)) * step(0.05, rad));
    }

    // ---- ash drifting up through the light ----
    for (int k = 0; k < 16; k++) {
        vec2 h = hash22(vec2(float(k), 5.0));
        float hh = hash11(float(k) + 40.0);
        vec2 P = vec2(h.x * 1920.0 + 26.0 * sin(f * 0.11 + float(k) * 2.0), mod(h.y * 1080.0 - f * (2.0 + 4.0 * hh), 1080.0));
        float dd = length(q - P) - (1.2 + 1.8 * hh);
        lin += (vec3(0.05) + red * 0.5) * (paperL.r - 0.3) * fillAA(dd, max(e, 0.8)) * 0.6;
    }

    return lin;
}
