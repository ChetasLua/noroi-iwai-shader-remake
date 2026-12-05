# e4 rig: three shadows on the ground (72 f, rendered 90 f at 30 fps)

Flat cast shadows seen from above under a street lamp: heads up-frame, feet below the frame edge (y about 1250, the
foot line every leg tilts from). Each figure is one traced silhouette layer (left / mid / right). The ground is
src.png (shadows painted out). A shadow is one flat tone, so all parts are UNIONED (max of coverage) and composited
once: overlapping shadows never add. The tone never changes (the melt included).

Arms that leave the pockets are cut off the traced torso with a three-point line (`cutSide`, pose space) and redrawn
in world space as signed-distance arms with anatomy (`armShape`): a deltoid cap rounding into the shoulder line, a
bicep bulging on the inside of the bend (more as it bends), a pointed elbow on the outside of the bend, a forearm
that swells below the elbow and narrows to a wrist of 0.4 x the shoulder radius, and ONE hand design per figure
(`sdHand2`: palm wider at the knuckles, four separate fingers that lengthen and fan with `open`, the little finger
shorter, a thumb), so a fist with knuckle bumps, a flat hand and a spread hand are the same drawing at different
`open`. The hand trails the move: each arm gets `drag` (hand position now minus 1.5 frames ago) and the wrist breaks
against it. Segment lengths are fixed (two-bone IK, elbow toward a pole); reach comes from the shoulders and the body
lean, never stretch. The shoulder each drawn arm hangs from is carried forward through the body's own pose chain
(`nFwd`, `yFwd`, `mFwd`, then `meltFwd`), so arms ride lean, hip and chest turns, shoulder lifts, the slump and the melt.

## Skeletons (reference px)
| | Nobara (left, bob, skirt) | Yuji (middle, hoodie) | Megumi (right, spikes) |
|---|---|---|---|
| view | front, weight on her left leg | front, square | 3/4 front, cocked hip |
| head centre / radii | 626,250 / 62x52 | 940,205 / 48x48 | 1285,180 / spikes to r 110 |
| neck | 626,306 | 941,258 | 1292,242 |
| shoulders | 560,340 / 668,346 | 864,335 / 1018,335 | 1220,300 / 1385,275 |
| elbows (as drawn) | 520,445 / 676,450 | 836,448 / 1039,445 | 1211,402 / 1412,410 |
| hands | in pockets 652,542 | pockets 872,548 / 1004,548 | pockets 1244,497 / traced |
| waist / hips | 604,455 / 600,590 | 938,470 / 938,600 | 1305,440 / 1320,580 |
| knees (y) | 860 | 820 | 800 |
| leg split x | 562 -> 470 | 931 | 1325 -> 1440 |
| loose | bob tips y 275-300, skirt y 505-670 | hair tufts y 155-214, trouser legs | spikes y 65-226, trouser legs |
Feet and ankles are cropped for all three. Drawn arms: Nobara right (105 + 95, r 18.5, hand 24), Yuji both
(116 + 106, r 25, hand 28), Megumi left (102 + 100, r 21, hand 25). Nobara's left and Megumi's right arm stay traced
(elbow pushed by `nudge`, counter-swinging). Megumi's arm cut runs from y 248 so no traced shoulder tip shows.

## Pose chain (inverse maps, parent first)
height dip about the foot line (knees giving) -> lean shear from the feet (hips travel, feet stay planted) -> per-foot
slide for a step (only the moving foot, only during the step) -> per-leg knee break (wide, soft) -> pelvis turn ->
chest turn (chest = hips at f - 1.5) -> shoulder lift with left/right tilt -> drawn arms hang here -> neck turn (head
at f - 2.5) -> head nod / turn squash -> hair at f - 4..7 plus wind.

## Acting (f = 24 fps frames; beats 0 9 18 27 36 45 54 63)
- **Nobara** (teasing, quick): 0-4 talking, small fast nods, hip sway on a 23 f cycle. 3.5-8.5 anticipation: weight
  back onto her far leg (lean -9), body dips, the hand slides out of the pocket and cocks at her ribs, elbow back.
  6.5-9.5 her head turns to Yuji (held until 13-16). 8.5-11 the nudge: hips first, chest 1.5 f later (waist turn
  0.12), the fist travels on an arc and lands on Yuji's upper arm at 11 with her far elbow swinging back as
  counterweight, near knee bending, far knee locking; the skirt swings late off the hip travel. 11-13 holds and
  presses. 12.5-19 laughs (shoulders bounce, head thrown back, chest), the hand arcs back to her hip, elbow out,
  settles by 20. 19.5-24 the gust: hair, then the skirt hem 1 f later, blow left. 24-28 she turns her head to Yuji,
  leans toward him and the hand lifts off the hip and opens toward him: that raised hand goes first when she breaks.
- **Petals** (27-38.5): `letGo` is a wave from her raised hand (790,340) through the body at 85 px a frame; inside it
  the outline goes before the core (+0.045 f per px of depth from `layerDist`), so the silhouette erodes from the
  outside in rather than going holey. Each lens-shaped piece goes within half a frame. 560 petals in the shadow tone
  lift off where their pieces left and tumble on the wind (flip, spin, size pulse); a few drop and skitter low; the
  last leave from the legs; all gone by 41.
- **Yuji** (open, restless, then alone): 0-10 rocks on his heels on a 20 f cycle, nodding. 11 takes the nudge:
  sways away (damped), head turns to her. 12.5-20 laughs. 13.5-27.5 ONE scratch: the right hand slides out and swings
  out round his side and up (elbow out and up), rubs the back of his head (19-23) while his right shoulder rises, he
  hunches and his head tips into the hand; then the arm folds down past the shoulder (elbow out) to hang clear of his
  side. 27.2 startle: head snaps to her, shoulders jump; 28-29.5 pulls back; 29.5-34 lunges: left foot slides out,
  body leans in, left arm reaches on an arc and the hand opens as it extends; 34-39 holds; 38.5-46.5 the hand closes
  slowly on nothing; 45-50.5 the arm falls heavy and swings to rest, hanging nearly straight and a little away from
  the body so it reads as an arm in silhouette; the left shoulder sags. 50 Megumi's hand lands: the right shoulder
  dips, his head turns to him. 54-56.5 the hand drags, 56.5-58 it slides off. 58.5 he startles, 59.5-63 lunges right
  (right foot slides out), the right hand open, grabbing at the melting shadow; 63-68 closes on nothing; 64-70 the
  arm drops to a dead hang. 63-72 slump: both arms hang heavy, shoulders sink unevenly, head bows behind the hood,
  knees give and the shadow shortens; from 66 small shaking.
- **Megumi** (still, tired, then the one who reaches): weight shift on a 26 f cycle plus an irregular one and two real
  shifts (10-15 away, 21-26 back). 12.5-17 looks over (head turns toward the other two: a narrowing turn of the head
  band, half back by 25, toward them again from 28 and held until the melt); 14-21 one long sigh (chest rises, falls
  slowly). 18.6 the gust hits his spikes first. 27.3 starts: half step back, shoulders up; 28.5-38 his head follows
  the petals. 36-42 a breath in the shoulders. 40.5-45.5 the near foot steps in, weight onto it; 41-44 his hand
  slides out of the pocket, 44-50 arcs up onto Yuji's shoulder (lands at 50, presses, settles).
  52.5 the lamp dips (the warning). 53.6-57.5 buckle: knees go, shoulders drop, waist folds, head drops.
  54.5-65.5 melt (`mM`): every height above the pool line YG collapses toward it, the lowest first and the head last
  (`mlAt` = m * 1.8 - 0.8 * height), and what collapses spreads sideways (less at the top), with a liquid wobble
  running down and swollen rounded edges; the mass drips in overlapping lobes (columns of the body above hang down,
  staggered). The head is drawn separately: it keeps its drawing, rides the sinking shoulder line, sinks 45 px into
  the shoulders and shrinks only at the very end. His arm never stretches: as the shoulder sinks the hand slides down
  Yuji's upper arm (55.5-58.5), lets go, and the arm falls limp toward the pool (57.5-61), its segments shortening
  and thinning into the mass as it melts; the arm cut on his torso slides shut as the arm hangs away (57-60), so no
  straight edge shows. The pool grows from 57.5 with a spring overshoot and settles over about 6 frames, then shrinks
  and soaks in as ragged rounded patches (65.5-70.5), leaving a damp stain from 65.5 that slowly dries.
- **World**: the lamp pool flickers faintly all shot, with small dips at 9.5, 38.5, 47 and 61 and big ones before
  each loss (25.5 and 52.5): the pool dims and its rim pulls in; with every dip the shadow edges soften (edge width up
  to 3x) and the shadows thin slightly (density -7%). Two moth shadows; the gust 19.5-24 with grit and three tumbling
  leaves. Rain from 59.5, 64 drops, more and more toward 72: each a small dark hit (1-2 frames) that opens into one
  thin ring flattened into the ground's perspective (1 : 1.9) and fades over about 5 frames, leaving a wet spot that
  stays; some land inside Yuji's shadow (a faint glint there); the asphalt darkens in wet patches from 61. Hand-held
  camera with a slow push, a jolt at 27 and a dip at 54.
