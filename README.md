# Noroi / Iwai: the shader remake

A 114 second Jujutsu Kaisen fan film in which **every frame is drawn live by fragment shaders**. 37 shots, 30 fps,
1920x1080, cut to a song that is itself synthesised in code (from the original film,
[ChetasLua/noroi-iwai](https://github.com/ChetasLua/noroi-iwai)).

How it works: each shot started as one or two pieces of key art. The art was traced once into polygons (numbers in
a float texture, `shots/*/build/data.f32.gz`). A GLSL engine paints those polygons as signed-distance fills, the
characters are cut into parts, and each shot's `shot.glsl` animates them with inverse deformers: walks, punches,
blinks, hair, cloth, cast shadows. No image is loaded at run time.

Made with the [shader-anime](https://github.com/ChetasLua/shader-anime) skill; the method and its do / don't list
live there.

## Build it

Needs Python 3 (`opencv-python numpy scipy pillow`), Node 24+, Google Chrome, ffmpeg. Nothing else: there are no
pictures, videos or sound files in this repository.

```bash
node song/build.mjs                # synthesise the song from code -> song/song.wav (about 10 minutes)
python3 engine/all.py build        # shader pages from the shaders + shape numbers
python3 engine/film_html.py        # dist/noroi-iwai-remake.html : the whole film in one file, plays in the browser
python3 engine/all.py render       # optional: render every shot to frames (headless Chrome, a few minutes)
python3 engine/final.py            # optional: dist/noroi-iwai-remake.mp4
```

Open the HTML, press play. Keys: click pause, arrows seek, 1 2 3 quality, f fullscreen.

## What is here

Only code and numbers.

| path | what |
|---|---|
| `film.json` | the shot list and timing (24 fps frame units, 160 BPM = 9 frames a beat) |
| `shots/PLAN.md` | what every shot shows and on which beat |
| `shots/<id>/shot.glsl` (or `p1`, `p2` ...) | the animation of that shot |
| `shots/<id>/RIG.md` | the skeleton measured from the art and the acting plan |
| `shots/<id>/build/data.f32.gz` | that shot's shapes: polygon coordinates as 32-bit floats, read by the shader from a data texture |
| `engine/` | tracer, renderer, cut and HTML packer (same as the skill's) |
| `song/` | the song as code: a glottal-pulse voice through a 44-tube vocal tract, a synthesised band, effects, the mix |

The key art the shapes were traced from is not here and is not needed: tracing happens once, and after that the
film is shaders reading numbers. Most shots were traced from fan key art generated for this film; five (`a1`, `b1`,
`b4`, `f1`, `f5`) were traced from existing pictures by other artists and are included as examples of tracing a
supplied image (see `NOTICE.md`). To make a shot from your own art, put the picture in `ref/`, cut masks, and run
`engine/trace.py` on it.

## Honest notes

Every shot went through one animator pass, one blind critic and one fix pass. First-pass critic scores were mostly
4 to 6 out of 10 for "feels like drawn animation"; the walk (`b2`) took three passes. This is a method
demonstration, not broadcast animation: limbs are warped drawings, and some shots still read as moved pictures.

See `NOTICE.md` for rights. Code: MIT.
