// Written by engine/trace.py for shots/f3/p1. Geometry lives in uData (RGBA32F, 1024 x 316).
const vec2 REF_SIZE = vec2(1920.0, 1080.0);
const float CELL = 32.0;
const ivec2 GRID = ivec2(60, 34);
const int POLY0 = 8160;
const int EDGE0 = 60776;
const int SIL_BASE = 321569;
const int NLAYER = 2;
const int NCOL = 26;
const int LAYER_CELL0[NLAYER] = int[NLAYER](0,4080);
const int LAYER_SIL0[NLAYER] = int[NLAYER](0,0);
const int LAYER_NSIL[NLAYER] = int[NLAYER](0,1274);
const float LAYER_SOFT[NLAYER] = float[NLAYER](0.00,0.00);
const float LAYER_OUTLINE[NLAYER] = float[NLAYER](0.00,0.00);
const vec3 LAYER_INK[NLAYER] = vec3[NLAYER](vec3(0.045,0.040,0.085),vec3(0.045,0.040,0.085));
const vec3 COL[NCOL] = vec3[NCOL](vec3(0.9608,0.9176,0.8784),vec3(0.8784,0.8353,0.8000),vec3(0.8000,0.7608,0.7216),vec3(0.7176,0.6784,0.6510),vec3(0.6196,0.5961,0.5647),vec3(0.5412,0.5098,0.4902),vec3(0.9137,0.1137,0.1020),vec3(0.4627,0.4314,0.4118),vec3(0.3765,0.3608,0.3412),vec3(0.7059,0.0863,0.0902),vec3(0.3020,0.2824,0.2667),vec3(0.5529,0.0235,0.0627),vec3(0.2314,0.2157,0.2078),vec3(0.3961,0.0471,0.0627),vec3(0.1686,0.1647,0.1529),vec3(0.2392,0.0510,0.0510),vec3(0.1176,0.1137,0.1098),vec3(0.0863,0.0824,0.0745),vec3(0.0627,0.0588,0.0510),vec3(0.9098,0.8706,0.8314),vec3(0.6510,0.6235,0.6078),vec3(0.5373,0.5176,0.4980),vec3(0.4353,0.4196,0.4078),vec3(0.3333,0.3255,0.3176),vec3(0.2078,0.1961,0.1922),vec3(0.0745,0.0706,0.0627));
const int L_BG = 0;
const int L_DUST = 1;
