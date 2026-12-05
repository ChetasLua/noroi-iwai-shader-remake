// b3 p1 (54 f)  Comedy. Yuji chuckles, unaware. 13-17 an itch: a slit draws itself on his cheek. 18 it pops open.
// 20 the tongue shoots out, 27 it wags. 28-35 his eyes creep toward it. 36 he sees it (recoil, shrug, hair on end,
// white eyes). 38-44 his left hand comes up and cocks back. 45 SLAP. Rig and timeline: ../RIG.md

#define SHOT_GRAIN 0.012

const vec2 NECK = vec2(985.0, 730.0);       // head turns here
const vec2 PB = vec2(1100.0, 1500.0);       // body leans about the (off-screen) waist
const vec2 MC = vec2(950.0, 555.0);         // cheek mouth centre
const vec2 MO = vec2(872.0, 532.0);         // its left corner
const vec2 MR = vec2(1037.0, 462.0);        // its right corner
const vec2 MA = vec2(0.921, -0.391);        // along its upper lip
const vec2 MN = vec2(0.391, 0.921);         // down into it
const vec2 LIPC = vec2(968.8, 555.1);       // circle that carries the lower lip where the tongue hides it
const float LIPR = 68.1;
const vec2 TROOT = vec2(967.0, 533.0);      // tongue root
const vec2 TDIR = vec2(0.12, 0.993);        // root -> tip
const vec2 EYE_L = vec2(602.0, 428.0);
const vec2 ER_L = vec2(54.0, 38.0);
const vec2 EYE_R = vec2(852.0, 352.0);
const vec2 ER_R = vec2(80.0, 52.0);
const float ETILT = -0.295;
const vec2 SLAPU = vec2(-0.914, -0.406);    // the way the palm travels at contact
const vec2 SLAPV = vec2(0.406, -0.914);
const vec2 HIT = vec2(955.0, 560.0);        // where the palm lands
const vec3 SKIN = vec3(0.990, 0.796, 0.645);
const vec3 SKIN_SH = vec3(0.733, 0.498, 0.384);
const vec3 INK = vec3(0.085, 0.063, 0.060);

float sdCaps(vec2 p, vec2 a, vec2 b, float r) {
    vec2 pa = p - a, ba = b - a;
    return length(pa - ba * clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0)) - r;
}
float sdRBox(vec2 p, vec2 h, float r) {
    vec2 d = abs(p) - h + r;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r;
}
// teardrop, tip up
float sdDrop(vec2 v, float r) {
    float h = 2.7 * r;
    if (v.y > 0.0) return length(v) - r;
    float tt = clamp(-v.y / h, 0.0, 1.0);
    return max(abs(v.x) - r * (1.0 - tt), -v.y - h) * 0.93;
}
float sdTap(vec2 p, vec2 a, vec2 b, float ra, float rb) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    return length(pa - ba * h) - mix(ra, rb, h);
}
// back of a left hand in its own frame: x across the knuckles (thumb side +), y toward the fingertips.
// spread fans the fingers, drag bends them sideways (tip more than root), curl shortens each one (pinky .. index).
// sep = the inside drawing: knuckle arcs, joint creases, nails, tendons, the webs between fingers.
float sdHand(vec2 v, float spread, float drag, vec4 curl, out float sep) {
    float d = sdRBox(v - vec2(0.0, -10.0), vec2(92.0, 96.0), 38.0);
    sep = min(sdCaps(v, vec2(-22.0, 46.0), vec2(-14.0, -14.0), 1.0), sdCaps(v, vec2(24.0, 48.0), vec2(16.0, -8.0), 1.0));      // tendons
    sep = min(sep, sdQuadraticBezier(v, vec2(-84.0, -66.0), vec2(-70.0, -78.0), vec2(-62.0, -96.0)) - 1.1);                  // wrist bone
    for (int i = 0; i < 4; i++) {
        float fi = float(i);
        float bx = -66.0 + 44.0 * fi;
        float len = (i == 0 ? 106.0 : (i == 1 ? 144.0 : (i == 2 ? 158.0 : 138.0))) * (1.0 - 0.38 * curl[i]);
        float a0 = (-0.24 + 0.15 * fi) * (1.0 + 2.0 * spread) + 0.6 * drag;
        float a1 = a0 + 1.3 * drag + 0.25 * curl[i] * (fi - 1.5) * -0.3;
        vec2 A = vec2(bx, 76.0 - 7.0 * abs(fi - 1.7));
        vec2 d0 = vec2(sin(a0), cos(a0));
        vec2 M = A + d0 * len * 0.52;
        vec2 d1 = vec2(sin(a1), cos(a1));
        vec2 T = M + d1 * len * 0.48;
        float r0 = i == 0 ? 21.5 : 24.5;
        d = min(d, min(sdTap(v, A, M, r0, r0 - 2.5), sdTap(v, M, T, r0 - 2.5, r0 - 6.5)));
        vec2 n0 = vec2(d0.y, -d0.x);
        vec2 n1 = vec2(d1.y, -d1.x);
        sep = min(sep, sdQuadraticBezier(v, A - n0 * 13.0 - d0 * 5.0, A + d0 * 8.0, A + n0 * 13.0 - d0 * 5.0) - 1.3);          // knuckle
        sep = min(sep, sdCaps(v, M - n0 * 10.0, M + n0 * 6.0, 1.0));                                                         // joint crease
        sep = min(sep, sdCaps(v, M - n0 * 7.0 + d0 * 7.0, M + n0 * 3.0 + d0 * 7.0, 0.8));
        vec2 nl = vec2(dot(v - T, n1), dot(v - T, d1) + 9.0);
        sep = min(sep, max(abs(sdRBox(nl, vec2(r0 - 14.0, 11.0), 7.0)) - 0.9, nl.y - 7.0));                                   // nail
        if (i < 3) sep = min(sep, mix(1e3, sdCaps(v, vec2(bx + 22.0, 86.0), vec2(bx + 22.0, 86.0) + d0 * 24.0, 1.2), 1.0 - smoothstep(0.2, 0.5, spread)));
    }
    float at = 1.02 + 0.45 * spread;
    vec2 tA = vec2(76.0, -60.0);
    vec2 td0 = vec2(sin(at), cos(at));
    vec2 tM = tA + td0 * 72.0;
    float at1 = at - 0.42 + 0.8 * drag;
    vec2 td1 = vec2(sin(at1), cos(at1));
    vec2 tT = tM + td1 * 58.0;
    d = min(d, min(sdTap(v, tA, tM, 31.0, 25.0), sdTap(v, tM, tT, 25.0, 19.0)));
    vec2 tn = vec2(td1.y, -td1.x);
    sep = min(sep, sdCaps(v, tM - tn * 9.0, tM + tn * 7.0, 1.0));
    vec2 tl = vec2(dot(v - tT, tn), dot(v - tT, td1) + 9.0);
    sep = min(sep, max(abs(sdRBox(tl, vec2(11.0, 11.0), 7.0)) - 0.9, tl.y - 7.0));
    sep = min(sep, sdQuadraticBezier(v, vec2(92.0, 24.0), vec2(104.0, 6.0), vec2(104.0, -14.0)) - 1.2);                      // thumb web
    return d;
}
float sdStar(vec2 p, float r, int n, float m) {
    float an = 3.141593 / float(n);
    float en = 3.141593 / m;
    vec2 acs = vec2(cos(an), sin(an));
    vec2 ecs = vec2(cos(en), sin(en));
    float bn = mod(atan(p.x, p.y + 1e-5), 2.0 * an) - an;
    p = length(p) * vec2(cos(bn), abs(sin(bn)));
    p -= r * acs;
    p += ecs * clamp(-dot(p, ecs), 0.0, r * acs.y / ecs.y);
    return length(p) * sign(p.x);
}

// ------------------------------------------------------------------------------------------------ acting curves
float chuckle(float f) { return bump(f, 2.5, 5.0) + 0.75 * bump(f, 8.0, 4.5) + 0.45 * bump(f, 12.5, 4.0); }
float popJ(float f) { float u = f - 18.0; return u < 0.0 ? 0.0 : exp(-u / 3.0) * cos(u * 0.9); }
float slapE(float f) { float u = f - 45.0; return u < 0.0 ? 0.0 : exp(-u / 4.2); }
float slapC(float f, float w) { return slapE(f) * cos(max(f - 45.0, 0.0) * w); }

vec2 bodyShift(float f) {
    vec2 s = vec2(3.0 * chuckle(f - 0.8), -15.0 * chuckle(f) + 2.0 * sin(f * 0.26));
    s += vec2(-5.0, -30.0) * (snap(f, 36.0, 3.0) - 0.5 * ramp(f, 38.0, 44.0));          // shoulders jump at the sight
    s += vec2(24.0, 2.0) * (ramp(f, 38.5, 44.0) - ramp(f, 44.4, 46.0));                 // chest tips away for the wind-up
    s += vec2(-2.0, 6.0) * ramp(f, 48.0, 54.0);                                         // and sags after it
    s += vec2(-34.0, -6.0) * slapC(f, 0.8);
    return s;
}
float bodyAng(float f) {
    return 0.008 * sin(f * 0.21 + 1.0) + 0.034 * (ramp(f, 38.5, 44.0) - ramp(f, 44.4, 46.0)) - 0.04 * slapC(f, 0.8);
}
float headAng(float f) {
    float a = 0.055 * chuckle(f) + 0.016 * sin(f * 0.33) * (1.0 - ramp(f, 15.0, 19.0));
    a -= 0.03 * popJ(f);
    a += 0.03 * ramp(f, 29.0, 35.0) * (1.0 - ramp(f, 35.5, 36.5));                       // drifts toward the thing on his cheek
    a -= 0.09 * snap(f, 36.0, 4.0) + 0.03 * ramp(f, 39.0, 44.3);
    a -= 0.12 * slapC(f, 1.05) + 0.025 * ramp(f, 48.0, 54.0);
    return a;
}
vec2 headShift(float f) {
    vec2 s = vec2(-4.0 * chuckle(f - 1.6), 10.0 * chuckle(f - 1.0));
    s += vec2(-12.0, -7.0) * popJ(f);
    s += vec2(-22.0, -18.0) * snap(f, 36.0, 4.0) + vec2(-8.0, 0.0) * ramp(f, 39.0, 44.3);
    s += vec2(9.0, -22.0) * bump(f, 35.6, 3.0);                                         // recoil: up and back in two frames
    s += vec2(1.8 * sin(f * 5.3), 1.2 * cos(f * 6.7)) * smoothstep(36.6, 38.0, f) * (1.0 - smoothstep(43.4, 44.6, f));   // he shivers
    s += SLAPU * 70.0 * slapC(f, 1.05);
    s += vec2(-4.0, 10.0) * ramp(f, 48.0, 54.0);                                        // sinks under his own hand
    return s;
}
// source position of the body layer's rigid part at time f
vec2 bodyPose(vec2 q, float f) { return turn(q - bodyShift(f), PB, bodyAng(f), 1.0); }
// the slapping shoulder: up for the wind-up, driven down through the hit, comes back
float shLift(float f) { return 30.0 * ramp(f, 38.5, 43.6) * (1.0 - smoothstep(44.3, 45.1, f)) - 34.0 * slapC(f, 0.9) + 8.0 * snap(f, 36.0, 3.0) * (1.0 - ramp(f, 38.0, 41.0)); }
// source position of the head (rides the body 1.5 f late, then its own turn, shove and squash)
vec2 headPose(vec2 q, float f) {
    vec2 p = bodyPose(q, f - 1.5) - headShift(f);
    p = turn(p, NECK, headAng(f), 1.0);
    float c = slapC(f, 1.5);
    float pj = popJ(f);
    float su = 1.0 - 0.26 * c + 0.025 * pj;
    float sv = 1.0 + 0.17 * c + 0.025 * pj + 0.05 * bump(f, 36.0, 5.0);
    vec2 r = p - NECK;
    return NECK + SLAPU * (dot(r, SLAPU) / su) + SLAPV * (dot(r, SLAPV) / sv);
}

// ------------------------------------------------------------------------------------------------ the cheek mouth
// o = how far it is open (0 shut, 1 as drawn), L = tongue length (1 as drawn), a1 / a2 = tongue turn at root / tip.
vec3 cheekMouth(vec3 col, vec2 ph, float e, float o, float slit, float L, float a1, float a2) {
    vec3 ink = srgbToLinear(INK);
    col = mix(col, srgbToLinear(SKIN), fillAA(layerDist(L_COVER, ph), 1.5));        // plain cheek under everything
    // the shut slit, drawn: it writes itself from the left corner
    if (slit > 0.0 && o < 0.3) {
        vec2 mid = 0.5 * (MO + MR) + MN * (5.0 + 2.5 * sin(slit * 20.0));
        float ds = sdQuadraticBezier(ph, MO, mid, MR);
        float al = dot(ph - MO, MA) / 179.0;
        float on = fillAA(al - slit * 1.05, 0.03) * (1.0 - smoothstep(0.12, 0.3, o));
        float wdt = 2.6 * (0.45 + 0.55 * sin(3.14159 * clamp(al, 0.0, 1.0)));
        col = mix(col, ink, on * fillAA(ds - wdt, e));
    }
    if (o < 0.03) return col;
    float aM = smoothstep(0.03, 0.22, o);
    // mouth space: narrower while shut, then everything below the upper lip is scaled by o
    vec2 rel = ph - MC;
    vec2 pm = MC + MA * (dot(rel, MA) / mix(0.84, 1.0, clamp(o, 0.0, 1.0))) + MN * dot(rel, MN);
    float d = dot(pm - MO, MN);
    float d0 = -12.0;
    float dd = d > d0 ? d0 + (d - d0) / max(o, 0.03) : d;
    vec2 pmo = pm + MN * (dd - d);
    float e2 = e * max(1.0, 1.0 / max(o, 0.2));
    // what the drawn tongue hid: the back of the mouth and the lower lip, drawn
    float td = layerDist(L_TONGUE, pmo);
    float under = fillAA(td - 2.0, 1.5) * aM;
    float lipd = length(pmo - LIPC) - LIPR;
    col = mix(col, srgbToLinear(vec3(0.251, 0.129, 0.137)), under * fillAA(lipd, e2));
    col = mix(col, ink, under * fillAA(abs(lipd) - 1.9, e2) * step(LIPC.y + 18.0, pmo.y));
    vec4 m = paintLayer(L_MOUTH, pmo, e2);
    m.a *= aM * (1.0 - fillAA(td - 12.0, 3.0) * step(0.0, lipd) * step(LIPC.y, pmo.y));   // no rim where the tongue lay on the cheek
    col = over(col, m);
    // the tongue: root rides the jaw, then it curls (root first, tip late) and stretches out of the mouth
    if (L > 0.06) {
        vec2 pt = pm - MN * (o - 1.0) * 12.0;
        vec2 r = pt - TROOT;
        float k = clamp(dot(r, TDIR) / 150.0, 0.0, 1.0);
        r = rot2(-(a1 * k + a2 * k * k)) * r;
        float along = dot(r, TDIR);
        float side = dot(r, vec2(TDIR.y, -TDIR.x));
        float Lk = max(L, 0.06);
        along = along > 0.0 ? along / Lk : along;
        side /= mix(1.0, 1.0 / sqrt(Lk), 0.5);                                      // thinner when stretched
        pt = TROOT + TDIR * along + vec2(TDIR.y, -TDIR.x) * side;
        vec4 tg = paintLayer(L_TONGUE, pt, e);
        tg.a *= aM * smoothstep(0.06, 0.2, L) * smoothstep(2.0, 10.0, dot(pm - MO, MN));
        col = over(col, tg);
    }
    return col;
}

// ------------------------------------------------------------------------------------------------ his own face
vec3 faceFx(vec3 col, vec2 ph, float e, float f) {
    vec3 skin = srgbToLinear(SKIN);
    vec3 ink = srgbToLinear(INK);
    float us = f - 45.0;
    float g = smoothstep(35.3, 35.9, f);                      // he has seen it
    float sq = smoothstep(44.9, 45.05, f);                     // eyes screwed shut by the slap
    // lids: a happy shut-eyed chuckle, a wince on the pop, one nervous blink
    float happy = smoothstep(2.0, 3.6, f) * (1.0 - smoothstep(6.5, 8.5, f));
    float nerv = smoothstep(23.0, 24.2, f) * (1.0 - smoothstep(25.0, 26.6, f));
    float wince = smoothstep(17.6, 18.4, f) * (1.0 - smoothstep(20.0, 23.0, f));
    float blk = smoothstep(11.9, 12.7, f) * (1.0 - smoothstep(13.1, 14.0, f));
    float openL = 1.0 - max(max(happy, nerv), blk);
    float openR = 1.0 - max(max(max(happy, nerv), blk), 0.38 * wince);
    col = eyelid(col, ph, EYE_L, ER_L, ETILT, openL, SKIN, INK, e);
    col = eyelid(col, ph, EYE_R, ER_R, ETILT, openR, SKIN, INK, e);

    vec2 uL = rot2(-ETILT) * (ph - EYE_L);
    vec2 uR = rot2(-ETILT) * (ph - EYE_R);
    float eyesOff = max(g, sq);
    if (eyesOff > 0.0) {
        float cov = max(fillAA(sdEllipse(uL - vec2(0.0, 8.0), ER_L * vec2(1.4, 1.6)), 2.0),
                        fillAA(sdEllipse(uR - vec2(0.0, 14.0), ER_R * vec2(1.45, 1.6)), 2.0));
        col = mix(col, skin, cov * eyesOff);
        // 36: blank white discs with pin pupils that shiver
        float gg = g * (1.0 - sq);
        vec2 jit = 3.4 * vec2(sin(f * 4.9), cos(f * 6.3));
        float pr = mix(9.5, 3.4, ramp(f, 36.0, 39.2)) * (1.0 + 0.18 * sin(f * 3.7));
        float grow = (0.75 + 0.25 * snap(f, 35.8, 3.0)) * (1.0 + 0.025 * sin(f * 4.1));
        float tall = 1.0 + 0.55 * exp(-max(f - 36.0, 0.0) / 0.9);                    // the pop frame: eyes drawn tall
        vec2 dL = uL - vec2(0.0, 5.0), dR = uR - vec2(0.0, 9.0);
        vec4 wl = celShape((length(dL / vec2(1.0, tall)) - 36.0 * grow), vec3(0.985, 0.97, 0.95), INK, 3.2, e);
        vec4 wr = celShape((length(dR / vec2(1.0, tall)) - 47.0 * grow), vec3(0.985, 0.97, 0.95), INK, 3.6, e);
        uL = dL; uR = dR;
        col = mix(col, wl.rgb, wl.a * gg);
        col = mix(col, wr.rgb, wr.a * gg);
        float pup = min(length(uL - jit) - pr, length(uR - jit * 1.3) - pr * 1.25);
        col = mix(col, ink, gg * fillAA(pup, e));
        // 45: > <
        float ca = 1.0 + 0.25 * slapC(f, 2.0) - 0.5 * bump(f, 49.2, 2.6);                       // one more squeeze
        float dl = min(sdCaps(uL, vec2(24.0, 0.0), vec2(-30.0, -22.0 * ca), 3.4), sdCaps(uL, vec2(24.0, 0.0), vec2(-30.0, 22.0 * ca), 3.4));
        float dr = min(sdCaps(uR, vec2(-32.0, 0.0), vec2(40.0, -28.0 * ca), 4.0), sdCaps(uR, vec2(-32.0, 0.0), vec2(40.0, 28.0 * ca), 4.0));
        col = mix(col, ink, sq * fillAA(min(dl, dr), e));
        // a tear squeezed out of the far eye
        float tl = clamp((us - 1.0) / 7.0, 0.0, 1.0);
        float dtear = sdDrop(rot2(0.5) * (ph - EYE_L - vec2(-46.0 - 16.0 * tl, 16.0 + 30.0 * tl * tl)), 8.0 * smoothstep(0.0, 0.3, tl));
        col = mix(col, ink, sq * step(1.0, us) * fillAA(dtear - 2.0, e));
        col = mix(col, srgbToLinear(vec3(0.86, 0.94, 1.0)), sq * step(1.0, us) * fillAA(dtear, e));
    }
    // his smile, inked again (the traced hairline breaks up), wider on each chuckle
    {
        float dsm = sdQuadraticBezier(ph, vec2(650.0, 627.0), vec2(750.0, 642.5 + 7.0 * chuckle(f)), vec2(850.0, 576.0));
        col = mix(col, ink, (1.0 - g) * fillAA(dsm - 2.1, e));
    }
    // his smile goes to a wobbling line
    if (g > 0.0) {
        float cv = min(sdCaps(ph, vec2(650.0, 630.0), vec2(852.0, 576.0), 26.0), sdCaps(ph, vec2(690.0, 662.0), vec2(800.0, 646.0), 28.0));
        col = mix(col, skin, g * fillAA(cv, 2.0));
        vec2 A = vec2(676.0, 626.0), B = vec2(832.0, 590.0);
        vec2 ab = B - A;
        float tt = dot(ph - A, ab) / dot(ab, ab);
        float nn = dot(ph - A, normalize(vec2(-ab.y, ab.x)));
        float amp = (7.0 + 5.0 * sq + 2.5 * sin(f * 1.3)) * sqrt(max(sin(3.14159 * clamp(tt, 0.0, 1.0)), 0.0));
        float wv = amp * sin(tt * 21.0 - f * 2.4);
        float slope = amp * 21.0 * cos(tt * 21.0 - f * 2.4) / length(ab);
        float dm = (abs(nn - wv) / sqrt(1.0 + slope * slope)) - 2.5;
        col = mix(col, ink, g * fillAA(dm, e) * step(0.0, tt) * step(tt, 1.0));
    }
    // gloom over the brow
    float brow = 1.0 - smoothstep(250.0, 560.0, ph.y + 0.12 * (ph.x - 800.0));
    col = mix(col, col * vec3(0.60, 0.70, 0.96), g * (0.30 + 0.60 * brow) * (1.0 - 0.5 * sq));
    float gx = ph.x / 21.0;
    float gh = hash11(floor(gx) + 11.0);
    float gl = fillAA(abs(fract(gx) - 0.5) * 21.0 - 1.8, e) * step(ph.y, 190.0 + 170.0 * gh * snap(f, 36.0 + 2.0 * gh, 5.0)) * step(0.25, gh) * step(430.0, ph.x) * step(ph.x, 1180.0);
    col = mix(col, vec3(0.03, 0.04, 0.16), 0.6 * g * gl);
    // one bead of sweat grows on the temple from 30 and runs
    float born = smoothstep(29.5, 33.0, f);
    float run = 60.0 * ramp(f, 34.0, 50.0) + 0.5 * max(f - 34.0, 0.0);
    float dd = sdDrop(ph - vec2(1012.0, 300.0 + run), 13.0 * born);
    float dropOn = step(0.02, born) * (1.0 - sq);                    // the slap throws it off (drawn in shot())
    col = mix(col, ink, dropOn * fillAA(dd - 2.2, e));
    col = mix(col, srgbToLinear(vec3(0.86, 0.94, 1.0)), dropOn * fillAA(dd, e));
    col = mix(col, vec3(1.0), dropOn * fillAA(length(ph - vec2(1008.0, 298.0 + run)) - 3.5 * born, e));
    return col;
}

// ------------------------------------------------------------------------------------------------ the street behind
vec3 street(vec2 q, float e, float t, float f, float g) {
    vec2 p = q;
    float wT = boxMask(q, vec2(1380.0, -60.0), vec2(1960.0, 330.0), 120.0) + boxMask(q, vec2(270.0, 470.0), vec2(560.0, 620.0), 90.0)
             + boxMask(q, vec2(-40.0, 650.0), vec2(190.0, 760.0), 60.0);
    p += wT * 5.5 * vec2(fbm(q * 0.013 + vec2(t * 1.4, 0.0), 3), fbm(q * 0.013 + vec2(7.0, t * 1.2), 3));
    float wS = boxMask(q, vec2(1540.0, 230.0), vec2(1960.0, 580.0), 90.0);
    p += wS * vec2(8.0 * sin(t * 2.1 + q.y * 0.011), 3.5 * sin(t * 1.7 + q.x * 0.012));
    float wC = boxMask(q, vec2(-80.0, -80.0), vec2(540.0, 300.0), 70.0) * (1.0 - boxMask(q, vec2(-20.0, 300.0), vec2(150.0, 420.0), 40.0))
             + boxMask(q, vec2(150.0, 385.0), vec2(500.0, 495.0), 40.0);
    p.x -= wC * (4.0 + 0.55 * f);
    p = clamp(p, vec2(1.0), REF_SIZE - 1.5);
    vec3 lin = paintLayer(L_BG, p, e).rgb;
    lin = mix(lin, lin * vec3(0.36, 0.42, 0.72) + vec3(0.0, 0.004, 0.02), 0.85 * g);
    // dread runs down the wall behind him, each line at its own pace
    float lx = q.x / 34.0;
    float lh = hash11(floor(lx) + 3.0);
    float len = (160.0 + 380.0 * lh) * snap(f, 35.6 + 2.5 * hash11(floor(lx) + 9.0), 6.0) + 22.0 * sin(t * 5.0 + floor(lx));
    lin = mix(lin, vec3(0.012, 0.016, 0.07), 0.55 * g * fillAA(abs(fract(lx) - 0.5) * 34.0 - 2.4, e) * step(q.y, len) * step(0.3, lh));
    return lin;
}

vec3 shot(vec2 fragCoord, float t, float f) {
    vec3 ink = srgbToLinear(INK);
    float up = f - 17.6;
    float us = f - 45.0;
    float hit = step(0.0, us);
    float usp = max(us, 0.0);
    float g = smoothstep(35.3, 35.9, f);

    // ---- camera: drifts in, punches in on 18 and on 36, follows the head a beat late, shakes on the slap ----
    float z1 = snap(f, 17.6, 3.0);
    float z2 = snap(f, 35.6, 3.0);
    vec2 c = mix(vec2(960.0, 545.0), vec2(945.0, 536.0), clamp(f / 17.6, 0.0, 1.0));
    float vh = mix(1040.0, 985.0, clamp(f / 17.6, 0.0, 1.0));
    c = mix(c, vec2(930.0, 520.0), z1);
    vh = mix(vh, mix(800.0, 772.0, clamp((f - 18.0) / 18.0, 0.0, 1.0)), z1);
    c = mix(c, vec2(866.0, 484.0), z2);
    vh = mix(vh, mix(712.0, 680.0, clamp((f - 36.0) / 18.0, 0.0, 1.0)), z2);
    c += 0.4 * (headShift(f - 1.5) + bodyShift(f - 1.5));
    c.x += 44.0 * (ramp(f, 38.0, 43.0) - ramp(f, 44.6, 47.0));
    c += vec2(2.5 * sin(t * 2.3) + 1.5 * sin(t * 5.1), 2.0 * cos(t * 1.9));
    c += 15.0 * hit * exp(-usp / 2.4) * vec2(sin(us * 2.3), cos(us * 3.1));
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.004 * sin(t * 1.3) - 0.02 * slapC(f, 1.4), e);

    vec3 lin = street(q + 0.25 * (c - vec2(930.0, 520.0)), e, t, f, g);

    // ---- body: hood and shoulders; the hood answers the shoulders 2 f late, the neck goes with the head ----
    vec2 pb = bodyPose(q, f);
    vec2 pbl = bodyPose(q, f - 2.2);
    float wHood = ellipseMask(q, vec2(1120.0, 800.0), vec2(560.0, 250.0), 200.0);
    pb = mix(pb, pbl, 0.8 * wHood);
    pb = stretch(pb, vec2(1100.0, 1090.0), vec2(1.0 + 0.008 * sin(f * 0.3), 1.0 + 0.018 * sin(f * 0.3) + 0.02 * chuckle(f)), 1.0);
    vec2 phr = headPose(q, f);
    float wNeck = ellipseMask(q, vec2(1000.0, 715.0), vec2(250.0, 150.0), 150.0);
    pb = mix(pb, phr, 0.65 * wNeck);
    pb.x += wHood * 13.0 * jiggle(f, 46.0, 2.4, 4.0) + wHood * 2.5 * jiggle(f, 36.5, 2.6, 5.0);
    // the slapping shoulder works: lifts for the wind-up, is driven down and forward through the hit
    float wSh = smoothstep(1130.0, 1480.0, q.x) * smoothstep(540.0, 760.0, q.y);
    pb.y += wSh * shLift(f - 0.4);
    pb.x += wSh * (16.0 * slapC(f, 0.9) - 8.0 * ramp(f, 38.5, 43.6) * (1.0 - smoothstep(44.3, 45.1, f)));
    // hood rim and collar are dragged after the head 2.5 f late, bounce and settle
    float wCol = ellipseMask(q, vec2(1230.0, 690.0), vec2(300.0, 230.0), 170.0);
    float hj = jiggle(f, 47.2, 2.6, 9.0);
    pb -= wCol * (SLAPU * 30.0 * hj + vec2(0.0, -14.0) * jiggle(f, 47.6, 3.2, 10.0));
    pb.y += wCol * 9.0 * jiggle(f, 37.4, 3.0, 9.0);
    vec4 body = paintLayer(L_BODY, pb, e);
    // where the head used to cover the body there is only guessed paint: keep ink and hair out of the neck
    float inUnder = fillAA(layerDist(L_HEAD, pb) - 9.0, 2.0);                            // also the strip of jaw ink left on the neck
    float darkU = 1.0 - smoothstep(0.018, 0.028, luminance(body.rgb));
    float redU = step(2.2 * body.g, body.r) * step(0.02, body.r);                       // hood under the chin stays
    body.rgb = mix(body.rgb, srgbToLinear(mix(SKIN_SH, SKIN, smoothstep(1090.0, 1150.0, pb.x))), inUnder * max(darkU, 1.0 - redU));
    body.rgb = mix(body.rgb, body.rgb * vec3(0.72, 0.76, 0.98), 0.35 * g);
    vec3 hoodIn = srgbToLinear(vec3(0.40, 0.11, 0.12));                                  // inside of the hood behind the nape
    float backX = smoothstep(1150.0, 1200.0, pb.x);
    body.rgb = mix(body.rgb, hoodIn, inUnder * backX);
    lin = mix(lin, hoodIn, fillAA(layerDist(L_HEAD, pb) - 30.0, 3.0) * backX * step(520.0, pb.y));
    // once the head leaves its drawn place the neck is DRAWN: a column under the body layer, the jaw's shadow cast on it
    {
        float redN = step(2.2 * body.g, body.r) * step(0.02, body.r);
        vec2 pn = bodyPose(q, f - 0.8);
        float dn = sdTap(pn, vec2(1005.0, 640.0), vec2(1105.0, 830.0), 96.0, 122.0);
        float castS = fillAA(layerDist(L_HEAD, phr - vec2(26.0, 64.0)), 2.5);
        castS = max(castS, 1.0 - smoothstep(765.0, 790.0, pn.y));                       // everything close under the jaw is in its shadow
        vec3 nc = mix(srgbToLinear(SKIN), srgbToLinear(SKIN_SH), castS);
        nc = mix(nc, nc * vec3(0.72, 0.76, 0.98), 0.35 * g);
        nc = mix(nc, ink, fillAA(abs(dn) - 1.5, e));
        nc = mix(nc, ink, 0.8 * fillAA(sdCaps(pn, vec2(1118.0, 742.0), vec2(1104.0, 792.0), 1.1), e));     // one tendon line
        float zone = ellipseMask(pb, vec2(1050.0, 680.0), vec2(225.0, 185.0), 24.0);
        lin = mix(lin, srgbToLinear(vec3(0.40, 0.11, 0.12)), g * zone * body.a);                  // the dark inside of the hood around it
        lin = mix(lin, nc, g * fillAA(dn - 1.5, e));
        body.a *= 1.0 - g * zone * (1.0 - redN);
    }
    lin = over(lin, body);

    // ---- head: features turn with the gaze, brows climb, hair drags behind every move and stands at 36 ----
    vec2 ph = phr;
    float look = ramp(f, 28.0, 34.0) * (1.0 - g);
    ph = slide(ph, vec2(760.0, 470.0), vec2(330.0, 330.0), vec2(5.0, 2.5) * look - vec2(8.0, 6.0) * g * (1.0 - hit));
    ph = slide(ph, vec2(640.0, 345.0), vec2(100.0, 55.0), vec2(0.0, -4.0 * look - 11.0 * g));
    ph = slide(ph, vec2(800.0, 262.0), vec2(150.0, 70.0), vec2(0.0, -5.0 * look - 14.0 * g));
    // irises: a glance at his friends, then they creep toward the cheek
    vec2 gaze = vec2(6.5, 1.0) * ramp(f, 8.6, 10.0) * (1.0 - ramp(f, 12.0, 13.0)) + vec2(-3.0, 0.5) * bump(f, 4.6, 3.0) + vec2(7.0, 4.0) * ramp(f, 27.5, 33.0);
    ph = slide(ph, EYE_L + vec2(20.0, -8.0), vec2(34.0, 30.0), gaze * 0.8);
    ph = slide(ph, EYE_R + vec2(4.0, -4.0), vec2(48.0, 40.0), gaze);
    // hair
    vec2 hr = ph - vec2(840.0, 360.0);
    float hlim = mix(350.0, 240.0, smoothstep(950.0, 1100.0, ph.x));
    float wHair = smoothstep(250.0, 380.0, length(hr)) * (1.0 - smoothstep(hlim - 50.0, hlim + 50.0, ph.y));
    float th = atan(hr.y, hr.x + 1e-4);
    float drag = 1.6 * (headAng(f - 4.0) - headAng(f)) + 0.012 * (headShift(f - 4.0).x - headShift(f).x) / 10.0;
    float hang = drag + 0.05 * jiggle(f, 18.0, 2.5, 5.0) + 0.07 * jiggle(f, 36.5, 2.6, 4.0) + 0.17 * jiggle(f, 45.8, 2.2, 3.0);
    hang = hang * (1.0 + 0.45 * sin(th * 6.0 + 1.0)) + 0.007 * sin(f * 0.8 + th * 5.0);
    ph = sway(ph, vec2(840.0, 360.0), 520.0, clamp(hang, -0.13, 0.13) * 2.0, wHair);
    float stand = snap(f, 36.0, 4.0) * exp(-max(f - 36.0, 0.0) / 9.0) + 0.5 * slapC(f, 2.0);
    ph = stretch(ph, vec2(840.0, 380.0), vec2(1.0 + 0.07 * stand), wHair);

    // the cheek is pushed up into a bulge ahead of the palm, and rings
    ph = stretch(ph, vec2(850.0, 470.0), vec2(1.0 + 0.10 * slapE(f) * (0.6 + 0.4 * cos(max(f - 45.0, 0.0) * 1.3))), ellipseMask(ph, vec2(850.0, 470.0), vec2(150.0, 130.0), 110.0));
    vec4 head = paintLayer(L_HEAD, ph, e);
    vec3 col = head.rgb;
    // the cheek mouth
    float o = up < 0.0 ? 0.0 : smoothstep(0.0, 1.9, up) * (1.0 + 0.24 * exp(-(up - 2.0) * (up - 2.0) / 1.6));      // splits over two frames, too wide, settles
    float wagEnv = ramp(f, 26.0, 28.0);
    o *= 1.0 + wagEnv * 0.13 * sin((f - 27.0) * 0.9);
    o *= 1.0 - 0.8 * smoothstep(44.7, 45.1, f);
    float slit = ramp(f, 12.5, 16.5);
    float Lf = f - 19.4;
    float L = Lf < 0.0 ? 0.0 : 1.0 - exp(-Lf * 0.8) * cos(Lf * 1.25);
    L *= 1.0 + 0.06 * wagEnv * sin((f - 27.0) * 1.8);
    L *= 1.0 - smoothstep(47.0, 48.8, f);                                               // two flaps under the heel of the hand, then it is gone
    float a1 = 0.16 * jiggle(f, 19.6, 2.4, 4.0) + wagEnv * (0.34 * sin((f - 27.0) * 0.78) + 0.06 * sin(f * 1.9));
    float a2 = 0.24 * jiggle(f - 2.0, 19.6, 2.4, 4.0) + ramp(f - 2.5, 26.0, 28.0) * 0.5 * sin((f - 29.5) * 0.78);
    a1 = mix(a1, 0.5 * slapC(f, 2.4) - 0.12, hit);
    a2 = mix(a2, 0.8 * slapC(f - 1.5, 2.4) + 0.1 * sin(us * 1.3), hit);
    col = cheekMouth(col, ph, e, o, slit, L, a1, a2);
    col = faceFx(col, ph, e, f);
    col = mix(col, ink, fillAA(abs(layerDist(L_HEAD, ph) + 1.6) - 1.6, max(e, 1.0)) * step(520.0, ph.y) * step(ph.x, 1100.0));   // jaw line, inked on the head's own edge
    lin = over(lin, vec4(col, head.a));

    // ---- 18: pop marks fly off the cheek ----
    if (up > 99.0 && up < 6.0) {
        vec2 mv = phr - MC;
        float ma = atan(mv.y, mv.x + 1e-4);
        float ml = length(mv);
        float pt = up / 6.0;
        float sector = ma * 9.0 / 6.2832 + 0.2;
        float r0 = 150.0 + 190.0 * (1.0 - exp(-up * 0.7)) + 30.0 * hash11(floor(sector) + 5.0);
        float dsp = max(abs(fract(sector) - 0.5) * ml * 6.2832 / 9.0 - 3.2 * (1.0 - pt), abs(ml - r0) - 34.0 * (1.0 - pt * pt));
        lin = mix(lin, ink, fillAA(dsp, e) * step(abs(ma - 0.25), 1.45));
    }

    // ---- 36: beads of sweat jump off him ----
    float sf = f - 36.0;
    if (sf > 0.0 && sf < 9.0) {
        for (int i = 0; i < 4; i++) {
            float fi = float(i);
            vec2 p0 = vec2(560.0 + 230.0 * fi, 250.0 - 40.0 * hash11(fi + 2.0));
            vec2 v0 = vec2(-22.0 + 15.0 * fi, -26.0 - 8.0 * hash11(fi + 7.0));
            vec2 pp = p0 + v0 * sf + vec2(0.0, 2.6) * sf * sf;
            vec2 vel = v0 + vec2(0.0, 5.2) * sf;
            float ang = atan(vel.x, -vel.y - 1e-4);
            float dd = sdDrop(rot2(-ang) * (q - pp) * vec2(1.0, -1.0), 9.0 * (1.0 - sf / 9.0));
            lin = mix(lin, ink, fillAA(dd - 2.0, e));
            lin = mix(lin, srgbToLinear(vec3(0.86, 0.94, 1.0)), fillAA(dd, e));
        }
    }

    // ---- 45: the bead on his temple is thrown off by the hit ----
    if (us > 0.0 && us < 5.0) {
        vec2 v0 = vec2(-30.0, -34.0);
        vec2 pp = vec2(978.0, 322.0) + v0 * us + vec2(0.0, 3.6) * us * us;
        vec2 vel = v0 + vec2(0.0, 7.2) * us;
        float ang = atan(vel.x, -vel.y - 1e-4);
        float dd = sdDrop(rot2(-ang) * (q - pp) * vec2(1.0, -1.0), 13.0 * (1.0 - us / 5.0));
        lin = mix(lin, ink, fillAA(dd - 2.0, e));
        lin = mix(lin, srgbToLinear(vec3(0.86, 0.94, 1.0)), fillAA(dd, e));
    }

    // ---- 37.5 - 54: his left hand. The forearm swings on the elbow; the hand is drawn ----
    if (f > 37.0) {
        float rise = ramp(f, 37.5, 42.2);
        float cock = ramp(f, 42.0, 44.2);
        float sw = smoothstep(44.25, 45.0, f);
        sw = sw * sw;
        vec2 El = mix(vec2(1760.0, 1380.0), vec2(1575.0, 905.0), rise);
        El = mix(El, vec2(1500.0, 862.0), sw) + 0.5 * bodyShift(f) - vec2(0.0, 0.8 * shLift(f));
        vec2 Hc = vec2(1345.0, 372.0) + vec2(38.0, -20.0) * cock + 3.0 * cock * (1.0 - sw) * vec2(sin(f * 5.0), cos(f * 6.3));
        vec2 H = mix(vec2(1540.0, 1180.0), Hc, rise) + vec2(70.0, 0.0) * sin(3.14159 * rise);
        vec2 Ht = HIT + headShift(f) + bodyShift(f - 1.5) - SLAPU * 10.0 * slapC(f, 2.2);
        Ht += SLAPV * 7.0 * ramp(f, 47.5, 53.0) + SLAPU * 3.0 * sin(usp * 1.5) * exp(-usp / 6.0);          // the palm presses and slides
        H = mix(H, Ht, sw) + vec2(0.0, -90.0) * sin(3.14159 * sw);
        vec2 u = normalize(H - El);
        // the wrist leads on the way up (fingers trail), breaks back for the wind-up, whips through, then lets go
        float wr = -0.34 * sin(3.14159 * rise) - 0.50 * cock * (1.0 - sw) + 0.34 * sin(3.14159 * sw) + 0.06 * slapC(f, 2.6) + 0.10 * ramp(f, 47.0, 52.5);
        vec2 uh = rot2(wr) * u;
        float sc = 0.82 * (1.0 + 0.10 * slapC(f, 1.6));
        float spread = 0.50 * cock * (1.0 - sw) + 0.34 * slapE(f) + 0.05;
        float drag = 0.20 * sin(3.14159 * rise) * (1.0 - cock) - 0.22 * cock * (1.0 - sw) + 0.55 * sin(3.14159 * sw);
        // limp on the way up, straight for the wind-up; after the hit they relax one by one, pinky last
        vec4 curl = vec4(0.30) * (1.0 - cock) * rise;
        curl += 0.24 * vec4(smoothstep(4.6, 6.6, usp), smoothstep(3.6, 5.6, usp), smoothstep(2.6, 4.6, usp), smoothstep(1.6, 3.6, usp));
        curl += 0.05 * hit * vec4(sin(usp * 1.9), sin(usp * 1.9 + 1.3), sin(usp * 1.9 + 2.6), sin(usp * 1.9 + 3.9)) * exp(-usp / 5.0);
        vec2 hp = q - H;
        vec2 v = vec2(dot(hp, vec2(-uh.y, uh.x)), dot(hp, uh)) / sc;
        vec2 va = vec2(dot(hp, vec2(-u.y, u.x)), dot(hp, u)) / sc;
        float c0 = slapE(f) * (0.55 + 0.45 * cos(max(f - 45.0, 0.0) * 1.6));
        v *= vec2(1.0 - 0.12 * c0, 1.0 + 0.16 * c0);                                  // the hand flattens wide on the cheek
        float sep, sep2, sepS;
        float dh = sdHand(v, spread, drag, curl, sep);
        // sleeve: tapers from a wide elbow to the cuff, its outline wrinkles
        float sy = max(-va.y - 190.0, 0.0);
        float srad = 66.0 + 0.085 * sy + 4.0 * sin(sy * 0.034 + 1.0 + wr * 3.0) + 2.0 * sin(sy * 0.09);
        float cuff = 1.0 - smoothstep(34.0, 38.0, sy);
        float da = abs(va.x - 2.0) - srad - 6.0 * cuff;
        float hem = va.y + 0.0019 * va.x * va.x;
        float daS = max(da, hem + 168.0);
        float dsh = min(sdHand(v - vec2(-14.0, -20.0), spread, drag, curl, sep2), daS);
        float onFace = sw * head.a;
        lin = mix(lin, lin * vec3(0.60, 0.47, 0.47), onFace * fillAA(dsh * sc, 2.0) * step(0.0, min(dh, daS)));
        vec3 navy = srgbToLinear(vec3(0.235, 0.24, 0.41));
        vec3 navyD = srgbToLinear(vec3(0.133, 0.122, 0.176));
        // skin: hand, a wrist narrower than the palm, the forearm going into the cuff
        float dw = min(sdTap(v, vec2(2.0, -84.0), vec2(6.0, -150.0), 56.0, 49.0), sdTap(va, vec2(2.0, -120.0), vec2(2.0, -240.0), 49.0, 54.0));
        float dsk = smin(dh, dw, 10.0);
        float dOff = sdHand(v - vec2(15.0, 11.0), spread, drag, curl, sepS);
        float shade = (1.0 - fillAA(dOff * sc, e)) * step(-104.0, v.y) + step(v.y, -104.0) * step(v.x, -18.0 + 6.0 * sin(v.y * 0.03));
        shade = max(shade, fillAA((hem + 150.0) * sc, 3.0));                           // the cuff throws a shadow on the wrist
        vec3 hc = mix(srgbToLinear(SKIN), srgbToLinear(SKIN_SH), clamp(shade, 0.0, 1.0));
        hc *= mix(vec3(1.0), vec3(0.88, 0.91, 0.99), g);                               // same gloom as his face
        hc = mix(hc, ink, 0.85 * fillAA(sep * sc, e));
        float iw = 1.7 + 0.9 * sin(atan(v.y, v.x + 1e-4) * 2.0 + 1.0) + 0.4 * sin(v.x * 0.07 + v.y * 0.05);
        lin = mix(lin, ink, fillAA(dsk * sc - iw, e));
        lin = mix(lin, hc, fillAA(dsk * sc, e));
        // sleeve paint: two tones split along a zigzag of folds, a cuff band, folds that work with the wrist
                vec3 sl = mix(navy, navyD, fillAA(va.x + 18.0 - 0.10 * sy + 26.0 * sin(sy * 0.021 + 0.6) * smoothstep(40.0, 120.0, sy), e / sc));
        sl = mix(sl, navyD, fillAA(sdTap(va, vec2(52.0, -330.0 - 40.0 * wr), vec2(-6.0, -372.0), 9.0, 1.0), e / sc));          // fold shadow
        sl = mix(sl, ink, fillAA(abs(hem + 226.0) - 1.1 / sc, e / sc));                                                       // cuff seam
        sl = mix(sl, ink, fillAA(sdCaps(va, vec2(40.0, -206.0), vec2(40.0, -214.0), 3.2), e / sc));                           // cuff button
        sl = mix(sl, ink, fillAA(sdQuadraticBezier(va, vec2(srad, -300.0 - 40.0 * wr), vec2(30.0, -330.0), vec2(-8.0, -372.0)) - 1.2, e / sc));
        sl = mix(sl, ink, fillAA(sdQuadraticBezier(va, vec2(-srad, -350.0), vec2(-40.0, -372.0 + 30.0 * wr), vec2(-14.0, -420.0)) - 1.1, e / sc));
        sl = mix(sl, ink, fillAA(sdCaps(va, vec2(-30.0, -250.0), vec2(-22.0 + 30.0 * wr, -292.0), 1.0), e / sc));
        float iwS = 1.6 + 0.8 * sin(sy * 0.02 + 2.0);
        lin = mix(lin, ink, fillAA(da * sc - iwS, e) * step(hem, -166.0));
        lin = mix(lin, sl, fillAA(da * sc, e) * step(hem, -169.0));
        // the swing smears
        float smear = sin(3.14159 * sw) * step(0.02, sw) * step(sw, 0.98);
        if (smear > 0.0) {
            float st = fillAA(abs(fract(v.y / 52.0) - 0.5) * 52.0 - 5.0, e) * step(-150.0, v.y) * step(v.y, 250.0) * smoothstep(60.0, 140.0, -v.x) * (1.0 - smoothstep(380.0, 620.0, -v.x));
            lin = mix(lin, vec3(1.0), 0.9 * smear * st);
        }
    }

    // ---- 45: star burst, flash, speed lines ----
    if (us >= 0.0 && us < 5.5) {
        vec2 sv = q - (HIT + headShift(f) * 0.6 - SLAPU * 30.0);
        float r = length(sv);
        vec2 sr = rot2(0.25 * us) * sv;
        float R = mix(150.0, 400.0, 1.0 - exp(-us * 1.1));
        float starD = max(sdStar(sr, R, 11, 3.6), -sdStar(sr, R * mix(0.0, 0.94, smoothstep(0.2, 1.5, us)) + 0.01, 11, 3.6));
        vec3 starC = mix(vec3(1.0), srgbToLinear(vec3(1.0, 0.93, 0.45)), smoothstep(0.35, 0.8, r / R));
        float fade = 1.0 - smoothstep(2.0, 3.0, us);
        lin = mix(lin, ink, fade * fillAA(starD - 4.0, e));
        lin = mix(lin, starC, fade * fillAA(starD, e));
    }
    lin = mix(lin, vec3(1.0), 0.5 * hit * exp(-usp / 0.5));
    vec2 cv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
    float ca = atan(cv.y, cv.x + 1e-5);
    float cl = length(cv);
    float seg = floor(ca * 60.0 / 6.2832);
    float sp = step(0.72, hash11(seg + floor(f / 1.6) * 7.0)) * smoothstep(0.40, 0.62, cl + 0.1 * hash11(seg) - 0.06 * fract(f / 1.6));
    lin = mix(lin, vec3(1.0), 0.8 * sp * hit * (1.0 - smoothstep(3.0, 4.2, us)));
    return lin;
}
