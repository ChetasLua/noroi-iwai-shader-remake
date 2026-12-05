// Written by engine/trace.py for shots/g4/p1. Geometry lives in uData (RGBA32F, 1024 x 245).
const vec2 REF_SIZE = vec2(1920.0, 1080.0);
const float CELL = 32.0;
const ivec2 GRID = ivec2(60, 34);
const int POLY0 = 12240;
const int EDGE0 = 47398;
const int SIL_BASE = 247399;
const int NLAYER = 3;
const int NCOL = 10;
const int LAYER_CELL0[NLAYER] = int[NLAYER](0,4080,8160);
const int LAYER_SIL0[NLAYER] = int[NLAYER](0,0,2350);
const int LAYER_NSIL[NLAYER] = int[NLAYER](0,2350,1074);
const float LAYER_SOFT[NLAYER] = float[NLAYER](3.00,0.00,0.00);
const float LAYER_OUTLINE[NLAYER] = float[NLAYER](0.00,0.00,0.00);
const vec3 LAYER_INK[NLAYER] = vec3[NLAYER](vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085));
const vec3 COL[NCOL] = vec3[NCOL](vec3(0.9961,0.9961,0.9961),vec3(0.9843,0.9882,0.9922),vec3(0.9647,0.9686,0.9765),vec3(0.9529,0.9569,0.9647),vec3(0.9255,0.9412,0.9451),vec3(0.4471,0.4588,0.4627),vec3(0.0353,0.0471,0.0431),vec3(0.9255,0.9412,0.9451),vec3(0.4510,0.4627,0.4667),vec3(0.0353,0.0471,0.0431));
#define HAS_DIST_L
const int DIST_L[4] = int[4](1,2,-1,-1);
const int L_BG = 0;
const int L_ANI = 1;
const int L_KUCHI = 2;
