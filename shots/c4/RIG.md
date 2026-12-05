# c4 Stop-time: rig and acting (72 f at 24 fps -> 90 output frames; cuts at f 9, 18, 27, 36 = output 12, 23, 34, 45)

No whole figure appears in this shot: five close-ups (a fist, an eye, a hammer and nail, a beast's eye, two eyes).
Each part is its own engine shot; `f` below is the part's local frame. p2, p3, p4 add 0.6 / 0.4 / 0.2 to `f` so the
30 fps samples sit where the 24 fps cut really is; p1 is rendered with one extra output frame (12, 11, 11, 11, 45).
Masks: `python3 shots/c4/mk2.py` (p1, p2, p3) and `mk.py` (p5 iris and halo, source hardening).

Cut openings differ on purpose: p1 one pure white frame, p2 and p3 hard cuts with no flash, p4 one inverted frame,
p5 hard cut. No half-transparent white veils anywhere. Output frame k of a part samples f = 0.8 k (+ the part offset).

## p1 fist (c3c.png) - back of a right fist, 3/4 from below, forearm leaves the frame bottom-left
Skeleton (ref px): forearm exit PIV (700,1080) · wrist (800,700) · fist centre (930,400) · knuckle row y 60-300,
x 560-1340 · thumb base (1330,480), tip (1120,400) · little-finger knuckle (1250,170) · torn wrap ends at (600,430)
and (950,925). Layers: bg (rubble, inpainted), arc (drawn lightning, colour key), fist (GrabCut: skin, wraps, sleeve).
Acting - the punch lands in the lens out of the white, settles, then squeezes:
- f0 pure white. f0.5 arrival: the fist fills the frame 1.5x and settles back over four output frames (camera), the hand
  itself overshoots 24% along its path and rings, wrist 0.9 f late; solid white shock lines for two frames; rubble jolts,
  chips and dust fall; wrap ends flap from the arrival.
- f4.3-5.8 squeeze (TS): fist closes 7%, knuckle row rises 15 px, thumb presses down (0.125 rad), little finger a
  half-frame late, wrist wrap bunches, knuckles blanch; one overshoot (30%) and back by f6.8; small camera punch and a
  lightning surge on it; wrap ends whip from f5.3 and ring out; arm trembles from f5.7.
- lightning unchanged: two copies of the arc layer crawl in sectors that switch every 1.3 f; cyan rim on the hand.

## p2 Yuji's eye (c4a.png) - left eye, extreme close-up, glaring from under the brow
Measured: iris disc cut by the lid chord (877,550)-(1252,442); pupil (1046,512); upper lid edge through (1064,498),
normal (0.277,0.961); eye white 650-1600 x 340-770; nose-bridge creases around (420,640); fringe spikes hang from y 0.
Layers: bg (face), eye (white), iris (hull under the lid). The drawn iris is painted out in the white's colour.
Acting - hard cut in; the eye gets there first:
- f0-1.5 looking away, pupil wide; f1.5-2.8 saccade with 9 px overshoot; f2.5 head follows (pan, roll, spring).
- f2.5-3.9 brow slams down 32 px with overshoot and keeps creeping (+5 px) through the hold; the lid follows one output
  frame later and only narrows 9 px, so the pupil stays in view; lower lid and scarred cheek push up 20 px after that;
  nose bridge scrunches.
- f3.6-5.2 pupil pinches to 55% about a point below the lid edge (a pinpoint, never a notch).
- The iris rides the same face warp as its painted-out hole, so no crescent of the old position can show.
- fringe shivers on the settle (from f3.6, each spike its own amount) and again on the twitch; f6.4-7.7 one iris twitch;
  slow camera creep through the hold; ink concentration lines close in with the glare.

## p3 hammer and nail (c4b.png)
Measured: hammer face centre (932,638), pivot (hand, out of frame) (2050,250), reach 1130; handle flex point (1560,250);
nail head (930,700); flame base (930,1090); nine sparkle centres (SPK[] in the shader).
Layers: bg (speed lines only), burst, spark, flame, nail, hammer (connected components of the white art, see mk2.py).
- hard cut in, no flash. f0-0.9 hammer still rising; nail stands 58 px proud with a small flame.
- f0.9-2.75 swing: accelerating arc, handle flexes, 3-ghost smear; the face meets the proud nail head at f2.75.
- f2.75-3.6 the nail is driven home in one output frame (58 px), the hammer rides it down, recoils 0.03 rad (about
  35 px), hangs, settles, with a tiny second bounce; nail rings 7 px side to side; the blow lights a tight white spot.
- burst scales out from the nail head with overshoot and ragged rays; flame is blown out sideways by the strike and curls
  back in past rest; sparks thrown 0.3 f later, spinning; 10 shards fly and fall; camera drops with the blow.

## p4 Divine Dog's eye (c4c.png) - one layer, posed by warps (flat black fur lets regions slide)
Measured: eye centre (1000,480), slit pupil (988,500), upper lid edge through (1000,440) normal (0.335,0.942),
muzzle (380,860), nose (360,800), teeth below y 905.
- output frame 34 is the drawing inverted (the cut); f0-2.6 pupil dilated, eye dull, drifting down-left; f1.2-3.2 the
  eye widens a little (brow lifts 9 px): anticipation.
- f2.3-3.4 saccade to centre; f2.5-3.9 pupil pinches to a slit.
- f2.6-4.4 snarl: brow drops 46 px over two output frames with overshoot, lower lid tightens 18 px, nose wrinkles up
  30 px, camera tips down to the mouth; f3.3-5 lip peels (teeth 36% taller); f3.4 the head lunges.
- f3.2 bristle wave starts AT THE BROW and runs outward at 330 px/f (40 px radial, tufts fan sideways): tufts by the eye
  first, outer coat 1-2 frames late; hackles stay raised, ease 25% by f8.6. The eye blazes f3.3-4.7, with the bristle.
- always: every tuft wags across its root on its own phase; from f4 the growl shakes the frame and the jaw.

## p5 Gojo's eyes (c4d.png) - front view, both eyes
Measured: irises (469.6,659.1) and (1469.8,660.2), r 126; upper lash line y = 516 + k dx^2 (k 0.0038 toward the nose,
0.0019 outward); skin above the lid stretches from y 395; brows y 330-400; drawn cloth edge y = 60 + 185 xn^2.
Layers: bg, halo (cyan on the eye-white), iris. Drawn in code: the blindfold cloth (black, the art's lilac folds), the
lowered lids (the art's own lash line carried down, iris clipped and shaded under it).
- f0.4-2.6 the cloth is hooked and tugged (right edge lifts 18 px); f2.6 yanked: fast, slowing (1-(1-s)^3 over 7 f), the
  left side two frames behind; edge wrinkles scale with its speed; fold stripes are fixed in the cloth and rise with it.
  The Six Eyes glow through it on the beat. The camera pushes in (vh 1040 -> 850) and down so the art's own drawn cloth
  at the top is out of frame by f10 (output 57).
- fringe: pinned 18 px low and splayed under the cloth; each lock pops when the edge lets go of it (f4.4-7.8, noise per
  lock), overshoots and rings; drifts afterwards.
- lids: heavy (66 px) under the cloth; right opens from f5.6, left from f7; relax 10-12 px; one blink f20-24 (two frames
  apart); narrow slightly against the light (left from f24.5, right from f26). Brows lift as the eyes open and again
  with the light.
- eyes: look down-left under the cloth, come up to the lens f7.4-10 (left eye a frame late); pupils pinch f8.4-13.4
  (right) and f9.4-14.6 (left); flicks aside at f15.6 and f23.8; beat with the pulse.
- f18-35 the light builds: halo, flare line, turning rays; hair and brows are pushed away from both eyes (30 px beside
  them, fluttering). White grows out of the irises: bloom (f27), streak along the eye line (f28-31), then the frame;
  forced pure white only on the last two output frames (f34.2).
