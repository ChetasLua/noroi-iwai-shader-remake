# g1 Snow: rig and acting

Art: ref/gen/g1.png. One figure (Yuji), full back view, about 222 px tall, hands in pockets, alone in the ruined
city at dawn. No second figure exists in the picture. Everything else in frame is world: snow, sun, rebar, ground.

## Skeleton (reference px)
- head centre 957,651 (hair 934..984 x 633..668), neck 958,671, collar top y 672
- shoulders L 936,686 / R 982,687; elbows L 927,722 / R 988.5,722; wrists at the pockets L 934,749 / R 980.5,749
- waist 958,736; jacket hem y 750..759 (two tails, vent at x 958); pelvis 958,760
- hips L 948,760 / R 969,760; knees about y 802; ankles L 944.5,846 / R 974.5,846; soles y 852
- hidden: face, both hands (only pale wrists show), so cheek, ear, hand and lifted sole are drawn in the shader

## Layers (masks/make_masks.py builds them by colour)
bg (inpainted) | flakes (the painted snowflakes, never painted, so the bg is filled under them) | rebar |
legl, legr (hem to sole, 10 px under the body) | body (torso + tails; under head and arms) | arml, armr | head (hair + neck).
Legs, body and arms share the palette "yuji".

## Drawn pieces
- right hand (1.5 px per unit, about 24 px long): seen edge-on, palm to the sky, palm + two fingers + thumb standing off
  the palm, two-tone, thin ink; painted behind the body so it leaves the pocket. It turns palm-up as the forearm opens.
- sleeve: the mask of the right arm tapers to 7 px at the wrist (the pocket hid the rest), so once the arm is out the
  forearm is widened from its outer edge to an even sleeve (SLV_K), with a drawn cuff band and elbow folds. The hand is
  drawn in unwidened coordinates (gPH) so it keeps its proportions.
- cheek/jaw under the hair and a small ear over it, growing with the head turn
- sole of the lifted right heel; contact shade under both shoes
- snow lying on shoulders and hair at the start (uneven dabs), thrown downwind as a short spray when he shivers
  (f31-36); three new flakes land and stay after the gust (left shoulder f51, hair f57.5, collar f62.5)
- heel snow burst (behind the shoe), breath, the one caught flake
- cast shadow sampled from the posed parts, the raised arm and hand included
- cut-out fringe: light rim pixels of the suit layers are removed (body) or repainted as cloth (legs, arms)

## Acting (f in 24 fps frames; output frame = f * 1.25)
He is cold, quiet, a little lost; he waits for the sun.
- Breath out at f3, 15.5, 32.5 (torn away by the gust), 47.5 (long, as he sees the flake), 66.5 (small, onto the
  flake): no fixed interval, each its own depth. Chest and shoulders fall with each and refill slowly. The mist is
  painted BEHIND the figure, starts at the far cheek and only shows once the air carries it past the head.
- f3-9 small dip, f7-18 weight onto the left leg: pelvis 10.5 px left, left hip up, shoulders counter-tilt 1.5 f later,
  head rolls 3 f later, hair and tails later still; left elbow eases out. f11-17.5 the unloaded right knee gives
  and the heel leaves the snow (drawn sole).
- f26-32 gust from his left. Pushed right first, then leans into it about the planted feet; f27.5-30 the heel comes
  down (snow burst); f29-34 shoulders hunch, head sinks and turns away, elbows press out; hair spikes bend first
  (f-1), jacket tails flap at f-3, trousers billow at f-4.5; shiver f32-43 throws the snow off. Hanging rebar
  swings, spindrift runs over the ground, flakes become streaks.
- f38-52 gust dies, he straightens (hunch gone by f48), lean rebounds at f48.
- f33-64 one bright flake comes over his head from the left and sinks to his right (it never crosses him, no glow on
  the figure). f42-48.5 the head turns right to it (cheek, ear), f44.5-52 tips toward it.
- Arm (retimed after the first critique; 21 f = 26 output frames from first move to arrival):
  f39.5-45 anticipation (antAt: body dips, right shoulder drops, elbow flares in the pocket); f41.5-54 the right
  shoulder lifts; f43-48.5 the elbow breaks out and folds, the hand is dragged out of the pocket (shown f44-48);
  f43-58 the shoulder swings out while the weight goes onto the left leg (f43-55), the chest tips against the arm,
  the left elbow gives; f49-64 the forearm unfolds (half linear, half eased, so it has no fast middle), the wrist
  trails (f46.5-52) and levels f55-64.5, the fingers uncurl last (f57-66); small overshoot and settle from f64.
  f64 the flake lands: palm sinks and comes back, fingers curl. f65.5-72 he draws the palm in and up to look at it
  (elbow, shoulder, wrist, far elbow and chest all still travelling on the last frame); breath and slow drift on top.
  Head: turns to the flake f42-48.5, tips toward the hand f46-55 and further f64.5-71.5.
- Feet: each leg is solved from its fixed ankle to the hip the pelvis gives it; shoes never slide.
- Camera: dolly 1080 -> 780 px view height (a creep; travel cut by a third) with depth parallax, hand-held drift,
  buffeted by the gust, follows his head a little. Dawn warms and the sun rises 5 px over the shot.
- Snow: far and mid depth behind him, one depth in front (dimmed where it crosses him), big soft near flakes that
  are kept off the figure.
- Last pass: right shoulder lifts from f47.5 (ahead of the elbow at f49), spine tips left against the arm, left elbow
  gives and settles; after the catch (f64) the forearm sinks f65-71, fingers close f66-71.5, head turns and tips on
  toward the palm f63-70. Jacket tails and trouser cuffs snap further downwind and swing back twice (f44-50).
  The gust crosses the frame from the left over about 7 f; every flake has its own slant and streak length; the
  near flakes are soft, rimless, slightly oval and tumbling. Breath puffs are larger and whiter.

## Second animator pass (after qa/CRITIC.md)
- Root cause of the "limp hand, then a pop": the arm took the chest turn through the soft waist blend (invChest), which
  sheared whatever hung beside the hip and left a second image of the fingers. Once out of the pocket (outw) the arm now
  takes the chest turn rigidly; the elbow is solved rigid-first; the drawn hand exists only on the rigid branch.
  fwdArmR mirrors this (the flake lands on the true palm).
- Chain on the weight shift: chest reads the weight 3 f late, head roll 5.5 f late.
- Idle wind: every hair tuft flutters on its own phase with a breeze that comes and goes, jacket tails and trouser
  cuffs never hang dead; the gust still dominates f26-52.
- Drawn: three creases on the jacket back toward the raised shoulder (f46-55), heel dent and four crumbs of snow as
  the heel peels (f12-21), warm rim on the sun side of hair, left shoulder and left sleeve, warm tint on the palm.
- Cast shadow is visible from frame 0 (0.30 + 0.30 * warm), bluer; it carries the arm.
- Breath: larger, rises faster into the sky, soft edge, light blue under-shade so it reads on the bright horizon.
- Snow: the in-front layer is smaller, blurred and less opaque, near flakes softer and rounder, both streak far less
  in the gust; ground spindrift only runs during the gust. Caught flake a little larger with a faint blue edge.
- Sky: where the traced sky is nearly one colour above and below, its steps are blended (4 extra samples); buildings
  and cloud edges stay crisp. Coarse bands remain.
