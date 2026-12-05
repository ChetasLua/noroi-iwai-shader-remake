// e3 p2: the broken goggles sink through dark water and slowly turn. Bubbles rise, the light rays sway,
// the tears in the reflected eyes brim. Slow drift toward the reflection.

#define SHOT_GRAIN 0.016
#define SHOT_VIGNETTE 0.30

const vec2 G = vec2(960.0, 560.0);            // goggles pivot (nose bridge)
const vec2 TEAR_L = vec2(1097.0, 686.0);
const vec2 TEAR_R = vec2(1400.0, 746.0);
const vec2 SUN = vec2(1050.0, -900.0);        // where the drawn rays come from

// a soft-rimmed bubble: ring + highlight, returns (alpha of rim, highlight)
vec2 bubble(vec2 d, float r) {
    float l = length(d);
    float rim = smoothstep(r - 2.2, r - 0.6, l) * (1.0 - smoothstep(r, r + 1.2, l));
    float body = (1.0 - smoothstep(r - 1.0, r, l)) * 0.10;
    vec2 h = d - vec2(-0.35, -0.38) * r;
    float hi = 1.0 - smoothstep(0.16 * r, 0.24 * r + 0.8, length(h));
    return vec2(rim * 0.8 + body, hi);
}


// ---------------- rig (see ../RIG.md) ----------------
const vec2 LENS_R = vec2(1265.0, 665.0);      // the lens that holds the reflection
const vec2 EYE_A = vec2(1092.0, 650.0);       // reflected eyes
const vec2 EYE_B = vec2(1404.0, 712.0);
const vec2 CRACK = vec2(620.0, 465.0);        // where the broken lens leaks air
const float SWING = 31.0;                     // frames per rock of the falling-leaf sink

// the goggles fall like a leaf: they rock, slip sideways as they tilt, and sink faster when edge-on
// the goggles SINK: a steady fall through the whole cut, one slow turn in one direction (eased, no return), a slow slip
float gSink(float f) { return -78.0 + 4.15 * f + 0.012 * f * f; }
float gSlip(float f) { return -8.0 + 20.0 * ramp(f, -8.0, 46.0); }
float gAng(float f) { return -0.075 + 0.150 * ramp(f, -10.0, 46.0); }

vec2 blinkT(vec2 p, vec2 c, vec2 r, float tilt, float open) {
    vec2 l = rot2(-tilt) * (p - c);
    l = blink(l, vec2(0.0), r, open);
    return c + rot2(tilt) * l;
}
float segD(vec2 p, vec2 a, vec2 b) { vec2 e = b - a; vec2 w = p - a; return length(w - e * clamp(dot(w, e) / max(dot(e, e), 1e-6), 0.0, 1.0)); }

// the nine drawn bubbles: centre and radius in the art
const int NB = 9;
const vec3 BUB[NB] = vec3[NB](vec3(1461.0, 36.0, 46.0), vec3(1386.0, 156.0, 20.0), vec3(1210.0, 233.0, 37.0), vec3(1178.0, 322.0, 12.0),
    vec3(1126.0, 377.0, 11.0), vec3(538.0, 692.0, 11.0), vec3(448.0, 773.0, 43.0), vec3(485.0, 840.0, 12.0), vec3(521.0, 947.0, 11.0));

vec3 shot(vec2 fragCoord, float t, float f) {
    float u = f / 36.0;

    // ---- camera: follows the goggles down, late and slower than they fall, easing toward the reflection ----
    float push = ramp(f, 0.0, 44.0);
    vec2 c = mix(vec2(960.0, 548.0), vec2(1060.0, 606.0), push);
    float vh = mix(1036.0, 890.0, push);
    c += vec2(0.4 * gSlip(f - 6.0), 0.0);          // the camera does NOT follow the fall: the goggles sink through frame
    c += vec2(2.5 * sin(t * 1.1), 2.0 * sin(t * 1.7 + 0.6));
    float roll = 0.010 * sin(t * 0.9) + 0.15 * gAng(f - 6.0);
    float e;
    vec2 q = camera(fragCoord, c, vh, roll, e);

    // ---- water: the painted rays sway from the surface, more with depth ----
    vec2 pb = q;
    float lean = 0.035 * sin(t * 1.5) + 0.018 * sin(t * 2.7 + 1.3);
    pb.x += lean * (q.y - SUN.y) * 0.45 + 3.0 * sin(q.y * 0.012 + t * 1.8);
    // the painted water rides with the goggles (its rays are vertical, so this does not cancel the fall; it keeps the
    // filled-in patch behind the frame hidden): the fall reads from the frame crossing the picture, specks and bubbles
    pb -= vec2(gSlip(f), gSink(f));
    pb = clamp(pb, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, pb, e).rgb;

    // extra shafts that cross-fade and slide
    vec2 sr = q - SUN;
    float slope = sr.x / max(sr.y, 1.0) + lean * 0.45;
    float shafts = fbm(vec2(slope * 9.0 + t * 0.22, t * 0.35), 3);
    float shafts2 = fbm(vec2(slope * 23.0 - t * 0.30, 4.0 + t * 0.5), 2);
    float sh = max(shafts * 0.9 + shafts2 * 0.45 + 0.08, 0.0);
    float fall = exp(-max(q.y, 0.0) / 430.0) * (1.0 - smoothstep(0.25, 0.75, abs(slope)));
    vec3 rayCol = srgbToLinear(vec3(0.10, 0.42, 0.80));
    lin *= 1.0 + 1.1 * (sh - 0.25) * fall;
    lin += rayCol * 0.16 * sh * sh * fall;

    // drifting specks of marine snow
    for (int i = 0; i < 2; i++) {
        float cs = i == 0 ? 120.0 : 76.0;
        vec2 g = (q + vec2(8.0 * sin(t + float(i)), t * (70.0 + 38.0 * float(i)))) / cs;
        vec2 id = floor(g);
        vec3 rnd = hash32(id + 40.0 * float(i) + 5.0);
        vec2 o = (g - id - 0.15 - 0.7 * rnd.xy) * cs;
        lin += srgbToLinear(vec3(0.30, 0.55, 0.85)) * 0.20 * step(0.45, rnd.z) * exp(-dot(o, o) / (1.2 + 2.5 * rnd.x)) * (0.5 + 0.5 * sin(t * 2.0 + 6.0 * rnd.y));
    }

    // ---- goggles: rigid body (sink, slip, roll, pitch toward us), then what hangs off it ----
    float sink = gSink(f);
    float ang = gAng(f);
    vec2 p = q - vec2(gSlip(f), sink);
    p = turn(p, G, ang, 1.0);
    float pitch = mix(1.0, 0.935, ramp(f, -4.0, 40.0));
    vec2 ax = normalize(vec2(1.0, 0.32));                       // the long axis of the frame
    vec2 gd = p - G;
    p = G + ax * dot(gd, ax) + vec2(-ax.y, ax.x) * dot(gd, vec2(-ax.y, ax.x)) / pitch;

    // straps: water drag. Each trails where the frame was some frames ago and a wave runs out along it.
    float dA1 = gAng(f - 5.0) - ang;
    float dA2 = gAng(f - 8.0) - ang;
    float lift1 = sink - gSink(f - 5.0);
    float lift2 = sink - gSink(f - 8.0);
    float wSL = boxMask(p, vec2(-80.0, -80.0), vec2(305.0, 236.0), 70.0);
    float kL = clamp(length(p - vec2(255.0, 262.0)) / 290.0, 0.0, 1.0);
    p = sway(p, vec2(255.0, 262.0), 290.0, 3.0 * dA1 + 0.05 * sin(t * 2.3 + 1.0), wSL);
    p.x += wSL * kL * kL * 12.0 * sin(p.y * 0.021 + t * 5.2);
    p.y += wSL * kL * 1.1 * lift1;
    vec2 lu = (rot2(-0.30) * (p - LENS_R)) / vec2(430.0, 235.0);
    float wSR = smoothstep(1.0, 1.22, length(lu)) * smoothstep(800.0, 930.0, p.x) * smoothstep(560.0, 700.0, p.y + 0.3 * (p.x - 900.0));
    float kR = clamp((length(lu) - 1.0) / 0.55, 0.0, 1.0);
    p = sway(p, vec2(1640.0, 810.0), 520.0, 2.4 * dA2 + 0.03 * sin(t * 1.9), wSR);
    float sR = p.x * 0.8 - p.y * 0.6;
    p += wSR * kR * vec2(0.5, 0.86) * (10.0 * sin(sR * 0.013 - t * 4.4) + 4.0 * sin(sR * 0.031 - t * 7.0 + 1.0));
    p.y += wSR * kR * 1.4 * lift2;

    // the reflection is not paint on the glass: it slides in the lens as the lens turns
    vec2 par = vec2(-90.0 * (ang + 0.012), 5.0 * (pitch - 0.97) * 30.0);
    p = slide(p, LENS_R, vec2(255.0, 140.0), par);
    // the boy in the reflection: eyes shake with held tears, squeeze on f13-20, brows knot, then he looks down
    float squeeze = smoothstep(12.5, 16.0, f) * (1.0 - smoothstep(18.0, 22.5, f));
    float after = smoothstep(21.0, 30.0, f);
    float shake = (0.5 + 0.5 * ramp(f, 2.0, 14.0)) * (1.0 - 0.6 * squeeze);
    vec2 qv = shake * vec2(1.7 * sin(t * 21.0) + 0.8 * sin(t * 33.0 + 1.0), 1.2 * sin(t * 17.0 + 2.0));
    vec2 gaze = vec2(-2.0, 3.0) * after;
    p = slide(p, EYE_A + vec2(16.0, 0.0), vec2(50.0, 40.0), qv + gaze);
    p = slide(p, EYE_B + vec2(4.0, -4.0), vec2(48.0, 42.0), qv.yx * vec2(-1.0, 1.0) + gaze);
    float lid = 1.0 - 0.42 * squeeze - 0.12 * after;
    p = blinkT(p, EYE_A, vec2(86.0, 36.0), 0.06, lid);
    p = blinkT(p, EYE_B, vec2(64.0, 30.0), 0.30, 1.0 - 0.24 * squeeze - 0.08 * after);
    float knot = squeeze + 0.4 * after;
    p = slide(p, vec2(1190.0, 590.0), vec2(90.0, 34.0), vec2(5.0, 5.0) * knot);
    p = slide(p, vec2(1340.0, 628.0), vec2(80.0, 34.0), vec2(-5.0, 4.0) * knot);

    // tears brim: the drawn tear swells in place, quivers, and is pressed out by the squeeze
    float brim = ramp(f, 3.0, 17.0) * (1.0 - 0.45 * smoothstep(17.5, 21.0, f));
    float quiver = 0.07 * brim * sin(t * 9.0);
    vec2 dl = (p - TEAR_L) / vec2(84.0, 34.0);
    vec2 dr = (p - TEAR_R) / vec2(86.0, 36.0);
    float wl = 1.0 - smoothstep(0.35, 1.0, length(dl));
    float wr = 1.0 - smoothstep(0.35, 1.0, length(dr));
    vec2 pT = p;                                                 // before the swell: the falling drop is drawn here
    p = mix(p, TEAR_L + (p - TEAR_L) / (1.0 + 0.50 * brim + quiver), wl);
    p = mix(p, TEAR_R + (p - TEAR_R) / (1.0 + 0.42 * ramp(f, 6.0, 30.0) - quiver), wr);
    p = clamp(p, vec2(0.5), REF_SIZE - 0.5);

    vec4 gl = paintLayer(L_GLASSES, p, e);
    vec3 gc = gl.rgb;
    // wet glints on the swollen tears and a light sweep over the lenses as they turn
    float gt = 0.5 + 0.5 * sin(t * 7.0);
    vec2 s1 = p - (TEAR_L + vec2(-22.0, -5.0));
    vec2 s2 = p - (TEAR_R + vec2(-24.0, -6.0));
    float glint = exp(-(abs(s1.x) * 0.10 + abs(s1.y) * 0.55)) + exp(-(abs(s1.y) * 0.10 + abs(s1.x) * 0.55))
                + exp(-(abs(s2.x) * 0.10 + abs(s2.y) * 0.55)) + exp(-(abs(s2.y) * 0.10 + abs(s2.x) * 0.55));
    gc += vec3(0.75, 0.9, 1.0) * glint * brim * (0.35 + 0.45 * gt);
    float lens = ellipseMask(p, vec2(570.0, 440.0), vec2(215.0, 165.0), 30.0) + ellipseMask(p, vec2(1265.0, 665.0), vec2(265.0, 150.0), 30.0);
    // the ray glint: a hard-edged band (and a thin twin) sliding over the CRACKED lens only; the reflection stays clear
    float lensC = ellipseMask(p, vec2(570.0, 440.0), vec2(205.0, 155.0), 4.0);
    float lensR = ellipseMask(p, vec2(1265.0, 665.0), vec2(265.0, 150.0), 30.0);
    float sd = p.x + 0.7 * p.y - mix(250.0, 1500.0, ramp(f, 6.0, 30.0));
    float band = (1.0 - smoothstep(26.0, 28.5, abs(sd))) + 0.7 * (1.0 - smoothstep(6.0, 8.0, abs(sd + 52.0)));
    gc += srgbToLinear(vec3(0.25, 0.50, 0.85)) * 0.20 * band * lensC;
    // caustic light crawling over the frame and strap
    float caus = fbm(vec2(p.x * 0.012 + t * 0.5, p.y * 0.012 - t * 0.35), 3);
    gc *= 1.0 + 0.22 * caus * (1.0 - 0.8 * lensR);
    // a drop lets go on the beat (f18) and runs down the cheek in the reflection, leaving a wet line (drawn)
    float ta = max(f - 18.0, 0.0);
    float tOn = smoothstep(17.0, 19.5, f);
    vec2 t0 = TEAR_L + vec2(-26.0, 4.0);
    vec2 tp = t0 + vec2(-0.9 * ta + 2.0 * sin(ta * 0.5), 3.4 * ta + 0.07 * ta * ta);
    vec2 td = pT - tp;
    float rr = 8.5 * tOn * (1.0 - 0.012 * ta);
    float dDrop = min(length(td) - rr, segD(td, vec2(0.0), vec2(1.5, -17.0)) - rr * (0.8 - 0.8 * clamp(-td.y / 17.0, 0.0, 1.0)));
    float inLens = (1.0 - smoothstep(0.86, 0.97, length((rot2(-0.30) * (pT - LENS_R)) / vec2(330.0, 178.0)))) * tOn;
    float trail = (1.0 - smoothstep(1.2, 2.6, segD(pT, t0 + vec2(0.0, 6.0), tp))) * 0.16 * inLens * step(pT.y, tp.y);
    gc = mix(gc, srgbToLinear(vec3(0.72, 0.66, 0.72)), trail);
    vec4 drop = celShape(dDrop, vec3(0.80, 0.88, 0.98), vec3(0.42, 0.51, 0.64), 1.5, e);
    drop.a *= inLens;
    gc = over(gc, drop);
    gc += vec3(1.0) * inLens * (1.0 - smoothstep(1.0, 2.2, length(td - vec2(-2.0, -2.0)))) * 0.9;
    lin = over(lin, vec4(gc, gl.a));

    // ---- bubbles: each drawn bubble is its own body: big ones rise faster, all wobble and breathe ----
    vec3 bcol = srgbToLinear(vec3(0.56, 0.72, 0.95));
    vec2 bsrc = vec2(-1.0);
    for (int i = 0; i < NB; i++) {
        float fi = float(i);
        float r = BUB[i].z;
        float v = 1.1 + 0.46 * sqrt(r);
        float wobF = 0.9 - 0.012 * r;
        vec2 pos = BUB[i].xy + vec2((2.5 + 0.10 * r) * sin(f * 0.37 * wobF + fi * 1.9) - 0.25 * f * step(fi, 6.5) * step(4.5, fi), v * (15.0 - f) - 0.012 * f * f);
        // the wake of the sinking frame shoves the near ones aside
        pos.x += (fi > 4.5 ? -1.0 : 1.0) * 10.0 * ramp(f, 8.0, 30.0) * step(30.0, r);
        float sq = 1.0 + (0.03 + 0.0012 * r) * sin(f * 0.85 * wobF + fi * 2.3);
        vec2 d = (q - pos) * vec2(1.0 / sq, sq);
        if (length(d) < r * 1.25 + 3.0) bsrc = BUB[i].xy + rot2(0.12 * sin(f * 0.3 + fi)) * d;
    }
    if (bsrc.x > 0.0) lin = over(lin, paintLayer(L_BUBBLES, bsrc, e));

    // air leaks from the cracked lens and the buckle in beads as the frame rocks (drawn), bursts on the beats
    for (int k = 0; k < 12; k++) {
        float fk = float(k);
        vec3 rk = hash32(vec2(fk, 17.0));
        float born = -9.0 + 4.1 * fk + 2.0 * rk.x - 2.5 * step(0.5, fract(fk * 0.5));
        float age = f - born;
        if (age < 0.0) continue;
        vec2 em = (fract(fk / 3.0) > 0.5 ? vec2(255.0, 300.0) : CRACK + 60.0 * (rk.xy - 0.5)) + vec2(gSlip(born), gSink(born));
        float rad = (2.5 + 6.5 * rk.z * rk.z) * (0.4 + 0.6 * smoothstep(0.0, 3.0, age)) * (1.0 + 0.012 * age);
        vec2 bc = em + vec2((5.0 + 5.0 * rk.y) * sin(age * 0.45 + 6.0 * rk.x) + 10.0 * (rk.y - 0.5), -(2.6 + 0.35 * rad) * age);
        vec2 b = bubble(q - bc, rad);
        lin = mix(lin, bcol, b.x * 0.8);
        lin += vec3(0.9, 0.95, 1.0) * b.y * 0.8;
    }
    // far, small bubbles
    {
        float cw = 150.0;
        float col = floor((q.x + 60.0) / cw);
        vec3 r0 = hash32(vec2(col, 20.0));
        float sp = 150.0 + 150.0 * r0.x;
        float span = 520.0 + 300.0 * r0.y;
        float yy = q.y + t * sp + 900.0 * r0.z;
        float row = floor(yy / span);
        vec3 r1 = hash32(vec2(col + 31.0, row));
        float rad = 3.0 + 5.0 * r1.x * r1.x;
        vec2 bc = vec2((col + 0.2 + 0.6 * r1.y) * cw - 60.0 + 6.0 * sin(t * 4.0 + 6.0 * r1.z), (row + 0.5) * span);
        vec2 b = bubble(vec2(q.x, yy) - bc, rad);
        float on = step(0.5, r1.z);
        lin = mix(lin, bcol, on * b.x * 0.5);
        lin += on * vec3(0.9, 0.95, 1.0) * b.y * 0.5;
    }

    // deeper and colder as it falls
    lin *= mix(1.06, 0.84, u);
    lin = mix(lin, lin * vec3(0.86, 0.95, 1.10), 0.5 * u);
    return lin;
}
