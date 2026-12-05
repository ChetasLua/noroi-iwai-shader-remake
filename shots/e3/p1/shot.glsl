// e3 p1: he smiles on the beach and says two words (jaw on f12-16 and f20-24). Sea light sparkles, slow push in.

#define SHOT_GRAIN 0.012
#define SHOT_VIGNETTE 0.12

const vec2 NECK = vec2(880.0, 820.0);
const vec2 HEADC = vec2(960.0, 330.0);

float word(float f, float a, float b) { return smoothstep(a - 1.5, a + 1.0, f) * (1.0 - smoothstep(b - 1.0, b + 2.5, f)); }

// four-point star, 1 at the centre
float star4(vec2 d, float r) {
    float k = (sqrt(abs(d.x)) + sqrt(abs(d.y) * 1.25)) / sqrt(r);
    return pow(max(1.0 - k, 0.0), 1.6) + 0.9 * exp(-dot(d, d) / (0.035 * r * r));
}

// the tongue's outline, measured from the key art (the tracer folds its pink into the mouth shadow)
const int NT = 11;
const vec2 TONGUE[NT] = vec2[NT](vec2(988.0,608.0),vec2(989.0,611.0),vec2(1006.0,619.0),vec2(1044.0,632.0),vec2(1084.0,634.0),vec2(1088.0,631.0),
    vec2(1086.0,627.0),vec2(1073.0,620.0),vec2(1037.0,609.0),vec2(1018.0,606.0),vec2(994.0,606.0));
float sdTongue(vec2 p) {
    float d = 1e9; float s = 1.0;
    for (int i = 0; i < NT; i++) {
        vec2 a = TONGUE[i]; vec2 b = TONGUE[(i + 1) % NT];
        vec2 e = b - a; vec2 w = p - a;
        vec2 r = w - e * clamp(dot(w, e) / max(dot(e, e), 1e-9), 0.0, 1.0);
        d = min(d, dot(r, r));
        bvec3 c = bvec3(p.y >= a.y, p.y < b.y, e.x * w.y > e.y * w.x);
        if (all(c) || all(not(c))) s = -s;
    }
    return s * sqrt(d);
}


// ---------------- rig (see ../RIG.md). All joints in key-art pixels. ----------------
vec2 gLidP;
float gLidOpen;
const vec2 WAIST = vec2(700.0, 1500.0);       // off-frame: the bust leans about it
const vec2 NECKJ = vec2(860.0, 800.0);        // neck bend line, runs under the jaw and above the collar
const vec2 FACEC = vec2(1040.0, 450.0);
const vec2 MOUTH = vec2(1040.0, 600.0);       // centre of the upper lip line
const float MTILT = 0.175;
const vec2 EYE_L = vec2(995.0, 340.0);
const vec2 EYE_R = vec2(1195.0, 416.0);

// mouth opening: 1 = as drawn. Each word has two shapes (wide, then narrower) and shuts with a small overshoot.
float mouthOpen(float f) {
    float w1 = 0.96 * ramp(f, 11.2, 12.8) - 0.50 * ramp(f, 13.0, 14.4) - 0.46 * ramp(f, 14.8, 16.4) - 0.10 * bump(f, 16.2, 2.0);
    float w2 = 0.72 * ramp(f, 19.4, 20.8) - 0.40 * ramp(f, 21.0, 22.4) - 0.32 * ramp(f, 22.8, 24.2) - 0.08 * bump(f, 24.0, 2.0);
    return 0.34 + w1 + w2 + 0.10 * ramp(f, 26.0, 30.0) - 0.06 * bump(f, 6.0, 5.0);
}
// ONE acted head move (no sway): comes round from the sea, chin dips (anticipation f9.2-12), lifts and tilts on word
// one with an overshoot that is back by f18.5, a smaller accent on word two, tips into the smile and is still by f30.
float headA(float f) {
    return 0.022 * (1.0 - ramp(f, 2.0, 8.5)) - 0.013 * bump(f, 9.2, 2.8) + 0.026 * snap(f, 11.6, 7.0) + 0.007 * bump(f, 14.4, 4.0)
         + 0.010 * (ramp(f, 19.6, 21.2) - ramp(f, 21.8, 25.5)) + 0.008 * ramp(f, 24.5, 30.0);
}
// the bust nearly stays: it follows the head 2.5 frames late at a fraction of the amplitude
float leanA(float f) { return -0.003 * ramp(f, 1.0, 8.0) + 0.25 * (headA(f - 2.5) - 0.022); }
// a drawn upper lid behind the tinted lens: the thick lash line travels down to the lower lid and the lens tint
// closes over the iris. a = middle of the open lash line, hl = its half length, D = travel when shut, b = 0 open .. 1 shut
vec4 lidDraw(vec2 p, vec2 a, float tilt, float hl, float D, float b) {
    if (b < 0.004) return vec4(0.0);
    vec2 l = rot2(-tilt) * (p - a);
    float x = l.x / hl;
    if (abs(x) > 1.2 || abs(l.y) > 40.0) return vec4(0.0);
    float yL = b * D * (1.0 - 0.45 * x * x);
    float amt = smoothstep(0.0, 0.08, b);
    float cover = smoothstep(-5.6, -4.4, l.y) * (1.0 - smoothstep(yL - 0.7, yL + 0.7, l.y)) * (1.0 - smoothstep(0.92, 1.04, abs(x))) * amt;
    float th = 3.6 * (1.0 - 0.35 * x * x);
    float line = (1.0 - smoothstep(th - 0.7, th + 0.7, abs(l.y - yL))) * (1.0 - smoothstep(0.98, 1.06, abs(x))) * amt;
    vec3 col = mix(srgbToLinear(vec3(0.475, 0.480, 0.310)), srgbToLinear(vec3(0.05, 0.10, 0.11)), line);
    return vec4(col, max(cover, line));
}
// slide inside a tilted ellipse (brows)
vec2 slideT(vec2 p, vec2 c, vec2 r, float tilt, vec2 d) {
    vec2 u = (rot2(-tilt) * (p - c)) / r; float k = max(1.0 - dot(u, u), 0.0); return p - d * k * (2.0 - k);
}
vec2 blinkT(vec2 p, vec2 c, vec2 r, float tilt, float open) {
    vec2 l = rot2(-tilt) * (p - c);
    l = blink(l, vec2(0.0), r, open);
    return c + rot2(tilt) * l;
}
// Lid behind the tinted lens: the closed part of the eye is the lens's own dark tint, cloned from just under the eye
// (a geometric blink dragged the pale glare band down over the eye). The lash is drawn with lashLine().
vec2 lidClone(vec2 p, vec2 c, vec2 r, float tilt, float open) {
    if (open > 0.985) return p;
    vec2 u = (rot2(-tilt) * (p - c)) / r;
    float ax = abs(u.x);
    if (ax > 1.08) return p;
    float arch = sqrt(max(1.0 - min(ax, 1.0) * min(ax, 1.0), 0.0));
    float yLid = mix(0.80 * arch, -arch, clamp(open, 0.0, 1.0));
    if (u.y > yLid || u.y < -arch - 0.35) return p;
    return c + rot2(tilt) * (vec2(u.x * 0.7, 1.95 + 0.15 * u.y) * r);
}
// the jaw: the mouth shuts toward the upper lip, lower lip, chin and jaw line travel, the neck takes it up
vec2 jawPose(vec2 p, float o) {
    vec2 ax = vec2(cos(MTILT), sin(MTILT));
    vec2 ay = vec2(-ax.y, ax.x);
    vec2 d = p - MOUTH;
    float x = dot(d, ax);
    float y = dot(d, ay);
    float hx = 42.0 * max(1.0 - (x - 4.0) * (x - 4.0) / (96.0 * 96.0), 0.0);
    float ys = y;
    if (y > 0.0) {
        float yb = y - o * hx;
        if (yb < 0.0) ys = y / o;
        else {
            float wide = 1.0 - smoothstep(170.0, 350.0, abs(x - 25.0));   // wide enough to carry the jaw contour
            float sh = mix(hx, 42.0 * wide, smoothstep(0.0, 80.0, yb));
            float k = mix(1.0, 0.62, smoothstep(0.0, 120.0, yb)) * (1.0 - smoothstep(150.0, 340.0, yb));
            ys = y + (1.0 - o) * sh * k;
        }
    }
    return MOUTH + ax * x + ay * ys;
}
vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- camera: slow push toward the face with a little handheld drift ----
    float u = f / 36.0;
    float push = u * (0.6 + 0.4 * u);
    vec2 c = mix(vec2(962.0, 548.0), vec2(996.0, 522.0), push);
    float vh = mix(1030.0, 950.0, push);
    // the camera answers him: it dips with the lean-in on the first word and settles
    c += vec2(5.0 * leanA(f - 2.0) / 0.02, 3.0 * bump(f, 11.0, 8.0)) + vec2(2.0 * sin(t * 1.3), 1.5 * sin(t * 1.9 + 1.0));
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // ---- background: clouds drift, the water rolls sideways row by row ----
    vec2 pb = q;
    float sky = 1.0 - smoothstep(470.0, 496.0, q.y);
    float sea = smoothstep(500.0, 520.0, q.y) * (1.0 - smoothstep(830.0, 880.0, q.y));
    float depth = clamp((q.y - 500.0) / 360.0, 0.0, 1.0);
    pb.x += sky * (15.0 * t);
    pb.x += sea * (2.0 + 7.0 * depth) * sin(q.y * 0.045 - t * 2.2 + 0.004 * q.x);
    pb.y += sea * (1.0 + 3.5 * depth) * sin(q.x * 0.012 + t * 1.7);
    // the foam bands run in toward the shore over the cut, unevenly along the beach, and the last one breaks and spreads
    float foamZ = smoothstep(610.0, 740.0, q.y) * (1.0 - smoothstep(850.0, 900.0, q.y));
    float adv = (-7.0 + 24.0 * ramp(f, 2.0, 34.0)) * (0.65 + 0.35 * sin(q.x * 0.0065 + 1.0 + 0.9 * t));
    pb.y -= foamZ * adv;
    pb.x += foamZ * 5.0 * sin(q.x * 0.021 + t * 3.0) * ramp(f, 14.0, 34.0);
    pb = clamp(pb, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, pb, e).rgb;

    // the drawn glitter breathes
    float lum = luminance(lin);
    float tw = 0.5 + 0.5 * sin(t * 5.0 + q.x * 0.07 + q.y * 0.19);
    lin += sea * vec3(0.55, 0.85, 0.9) * 0.20 * smoothstep(0.55, 0.9, lum) * tw;

    // procedural sparkles: stars that flare and die on the water, small by the horizon
    vec3 spark = vec3(0.0);
    for (int i = 0; i < 2; i++) {
        vec2 cs = i == 0 ? vec2(74.0, 34.0) : vec2(53.0, 23.0);
        vec2 g = (q - vec2(0.0, 503.0) + float(i) * vec2(31.0, 7.0)) / cs;
        vec2 id = floor(g);
        vec3 rnd = hash32(id + 91.0 * float(i) + 3.0);
        vec2 sc = (id + 0.2 + 0.6 * rnd.xy) * cs + vec2(0.0, 503.0) - float(i) * vec2(31.0, 7.0);
        float dep = clamp((sc.y - 503.0) / 260.0, 0.0, 1.0);
        float life = fract(t * (0.55 + 0.5 * rnd.z) + rnd.x * 7.0 + rnd.y * 3.0);
        float flare = pow(sin(3.14159 * life), 6.0);
        float on = step(mix(0.25, 0.72, dep), rnd.z) * step(506.0, sc.y) * (1.0 - smoothstep(700.0, 790.0, sc.y));
        float r = mix(7.0, 22.0, dep) * (0.6 + 0.6 * rnd.x);
        spark += on * flare * star4(q - sc, r) * mix(vec3(0.75, 0.97, 1.0), vec3(1.0), 0.6);
    }
    lin += spark * 0.95;

    // ---- the man (RIG.md): body leans -> neck -> face turns -> jaw / eyes / brows -> hair follows late ----
    float o = mouthOpen(f);
    float talk = clamp((o - 0.34) / 0.9, 0.0, 1.0);
    vec2 p = q;
    // bust: lean about the waist, breathing chest (in on f1-9, out with the words)
    float lean = leanA(f);
    p = turn(p, WAIST, lean, 1.0);
    float breath = 0.6 * ramp(f, 0.0, 9.0) - 0.8 * ramp(f, 11.0, 26.0) + 0.5 * ramp(f, 27.0, 36.0);
    float chestW = smoothstep(760.0, 940.0, p.y);
    p = stretch(p, vec2(760.0, 1250.0), vec2(1.0 + 0.012 * breath, 1.0 + 0.016 * breath), chestW);
    // shoulders: the near one lifts on the in-breath and drops as word one lands; the far one answers late, opposite
    float shN = 4.0 * bump(f, 2.0, 12.0) - 3.0 * bump(f, 14.5, 8.0) + 1.5 * ramp(f, 25.0, 30.0);
    float shF = -2.5 * bump(f, 5.0, 12.0) + 3.0 * bump(f, 16.0, 9.0);
    p = slide(p, vec2(330.0, 1010.0), vec2(380.0, 230.0), vec2(1.5 * shN, -shN));
    p = slide(p, vec2(1250.0, 1040.0), vec2(260.0, 190.0), vec2(0.0, -shF));
    // collar tips lift in the breeze and flick when the head tips
    float gust = gradientNoise(vec2(t * 1.1, 5.0));
    p = sway(p, vec2(1010.0, 990.0), 190.0, 0.035 * gust + 0.03 * jiggle(f, 14.5, 2.2, 6.0), ellipseMask(p, vec2(1110.0, 900.0), vec2(120.0, 90.0), 50.0));
    // neck: the head rides the bust late and has its own turn and nods
    float hA = headA(f) - 0.45 * (leanA(f) - leanA(f - 2.5));
    p = bend(p, NECKJ, vec2(0.5, -1.0), hA, 130.0);
    // yaw and nod: features cross the head (starts turned further to the sea, arrives after the eyes)
    float yaw = 1.0 - snap(f, 5.0, 8.0);
    vec2 fd = vec2(10.0 * yaw - 3.0 * ramp(f, 24.5, 30.0), -3.0 * yaw + 4.0 * bump(f, 9.2, 2.8) - 3.5 * snap(f, 11.6, 7.0) - 1.5 * (ramp(f, 19.6, 21.2) - ramp(f, 21.8, 25.5)));
    p = slide(p, FACEC, vec2(310.0, 340.0), fd);
    // jaw
    p = jawPose(p, o);
    // cheeks lift with the closing smile: the mouth corners pull back and up
    float smile = smoothstep(24.0, 30.0, f) + 0.5 * (1.0 - smoothstep(4.0, 10.0, f));
    p = slide(p, vec2(945.0, 590.0), vec2(60.0, 45.0), vec2(-4.0, -4.0) * smile);
    // brows: up a frame before each word, down into the smile
    float br = 4.5 * smoothstep(10.2, 12.2, f) * (1.0 - smoothstep(15.0, 18.5, f)) + 3.2 * smoothstep(18.6, 20.4, f) * (1.0 - smoothstep(23.0, 26.5, f)) - 1.5 * smoothstep(24.0, 30.0, f);
    p = slideT(p, vec2(1000.0, 272.0), vec2(118.0, 18.0), 0.26, vec2(0.0, -br));
    p = slideT(p, vec2(1215.0, 320.0), vec2(62.0, 16.0), 0.18, vec2(0.0, -0.8 * br));
    // the cheek under the near lens lifts with the smile
    p = slide(p, vec2(1020.0, 430.0), vec2(70.0, 26.0), vec2(0.0, -3.0) * (smoothstep(24.0, 30.0, f) + 0.5 * bump(f, 11.6, 6.0)));
    // eyes lead: they come off the sea to the listener on f1-5, one blink after the words (f27.5-31.5), smiling lids
    float look = 1.0 - ramp(f, 1.0, 5.0);
    float glance = 0.0;
    vec2 ed = vec2(4.0 * look - 2.0 * glance, 1.0 * glance);
    p = slide(p, EYE_L + vec2(-8.0, 3.0), vec2(34.0, 12.0), ed);
    p = slide(p, EYE_R + vec2(-26.0, 3.0), vec2(26.0, 11.0), 0.8 * ed);
    // one blink before he speaks (shut by f8, open by f10.6); lids narrow with each word and stay narrowed in the smile
    float lidB = ramp(f, 6.4, 7.9) * (1.0 - ramp(f, 8.3, 10.6));
    float lidS = 0.24 * ramp(f, 12.0, 13.2) * (1.0 - ramp(f, 15.5, 18.0)) + 0.16 * ramp(f, 20.0, 21.0) * (1.0 - ramp(f, 23.0, 25.0)) + 0.26 * ramp(f, 25.0, 29.5);
    gLidP = p; gLidOpen = max(lidB, lidS);

    // hair: three masses, each late behind the head by its own delay, plus the sea breeze in gusts
    float hv = headA(f - 2.5) - headA(f) + 0.8 * (leanA(f - 2.5) - leanA(f));
    float hv2 = headA(f - 3.5) - headA(f) + 0.8 * (leanA(f - 3.5) - leanA(f));
    float g1 = gradientNoise(vec2(t * 0.9, 1.0));
    float g2 = gradientNoise(vec2(t * 1.3 + 4.0, 2.0));
    float g3 = gradientNoise(vec2(t * 1.05 + 9.0, 3.0));
    float wTop = (1.0 - smoothstep(110.0, 230.0, p.y)) * smoothstep(640.0, 760.0, p.x);
    p = sway(p, vec2(1000.0, 230.0), 260.0, 2.6 * hv + 0.050 * g1 + 0.010 * sin(t * 5.0), wTop);
    float wFr = ellipseMask(p, vec2(1295.0, 170.0), vec2(85.0, 150.0), 50.0);
    p = sway(p, vec2(1210.0, 40.0), 280.0, 3.4 * hv2 + 0.110 * g2 + 0.018 * sin(t * 6.1 + 1.0), wFr);
    float wBk = ellipseMask(p, vec2(615.0, 190.0), vec2(150.0, 140.0), 60.0);
    p = sway(p, vec2(760.0, 120.0), 260.0, 3.2 * hv2 - 0.080 * g3 + 0.014 * sin(t * 4.3 + 2.0), wBk);
    float wNape = ellipseMask(p, vec2(660.0, 610.0), vec2(70.0, 110.0), 40.0);
    p = sway(p, vec2(700.0, 500.0), 180.0, 2.4 * hv - 0.06 * g3, wNape);
    // a ripple runs out along the tips
    vec2 hr = p - HEADC;
    float hl = length(hr);
    float wHair = smoothstep(250.0, 400.0, hl) * (1.0 - smoothstep(330.0, 430.0, p.y));
    p = turn(p, HEADC, (0.008 + 0.006 * g1) * sin(t * 3.1 + hl * 0.012 + p.x * 0.004), wHair);
    // breeze: gusts travel across the tufts, so neighbouring tips lift at different times
    float tuft = atan(hr.y, hr.x) * 4.0;
    p = stretch(p, HEADC, vec2(1.0 + 0.030 * gradientNoise(vec2(tuft - t * 1.7, t * 0.8)) * wHair), wHair);
    p = turn(p, HEADC, 0.022 * gradientNoise(vec2(tuft * 0.7 + t * 1.3, 7.0 + t * 0.6)), wHair);
    p = clamp(p, vec2(0.5), REF_SIZE - 0.5);

    vec4 fig = paintLayer(L_MAN, p, e);
    vec4 face = paintLayer(L_FACE, p, e);
    {
        vec4 l1 = lidDraw(gLidP, vec2(989.0, 346.0), 0.22, 53.0, 16.0, gLidOpen);
        vec4 l2 = lidDraw(gLidP, vec2(1190.0, 389.5), 0.20, 40.0, 13.5, gLidOpen);
        face.rgb = mix(face.rgb, l1.rgb, l1.a * face.a);
        face.rgb = mix(face.rgb, l2.rgb, l2.a * face.a);
    }
    // glasses metal: keep it neutral grey where the tracer picked a sky-blue class
    float gbox = boxMask(p, vec2(850.0, 280.0), vec2(1285.0, 460.0), 8.0);
    float bluish = smoothstep(1.05, 1.25, face.b / max(max(face.r, face.g), 1e-4));
    face.rgb = mix(face.rgb, vec3(luminance(face.rgb)) * vec3(0.98, 1.0, 1.02), gbox * bluish);
    // tongue
    float notInk = smoothstep(0.012, 0.04, luminance(face.rgb)) * (1.0 - smoothstep(0.35, 0.6, luminance(face.rgb)));
    float tongue = (1.0 - smoothstep(-0.8, 0.8, sdTongue(p) - 1.0)) * notInk;
    face.rgb = mix(face.rgb, srgbToLinear(vec3(0.757, 0.518, 0.467)), tongue);
    vec3 figLin = mix(fig.rgb, face.rgb, face.a);
    // sun off the water: a faint cool rim shimmer on his right edge
    float d = layerDist(L_MAN, p);
    float rim = smoothstep(-9.0, -1.0, d) * step(d, 0.0) * smoothstep(900.0, 1150.0, q.x) * (1.0 - smoothstep(520.0, 820.0, abs(q.y - 620.0) + 420.0));
    figLin += vec3(0.5, 0.8, 0.9) * (0.10 + 0.05 * talk) * rim * (0.6 + 0.4 * sin(t * 4.0 + q.y * 0.05));
    lin = over(lin, vec4(figLin, fig.a));

    // warm sun haze, breathing slightly
    lin *= 1.0 + 0.03 * sin(t * 2.4);
    lin += vec3(1.0, 0.93, 0.8) * 0.035 * (1.0 - smoothstep(0.0, 900.0, length(q - vec2(1500.0, 80.0))));
    return lin;
}
