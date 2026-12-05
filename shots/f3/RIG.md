# f3 Cuts: rig and acting (72 f = 90 output frames; p1 45 f / 56 out, p2 27 f / 34 out)

## p1: the sliced city (ref/gen/f3a.png). No figure: every element moves by its own physics.
Layers: bg (towers, sky, street, rocks, lamps), dust (street dust bank, old colour mask).
- Cuts: A through (960,257) dir (1920,-455), hit f0; B through (960,585) dir (1920,-430), hit f18; C through (960,455)
  dir (1920,520), hit f36. Seven towers (x bounds 405, 585, 770, 1200, 1375, 1700) each have their own slip share
  (0.75..1.3), delay (0..2.1 f) and list (+-0.006 rad about the tower's own point on the cut).
  Slab motion: a 7 px jolt on the hit (tau 0.5 f), then gravity: an ease-in slide toward a steady 1.45 px/f slip with
  small stick-slip catches every 6.5 f; the list grows with the slip. Later hits shove earlier slabs 9 px more.
  Fresh cut faces glow red under the slab.
- Hit frames (f0, 18, 36): ONE output frame of hard black-and-white with the white slash edged in black, then straight
  back to colour. The slash line fades out within 2-4 frames (the art's own thin scars stay).
- Seam dust: each cloud bursts out of the seam, billows up and out, grows, splits into three lobes and is eaten away by
  noise over ~20 f. Chips (concrete, shadow, a few pale-blue glass) fall from the seams, tumbling.
- Street, 2 f after each hit: ground jolt, five lamp posts whip about their feet (own delay, frequency, decay),
  five rocks hop and bounce once, the dust bank heaves (spring, about twice the old lift) and rolls sideways after
  each hit (two noise scales + a travelling roll), a far bank climbs.
- Camera: hand-held from the street, tilts up the towers and pushes in (viewH 1000 -> 925), knocked along each
  cut's direction, dropped by the ground shock.

## p2: Mahoraga (ref/gen/f3b.png), front view from low, striding at the lens.
Skeleton (ref px): face (965,352), mouth (966,386) r (34,12), neck (965,412), waist (962,585), pelvis (958,650).
Blade arm (screen left): shoulder (800,418), cut line (708,360)-(684,488), elbow (556,432), wrist (487,265), blade
tip (745,5). Free arm (screen right): shoulder (1128,447), elbow (1208,592), wrist (1262,672), knuckles (1274,730).
Front leg: hip (905,650), knee (905,735), ankle (852,985), toes y 1066. Rear leg: hip (1010,655, hidden by cloth),
foot (992,1052). Wing roots (905,338) and (1025,338); tail root (985,292), curls round the wheel (965,155, r 125).
No eyes (covered by the wings): the face acts with the grin, the head and the wings.
Parts (masks/, make_parts.py): legb (NOT painted any more: only its coverage is used to clone the smoke and sky
from 118 px to its right over the old rear-leg drawing), legf (own palette, k 10, merge 4, min_area 0.4: the shared
palette had lost its muscle lines), torso (+ head, wings, tail, arm stub), cloth, arml, armr (blade arm), wheel.
dist layers: legf, torso, cloth, armr (a 2.2 px ink rim is laid behind legf, the twin, cloth and both arms so no
inpaint halo shows at their edges).

Drawn / built in the shader: the rear leg (README 2b twin: the front leg's own drawing mirrored, scaled 0.52 -> 0.92
wide, shaded 0.84 while behind, darkened under the kilt, art ink-holes closed and filled with ink, kilt tatters painted
out), the stump wound cap (red cap, dark core, bone ring, three drips), the cut face on the severed arm, the ink jet
and 22 streaked drops, 2-3 solid smear shapes behind the flying arm, the regrowth bone, rubble and cel dust puffs.

Acting (part frames; output frame = 56 + f / 0.8). He is a relentless thing that adapts: hit, barely notices, repairs,
comes on.
- f0 impact frame (one output frame of black-and-white with the black-edged slash). The front foot has just landed:
  toes spread, the pelvis drops 14 px. The blade arm is cut: it is thrown up-left on an arc, spinning fast then
  slower (2.3 rad, tau 4.5 f), with two solid smear shapes for its first 2-3 frames, limp at the elbow; it leaves
  the frame by f5 and is not drawn after f14. A jet of ink, then fat drops on their own arcs.
- Recoil f0-6: the stub jerks UP (+0.26 rad) then drops and hangs; the torso twists away (+0.11 rad) and settles;
  the head snaps toward the stump (snap, 2.6 f) and comes front at f9-11; wings and tail whip late; the free claw
  opens wide (fingers -0.42) and closes; the free arm flings out for balance then swings with the step.
- f4-18 the rear leg peels, the knee comes toward the lens (leg shortens, knee swells, toes hang), swings through
  80 px high and plants in front at f18 (output ~78), squashing on contact. The kilt is pushed by it 2.5 f late.
  The front knee gives under the load, straightens as the weight passes, buckles on the stamp; its heel peels
  after f20. Shoulders twist against the hips (chest slides +-12 px opposite the swinging leg).
- f9 the wheel winds back 6 deg (f5-9), turns one notch in 2.4 f with ease-in, two smear copies, a hard stop,
  a 0.16-of-a-notch overshoot and settle; ring of light; impact frame at f9.6 (one output frame); camera shake 22 px
  and body shake 9 px. The arm regrows in stages: an ivory, ink-edged bone runs from the stump to the blade tip in
  3.4 f, the traced flesh follows 0.4 f later behind a hot red front; bend angles kept small so it is the right
  length; head lifts, jaw opens, chest swells, wings snap wide, free hand clenches.
- f18 stamp: pelvis drops 22 px peaking 1.6 f after contact, the chest drops 9 px a frame later, head and wheel settle
  last with overshoot; camera drops 16 px; dark rubble chips and three dust puffs burst round the planted foot.
- Camera: low hand-held push (viewH 1020 -> 1004, smaller than before: the step now carries him toward us), knocked at
  f0, shaken at f9, dropped at f18, follows the pelvis late.

Known faults left: the twin rear leg is a mirrored front leg (big front-view foot, a few flat under-paint bars near
its thigh between the kilt tatters at output 72-89); the two legs read as one white mass once the twin is forward.
The impact frames threshold the picture (the wheel loses detail on them).
