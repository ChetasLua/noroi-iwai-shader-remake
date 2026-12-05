// a3  Title 呪, brushed on in six slammed strokes, then burnt. See RIG.md.
// f0,3,6,9,12,15: each stroke is SLAMMED on (fast-start sweep along its own path, ragged dry-brush front, the end
// pooling, a one-frame paper jolt and a settle, specks thrown along the stroke, the art's blots blooming where they land).
// f15.6-16.6: the finished black kanji holds; f16.6 the edge seeps red.
// f17.5 CUT: one hard inverted frame (black ground, white kanji), one white-out frame, then fire: the kanji swells
// and snaps back, its edge boils, flame tongues climb off every upper edge, a shock ring throws the embers outward,
// drips bead, hang, run and drop. f30-35: white blooms out of the kanji and eats the frame (last frame pure white).

#define SHOT_GRAIN 0.0
#define SHOT_VIGNETTE 0.0

const float CUT = 17.5;
const vec2 KC = vec2(960.0, 540.0);
const vec2 PC[6] = vec2[6](vec2(440.0, 480.0), vec2(680.0, 430.0), vec2(960.0, 300.0), vec2(1300.0, 270.0), vec2(780.0, 780.0), vec2(1300.0, 820.0));
// each slam is two output frames: A (smear, the brush ~2/3 along, thin, dry-brush streaks at the front) and
// B (landed, overshot, spray thrown forward). AF = the f of frame A (output frames 0, 4, 8, 11, 15, 19).
const float AF[6] = float[6](0.0, 3.2, 6.4, 8.8, 12.0, 15.2);
const float SD = 0.85;                                                // frames the sweep takes
// the path the brush follows for each stroke (7 points, padded by repeating the last)
const vec2 SP[42] = vec2[42](
    vec2(420.0, 310.0), vec2(440.0, 520.0), vec2(460.0, 760.0), vec2(460.0, 760.0), vec2(460.0, 760.0), vec2(460.0, 760.0), vec2(460.0, 760.0),
    vec2(560.0, 320.0), vec2(700.0, 250.0), vec2(780.0, 330.0), vec2(730.0, 590.0), vec2(560.0, 640.0), vec2(560.0, 640.0), vec2(560.0, 640.0),
    vec2(1180.0, 410.0), vec2(860.0, 440.0), vec2(800.0, 170.0), vec2(1180.0, 110.0), vec2(1180.0, 110.0), vec2(1180.0, 110.0), vec2(1180.0, 110.0),
    vec2(1180.0, 110.0), vec2(1330.0, 80.0), vec2(1430.0, 180.0), vec2(1300.0, 440.0), vec2(1180.0, 420.0), vec2(1180.0, 420.0), vec2(1180.0, 420.0),
    vec2(940.0, 500.0), vec2(960.0, 620.0), vec2(800.0, 820.0), vec2(470.0, 1005.0), vec2(470.0, 1005.0), vec2(470.0, 1005.0), vec2(470.0, 1005.0),
    vec2(1110.0, 490.0), vec2(1090.0, 650.0), vec2(1040.0, 850.0), vec2(1200.0, 950.0), vec2(1480.0, 950.0), vec2(1590.0, 880.0), vec2(1420.0, 610.0));
const vec2 SE[6] = vec2[6](vec2(460.0, 760.0), vec2(560.0, 640.0), vec2(1180.0, 110.0), vec2(1180.0, 420.0), vec2(470.0, 1005.0), vec2(1420.0, 610.0));
const vec2 ST[6] = vec2[6](vec2(0.083, 0.997), vec2(-0.96, 0.28), vec2(0.987, -0.156), vec2(-0.986, -0.164), vec2(-0.872, 0.489), vec2(-0.533, -0.846));
const float DSPEED = 330.0;                                           // px per frame the thrown ink travels
const float LEAD = 0.3;                                               // the brush is down this long before frame A

float landT(int k) { return AF[k] - LEAD + SD; }                      // frame the stroke lands complete

// which stroke a reference position belongs to (boundaries torn by noise so a join reads as brush, not a ruler)
int region(vec2 p0) {
    vec2 p = p0 + 6.0 * vec2(fbm(p0 * 0.035, 3), fbm(p0 * 0.035 + 31.0, 3));
    float x = p.x, y = p.y;
    float xs = x + 56.0 * (valueNoise(vec2(p0.y * 0.30, 5.0)) - 0.5);
    float bx = y < 170.0 ? 728.0 : (y < 300.0 ? 733.0 + (y - 170.0) * 0.56 : (y < 400.0 ? 812.0 : 812.0 + (y - 400.0) * 0.2));
    bool kuchi = (x < bx && y < 625.0) || (x < 720.0 && y < 800.0);
    if (kuchi) return xs < 560.0 ? 0 : 1;
    if (x > 1300.0 && (y < 560.0 || (x > 1525.0 && y < 700.0))) return 3;
    if (y < 500.0 - (x - 800.0) * 0.06) return xs < 1180.0 ? 2 : 3;
    return x < (y < 640.0 ? 1015.0 : max(1015.0 - (y - 640.0) * 0.5, 900.0)) ? 4 : 5;
}

// nearest point of stroke k's path: x = how far along (0..1), y = signed distance across the brush
vec2 strokeParam(int k, vec2 p) {
    float best = 1e9, acc = 0.0, sBest = 0.0, side = 0.0;
    for (int i = 0; i < 6; i++) {
        vec2 a = SP[k * 7 + i], ab = SP[k * 7 + i + 1] - a;
        float L = length(ab);
        if (L < 1.0) continue;
        float h = clamp(dot(p - a, ab) / (L * L), 0.0, 1.0);
        vec2 r = p - a - ab * h;
        float d = length(r);
        if (d < best) { best = d; sBest = acc + h * L; side = (ab.x * r.y - ab.y * r.x) / L; }
        acc += L;
    }
    return vec2(sBest / max(acc, 1.0), side);
}

// far-field distance to the kanji (layerDist saturates at 60 px): distance to the nearest brush path minus a half width
float farDist(vec2 p) {
    float best = 1e9;
    for (int k = 0; k < 6; k++)
        for (int i = 0; i < 6; i++) {
            vec2 a = SP[k * 7 + i], ab = SP[k * 7 + i + 1] - a;
            float h = clamp(dot(p - a, ab) / max(dot(ab, ab), 1.0), 0.0, 1.0);
            best = min(best, length(p - a - ab * h));
        }
    return best - 48.0;
}

// frames since the brush passed over p (negative: not yet). The sweep starts fast and eases into the landing;
// bristles arrive early or late in uneven clumps, plus a 2D tear so the front is never a straight comb.
float inkAge(vec2 p, float f, out vec2 sp, out int k) {
    k = region(p);
    sp = strokeParam(k, p);
    float kf = float(k);
    float b = 0.55 * valueNoise(vec2(sp.y * 0.21 + 40.0, kf * 7.3)) + 0.30 * valueNoise(vec2(sp.y * 0.93 + 3.0, kf * 2.1))
            + 0.15 * hash11(floor(sp.y * 0.6) + kf * 31.0);
    float s = clamp(sp.x + 0.11 * (b - 0.5) + 0.05 * fbm(p * 0.045 + kf, 2), 0.0, 1.0);
    float u = 1.0 - pow(1.0 - s, 0.4);
    return f - (AF[k] - LEAD) - u * SD;
}

// the sheet answers every landing: a ring travels out from the stroke and displaces what is drawn on it
vec2 ripple(vec2 q, float f, out float sh) {
    vec2 o = vec2(0.0);
    sh = 0.0;
    for (int k = 0; k < 6; k++) {
        float age = f - landT(k) + 0.4;
        if (age < 0.0) continue;
        vec2 d = q - PC[k];
        float r = length(d) + 1e-3;
        float ph = (r - 300.0 * age) / 120.0;
        float amp = exp(-ph * ph) * exp(-age / 2.2);
        o += d / r * 6.0 * amp * sin(ph * 2.2 + 1.0);
        sh += 0.03 * amp * cos(ph * 2.2 + 1.0);
    }
    return o;
}

// ink running down from the strokes, one continuous body per column: a fillet at the root, a tail that thins as it
// gets longer, a round bead at the tip that stretches while it runs fast and rounds up when it slows. Each column has
// its own start, creep, hang and run; heroes swell while hanging, run, then a drop separates, falls clear of the tail
// and accelerates. The tail is measured from the ink edge straight above p (traced on the distance field), so it
// never breaks into slices. g = frames since ink may run.
float dripLen(float gg, float a, float hang, float run, float L) {
    float go = smoothstep(a + hang, a + hang + run, gg);
    return L * (0.18 * clamp(gg / a, 0.0, 1.0) + 0.82 * go);
}
float drip(vec2 p, float g, out float inner, out vec2 src) {
    inner = -9.0;
    src = p;
    const float CW = 30.0;
    float cx = floor(p.x / CW);
    if (hash11(cx * 1.73 + 3.1) < 0.42) return 0.0;
    float hero = step(0.76, hash11(cx + 77.0));
    float x0 = (cx + 0.3 + 0.4 * hash11(cx + 9.7)) * CW;
    float hw = hash11(cx + 4.4);
    float w0 = mix(1.3 + 3.8 * hw * hw, 5.0 + 2.5 * hw, hero);
    float dx = abs(p.x - x0);
    if (dx > w0 * 3.0 + 3.0) return 0.0;
    float gg = g - 11.0 * hash11(cx + 31.0);
    if (gg <= 0.0) return 0.0;
    float a = 2.5 + 3.5 * hash11(cx + 41.0);
    float hang = mix(0.8, 2.6, hero) + hash11(cx + 51.0);
    float run = mix(4.0, 2.2, hero) + 2.0 * hash11(cx + 61.0);
    float L = (50.0 + 200.0 * hash11(cx + 55.0)) * mix(1.0, 1.4, hero);
    float len = dripLen(gg, a, hang, run, L);
    float speed = (len - dripLen(gg - 0.4, a, hang, run, L)) / 0.4;      // px per frame the tip is moving
    float go = smoothstep(a + hang, a + hang + run, gg);
    float swell = clamp((gg - a) / hang, 0.0, 1.0) * (1.0 - go);
    float ft = gg - (a + hang + run) - 0.8;                               // time since a hero's drop let go
    bool dropped = hero > 0.5 && ft > 0.0 && ft < 8.0;
    float rd = w0 * 1.3;
    float fall = dropped ? 6.0 + 14.0 * ft + 22.0 * ft * ft : 0.0;
    float reachS = len + (dropped ? fall + 3.0 * rd : 0.0) + 6.0;
    // trace up the column to the lower edge of the ink above p
    float sAt = 0.0;
    bool hit = false;
    for (int i = 0; i < 40; i++) {
        float dd = layerDist(L_INK, vec2(x0, p.y - sAt));
        if (dd < 0.6) { hit = true; sAt += max(dd, 0.0); break; }
        sAt += max(dd, 2.0);
        if (sAt > reachS) break;
    }
    if (!hit) return 0.0;
    src = vec2(x0, p.y - sAt - 2.0);
    // tail + bead as one signed distance (negative inside)
    float rb = w0 * (1.0 + mix(0.45, 1.0, hero) * (0.5 + 0.9 * swell)) * (dropped ? 0.6 : 1.0);
    float stretchB = 1.0 + clamp(speed / 45.0, 0.0, 1.6);                 // fast: a long teardrop; slow: round
    float tip = max(len, 1.0);
    float bc = max(tip - rb * stretchB, 0.0);
    float tW = w0 * mix(1.0, 0.5, clamp(sAt / max(tip, 1.0), 0.0, 1.0)) * mix(1.0, 0.7, go * (1.0 - 0.4 * hero));
    tW += 1.8 * w0 * exp(-sAt / 5.0);                                    // fillet where it leaves the stroke
    float dTail = sAt <= bc ? dx - tW : 1e3;
    float dBead = (length(vec2(dx, (sAt - bc) / stretchB)) - rb);
    float sd = min(dTail, dBead);
    if (dropped) {
        float dc = tip + fall + rd;                                       // the separated drop, falling clear
        float st2 = 1.0 + clamp((14.0 + 44.0 * ft) / 120.0, 0.0, 0.8);
        sd = min(sd, length(vec2(dx, (sAt - dc) / st2)) - rd);
    }
    inner = -sd;
    return 1.0 - smoothstep(-0.8, 0.8, sd);
}

// specks thrown off the end of each stroke, along its direction: fly ~2 frames, land, wobble, stay. After the cut
// they lift off as sparks. Returns coverage; sdw = a small tight shadow under the drops still in the air.
float spray(vec2 p, float f, out float sdw) {
    float cov = 0.0;
    sdw = 0.0;
    float g = max(f - CUT, 0.0);
    for (int k = 0; k < 6; k++) {
        float age = f - landT(k) + 0.5;
        if (age < 0.0) continue;
        float keep = 0.25 + 0.6 * hash11(float(k) * 5.3 + 1.0);          // each stroke throws a different amount
        for (int j = 0; j < 7; j++) {
            vec3 r = hash32(vec2(float(j) + 3.0, float(k) * 13.0 + 5.0));
            if (hash11(float(j) * 3.7 + float(k) * 11.0) > keep) continue;
            vec2 dir = rot2((r.x - 0.5) * 0.9) * ST[k];
            float dist = 50.0 + 270.0 * r.y * r.y;
            float fly = 1.2 + 1.0 * r.z;
            float u = clamp(age / fly, 0.0, 1.0);
            float air = sin(3.14159 * u);
            vec2 pos = SE[k] + dir * dist * (1.0 - (1.0 - u) * (1.0 - u) * (1.0 - u));
            pos += vec2(9.0 * sin(g * 0.8 + r.x * 6.0), -(25.0 + 80.0 * r.z) * pow(g, 1.25));
            float rad = (1.4 + 5.2 * r.z * r.z) * (1.0 + 0.25 * smoothstep(0.85, 1.0, u) + 0.3 * jiggle(age, fly, 4.0, 6.0)) * exp(-g / 9.0);
            vec2 dl = p - pos;
            float along = dot(dl, dir), across = dot(dl, vec2(-dir.y, dir.x));
            float rough = 0.75 + 0.5 * valueNoise(dl * 0.35 + r.xy * 50.0);
            float dd = length(vec2(along / (1.0 + 2.4 * (1.0 - u)), across)) - rad * rough;
            cov = max(cov, 1.0 - smoothstep(-1.0, 1.0, dd));
            vec2 ds = dl - vec2(4.0, 6.0) * air;
            sdw = max(sdw, air * (1.0 - smoothstep(rad, rad * 2.0 + 3.0, length(ds))));
        }
    }
    return cov;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    vec3 red = srgbToLinear(vec3(0.95, 0.06, 0.04));
    vec3 ember = srgbToLinear(vec3(1.0, 0.42, 0.10));
    vec3 inkC = srgbToLinear(vec3(0.035, 0.037, 0.04));
    float e;

    if (f < CUT) {
        // ---- camera: hand-held drift, a one-frame jolt along each stroke as it lands, a settle, a slow push ----
        int kl = -1;
        for (int k = 0; k < 6; k++) if (f >= landT(k)) kl = k;
        float lfL = kl < 0 ? 99.0 : f - landT(max(kl, 0));
        vec2 dirL = ST[max(kl, 0)];
        // arrival frame B (lands 0.25 f before it): the sheet is hit, 14 px against the stroke, pushed in, rolled;
        // the next frame it springs a little back past rest; the one after it is still
        float jolt = step(0.0, lfL) * (1.0 - step(0.75, lfL));
        float settle = step(0.75, lfL) * (1.0 - step(1.55, lfL));
        vec2 c = KC + 4.0 * vec2(fbm(vec2(f * 0.11, 3.0), 2), fbm(vec2(f * 0.09, 17.0), 2));
        c += dirL * (14.0 * jolt - 5.0 * settle) + vec2(-dirL.y, dirL.x) * 3.0 * settle;
        float vh = 1028.0 - 26.0 * f / 18.0 + 14.0 * ramp(f, 15.9, 17.4) - 26.0 * jolt + 6.0 * settle;
        float roll = 0.008 * (kl == 1 || kl == 3 || kl == 5 ? -1.0 : 1.0) * (jolt - 0.4 * settle);
        vec2 q = camera(fragCoord, c, vh, roll, e);

        float sh;
        vec2 p = q + ripple(q, f, sh);
        vec2 pp = clamp(p, vec2(1.0), REF_SIZE - 2.0);
        vec3 paper = paintLayer(L_BG, pp, e).rgb;
        paper *= 1.0 + 0.02 * (valueNoise(p * 0.9 + floor(f * 0.5) * 17.0) - 0.5) + sh;

        float sdw;
        float fly = spray(p, f, sdw);
        paper *= 1.0 - 0.14 * sdw;

        // the strokes
        vec2 sp;
        int k;
        float age = inkAge(p, f, sp, k);
        float on = smoothstep(0.0, 0.03, age);
        float ag = max(age, 0.0);
        // while the brush travels (frame A) the stroke is thin and drawn out; once it lands (frame B) it overshoots
        // fat, then soaks back to the drawing
        float fk = f - landT(k);
        float thr = fk < 0.0 ? -3.0 - 4.0 * exp(-ag / 0.2)
                             : 3.2 * exp(-fk / 0.9) * cos(1.8 * fk);
        thr += 5.0 * smoothstep(0.82, 1.0, sp.x) * min(ag * 2.0, 1.0) * exp(-ag / 3.0);  // the end pools as the brush stops
        float d = layerDist(L_INK, p);
        vec4 ink = paintLayer(L_INK, pp, e);
        float cov = thr > 0.0 ? max(ink.a, fillAA(d - thr, max(e, 0.7))) : ink.a * fillAA(d - thr, max(e, 0.7));
        cov *= on;
        // dry-brush streaks run ahead of the front while it travels: single bristle lines along the path,
        // fewer and broken the further ahead
        float ahead = clamp(-age / 0.12, 0.0, 1.0);
        float bris = valueNoise(vec2(sp.y * 0.42 + float(k) * 13.0, 3.0)) * 0.75 + 0.25 * valueNoise(vec2(sp.y * 1.3, sp.x * 9.0 + float(k)));
        float dryS = step(-0.12, age) * (1.0 - on) * step(fk, 0.0) * step(d, -2.0) * (1.0 - smoothstep(-0.03, 0.03, mix(0.5, 0.82, ahead) - bris));
        cov = max(cov, dryS);

        // the art's blots bloom where the thrown ink lands (later the further from the stroke), splash, settle
        float ageB = f - landT(k) + 0.6 - length(p - PC[k]) / DSPEED;
        float gB = clamp(ageB / 1.1, 0.0, 1.0);
        gB = 1.0 - (1.0 - gB) * (1.0 - gB);
        float aB = max(ageB, 0.0);
        float thrB = -36.0 * (1.0 - gB) + 2.6 * exp(-0.5 * aB) * sin(1.5 * aB);
        float dB = layerDist(L_BLOT, p);
        vec4 bl = paintLayer(L_BLOT, pp, e);
        float bcov = (thrB > 0.0 ? max(bl.a, fillAA(dB - thrB, max(e, 0.7))) : bl.a * fillAA(dB - thrB, max(e, 0.7))) * step(0.0, ageB);

        // ink starts to run (only under strokes already down)
        float inner;
        vec2 src;
        float dr = drip(p, f - 6.0, inner, src);
        if (dr > 0.0) { vec2 s2; int k2; dr *= step(1.5, inkAge(src, f, s2, k2)); }

        float a = max(max(cov, bcov), max(fly, dr));
        vec3 lin = mix(paper, inkC, a);
        lin *= 1.0 - 0.13 * jolt * (1.0 - a);                                // the paper darkens for the hit frame
        // just before the cut the edge of the ink seeps red
        float pre = ramp(f, 16.6, 17.5);
        lin = mix(lin, red, 0.6 * pre * exp(-max(min(d, dB), 0.0) / (4.0 + 9.0 * pre)) * (1.0 - a));
        lin = mix(lin, red * 0.5, 0.5 * pre * a * exp(-max(-d, 0.0) / 5.0));
        return lin;
    }

    float gc = f - CUT;
    // ---- impact frame A (one output frame): pure black ground, white kanji, hard ----
    if (gc < 0.75) {
        vec2 q = camera(fragCoord, KC + vec2(6.0, -4.0), 960.0, -0.012, e);
        vec2 pp = clamp(q, vec2(1.0), REF_SIZE - 2.0);
        float d = min(layerDist(L_INK, q), layerDist(L_BLOT, q)) - 4.0;
        float a = max(max(paintLayer(L_INK, pp, e).a, paintLayer(L_BLOT, pp, e).a), fillAA(d, max(e, 0.7)));
        float inner;
        vec2 src;
        a = max(a, drip(q, CUT - 6.0, inner, src));
        vec3 lin = mix(vec3(0.0), vec3(1.15), a);
        lin = mix(lin, red, fillAA(abs(d + 1.0) - 1.6, max(e, 0.7)) * 0.9);
        return lin;
    }
    // ---- impact frame B (one output frame): white flash; the kanji stays as a faint grey-pink ghost at the size
    //      and place the fire frame after it opens on, so the flash reads as the same kanji igniting ----
    if (gc < 1.55) {
        vec2 q = camera(fragCoord, KC, 944.0, 0.0, e);
        vec2 pk = KC + (q - KC) / 1.034;
        float d = min(layerDist(L_INK, pk), layerDist(L_BLOT, pk)) - 3.0;
        float gh = fillAA(d, max(e, 0.7) * 2.0);
        vec3 lin = mix(vec3(1.35, 1.27, 1.22), srgbToLinear(vec3(0.86, 0.70, 0.70)), 0.5 * gh);
        return mix(lin, srgbToLinear(vec3(0.93, 0.80, 0.79)), 0.3 * exp(-max(d, 0.0) / 14.0) * (1.0 - gh));
    }

    // ---- fire ----
    float gs = gc - 1.55;
    float hit = exp(-gs / 1.6);
    float grow = smoothstep(0.0, 2.6, gs);                        // the halo grows in over output frames 24-27
    float E = clamp((f - 28.6) / 4.6, 0.0, 1.0);                  // exposure to white: output 36 -> 42
    float tq = floor(f / 1.6 + 0.001) * 1.6;                     // flame shapes change on twos
    vec2 c = KC + 14.0 * exp(-gs / 1.3) * vec2(sin(f * 2.3), cos(f * 3.1)) + 5.0 * vec2(fbm(vec2(f * 0.1, 5.0), 2), fbm(vec2(f * 0.08, 9.0), 2));
    float vh = 990.0 - 46.0 * ramp(f, 19.0, 35.0) - 50.0 * exp(-gs / 1.2);
    float roll = 0.010 * exp(-gs / 2.0) * sin(gs * 1.9) + 0.004 * sin(f * 0.21);
    vec2 q = camera(fragCoord, c, vh, roll, e);
    // heat: everything shimmers upward
    vec2 hq = vec2(q.x * 0.012, q.y * 0.012 + t * 2.4);
    vec2 p = q + (2.2 + 4.0 * hit) * (1.0 - E) * vec2(fbm(hq, 2), 0.5 * fbm(hq + 9.0, 2));
    // the kanji swells with the hit and snaps back past rest, then breathes
    float sc = 1.0 + 0.035 * exp(-gs / 1.0) * cos(gs * 2.4) + 0.006 * sin(f * 0.7);
    vec2 pk = KC + (p - KC) / sc;
    // one burning silhouette: kanji + blots, the hook's dry-brush tail closed into the stroke, a small boil on
    // twos, and during the exposure the edge blooms outward a little each frame
    vec2 hA = vec2(1610.0, 900.0), hB = vec2(1400.0, 580.0);
    float hh = clamp(dot(pk - hA, hB - hA) / dot(hB - hA, hB - hA), 0.0, 1.0);
    float hookTail = 1.0 - smoothstep(60.0, 110.0, length(pk - hA - (hB - hA) * hh));
    float boil = 1.4 * fbm(pk * 0.024 + vec2(0.0, tq * 0.9), 2) + 0.6 * fbm(pk * 0.07 - vec2(tq * 0.6, 0.0), 2);
    float dK = layerDist(L_INK, pk), dBl = layerDist(L_BLOT, pk);
    hookTail *= 1.0 - smoothstep(4.0, 14.0, layerDist(L_INK, pk));
    float dil = 2.0 + 6.0 * hookTail + 2.0 * hit + 16.0 * E * E;
    float d = min(dK, dBl) - dil - boil;
    float a = fillAA(d, max(e, 0.7));
    float inner;
    vec2 src;
    float dr = drip(pk, CUT - 6.0 + gc, inner, src);
    // distance that keeps growing far from the kanji (for the glow)
    // (measured off the kanji only: the splatters get a rim, not a round halo each)
    float dKo = dK - dil - boil;
    float far = mix(dKo, max(farDist(pk), dKo), smoothstep(28.0, 58.0, dKo));
    float outd = max(far, 0.0);

    // the glow: ONE smooth falloff of red light off the kanji (no stacked bands), breathing with a slow rising noise
    vec2 fq = vec2(pk.x * 0.010, pk.y * 0.008 + t * 1.6);
    float lick = clamp(0.5 + fbm(fq, 2), 0.0, 1.0);
    float flick = 0.9 + 0.1 * sin(f * 2.7);
    float reach = (26.0 + 26.0 * lick + 30.0 * hit) * flick * (0.35 + 0.65 * grow);
    vec3 lin = vec3(0.004, 0.002, 0.002);
    lin += red * 1.05 * exp(-outd / reach) * (0.7 + 0.4 * lick) * (0.45 + 0.55 * grow);

    // flame tongues: two flat cel tones (red body, hot core) in one clean shape. The height above the ink below is
    // traced continuously on the distance field, so there are no terraces
    if (d > 0.0) {
        float h = 0.0, hAbove = 999.0;
        for (int i = 0; i < 24; i++) {
            float wob = 7.0 * fbm(vec2(pk.x * 0.02, pk.y * 0.02 - tq * 0.5), 2) * clamp(h / 88.0, 0.0, 1.0);
            float dd = layerDist(L_INK, pk + vec2(wob, h)) - dil;
            if (dd < 0.5) { hAbove = h + max(dd, 0.0); break; }
            h += max(dd, 2.0);
            if (h > 110.0) break;
        }
        float rise = min(gs / 2.5, 1.0) * (1.0 - 0.5 * E);
        vec2 nq = vec2(pk.x * 0.038 + 0.9 * fbm(vec2(pk.y * 0.01, tq * 0.3), 2), (pk.y + tq * 60.0) * 0.016);
        float n = valueNoise(nq) * 0.7 + 0.3 * valueNoise(nq * 2.3 + 7.0);
        float H = rise * (10.0 + 80.0 * n * n * (0.7 + 0.6 * lick));
        float fd = hAbove - H;                                       // < 0 inside a tongue
        float fl = 1.0 - smoothstep(-1.5, 1.5, fd);
        float core = 1.0 - smoothstep(-0.5 * H - 1.5, -0.5 * H + 1.5, fd);
        lin = mix(lin, mix(red * 1.15, ember * 1.35, core), fl * 0.92);
    }
    // the shock ring
    float gsR = max(gs, 0.0);
    float rR = 60.0 + 330.0 * gsR;
    vec2 rv = q - KC;
    float rl = length(rv) + 1e-3;
    lin += red * 1.5 * exp(-abs(rl - rR) / (10.0 + 8.0 * gsR)) * exp(-gsR / 3.0) + ember * 0.6 * exp(-abs(rl - rR) / 5.0) * exp(-gsR / 2.0);
    // sparks: few, each its own: born off the strokes as the ring passes or later, own speed, drift and life;
    // a third flash for one frame and die, the rest rise with the heat and fade; drawn as short hot streaks
    for (int j = 0; j < 22; j++) {
        vec3 r1 = hash32(vec2(float(j) * 1.7 + 2.0, 41.0));
        vec3 r2 = hash32(vec2(float(j) * 2.3 + 9.0, 77.0));
        int ks = int(min(r1.x * 6.0, 5.0));
        int si = int(min(r1.y * 3.0, 2.0));
        vec2 o = mix(SP[ks * 7 + si], SP[ks * 7 + si + 1], r1.z) + (r2.xy - 0.5) * 90.0;
        float tb = CUT + 1.7 + (j < 8 ? 0.4 * r2.z : 11.0 * r2.z);
        float life = r2.x < 0.33 ? 0.7 : 2.5 + 5.0 * r1.y;
        float sa = f - tb;
        if (sa < 0.0 || sa > life) continue;
        vec2 out0 = normalize(o - KC + vec2(1e-3));
        vec2 v = out0 * (40.0 + 80.0 * r1.x) * (j < 8 ? 1.6 : 0.6) + vec2(18.0 * (r2.y - 0.5), -(25.0 + 70.0 * r1.z));
        vec2 sp0 = o + v * sa + vec2(6.0 * sin(sa * 1.3 + r1.x * 9.0), -9.0 * sa * sa);
        vec2 vel = v + vec2(0.0, -18.0 * sa);
        float vl = length(vel) + 1e-3;
        vec2 vd = vel / vl;
        float lenS = clamp(vl * 0.22, 2.0, 26.0);
        vec2 dl = pk - sp0;
        float al = clamp(dot(dl, vd), -lenS, 0.0);
        float rS = (1.1 + 1.6 * r2.z) * (1.0 - 0.5 * sa / life);
        float ds = length(dl - vd * al) - rS;
        float fade = (1.0 - sa / life) * (sa < 0.2 ? 1.4 : 1.0) * (1.0 - E);
        lin += ember * 2.4 * fade * (1.0 - smoothstep(-0.6, 0.8, ds)) + red * 0.5 * fade * exp(-max(ds, 0.0) / 3.0);
    }
    // the spray of the strokes lifts off the sheet as sparks, and dies quickly
    float sdw;
    lin += ember * 2.0 * spray(pk, f, sdw) * exp(-gc / 4.0) * (1.0 - E);

    // the kanji: white-hot core that churns slowly, a hard red rim line 2 px wide at the one silhouette
    float mott = fbm(pk * 0.011 + vec2(0.0, -t * 1.4), 3);
    vec3 coreC = mix(vec3(1.25, 1.05, 0.85), vec3(1.3, 1.25, 1.2), smoothstep(-0.3, 0.4, mott));
    vec3 hot = mix(ember * 1.5, coreC, smoothstep(1.5, 9.0, -d));
    lin = mix(lin, hot, a);
    lin = mix(lin, red * 1.4, fillAA(abs(d + 1.0) - 1.1, max(e, 0.7)) * (1.0 - 0.7 * E));
    vec3 hotDrip = mix(red * 1.3, vec3(1.15), smoothstep(0.6, 2.6, inner));
    lin = mix(lin, hotDrip, dr * (1.0 - a));

    // the exposure: the whole frame is flooded with light evenly; the ground lifts red-black -> pink -> white,
    // the strokes stay crisp until they are lost in it; output 42-44 pure white
    vec3 pink = srgbToLinear(vec3(1.0, 0.78, 0.74));
    lin = lin * (1.0 + 2.5 * E) + pink * 1.15 * smoothstep(0.0, 0.75, E) * (1.0 - a);
    lin = mix(lin, vec3(1.3), smoothstep(0.45, 1.0, E));
    lin = mix(lin, vec3(1.3), step(0.999, E));
    return lin;
}
