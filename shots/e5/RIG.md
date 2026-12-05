# e5 Rain: rig and acting

Two parts, joined with `python3 engine/join.py shots/e5 p1 p2`. One figure (Yuji) in both. Frames below are
24 fps part frames (shot frame = part frame, +72 for p2).

## p1 (shot f0-72): wide, kneeling in the crater. Front view, seiza, head hung, fists on the wet ground

Skeleton (src.png px): head centre (962,660) radii (23,24), hair 940-985 x 635-678, face 954-970 x 670-687;
neck (962,686); shoulders L (931,676) R (994,676); elbows L (934,722) R (991,722); wrists L (946,759)
R (979,759); fists L (950,769) R (975,769), on the ground at y 778; waist (962,742); knees (914,765) (1011,765).
Shins and feet are hidden under him. The eyes are hidden by the hair. L/R = image left/right.

Layers: bg, body (torso + thighs, under-painted 8-10 px below arms and head), arml, armr, head (hair + face).
All share the palette `yuji`. Thighs and knees are planted and do not move; the torso bends over them from the waist.

Acting: he is broken and silent, then angry at himself, then the grief has to come out.
- f0-12 slumped, slow breath, a small hitch at f4. Hair shivers in the wind.
- f13 first real sob: shoulders jump (jiggle 3 Hz), head dips 1.5 f later, hair 4.5 f later; rings leave both knees.
- f14-21 folds a little. f26 and f29.5 a double sob, he leans to image left (f22-30).
- f30-41 curls right down over his fists (torso shortens toward the waist, elbows bow outward, head hangs lower
  3 f after the chest); muscles tremble; the head rocks. f39 another sob.
- f43-49 anticipation: rises a little, leans right, lifts his right fist (image left, 19 px), elbow out.
- f50.4-52 drives it into the water. f52: splash beads, two rings from the fist, its contact shadow returns, the
  body drops and rings down, the head whips 1.5 f later, the hair flicks at f53.5, the reflection breaks up, the
  camera takes a knock.
- f56-61 a weaker thump with the other fist (6 px), ring and small splash at f61. f57 sob.
- f61.5-72 the breath comes in: torso straightens above the drawn pose, head lifts and tips back
  (shortens, widens), camera drifts up with it. Cut mid-rise into p2.
Chain: waist -> shoulders (f) -> head (f-1.5, nod f-3) -> hair (f-4.5 .. f-6). Arms: shoulder rides the body,
fist stays planted, the elbow takes up the difference.

World: two depths of rain, rain rings on the puddles, rings from his knees on every sob, rain bursting on his
head and shoulders (flecks on the up-facing rim), rain hopping off the water beside him, his reflection wobbling
with the water, the hanging traffic light swinging while it is in frame. Camera: one push, most of it early.

## p2 (shot f72-144): close-up from below, head thrown back, screaming. 3/4 front

Skeleton (src.png px): head centre (960,400) radii (360,420); neck pivot (960,770); mouth centre (975,465) half
size (135,95); eyes L (790,264) half size (75,14) sloping down to the left, R (1078,238) half size (72,13);
brows (800,212) (1065,198); nose (960,300); ears (680,500) (1250,470); side locks L 525-735 x 165-475,
R 1170-1350 x 140-460; chin drip points (775,708) (868,762) (983,802) (1128,692); hood 650-900; shoulders below
880; torn jacket flaps (275,925) (1620,930). Arms and everything below the chest are out of frame.

Layers: bg, body (hair, ears, neck, hood, jacket; under-painted 6 px below the face), face, marks (eyes, mouth,
scars, tears: finer trace). All three figure layers are painted through ONE pose map, so nothing can seam:
shoulders and head have separate heights with the neck stretching between, the head rolls with a neck `bend`,
pitch is a `slide` of the features, the jaw is `jaw()`, eyes are squeezed with `stretch`, brows and nose `slide`,
side locks `sway`, fringe and flaps flutter.

Acting:
- f0-6 the head arrives from p1's rise: 26 px low and rolled left, whips back with overshoot; the jaw drops
  (0.58 -> 1.12, overshoot); shoulders hike 12 px; eyes screw shut as the scream arrives.
- f7-21 the scream: jaw trembles, head shakes, shoulders slowly sag as the air goes; f13 the voice cracks
  (jaw dips, head jerks right).
- f21-27 out of air: jaw closes to 0.62, head falls forward 20 px and rolls left, shoulders drop 16 px.
- f27-31 a ragged breath in: shoulders snap up 24 px with overshoot (one side higher), head follows 2 f later,
  eyes ease open, mouth half open.
- f32-43 second scream, hoarser, head thrown further back and rolled right (the rain is hanging in the air).
- f43-58 spent: jaw slackens to 0.74, head sinks and rolls back left, shoulders sink with two small hitches
  (f47.5, f55). Side locks and the torn flaps lift as the rain starts to rise.
- f54-72 white-out.
Chain: shoulders (f) -> head and neck (f-2) -> jaw and eyes (f-1) -> side locks (f-6.5) -> flaps (f-3);
camera follows the head 4.5 f late.

World (timings superseded by Revision 4 below): rain speed 1 until f18, stops by f31, hangs, rises f40-54 (far and near sheets, streaks shorten to beads
when it stops). Tear and rain streaks shimmer downward at the rain's speed. Eight drops let go of the chin and
the hair tips, fall, hang and rise with the rain, and follow the head and jaw. Clouds drift.

## Revision 3 (after qa/CRITIC.md)

p2:
- Water runs. Five stream paths over the face (eye corners -> chin tips) carry two drawn bead heads each (round
  head, tapering tail up the path, thin dark lower rim, white crescent, in the art's water look); they fade in at
  the eye corners, creep then run (u^2), and fade into the chin drips. Own speeds per stream, left and right offset.
  Tear clock = 0.55 f + 0.45 rain clock (they slow but keep running while the rain hangs). Highlights slide down
  the drawn streams. Four chin drips swell, sag and pinch off on the rain's clock (periods 11, 14.5, 12.5, 16);
  released drops (chin + four hair tips) fall with gravity, hang, then rise and fan out. Pooled lid tears quiver.
- Rain clocks are analytic: fall = integral of 1 - ramp(18,31), rise = integral of ramp(40,54). Drops are beads
  with trails behind the direction of travel: long streaks falling, round wobbling beads hanging (f31-40), round
  beads with short trails BELOW them rising, drifting sideways against the fall slant and fanning out from centre.
- Scream shape: peaks at f1, 16.5, 36.5, 56; the jaw shudders in groups (f7, 9.4 / 33.2, 35.2 / 40.5, 47, 51.5),
  bigger opening f16-23, breath catch f27-32 (mouth narrows 10 %, head dips 6 px, nostrils flare), second scream
  opens wider, a last swell into the white at f55. Eyes squeeze harder and flutter on peaks, cheeks push the lower
  lids up, brows press and twitch, nostrils flare, neck tendons tighten on peaks.
- Head has its own x/y tremble; hair clumps follow it 2.5 f late, side locks later and heavier with sob kicks.
- Shoulders: left and right on different clocks, sob hitches (f8, 15.5, 24.5, 34, 39, 47.5, 55) jump and ring down;
  hood rim lags the neck 3 f; torn flaps twitch on each sob 2-3 f late.
- Sky: two cloud decks drift at different speeds plus a moving rain veil.
- White-out f53.5-70.5: lights bloom, then tones bleach in luminance order (teeth and tear lights, skin, hair,
  hood), the sky lifts evenly on its own curve, the ink and the mouth go last (about out 174-176); drops keep cool
  rims into the white.

p1: traffic light swings harder (0.075 rad), the bent pole shivers, foreground puddles shimmer in rows, the head
lifts 10 px and tips back further at the end (headBack) so the cut into p2 joins on a rise.

## Revision 4 (after the second qa/CRITIC.md). Where this disagrees with the notes above, this is what the shot does

Costume and palette (one boy across the cut):
- p1: the red hood is drawn into the wide (`hoodPiece`): bunched round the collar and on the shoulders, two-tone
  muted red (0.50,0.28,0.31 / 0.27,0.16,0.19) with the art's ink line and a fold crease, clipped to the body
  silhouette, under the head, riding the body pose. Two ragged rips at the outer shoulder seams show the red lining.
- p2: graded into p1's rain palette (luminance toward cool blue-grey, 55 % on cloth and sky, 22 % on skin and hair,
  frame darkened 10 %). The grade lets go over f50-58 so the full colour only blooms into the white-out.

p2 acting is played in sob phrases (curves `peaks` = held push, `jawOpen`, `headCore`, `shBase`):
- f0-6 arrival, f6-15 wide hold, f15-20 push (jaw +0.12, brows press together 7 px, cheeks bunch up 7 px and widen),
  f20-26 breaking release in two steps (0.30 then 0.24, a small re-open between), f26-30 intake (mouth narrows,
  chin pulled down, shoulders snap up 30 px), f30-32 anticipation (jaw shuts a little more, head dips 4 px),
  f32-35 second scream snaps open, chin tips up 30 px, f35-43 hoarse hold, f43-50 breaks in two steps, f50-53
  small intake, f53-60 last swell into the white.
- Tremble is a held random value on 2s (`tr2`): jaw +-0.035, head +-1.6/1.8 px, eyelid flutter, nostrils, shoulders;
  it rides on the phrase and scales with the push, never drives the whole motion. No per-frame sine jitter on the face.
- Cheek and jaw mass stretch with the opening mouth (`chS`) and squash up on each push.
- Head roll cut to about a third (max 0.026 rad) so the head stays anchored on the neck; sway follows the phrases.
- Shoulders: `shDy = shBase(f - 2.5)` (2.5 f behind the head) + sob hitches on the breaks (f20, 23.5, 26.5, 43,
  47, 51) + small tremble on 2s. Hood folds compress as the chin tips back and open as it comes down (3 f late);
  torn flaps get a small flutter on 2s on top of the sob twitches.
- Tears: each of the 10 stream heads now wells at the lid (grows and sags for ~36 % of its cycle), swells, lets go,
  and runs down accelerating with a lengthening tail (6-10 frames), then fades into the chin drip. Periods 20-29 f
  per head. Beads are paler and more opaque; the drawn wet streaks carry a stronger crawling highlight.
- Rain: speed eases 1 -> 0 over f14-30 (streak length follows the speed linearly: long, shorter, tear, bead),
  hangs f30-36 as round wobbling beads (bigger), then lifts f36-50 accelerating at up to 0.8x the fall speed,
  near sheets faster than far ones. The slant shear is undone in the bead shape so hanging drops are round.

p1:
- Knee contact: a dark wet contact shadow fused under the knees and shins and a thin water line; the reflection
  wobble no longer reaches the rows that meet the knees; the rectangular "hop" flecks that read as grey slabs are
  replaced by round beads hopping on a small arc, kept off his silhouette.
- Hair: wet clumps (darker radial bundles from the crown, pale glints on top), the hanging tips trail the head by
  2.5 f (`headOff(f - 2.5)`), and three drips swell on the tips and fall (periods 8, 10.5, 13 f).
