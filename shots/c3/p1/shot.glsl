// c3 p1: dog sign. Two hands sweep in and build the sign finger by finger; the wolf shadow rears up behind them
// (0-12), its ears and jaw answering the thumbs and the little finger a beat late.
#define SHOT_GRAIN 0.02
#define SHOT_VIGNETTE 0.28
const vec2 PIV = vec2(640.0, 1110.0);   // below the frame, so the shadow's cut base never shows
const vec2 EYE = vec2(1404.0, 322.0);
const vec2 JAWC = vec2(1440.0, 576.0);  // corner of the wolf's mouth
const vec2 WR = vec2(150.0, 900.0);     // the wrists
const vec2 E1J = vec2(385.0, 520.0), E2J = vec2(530.0, 538.0);   // roots of the two raised thumbs (the ears)
const vec2 FJ = vec2(640.0, 710.0), PJ = vec2(612.0, 868.0);     // knuckles of the three fingers, of the little finger

float pinkyL(vec2 p) { return smoothstep(-3.0, 3.0, p.y - (843.0 - 0.07 * (p.x - 600.0))); }
float ear1M(vec2 p) { float sp = 468.0 + (540.0 - p.y) * 0.23; return step(p.x, sp) * (1.0 - smoothstep(570.0, 610.0, p.y)); }
float ear2M(vec2 p) { float sp = 468.0 + (540.0 - p.y) * 0.23; return step(sp, p.x) * step(p.x, 670.0) * (1.0 - smoothstep(570.0, 610.0, p.y)); }
float jawL(vec2 p) { return smoothstep(-3.0, 3.0, p.y - (572.0 - 0.08 * (p.x - 1440.0))); }
float spl(float y) { return 468.0 + (540.0 - y) * 0.23; }
float wEarL(vec2 p) { return step(970.0, p.x) * step(p.x, 1200.0) * (1.0 - smoothstep(255.0, 310.0, p.y)); }
float wEarR(vec2 p) { return step(1200.0, p.x) * step(p.x, 1385.0) * (1.0 - smoothstep(205.0, 255.0, p.y)); }
float wolfIn(vec2 p, float e) { return paintLayer(L_WOLF, p, e).a * (1.0 - smoothstep(-5.0, -2.0, layerDist(L_WOLF, p))); }

vec3 shot(vec2 fragCoord, float t, float f) {
    float rise = ramp(f, 0.5, 11.5);
    float land = exp(-pow((f - 11.5) / 2.2, 2.0));
    float after = ramp(f, 12.0, 18.0);
    vec2 c = mix(vec2(700.0, 690.0), vec2(960.0, 540.0), rise);
    float vh = mix(620.0, 1080.0, rise);
    c = mix(c, vec2(1010.0, 532.0), after);
    vh = mix(vh, 1000.0, after);
    float inset = (1080.0 - vh) * 0.5;
    c += min(inset * 0.5, 5.0) * (land * vec2(sin(f * 2.3), cos(f * 3.1)) + 0.7 * vec2(fbm(vec2(f * 0.13, 3.0), 2), fbm(vec2(f * 0.13, 9.0), 2)));
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);

    // the lamp: wall light breathes and gutters, dips as the shadow comes up
    float lamp = 0.03 * sin(f * 1.9) + 0.025 * fbm(vec2(f * 0.6, 1.0), 2);
    vec3 lin = srgbToLinear(vec3(0.506, 0.502, 0.537));
    vec2 lc = q - vec2(900.0 + 30.0 * sin(f * 0.35), 420.0);
    lin *= 1.0 + 0.10 * exp(-dot(lc, lc) / 9.0e5) - 0.05 * smoothstep(300.0, 1300.0, length(q - vec2(960.0, 540.0)));
    lin *= 1.0 - 0.10 * rise + lamp + 0.10 * land;

    // ---- hands: sweep in from the lower left, wrists roll level, fingers arrive late
    float arrive = snap(f, 0.0, 6.5);
    vec2 pH = q - (1.0 - arrive) * vec2(-330.0, 170.0);
    pH = turn(pH, WR, 0.32 * (1.0 - snap(f, 0.5, 8.0)), 1.0);                                   // the wrists lead, the hands roll level after
    // sleeves and cuffs lag behind the wrists and swing on after the stop
    pH = bend(pH, vec2(300.0, 800.0), vec2(-0.8, 0.6), 0.14 * (1.0 - snap(f, 2.5, 8.0)) - 0.06 * jiggle(f, 6.0, 2.2, 5.0), 120.0);
    float hold = smoothstep(7.0, 10.0, f);                                                          // holding the shadow up: strain
    pH -= vec2(10.0, -3.0) * (ramp(f, 7.5, 11.0) - 0.6 * bump(f, 11.0, 3.0));                       // the hands press forward as it rears, give on the bite
    pH += 0.8 * vec2(sin(f * 4.1), cos(f * 5.3)) * smoothstep(5.0, 8.0, f) * (0.5 + land);      // effort
    pH = turn(pH, vec2(330.0, 760.0), 0.012 * sin(f * 0.7) - 0.02 * land, 1.0);
    float aF = 0.44 * (1.0 - snap(f, 2.6, 6.5)) + 0.012 * sin(f * 1.3 + 1.0) + hold * (0.022 * sin(f * 2.9) + 0.03 * sin(f * 0.8)) - 0.05 * bump(f, 10.5, 4.0);                   // three fingers lag, then level
    float a1 = -0.52 * (1.0 - snap(f, 5.6, 4.5)) - 0.12 * bump(f, 13.0, 3.0) + 0.02 * hold * sin(f * 3.7);                   // thumbs: folded, flick up one after the other
    float a2 = 0.66 * (1.0 - snap(f, 4.0, 4.5)) + 0.13 * bump(f, 14.5, 3.0) + 0.02 * hold * sin(f * 3.1 + 2.0);
    float bite = snap(f, 10.0, 4.0);
    float aP = -0.10 + 0.44 * bite - 0.05 * ramp(f, 13.0, 16.0) + 0.02 * sin(f * 3.3) * bite;   // little finger drops: the jaw
    vec2 pM = bend(pH, FJ, vec2(1.0, 0.05), aF, 90.0);
    vec2 b1 = bend(pM, E1J, vec2(0.15, -1.0), a1, 60.0);
    float killH = ear1M(pM) * (1.0 - step(b1.x, spl(b1.y)));          // a thumb's old place must not pull in its neighbour
    pM = mix(pM, b1, max(ear1M(b1), ear1M(pM)));
    vec2 b2 = bend(pM, E2J, vec2(0.20, -1.0), a2, 60.0);
    killH = max(killH, ear2M(pM) * (1.0 - step(spl(b2.y), b2.x) * step(b2.x, 670.0)));
    pM = mix(pM, b2, max(ear2M(b2), ear2M(pM)));
    vec2 pP = bend(pH, PJ, vec2(0.93, 0.37), 0.5 * 0.44 * (1.0 - snap(f, 3.4, 6.5)) + aP, 50.0);     // the little finger trails last

    // ---- wolf: reared up from behind the hands, head tossing level, ears and jaw late
    float s = mix(0.16, 1.0, rise) * (1.0 + 0.05 * jiggle(f, 11.0, 2.0, 7.0));
    vec2 pw = PIV + (q - vec2(0.0, 150.0 * (1.0 - ramp(f, 0.5, 3.5))) - PIV) / s;                   // comes up from under the frame edge, behind the hands
    pw = turn(pw, PIV, 0.30 * (1.0 - snap(f, 1.0, 12.5)), 1.0);
    float hack = 1.0 + 1.5 * (1.0 - smoothstep(900.0, 1150.0, pw.x));                           // hackles ripple more than the muzzle
    pw += (1.0 - 0.5 * after) * (3.0 + 7.0 * (1.0 - rise)) * hack * vec2(fbm(q * 0.012 + vec2(0.0, f * 0.35), 3), fbm(q * 0.012 + vec2(7.0, -f * 0.35), 3));
    float we1 = -0.32 * (1.0 - snap(f, 8.0, 6.0)) - 0.16 * bump(f, 14.3, 3.5);
    float we2 = -0.28 * (1.0 - snap(f, 9.2, 6.0)) + 0.13 * bump(f, 15.8, 3.0);
    vec2 bw = bend(pw, vec2(1095.0, 240.0), vec2(0.05, -1.0), we1, 80.0);
    float killW = wEarL(pw) * (1.0 - step(970.0, bw.x) * step(bw.x, 1200.0));
    pw = mix(pw, bw, max(wEarL(bw), wEarL(pw)));
    bw = bend(pw, vec2(1270.0, 195.0), vec2(0.25, -1.0), we2, 70.0);
    killW = max(killW, wEarR(pw) * (1.0 - step(1200.0, bw.x) * step(bw.x, 1385.0)));
    pw = mix(pw, bw, max(wEarR(bw), wEarR(pw)));
    float gape = snap(f, 11.0, 4.5);
    float aJ = mix(-0.20, 0.07, gape) + 0.025 * sin(f * 2.6) * gape;
    vec2 pj = bend(pw, JAWC, vec2(1.0, 0.2), aJ, 150.0);
    float wa = max(wolfIn(pw, e / s) * (1.0 - jawL(pw) * smoothstep(1430.0, 1445.0, pw.x)), wolfIn(pj, e / s) * jawL(pj) * smoothstep(1340.0, 1360.0, pj.x)) * (1.0 - killW * (1.0 - wolfIn(pw, e / s)));      // the shadow is one flat black: only cut where the wall was
    // the eye narrows as it snarls
    float lid = 0.75 * bump(f, 10.5, 5.0) + 0.25 * after;
    wa = max(wa, boxMask(pw, vec2(1330.0, 280.0), vec2(1475.0, 280.0 + 80.0 * lid), 2.0));
    lin = over(lin, vec4(srgbToLinear(vec3(0.068, 0.070, 0.080)), wa));
    vec2 ev = (pw - EYE - vec2(0.0, 22.0 * lid)) * vec2(1.0, 2.2);
    lin += srgbToLinear(vec3(0.75, 0.85, 1.0)) * (1.3 * land + 0.25 * after * (0.6 + 0.4 * sin(f * 2.0))) * exp(-dot(ev, ev) / 900.0) * (1.0 - wa);

    vec4 hm = paintLayer(L_HANDS, pM, e);
    hm.a *= (1.0 - pinkyL(pM) * smoothstep(590.0, 600.0, pM.x)) * (1.0 - killH);
    vec4 hp = paintLayer(L_HANDS, pP, e);
    hp.a *= pinkyL(pP) * smoothstep(565.0, 600.0, pP.x);
    float dh = min(pinkyL(pM) > 0.5 ? 60.0 : layerDist(L_HANDS, pM), pinkyL(pP) > 0.5 ? layerDist(L_HANDS, pP) : 60.0);   // shadow follows the posed fingers
    lin *= 1.0 - 0.22 * (1.0 - smoothstep(0.0, 18.0, max(dh, 0.0))) * (1.0 - wa) * (1.0 - killH) * step(0.0, min(min(pM.x, pM.y), min(1920.0 - pM.x, 1080.0 - pM.y))) * step(0.0, min(min(pP.x, pP.y), min(1920.0 - pP.x, 1080.0 - pP.y)));   // contact shadow on the wall
    lin = over(lin, hm);
    lin = over(lin, hp);
    return lin;
}
