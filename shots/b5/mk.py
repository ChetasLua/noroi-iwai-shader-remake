"""python3 shots/b5/mk.py : p1/main.glsl and p3/main.glsl + rig.glsl -> their shot.glsl"""
import os
d = os.path.dirname(os.path.abspath(__file__)); rig = open(f'{d}/rig.glsl').read()
for p in ('p1', 'p3'): open(f'{d}/{p}/shot.glsl', 'w').write(open(f'{d}/{p}/main.glsl').read().replace('//RIG', 'const float UP = -1.0;\n' + rig))
