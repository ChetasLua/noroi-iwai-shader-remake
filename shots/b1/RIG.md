# b1 rig: chibi Gojo asleep on the grass (ref/4.jpg, 1080x1920, reference pixels, y down)

One figure, seen from above and a little from his feet, lying on his back on a hillside: head at the left, feet at
the right, face turned up and to the upper right. Blindfold over the eyes (no eyes to drive), a small smile line
under it. Story (header of shot.glsl): asleep, breathing, a sleep bubble swells on every beat, a butterfly lands on
it at 45, it pops at 54, he startles off the ground with his whole body, lands, scratches his belly and sleeps on.

## Skeleton (measured on gridded zooms of ref/4.jpg)
- Head: skull/hair centre HC 450,960 (hair spikes radiate from about r = 95 px to tips at r 160-200: top spikes
  465,800 / 583,848 / 330,848, left spikes 265,913 / 255,1000, low back spikes 300,1070 lying on the grass).
  Face centre about 525,1035. Blindfold top edge 420,1010 -> 590,930. Neck 588,1072. Ear 440,1085.
  Mouth (smile line) 532,994, half width 28, axis (0.97,-0.23). Nose (hidden under the blindfold) 574,981.
  Blindfold knot tails on the grass 398,1098, root 438,1096.
- Trunk: chest 600,1090, belly 590,1140; jacket from x 474 to 703, y 1037 to 1246.
- His left arm (upper right): lies along the top edge of the jacket. Shoulder 627,1068 (sleeve tapers to a point
  under the jacket at 623), elbow 664,1071, wrist 684,1073, fist 700,1075. Mask 623-717 x 1052-1103.
- His right arm (lower left): shoulder 506,1163, elbow 486,1176, wrist 464,1188, fist 434,1194.
- Leg A (upper right, boot toe up): hip 700,1150, knee 722,1150, ankle 757,1140, toe 768,1105.
- Leg B (lower, sole toward the lens, foreshortened): hip 630,1182, sole centre 638,1218.
- Hidden: eyes, most of both legs under the jacket hem, the far side of the head.

## Parts (masks/, one shared palette "gojo"), back to front
arml (traced but NO LONGER PAINTED: kept only for its distance field), head (continues 26 px under the collar),
armr, legb, lega, body. `text` (GOJO lettering) is never painted; the background is inpainted under it.
Masks lega/legb/body/armr were closed (13 px) and the grass blades the art draws over the hems were cut out of them;
the cut pixels are refilled from the part's own colours through `"hidden": masks/<part>_hid.png`, so hems are one
closed line with no teeth (originals in masks/orig/). Palette merge 8, min_area 2.5.

His LEFT ARM is DRAWN in the shader for the whole shot (README 2b), one design throughout: sleeve = two capsules
(shoulder 634,1081 -> elbow 27 px -> cuff 21 px, radius 18.5/18) in the jacket's two flat tones split on the side away
from the sun, an elbow crease that appears with the bend, the art's ink line (melting into the jacket only where the
jacket is under the shoulder root); fist = oval (17x22.5, longer when open) in skin with a shade crescent, the art's
red-brown skin line and two finger lines. At rest it matches the traced arm's place and size. It casts its own
shadow. Cloth (jacket, legs, right sleeve, blindfold) is remapped in the shader to two flat tones plus ink
(`celCloth`): the traced classes were blotchy.

Drawn in the shader: the left arm (above); the smile line (scrunches into a wince with end ticks at the pop) and a
mouth that grows in as a short closed line, opens through an oval and closes again (snore, mumble, gasp, smack);
the union ink line round the posed figure; two jacket folds beside the scratching fist; the ground: within 42 px
of him the art's blocky baked shadow is replaced by grass mirrored from outside the band, and one soft shadow is
cast from the POSED head, body, legs and drawn arm (breathes, spreads and lightens in the air, snaps back on the
landing); bubble, broken pop arcs, droplets, wet glint on the nose; butterfly; seeds.

## Acting (f = 24 fps frame, beat = 9)
He is deep asleep and content; only the pop reaches him. Every part runs on its own clock and lag.
- Breath every 18 f (slow in, quicker out), belly +9 %, chest +6 %, body ride +8 %. Chain: belly swells first, chest 2 f later, shoulders ride 1 f late,
  head tips back 3 f late and sinks 2.4 px 4 f late, hair 4.5 f after the head; arms roll outward on the in-breath (right arm 3 f, left 2.5 f
  late), the right fist curls on the in-breath 2 f late; leg A's boot rocks at the ankle 3.5 f late and its knee
  4.5 f late; leg B's foot rolls on its own 26 f clock scaled by the breath 6 f late. Hips stay down.
- Wind: two gust fronts cross the hill left to right (from t 0 and t 1.5 s). Grass leans with each front and
  springs back past rest; the hair spikes bend one after another as the front reaches each spike root (tips bend
  most, low back spikes on the grass barely); knot tails flutter; seeds drift.
- 9-17 dream: leg A's boot waggles. 17-23 head lolls back and settles. 19.5-26 he mumbles; right wrist twitches
  (20.5). 28-34 right fingers curl. 30-36 leg B scrunches. 38 left fist twitches.
- 6-45 butterfly flutters in; 45 lands: the bubble dips and bobs twice under it; mouth twitches; 46.5-52.5 leg A
  toes wiggle.
- 54 POP: broken arcs burst and are gone in 3 f, droplets of mixed sizes arc and fall, wet glint on the nose,
  grass ripple, camera jolt. Butterfly hangs one frame with wings flat open, then is thrown up, tumbles, and
  flutters off erratically.
- 53.6 one frame of squash (anticipation). 54.2-57 STARTLE, staggered: the head leaves the ground first, the
  body/shoulders 1 f later, the arms 1.6 f, the legs 2-2.2 f (16 px up, 6% larger: toward the lens; the ground
  shadow separates and thins); the face scrunches (squashed 8 %, wince line) and relaxes over 4-5 f;
  the camera jolt is small so the figure, not the camera, moves; left arm flings up (-0.55 rad), right arm flings out, leg A kicks straight
  at hip and knee then ankle, leg B kicks its sole at the lens; mouth gasps; hair whips up, knot last.
- 57-58 fall, 58.2 land: belly flattens and widens, head sinks into the collar, grass flattens outward in a ring;
  one small re-bounce 59.4-61.2 and a smaller one at 62, head and hair arriving late each time.
- Drawn left arm: flings up at the shoulder (-0.78 rad), elbow 0.6 f later, hand 1.2 f later with fingers splayed;
  59-62 comes over: shoulder turns down 1.12 rad, elbow folds 1.2 rad, fist lands on the belly with a wobble.
- 62-71 three scratches with a slowing rhythm (shoulder, elbow, wrist each later, fingers open on each stroke and
  curl between), the jacket drags and dents under the fist and two folds bunch beside it, leg A kicks along 1.5 f behind like a dog, mouth smacks, head nods and sinks.
- 63 on: a deeper sigh, limbs sag, right fingers relax, a new bubble starts.
Camera: slow push, hand-held drift, breath sway, jolt at the pop, a smaller one at the landing.
