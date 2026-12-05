// g4 p1  呪 on white paper, 27 frames, cuts to p2 (祝). Two elements with their own physics:
//   兄 (L_ANI): heavy, throbs on the beats (0, 9, 18) like a slow heart, swelling from its base; calms after 18.
//   口 (L_KUCHI): lighter and faster, shivers, is shoved left by the big throb at 18 and comes apart: the ink
//   erodes from its edges inward (left side first) and the eroded ink lifts off the paper as flecks.
// The camera pulls back all the way so that 兄 sits where the 兄 of 祝 sits on the first frame of p2.

#define SHOT_GRAIN 0.0
#define SHOT_VIGNETTE 0.0

const vec2 KC = vec2(545.0, 480.0);        // centre of 口
const vec2 AB = vec2(1175.0, 1040.0);      // base of 兄

float thump(float f, float a) {            // a heartbeat: hit, then a softer second hit
    float g = f - a, h = g - 2.6;
    return (g >= 0.0 ? exp(-g / 1.5) : 0.0) + (h >= 0.0 ? 0.55 * exp(-h / 1.8) : 0.0);
}
float heart(float f) { return 0.45 * thump(f, 0.0) + 0.8 * thump(f, 9.0) + 1.25 * thump(f, 18.0); }

float thresh(float f) { return -62.0 + 192.0 * pow(clamp((f - 8.0) / 18.3, 0.0, 1.0), 2.2); }
float born(float v) { return 8.0 + 18.3 * pow(clamp((v + 62.0) / 192.0, 0.0, 1.0), 1.0 / 2.2); }
// how deep in the ink a point of 口 is (px), made ragged, biased so the left goes first
float kval(vec2 p) {
    return -layerDist(L_KUCHI, p) + 26.0 * fbm(p * 0.011, 3) + 9.0 * fbm(p * 0.05 + 3.0, 2)
         + 0.05 * (p.x - 560.0) + 0.03 * (p.y - 470.0);
}
vec2 lift(float age) { return vec2(-2.5, -6.0) * age + vec2(-0.28, -0.5) * age * age; }

vec3 shot(vec2 fragCoord, float t, float f) {
    float hK = heart(f), hA = heart(f - 0.9);
    // ---- camera: pull back to the framing of p2's first frame; each throb punches in a little ----
    // The end framing is registered on the 兄 of p2's first frame (mask match: a3 = 1.19 * g4 + (-256, -108)),
    // so at the cut the surviving half of the kanji keeps its place, size and roll on the same paper.
    float u = clamp(f / 26.4, 0.0, 1.0), uu = u * (0.6 + 0.4 * u);
    float settle = 1.0 - ramp(f, 21.0, 26.4);
    float vh = mix(1080.0, 1266.2, uu) - 13.0 * hK * settle;
    float e;
    vec2 c = mix(vec2(960.0, 541.0), vec2(886.4, 536.8), uu)
           + settle * vec2(3.0 * sin(f * 0.21), 2.0 * sin(f * 0.16 + 1.0) + 3.0 * hK * cos(f * 2.2));
    vec2 q = camera(fragCoord, c, vh, 0.0035 * sin(f * 0.12) * settle + 0.0025 * (1.0 - settle), e);

    // ---- paper (its mirror continues beyond the sheet) ----
    // splatter beads baked in the paper quiver like wet beads and are pushed outward by each throb
    vec2 qs = q - normalize(q - vec2(1100.0, 600.0) + 1e-3) * 5.0 * heart(f - 1.2) * exp(-length(q - vec2(1100.0, 600.0)) / 900.0)
            - (0.8 + 2.2 * hK) * vec2(fbm(q * 0.02 + vec2(f * 0.23, 0.0), 2), fbm(q * 0.02 + vec2(5.0, -f * 0.19), 2));
    vec2 qb = REF_SIZE - abs(mod(qs, 2.0 * REF_SIZE) - REF_SIZE);
    qb = clamp(qb, vec2(0.5), REF_SIZE - 0.5);
    vec3 lin = paintLayer(L_BG, qb, e).rgb;
    lin *= 1.0 + 0.028 * (valueNoise(q * 0.9) - 0.5) + 0.010 * (valueNoise(q * 0.02 + f * 0.05) - 0.5);
    lin *= 1.0 - 0.035 * hK * exp(-length(q - vec2(960.0, 540.0)) / 700.0);        // the sheet dips under each throb

    // ---- 兄: swells from its base on the beat, edges bristle, then calms ----
    float calm = 1.0 - 0.85 * ramp(f, 20.0, 27.0);
    vec2 pA = AB + (q - AB) / (1.0 + 0.011 * hA);
    pA += (1.0 + 3.8 * hA) * calm * vec2(fbm(q * 0.013 + vec2(0.0, f * 0.09), 2), fbm(q * 0.013 + vec2(31.7, -f * 0.09), 2));
    // the two tails flex late (follow-through of the throb) and spring back on their own clocks
    float hT = heart(f - 2.5), hU = heart(f - 3.4);
    pA = sway(pA, vec2(930.0, 640.0), 560.0, (-0.055 * hT + 0.010 * sin(f * 0.37)) * calm, ellipseMask(pA, vec2(660.0, 860.0), vec2(380.0, 240.0), 90.0));
    pA = sway(pA, vec2(1570.0, 890.0), 330.0, (0.085 * hU - 0.014 * sin(f * 0.29 + 1.0)) * calm, ellipseMask(pA, vec2(1480.0, 730.0), vec2(170.0, 230.0), 60.0));
    vec4 ani = paintLayer(L_ANI, pA, e);
    float streak = 0.5 + 0.5 * valueNoise(vec2((q.x + q.y) * 0.02, (q.x - q.y) * 0.22));
    ani.rgb += srgbToLinear(vec3(0.24, 0.26, 0.32)) * streak * (0.10 + 0.22 * hA);   // wet sheen, flares with the throb
    lin = over(lin, ani);

    // ---- 口: shivers, is shoved by the throb at 18, erodes ----
    float g18 = max(f - 18.0, 0.0);
    float shove = 9.0 * (1.0 - exp(-g18 / 2.2)) + 5.0 * exp(-g18 / 1.6) * sin(g18 * 2.0);
    float aK = 1.4 + 3.2 * hK + 5.0 * ramp(f, 11.0, 26.0);
    vec2 pK = KC + (q - KC) / (1.0 + 0.02 * hK);
    pK.x += shove;
    pK += aK * vec2(fbm(q * 0.03 + vec2(f * 0.31, 0.0), 2), fbm(q * 0.03 + vec2(9.0, f * 0.27), 2));
    vec4 ku = paintLayer(L_KUCHI, pK, e);
    float th = thresh(f);
    float vK = kval(pK);
    float solid = smoothstep(0.0, 5.0, vK - th);
    float rim = 1.0 - smoothstep(0.0, 16.0, vK - th);                                // the edge being eaten runs grey
    vec3 kcol = mix(ku.rgb, srgbToLinear(vec3(0.42, 0.43, 0.47)), 0.75 * rim * ramp(f, 9.0, 13.0));
    kcol += srgbToLinear(vec3(0.24, 0.26, 0.32)) * streak * (0.10 + 0.25 * hK);
    lin = mix(lin, lin * 0.90, ku.a * (1.0 - solid) * (1.0 - ramp(f, 21.0, 26.5)));  // a stain where ink was, drying off
    lin = over(lin, vec4(kcol, ku.a * solid));

    // ---- the eroded ink lifts off as flecks (each is born where and when the erosion passes it) ----
    if (f > 9.0 && q.x > 60.0 && q.x < 900.0 && q.y > -260.0 && q.y < 900.0) {
        float fl = 0.0;
        for (int i = 0; i < 22; i++) {
            float a = 0.25 + 0.5 * float(i);
            vec2 cell = floor((q - lift(a) + vec2(shove, 0.0)) / 20.0);
            vec3 h = hash32(cell);
            vec2 c0 = (cell + 0.25 + 0.5 * h.xy) * 20.0;
            if (layerDist(L_KUCHI, c0) > -1.0 || h.z < 0.25) continue;
            float age = f - born(kval(c0));
            float life = 5.0 + 5.5 * fract(h.z * 7.3);
            if (age <= 0.0 || age >= life) continue;
            vec2 pos = c0 - vec2(shove, 0.0) + lift(age) + 5.0 * age / life * vec2(sin(age * 0.9 + h.x * 6.3), cos(age * 0.7 + h.y * 6.3));
            float r = (2.0 + 3.2 * h.x) * (1.0 - age / life);
            vec2 dq = q - pos;
            vec2 dir = normalize(vec2(-2.5, -6.0) + vec2(-0.56, -1.0) * age);
            dq -= dir * clamp(dot(dq, dir), -1.6 * r, 0.0);                           // a short tail behind the fleck
            fl = max(fl, (1.0 - smoothstep(r - 0.5 * e - 0.5, r + 0.5 * e + 0.5, length(dq))) * (0.55 + 0.45 * (1.0 - age / life)));
        }
        lin = mix(lin, srgbToLinear(vec3(0.07, 0.07, 0.08)), fl);
    }
    return lin;
}
