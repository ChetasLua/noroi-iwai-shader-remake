// b5 p1 (18 f)  Nanami comes to a stop on the wet street (b5a) and brings his watch up. Slow push toward him.
#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.30
//RIG
// The street plate with its lights alive. q is a reference position.
vec3 paintStreet(vec2 q, float e, float t) {
    float canopy = boxMask(q, vec2(830.0, -40.0), vec2(1235.0, 185.0), 50.0);
    // the canopy sways as a mass; one bough (the cluster over the lamp) lifts and drops on its own, later
    vec2 dc = (q - vec2(1085.0, 150.0)) / vec2(95.0, 60.0);
    float bough = exp(-dot(dc, dc));
    vec2 qs = q + canopy * vec2(4.2 * sin(t * 3.4 + q.x * 0.021 + q.y * 0.013), 2.2 * sin(t * 2.6 + q.x * 0.017))
                + bough * vec2(5.0 * sin(t * 5.2 - 0.9), 6.5 * sin(t * 4.1 - 1.6));
    vec3 c0 = paintRef(L_BG, qs, e).rgb;
    vec3 c = c0;
    float ground = smoothstep(700.0, 745.0, q.y) * smoothstep(640.0, 680.0, q.x);
    if (ground > 0.0) {
        // the lamps' reflections on the wet road: rows of the reflection slip sideways and break into bars
        // that travel toward us, the way light lies on moving water
        float row = floor(q.y / 5.0);
        float wob = 6.5 * sin(row * 1.9 + t * 8.0) + 3.5 * sin(q.y * 0.23 - t * 5.3 + q.x * 0.02);
        vec3 c1 = paintRef(L_BG, q + vec2(wob, 0.0), e).rgb;
        c = mix(c0, c1, ground * max(warmth(c0), warmth(c1)));
        float bars = smoothstep(0.15, 0.45, sin(q.y * 0.42 - t * 11.0 + 1.5 * sin(q.x * 0.03 + t * 2.0)));
        vec3 wet = paintRef(L_BG, q + vec2(26.0, 0.0), e).rgb;
        c = mix(c, mix(c * 0.45, min(c, wet), 0.5), ground * warmth(c) * bars * 0.8);
        c *= 1.0 + ground * warmth(c) * (0.30 * sin(t * 6.0 + q.y * 0.09) + 0.12 * sin(t * 11.0 + q.x * 0.05));
    }
    float inWin = (1.0 - smoothstep(575.0, 610.0, q.x)) * (1.0 - smoothstep(900.0, 960.0, q.y));
    c *= 1.0 + inWin * warmth(c0) * (0.22 * sin(t * 7.0) + 0.05 * sin(t * 31.0 + 1.0));
    vec3 lampCol = srgbToLinear(vec3(1.0, 0.80, 0.42));
    vec2 d0 = q - vec2(1030.0, 268.0);
    vec2 d1 = q - vec2(983.0, 497.0);
    vec2 d2 = q - vec2(945.0, 556.0);
    float fl0 = 0.72 + 0.34 * sin(t * 9.0) + 0.10 * sin(t * 37.0);
    float fl1 = 0.72 + 0.34 * sin(t * 8.0 + 2.0);
    float fl2 = 0.72 + 0.34 * sin(t * 10.0 + 4.0);
    c += lampCol * (0.34 * fl0 * exp(-dot(d0, d0) / 5200.0) + 0.26 * fl1 * exp(-dot(d1, d1) / 1150.0) + 0.24 * fl2 * exp(-dot(d2, d2) / 480.0));
    return c;
}

// head: up and ahead while he walks; it tips down to the wrist BEFORE the wrist arrives (f3-8.5), dips a little
// too far and comes back, then nods once more as he reads the dial (chin up = UP * angle)
float nodAt(float f) { return UP * 0.150 * (1.0 - ramp(f, 3.0, 8.5)) - UP * 0.030 * jiggle(f, 8.5, 1.4, 5.5) - UP * 0.022 * bump(f, 13.5, 4.0); }

vec3 shot(vec2 fragCoord, float t, float f) {
    float x = f / 18.0;
    float arr = 1.0 - ramp(f, 0.0, 7.0);                         // 1 = still in his last step
    float land = bump(f, 1.0, 8.0);
    float vh = mix(1040.0, 925.0, x);
    vec2 c = mix(vec2(975.0, 536.0), vec2(1078.0, 508.0), x) + vec2(2.0 * sin(t * 4.1), 1.4 * cos(t * 3.3) + 2.5 * land);
    float e;
    vec2 q = cameraRef(fragCoord, c, vh, e);
    vec3 lin = paintStreet(q, e, t);

    Pose P;
    float up = ramp(f, 1.0, 8.5);                                // the raise
    P.root = vec2(9.0 * arr, 0.0);
    P.scale = (1.0 + 0.030 * x) * (1.0 - 0.012 * arr);          // nearer than the street, and still arriving
    P.drop = 6.5 * land - 2.2 * jiggle(f, 8.0, 1.3, 5.0);       // the last step lands: down fast, back slowly
    P.lean = 0.026 * arr - 0.016 * jiggle(f, 6.0, 1.1, 4.5) + 0.006 * sin(6.2832 * f / 23.0);    // weight keeps shifting in the hold
    P.breath = sin(6.2832 * f / 34.0 + 0.6);
    // whole arm from the shoulder (rigid, keeps its volume), then the elbow; the wrist passes the pose and settles
    P.shR = 0.085 * (1.0 - ramp(f, 0.0, 7.5)) - 0.045 * jiggle(f, 7.8, 1.6, 5.5);
    P.elR = -0.44 * (1.0 - up) + 0.045 * jiggle(f, 8.3, 1.7, 5.5);
    P.wrR = -0.24 * (1.0 - ramp(f, 3.5, 10.5)) + 0.12 * jiggle(f, 10.0, 2.2, 6.0);   // the hand drags, then flicks the cuff clear
    P.shrug = 9.0 * bump(f, 1.5, 10.0) + 2.5 * ramp(f, 3.0, 8.0) - 2.0 * jiggle(f, 11.5, 1.5, 5.0);   // shoulder rises with the elbow, settles after
    P.twist = 0.55 * ramp(f, 2.0, 9.0) + 0.16 * jiggle(f, 9.0, 1.2, 4.5);                          // chest turns to the wrist
    P.shade = 1.0; P.hang = 0.0; P.hangA = 0.0;
    P.shL = 0.055 * jiggle(f, 2.0, 1.25, 3.2) - 0.020 * arr - 0.012 * ramp(f, 2.0, 9.0);          // bag arm: thrown forward by the stop
    P.elL = 0.075 * jiggle(f, 3.0, 1.25, 3.2);
    P.bag = -0.09 * (1.0 - ramp(f, 0.0, 5.0)) + 0.26 * jiggle(f, 4.2, 1.15, 2.6);                 // the bag a beat later, wider, slow to die
    P.nod = nodAt(f);
    P.look = vec2(-5.0, -7.0) * (1.0 - ramp(f, 2.0, 7.0));       // the eyes and face go first
    P.brow = 2.2 * (1.0 - ramp(f, 3.0, 8.0)) - 1.4 * bump(f, 12.5, 5.0);     // brows come down onto the dial, knit as he reads
    P.smile = 0.0;
    P.hairA = 1.6 * (nodAt(f - 2.5) - nodAt(f)) + 0.012 * sin(t * 5.3) + 0.03 * land;
    P.hairB = 1.3 * (nodAt(f - 3.5) - nodAt(f)) + 0.010 * sin(t * 4.1 + 2.0) - 0.02 * bump(f, 2.0, 9.0);
    P.tie = 0.022 * jiggle(f, 6.0, 1.6, 5.0) + 0.010 * jiggle(f, 2.0, 1.3, 4.0);
    vec2 ph; float ha;
    return figure(lin, q, e, P, ph, ha);
}
