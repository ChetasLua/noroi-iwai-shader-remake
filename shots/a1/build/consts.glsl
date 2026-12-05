// Written by engine/trace.py for shots/a1. Geometry lives in uData (RGBA32F, 1024 x 197).
const vec2 REF_SIZE = vec2(923.0, 2000.0);
const float CELL = 32.0;
const ivec2 GRID = ivec2(29, 63);
const int POLY0 = 7308;
const int EDGE0 = 39074;
const int SIL_BASE = 200120;
const int NLAYER = 2;
const int NCOL = 30;
const int LAYER_CELL0[NLAYER] = int[NLAYER](0,3654);
const int LAYER_SIL0[NLAYER] = int[NLAYER](0,0);
const int LAYER_NSIL[NLAYER] = int[NLAYER](0,745);
const float LAYER_SOFT[NLAYER] = float[NLAYER](1.00,1.60);
const float LAYER_OUTLINE[NLAYER] = float[NLAYER](0.00,0.00);
const vec3 LAYER_INK[NLAYER] = vec3[NLAYER](vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085));
const vec3 COL[NCOL] = vec3[NCOL](vec3(0.9608,0.9804,0.9922),vec3(0.8745,0.8941,0.9059),vec3(0.8157,0.8314,0.8431),vec3(0.7255,0.7569,0.7882),vec3(0.6510,0.6706,0.6902),vec3(0.5804,0.6039,0.6196),vec3(0.5176,0.5373,0.5529),vec3(0.4549,0.4784,0.5020),vec3(0.3882,0.4118,0.4314),vec3(0.3216,0.3412,0.3647),vec3(0.2667,0.2824,0.3137),vec3(0.2235,0.2431,0.2706),vec3(0.1922,0.2039,0.2235),vec3(0.1569,0.1765,0.2078),vec3(0.1333,0.1569,0.1843),vec3(0.1176,0.1333,0.1569),vec3(0.0902,0.1059,0.1333),vec3(0.0706,0.0824,0.1020),vec3(0.0471,0.0588,0.0784),vec3(0.0000,0.0078,0.0235),vec3(0.9843,0.9882,0.9922),vec3(0.9098,0.9137,0.9176),vec3(0.8314,0.8353,0.8392),vec3(0.7451,0.7490,0.7569),vec3(0.6667,0.6706,0.6745),vec3(0.5843,0.5882,0.5922),vec3(0.4902,0.4941,0.5020),vec3(0.4078,0.4118,0.4157),vec3(0.3216,0.3255,0.3333),vec3(0.2275,0.2353,0.2431));
#define HAS_DIST_L
const int DIST_L[4] = int[4](1,-1,-1,-1);
const int L_BG = 0;
const int L_WHEEL = 1;
