# d3 rig: Todo claps (p1, f0-63) / Yuji and Todo back to back (p2, f63-72)

Coordinates are reference pixels of the 1920x1080 art, y down. f is the 24 fps frame number (fractional; rendered at 30 fps).

## p1  `ref/gen/d3a.png`  Todo, front view, cropped below the belt (no legs in frame)

Skeleton (measured): head centre (958,215) radii (120,150); neck pivot (960,342); eyes (913,177) and (1003,177),
half size (25,9.5); brows (900,150) / (1016,150); mouth (958,280) half size (47,45); top knot root (955,80), 62 px long;
shoulders L (600,470) R (1320,470); elbows L (430,800) R (1490,800); wrists L (745,705) R (1175,705); knuckle lines
L (775,530) R (1140,530); fingertips L (812,378) R (1118,374); pecs (800,560) / (1120,560); belly (960,790);
belt top y 905; pelvis pivot (960,1060). Hips and legs are below the frame: the pelvis is the planted point.

Parts (prep.py builds a 4-tile canvas; all share the palette "todo"):
- bg plate: figure and sparkles removed, rows run on behind him.
- torso: body minus arms and head; continued under the hands (chest), 70 px under the upper arms, 46 px under the chin,
  and only out to his real flank line under the forearms (beyond it is air). Ink outline redrawn (2.4 px).
- uarml / uarmr: deltoid + bicep, continued 80 px under the forearm.
- farml / farmr: forearm + hand, one layer each; elbow to wrist is solved (IK: the wrist is put where the hand must
  be, the forearm turns and foreshortens to reach it), the hand keeps its own angle, fingers bend at the knuckle line.
- head: skull, ears, hair, knot, cut along the jaw line.
Drawn in the shader: closed eyelids (eyelid()), flying tears, tear-stream highlights, hand cast shadows on the chest,
one opaque swept-hand smear per side on the slam (skin fill, ink edge, torn trailing edge, shade streaks), river ripple rings, dust puffs on the wide clap, impact star, burst rays, speed lines, shock ring, river glitter, sparkles.

Acting. He is overwhelmed, bawling with joy, and applauds with his whole body.
- f0-5 WAIL: head thrown back (pitch -0.9, face slides up), jaw wide and trembling, chest high, hands shaking.
- f5-11 GULP: head drops 15 px and rolls 0.12, eyes squeeze shut (drawn lids, f6.5-18), jaw shuts to a grimace,
  chest sinks 26 px, hands sag 22-30 px and droop at the wrist (left first, right 0.45 f later), knot flops late.
- f11-16 two sniffs (f11.6, f14.2): chest, head, jaw and hands jerk.
- f16.5-25.5 WIND-UP: breath in (chest +17), head back and rolled the other way, eyes open, arms flung apart
  (closure -0.9, elbows flare 0.075 rad, shoulders shrug 13 px, wrists cock back 0.3, fingers spread), right hand
  higher than the left; a last extra pull f24-25.5.
- f25.5-27 SLAM (ease-in), forearm multiples trail. CONTACT f27: fingertips meet, palms squash 10%, fingers splay,
  wrists bounce; chest drops 26 px (fast in, slow out); the jolt travels: upper arms wobble (f+0.8), pecs (f+1.3 /
  f+1.6, different rates), belly (f+2), head snaps forward with overshoot (f+2.2), eyes shut, jaw clenches then
  reopens, knot whips (f+4), hakama pleats (f+3); tears are thrown harder; ring runs through grass and river.
- Rebound u0.8-6.1 (ease-out) to the next wind-up, hold and pull u6.2-7.4, slam u7.4-9. Each clap differs:
  wind-up 0.72 / 0.92 / 0.62 / 1.05; head pose before the next clap -0.55 / -1.15 / +0.25 / -1.25, roll alternates,
  body leans -0.012 / +0.014 / -0.016 / +0.004; after clap 3 (close-up) he shakes his head with eyes shut.
- Claps on f27, 36, 45, 54, and the slam that ends on the cut at f63. After each clap the picture is mirrored and
  reframed (right third, left third, face, wide), as planned.
Delays: chest f-1, head f-2.2, eyes f-0.4 (they lead the head), jaw f-1.6, knot f-5.5, right hand 0.45 f behind left.

## p2  `ref/gen/d3b.png`  low angle, both full figure, feet on the bottom edge

Yuji (3/4 front, left): shoulder (692,292), elbow (552,338), wrist (590,250), raised fist (600,200); low fist (872,345);
neck (800,220); face (775,170); eyes (712,168) (775,141); mouth (797,190); hair root (785,150); ankles y 985.
Todo (3/4 front, right): shoulder (1252,285), elbow crease (1335,255), wrist (1352,172), flexed fist (1340,100);
hanging fist (1000,500); neck (1096,136); face (1105,92); eye (1132,76); mouth (1113,112); knot (1062,52);
chest (1130,300); belt (1180,470); ankles y 985.
Parts (2x canvas): ybody, yarm (sleeve + fist), yhead; tbody, tarm (upper arm + forearm + fist), thead; leaves.
Bodies continue 40 px under their arm and 30 px under their head. Drawn: sunburst, ring, Todo's narrowed lid.

Acting (f counts from the cut). They are still arriving in the pose.
- (Timing as built: Todo's flex snaps f0.7-3 with overshoot and bicep jump at f3; his head and grin arrive f2.2, knot f3.6. Yuji answers: fist up f1.7-4.3, elbow f2.1, wrist f2.9, head f2.6, hair f4, brows pop f4.6. No white outline.)
- Yuji, light: lands f0 (8% squash above the ankles, springs up by f3), rocks back then leans into Todo
  f3.6-7; fist thrown up from the shoulder (-0.5 rad to 0, overshoot f6), elbow snaps (0.62 to 0) 0.5 f later, wrist
  follows through; head comes up f1.2 on, face lifts to camera, a glance at Todo before f5; hair f2.6; legs and hem sway.
- Todo, heavy and late: sinks f0-1.4 (6% squash, slower spring), leans into Yuji f4-7.6; flex arm starts open and
  low, curls f2.2-6 (elbow 0.62 rad, fist curls last), bicep jumps and wobbles; chest swells, pec bounces f3;
  hanging fist pulls back; head turns down to us f3.4 on with the grin, eye narrows f4-7; knot whips f5; hakama
  balloons swing slowly (1.6 Hz).
- Shoes do not move (squash and lean act above y 985). Leaves are blown out by the ring and tumble at their own rates.

## Changes after the blind critic (qa/CRITIC.md), one round

p1
- Slam in-between: the swept-hand smear shape is gone (it tore, and a clean slab read as a card). Each hand now trails four
  thin ink speed lines for the one frame before the flash; body outline stays whole.
- Forearm + hand layers go through `foreStyled()`: a 2.6 px ink line round the silhouette (from `layerDist`, faded out at the
  elbow cut) and a hard SHADE shape down the outer edge of the hand, so they match the torso's line and two tones.
  Cast shadow on the chest is larger (offset 32 px down, 20 px out) and darker.
- Hit through the body: shoulders now jump UP 17 px and in on contact (was down), pecs bunch 25 px toward the sternum,
  head dips 20 px (f+2.2), knot whip 0.5, upper arms rebound 0.045 rad a frame late.
- Opening sobs (f0-17) use the whole torso: shoulder line heaves 16 px per sob, girdle opens 0.55, shoulders shrug 17 px,
  belly crunches 11 px (f-1.5), sash rides 11 px (f-2.6), hands tremble 4.6 px and bob late, each on its own delay.
- Claps differ in place as well as size: `clapOff()` moves where the palms meet: clap 2 off-centre and up (-34,-36),
  clap 3 high under the chin (0,-70), so the face close-up opens with the hands pressed at the chin; claps 4 and 5 centre.
  Star, squash and ring follow that point. Wind-ups 0.60 / 1.05 / 0.72 / 1.25. The hands no longer sink out of the close-up.
- Scar: the traced patch is wiped to skin and redrawn as two polygons (brow piece, cheek piece) in two flat tones; it rides
  the brow slide; ink, hair and tears stay on top.
- World: ripple rings are wider and faster with each clap; claps 1 and 2 throw cel spray puffs off the river either side
  of him (bigger on 2); dust on the wide as before. Nothing for the face close-up (no ground in frame).

p2
- Todo lands the flex first (f0.7-3); Yuji's fist goes up from f2.7 (elbow 3.1, wrist 3.8, brows 5.4).
- Cloth follows through after the bodies stop: Yuji's trouser legs and hem swing from f3.0 (0.052 rad), Todo's hakama
  from f3.4 (0.058 rad); Yuji's hair bounces on the zoom punch (f1.2) and again at f4.4.
