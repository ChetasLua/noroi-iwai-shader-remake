# h3 rig — Black Flash x4 (p1) and the spider lilies (p2)

72 frames at 24 fps, rendered at 30 fps (90 frames). Cut at f36 (output frame 45). Beats every 9 frames.
Parts: `p1` (h3a.png, 36 f), `p2` (h3b.png, 36 f). Join: `python3 engine/join.py shots/h3 p1 p2`.
Prep scripts (run from the project root, before trace): `p1/src/prep.py`, `p2/src/prep.py`.

## p1 — Yuji, 3/4 view from his left, bust, right fist thrown at the lens

Source: `p1/src/h3a_clean.png` = ref/gen/h3a.png with the lightning that was baked over the jacket and the fist
filled with the neighbouring flat colours (prep.py), so no bolt rides on a moving part. The background of the art
(speed lines, bolts) is redrawn by the shader in the art's reds and black; the traced bg layer is not shown.

Layers (back to front): bg (unused), body (jacket, hood, collar, neck; under-paint 44 px below the head, 70 px
below the fist), head (hair, face, ear to the jaw line), fist.

Skeleton, reference pixels:
- head: skull centre (450,335), radius about 200; face centre (470,440); the face's "down" leans 0.38 rad left
- neck pivot (330,590); chin (440,650); ear (235,360)
- eyes: left (428,362) half 48 x 30, slopes down to the nose; right (576,405) half 38 x 22
- mouth: centre (446,540), half 92 x 64 in the face's tilted frame, wide open as drawn
- hair: spikes from 150 to 330 px out from the skull centre, upper half
- hood: behind the head, x < 330, y 240..640, hangs from about (250,600); collar under the chin about (390,660)
- trunk: leans about a waist point below the frame (360,1230); far (left) shoulder at x < 150; punching (right)
  shoulder about (760,450), its sleeve runs to the fist's left edge
- fist: centre (1285,585), about 1070 x 910; thumb across the bottom, base about (900,880); chambered position
  (985,612) at 0.47 scale, rolled -0.5 rad
- hidden or cropped: both legs, the left arm, the right forearm (behind the fist)

Drawn pieces (not in the art): the sleeve cuff behind the chambered fist (the fist's silhouette a size up, navy,
two-tone, ink line); the fist's cast shadow on jacket and face; the chin's shadow on neck and collar; all speed
lines, the shock ring, the lightning (black core, red rim), the shards; the launch smear (two earlier exposures).

Acting. He is at full commitment, screaming, four punches without taking his eyes off the target. One function,
`ext(f)`, is the punch: 1 = thrown as drawn. Per beat (u = frames since the hit): u 0-2 hit-stop with a 10 %
overshoot, u 2-5.6 recoil to the chamber (0.52, then 0.33, then 0.06: each deeper), u 5.2-7.6 a dip of
anticipation, u 7.25-9 launch, accelerating into the next beat. After the fourth hit (f27) there is no recoil:
he drives through to f36.
- trunk reads ext 1.3 frames EARLY: leans back about the waist, punching shoulder turns away and lifts, far
  shoulder drops on the hit, lunge of 26 px toward the lens on the hit
- fist on time: travels on an arc, corkscrews 0.5 rad, knuckles flatten on impact, fingers and thumb clench,
  trembles after the hit and through the last drive
- head 0.9 frames late: chin tucks back in the coil, butts forward on the hit and rings; features slide toward
  the target; brows clamp and eyes narrow in the coil, flare on the hit; irises stay on the target; jaw sets
  (0.74, then 0.60) while he coils and bursts open just before each hit; the scream holds and shakes in the last beat
- hair: every spike 1.5-4.5 frames later than the head, by direction, then rattles
- hood and collar 3.5 frames late with a wobble after each hit; lower jacket folds flutter, harder after a hit
- world: speed lines converge on the target, stab inward on each hit and are redrawn per beat; a shock ring and
  14 shards leave the target on each hit; bolts start at the fist wherever it is, crawl out of frame and die
- camera: viewH 1010, 820, 600, 540 on f0, 9, 18, 27 (a step closer on every hit), creeping in, going back with
  the fist toward his face during the recoils, decaying shake and roll after each hit
- f0, 9, 18, 27: negative frames (u < 1.5), then a hot pop; f32-36 the frame burns to white for the cut


Second pass (after the first critique), p1:
- `src/prep2.py` (run after prep.py, before trace): fills the rest of the baked bolt on the sleeve with flat jacket
  tones and writes `masks/body_hidden.png`, so the body continues under the head only at the neck and collar (the
  stepped red blocks behind the hair came from under-paint ringing the whole head).
- face: four different hits. On each flash he flinches for 2 frames (teeth shut to 0.36, eyes screwed up, brows
  crushed, cheeks up), then the jaw drops wider than the time before (0.74, 0.90, 1.08, 1.30 of the drawn mouth);
  brows dig in further each beat. Hair spikes take the hit 1-2 frames after the skull, whip and rattle; hood and
  collar flap once per hit.
- punch: `ext(f)` holds on the target, pulls back, dips, then thrusts in the last two frames (power 4.6, so the size
  jump lands with the negative frame). Smear only while it really flies (thrust > 0.22): 15 long pointed streaks of
  the fist's own paint. The fist's shadow on jacket, cuff and face is a hard cel shape from the fist silhouette.
- bolts: each drawing held two output frames, fattest as it strikes, forks, dies; when one fires, a hard red rim
  lights the knuckles and the cheek that faces it.
- a navy patch (ellipse at 792,508 in body space) covers what was left of the bolt beside the wrist.
- known: faint smudges remain in the fist art where a bolt was filled (about 870-930, 480-520).

## p2 — the spider lilies (no figure)

Layers: bg (the whole field, inpainted under the petals), petals (11 loose petals found as isolated ink blobs).
23 plants are listed in the shader (head centre, head radius, root). Each one is its own body.

Opening (all edges hard; nothing in the reveal is a blur):
- `openAt(i)` = 1.8 f for the heart flower (925,470), then by distance from it (4.2 f at 950 px, power 0.7, +-0.5 f).
- stem: for 3.5 f before that a DRAWN line of red ink with a pointed tip climbs the (bent) stem axis; it stays
  until the drawing's own stem arrives over it.
- head: `petIn` = 6-8 pointed lobes that grow from the stem head over 5 f, curled 1.5 rad at the tips, uncurling
  past straight (about -0.2) and relaxing; they widen until they merge. `stamIn` = twice as many lobes, 1.8 f later,
  reaching 2.75 radii. The art is shown inside them. Between the petal front now and the petal front 0.3-0.65 f ago
  the picture is solid red: the petals themselves as they shoot out. Behind that the art arrives red and soaks to
  black over 4 f (`since`). The art under the lobes also unfurls: scale 0.80 to 1 and an untwist on a spring.
- ink of no listed plant: a 9-lobed scalloped front from the heart that trails the flowers (730 px per 3.2 f from
  f 5.4). Everything in view is on the paper by about f 10-11; the far corners by f 12, before the camera gets there.

Living field:
- depth from head size: far (small) plants swing fast (period about 9 f) and 0.034 rad, near (large) ones slow
  (up to 29 f) and 0.060 rad on stems three times as long.
- gust left to right (x = 0 at f13, x = 1920 at f23), each stem bends from its root when it arrives and rings back
  at its own period; a lighter puff at f26-32; a breeze of noise plus an off-period sine per plant, so the last
  second still moves.
- heads follow their stem tips 1.2-7 f late, further out later and wider; stamens quiver with a travelling wave
  scaled to the plant; weights between neighbouring plants are smooth in space and time (no seams).
- growth between the listed plants breathes patch by patch (noise phase).

Petals (art sprites, `petalSprite`):
- 21 in screen space in three sizes: 10 small, 8 medium, 3 large ones that cross close to the lens (entering at
  f4, 14.5 and 23). Each swings on a pendulum path, turns with the swing, turns over (its width closes to 13 % and
  opens again), is blown along and lifted when the gust reaches it.
- 5 more are thrown off the heart flower as it opens (from f3.4, half a frame apart), fly up and out, then fall.
- camera: close on the heart (viewH 600, rolled 0.03), pulls back to the full field by f31, nudged by the gust.
- the white of the cut clears in 1 f.

Not done: flowers do not react to a petal passing them. Known: for one or two frames (f4-6) the stamen lobes of the
heart flower show neighbouring ink as short dashes; the two top corners finish opening about a frame after f10.4.

Third pass (one review round), p2 opening only:
- the solid red flash of a shooting petal now thins to nothing by 2.4 f after a plant starts (it had grown into fat
  red rings and paddles at output 50-52);
- lobe sides bow (sine along the lobe) and waver (noise) and the lobe length is uneven, so the opening front never
  cuts the drawing with a ruler line; the front itself carries a thin red ink line until f 9-12.
p1 unchanged.

Fourth pass (after the blind critique in qa/CRITIC.md; previous shaders kept as p1/src/shot_r2.glsl, p2/src/shot_r2.glsl).
This section replaces what the earlier ones say wherever they differ.

p1:
- `ext(f)`: rebounds off the target from u 1.9, is pulled back by u 5.4 and keeps sinking until the launch (no hold in
  the chamber; recoils 0.52, 0.34, 0.17), thrust u 7-9 at power 3 (two drawn frames of travel with the smear).
  Overshoot: the fist lands 11 % over size and settles on a spring; the trunk lunges 42 px and strains (tremor) while coiled.
- each hit is a new drawing: the wrist is re-set while the fist is back (`hitRoll` 0, -0.105, +0.085, -0.055 rad) and it
  lands a little elsewhere (`hitOff`).
- head: snaps 15 px into each hit and is thrown back off it, grows 6 % toward the lens; hair tips swing further than the
  roots (lag 0.30, whip 0.24, a slow wobble per spike); jaw 0.74, 0.90, 1.16, 1.42.
- impact frames (u < 1.5 of every hit, and output frame 43): pure two-tone, black and paper white, no tint, halo, ring or
  glow: skin, hair and air turn over (ink lines white on black), the jacket keeps black ink and shadow shapes on
  white, the background is bare paper with thin black speed lines, bolts and shards are flat black. Hard cut back to
  colour. No hot pop, no teal second frame. The part ends on that impact frame and one full white frame (no fade).
- lightning: seven bolts start ON one of six knuckle points of the drawn fist (they ride its position, size and roll) and
  leave the way that knuckle faces; two crawl from the wrist over the sleeve. A bolt's first drawing throws a hard red
  rim inside the fist's edge near its root and a lit band on whatever skin or cloth it crosses.

p2 (layers now: bg, heart, petals; `src/prep2.py` cuts masks/heart.png = the central lily's petals, stem and its
upper-right stamens, by opening the ink mask and taking the component at the centre):
- bloom, f 2 to about 26 (it was 6 frames): `openAt` = 2 for the heart, then 2 + 15 (d / 950)^0.8; one head takes
  `durOf` 5.5-8 f. No window or front anywhere: `bloomSrc` scales and unwinds the plant's OWN drawing about its head:
  petal zone 0.10 (a bud) -> 1.10 -> 1, starting later for petals further round the head (they open one after another),
  stamen zone later still with a 20 % overshoot, both wound up to 1.5 rad while small.
- the heart flower is its own layer: its drawn stem climbs (f -2.5 to 2) with a red bud on the tip, then the head opens
  out of the umbel at (950,590). Every other plant owns field ink through `ownerOf` (earliest plant whose petal disc,
  1.3 radii, reaches the point, else nearest head in head radii) and opens it the same way; their stems are drawn
  lines (tapered, slightly bowed, pointed, a closed bud on the tip) that thin away once the head has settled.
- colour: ink arrives red; the black bleeds out from each head's base along the petals (ragged front, 2.3 f per head
  radius, starting 0.55 of the way through the opening); the art's red edge lines stay.
- loose petals: none before the heart stands open. The five thrown ones leave at f 7; the falling ones enter from
  above the frame from f 7 on, each at its own time (large ones at f 9, 16.5, 24).
- field: breeze lean about doubled, heads breathe 2.8 % at their own rates, petals flex against each other, stamens
  carry a wave of 4-16 px (tips trail), gust crosses once f 22-31 so heads tip in sequence left to right. Depth: while
  the camera pulls back (f 6-30) near plants close in faster than far rows (11 % of their offset), and rows drift
  sideways at different speeds.
- known: where two plants' ink crosses, the piece inside the earlier plant's disc opens with that plant; a plant's
  cell edge can cut a neighbour's petal for the few frames until the neighbour opens. Heart stamens on its left side
  are field ink and arrive with the neighbours. Small notches show on the heart's left petal tips while it opens.
