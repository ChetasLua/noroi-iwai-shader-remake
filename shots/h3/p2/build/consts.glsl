// Written by engine/trace.py for shots/h3/p2. Geometry lives in uData (RGBA32F, 1024 x 340).
const vec2 REF_SIZE = vec2(1920.0, 1080.0);
const float CELL = 32.0;
const ivec2 GRID = ivec2(60, 34);
const int POLY0 = 12240;
const int EDGE0 = 65968;
const int SIL_BASE = 345313;
const int NLAYER = 3;
const int NCOL = 20;
const int LAYER_CELL0[NLAYER] = int[NLAYER](0,4080,8160);
const int LAYER_SIL0[NLAYER] = int[NLAYER](0,0,2140);
const int LAYER_NSIL[NLAYER] = int[NLAYER](0,2140,340);
const float LAYER_SOFT[NLAYER] = float[NLAYER](0.00,0.00,0.00);
const float LAYER_OUTLINE[NLAYER] = float[NLAYER](0.00,0.00,0.00);
const vec3 LAYER_INK[NLAYER] = vec3[NLAYER](vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085));
const vec3 COL[NCOL] = vec3[NCOL](vec3(0.9843,0.9843,0.9608),vec3(0.9020,0.7608,0.7333),vec3(0.8549,0.5098,0.4706),vec3(0.8941,0.1059,0.0824),vec3(0.5255,0.3451,0.3176),vec3(0.5961,0.0706,0.0510),vec3(0.3059,0.0627,0.0549),vec3(0.0392,0.0078,0.0078),vec3(0.9686,0.8784,0.8627),vec3(0.8667,0.4627,0.4275),vec3(0.8980,0.0863,0.0588),vec3(0.6196,0.0824,0.0588),vec3(0.3294,0.0627,0.0510),vec3(0.0314,0.0118,0.0078),vec3(0.9765,0.9686,0.9529),vec3(0.9216,0.5725,0.5451),vec3(0.8824,0.1333,0.1059),vec3(0.5725,0.0902,0.0706),vec3(0.2902,0.0353,0.0314),vec3(0.0314,0.0118,0.0078));
#define HAS_DIST_L
const int DIST_L[4] = int[4](1,2,-1,-1);
const int L_BG = 0;
const int L_HEART = 1;
const int L_PETALS = 2;
