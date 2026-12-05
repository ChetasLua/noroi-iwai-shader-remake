// d1 p2 (45 f)  THE DIVINE DOG. Rig: body / jaw / head / left paw / right paw (see ../RIG.md).
// f0-18 gallops out of the ink toward the lens (paws alternate, ears pinned, jaw opening); f17.5 left paw lands,
// f18 the jaws fill the frame (roar), f19.5 right paw lands; f23-26 rears back; f27 BITE (jaw shuts, head slams,
// claws curl); f27-31 clenched worry-shake; f31.5-35 lips part in a snarl; f36 second roar; f36-45 roar rings out.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.22

const vec2 C = vec2(985.0, 540.0);          // the mouth: the point the lunge scales about
const vec2 EYE_L = vec2(848.0, 172.0);
const vec2 EYE_R = vec2(1192.0, 196.0);
const vec2 HEADPIV = vec2(985.0, 430.0);
const vec2 WL = vec2(430.0, 430.0);         // left wrist (viewer's left)
const vec2 WR = vec2(1470.0, 560.0);
const float JAW_TRAVEL = 520.0;

float strideAng(float g) { return 6.2832 * (g - 2.0) / 7.5; }

// the bite: anticipation (rears back, gapes wider), thrust at the lens, jaws shut in front of it, recoil
float antic(float g) { return ramp(g, 22.4, 24.6) * (1.0 - ramp(g, 25.0, 26.0)); }
float zoomK(float g) { return pow(clamp((g - 24.9) / 2.3, 0.0, 1.0), 1.2) * (1.0 - ramp(g, 29.8, 33.2)); }

float lungeScale(float f) {
    if (f < 18.0) {
        float u = max(f, 0.0) / 18.0;
        float st = 0.05 * sin(strideAng(f)) * smoothstep(2.0, 6.0, f) * (1.0 - smoothstep(14.0, 18.0, f));
        return 0.2 * pow(5.4, pow(u, 1.5)) * (1.0 + st);
    }
    float a = f - 18.0;
    return 1.08 + 0.12 * exp(-a / 3.0) * sin(a * 0.9) + 0.04 * ramp(f, 18.0, 45.0) - 0.10 * antic(f)
         + 0.07 * ramp(f, 35.2, 36.4) * exp(-max(f - 36.4, 0.0) / 5.0);
}

float snapIn(float g) { return clamp((g - 25.6) / 1.6, 0.0, 1.0); }
float release(float g) { return ramp(g, 29.6, 31.4); }
float clench(float g) { return snapIn(g) * (1.0 - release(g)); }
float roarEnv(float g) {
    float r1 = smoothstep(17.0, 18.5, g) * (1.0 - ramp(g, 21.5, 23.5));
    float r2 = ramp(g, 35.3, 36.5) * (1.0 - 0.5 * ramp(g, 39.0, 45.0));
    return max(r1, r2);
}
// 0 = as drawn (wide open), 1 = shut, below 0 = gaping wider. The jaws only shut inside the close-up of the bite.
float closure(float g) {
    float c = -0.05 * ramp(g, 9.0, 17.0) * (0.6 + 0.4 * sin(g * 0.84)) + 0.02 * sin(g * 3.1) * roarEnv(g)
            - 0.08 * antic(g) - 0.09 * bump(g, 30.8, 4.0) - 0.04 * ramp(g, 35.3, 36.5) * (1.0 - 0.6 * ramp(g, 38.0, 45.0));
    return mix(c, 1.0 - 0.010 * (1.0 + sin(g * 4.0)), clench(g));
}

vec2 headShift(float g) {
    float run = 1.0 - ramp(g, 15.0, 18.5);
    float y = 16.0 * sin(strideAng(g) + 1.0) * run + 26.0 * jiggle(g, 18.0, 2.0, 5.0) - 34.0 * antic(g)
            + 22.0 * ramp(g, 26.0, 27.2) * exp(-max(g - 27.2, 0.0) / 3.2) - 18.0 * bump(g, 31.0, 4.0) - 12.0 * ramp(g, 35.2, 36.4) * exp(-max(g - 36.4, 0.0) / 4.0)
            + 3.0 * sin(g * 0.37);
    float x = 10.0 * sin(strideAng(g) * 0.5) * run + 14.0 * sin((g - 27.0) * 2.0) * step(27.0, g) * exp(-max(g - 27.0, 0.0) / 3.5)
            + 4.0 * sin(g * 0.29 + 1.0);
    return vec2(x, y);
}
float headRoll(float g) {
    return 0.03 * sin(strideAng(g) * 0.5) * (1.0 - ramp(g, 15.0, 18.5))
         + 0.03 * sin(g * 2.6) * step(18.0, g) * exp(-max(g - 18.0, 0.0) / 4.0)
         + 0.06 * sin((g - 27.0) * 2.2) * step(27.0, g) * exp(-max(g - 27.0, 0.0) / 4.0)
         + 0.025 * sin(g * 2.9) * step(36.0, g) * exp(-max(g - 36.0, 0.0) / 5.0) + 0.012 * sin(g * 0.33);
}

vec2 headPose(vec2 p, float g) {
    vec2 ph = turn(p - headShift(g), HEADPIV, headRoll(g), 1.0);
    float run = 1.0 - ramp(g, 15.0, 18.5);
    float re = roarEnv(g - 1.5), cl = clench(g);
    // ears: pinned back in the run, spring up on landing, flatten in the roar, each on its own spring
    float aL = -0.24 * antic(g) - 0.32 * run + 0.14 * jiggle(g, 18.5, 2.6, 5.0) - 0.10 * re + 0.14 * jiggle(g, 27.3, 3.0, 5.0) - 0.12 * bump(g, 31.5, 3.0);
    float aR = 0.24 * antic(g - 0.7) + 0.32 * run - 0.12 * jiggle(g, 19.0, 2.2, 4.5) + 0.10 * re - 0.12 * jiggle(g, 27.6, 2.5, 4.0) + 0.12 * bump(g, 40.0, 3.0);
    ph = mix(ph, bend(ph, vec2(700.0, 150.0), vec2(-0.4, -1.0), aL, 50.0), boxMask(ph, vec2(590.0, -60.0), vec2(790.0, 170.0), 20.0));
    ph = mix(ph, bend(ph, vec2(1300.0, 205.0), vec2(0.4, -0.92), aR, 60.0), boxMask(ph, vec2(1215.0, -60.0), vec2(1440.0, 230.0), 20.0));
    // cheek ruff shivers late
    float w2 = smoothstep(330.0, 520.0, length(ph - vec2(1010.0, 330.0)));
    ph += w2 * 4.0 * (0.5 + roarEnv(g - 3.0) + cl) * vec2(sin(g * 1.2 + ph.y * 0.02), cos(g * 1.5 + ph.x * 0.02));
    // muzzle wrinkles up in the snarl; brows press down on the eyes; the irises hunt
    float snarl = cl + 0.5 * re + 0.6 * release(g) * (1.0 - snap(g, 35.3, 2.5));
    ph = slide(ph, vec2(1030.0, 215.0), vec2(190.0, 120.0), vec2(0.0, -9.0 * snarl));
    float sq = 1.0 - 0.38 * cl - 0.15 * re - 0.34 * antic(g) - 0.25 * bump(g, 30.5, 4.0);
    ph = blink(ph, EYE_L, vec2(46.0, 20.0), sq);
    ph = blink(ph, EYE_R, vec2(46.0, 20.0), sq);
    vec2 look = vec2(0.0, 3.5 * bump(g, 21.5, 5.0)) + 0.9 * vec2(sin(g * 1.9), cos(g * 2.3));
    ph = slide(ph, EYE_L, vec2(30.0, 20.0), look);
    ph = slide(ph, EYE_R, vec2(30.0, 20.0), look);
    return ph;
}

vec2 bodyPose(vec2 p, float g) {
    vec2 pb = p - 0.45 * headShift(g - 2.5);
    float heave = sin(g * 0.42) + 0.5 * roarEnv(g - 2.0) * sin(g * 2.5);
    pb = stretch(pb, vec2(985.0, 620.0), vec2(1.0 + 0.02 * heave, 1.0 + 0.028 * heave), 1.0);
    vec2 r = pb - C;
    float an = atan(r.y, r.x + 1e-4);
    float w = smoothstep(300.0, 560.0, length(r));
    pb += w * (3.0 + 5.0 * roarEnv(g - 3.0) + 6.0 * clench(g - 2.0)) * vec2(sin(g * 1.1 + an * 6.0), cos(g * 1.4 + an * 5.0));
    return pb;
}

vec2 lpawPose(vec2 p, float g, out float sc) {
    float run = 1.0 - ramp(g, 14.5, 17.5);
    float reach = sin(strideAng(g)) * run;
    vec2 off = vec2(-95.0, -100.0) * max(reach, 0.0) + vec2(90.0, 40.0) * max(-reach, 0.0);
    off.y += -80.0 * bump(g, 13.5, 4.0) + 16.0 * jiggle(g, 17.5, 2.4, 6.0) - 48.0 * antic(g) + 22.0 * jiggle(g, 32.2, 2.4, 6.0);
    off += vec2(46.0, 24.0) * ramp(g, 26.4, 27.4) * exp(-max(g - 27.4, 0.0) / 6.0);
    off += vec2(1.2 * sin(g * 3.7), 1.0 * cos(g * 4.3)) * step(17.5, g);
    sc = 1.0 + 0.42 * max(reach, 0.0) + 0.16 * min(reach, 0.0) + 0.06 * antic(g) + 0.12 * jiggle(g, 17.5, 2.0, 6.0) + 0.05 * bump(g, 23.0, 4.0);
    float ang = -0.20 * reach + 0.05 * jiggle(g, 17.5, 2.2, 5.0) + 0.02 * sin(g * 0.8 + 1.0) + 0.06 * clench(g);
    vec2 pl = WL + rot2(-ang) * (p - off - WL) / sc;
    float curl = 0.08 * sin(g * 0.33) + 0.20 * clench(g - 1.0) - 0.14 * roarEnv(g - 1.0) + 0.18 * bump(g, 16.0, 3.0) + 0.22 * antic(g);
    return bend(pl, vec2(300.0, 640.0), vec2(-0.15, 1.0), curl, 110.0);
}

vec2 rpawPose(vec2 p, float g, out float sc) {
    float run = 1.0 - ramp(g, 16.5, 19.5);
    float reach = sin(strideAng(g) - 1.9) * run;
    vec2 off = vec2(95.0, -90.0) * max(reach, 0.0) + vec2(-90.0, 30.0) * max(-reach, 0.0);
    off.y += -70.0 * bump(g, 15.5, 4.0) + 18.0 * jiggle(g, 19.5, 2.1, 5.5) - 32.0 * antic(g - 0.8) + 18.0 * jiggle(g, 33.0, 2.2, 6.0) + 12.0 * jiggle(g, 35.5, 2.3, 6.0);
    off += vec2(-20.0, 18.0) * ramp(g, 26.6, 27.6) * exp(-max(g - 27.6, 0.0) / 5.0);
    off += vec2(1.0 * sin(g * 4.1 + 2.0), 1.2 * cos(g * 3.3)) * step(19.5, g);
    sc = 1.0 + 0.40 * max(reach, 0.0) + 0.15 * min(reach, 0.0) + 0.10 * jiggle(g, 19.5, 2.2, 6.0) + 0.04 * bump(g, 31.0, 4.5);
    float ang = 0.20 * reach - 0.05 * jiggle(g, 19.5, 2.0, 5.0) + 0.02 * sin(g * 0.7) - 0.05 * clench(g) - 0.06 * antic(g);
    vec2 pr = WR + rot2(-ang) * (p - off - WR) / sc;
    float curl = 0.07 * sin(g * 0.41 + 2.0) - 0.18 * clench(g - 2.0) + 0.12 * roarEnv(g - 1.5) - 0.16 * bump(g, 18.0, 3.0) - 0.2 * antic(g - 0.8);
    return bend(pr, vec2(1640.0, 790.0), vec2(0.1, 1.0), curl, 110.0);
}

// lower jaw; below the picture's edge the chin is drawn on (white fur, shadow under the lip, ink line)
vec4 jawPaint(vec2 pj, float es) {
    vec4 j = paintLayer(L_JAW, pj, es);
    if (pj.y > 1060.0) {
        float dch = sdEllipse(pj - vec2(950.0, 1068.0), vec2(88.0, 36.0));
        dch += 6.0 * (abs(fract(pj.x / 23.0) - 0.5) * 2.0 - 0.5);
        vec4 ch = celShape(dch, vec3(0.53, 0.55, 0.64), vec3(0.02, 0.02, 0.03), 3.0, es);
        float k = smoothstep(1073.0, 1078.0, pj.y);
        j = vec4(mix(j.rgb, ch.rgb, k), mix(j.a, ch.a, k));
    }
    return j;
}

// droplets thrown from a point (ink on a paw strike, spit on a roar)
float spray(vec2 p, vec2 o, float age, float seed, vec2 dir, float speed) {
    if (age < 0.0 || age > 12.0) return 0.0;
    float cov = 0.0;
    for (int i = 0; i < 9; i++) {
        vec3 h = hash32(vec2(float(i) * 5.3 + seed, seed * 1.7));
        vec2 v = normalize(dir + 1.6 * (h.xy - 0.5)) * speed * (0.5 + h.z);
        vec2 pos = o + v * age + vec2(0.0, 2.2 * age * age);
        float r = (4.0 + 8.0 * h.x) * (1.0 - age / 12.0) * smoothstep(0.0, 1.5, age);
        vec2 dd = p - pos;
        vec2 vn = normalize(v + vec2(0.0, 4.4 * age) + 1e-3);
        float along = dot(dd, vn), across = dot(dd, vec2(-vn.y, vn.x));
        cov = max(cov, 1.0 - smoothstep(r - 1.5, r, length(vec2(along * 0.55, across))));
    }
    return cov;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    float s0 = lungeScale(f);
    float zk = zoomK(f);
    float s = s0 * (1.0 + 2.7 * zk + 0.5 * zk * step(27.0, f) * exp(-max(f - 27.2, 0.0) / 1.0));
    float hit = step(18.0, f) * exp(-(f - 18.0) / 3.0);
    float hit2 = step(19.5, f) * exp(-(f - 19.5) / 2.5);
    float biteK = step(27.0, f) * exp(-(f - 27.0) / 2.5);
    float roar2 = step(36.0, f) * exp(-(f - 36.0) / 3.5);
    float hold = step(18.0, f);
    float rush = smoothstep(4.0, 17.0, f) * (1.0 - hold);
    float c = closure(f);

    // camera: full frame, shaken; the lunge itself is the zoom
    float amp = 13.0 * hit + 7.0 * hit2 + 13.0 * biteK + 7.0 * roar2 + 2.0 * hold * roarEnv(f) + 5.0 * rush;
    vec2 jit = amp * vec2(sin(f * 2.4 + 1.0), cos(f * 3.3));
    float e;
    vec2 q = camera(fragCoord, vec2(960.0, 540.0), 1080.0, hold * 0.007 * sin(f * 1.9), e);
    float arc = 22.0 * abs(sin(strideAng(f) * 0.5)) * (1.0 - ramp(f, 14.0, 18.0)) * smoothstep(2.0, 5.0, f);
    vec2 O = vec2(960.0, mix(480.0, 548.0, ramp(f, 0.0, 18.0)) - arc * s) + jit;
    vec2 Cz = C - vec2(0.0, 112.0 * zk);                       // the close-up sits on the teeth
    vec2 p = Cz + (q - O) / s;
    // smear: on the fastest frames the outer dog (ears, mane, paws) is dragged out along the rush
    float sm = 0.30 * bump(f, 11.5, 6.0) + 0.26 * bump(f, 24.9, 2.4);
    vec2 rp = p - Cz;
    p = Cz + rp * (1.0 - sm * smoothstep(180.0, 760.0, length(rp)));
    // head and jaws lead; shoulders, mane and paws arrive a frame and a half later
    float kB = clamp(lungeScale(f - 1.6) / max(s0, 1e-3), 0.72, 1.05);
    vec2 pB = C + (p - C) / kB;
    float es = e / s;

    vec3 navy = srgbToLinear(vec3(0.035, 0.122, 0.310));
    vec3 ink = srgbToLinear(vec3(0.004, 0.006, 0.02));
    vec3 lin = navy * (0.75 + 0.5 * (1.0 - smoothstep(0.0, 900.0, length(q - O))));

    // ---- speed lines, radial about the wolf ----
    vec2 r = q - O;
    float rl = length(r);
    float an = atan(r.y, r.x + 1e-4);
    float N = 110.0;
    float ai = floor((an / 6.2832 + 0.5) * N);
    float af = fract((an / 6.2832 + 0.5) * N) - 0.5;
    vec3 h = hash32(vec2(ai, floor(f * 0.5) * 7.0 + 3.0));
    float energy = 0.35 + 0.65 * max(rush, hold) + 0.6 * hit + 0.6 * biteK + 0.4 * roar2;
    float r0 = mix(260.0, 760.0, h.x) * (1.0 - 0.45 * max(max(hit, biteK), roar2)) * mix(0.55, 1.0, hold);
    float wLine = (0.10 + 0.34 * h.y) * smoothstep(r0, r0 + 420.0, rl);
    float line = step(1.0 - 0.5 * energy, h.z) * (1.0 - smoothstep(wLine * 0.7, wLine, abs(af))) * step(r0, rl);
    lin = mix(lin, vec3(0.93, 0.95, 1.0), line * 0.92);

    // ---- the portal: a black torn blob the wolf comes out of; the art's ink blots boil behind him ----
    float grow = smoothstep(0.96, 1.0, s);
    vec2 ek = (p - vec2(960.0, 540.0)) / (vec2(945.0, 530.0) * mix(1.0, 1.55, grow));
    float kk = length(ek);
    float tear = 0.16 * fbm(vec2(an * 5.0, t * 6.0 + 2.0), 3) + 0.08 * sin(an * 9.0 + t * 14.0)
               - 0.20 * pow(abs(sin(an * 3.5 + 0.9 + 0.3 * sin(t * 6.0))), 14.0) - 0.12 * pow(abs(sin(an * 6.5 - t * 2.0)), 20.0);
    float wk = 1.5 * es / 700.0 + 0.001;
    float tk = kk + (1.0 - grow) * (0.14 + tear);
    float blob = 1.0 - smoothstep(0.93 - wk, 0.93 + wk, tk);
    float inner = 1.0 - smoothstep(0.87 - wk, 0.87 + wk, kk + (1.0 - grow) * (0.14 + 0.5 * tear));
    lin = mix(lin, ink, blob * (1.0 - grow));
    vec2 rw = p - C;
    float rwl = length(rw);
    vec2 pwh = C + rot2(0.075 * sin(t * 9.0 - rwl * 0.006) * smoothstep(300.0, 900.0, rwl) * hold) * rw * (1.0 + 0.05 * sin(t * 13.0 + an * 3.0) * hold);
    vec2 pw = pwh + (10.0 + 9.0 * roarEnv(f)) * vec2(fbm(p * 0.006 + t * 1.5, 2), fbm(p.yx * 0.006 - t * 1.3, 2));
    vec4 bgA = paintLayer(L_BG, pw, es);
    float inkA = 1.0 - smoothstep(0.003, 0.009, luminance(bgA.rgb));
    lin = mix(lin, ink, inkA * mix(inner, 1.0, grow) * boxMask(pw, vec2(8.0), REF_SIZE - 8.0, 16.0));
    float shade = mix(inner, 1.0, grow);
    float vis = max(blob, grow);
    float silh = 1.0 - ramp(f, 1.0, 5.5);            // first frames: a black shape with two lit eyes

    // ---- ink thrown by the paw strikes (behind the wolf) ----
    float sprayInk = max(spray(p, vec2(250.0, 900.0), f - 17.5, 3.0, vec2(-0.5, -1.0), 30.0),
                         spray(p, vec2(1690.0, 960.0), f - 19.5, 8.0, vec2(0.5, -1.0), 28.0));
    sprayInk = max(sprayInk, max(spray(p, vec2(470.0, 300.0), f - 29.5, 41.0, vec2(-1.0, -0.6), 30.0), spray(p, vec2(1500.0, 330.0), f - 30.0, 47.0, vec2(1.0, -0.6), 30.0)));
    sprayInk = max(sprayInk, max(spray(p, vec2(380.0, 240.0), f - 36.0, 51.0, vec2(-1.0, -0.4), 26.0), spray(p, vec2(1560.0, 280.0), f - 36.4, 57.0, vec2(1.0, -0.4), 26.0)));
    lin = mix(lin, ink, sprayInk);

    // ---- body ----
    vec4 body = paintLayer(L_BODY, bodyPose(pB, f), es);
    lin = over(lin, vec4(mix(ink, body.rgb, shade * (1.0 - silh)), body.a * vis));

    // ---- neck in shadow under the jaw (only seen while the jaw is up) ----
    vec2 hs = headShift(f);
    vec2 pn = p - 0.7 * hs;
    vec2 nr = pn - vec2(995.0, 700.0);
    float saw = abs(fract(atan(nr.x, nr.y + 1e-4) * 5.5 + 0.2 * sin(f * 0.7)) - 0.5) * 2.0;
    float nd = sdEllipse(nr, vec2(262.0, 330.0)) + 30.0 * saw - 10.0;
    float ndIn = sdEllipse(nr - vec2(-20.0, 30.0), vec2(170.0, 250.0)) + 26.0 * saw;
    vec3 nc = mix(srgbToLinear(vec3(0.541, 0.557, 0.647)), srgbToLinear(vec3(0.906, 0.902, 0.914)), 1.0 - smoothstep(-es, es, ndIn));
    nc = mix(nc, srgbToLinear(vec3(0.33, 0.34, 0.44)), 1.0 - smoothstep(600.0, 700.0, pn.y));
    nc = mix(nc, ink, (1.0 - smoothstep(1.2, 2.6, abs(nd))) * 0.9);
    float neckA = (1.0 - smoothstep(-es, es, nd)) * smoothstep(0.10, 0.30, c) * vis;
    lin = over(lin, vec4(mix(ink, nc, shade * (1.0 - silh)), neckA));

    // ---- head space; the back of the mouth; the jaw riding the head ----
    vec2 ph = headPose(p, f);
    float holeA = paintLayer(L_JAW, ph, es).a * (1.0 - smoothstep(690.0, 710.0, ph.y));
    lin = over(lin, vec4(srgbToLinear(vec3(0.11, 0.035, 0.045)) * shade * (1.0 - silh), holeA * vis));
    float re = roarEnv(f);
    vec2 pj = ph;
    float cp = max(c, 0.0), cn = min(c, 0.0);
    pj.x += 7.0 * sin(f * 2.3) * re * smoothstep(500.0, 1000.0, pj.y) + 6.0 * sin((f - 27.0) * 2.0 + 0.8) * clench(f) - 14.0 * clamp(cp * 1.5, 0.0, 1.0);
    // shutting: the whole lower jaw rises behind the upper teeth; gaping: it stretches down from the hinge, which stays put
    pj.y += JAW_TRAVEL * cp + JAW_TRAVEL * cn * smoothstep(640.0, 880.0, pj.y);
    float wT = ellipseMask(pj, vec2(985.0, 800.0), vec2(110.0, 170.0), 50.0);
    pj.x += 9.0 * sin(f * 2.7 + pj.y * 0.02) * wT * re;
    pj.y += 7.0 * sin(f * 3.3) * wT * re;
    vec4 jw = jawPaint(pj, es);
    float redK = smoothstep(0.03, 0.10, jw.r - jw.g) * clamp(cp * 3.0, 0.0, 1.0) * (1.0 - smoothstep(985.0, 1010.0, pj.y) * smoothstep(0.85, 1.0, cp));
    jw.rgb = mix(jw.rgb, srgbToLinear(vec3(0.173, 0.067, 0.075)), redK);   // tongue falls into shadow behind the shut teeth
    lin = over(lin, vec4(mix(ink, jw.rgb, shade * (1.0 - silh)), jw.a * vis));

    // ---- head ----
    vec4 head = paintLayer(L_HEAD, ph, es);
    vec3 hc = head.rgb;
    vec2 e1 = (ph - EYE_L) / vec2(46.0, 30.0);
    vec2 e2 = (ph - EYE_R) / vec2(46.0, 30.0);
    float eye = exp(-dot(e1, e1)) + exp(-dot(e2, e2));
    vec3 glow = srgbToLinear(vec3(1.0, 0.72, 0.12)) * eye;
    hc += glow * (0.10 + 0.08 * sin(t * 18.0) + 0.5 * biteK + 0.35 * hit + 0.3 * roar2);
    hc = mix(ink, hc, shade * (1.0 - silh));
    hc += glow * silh * 1.6 * head.a;
    lin = over(lin, vec4(hc, head.a * vis));
    // ---- paws: left lands first, right two frames later, each with its own shadow ----
    float scL, scR;
    vec2 pl = lpawPose(pB, f, scL);
    vec4 pawL = paintLayer(L_LPAW, pl, es / scL);
    lin = over(lin, vec4(mix(ink, pawL.rgb, shade * (1.0 - silh)), pawL.a * vis));
    vec2 pr = rpawPose(pB, f, scR);
    vec4 pawR = paintLayer(L_RPAW, pr, es / scR);
    lin = over(lin, vec4(mix(ink, pawR.rgb, shade * (1.0 - silh)), pawR.a * vis));

    // ---- spit on the roars ----
    float spit = max(spray(p, vec2(960.0, 940.0), (f - 18.0) * 1.3, 21.0, vec2(-0.5, 0.25), 46.0),
                     spray(p, vec2(1010.0, 940.0), (f - 36.0) * 1.3, 33.0, vec2(0.5, 0.2), 48.0));
    lin = mix(lin, vec3(0.80, 0.86, 1.0), spit * 0.9);

    // ---- flashes: the cut, the hit, the bite, the second roar ----
    lin += vec3(0.45, 0.55, 1.0) * 0.3 * exp(-f / 1.2);
    // one clean impact frame on the contact (two-tone, inverted), then full contrast back
    float impact = step(26.9, f) * step(f, 27.6);
    lin = mix(lin, vec3(1.0 - step(0.08, luminance(lin))), impact);
    return lin;
}
