// c1  The veil comes down over Shibuya. No hero figure: the cast is the veil, the crowd on the crossing, the
// screens and windows, the trees, the hanging signal and one car. See RIG.md for who does what on which frame.
// Beats: a quarter of the city dies on f36, 45, 54, 63; from f66 the red signal is the only light.

#define SHOT_GRAIN 0.018
#define SHOT_VIGNETTE 0.30

const vec2 LAMP = vec2(1626.0, 925.6);
const float LAMP_R = 36.0;

const int NBOX = 20;
const vec4 BOX[NBOX] = vec4[NBOX](
    vec4(1681.0,170.0,1920.0,441.0), vec4(1687.0,442.0,1920.0,629.0), vec4(31.0,115.0,197.0,375.0), vec4(980.0,426.0,1176.0,563.0),
    vec4(35.0,462.0,205.0,623.0), vec4(0.0,699.0,199.0,815.0), vec4(977.0,280.0,1169.0,392.0), vec4(697.0,552.0,810.0,635.0),
    vec4(675.0,417.0,776.0,500.0), vec4(1609.0,475.0,1645.0,658.0), vec4(990.0,602.0,1168.0,640.0), vec4(1345.0,545.0,1423.0,636.0),
    vec4(1609.0,330.0,1650.0,469.0), vec4(217.0,560.0,250.0,699.0), vec4(541.0,405.0,619.0,468.0), vec4(217.0,412.0,250.0,550.0),
    vec4(577.0,498.0,643.0,574.0), vec4(577.0,582.0,635.0,653.0), vec4(660.0,552.0,683.0,699.0), vec4(1356.0,430.0,1419.0,480.0));

// walk / stripe field on the carriageway and the table of walkers
// <gen>  (written by make_parts.py)
const int FNX = 25; const int FNY = 9; const float FY0 = 780.0;
const vec3 FIELD[225] = vec3[225](
vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.04), vec3(1.00,0.00,0.11), vec3(1.00,0.00,0.18), vec3(1.00,0.00,0.21), vec3(1.00,0.00,0.19), vec3(1.00,0.00,0.06), vec3(1.00,0.00,0.04), vec3(1.00,0.00,0.04), vec3(1.00,0.00,0.04), vec3(1.00,0.00,0.05), vec3(1.00,0.00,0.09), vec3(1.00,0.00,0.14), vec3(1.00,0.00,0.17), vec3(1.00,0.00,0.09), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00),
vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.05), vec3(0.69,-0.73,0.33), vec3(0.56,-0.83,0.57), vec3(0.57,-0.82,0.73), vec3(0.42,-0.91,0.77), vec3(0.31,-0.95,0.73), vec3(0.12,-0.99,0.39), vec3(0.04,-1.00,0.32), vec3(0.03,-1.00,0.32), vec3(0.04,1.00,0.32), vec3(0.42,0.91,0.39), vec3(0.79,0.61,0.53), vec3(0.84,0.54,0.64), vec3(1.00,0.00,0.61), vec3(1.00,0.00,0.25), vec3(1.00,0.00,0.01), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00),
vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.17), vec3(0.71,-0.70,0.92), vec3(0.60,-0.80,1.00), vec3(0.53,-0.85,1.00), vec3(0.38,-0.92,1.00), vec3(0.26,-0.97,1.00), vec3(0.04,-1.00,0.99), vec3(0.03,-1.00,0.94), vec3(0.01,-1.00,0.94), vec3(0.05,1.00,0.94), vec3(0.43,0.90,1.00), vec3(0.72,0.69,1.00), vec3(0.80,0.60,1.00), vec3(1.00,0.00,0.68), vec3(1.00,0.00,0.16), vec3(1.00,0.00,0.01), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00),
vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.25), vec3(0.68,-0.74,1.00), vec3(0.60,-0.80,1.00), vec3(0.51,-0.86,1.00), vec3(1.00,0.00,1.00), vec3(0.24,0.97,1.00), vec3(0.07,1.00,1.00), vec3(0.03,1.00,1.00), vec3(0.06,1.00,1.00), vec3(0.11,0.99,1.00), vec3(0.42,0.91,1.00), vec3(0.68,0.73,1.00), vec3(0.78,0.63,1.00), vec3(0.88,0.48,0.38), vec3(1.00,0.00,0.03), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00),
vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.25), vec3(0.00,-1.00,1.00), vec3(1.00,0.00,1.00), vec3(0.34,0.94,1.00), vec3(0.55,0.83,1.00), vec3(0.44,0.90,1.00), vec3(0.26,0.96,1.00), vec3(0.20,0.98,1.00), vec3(0.22,0.97,1.00), vec3(0.36,0.93,1.00), vec3(0.36,0.93,1.00), vec3(0.53,0.85,1.00), vec3(0.92,0.39,1.00), vec3(0.89,0.45,0.27), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00),
vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.21), vec3(0.31,0.95,1.00), vec3(0.39,0.92,1.00), vec3(0.42,0.91,1.00), vec3(0.48,0.88,1.00), vec3(0.46,0.89,1.00), vec3(0.41,0.91,1.00), vec3(0.26,0.97,1.00), vec3(0.30,0.95,1.00), vec3(0.41,0.91,1.00), vec3(0.41,0.91,1.00), vec3(0.40,0.92,1.00), vec3(0.99,0.11,1.00), vec3(1.00,0.00,0.36), vec3(1.00,0.00,0.01), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00),
vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.17), vec3(0.31,0.95,1.00), vec3(0.37,0.93,1.00), vec3(0.42,0.91,1.00), vec3(0.51,0.86,1.00), vec3(0.50,0.87,1.00), vec3(0.49,0.87,1.00), vec3(0.28,0.96,1.00), vec3(0.34,0.94,1.00), vec3(0.43,0.90,1.00), vec3(0.50,0.87,1.00), vec3(0.48,0.88,1.00), vec3(0.58,0.81,1.00), vec3(0.32,0.95,0.73), vec3(1.00,0.00,0.04), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00),
vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.15), vec3(0.36,0.93,1.00), vec3(0.34,0.94,1.00), vec3(0.44,0.90,1.00), vec3(0.53,0.85,1.00), vec3(0.54,0.84,1.00), vec3(0.97,0.23,1.00), vec3(1.00,0.08,1.00), vec3(0.33,0.95,1.00), vec3(0.44,0.90,1.00), vec3(0.49,0.87,1.00), vec3(0.53,0.85,1.00), vec3(0.61,0.79,1.00), vec3(0.68,0.74,1.00), vec3(1.00,0.00,0.06), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00),
vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.14), vec3(0.45,0.89,1.00), vec3(0.27,0.96,1.00), vec3(0.46,0.89,1.00), vec3(0.55,0.84,1.00), vec3(0.56,0.83,1.00), vec3(1.00,-0.02,1.00), vec3(1.00,-0.01,1.00), vec3(0.26,0.97,1.00), vec3(0.43,0.90,1.00), vec3(0.50,0.87,1.00), vec3(0.56,0.83,1.00), vec3(0.63,0.78,1.00), vec3(0.79,0.61,1.00), vec3(1.00,0.00,0.06), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00), vec3(1.00,0.00,0.00));
const int NBLOB = 127;
const vec4 BLOB[127] = vec4[127](
vec4(762.5,814.5,2014.5,4.5), vec4(694.0,821.5,2005.0,9.5), vec4(781.5,821.5,3007.5,12.5), vec4(805.5,821.5,3010.5,12.5), vec4(1489.0,825.0,3004.0,12.0), vec4(1382.5,828.5,4.5,10.5),
vec4(581.5,831.0,1001.5,9.0), vec4(1321.5,832.5,4.5,8.5), vec4(634.5,828.0,2005.5,14.0), vec4(563.0,832.5,2005.0,10.5), vec4(1312.0,832.5,2004.0,10.5), vec4(1238.0,839.0,2005.0,9.0),
vec4(1162.0,844.0,2004.0,5.0), vec4(1175.5,844.5,3004.5,7.5), vec4(1093.0,845.5,3020.0,6.5), vec4(1459.0,833.5,1008.0,20.5), vec4(1432.5,834.5,1007.5,21.5), vec4(777.0,849.5,1003.0,6.5),
vec4(523.5,844.0,1004.5,14.0), vec4(502.0,845.5,1011.0,12.5), vec4(1290.5,842.0,1012.5,18.0), vec4(477.5,849.0,6.5,11.0), vec4(867.0,853.5,3004.0,8.5), vec4(1397.0,847.0,2004.0,19.0),
vec4(1243.5,856.0,1005.5,10.0), vec4(909.5,854.0,14.5,15.0), vec4(1351.5,844.0,3024.5,26.0), vec4(1264.5,848.5,3010.5,21.5), vec4(662.5,843.0,15.5,30.0), vec4(1414.0,845.5,3009.0,30.5),
vec4(1376.0,860.0,2010.0,18.0), vec4(499.5,868.0,3003.5,10.0), vec4(1018.5,859.5,3030.5,20.5), vec4(752.5,858.5,1006.5,23.5), vec4(544.0,854.0,9.0,29.0), vec4(777.5,878.5,3.5,5.5),
vec4(1162.0,879.5,3.0,4.5), vec4(945.5,863.0,1011.5,22.0), vec4(1146.5,862.5,1006.5,23.5), vec4(590.5,883.0,3.5,4.0), vec4(1067.0,867.0,7.0,22.0), vec4(1206.5,866.0,8.5,25.0),
vec4(1128.5,881.5,4.5,10.5), vec4(764.5,890.0,3003.5,4.0), vec4(845.5,874.0,2007.5,24.0), vec4(1375.0,891.5,3008.0,7.5), vec4(738.5,896.5,3003.5,4.5), vec4(968.5,870.5,3010.5,31.5),
vec4(609.0,859.5,2013.0,44.5), vec4(1240.0,889.0,2009.0,16.0), vec4(687.5,868.0,1012.5,39.0), vec4(791.0,883.5,2008.0,25.5), vec4(432.5,883.5,3006.5,26.5), vec4(1079.5,907.0,2003.5,5.0),
vec4(631.5,879.5,7.5,33.5), vec4(1359.5,907.5,1005.5,13.5), vec4(454.5,893.5,7.5,28.5), vec4(720.5,867.0,23.5,56.0), vec4(1012.0,889.0,22.0,35.0), vec4(802.5,915.0,4.5,12.0),
vec4(1027.0,921.0,2005.0,7.0), vec4(429.5,923.0,3003.5,6.0), vec4(557.0,924.5,2004.0,5.5), vec4(1393.0,899.5,1008.0,31.5), vec4(1081.0,924.0,1004.0,9.0), vec4(1142.5,924.5,4.5,8.5),
vec4(515.5,902.0,9.5,33.0), vec4(441.5,931.0,1003.5,5.0), vec4(1055.5,912.5,2009.5,28.5), vec4(478.5,911.5,3011.5,31.5), vec4(1272.5,907.5,14.5,36.5), vec4(1369.0,927.5,15.0,16.5),
vec4(745.5,925.0,1016.5,23.0), vec4(979.0,930.5,1008.0,27.5), vec4(568.5,948.5,2003.5,9.5), vec4(432.5,954.5,3003.5,9.5), vec4(1350.0,959.5,3004.0,5.5), vec4(1330.0,934.5,1008.0,31.5),
vec4(1028.0,952.0,1013.0,20.0), vec4(935.5,925.0,2033.5,49.0), vec4(511.5,958.5,2007.5,17.5), vec4(822.5,949.5,2015.5,29.5), vec4(1298.5,951.5,1010.5,29.5), vec4(441.0,966.5,8.0,15.5),
vec4(531.0,954.5,3009.0,28.5), vec4(1315.5,965.0,6.5,19.0), vec4(729.5,965.5,2009.5,19.5), vec4(1229.0,952.0,8.0,36.0), vec4(660.0,978.5,1006.0,10.5), vec4(462.5,963.5,1009.5,28.5),
vec4(1204.5,966.0,1009.5,32.0), vec4(1224.5,996.5,1004.5,3.5), vec4(1089.0,959.0,3019.0,43.0), vec4(875.5,940.5,25.5,65.5), vec4(595.0,929.0,1031.0,80.0), vec4(1399.0,975.5,3008.0,38.5),
vec4(486.5,985.0,2010.5,31.0), vec4(753.5,987.0,1010.5,30.0), vec4(966.0,1009.0,3005.0,8.0), vec4(567.0,980.0,20.0,38.0), vec4(526.0,1003.5,1010.0,18.5), vec4(938.5,986.0,10.5,38.0),
vec4(1158.0,1020.0,3004.0,7.0), vec4(780.0,965.5,3015.0,63.5), vec4(875.5,1019.0,2005.5,12.0), vec4(1161.0,970.0,2027.0,73.0), vec4(918.0,1013.5,3010.0,32.5), vec4(1223.0,1029.0,2010.0,26.0),
vec4(669.5,969.5,3048.5,88.5), vec4(1337.5,1016.0,3018.5,42.0), vec4(1377.0,1009.0,13.0,50.0), vec4(730.5,1029.5,10.5,34.5), vec4(625.0,1038.5,11.0,25.5), vec4(927.0,1062.0,2007.0,4.0),
vec4(956.5,1052.0,21.5,18.0), vec4(897.5,1042.5,1011.5,33.5), vec4(1462.0,1039.0,1009.0,38.0), vec4(1159.5,1058.0,1011.5,20.0), vec4(1106.0,991.5,23.0,88.5), vec4(1044.5,1013.5,2018.5,66.5),
vec4(1298.0,1031.5,2017.0,48.5), vec4(807.5,1039.5,1019.5,40.5), vec4(1414.0,1040.5,14.0,39.5), vec4(1438.0,1040.5,3014.0,39.5), vec4(666.5,1049.0,11.5,31.0), vec4(1265.0,1057.0,1011.0,23.0),
vec4(854.5,1060.0,13.5,20.0));
const vec4 BPAR[127] = vec4[127](
vec4(-0.425,0.905,0.94,0.300), vec4(-0.522,0.853,1.02,0.775), vec4(0.697,-0.717,1.03,0.778), vec4(0.698,-0.716,1.23,0.939), vec4(0.990,0.144,0.92,0.476), vec4(0.796,0.605,0.84,0.659),
vec4(-0.584,0.812,1.24,0.428), vec4(0.830,0.558,1.24,0.761), vec4(-0.506,0.862,1.03,0.055), vec4(0.794,-0.608,1.25,0.942), vec4(-0.949,-0.316,1.15,0.132), vec4(0.862,0.508,0.85,0.782),
vec4(-0.429,-0.903,1.07,0.797), vec4(-0.400,-0.916,0.85,0.877), vec4(-0.253,-0.968,1.01,0.719), vec4(-0.809,-0.588,1.15,0.808), vec4(-0.894,-0.449,0.77,0.282), vec4(-0.651,0.759,0.75,0.362),
vec4(-0.597,0.803,0.76,0.525), vec4(-0.859,0.511,0.83,0.331), vec4(0.803,0.596,1.35,0.242), vec4(0.594,-0.804,1.31,0.459), vec4(0.295,0.955,1.12,0.873), vec4(-0.985,-0.173,0.92,0.121),
vec4(-0.594,-0.804,1.15,0.071), vec4(-0.534,-0.845,0.86,0.521), vec4(-0.866,-0.500,1.19,0.160), vec4(-0.898,-0.441,0.98,0.206), vec4(0.815,-0.579,0.81,0.369), vec4(-0.960,-0.281,0.92,0.502),
vec4(-0.744,-0.668,1.14,0.596), vec4(-0.850,0.527,1.20,0.946), vec4(-0.429,-0.903,1.15,0.712), vec4(-0.495,0.869,1.33,0.955), vec4(0.691,-0.723,0.77,0.989), vec4(0.269,0.963,1.21,0.188),
vec4(-0.705,-0.709,1.11,0.092), vec4(-0.262,-0.965,1.02,0.105), vec4(0.492,0.871,1.13,0.242), vec4(-0.790,0.613,1.25,0.581), vec4(0.604,0.797,1.13,0.259), vec4(-0.547,-0.837,1.29,0.835),
vec4(0.737,0.676,0.94,0.754), vec4(-0.470,-0.883,1.29,0.057), vec4(-0.512,-0.859,0.77,0.754), vec4(0.868,0.497,1.11,0.337), vec4(-0.229,-0.973,0.78,0.733), vec4(-0.569,-0.823,1.28,0.327),
vec4(0.698,-0.716,0.95,0.060), vec4(0.847,0.532,0.99,0.160), vec4(0.556,0.831,0.85,0.778), vec4(0.756,0.655,1.07,0.043), vec4(-0.777,0.630,1.19,0.524), vec4(-0.721,-0.693,0.84,0.161),
vec4(-0.642,-0.767,1.32,0.091), vec4(-0.867,-0.499,0.88,0.763), vec4(-0.652,0.758,0.75,0.999), vec4(-0.802,-0.597,1.07,0.892), vec4(0.361,0.932,0.99,0.834), vec4(0.464,0.886,1.18,0.098),
vec4(-0.638,-0.770,1.05,0.833), vec4(0.565,0.825,0.97,0.775), vec4(-0.639,-0.769,0.81,0.212), vec4(-0.733,-0.680,1.29,0.524), vec4(0.767,0.642,0.78,0.827), vec4(0.824,0.567,0.85,0.343),
vec4(-0.247,-0.969,1.14,0.741), vec4(0.677,0.736,1.30,0.155), vec4(-0.539,-0.842,1.19,0.028), vec4(0.525,0.851,1.19,0.108), vec4(-0.620,-0.785,1.23,0.497), vec4(0.945,0.327,1.23,0.699),
vec4(-0.469,-0.883,0.89,0.147), vec4(-0.539,-0.842,0.96,0.460), vec4(-0.712,-0.702,1.03,0.276), vec4(0.613,0.790,0.86,0.637), vec4(-0.768,-0.640,1.03,0.970), vec4(0.854,0.521,1.25,0.361),
vec4(0.324,0.946,1.05,0.715), vec4(0.607,0.795,0.91,0.927), vec4(-0.593,-0.805,1.01,0.895), vec4(-0.560,-0.829,0.96,0.376), vec4(-0.544,-0.839,1.28,0.858), vec4(-0.734,-0.679,1.09,0.802),
vec4(0.392,0.920,0.92,0.192), vec4(0.778,0.628,1.14,0.108), vec4(0.657,0.754,1.30,0.944), vec4(0.526,0.850,0.78,0.916), vec4(-0.782,-0.623,1.03,0.955), vec4(-0.569,-0.822,0.97,0.905),
vec4(-0.569,-0.823,0.90,0.372), vec4(0.829,0.559,0.88,0.575), vec4(0.428,0.904,0.81,0.207), vec4(0.705,0.710,0.98,0.252), vec4(-0.724,-0.690,1.27,0.697), vec4(0.837,0.547,1.06,0.526),
vec4(-0.690,-0.724,1.34,0.784), vec4(-0.590,-0.808,1.05,0.367), vec4(-0.774,-0.634,0.79,0.234), vec4(0.498,0.867,1.17,0.079), vec4(-0.776,-0.630,0.81,0.101), vec4(0.365,0.931,0.87,0.254),
vec4(0.485,0.874,0.97,0.467), vec4(0.825,0.565,1.19,0.515), vec4(-0.546,-0.838,1.11,0.990), vec4(-0.841,-0.541,1.13,0.338), vec4(-0.410,-0.912,1.04,0.903), vec4(0.895,0.446,0.83,0.379),
vec4(-0.713,-0.701,0.77,0.317), vec4(0.830,0.557,1.30,0.584), vec4(0.612,0.791,0.98,0.117), vec4(-0.693,-0.721,0.76,0.981), vec4(0.446,0.895,1.12,0.669), vec4(-0.437,-0.899,1.10,0.227),
vec4(0.739,0.674,0.89,0.030), vec4(0.759,0.651,0.92,0.863), vec4(0.742,0.670,1.29,0.074), vec4(0.832,0.555,1.29,0.078), vec4(-0.554,-0.832,0.83,0.110), vec4(-0.733,-0.680,1.30,0.436),
vec4(-0.886,-0.463,0.75,0.028), vec4(0.776,0.631,0.90,0.380), vec4(0.922,0.388,0.99,0.162), vec4(-0.811,-0.585,0.93,0.124), vec4(-0.578,-0.816,1.32,0.405), vec4(0.866,0.500,1.19,0.881),
vec4(0.873,0.487,1.27,0.305));
// </gen>

vec3 fieldAt(vec2 q) {
    float u = clamp(q.x / 1920.0 * float(FNX - 1), 0.0, float(FNX - 1) - 0.001);
    float v = clamp((q.y - FY0) / (1080.0 - FY0) * float(FNY - 1), 0.0, float(FNY - 1) - 0.001);
    int i = int(u); int j = int(v);
    float a = fract(u); float b = fract(v);
    return mix(mix(FIELD[j * FNX + i], FIELD[j * FNX + i + 1], a), mix(FIELD[(j + 1) * FNX + i], FIELD[(j + 1) * FNX + i + 1], a), b);
}


// ---- the road on the crossing: rigid paint. Baked shadows of the walkers are lifted off it (each walker casts a new
// one from its own posed body), and the holes where walkers were drawn are filled with clean stripe or asphalt paint.
const vec3 RD_A = vec3(62.0, 75.0, 118.0), RD_S = vec3(208.0, 208.0, 227.0);
const vec3 RD_SA = vec3(32.0, 44.0, 74.0), RD_SS = vec3(97.0, 106.0, 144.0), RD_SS2 = vec3(150.0, 152.0, 182.0);
const vec2 LS = vec2(-0.87, 0.49);        // the direction a walker's shadow falls on the road (from the art)

bool onRoad(vec2 p) {
    if (p.y < 806.0) return false;
    float xl = 425.0 + (p.y - 848.0) * (15.0 / 232.0) - 20.0;
    float xr = 1560.0 - (p.y - 822.0) * (90.0 / 258.0) + 20.0;
    return p.x > xl && p.x < xr;
}
// distance (ref px, + outside) to the nearest walker as drawn (the four crowd layers are the four distance layers)
float crowdDist(vec2 p) {
    vec4 d = texture(uDist, vec2(p.x, REF_SIZE.y - p.y) / REF_SIZE);
    return (min(min(d.r, d.g), min(d.b, d.a)) - 0.5) * 128.0;
}
// is this road pixel inside the baked shadow of a walker? (a walker stands up-right of its shadow)
bool inBakedShadow(vec2 p) {
    float s = 1.0;
    for (int k = 0; k < 24; k++) {                                       // march up-right toward the walker
        float d = crowdDist(p - LS * s);
        if (d < 2.5) return true;
        s += max(d - 1.5, 3.0);
        if (s > 135.0) break;
    }
    return false;
}
vec3 srgb255(vec3 lin) { return linearToSrgb(max(lin, 0.0)) * 255.0; }
vec3 cleanRoad(vec3 lin) {
    vec3 s = srgb255(lin);
    float dS = min(distance(s, RD_S), min(distance(s, RD_SS), distance(s, RD_SS2)));
    float dA = min(distance(s, RD_A), distance(s, RD_SA));
    return srgbToLinear((dS < dA ? RD_S : RD_A) / 255.0);
}
float segDist3(vec3 p, vec3 a, vec3 b) { vec3 ab = b - a; return length(p - a - ab * clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0)); }
float roadLineDist(vec3 s) {
    return min(min(segDist3(s, RD_SA, RD_A), segDist3(s, RD_A, RD_SS)), min(segDist3(s, RD_SS, RD_SS2), segDist3(s, RD_SS2, RD_S)));
}
float stripeness(vec3 s) {           // +1 stripe paint (lit or in shadow), -1 asphalt (lit or in shadow)
    float dS = min(distance(s, RD_S), min(distance(s, RD_SS), distance(s, RD_SS2)));
    float dA = min(distance(s, RD_A), distance(s, RD_SA));
    return clamp((dA - dS) / 30.0, -1.0, 1.0);
}
// Repaint one road pixel clean: vote along the local stripe direction among plate samples that are road paint, not
// a walker hole and not a walker's ink ring. Lit stripe or lit asphalt comes out; walker shadows are cast again later.
vec3 roadVote(vec2 p) {
    vec3 fd = fieldAt(p);
    vec2 sd0 = vec2(-fd.y, fd.x);
    float conf = smoothstep(0.3, 0.7, fd.z);                             // where the zebra direction is unknown, look all round
    float v = 0.0, wsum = 0.0;
    for (int k = 0; k < 12; k++) {
        float r = k == 0 ? 0.0 : 1.5 + 2.2 * float(k) + 0.35 * float(k * k);
        vec2 sd = normalize(mix(rot2(2.39996 * float(k)) * vec2(1.0, 0.0), sd0, conf) + vec2(1e-4, 0.0));
        for (int side = 0; side < 2; side++) {
            if (k == 0 && side == 1) continue;
            vec2 ps = p + (side == 0 ? r : -r) * sd;
            vec4 a = paintLayer(L_PLATE, ps, 1.0);
            if (a.a < 0.98 || crowdDist(ps) < 3.0) continue;
            vec3 sc = srgb255(a.rgb);
            if (roadLineDist(sc) > 20.0) continue;
            float w = 1.0 / (1.0 + 0.08 * r);
            v += w * stripeness(sc); wsum += w;
        }
        if (wsum > 3.0) break;
    }
    if (wsum < 0.01) return srgbToLinear(RD_A / 255.0);
    float m = smoothstep(-0.25, 0.25, v / wsum);
    return mix(srgbToLinear(RD_A / 255.0), srgbToLinear(RD_S / 255.0), m);
}

// The static city. On the road, walker holes, the ink rings walkers left in the plate and the baked walker shadows
// are all repainted by roadVote (rigid, independent of the camera). Elsewhere the holes are filled along the stripes.
vec3 basePaint(vec2 p, float e) {
    vec4 pl = paintLayer(L_PLATE, p, e);
    if (onRoad(p)) {
        bool redo = pl.a < 0.999 || crowdDist(p) < 3.0;
        if (!redo) {
            vec3 s = srgb255(pl.rgb);
            redo = roadLineDist(s) < 20.0 && distance(s, RD_S) > 10.0 && distance(s, RD_A) > 8.0 && inBakedShadow(p);
        }
        return redo ? roadVote(p) : pl.rgb;
    }
    if (pl.a > 0.999) return pl.rgb;
    vec4 bk = paintLayer(L_BACK, p, e);
    vec3 under = mix(paintLayer(L_BG, p, e).rgb, bk.rgb, bk.a);
    if (p.y > 790.0 && bk.a < 0.5) {
        vec2 g = fieldAt(p).xy;
        vec2 sd = vec2(-g.y, g.x);
        for (int k = 0; k < 10; k++) {
            float r = 3.0 + 3.5 * float(k) + 0.5 * float(k * k);
            vec4 a = paintLayer(L_PLATE, p + r * sd, 1.0), b = paintLayer(L_PLATE, p - r * sd, 1.0);
            float wa = step(0.98, a.a), wb = step(0.98, b.a);
            if (wa + wb > 0.5) { under = (a.rgb * wa + b.rgb * wb) / (wa + wb); break; }
        }
    }
    return mix(under, pl.rgb, pl.a);
}

float sp(float x) { return 0.5 * (x + sqrt(x * x + 2.0)); }            // soft max(x, 0)
float spd(float x) { return 0.5 * (1.0 + x / sqrt(x * x + 2.0)); }       // its derivative: a soft step
float kickAt(float f, float b, float tau) { float x = f - b; return x > 0.0 ? (x / tau) * exp(1.0 - x / tau) : 0.0; }   // 0 -> 1 at tau -> 0

// frame on which the light at reference x dies (quarters follow the building blocks)
float deathFrame(float x) {
    if (x < 470.0) return 36.0;
    if (x < 940.0) return 54.0;
    if (x < 1295.0) return 63.0;
    return 45.0;
}
float quarterCentre(float dF) { return dF < 40.0 ? 235.0 : (dF < 50.0 ? 1607.0 : (dF < 60.0 ? 705.0 : 1117.0)); }
float quarterHalf(float dF) { return dF < 40.0 ? 235.0 : (dF < 50.0 ? 313.0 : (dF < 60.0 ? 235.0 : 178.0)); }
// the same, feathered: what a person standing at x feels
float deathSoft(float x, float fw) {
    return mix(mix(36.0, 54.0, smoothstep(470.0 - fw, 470.0 + fw, x)),
               mix(63.0, 45.0, smoothstep(1295.0 - fw, 1295.0 + fw, x)), smoothstep(940.0 - fw, 940.0 + fw, x));
}

int screenBox(vec2 q) {
    for (int i = 0; i < NBOX; i++) {
        vec4 b = BOX[i];
        if (q.x > b.x - 3.0 && q.x < b.z + 3.0 && q.y > b.y - 3.0 && q.y < b.w + 3.0) return i;
    }
    return -1;
}
// when a non-screen light (window, lamp, lit wall) at q goes out: 3 frames of failing, the block pops at dF, the
// rest ripple out from the block's centre over 5 frames (2.4 for the last block, so the city is dark by f66)
float windowDeath(vec2 q, float dF) {
    vec2 wc = floor(q / vec2(27.0, 21.0));
    float hw = hash12(wc + 3.0);
    float rip = clamp(abs(q.x - quarterCentre(dF)) / quarterHalf(dF), 0.0, 1.0);
    return dF + 0.4 + (dF > 60.0 ? 2.2 : 5.0) * (0.7 * rip + 0.3 * hw);
}

// ---- the crowd. Every blob of the four crowd layers is one walker (or a tight group) with its own heading, pace,
// step, twos and temper. Singles: the traced body rides rigid above the hips, the legs are DRAWN (thigh, shin, shoe,
// knee IK) and scissor with planted contacts. Groups slide as one silhouette; tiny fragments stay put.
float Hy(float y) { return clamp(22.0 + (y - 825.0) * 0.25, 18.0, 80.0); }   // a person's height at this depth

struct Walker {
    vec4 B; int gi; int kind; int ty;
    vec2 dir; vec2 feet; vec2 F;
    float H, pace, cad, stepLen, vel, mvS, duck, still, lag, h1, h2, h3, fa, t2, dur2, bob, stride, sgn;
};

Walker walker(int j, float f) {
    Walker w;
    vec4 B = BLOB[j];
    float gi = floor(B.z / 1000.0);
    B.z -= 1000.0 * gi;
    w.B = B; w.gi = int(gi);
    vec4 P = BPAR[j];
    float s0 = P.w;
    w.h1 = fract(s0 * 7.13); w.h2 = fract(s0 * 13.7); w.h3 = fract(s0 * 29.3);
    w.ty = int(min(s0 * 4.0, 3.0));
    w.feet = vec2(B.x, B.y + B.w);
    w.kind = (B.w < 6.0 && B.z < 6.0) ? 0 : ((B.z < 0.6 * B.w && 2.0 * B.w < 1.3 * Hy(w.feet.y) && B.w > 6.0) ? 2 : 1);
    float Hd = Hy(w.feet.y);
    w.H = w.kind == 2 ? 2.0 * B.w : Hd;
    float fo = step(0.5, w.h1);
    float fa = 2.0 * floor((f + fo) / 2.0) - fo;                        // drawn on twos, each on their own twos
    w.fa = fa;
    float td = deathSoft(B.x, 70.0);
    // temper: 0 slows and stares, then stops; 1 head down, notices late, stops dead; 2 hurries, then bolts and
    // pulls up; 3 backs away, then runs back the way they came
    float v0 = 1.0, v1 = 0.4, v2 = 0.0, dur2 = 1.0;
    if (w.ty == 1) { v0 = 1.15; v1 = 1.1; }
    if (w.ty == 2) { v0 = 0.85; v1 = 1.7; v2 = 2.4; dur2 = 5.0 + 3.0 * w.h3; }
    if (w.ty == 3) { v0 = 1.25; v1 = -0.6; v2 = -2.0; dur2 = 6.0 + 4.0 * w.h3; }
    w.lag = 0.5 + 5.0 * w.h1 + (w.ty == 1 ? 2.5 : 0.0);
    w.stepLen = mix(10.5, 14.0, w.h2);
    float t1 = 36.0 + w.lag, t2 = max(td, 36.0) + w.lag;
    w.t2 = t2; w.dur2 = dur2;
    float a1 = sp(fa - t1), a2 = sp(fa - t2), a3 = sp(fa - t2 - dur2);
    float S = v0 * (fa - a1) + v1 * (a1 - a2) + v2 * (a2 - a3);
    float g1 = spd(fa - t1), g2 = spd(fa - t2), g3 = spd(fa - t2 - dur2);
    w.vel = v0 * (1.0 - g1) + v1 * (g1 - g2) + v2 * (g2 - g3);
    w.sgn = w.vel < 0.0 ? -1.0 : 1.0;
    w.cad = (fa - a1) + (a1 - a2) * abs(v1) / v0 + (a2 - a3) * abs(v2) / v0 + w.stepLen * 2.0 * w.h3;
    w.pace = w.kind == 0 ? 0.0 : P.z * 0.032 * Hd;
    w.dir = P.xy;
    w.mvS = w.kind == 0 ? 0.0 : smoothstep(0.0, 0.3, abs(w.vel));
    w.stride = w.pace * v0 * w.stepLen;
    w.F = w.feet + w.dir * (w.pace * S);
    float duck = 0.0;
    for (int k = 0; k < 4; k++) duck += kickAt(fa, 36.0 + 9.0 * float(k) + 0.6 * w.lag, 1.7) * (0.7 + 0.25 * float(k));
    w.duck = duck;
    w.still = 1.0 - w.mvS;
    float u = fract(w.cad / w.stepLen);
    w.bob = -0.022 * w.H * sin(3.14159 * u) * w.mvS + 0.006 * w.H * (1.0 - smoothstep(0.0, 0.18, u)) * w.mvS;   // up at passing, dip at contact
    return w;
}

// the legs of a single walker: hips (riding the posed body), feet (planted in stance, lifted and swung in swing)
void legPose(Walker w, float lean, out vec2 hip0, out vec2 hip1, out vec2 ft0, out vec2 ft1, out float lift0, out float lift1) {
    float H = w.H;
    float sy = 1.0 - 0.10 * w.duck;
    vec2 side = normalize(vec2(-w.dir.y, w.dir.x)) * vec2(1.0, 0.35);
    vec2 hipC = w.F + vec2(lean * 0.45 * H, -0.45 * H * sy + w.bob);
    hip0 = hipC + side * 0.05 * H;
    hip1 = hipC - side * 0.05 * H;
    float st = w.stride * w.mvS;
    float lifts[2]; vec2 fts[2];
    for (int i = 0; i < 2; i++) {
        float ui = fract(w.cad / (2.0 * w.stepLen) + 0.5 * float(i));
        float off, lift;
        if (ui < 0.5) { off = st * (0.5 - 2.0 * ui); lift = 0.0; }
        else {
            float s2 = (ui - 0.5) * 2.0;
            float ez = s2 * s2 * (3.0 - 2.0 * s2);
            off = st * (-0.5 + ez);
            lift = 0.045 * H * sin(3.14159 * s2) * w.mvS;
        }
        fts[i] = w.F + w.dir * off * w.sgn + (i == 0 ? 1.0 : -1.0) * side * 0.045 * H;
        lifts[i] = lift;
    }
    ft0 = fts[0] - vec2(0.0, lifts[0]); ft1 = fts[1] - vec2(0.0, lifts[1]);
    lift0 = lifts[0]; lift1 = lifts[1];
}
vec2 kneeIK(vec2 hip, vec2 foot, float L, vec2 fwd) {
    vec2 d = foot - hip;
    float len = max(length(d), 1e-3);
    float h = sqrt(max(0.25 * L * L - 0.25 * len * len, 0.0));
    vec2 n = vec2(-d.y, d.x) / len;
    if (dot(n, fwd) < 0.0) n = -n;
    return hip + 0.5 * d + n * h;
}
// cel paint from a signed distance, in linear colour: flat fill and a thin ink line on the inside of the edge
vec4 celLin(float d, vec3 fill, vec3 ink, float inkW, float e) {
    float cov = fillAA(d, e);
    float line = fillAA(abs(d + 0.5 * inkW) - 0.5 * inkW, e);
    return vec4(mix(fill, ink, line), cov);
}
vec4 overA(vec4 dst, vec4 src) { return vec4(mix(dst.rgb, src.rgb, src.a), src.a + dst.a * (1.0 - src.a)); }

vec4 drawLegs(Walker w, vec2 q, float lean, vec3 tc, float e) {
    vec2 hip0, hip1, ft0, ft1; float l0, l1;
    legPose(w, lean, hip0, hip1, ft0, ft1, l0, l1);
    float H = w.H, L = 0.465 * H;
    vec2 fwd = w.dir * w.sgn + vec2(0.0, 0.001);
    float inkW = max(0.7, 0.026 * H);
    vec3 ink = tc * 0.22;
    vec3 shoe = tc * 0.32 + vec3(0.004);
    vec4 acc = vec4(tc, 0.0);
    for (int pass = 0; pass < 2; pass++) {
        // the leg whose foot is higher on screen is the far one: drawn first and a little darker
        bool firstIs0 = ft0.y < ft1.y;
        bool use0 = (pass == 0) == firstIs0;
        vec2 hp = use0 ? hip0 : hip1, ft = use0 ? ft0 : ft1;
        vec2 kn = kneeIK(hp, ft, L, fwd);
        float dT = sdSegment(q, hp, kn) - 0.062 * H;
        float dS = sdSegment(q, kn, ft + vec2(0.0, -0.025 * H)) - 0.044 * H;
        float dl = smin(dT, dS, 0.02 * H);
        float k = pass == 0 ? 0.8 : 1.0;
        acc = overA(acc, celLin(dl, tc * k, ink, inkW, e));
        vec2 sc = ft + vec2(0.0, -0.012 * H) + fwd * 0.016 * H;
        vec2 r = vec2(0.05, 0.028) * H;
        float ds = (length((q - sc) / r) - 1.0) * min(r.x, r.y);
        acc = overA(acc, celLin(ds, shoe * k, ink * 0.6, inkW, e));
    }
    float dp = sdSegment(q, hip0, hip1) - 0.068 * H;                    // the seat of the trousers, under the hem
    acc = overA(acc, celLin(dp, tc, ink, inkW * 0.6, e));
    return acc;
}

// each walker's shadow on the road, cast from its posed body; one clean dark shape that travels with the feet
float walkerShadow(vec2 q, float f, float e) {
    float sh = 0.0;
    for (int j = 0; j < NBLOB; j++) {
        Walker w = walker(j, f);
        if (w.kind == 0) continue;
        float Ls = 1.25 * w.H;
        if (sdSegment(q, w.F, w.F + LS * Ls) > 0.4 * w.H + 3.0) continue;
        float d;
        if (w.kind == 2) {
            vec2 hip0, hip1, ft0, ft1; float l0, l1;
            float lean = w.dir.x * 0.05 * w.sgn * w.mvS;
            legPose(w, lean, hip0, hip1, ft0, ft1, l0, l1);
            vec2 g0 = ft0 + vec2(0.0, l0) + LS * l0 / w.H * Ls, g1 = ft1 + vec2(0.0, l1) + LS * l1 / w.H * Ls;
            vec2 side = normalize(vec2(-w.dir.y, w.dir.x)) * vec2(1.0, 0.35) * 0.05 * w.H;
            vec2 hs0 = w.F + side + LS * 0.47 * Ls, hs1 = w.F - side + LS * 0.47 * Ls;
            float dLeg = min(sdSegment(q, g0, hs0), sdSegment(q, g1, hs1)) - 0.04 * w.H;
            float dBody = sdSegment(q, w.F + LS * 0.5 * Ls, w.F + LS * 0.84 * Ls) - 0.095 * w.H;
            float dHead = length(q - (w.F + LS * 0.94 * Ls)) - 0.065 * w.H;
            d = smin(smin(dLeg, dBody, 0.03 * w.H), dHead, 0.02 * w.H);
        } else {
            d = sdSegment(q, w.F + LS * 0.08 * Ls, w.F + LS * 0.9 * Ls) - min(0.45 * w.B.z, 0.16 * w.H);
        }
        sh = max(sh, fillAA(d, e));
        if (sh > 0.999) break;
    }
    return sh;
}

vec3 crowd(vec3 lin, vec2 q, float f, float e, vec3 cAmb) {
    for (int j = 0; j < NBLOB; j++) {
        Walker w = walker(j, f);
        vec4 B = w.B;
        vec2 Dg = w.F - w.feet;
        vec2 p0 = q - Dg;
        if (abs(p0.x - B.x) > B.z + 0.4 * w.H + 3.0 || abs(p0.y - B.y) > B.w + 0.15 * w.H + 3.0) continue;
        float ph = 3.14159 * w.cad / w.stepLen;
        float lean = w.dir.x * 0.05 * w.sgn * w.mvS;
        // the rigid body: bob, weight from foot to foot, lean, the duck on each blackout (squash about the soles)
        vec2 p = p0 - vec2(0.012 * w.H * sin(ph) * w.mvS, w.bob);
        float up = w.feet.y - p.y;
        p.x -= lean * up;
        float sy = (1.0 - 0.10 * w.duck) * (1.0 + 0.035 * w.still * smoothstep(w.t2 + w.dur2, w.t2 + w.dur2 + 6.0, w.fa));
        p.y = w.feet.y - up / sy;
        float hrel = clamp((w.feet.y - p.y) / (2.0 * B.w), 0.0, 1.0);
        // heads whip toward the quarter that died (eyes and head lead, ~2 frames after the duck), hold, come back
        float headW = smoothstep(0.74, 0.88, hrel);
        if (headW > 0.0) {
            vec2 hd = vec2(0.0);
            for (int k = 0; k < 4; k++) {
                float cq = k == 0 ? 235.0 : (k == 1 ? 1600.0 : (k == 2 ? 705.0 : 1117.0));
                float lk = kickAt(w.fa, 36.0 + 9.0 * float(k) + 0.6 * w.lag + 1.8, 3.5 + 2.0 * w.h2) * (0.8 + 0.12 * float(k));
                hd += lk * vec2(sign(cq - B.x) * 0.9, -0.45);
            }
            hd += (w.ty == 0 ? 1.0 : 0.4) * w.still * smoothstep(w.t2 + w.dur2, w.t2 + w.dur2 + 7.0, w.fa) * vec2(0.25 * sin(w.fa * 0.11 + 6.0 * w.h1), -1.0);
            p -= (w.H / 55.0) * hd * headW;
        }
        bool inBox = abs(p.x - B.x) <= B.z + 2.6 && abs(p.y - B.y) <= B.w + 2.6;
        vec4 c = inBox ? paintLayer(L_CROWD0 + w.gi, p, e) : vec4(0.0);
        if (w.kind == 2) {
            // the traced legs are hidden under a curved hem that tilts with the hips; drawn legs walk underneath
            float xr = clamp((p.x - B.x) / max(B.z, 1.0), -1.0, 1.0);
            float cut = 0.42 * w.H + 0.035 * w.H * (1.0 - xr * xr) + 0.03 * w.H * xr * sin(ph) * w.mvS;
            c.a *= smoothstep(cut - 0.8, cut + 0.8, w.feet.y - p.y);
            vec2 hipC = w.F + vec2(lean * 0.45 * w.H, -0.45 * w.H + w.bob);
            if (length((q - hipC) * vec2(1.0, 0.75)) < 0.62 * w.H) {
                // trouser colour from the traced figure itself
                vec3 tc = srgbToLinear(vec3(0.16, 0.17, 0.27));
                vec2 s1 = vec2(B.x, w.feet.y - 0.40 * w.H), s2 = vec2(B.x - 0.08 * w.H, w.feet.y - 0.30 * w.H), s3 = vec2(B.x + 0.08 * w.H, w.feet.y - 0.30 * w.H);
                vec4 c1 = paintLayer(L_CROWD0 + w.gi, s1, 1.0);
                if (c1.a > 0.5) tc = c1.rgb;
                else {
                    vec4 c2 = paintLayer(L_CROWD0 + w.gi, s2, 1.0);
                    if (c2.a > 0.5) tc = c2.rgb;
                    else { vec4 c3 = paintLayer(L_CROWD0 + w.gi, s3, 1.0); if (c3.a > 0.5) tc = c3.rgb; }
                }
                vec4 lg = drawLegs(w, q, lean, tc, e);
                lin = over(lin, vec4(lg.rgb * cAmb, lg.a));
            }
        }
        lin = over(lin, vec4(c.rgb * cAmb, c.a));
    }
    return lin;
}

// ---- the cars on the left road: they drive toward the lens, growing, and brake when their block goes dark ----
const int NCAR = 7;
const vec4 CAR[7] = vec4[7](vec4(410.0, 679.0, 429.0, 689.0), vec4(436.0, 685.0, 452.0, 695.0), vec4(389.0, 694.0, 421.0, 715.0),
                            vec4(434.0, 702.0, 474.0, 724.0), vec4(486.0, 731.0, 540.0, 763.0), vec4(417.0, 761.0, 478.0, 798.0),
                            vec4(537.0, 761.0, 600.0, 798.0));
const vec2 CARDIR[7] = vec2[7](vec2(0.80, 0.60), vec2(0.82, 0.57), vec2(0.75, 0.66), vec2(0.80, 0.60), vec2(0.82, 0.57), vec2(0.72, 0.69), vec2(0.85, 0.53));
float carTravel(int i, float f) {
    vec4 b = CAR[i];
    float W = b.z - b.x;
    float tb = deathFrame(0.5 * (b.x + b.z)) + 1.0 + 1.5 * hash11(float(i) + 3.0);
    float v = 0.012 * W * (0.85 + 0.3 * hash11(float(i) + 7.0));
    return v * (f - sp(f - tb));
}
float carMask(vec2 p, vec4 b) {
    vec2 c = 0.5 * (b.xy + b.zw), hs = 0.5 * (b.zw - b.xy);
    float r = 0.3 * hs.y;
    vec2 d = abs(p - c) - (hs - r);
    float sd = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r;
    return 1.0 - smoothstep(-0.7, 0.7, sd);
}

// ---- the veil: thick ink. The whole curtain comes down (ease-in, lobes bulging at their own rate, tongues fattening);
// fat drips hang from the drawn tongue tips, swell, neck, break and fall.
const int NTIP = 12;
const vec3 TIP[12] = vec3[12](vec3(267.0, 340.0, 9.0), vec3(444.0, 482.0, 12.0), vec3(500.0, 325.0, 7.0), vec3(714.0, 416.0, 15.0),
                              vec3(789.0, 243.0, 7.0), vec3(868.0, 474.0, 14.0), vec3(1002.0, 288.0, 8.0), vec3(1180.0, 264.0, 8.0),
                              vec3(1389.0, 379.0, 11.0), vec3(1553.0, 453.0, 8.0), vec3(1694.0, 240.0, 12.0), vec3(1802.0, 131.0, 11.0));
float veilDrop(float x, float f) {
    float u = clamp(f / 71.0, 0.0, 1.0);
    float base = 280.0 * (0.3 * u + 0.7 * u * u);
    for (int k = 0; k < 4; k++) base += 8.0 * (1.0 - exp(-max(f - 36.0 - 9.0 * float(k), 0.0) / 2.0));   // it lurches on every blackout
    float lobe = valueNoise(vec2(x / 150.0, 1.7));
    return base * (0.72 + 0.56 * lobe + 0.10 * sin(f * 0.09 + x * 0.011) * u);
}
float veilStretch(float f) { return 1.0 + 0.22 * clamp(f / 71.0, 0.0, 1.0); }

float dripDist(vec2 q, float f) {
    float d = 1e3;
    float s = veilStretch(f);
    for (int i = 0; i < NTIP; i++) {
        vec3 T = TIP[i];
        if (abs(q.x - T.x) > 60.0) continue;
        vec3 r = hash32(vec2(float(i), 17.0));
        float per = 26.0 + 14.0 * r.x;
        float cyc = (f + r.y * per) / per;
        float x = fract(cyc);
        float tau = x * per;
        float w0 = 0.5 * T.z + 1.5;
        float Lmax = 40.0 + 50.0 * r.z;
        vec2 root = vec2(T.x, T.y * s + veilDrop(T.x, f) - 6.0);
        // grows with ease-in, recoils when the last drop lets go, the bead swells and the neck pinches
        float len = max(4.0 + (Lmax - 4.0) * pow(x, 1.7) + 0.45 * Lmax * exp(-tau / 1.6) * cos(tau * 1.3), 2.0);
        float rb = w0 * (0.9 + 0.7 * x);
        float nk = 1.0 - 0.7 * smoothstep(0.78, 1.0, x);
        float t = clamp((q.y - root.y) / len, 0.0, 1.0);
        float cx = T.x + 1.2 * sin(q.y * 0.05 + float(i));
        float dBody = length(vec2(q.x - cx, q.y - (root.y + t * len))) - mix(w0 * 1.15, w0 * 0.55 * nk, t);
        vec2 bc = vec2(T.x, root.y + len + 0.6 * rb);
        float dBead = (length((q - bc) / vec2(1.0, 1.15)) - rb);
        d = min(d, smin(dBody, dBead, mix(1.0, 4.0, nk)));
        // the drops that let go: fall with ease-in, long while fast (volume kept), a thread snaps in 3 frames
        float rbE = w0 * 1.6 * 0.9;
        for (int k = 1; k <= 2; k++) {
            float tk = tau + float(k - 1) * per;
            float yb = root.y + Lmax + 0.6 * rbE;
            float y = yb + 14.0 * tk + 6.0 * tk * tk;                     // ease-in fall, out of frame in ~8 frames
            if (y > 1250.0) continue;
            float vy = 14.0 + 12.0 * tk;
            float lt = mix(0.4 * rbE, min(0.5 * vy, 70.0), smoothstep(0.0, 1.5, tk));   // tail = its own speed
            float rh = rbE * mix(1.0, 0.8, smoothstep(0.0, 2.0, tk));
            vec2 dc = vec2(T.x + 0.4 * tk * (r.y - 0.5), y);
            float tt = clamp((q.y - (dc.y - lt)) / lt, 0.0, 1.0);
            float dDrop = length(vec2(q.x - dc.x, q.y - (dc.y - lt + tt * lt))) - rh * pow(tt, 0.7);
            d = min(d, dDrop);
            if (k == 1 && tk < 2.0) d = min(d, sdSegment(q, vec2(T.x, root.y + len), dc) - w0 * 0.35 * (1.0 - tk / 2.0));
        }
    }
    return d;
}

float inkCover(vec2 q, float f, float t, float e) {
    float u = clamp(f / 71.0, 0.0, 1.0);
    float drop = veilDrop(q.x, f);
    float yy = (q.y - drop) / veilStretch(f);
    if (yy < 20.0) return 1.0;
    float lobe = valueNoise(vec2(q.x / 150.0, 1.7));
    float dx = min(1.0 + 5.0 * u * (0.6 + lobe), 6.5);                  // the tongues fatten as the weight comes down
    float cov = paintLayer(L_INK, vec2(q.x, yy), e).a;
    for (int k = 1; k <= 3; k++) {                                       // dilate in steps finer than a thin tongue
        if (cov > 0.999 || yy > 520.0) break;
        float o = dx * float(k) / 3.0;
        cov = max(cov, paintLayer(L_INK, vec2(clamp(q.x - o, 0.5, REF_SIZE.x - 0.5), yy), e).a);
        cov = max(cov, paintLayer(L_INK, vec2(clamp(q.x + o, 0.5, REF_SIZE.x - 0.5), yy), e).a);
    }
    if (cov > 0.999) return 1.0;
    float d = dripDist(q, f);
    return max(cov, 1.0 - smoothstep(-e, e, d));
}

vec3 shot(vec2 fragCoord, float t, float f) {
    // ---- camera: hand-held push toward the signal; it drops with the veil and takes a kick on each blackout ----
    float u = ramp(f, 0.0, 71.0);
    float kick = 0.0, shake = 0.0, gust = 0.0, thud = 0.0;
    for (int i = 0; i < 4; i++) {
        float b = 36.0 + 9.0 * float(i);
        float k = 0.7 + 0.2 * float(i);
        if (f >= b) { kick += exp(-(f - b) / 2.2); shake += exp(-(f - b) / 1.6); }
        gust += k * kickAt(f, b + 1.0, 2.5);
        thud += k * jiggle(f, b, 2.6, 3.4);
    }
    float viewH = mix(1040.0, 850.0, u) * (1.0 - 0.014 * kick);
    vec2 center = mix(vec2(960.0, 540.0), vec2(1092.0, 600.0), u);
    center += shake * 4.0 * (vec2(hash12(vec2(floor(f * 1.25), 1.0)), hash12(vec2(floor(f * 1.25), 2.0))) - 0.5);
    center += vec2(6.0 * fbm(vec2(t * 0.55, 1.3), 2), 4.0 * fbm(vec2(3.1, t * 0.5), 2)) * smoothstep(0.0, 12.0, f);
    float roll = 0.005 * sin(t * 0.9) * smoothstep(18.0, 50.0, f) + 0.0025 * fbm(vec2(t * 0.7, 8.0), 2);
    float e;
    vec2 q = camera(fragCoord, center, viewH, roll, e);
    q = clamp(q, vec2(0.5), REF_SIZE - 0.5);

    // ---- the near car bottom-left: rolls on toward the lens, stands on the brake when the first block dies ----
    vec2 qc = q;
    {
        vec2 head = normalize(vec2(-0.89, 0.45));
        float roll_ = 0.62 * (f - sp(f - 37.0)) + 3.0 * (1.0 - exp(-max(f - 37.0, 0.0) / 3.0));    // travel, then the skid
        float dip = 2.2 * jiggle(f, 37.0, 2.2, 4.0);
        qc = slide(q, vec2(325.0, 1032.0), vec2(150.0, 82.0), head * (roll_ - 16.0) + vec2(0.0, dip));
    }

    vec3 bgc = basePaint(qc, e);
    vec4 li = paintLayer(L_LIGHTS, qc, e);

    // ---- traffic on the left road: each car leaves its spot (road shows) and drives down its lane, rigid ----
    if (q.x > 360.0 && q.x < 640.0 && q.y > 660.0 && q.y < 830.0) {
        for (int i = 0; i < NCAR; i++) {
            float vac = carMask(q, CAR[i]);
            if (vac > 0.0) {
                vec3 rc = srgbToLinear((i < 2 || i == 2 || i == 3 ? vec3(64.0, 76.0, 114.0) : vec3(54.0, 68.0, 108.0)) / 255.0);
                bgc = mix(bgc, rc, vac);
                li *= 1.0 - vac;
            }
        }
        for (int i = 0; i < NCAR; i++) {
            vec4 b = CAR[i];
            vec2 c0 = 0.5 * (b.xy + b.zw);
            float tr = carTravel(i, f);
            vec2 c = c0 + CARDIR[i] * tr;
            float sc = 1.0 + 0.0065 * CARDIR[i].y * tr;
            vec2 src = c0 + (q - c) / sc;
            float m = carMask(src, b);
            if (m > 0.0) {
                bgc = mix(bgc, basePaint(src, e), m);
                li = mix(li, paintLayer(L_LIGHTS, src, e), m);
            }
        }
    }

    // ---- blackout state of this quarter ----
    float dF = deathFrame(q.x);
    float nDead = step(36.0, f) + step(45.0, f) + step(54.0, f) + step(63.0, f);
    float preQ = smoothstep(dF - 4.0, dF - 1.0, f) * (1.0 - step(dF, f));
    float allOut = smoothstep(64.5, 65.8, f);                            // from f66 nothing but the signal

    // ambient paint: night falls on the dead quarter (it pops at dF), the rest dims a little each time; before a
    // block goes its light on the street stutters (the edge between quarters is feathered: no ruler line)
    float fw = mix(45.0, 150.0, smoothstep(640.0, 820.0, q.y));
    float sx0 = smoothstep(470.0 - fw, 470.0 + fw, q.x), sx1 = smoothstep(940.0 - fw, 940.0 + fw, q.x), sx2 = smoothstep(1295.0 - fw, 1295.0 + fw, q.x);
    float aDead = mix(mix(step(36.0, f), step(54.0, f), sx0), mix(step(63.0, f), step(45.0, f), sx2), sx1);
    float aAfter = mix(mix(exp(-max(f - 36.0, 0.0) / 1.3), exp(-max(f - 54.0, 0.0) / 1.3), sx0),
                       mix(exp(-max(f - 63.0, 0.0) / 1.3), exp(-max(f - 45.0, 0.0) / 1.3), sx2), sx1);
    float stut = preQ * step(0.5, hash12(vec2(dF, floor(f * 1.6)))) * 0.30;
    float amb = mix((1.0 - 0.07 * nDead) * (1.0 - stut), mix(0.17, 0.12, allOut), aDead * (1.0 - 0.6 * aAfter));
    vec3 ambCol = amb * mix(vec3(1.0), vec3(0.72, 0.80, 1.18), aDead);

    // lit paint in the plate (screens and windows painted into the city, lamp pools on the pavement) fails with its
    // block: 3 frames of stutter, then out, windows rippling out from the block's centre
    int bi = screenBox(q);
    float hid0 = hash12(vec2(bi >= 0 ? float(bi) : 40.0 + floor(q.x / 46.0) * 7.0 + floor(q.y / 60.0) * 131.0, 4.0));
    float spread = dF > 60.0 ? 1.2 : 2.6;
    float tScreen = dF + spread * hid0;
    float tP = bi >= 0 ? tScreen : windowDeath(q, dF);
    float preP = step(tP - 3.0, f) * (1.0 - step(tP, f));
    float killP = max(max(step(tP, f), allOut), preP * step(0.45, hash12(vec2(tP * 7.0 + float(bi), floor(f * 1.7)))));
    float mx = max(bgc.r, max(bgc.g, bgc.b));
    float em = smoothstep(0.16, 0.5, mx) * (1.0 - step(790.0, q.y));
    vec3 lin = bgc * ambCol * mix(1.0, 0.08, em * killP);

    // ---- lights: every screen plays its own picture; a failing block stutters 3 frames, pops, the rest ripple out ----
    bool warm = li.r > li.b + 0.08 && li.g > li.b;
    float id = bi >= 0 ? float(bi) : 40.0 + floor(q.x / 46.0) * 7.0 + floor(q.y / 60.0) * 131.0;
    bool lampy = bi < 0 && !warm && q.y > 660.0;                         // headlights and street lamps
    float hid = hash12(vec2(id, 4.0));
    float td = bi >= 0 ? tScreen : (warm ? windowDeath(q, dF) : dF + spread * 0.6 * hid);
    float pre = step(td - 3.0, f) * (1.0 - step(td, f));
    float stutter = step(0.45, hash12(vec2(id * 3.0 + 11.0, floor(f * 1.7))));
    float dead = step(td, f);
    float since = max(f - td, 0.0);
    float flick = 1.0;
    float shape = 1.0;
    if (lampy) {
        flick = mix(1.0, mix(0.12, 1.1, stutter), pre);
        flick *= mix(1.0, exp(-since / 1.2), dead);                      // a filament going out
        dead = dead * (1.0 - exp(-since / 1.2));
    } else if (!warm) {
        float beatHit = 1.0 - smoothstep(0.0, 1.8, mod(f, 9.0));
        float h = hash12(vec2(id * 3.0 + 1.0, floor(f / 2.0) + 50.0));
        float h2 = hash12(vec2(id * 5.0 + 2.0, floor(f) + 90.0));
        float thr = 0.88 - 0.20 * beatHit;
        flick = h > thr ? mix(0.4, 0.7, h2) : 1.0;
        // its programme: the picture cuts every 6-14 frames to a new brightness, wiped in from one side
        float cutLen = 6.0 + 8.0 * hid;
        float cyc = (f + 30.0 * hid) / cutLen;
        vec4 bb = bi >= 0 ? BOX[bi] : vec4(q.x - 20.0, q.y - 20.0, q.x + 20.0, q.y + 20.0);
        float ux = (q.x - bb.x) / max(bb.z - bb.x, 1.0);
        float wipe = smoothstep(ux - 0.15, ux + 0.15, fract(cyc) * cutLen / 2.0 * 1.3 - 0.15);
        float lv0 = 0.86 + 0.14 * hash12(vec2(id, floor(cyc) + 7.0)), lv1 = 0.86 + 0.14 * hash12(vec2(id, floor(cyc) + 8.0));
        flick *= mix(lv0, lv1, wipe);
        float band = fract(q.y / 170.0 - t * 1.6 + hid);                 // refresh bar rolling down
        flick *= 1.0 + 0.10 * smoothstep(0.0, 0.06, band) * (1.0 - smoothstep(0.06, 0.22, band));
        flick = mix(flick, mix(0.06, 1.3, stutter), pre);                // failing: on, off, on
        if (bi >= 0) {
            // pop: the picture folds to a hot line in 1.2 frames and the line is gone 1 frame later
            float cy = 0.5 * (bb.y + bb.w), hh = 0.5 * (bb.w - bb.y);
            float kc = clamp(since / 1.2, 0.0, 1.0);
            kc = kc * kc * (3.0 - 2.0 * kc);
            float lineFade = exp(-max(since - 1.2, 0.0) / 0.7) * (1.0 - step(2.6, since));
            shape = dead > 0.5 ? (1.0 - smoothstep(-1.0, 1.0, abs(q.y - cy) - (hh * (1.0 - kc) + 1.4))) * lineFade : 1.0;
            flick = mix(flick, 1.0 + 1.4 * kc, dead);
            dead = dead * (1.0 - shape);
        }
    } else {
        // windows: stutter for 3 frames, then out in a ripple across the block
        float hw = hash12(floor(q / vec2(27.0, 21.0)) + 9.0);
        flick = mix(1.0, mix(0.12, 1.0, step(0.35, hash12(vec2(hw * 91.0, floor(f * 1.5))))), pre);
    }
    dead = max(dead, allOut);
    float after = exp(-since / 0.6) * (1.0 - allOut);
    vec3 lit = li.rgb * flick * (1.0 - 0.05 * nDead);
    vec3 off_ = li.rgb * vec3(0.008, 0.009, 0.02) + vec3(0.0015, 0.002, 0.005);
    if (bi >= 0) off_ *= 0.55 + 0.9 * smoothstep(BOX[bi].w, BOX[bi].y, q.y + 0.4 * (q.x - BOX[bi].x));   // dead glass: a dim sheen, not a flat slab
    vec3 lightCol = mix(lit, off_ + li.rgb * 0.4 * after * step(0.5, dead), dead);
    lin = over(lin, vec4(lightCol, li.a));

    // ---- the crowd on the crossing: shadows on the road first (they go out with the block's light), then people ----
    if (q.y > 780.0) {
        float sh = walkerShadow(q, f, e);
        // shadow paint measured from the art: lit stripe -> (97,106,144), lit asphalt -> (32,44,74)
        float onStripe = smoothstep(0.08, 0.3, luminance(lin / max(amb, 0.05)));
        vec3 shade = mix(vec3(0.31, 0.36, 0.39), vec3(0.19, 0.23, 0.36), onStripe);
        lin *= mix(vec3(1.0), shade, sh * (1.0 - 0.85 * aDead));
    }
    if (q.y > 700.0) lin = crowd(lin, q, f, e, ambCol);

    // ---- trees: leaves in moving air; each blackout sends a gust through them, near bushes heave more ----
    if (q.y > 560.0) {
        float big = smoothstep(820.0, 900.0, q.y) * max(1.0 - smoothstep(250.0, 420.0, q.x), smoothstep(1480.0, 1600.0, q.x));
        float sc = mix(48.0, 105.0, big);
        float lagG = (q.y - 600.0) / 480.0 * 3.0;                        // the gust arrives from above
        float gl = 0.0;
        for (int i = 0; i < 4; i++) gl += (0.7 + 0.2 * float(i)) * kickAt(f, 37.0 + 9.0 * float(i) + lagG, 2.8);
        float amp = mix(1.5, 3.2, big) * (1.0 + 1.9 * gl);
        vec2 n = vec2(fbm(q / sc + vec2(t * 0.9, t * 0.35), 3), fbm(q / sc + vec2(-t * 0.5, 7.3 + t * 0.8), 3));
        vec2 pT = q + amp * vec2(n.x, 0.6 * n.y) + vec2(1.2 + 2.2 * big, 0.6) * gl * sin(q.y * 0.02 + 1.0);
        vec4 tr = paintLayer(L_TREES, pT, e);
        float flip = 1.0 + 0.10 * gl * smoothstep(0.1, 0.6, n.x) * (1.0 - aDead);
        lin = over(lin, vec4(tr.rgb * ambCol * flip, tr.a));
    }

    // ---- the signal: the arm and head hang off the pole; every blackout thumps them and they ring down ----
    float aS = 0.0030 * sin(t * 1.3) + 0.0016 * sin(t * 2.9 + 1.0) + 0.012 * thud;
    vec2 pS = turn(q, vec2(1862.0, 860.0), aS, 1.0 - smoothstep(1796.0, 1830.0, q.x));
    float aH = 0.010 * (0.7 * jiggle(f, 37.5, 2.1, 2.6) + 0.9 * jiggle(f, 46.5, 2.1, 2.6) + 1.1 * jiggle(f, 55.5, 2.1, 2.6) + 1.3 * jiggle(f, 64.5, 2.1, 2.6))
             + 0.003 * sin(t * 1.9 + 0.5);
    pS = turn(pS, vec2(1704.0, 916.0), aH, (1.0 - smoothstep(1700.0, 1712.0, pS.x)) * smoothstep(862.0, 870.0, pS.y + (pS.x - 1416.0) * 0.045));
    vec4 sg = paintLayer(L_SIGNAL, pS, e);
    lin = over(lin, vec4(sg.rgb * ambCol, sg.a));

    // the lamp: once the city is dark its glow builds over 6 frames, then breathes; red spills over the pole, the
    // heads of the crowd and the road
    float dl = length(pS - LAMP) - LAMP_R;
    float core = (1.0 - smoothstep(-1.5, 1.0, dl)) * sg.a;
    float alone = smoothstep(61.5, 67.5, f);
    float breathe = sin((f - 67.5) / 9.0 * 6.2832) * smoothstep(66.0, 70.0, f);
    float glow = 0.10 + 0.04 * sin(t * 4.0) + alone * (1.0 + 0.16 * breathe);
    vec3 red = srgbToLinear(vec3(1.0, 0.16, 0.13));
    float dd = max(dl, 0.0);
    lin = mix(lin, sg.rgb * (1.0 + 0.35 * alone), core);
    lin += red * glow * (0.85 * exp(-dd / 13.0) + 0.30 * exp(-dd / 60.0) + 0.07 * exp(-dd / 240.0)) * (1.0 - 0.6 * core);
    float spill = alone * (1.0 + 0.12 * breathe);
    lin += red * luminance(lin) * spill * 2.6 * exp(-dd / 420.0);         // red catches the dead city
    lin += red * spill * (0.03 * exp(-dd / 320.0) + 0.10 * exp(-dd / 90.0));

    // ---- the veil ----
    float ink = inkCover(q, f, t, e);
    lin = mix(lin, vec3(0.0), ink);
    return lin;
}
