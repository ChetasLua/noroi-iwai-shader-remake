// c2  Eyes in the dark, rigged. Yuji (body / head / hood-rim layers, drawn pupils and lids) hears the tunnel fill
// with eyes: eyes lead, head follows, shoulders climb, hair and hood arrive late. f54 the stitched hand (wrist and
// four separately timed fingers) drapes onto his shoulder; he freezes; f60 snap push-in and shudder. See RIG.md.

#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.34

const int NEYE = 44;
const vec4 EYE[NEYE] = vec4[NEYE](vec4(1476.0,140.0,168.0,98.0),vec4(1694.0,324.0,148.0,86.0),vec4(1802.0,60.0,114.0,57.0),vec4(1732.0,582.0,64.0,52.0),vec4(1102.0,211.0,76.0,50.0),vec4(1350.0,322.0,74.0,40.0),vec4(1095.0,452.0,74.0,42.0),vec4(1240.0,498.0,78.0,48.0),vec4(1503.0,344.0,48.0,40.0),vec4(1829.0,238.0,58.0,37.0),vec4(1174.0,326.0,66.0,62.0),vec4(1860.0,658.0,60.0,33.0),vec4(1552.0,476.0,120.0,44.0),vec4(1592.0,626.0,78.0,37.0),vec4(1862.0,526.0,50.0,32.0),vec4(1265.0,234.0,60.0,34.0),vec4(1844.0,402.0,63.0,31.0),vec4(208.0,363.0,60.0,33.0),vec4(1708.0,190.0,55.0,28.0),vec4(1178.0,148.0,45.0,29.0),vec4(1625.0,43.0,46.0,31.0),vec4(294.0,421.0,47.0,30.0),vec4(1738.0,487.0,53.0,32.0),vec4(341.0,486.0,41.0,30.0),vec4(1397.0,552.0,56.0,27.0),vec4(1274.0,397.0,57.0,25.0),vec4(1448.0,408.0,36.0,30.0),vec4(1040.0,384.0,39.0,26.0),vec4(1582.0,240.0,37.0,29.0),vec4(1308.0,580.0,33.0,23.0),vec4(1840.0,154.0,39.0,23.0),vec4(222.0,496.0,35.0,25.0),vec4(1104.0,542.0,37.0,25.0),vec4(1612.0,556.0,36.0,24.0),vec4(1296.0,114.0,37.0,25.0),vec4(1064.0,316.0,31.0,23.0),vec4(159.0,453.0,29.0,24.0),vec4(266.0,316.0,29.0,23.0),vec4(1365.0,466.0,30.0,23.0),vec4(1446.0,270.0,33.0,23.0),vec4(1580.0,402.0,31.0,21.0),vec4(288.0,539.0,29.0,20.0),vec4(980.0,433.0,27.0,18.0),vec4(210.0,427.0,25.0,16.0));
const float EYE_T[NEYE] = float[NEYE](36.0,38.0,39.5,38.5,18.0,0.0,18.0,9.0,18.0,30.0,37.0,28.5,40.5,18.0,32.0,18.0,29.0,28.5,27.5,9.0,28.5,28.0,27.0,28.5,18.0,9.0,27.5,28.5,28.5,29.0,27.0,29.0,30.0,32.0,28.0,27.5,28.0,31.0,28.5,27.0,32.0,28.5,27.0,28.5);

const vec2 NECK = vec2(650.0, 730.0);
const vec2 LEANP = vec2(620.0, 1500.0);
const vec2 BEAD = vec2(592.0, 484.0);
const vec2 EL = vec2(682.0, 344.0);
const vec2 ELR = vec2(66.0, 44.0);
const vec2 PL = vec2(711.0, 344.5);
const vec2 ER = vec2(884.0, 384.0);
const vec2 ERR = vec2(37.0, 43.0);
const vec2 PR = vec2(889.0, 380.0);
const vec2 TOUCH = vec2(1060.0, 860.0);
const vec2 WRIST = vec2(1400.0, 800.0);
const vec2 K1 = vec2(1050.0, 650.0);          // knuckle of the top finger; the knuckle row runs along KA for 159 px
const vec2 KA = vec2(0.723, 0.691);
const vec2 FD = vec2(-0.60, 0.80);            // the way the fingers point

float pulse(float f, float a, float up, float dn) {
    float x = f - a;
    return x < 0.0 ? 0.0 : (x < up ? x / up * (2.0 - x / up) : exp(-(x - up) / dn));
}
float hold(float f) { return smoothstep(53.6, 54.8, f); }                    // the hand is on him: nothing moves
float shud(float f) { return smoothstep(59.6, 60.2, f) * (0.35 + 0.65 * exp(-max(f - 60.0, 0.0) / 5.0)); }
float trem(float f) { return 0.25 * smoothstep(27.0, 45.0, f) + shud(f); }

// Chest: scared shallow panting with a sharp gasp on every beat an eye opens; held high once the hand lands.
float breath(float f) {
    float h = hold(f);
    float pant = sin(6.2831853 * f / 11.0 + 0.6 * sin(f * 0.23));
    float amp = mix(0.45, 0.8, smoothstep(9.0, 40.0, f));
    float g = 1.0 * pulse(f, 9.2, 1.8, 4.0) + 1.2 * pulse(f, 18.2, 1.8, 4.5) + 1.0 * pulse(f, 27.3, 1.8, 5.0) + 1.7 * pulse(f, 36.1, 1.4, 6.0);
    return (amp * pant + g) * (1.0 - h) + 1.3 * h + 0.5 * shud(f) * sin(f * 2.2);
}
// Shoulders climb toward the ears a little more with every beat, each time with a small overshoot.
float hunch(float f) {
    return 0.25 * spring(f, 9.0, 2.0, 6.0) + 0.2 * spring(f, 18.0, 2.2, 6.0) + 0.15 * spring(f, 27.0, 2.0, 6.0)
         + 0.55 * spring(f, 36.0, 2.6, 5.0) + 0.3 * spring(f, 55.6, 3.0, 7.0);
}
// -1 = head turned away to screen left, 0 = as drawn (looking back over the shoulder at the wall).
float headFollow(float f) { return -(1.0 - snap(f, 2.8, 5.0)) - 0.9 * (ramp(f, 28.4, 32.5) - snap(f, 36.4, 3.5)); }
float camFollow(float f) { return -(1.0 - ramp(f, 4.0, 10.0)) - 0.9 * (ramp(f, 29.5, 35.0) - ramp(f, 38.0, 44.0)); }
float leanAng(float f) {
    return 0.010 * headFollow(f - 2.0) - 0.006 * spring(f, 9.0, 1.5, 5.0) - 0.006 * spring(f, 18.0, 1.5, 5.0)
         + 0.004 * sin(f * 0.19) * (1.0 - hold(f));
}
float headAng(float f) {
    return 0.05 * headFollow(f) - 0.022 * pulse(f, 9.4, 1.2, 4.0) + 0.014 * pulse(f, 18.5, 1.5, 4.0)
         - 0.034 * pulse(f, 55.4, 1.0, 3.5) - 0.006 * smoothstep(55.4, 57.0, f) + 0.006 * sin(f * 0.21 + 1.0) * (1.0 - hold(f)) + 0.009 * trem(f) * sin(f * 2.9);
}
// Where his pupils point (pixels from the drawn position, left eye; the far eye uses a foreshortened copy).
vec2 gaze(float f) {
    vec2 g = vec2(-50.0, 6.0);
    g = mix(g, vec2(4.0, 2.0), smoothstep(1.4, 2.6, f));
    g = mix(g, vec2(10.0, -14.0), smoothstep(9.6, 10.6, f));
    g = mix(g, vec2(6.0, 14.0), smoothstep(12.6, 13.6, f));
    g = mix(g, vec2(14.0, -5.0), smoothstep(18.4, 19.4, f));
    g = mix(g, vec2(-4.0, 12.0), smoothstep(20.6, 21.6, f));
    g = mix(g, vec2(12.0, 8.0), smoothstep(22.4, 23.4, f));
    g = mix(g, vec2(-58.0, 2.0), smoothstep(27.5, 28.7, f));
    g = mix(g, vec2(-46.0, 14.0), smoothstep(31.2, 32.2, f));
    g = mix(g, vec2(12.0, -7.0), smoothstep(36.2, 37.3, f));
    g = mix(g, vec2(13.0, -13.0), smoothstep(38.6, 39.4, f));
    g = mix(g, vec2(17.0, -6.0), smoothstep(40.4, 41.4, f));
    g = mix(g, vec2(8.0, -13.0), smoothstep(44.2, 45.2, f));
    g = mix(g, vec2(16.0, 0.0), smoothstep(48.0, 49.0, f));
    g = mix(g, vec2(17.0, 13.0), smoothstep(55.0, 55.8, f));          // snaps to the hand side
    g = mix(g, vec2(18.0, 24.0), smoothstep(57.0, 61.0, f));
    return g + smoothstep(59.6, 60.4, f) * (1.1 + 1.3 * shud(f)) * vec2(sin(f * 3.7), 0.6 * cos(f * 3.1));
}

// ---- body: lean, chest and shoulders (the far shoulder later than the near one), hood later still ----
vec2 bodyPose(vec2 q, float f) {
    vec2 p = turn(q, LEANP, leanAng(f), 1.0);
    float up = 1.0 - smoothstep(760.0, 1079.0, q.y);
    float hoodW = 1.0 - smoothstep(-40.0, 40.0, q.y - (900.0 - 0.22 * (q.x - 470.0)));
    float side = smoothstep(350.0, 1050.0, q.x);
    float fb = f - mix(0.6, 1.6, side);
    float lj = 5.0 * breath(fb) + 9.0 * hunch(fb) * mix(0.8, 1.15, side);
    float lh = 5.0 * breath(fb - 2.2) + 9.0 * hunch(fb - 2.5);
    p.y += up * mix(lj, lh, hoodW);
    p.x -= (q.x - 650.0) * 0.005 * breath(fb) * up;
    float press = 14.0 * pulse(f, 54.0, 1.0, 1.3) + 6.0 * smoothstep(54.0, 56.0, f);            // the shoulder gives, half recovers
    float pressH = 14.0 * pulse(f - 1.3, 54.0, 1.0, 1.6) + 6.0 * smoothstep(54.0, 56.0, f - 1.3);  // the hood fold, later
    vec2 dq = q - TOUCH;
    float dd = dot(dq, dq);
    p.y -= mix(press * exp(-dd / (280.0 * 280.0)), 0.8 * pressH * exp(-dd / (520.0 * 520.0)), hoodW);
    float tr = trem(f);
    p.x += 2.2 * tr * sin(f * 3.3 + q.y * 0.004) * (0.4 + 0.6 * up);
    p.y += 1.0 * tr * sin(f * 4.1 + 1.0) * up;
    p.y = min(p.y, 1079.4);
    return p;
}
// ---- head: carried by the chest (later), sinks between the rising shoulders, turns about the neck ----
vec2 headPose(vec2 q, float f) {
    vec2 p = turn(q, LEANP, leanAng(f - 1.0), 1.0);
    float fb = f - 1.5;
    p.y += 2.5 * breath(fb) + 3.2 * hunch(fb) - 5.0 * pulse(f, 36.3, 1.2, 5.0);
    p = turn(p, NECK, headAng(f), 1.0);
    float tr = trem(f);
    p.x += 2.0 * tr * sin(f * 3.3 + 0.8);
    p.y += 0.8 * tr * sin(f * 4.1 + 1.6);
    return p;
}
float jawOpen(float f) {
    float pant = 0.5 - 0.5 * cos(6.2831853 * f / 11.0 + 0.6 * sin(f * 0.23) - 1.5708);       // opens on the exhale (with the puff)
    float tr = 0.04 * smoothstep(27.0, 45.0, f) + 0.03 * smoothstep(48.0, 54.0, f) + 0.09 * smoothstep(59.0, 61.0, f);
    return 1.0 + 0.17 * pant * (1.0 - hold(f)) + 0.28 * pulse(f, 9.3, 1.5, 4.0) + 0.32 * pulse(f, 18.3, 1.5, 5.0) + 0.22 * pulse(f, 27.5, 1.5, 5.0)
         + 0.36 * pulse(f, 36.2, 1.2, 6.0) + tr * sin(f * 2.6 + 0.5 * sin(f * 0.7)) - 0.14 * hold(f) + 0.34 * pulse(f, 60.0, 1.2, 7.0);
}
vec2 facePose(vec2 p, float f) {
    float hf = headFollow(f - 0.6);
    vec2 d = vec2(9.0 * hf, 3.0 * pulse(f, 36.0, 1.5, 6.0) - 3.0 * pulse(f, 18.4, 1.5, 4.0));
    p = slide(p, vec2(740.0, 430.0), vec2(215.0, 240.0), d);
    float brow = 3.0 * pulse(f, 9.3, 1.5, 6.0) + 4.0 * pulse(f, 36.2, 1.5, 8.0) + 3.0 * hold(f);
    p = slide(p, vec2(700.0, 270.0), vec2(130.0, 30.0), vec2(0.0, -brow));
    p = slide(p, vec2(790.0, 288.0), vec2(80.0, 22.0), vec2(0.0, -4.5 * snap(f, 54.4, 2.5)));      // inner brows pinch up at the touch
    float tw = bump(f, 62.6, 1.8) + bump(f, 66.2, 1.6) + 0.7 * bump(f, 68.4, 1.4) + bump(f, 70.3, 1.5);
    float tw2 = bump(f, 63.4, 1.6) + 0.8 * bump(f, 67.4, 1.6) + bump(f, 69.6, 1.4);
    p = slide(p, vec2(690.0, 392.0), vec2(62.0, 16.0), vec2(0.0, -3.5 * tw));                      // lower lids twitch
    p = slide(p, vec2(884.0, 430.0), vec2(34.0, 14.0), vec2(0.0, -2.5 * tw2));
    p = jaw(p, vec2(772.0, 557.0), vec2(68.0, 20.0), jawOpen(f));
    return p;
}
// Hair is late: every spike trails the head turn (tips more than roots, each lock a little differently) and rings on.
vec2 hairPose(vec2 p, float f) {
    // the fringe over the forehead and temple: tips trail the head by 2 frames and shake after it
    float lim = mix(345.0, 272.0, smoothstep(590.0, 630.0, p.x));
    float kf = clamp((p.y - 185.0) / (lim - 185.0), 0.0, 1.0);
    float wf = kf * kf * (1.0 - smoothstep(lim - 14.0, lim + 8.0, p.y)) * smoothstep(455.0, 490.0, p.x) * (1.0 - smoothstep(800.0, 850.0, p.x));
    if (wf > 0.0) {
        p = turn(p, NECK, 0.8 * (headAng(f - 2.0) - headAng(f)), wf);
        p.x += wf * (4.5 * shud(f) * sin((f - 2.0) * 3.3 + 0.8 + p.x * 0.013) + 3.0 * jiggle(f, 36.8, 3.0, 5.0) + 3.0 * jiggle(f, 55.8, 3.5, 6.0));
    }
    vec2 v = (p - vec2(715.0, 395.0)) / vec2(235.0, 215.0);
    float w = smoothstep(0.8, 1.15, length(v)) * (1.0 - smoothstep(300.0, 400.0, p.y));
    if (w <= 0.0) return p;
    float th = atan(v.y, v.x + 1e-4);
    float lock = 1.0 + 0.35 * sin(th * 5.0 + 1.0);
    float lag = 5.0 + 2.0 * sin(th * 3.0);
    float far = headAng(f - lag) - headAng(f) + 0.02 * (headFollow(f - lag) - headFollow(f));
    float jig = 0.012 * jiggle(f, 9.5, 3.0, 6.0) + 0.012 * jiggle(f, 18.5, 3.0, 6.0) + 0.03 * jiggle(f, 36.5, 3.0, 5.0)
              - 0.02 * jiggle(f, 54.5, 3.5, 6.0) + 0.035 * jiggle(f, 60.0, 4.0, 4.0);
    float ang = (0.8 * far + jig + 0.014 * shud(f) * sin((f - 2.0) * 3.3 + 0.8 + th * 2.5)) * lock + 0.004 * sin(f * 0.5 + th * 3.0);
    return sway(p, vec2(700.0, 330.0), 330.0, ang, w);
}

// ---- the hand: four fingers on their own clocks (knuckle and middle joint), the wrist, the reach ----
float fingerAng(float s, float f) {
    vec4 A = 0.32 * (1.0 - vec4(snap(f, 54.65, 2.6), snap(f, 54.3, 2.6), snap(f, 53.95, 2.6), snap(f, 53.6, 2.6)));
    A += 0.05 * (1.0 - smoothstep(52.0, 56.0, f)) * sin(f * 0.8 + vec4(0.0, 1.3, 2.6, 3.9));
    A += 0.10 * vec4(bump(f, 65.3, 3.2), bump(f, 64.7, 3.2), bump(f, 64.1, 3.2), bump(f, 63.5, 3.2));
    A -= 0.035 * smoothstep(57.0, 62.0, f);
    float a = mix(mix(mix(A.x, A.y, smoothstep(0.04, 0.30, s)), A.z, smoothstep(0.37, 0.63, s)), A.w, smoothstep(0.70, 0.96, s));
    return a * (1.0 - smoothstep(1.2, 1.4, s));
}
vec2 fingers(vec2 q, float f) {
    vec2 p = q;
    for (int i = 0; i < 3; i++) {
        float s = dot(p - K1, KA) / 159.0;
        vec2 J = K1 + KA * clamp(s, -0.25, 1.3) * 159.0;
        float w = smoothstep(-20.0, 40.0, dot(p - J, FD));
        p = J + rot2(-fingerAng(s, f) * w) * (q - J);
    }
    vec2 q2 = p;
    for (int i = 0; i < 2; i++) {
        float s = dot(p - K1, KA) / 159.0;
        vec2 J = K1 + KA * clamp(s, -0.25, 1.3) * 159.0 + FD * 88.0;
        float w = smoothstep(-15.0, 25.0, dot(p - J, FD));
        p = J + rot2(-0.55 * fingerAng(s, f) * w) * (q2 - J);
    }
    return p;
}
vec2 handPose(vec2 q, float f) {
    float u = clamp((f - 44.5) / 9.5, 0.0, 1.0);
    vec2 p = q + smoothstep(53.0, 55.0, f) * (bodyPose(TOUCH, f) - TOUCH);
    vec2 D = vec2(1000.0 * (1.0 - u) * (1.0 - u), -70.0 * (1.0 - smoothstep(0.45, 1.0, u)));
    p -= D;
    float wa = 0.26 * (1.0 - ramp(f, 50.0, 54.0)) - 0.06 * pulse(f, 54.0, 0.8, 2.5) + 0.012 * shud(f) * sin(f * 2.1);
    p = bend(p, WRIST, vec2(-0.95, -0.30), wa, 80.0);
    return fingers(p, f);
}

// Hidden top edge of the shoulder (the hand covers it in the key art), fitted to the visible parts.
float shoulderTop(float x) {
    float u = (x - 1100.0) / 200.0;
    return ((26.71 * u + 72.94) * u - 18.30) * u + 769.4;
}
vec4 ovr(vec4 d, vec4 s) {
    float a = s.a + d.a * (1.0 - s.a);
    return vec4((s.rgb * s.a + d.rgb * d.a * (1.0 - s.a)) / max(a, 1e-4), a);
}
// One of his eyes: the art's pupil is painted out and a pupil is drawn where he looks, at the size fear leaves it;
// the lid is drawn in the skin tone beside the eye with one lash line.
vec3 drawEye(vec3 col, vec2 p, vec2 c, vec2 r, vec2 artPupil, vec2 g, float ps, float cl, vec2 sclAt, vec2 lidAt, float e) {
    vec2 u = (p - c) / (r * 1.3);
    if (dot(u, u) > 1.0) return col;
    vec3 ink = srgbToLinear(vec3(0.03, 0.035, 0.04));
    float blu = smoothstep(1.12, 1.3, col.b / max(col.r, 1e-3)) * smoothstep(0.02, 0.05, col.b);
    float hole = 1.0 - smoothstep(0.8, 1.15, length((p - artPupil) / vec2(9.5, 11.5)));
    float inEye = max(blu, hole);
    col = mix(col, paintLayer(L_HEAD, sclAt, e).rgb, hole);
    vec2 w = (p - artPupil - g) / (vec2(6.4, 8.4) * ps);
    float d = (length(w) - 1.0) * 6.4 * ps;
    vec3 pc = mix(srgbToLinear(vec3(0.43, 0.25, 0.15)), ink, smoothstep(-2.3 * ps, -1.3 * ps, d));
    pc = mix(pc, ink, 1.0 - smoothstep(0.30, 0.44, length(w)));
    col = mix(col, pc, fillAA(d, e) * inEye);
    if (cl > 0.01) {
        vec2 v = (p - c) / r;
        float ax = min(abs(v.x), 1.0);
        float arch = sqrt(1.0 - ax * ax);
        float yL = mix(-1.05 * arch, 0.95 * arch, cl);
        float py = e / r.y;
        col = mix(col, paintLayer(L_HEAD, lidAt, e).rgb, (1.0 - smoothstep(yL - py, yL + py, v.y)) * inEye);
        float lw = 1.9 / r.y * (0.45 + 0.55 * arch);
        col = mix(col, ink, (1.0 - smoothstep(lw - py, lw + py, abs(v.y - yL))) * inEye * smoothstep(0.02, 0.12, cl));
    }
    return col;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- beats ----
    float amb = 0.07 + 0.08 * smoothstep(9.0, 11.0, f) + 0.13 * smoothstep(18.0, 20.0, f)
              + 0.22 * smoothstep(27.0, 30.0, f) + 0.50 * smoothstep(36.0, 40.0, f);      // the eyes light the tunnel
    float fbt = mod(f, 9.0);
    float beat = step(f, 44.5) * exp(-fbt / 2.2);
    float hit = step(54.0, f) * exp(-(f - 54.0) / 3.0);
    float snapIn = step(59.5, f) * (1.0 - exp(-(f - 59.0) / 1.0));
    float sh = shud(f);

    // ---- camera: pulls back as the eyes open, leans toward the hand, snaps in on his eyes; hand-held throughout ----
    float u = ramp(f, 0.0, 45.0);
    vec2 c = mix(vec2(1010.0, 440.0), vec2(960.0, 540.0), u);
    float vh = mix(700.0, 1040.0, u);
    float lean = ramp(f, 45.0, 56.0);
    c = mix(c, vec2(1000.0, 575.0), lean);
    vh = mix(vh, 950.0, lean);
    vh *= 1.0 - 0.022 * beat - 0.03 * hit + 0.012 * pulse(f, 36.0, 1.5, 5.0);
    c = mix(c, vec2(800.0, 368.0), snapIn);
    vh = mix(vh, 410.0 - 26.0 * ramp(f, 60.0, 72.0), snapIn);
    c += vec2(2.5 * sin(f * 0.13) + 1.5 * sin(f * 0.31 + 1.0), 2.0 * sin(f * 0.17 + 2.0) + 1.0 * sin(f * 0.41));
    c.x += 10.0 * camFollow(f) * (1.0 - snapIn);                                   // the frame follows his look
    c += 4.0 * hit * vec2(sin(f * 2.4), cos(f * 3.3)) + 3.0 * sh * vec2(sin(f * 2.3 + 1.0), cos(f * 3.1));
    vec2 halfWin = 0.5 * vec2(vh * 16.0 / 9.0, vh) + 1.0;
    c = clamp(c, halfWin, REF_SIZE - halfWin);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // ---- the eye wall: each eye opens on its beat with a spring, rolls, then locks on him; lids on their own clocks ----
    float eyeM = 0.0;
    float zNear = clamp(0.35 * (1040.0 / max(vh, 100.0) - 1.0), 0.0, 0.32);
    float lidM = 0.0;
    float pop = 0.0;
    vec2 qb = q;
    for (int i = 0; i < NEYE; i++) {
        vec4 E = EYE[i];
        vec2 d0 = q - E.xy;
        if (abs(d0.x) <= E.z && abs(d0.y) <= E.w) lidM = max(lidM, 1.0 - smoothstep(0.80, 1.0, length(d0 / E.zw)));   // the art's eye stays dark
        float T = EYE_T[i];
        // three depths: the big eyes hang nearest and drift most against the camera, and creep toward him
        float kd = E.z > 100.0 ? 1.0 : (E.z > 56.0 ? 0.5 : 0.12);
        float zz = kd * (zNear + 0.05 * smoothstep(T, T + 30.0, f));
        vec2 Ec = E.xy + (E.xy - c) * zz - 0.3 * kd * (c - vec2(960.0, 540.0));
        vec2 d = (q - Ec) / (1.0 + zz);
        if (abs(d.x) > E.z || abs(d.y) > E.w) continue;
        float fi = float(i);
        float x = (f - T + 1.2) / 2.6;
        float o = pow(clamp(x, 0.0, 1.0), 0.6) * (1.0 + 0.16 * jiggle(f, T + 1.0, 2.6, 6.0));
        float mood = 0.5 + 0.5 * sin(f * (0.13 + 0.1 * hash11(fi * 2.3 + 11.0)) + fi * 1.9);
        o *= 1.0 - 0.22 * mood * smoothstep(T + 4.0, T + 9.0, f);
        float per = 46.0 + 37.0 * hash11(fi * 3.7 + 1.0);
        float bl = mod(f + 90.0 * hash11(fi * 9.1 + 4.0), per);
        o *= mix(1.0, smoothstep(0.0, 2.5, abs(bl - 2.5)), step(T + 10.0, f) * step(E.z, 70.0));   // small ones blink
        o *= 1.0 - 0.3 * smoothstep(54.0, 58.0, f) * hash11(fi * 4.1 + 7.0);                      // they gloat
        float edge = E.w * o * sqrt(max(1.0 - d.x * d.x / (E.z * E.z), 0.0));
        float m = smoothstep(0.0, 5.0, edge - abs(d.y)) * step(0.001, o);
        if (m > eyeM) {
            eyeM = m;
            float born = step(T, f) * exp(-max(f - T, 0.0) / 2.5);
            pop = born;
            float sc = 1.0 + 0.16 * born + 0.012 * sin(f * 0.35 + fi * 2.0);
            vec2 bob = 1.6 * vec2(sin(f * 0.17 + fi * 1.3), cos(f * 0.23 + fi * 2.1));
            qb = E.xy + (d - bob) / sc;
            vec2 tgt = mix(vec2(760.0, 420.0), vec2(1100.0, 760.0), smoothstep(52.0, 55.0, f - 2.0 * hash11(fi + 40.0)));
            vec2 look = normalize(tgt - E.xy);
            float per2 = 7.0 + 12.0 * hash11(fi * 5.3 + 2.0);
            float kk = floor((f + 30.0 * hash11(fi * 1.7 + 60.0)) / per2);
            vec2 jit = vec2(hash11(kk * 3.0 + fi * 17.0), hash11(kk * 7.0 + fi * 29.0 + 500.0)) - 0.5;
            float stare = smoothstep(T + 3.0, T + 8.0, f);
            vec2 gz = (0.14 * look * stare + 0.36 * jit * (1.0 - 0.75 * stare)) * min(E.z, E.w);
            qb = slide(qb, E.xy, E.zw * 0.8, gz);
            if (i == 0) qb = stretch(qb, E.xy, vec2(1.0 + 0.5 * (0.5 + 0.5 * sin(f * 0.4)) + 1.2 * pulse(f, 54.0, 2.0, 6.0), 1.0),
                                     ellipseMask(qb, E.xy, vec2(24.0, 50.0), 12.0));
            if (i == 1) qb = stretch(qb, E.xy, vec2(1.0, 1.0 - 0.16 * (bump(f, 45.5, 3.0) + bump(f, 49.0, 3.0) + bump(f, 64.0, 3.0) + bump(f, 67.5, 3.0))), 1.0);
        }
    }
    // his breath: the drawn puff swells out of his mouth and thins, once per pant; none while he holds it
    float ph = fract((6.2831853 * f / 11.0 + 0.6 * sin(f * 0.23) - 1.5708) / 6.2831853);
    float puffM = ellipseMask(q, vec2(962.0, 538.0), vec2(96.0, 78.0), 30.0);
    vec2 qp = mix(q, vec2(892.0, 582.0) + (q - vec2(892.0, 582.0)) / (0.55 + 0.6 * ph) - vec2(0.0, 6.0 * ph), puffM);
    puffM *= ellipseMask(qp, vec2(962.0, 538.0), vec2(84.0, 66.0), 20.0) * (1.0 - lidM);
    if (puffM > 0.0 && eyeM <= 0.0) qb = qp;
    vec3 lin = paintLayer(L_BG, clamp(qb, vec2(0.5), REF_SIZE - 0.5), e).rgb;
    float flick = 1.0 - 0.35 * step(0.72, hash11(floor(f / 2.0) + 3.0)) * (1.0 - smoothstep(380.0, 520.0, q.x));
    float puffA = sin(3.14159 * ph) * (0.55 + 0.45 * amb) * (1.0 - hold(f));
    float shade = mix(amb * flick * (1.0 - lidM), 1.0, eyeM);
    shade = mix(shade, puffA, puffM * (1.0 - eyeM));
    lin *= shade;
    lin *= 1.0 + 1.6 * pop * eyeM;

    // ---- Yuji ----
    vec2 pB = bodyPose(q, f);
    float dHome = layerDist(L_HAND, pB);
    float top = pB.y - shoulderTop(pB.x);
    float inJacket = smoothstep(-1.0, 1.0, top) * (1.0 - smoothstep(-1.0, 1.0, pB.x - (1335.0 + (pB.y - 895.0) * 0.37)));
    vec3 navy = mix(srgbToLinear(vec3(0.129, 0.176, 0.306)), srgbToLinear(vec3(0.047, 0.067, 0.100)), smoothstep(34.0, 37.0, top));
    navy = mix(srgbToLinear(vec3(0.02, 0.02, 0.035)), navy, smoothstep(2.0, 3.5, top));
    float zone = 1.0 - smoothstep(5.0, 8.0, dHome);                      // the hand's place in the key art, a little wide
    lin *= 1.0 - (1.0 - smoothstep(10.0, 22.0, dHome));                  // no ghost of the hand left in the tunnel
    float fog = fbm(vec2(q.x * 0.004 - f * 0.012, q.y * 0.006 + f * 0.005), 3) * 0.5 + 0.5;
    lin += vec3(0.010, 0.017, 0.019) * amb * fog * fog * (1.0 - eyeM * smoothstep(10.0, 22.0, dHome));
    vec4 body = paintLayer(L_BODY, pB, e);
    body = mix(body, vec4(navy, 1.0) * vec4(vec3(1.0), inJacket), zone);

    vec2 pH = hairPose(facePose(headPose(q, f), f), f);
    vec4 head = paintLayer(L_HEAD, pH, e);
    // the sweat bead: skin over the drawn one, then the drawn one again further down the cheek
    float su = clamp(f / 71.0, 0.0, 1.0);
    float slideB = mix(-12.0, 58.0, 0.45 * su + 0.55 * su * su * su) + 5.0 * hit + 10.0 * pulse(f, 60.0, 2.0, 30.0);
    if (abs(pH.x - BEAD.x) < 30.0 && abs(pH.y - BEAD.y - 30.0) < 110.0) {
        vec3 skin = paintLayer(L_HEAD, pH + vec2(44.0, 0.0), e).rgb;
        head.rgb = mix(head.rgb, skin, ellipseMask(pH, BEAD, vec2(17.0, 36.0), 4.0));
        vec2 pb = pH - vec2(0.0, slideB);
        pb.y = BEAD.y + (pb.y - BEAD.y) / (1.0 + 0.10 * su);                 // it stretches as it runs
        head.rgb = mix(head.rgb, paintLayer(L_HEAD, pb, e).rgb, ellipseMask(pb, BEAD, vec2(15.0, 33.0), 3.0));
    }
    // eyes: pupils dart ahead of the head, shrink with every fright; one blink before the wall fills, a flinch on 36
    // the mouth: when the jaw drops the two rows of teeth part and the dark of the mouth shows between them
    float jo = jawOpen(f);
    vec2 mg = vec2((pH.x - 780.0) / 62.0, pH.y - (553.5 + 0.0018 * (pH.x - 778.0) * (pH.x - 778.0)));
    if (jo > 1.0 && abs(mg.x) < 1.0 && abs(mg.y) < 14.0) {
        float teeth = smoothstep(1.05, 1.2, head.b / max(head.r, 1e-3)) * smoothstep(0.10, 0.22, head.b);
        float dg = abs(mg.y) - 15.0 * (jo - 1.0) * sqrt(1.0 - mg.x * mg.x);
        head.rgb = mix(head.rgb, srgbToLinear(vec3(0.06, 0.05, 0.08)), fillAA(dg, e) * teeth);
    }
    vec2 g = gaze(f);
    float ps = 1.08 - 0.15 * smoothstep(9.0, 10.5, f) - 0.12 * smoothstep(27.0, 28.5, f) - 0.11 * smoothstep(36.0, 37.0, f)
             - 0.12 * smoothstep(54.0, 55.5, f);
    float cl = 0.22 * pulse(f, 36.0, 1.0, 2.0) + 0.14 * pulse(f, 54.3, 0.8, 2.0);          // winces: the upper lids jump down and back
    head.rgb = drawEye(head.rgb, pH, EL, ELR, PL, g, ps, cl, vec2(660.0, 365.0), vec2(640.0, 500.0), e);
    head.rgb = drawEye(head.rgb, pH, ER, ERR, PR, g * vec2(0.45, 0.9), ps, cl, vec2(870.0, 405.0), vec2(880.0, 432.0), e);
    // light from the wall catches the edges that face it, harder on every opening
    float rimAmt = 0.10 * smoothstep(9.0, 40.0, f) + 0.55 * beat * smoothstep(8.0, 9.0, f) + 0.5 * pulse(f, 36.0, 1.0, 5.0);
    vec3 rimCol = vec3(0.55, 0.36, 0.80);
    float dH = layerDist(L_HEAD, pH);
    float rl = clamp((layerDist(L_HEAD, pH + vec2(9.0, -4.0)) - dH) / 6.0, 0.0, 1.0) * smoothstep(-13.0, -1.0, dH);
    head.rgb += rimCol * rimAmt * rl;
    float dB = layerDist(L_BODY, pB);
    float rb = clamp((layerDist(L_BODY, pB + vec2(9.0, -4.0)) - dB) / 6.0, 0.0, 1.0) * smoothstep(-13.0, -1.0, dB)
             * smoothstep(820.0, 900.0, pB.x) * smoothstep(8.0, 30.0, dHome);
    body.rgb += rimCol * rimAmt * rb;

    vec4 fig = ovr(ovr(body, head), paintLayer(L_RIM, pB, e));
    // the hand's shadow runs ahead of it across the jacket and closes up as it lands
    float seen = step(44.5, f);
    float hu = clamp((f - 44.5) / 9.5, 0.0, 1.0);
    float high = 1.0 - smoothstep(0.5, 1.0, hu);
    float dS = layerDist(L_HAND, handPose(q - vec2(-9.0, 13.0) * (1.0 + 3.0 * high), f));
    fig.rgb *= 1.0 - 0.5 * seen * smoothstep(0.2, 0.7, hu) * (1.0 - smoothstep(-3.0, 9.0 + 14.0 * high, dS));
    float figLight = mix(0.50, 1.0, smoothstep(0.07, 1.0, amb));
    vec3 figLin = fig.rgb * figLight * mix(vec3(0.86, 0.94, 1.08), vec3(1.0), smoothstep(0.07, 1.0, amb));
    lin = over(lin, vec4(figLin, fig.a));

    // ---- the hand ----
    vec2 hp = handPose(q, f);
    vec4 hand = paintLayer(L_HAND, hp, e);
    // it comes out of the dark fingertips first, wrist last; the forearm dies into black before the sleeve ends
    float ha = dot(hp - WRIST, vec2(0.953, 0.301));
    float front = mix(-560.0, 300.0, clamp((hu - 0.15) / 0.8, 0.0, 1.0));
    float hb = mix(0.14, 1.0, 1.0 - smoothstep(front - 260.0, front, ha)) * (1.0 - smoothstep(30.0, 160.0, ha));
    lin = over(lin, vec4(hand.rgb * hb, hand.a * seen * (1.0 - smoothstep(130.0, 185.0, ha))));

    // contact and snap land on a brief lift
    lin += vec3(0.006, 0.006, 0.009) * hit * step(f, 55.5) + vec3(0.016, 0.014, 0.018) * step(59.5, f) * exp(-(f - 60.0) / 1.3);
    return lin;
}
