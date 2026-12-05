// Written by engine/trace.py for shots/c3/p1. Geometry lives in uData (RGBA32F, 1024 x 49).
const vec2 REF_SIZE = vec2(1920.0, 1080.0);
const float CELL = 32.0;
const ivec2 GRID = ivec2(60, 34);
const int POLY0 = 12240;
const int EDGE0 = 16474;
const int SIL_BASE = 48620;
const int NLAYER = 3;
const int NCOL = 33;
const int LAYER_CELL0[NLAYER] = int[NLAYER](0,4080,8160);
const int LAYER_SIL0[NLAYER] = int[NLAYER](0,0,619);
const int LAYER_NSIL[NLAYER] = int[NLAYER](0,619,466);
const float LAYER_SOFT[NLAYER] = float[NLAYER](3.00,0.00,0.00);
const float LAYER_OUTLINE[NLAYER] = float[NLAYER](0.00,0.00,0.00);
const vec3 LAYER_INK[NLAYER] = vec3[NLAYER](vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085));
const vec3 COL[NCOL] = vec3[NCOL](vec3(0.5804,0.5882,0.6235),vec3(0.6941,0.5490,0.3137),vec3(0.5490,0.5569,0.5922),vec3(0.5255,0.5333,0.5686),vec3(0.5020,0.5098,0.5451),vec3(0.3333,0.3373,0.3765),vec3(0.1412,0.1529,0.1961),vec3(0.0980,0.1059,0.1569),vec3(0.0706,0.0745,0.1255),vec3(0.9608,0.7686,0.6431),vec3(0.5922,0.4431,0.3647),vec3(0.2863,0.2745,0.2902),vec3(0.0627,0.0706,0.0824),vec3(0.9373,0.9412,0.9725),vec3(0.8157,0.8078,0.8824),vec3(0.9686,0.7765,0.6510),vec3(0.8471,0.6824,0.5647),vec3(0.6667,0.6667,0.7059),vec3(0.7608,0.6039,0.4980),vec3(0.6824,0.5255,0.4314),vec3(0.6627,0.5098,0.2706),vec3(0.5137,0.5137,0.5490),vec3(0.6235,0.4510,0.3490),vec3(0.5412,0.4039,0.3255),vec3(0.4471,0.3412,0.2745),vec3(0.3529,0.3569,0.3843),vec3(0.3529,0.2706,0.2235),vec3(0.2706,0.2039,0.1686),vec3(0.1725,0.1882,0.3098),vec3(0.1961,0.1451,0.1176),vec3(0.1216,0.0902,0.0745),vec3(0.0627,0.0706,0.1216),vec3(0.0157,0.0157,0.0157));
#define HAS_DIST_L
const int DIST_L[4] = int[4](1,2,-1,-1);
const int L_BG = 0;
const int L_WOLF = 1;
const int L_HANDS = 2;
