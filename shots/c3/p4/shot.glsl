// c3 p4: crossed fingers against the light. The hand whips up into frame from the wrist, the two fingers trail
// and snap upright, the thumb locks on the beat (f9) and the light answers; rays turn, motes stream out.
#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.2
const vec2 LC = vec2(960.0, 470.0);
const vec2 WRI = vec2(930.0, 860.0);
const vec2 KN = vec2(900.0, 450.0), F2 = vec2(935.0, 240.0), TJ = vec2(1075.0, 545.0);
vec3 raysAt(vec2 q, float th, float e) {
    float cs = cos(th), sn = sin(th);
    vec2 v = q - LC;
    v = vec2(cs * v.x - sn * v.y, sn * v.x + cs * v.y);
    float kx = abs(v.x) > 1.0 ? ((v.x > 0.0 ? 1916.0 - LC.x : LC.x - 4.0) / abs(v.x)) : 10.0;
    float ky = abs(v.y) > 1.0 ? ((v.y > 0.0 ? 1076.0 - LC.y : LC.y - 4.0) / abs(v.y)) : 10.0;
    return paintLayer(L_BG, LC + v * min(1.0, min(kx, ky)), e).rgb;
}
float fingM(vec2 p) { float w = mix(0.5, 40.0, smoothstep(400.0, 470.0, p.y)); return 1.0 - smoothstep(1055.0 - w, 1055.0 + w, p.x); }   // hard in the gap above the knuckles, soft inside the hand
// the art's rear finger shows only as a sliver right of this line (y 37..200), beside the front finger
float rearM(vec2 p) {
    float xd = p.y < 108.0 ? 963.0 + 0.41 * (p.y - 37.0) : 992.0 - 0.095 * (p.y - 108.0);
    return step(xd, p.x) * step(p.y, 205.0) * step(p.x, 1045.0);
}
float capF(vec2 p, vec2 a, vec2 b, float ra, float rb) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-3), 0.0, 1.0);
    return length(pa - ba * h) - mix(ra, rb, h);
}
vec3 shot(vec2 fragCoord, float t, float f) {
    f += 0.4;      // starts on output frame 68 of the shot = 54.4 shot frames
    float sw = ramp(f, 0.0, 17.0);
    float lockT = snap(f, 6.5, 5.0);                       // the thumb closes: the sign is made
    float beat = step(9.0, f) * exp(-(f - 9.0) / 3.0);
    float lit = smoothstep(5.0, 9.5, f);
    vec2 c = mix(vec2(960.0, 540.0), vec2(960.0, 490.0), sw) + 2.0 * vec2(fbm(vec2(f * 0.1, 1.0), 2), fbm(vec2(f * 0.1, 6.0), 2));
    float vh = mix(1070.0, 860.0, sw) * (1.0 - 0.03 * beat);
    float e;
    vec2 q = camera(fragCoord, c, vh, 0.0, e);
    // two copies of the painted rays turning against each other, faster once the sign locks
    float th = 0.010 * f + 0.012 * max(f - 9.0, 0.0) + 0.02;
    vec3 lin = mix(raysAt(q, th, e), raysAt(q, -0.7 * th - 0.35, e), 0.35);
    vec2 v = q - LC;
    float r = length(v);
    float ang = atan(v.y, v.x + 1e-5);
    lin *= (0.78 + 0.22 * lit) * (1.0 + 0.22 * (valueNoise(vec2(ang * 14.0 + f * 0.12, 3.0)) - 0.5) + 0.25 * beat);
    vec3 white = vec3(1.0);
    vec3 cyan = srgbToLinear(vec3(0.45, 0.95, 1.0));
    float swell = 0.06 + 0.85 * sw * lit + 0.35 * beat;
    lin += mix(cyan, white, 0.6) * swell * exp(-r / (170.0 + 420.0 * sw));
    lin += white * 0.40 * sw * sw * exp(-r / 900.0);
    lin += white * 0.14 * sw * sw * exp(-r / 500.0);                                    // bloom, behind the hand
    // motes streaming out along the rays
    vec2 dir0 = v / max(r, 1.0);
    for (int i = 0; i < 16; i++) {
        float h1 = hash11(float(i) * 1.7 + 2.0), h2 = hash11(float(i) * 9.1 + 3.0);
        float a = 6.2832 * h1;
        float sp = 26.0 + 40.0 * h2 + 30.0 * lit;
        float rr = mod(900.0 * h2 + f * sp, 1000.0) + 80.0;
        vec2 dd = vec2(cos(a), sin(a));
        vec2 pm = v - dd * rr;
        float along = dot(pm, dd), across = dot(pm, vec2(-dd.y, dd.x));
        float streak = exp(-across * across / 9.0) * (1.0 - smoothstep(0.0, 0.9 * sp + 6.0, abs(along)));
        lin += mix(cyan, white, 0.6) * 0.8 * streak * smoothstep(80.0, 260.0, rr) * (1.0 - smoothstep(800.0, 1080.0, rr));
    }

    // ---- hand: up from below; wrist leads, knuckles follow, fingertips last, thumb closes on the beat
    float up = 1.0 - pow(1.0 - clamp(f / 7.0, 0.0, 1.0), 3.0);
    float s = 1.0 + 0.05 * sw + 0.012 * beat;
    vec2 pv = vec2(930.0, 1080.0);
    vec2 p = q - vec2(0.0, (1.0 - up) * 340.0);
    p = pv + (p - pv) / s;
    p = stretch(p, WRI, vec2(1.0, 1.0 + 0.06 * (1.0 - up) - 0.02 * jiggle(f, 6.5, 2.0, 6.0)), smoothstep(860.0, 960.0, p.y));   // sleeve drags, then bunches
    float aW = -0.30 * (1.0 - snap(f, 0.5, 8.0)) + 0.010 * sin(f * 0.45);
    p = turn(p, WRI, aW, 1.0 - 0.6 * smoothstep(880.0, 1080.0, p.y));
    p = turn(p, WRI, 0.10 * (1.0 - snap(f, 3.0, 8.0)) + 0.09 * jiggle(f, 6.5, 2.2, 4.5), smoothstep(880.0, 1000.0, p.y));           // cuff swings on after the stop
    float aK = -0.28 * (1.0 - snap(f, 2.2, 7.5)) + 0.006 * sin(f * 2.9) * lit;
    float aF = -0.22 * (1.0 - snap(f, 3.6, 7.5)) + 0.005 * sin(f * 3.7 + 1.0) * lit;
    float aT = 0.30 * (1.0 - lockT);
    vec2 p0 = p;
    p = mix(p, bend(p, KN, vec2(0.12, -1.0), aK, 130.0), fingM(p));
    p = mix(p, bend(p, F2, vec2(0.10, -1.0), aF, 90.0), fingM(p0));
    float kill = fingM(p0) * smoothstep(1036.0, 1044.0, p.x) * (1.0 - smoothstep(400.0, 440.0, p.y));   // a finger pixel must not pull in the thumb
    vec2 pT = bend(p, TJ, vec2(0.30, -1.0), aT, 70.0);
    float tz = (1.0 - fingM(p0)) * (1.0 - smoothstep(600.0, 680.0, p0.y));
    kill = max(kill, tz * step(pT.x, 1055.0) * (1.0 - smoothstep(400.0, 440.0, pT.y)));     // nor a thumb pixel the fingers
    p = mix(p, pT, tz);
    // ---- the sign is MADE: the second finger starts spread wide (drawn, the art only holds the crossed pose), swings
    // in behind the first over 0.6-4 and tucks into the place of the art's rear finger, which is hidden until then
    float open = step(f, 4.1);                                                             // swapped for the art's own finger the moment it is tucked
    float aX = 0.50 * (1.0 - ramp(f, 0.8, 4.1));
    vec2 fr = vec2(992.0, 400.0);
    vec2 pd = turn(bend(bend(p0, KN, vec2(0.12, -1.0), aK, 130.0), F2, vec2(0.10, -1.0), aF, 90.0), fr, aX, 1.0);   // rides the same knuckle and mid-joint bends as the traced fingers
    float bendT = 0.22 * (1.0 - snap(f, 1.6, 3.4));                                        // its tip trails the swing
    float dfi = capF(pd, fr, vec2(998.0, 88.0), 31.0, 25.0);
    float litS = dfi < 0.0 ? step(pd.x, 1000.0 - 0.02 * (pd.y - 86.0) - 9.0) : 0.0;
    vec3 fcol = mix(vec3(0.337, 0.263, 0.337), vec3(0.47, 0.36, 0.42), litS * (1.0 - smoothstep(330.0, 390.0, pd.y)));
    vec4 dfin = celShape(dfi, fcol, vec3(0.085, 0.05, 0.11), 3.4, e / s);
    float nl = (1.0 - smoothstep(1.0, 2.2, abs(length((pd - vec2(1000.0, 92.0)) * vec2(1.0, 0.75)) - 15.0))) * step(pd.y, 96.0) * step(dfi, -4.0);
    dfin.rgb = mix(dfin.rgb, srgbToLinear(vec3(0.085, 0.05, 0.11)), 0.0 * nl);
    dfin.a *= open * (1.0 - smoothstep(420.0, 470.0, pd.y));
    vec4 h = paintLayer(L_HAND, p, e / s);
    h.a *= (1.0 - kill) * (1.0 - open * rearM(p));
    float d = layerDist(L_HAND, p);
    d = mix(d, min(d, dfi), dfin.a);
    // back-lit: the hand goes to a dark silhouette, its outline becomes the rim of light, and the light eats the edge
    float burn = sw * lit;
    float eat = 7.0 * burn * (0.6 + 0.4 * valueNoise(vec2(ang * 9.0, f * 0.3)));
    float edge = 1.0 - smoothstep(-eat - 1.5, -eat + 1.5, d);
    vec3 hcA = mix(h.rgb, dfin.rgb, dfin.a * (1.0 - h.a));
    float ha = max(h.a, dfin.a);
    float teal = smoothstep(0.02, 0.12, hcA.g - 1.5 * hcA.r);                               // the art's cyan outline
    vec3 hc = mix(hcA, srgbToLinear(vec3(0.085, 0.05, 0.11)), teal);                        // ... is ink until the light comes
    hc *= mix(1.0, 0.42, burn) * mix(vec3(1.0), vec3(0.80, 0.86, 1.10), burn);              // silhouette deepens, cools
    float rimW = mix(9.0, 3.5, burn);
    float rim = smoothstep(-rimW - eat, -eat, d) * (1.0 - smoothstep(1030.0, 1070.0, p.y));
    hc = mix(hc, mix(cyan, white, 0.75) * (0.9 + 0.6 * beat), rim * rim * (0.15 * lit + 0.85 * burn + 0.3 * beat));
    lin = over(lin, vec4(hc, ha * edge));
    lin += white * 0.22 * exp(-max(f - 9.0, 0.0) / 0.9) * step(9.0, f) * exp(-r / 700.0);
    return lin;
}
