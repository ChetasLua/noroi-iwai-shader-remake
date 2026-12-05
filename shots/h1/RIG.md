# h1 rig: Yuji, one knee down in the grey ruin, rises and steps (front view, 1920x1080 key art)

## Skeleton (reference pixels)
- Head centre (948,225), face radii (88,100); neck pivot (950,350); hair roots along y 150-205, crown about y 25.
- Eyes: left (897,231), right (987,230), opening half size (25,13); irises (898,228.5) and (984,228.5), r 5.5.
  Brows sit on the upper lash; lids are drawn (skin from the clean cheek at (910,274) plus one lash line).
  Mouth (942,306), half size (26,8), teeth clenched.
- Planted arm (his right, image left): shoulder (735,300), elbow (752,610), wrist (790,960), fist to y 1047.
  Drawn fully extended: upper 310.5 + forearm 352 = 662.5, shoulder-wrist 662.3.
- Knee arm (his left, image right): shoulder (1170,215), elbow (1262,418), wrist (1308,545), fist centre (1318,610).
- Hips (985,700), hidden by the jacket. Front leg: thigh toward the lens, knee apex (1150,465), shin pivot (1190,600),
  ankle (1180,885), sole (1140..1300, 1010..1048).
- Kneeling leg: knee on the ground (590,965); shin runs back to the back shoe (860..960, 790..960), toe at (905,952).
- Loose: hair spikes, hood sides, shoulder tatters, torn sleeve at the knee arm, torn cloth at the kneeling knee, hem.

## Parts (back to front)
bg (inpainted, flakes baked in the sky removed by mkflakes.py) / legf / body (torso, hood, pelvis, kneeling leg, back
shoe) / armg / armk / head. Shared palette "yuji" except head. Body continues 90 px under armg (cut away again where
the fist stood, so the lifted fist leaves ground, not a skin slab).

## Rig
- Torso pose (chest, arms, head ride it) is called at f-1.5: hips lead, chest follows.
- Torso: chest lift 100 px on the rise (riseAt 43.5-50, 6% overshoot at 49, small dip at 52.5), 3.5% taller and 1.5%
  wider as he unfolds; panting while grey moves it about 10 px (lowAt breath 0.32).
- Body layer below the waist is skinned by a displacement field: pelvis lift (80 px), kneeling knee lift (60 px, at
  f-1), back heel lift (18 px), the waist band blends the lower field into the torso pose.
- Front leg step: knee lifts first (kneeUp 49-51.5, thigh weighted from the hip y 330 to the knee y 610, 58 px), the
  foot follows (footUp 49.8-52.2, +44 px below the knee), the shin grows 7% toward the lens, toe tipped up from 49.8
  so the heel lands first, toe slaps at 54.
- Planted arm: two-bone IK from the shoulder to a wrist target. Target = the drawn wrist while he pushes; from 45.5-48.5
  it blends to a hanging target that drags behind the rise and swings (jiggles at 48.3 and 54.4); in the hold it moves with the breath, slow noise and the weight shift, not a timer.
  The arm layer is clipped to capsules round the posed bones (no stray shards from the elbow bend), and the body
  under-paint where the fist stood is removed (skin-coloured paint in that zone) once the fist has left. turn about the
  shoulder + bend at the elbow + bend at the wrist.
- Knee arm: shoulder turn, elbow and wrist bends; after the step driven by the breath (lagged 1, 2.5, 4 frames) and
  slow noise. Torn sleeve sways with wind gusts.
- Shoulder tatters (planted arm): whole strips sway about where they hang, gusting, dragged by the rise.
- Scarf/hood: trails the head, and rides the breath 3 frames late in the hold.
- Head: bow, neck turn, face slide, iris slide, jaw, drawn lids; hair drags down when he shoots up, sways late.
  Irises, lids and glints are drawn in the face-slid frame so they stay in the sockets when the head bows.
- Hair repainted as cel paint (base, shadow, highlight measured from the key) over the mottled trace.

## Drawn pieces
- Irises and pupils; lids for two blinks (38, 64.4) and a squint (41-53, and on the step).
- Contact shadows: front shoe (shrinks while lifted, moves with the step), fist (fades as it leaves), kneeling knee
  (appears as it lifts).
- Ash (irregular, grey to white, tumbling edge-on), grit falling off the fist, 14 cracks (380-1100 px, grow in ~3 frames from the footfall), broken dust ring, dust skirt,
  rock chips (5-gons, two-tone, arc, land and rest), one inverted impact frame.

## Acting (24 fps frames; beats 0, 9, 18, 27, 36, 45, 54, 63)
- 0-17 pale shape, pressed low on the buckled arm, panting (chest, head 2.5 late, limp knee-arm fist).
- 17-27 a push that fails: shoulders up, arm straining, drops back past the start and wobbles.
- 0-36 grey: heavy panting in chest and head; 28-35 he lifts a little as the ash clears.
- 36 colour; the loose fist clenches; 36.5-39.5 he gathers; 38 blink; 39.5-42 eyes come up first.
- 39.5-42.2 anticipation: chest drops onto the fist, head down while the eyes stay up.
- 42.2-46 pushes through the fist (IK), squints, jaw clamps; 43-48.5 the head follows the eyes.
- 43.5-50 hips drive him up (pelvis, chest 1.5 late, head drags then catches up), overshoot at 49, settle; fist leaves
  the ground 45.5-48.5 and hangs, swinging; kneeling knee lifts at f-1; knee arm cocks 41-49; hair and tatters trail.
- 47.5-50.5 weight onto the back leg; 49-52.2 front knee then foot lift, toe up; 52.4-54 slams down heel first a step
  forward (5% larger), weight thrown onto it (53-55).
- 54 impact frame; body drops 32 px and recovers slowly; head nods 0.8 late; arms whip; hem and hair jiggle;
  cracks, ring, dust, chips, ash kicked outward.
- 56-72 stance: deep uneven breathing (chest, shoulders 8 px, jaw, scarf late); weight shift 57-62.5 and back 63.5-70; face turns a little at 58-70; chin up at 61.5-64.5;
  knee-arm fist tightens at 61; blink at 64.4.
- Camera: push 0-36; punch in 36; then ONE eased move 41-52 (smoothstep): the frame top climbs with his head while
  it opens from 720 to 1080 px tall to take in the step (no scale pumping, no tilt down); shake 54-57.5 only; slow
  tilt up and push in 54.5-66 on the stance. Hand-held throughout. The rise reads against the ground and ruin.

## Planted
The fist is planted until 45.5; the front shoe until 49.8 (heel peels as the knee lifts from 49) and again from 54 at its new place; the back shoe toe always.
