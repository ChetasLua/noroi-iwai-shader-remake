// Written by engine/trace.py for shots/c4/p4. Geometry lives in uData (RGBA32F, 1024 x 37).
const vec2 REF_SIZE = vec2(1920.0, 1080.0);
const float CELL = 32.0;
const ivec2 GRID = ivec2(60, 34);
const int POLY0 = 4080;
const int EDGE0 = 10098;
const int SIL_BASE = 37237;
const int NLAYER = 1;
const int NCOL = 12;
const int LAYER_CELL0[NLAYER] = int[NLAYER](0);
const int LAYER_SIL0[NLAYER] = int[NLAYER](0);
const int LAYER_NSIL[NLAYER] = int[NLAYER](0);
const float LAYER_SOFT[NLAYER] = float[NLAYER](0.00);
const float LAYER_OUTLINE[NLAYER] = float[NLAYER](0.00);
const vec3 LAYER_INK[NLAYER] = vec3[NLAYER](vec3(0.045,0.040,0.085));
const vec3 COL[NCOL] = vec3[NCOL](vec3(0.9804,0.9843,0.9882),vec3(0.8902,0.9098,0.9725),vec3(0.7412,0.7569,0.8000),vec3(0.6000,0.6118,0.6510),vec3(0.4627,0.4588,0.5098),vec3(0.8353,0.0902,0.1412),vec3(0.3490,0.3529,0.4039),vec3(0.2392,0.2275,0.2902),vec3(0.1373,0.1333,0.1608),vec3(0.0275,0.0039,0.2510),vec3(0.0235,0.0118,0.1569),vec3(0.0235,0.0275,0.0392));
#define HAS_DIST_L
const int DIST_L[4] = int[4](-1,-1,-1,-1);
const int L_BG = 0;
