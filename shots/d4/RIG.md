# d4 rig: Black Flash (72 f = 90 output frames; parts p1 36 f / p2 18 f / p3 18 f)

Output frames: p1 0–44, p2 45–67 (23), p3 68–89 (22). The p2/p3 cut is at shot f54 = output 67.5, so p3 renders
`--frames 0-16.6` (22 frames) and its shader adds F0 = 0.4 to f. Join: `python3 engine/join.py shots/d4 p1 p2 p3`.
`old/` holds the previous camera-only shaders.

## p1 + p2: `ref/gen/d4a.png` (Yuji, front view, extreme low angle, running at the lens)

Working copy `p1/d4a_clean.png` (made by `p1/masks/make_parts.py`): the same art with the lightning strokes that
crossed the sleeve and fist painted back in with neighbouring paint, so the arm is whole when the lightning moves.

Layers (back to front in shot.json): bg (inpainted), slabs, legb, arml (dist, ink outline 2.2), armr, torso (dist),
legf (dist), head, aura (dist). One palette "yuji". Under-paint: legb under torso/legf, both arms under the torso
(cut down the dark side panels at x≈806 and x≈1195, so the seam is dark on dark), torso under head and legf.

Skeleton (reference px): head centre 1040,200; hair 905–1165 × 30–165; chin 1030,318; neck 1040,312;
eyes 1004,208 and 1090,214 (≈22×12); mouth 1037,278 (32×14). Blue-fist arm (image left, his right): shoulder
822,175, elbow 712,245, wrist 672,338, fist 680,400. Lead arm (image right): shoulder 1215,215, elbow 1365,285,
wrist 1300,385, fist 1255,440. Waist 965,410, hip centre 930,450. Front (planted) leg: hip 880,430, knee ≈ 850,600,
ankle 862,832, sole 880,1045. Back leg: hip 1030,462, shoe 1005,600–710 (lifted, seen from above). Street
vanishing point 975,845; the figure scales about it as he approaches, so his ground contact stays on the road.

Acting, p1 (figure clock tau = f until f14, then 22 % speed):
- f0–9 the last stride is a leap. Figure scale 0.42 → 1 (1/s linear = constant speed), pelvis on a parabola
  (peak f3). Front leg tucked (0.5 length, knee out) then shoots out from f4.2 and lands f9. Back leg trails long
  and folds. Arms at the far end of their swing (blue fist back and out, lead fist high by the chin) coming
  through. Torso rolled 0.10, head counter-rolls 1.3 f later, hair and hood flutter. Camera backs away: background
  zooms toward the vanishing point with smear, procedural clean road with lane dashes streaming away, his shadow
  on the road closing on the foot, speed lines.
- f9 stomp (beat): white frame with ink needles, camera shake. Road cracks spread from the foot (the clean-road
  cover is wiped outward), slabs erupt in three groups on their own springs, 16 drawn chips, 12 cel dust puffs.
  Pelvis drops 36 px fast and recovers slowly; the planted leg is pinned at the ankle and compresses/bulges above
  it; shoe squashes; a shock wave runs up the trouser; head nods 1.3 f late, jaw grits; hair, hood, hem and the
  back shoe jiggle on their own springs.
- f11–36 the coil (slow motion from f14): pelvis sinks and shifts, chest scales toward the lens and rolls 0.075,
  blue-fist shoulder goes back (shift 13,5), that arm lifts (0.10), elbow folds (0.24), wrist curls, fist clenches
  and trembles; lead arm drives out at the lens (scale 1.13); back knee swings through; chin tucks, jaw opens,
  irises drop to the target. Lightning (traced aura) rides the fist, crawls on twos, throws bigger arcs behind the
  torso; world dims, cyan light on the figure; slabs and chips hang and drift. Camera pushes 1000 → 640 toward
  the fist from f17.

Acting, p2 (f36–53, planted, extreme close on fist + face, light dying):
- f0–7.5 one more pull back (anticipation). From f3.5 the punch leaves, each link reading `go()` later:
  hips (f+2) → chest roll reverses (−0.13) → shoulder comes forward (−30 px) → arm scale 0.93 → 1.88 (fist at the
  lens), shoulder −0.30, elbow opens, wrist turns the knuckles in. Lead arm ripped back (scale 1.13 → 0.93).
  Head follows 1.6 f late, pushes forward, jaw opens to the shout, hair and hood lag the turn, cyan catch-lights
  in the eyes. The lightning shrinks and spirals into the fist (f9–17.5), motes fall in, last frames near black.

## p3: `ref/gen/d4b.png` (side view, manga impact frame)

Layers: bg (curse + lightning, inpainted under Yuji), body, arm (shoulder to fist), head. Palette "yuji".
Yuji: shoulder 610,610, neck 430,640, mouth 482,628, hair root 450,470, hood 150,520, back fist 100,880,
impact point 1238,628. Curse (in the bg, cannot be cut out: black bolts cross it): mass centre 1560,520,
neck 1530,300, head 1650,160, mouth 1715,165, upper claw 840,175 (wrist 1090,190), lower claw 1700,930.

Acting (local f, +0.4):
- f0–1.5 white with ink needles; f2–5.5 negative, close on the fist; f5.5 snap out; negative again f7.5–8.5.
- Yuji `drive(f)`: fast in from f2, overshoot, settles back 45 %. Chest leans in (16 px, 0.022 about the hips);
  arm 0.6 f ahead: turns −0.03, stretches 7.5 % through the target, sleeve folds bunch; head 1.5 f late: 10 px,
  chin down 0.07, jaw opens 1.3; hair lashes back then forward; hood is thrown forward and falls; back fist rips
  the other way; cloth shudders; all tremble with the decaying shake.
- Curse `thrown(f)` (starts f2.8, slower): mass thrown back 64 px and rolled, but pinned at the fist so the belly
  stretches; belly caves round the fist and a ripple runs out through the flesh; head whips toward the fist then
  snaps back; jaw gapes 1.3; both claws are flung forward, splay, then dragged after the body, each on its own clock.
- World: drawn lightning blown outward and flickering red in patches on twos, procedural black-red bolts, shock
  ring f4–14 that bends what it passes, 26 tumbling shards, heavy shake decaying, slow creep in.

## Revision 3 (after qa/CRITIC.md): what changed, and it overrides the numbers above

p1
- f0–9 is now two strides. Until figure clock 4.4 both leg layers are drawn mirrored about x = 955 (the other leg is
  forward): that leg is planted f0–1.3, pushes off and shortens behind him; the swing leg comes through; at 4.4 the
  legs exchange (swap hidden in the tuck) and the drawn front leg shoots out to the f9 stomp. Pelvis: contact dip,
  then one flight arc (84 px). Torso roll +0.11 → −0.13 → 0, arms pump against the legs (blue-fist shoulder
  −0.22 → +0.44 → 0, lead elbow −0.30 → +0.70 → 0), head counter-rolls and bobs, jaw works.
- f9 stomp: one hard two-tone frame (white field, ink needles behind him, figure posterised black/white, aura cyan),
  no fade out of it.
- Coil f11–36 amplitudes: pelvis (20, 34), chest scale 1.10, roll 0.15, blue-fist shoulder 0.34 / elbow 0.60 /
  wrist 0.30, shoulder shift (26, 10), arm scale 0.85; lead arm scale 1.30, shoulder 0.20, elbow 0.25; chin tuck 14,
  jaw +0.45, irises (−3, 2.5) by f14. p2 starts from exactly this pose.
- Energy: the traced lightning is a different drawing every step (mirrored / turned / scaled about the fist on twos);
  the scaled ghost copies are gone; seven drawn tongues (celShape, cyan fill, blue ink) are born at the fist, travel
  up and back, thin and die over 5–7 frames. Street picks up the blue from f9.5; slab groups keep tumbling on arcs.

p2
- f0–7.5 a deeper pull back (eyes narrow, one fast blink at f6–8), then `go()` starts at f7.5 and accelerates:
  hips (−34 px) → roll 0.15 → −0.15 → shoulder forward 60 px → arm scale 0.85 → 2.6, shoulder −0.62, elbow −0.62,
  wrist −0.50; lead arm ripped back (1.30 → 0.85); head pushes in 9 %, jaw wide. The camera follows the fist only
  72 % of the way, so the fist crosses and grows in frame; thin speed lines from the fist in the last 5 frames; the
  fist stays lit to the cut (no fade to black).

p3
- All follow-through doubled: chest lean 38 px / 0.045, arm stretch 13 %, head 18 px / 0.13, hair ±0.22, hood 0.16,
  back fist 48 px. Curse thrown 120 px, roll 0.09, belly cave 0.62, ripple 30 px, head whip −0.28 / +0.22, claws
  ±0.25. Shock ring: uneven radius and width, thicker on the leading side, breaks into arcs on twos, fast then slow.
  Positive / negative: hard alternation (neg f<5.5, pos, neg f7.1–8.7, pos), no blended frames.

## Revision 4 (after the second qa/CRITIC.md): overrides the numbers above

p1
- Run f0–9 has three footfalls at figure clock 0, 4.5 and 9 (`dCon` = frames from the nearest one). The legs are drawn
  mirrored about x = 955 for the middle footfall (clock 2.25–6.75); each swap is hidden in the tuck. A planted leg is
  full length on the road, pushes off and folds to 0.56; the other comes through at 0.52 and shoots out. Pelvis: 46 px
  arcs between footfalls, 20 px drop half a frame after each. Arms pump toward and away from the lens against the legs
  (`pumpM`: blue-fist arm scale +30 % and shift (26, 34), lead arm −30 % and (22, −30)); roll, shoulder and elbow curves
  retimed to the footfalls; head dips 1.2 f after each; hood and hair flap on the stride. Shadow tight and dark on each
  contact, wide and pale in the air.
- Landing: the road stays whole through the stomp frame and breaks from f10.2 (cracks spread over ~5 f, slab groups kick
  up 46–74 px, tip and fall back, from f10.2 / 10.8 / 11.4; chips on arcs that keep falling in the slow motion; dust is
  soft low shapes rolling out along the road). Pelvis drop 58 px, head nod 24 px.
- Coil: slow motion is 30 % from f14, so the coil runs to about f33 and holds with a tremor. Amplitudes: chest scale
  1.16, roll 0.22, blue-fist shoulder 0.62 / elbow 0.85, shoulder shift (58, −18), arm scale 0.70 (the fist goes up and
  back behind the shoulder); lead arm scale 1.36, elbow 0.38, shifted (−45, 14) across the chest; chin tuck 24, eyes
  narrow 30 %. The camera pushes to a fixed point (850, 350), view height 690, so the fist travels in frame.
- Light: the fist's blue is on from f10.4 (30 %), full by f36: cyan side light on the near half of the face and a rim on
  hair and cheek, pulsing with the aura. The aura is masked off the head and faded at its right cut edge; energy tongues
  are curved and tapered at both ends.

p2
- Starts from the p1 end pose (constants above). Camera canted −0.20 rad and framed lower (fist top-left, face below).
- The art's side-view hand is cut at the cuff; a front-view fist is drawn in the shader (knuckle ridge, four finger
  faces, fold line, thumb across, two-tone shade, ink line), anchored to the wrist, squaring up to the lens as it comes,
  growing 55 % faster than the arm, with a two-frame smear at f14.2–16.8.
- Energy never fades: the traced lightning contracts to 46 % around the fist and stays; the core grows with the launch;
  black-red sparks cross it from f8.5; from f16 a white bloom grows out of the core into the white frame of p3.
- The second aura copy (source of the stray shard) is gone.

p3
- `follow(f)` (f6 to the cut, accelerating) is added to everything: Yuji's chest +36 px / 0.035, arm swings on 0.085,
  head, hair and hood later; the curse is thrown a further ~140 px and 50 px up, the pin at the fist widens and the
  belly cave releases, head and claws drag after it. Shake amplitude 44 → 26 so the bodies read.

Not done: background drift (it would slide the planted foot on the road); the glowing hand in p1 is still the art's
small side-view fist under the aura; the lead fist smears a little at the end of the coil (elbow bend on a fist that
size).
