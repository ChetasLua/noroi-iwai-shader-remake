// Written by engine/trace.py for shots/a3. Geometry lives in uData (RGBA32F, 1024 x 341).
const vec2 REF_SIZE = vec2(1920.0, 1080.0);
const float CELL = 32.0;
const ivec2 GRID = ivec2(60, 34);
const int POLY0 = 12240;
const int EDGE0 = 60022;
const int SIL_BASE = 344149;
const int NLAYER = 3;
const int NCOL = 8;
const int LAYER_CELL0[NLAYER] = int[NLAYER](0,4080,8160);
const int LAYER_SIL0[NLAYER] = int[NLAYER](0,0,3823);
const int LAYER_NSIL[NLAYER] = int[NLAYER](0,3823,629);
const float LAYER_SOFT[NLAYER] = float[NLAYER](3.00,0.00,0.00);
const float LAYER_OUTLINE[NLAYER] = float[NLAYER](0.00,0.00,0.00);
const vec3 LAYER_INK[NLAYER] = vec3[NLAYER](vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085));
const vec3 COL[NCOL] = vec3[NCOL](vec3(0.9961,0.9961,0.9961),vec3(0.9686,0.9843,0.9882),vec3(0.9686,0.9725,0.9804),vec3(0.9529,0.9569,0.9647),vec3(0.3176,0.3294,0.3255),vec3(0.0353,0.0471,0.0431),vec3(0.3529,0.3569,0.3608),vec3(0.0588,0.0706,0.0667));
#define HAS_DIST_L
const int DIST_L[4] = int[4](1,2,-1,-1);
const int L_BG = 0;
const int L_INK = 1;
const int L_BLOT = 2;
