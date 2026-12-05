# a1 RIG: black, one spark, the wheel (ref/2.webp, 923x2000, reference pixels, y down)

No human figure. The cast is a wheel of light, the creature that carries it (Mahoraga: head, two brow wings,
ridges, grin, tail curled into a crescent, shoulders, chest, necklace) and the air (mist, dust, embers).
Two traced layers only (bg + wheel). Everything on the creature is posed inside the bg layer with continuous
soft-weighted deformers: the art around every part is black, so nothing has to pass over anything.

## Skeleton (measured)
- Wheel: HUB (463,734); eight orbs at r 185..195 (ORB[] in the shader), orb core r 35, scribble rings to r 58.
- Tail (the crescent): root on the crown (480,1010), runs right -> top -> left around the hub, tip (290,1000);
  band r 265..350 from the hub, 323 degrees of arc. Arc coordinate u: 0 root .. 1 tip.
- Head: front view, bowed. Neck pivot (462,1480). Crown crest x 400..560, y 1000..1160. Nose line x 465.
- Brow wings (top pair): left root (390,1185) tip (50,967), mid joint (220,1110); right root (575,1190)
  tip (900,1000), mid joint (740,1110).
- Ridges under the wings ("eye wings"): y 1200..1340, inner ends (410,1270) and (520,1270). No eyes are drawn.
- Mouth: centre (468,1405), half size (60,24), teeth row y 1395..1410. Chin 1470.
- Shoulders: (150,1500) and (780,1500); sternum (462,1640). Chest to y 1850, then black.
- Necklace tassels, roots: (318,1505) (378,1540) (462,1592) (553,1540) (608,1503), each about 65 long.

## Acting (f in 24 fps frames; beats every 9) -- rebuilt 12-05 after the critic's 6/10
The thing sleeps in the dark with its head bowed. A flint is struck twice; the second strike catches. The wheel
is wound one click per spoke. The light wakes the creature on a held camera: chest first, then head, then wings.
The wheel winds back and trembles; the head looks up at it. The notch slams; the blow lands on the skull and the
body answers from the crown down; then it chuckles and slowly raises and cocks its head. Still moving at 72.

- 0-9 spark: strike at 1.5 dies, strike at 5.0 catches and swells unevenly. Mist drifts; camera creeps in.
- 9-44.5 wheel: one spoke per half beat. Each stroke is a pointed, ragged brush tip led by a comet trail down
  the spoke (no straight radial cut). Each arrival clicks the whole wheel 4.3 degrees (spring, 31% overshoot);
  the orbs drag 1.4 f behind the hub. Flares differ per orb (amplitude, decay, bloom size, streak length);
  later ones brighter, the 8th the biggest and longest. The crescent catches light along its length 20-46,
  root to tip, with a moving glint at the front. Hub disc: traced grey bands suppressed, smooth bloom instead.
- 35-47 camera tilts down and settles; from 48 only a slow push (-70 vh to 76) and hand-held drift.
- 38-50 light runs down the body. 42 chest inhales (stretch 3.8% from the bottom), 44-51.5 head lifts 40 px,
  43-51 left wing rises from its droop, 44.5-52.5 right wing (tips 3 / 3.5 f late), 42.5 / 44 shoulders rise
  (left first), jaw parts 44-51. Tassels follow the chest 5 f late.
- 46-48.5 wheel winds back 10 degrees, trembles wound to 51, the top orb is marked brighter to follow.
  47-50 head looks up (-12 px), leans and rolls toward it, wings lift more, jaw clenches, tail tightens.
- 51-54 the notch: accelerating turn through 45 + 10 degrees, three smear frames (shutter samples).
- 54 impact: wheel overshoots (+4 deg at 55, -2 at 57.5, +1 at 60). Head driven down 42 px in ~1 f, rebounds
  past rest at 57.6, settles ~64; roll and lateral wobble; torso rocks. 54.9 left wing slammed down then springs
  up past rest (1.6 Hz), 55.7 right wing (1.25 Hz, looser) + twitch at 63; ridges 0.5x, 2 f late. 54.3 jaw drops
  (snap to ~1.5) and closes late to 68. 54.5 / 55.6 shoulders drop with overshoot (own springs). Chest compresses
  on the hit, exhales 56-66, re-inhales 66-75. Tail whips 0.13 rad, tip 6 f late. Tassels swing wide (damp 1.6)
  and keep a sway to the last frame. Camera jolt, follows the head drop 1.5 f late.
- 58 and 65 chuckles: jaw, grin width, chest, shoulders (right 1.1 f late), head bob.
- 62-72 it raises its head 9 px and cocks it 0.026 rad; left wing lifts, right wing lifts (own ramps).

Chains: hub -> spokes -> orbs -> orb scribble; chest -> shoulders; chest -> head -> wings -> wing ends;
head -> ridges, face, jaw; head -> tail root -> tail tip; head -> (2 f) wheel; chest -> necklace -> tassels.

## Drawn in code (not in the art)
The spark and its streaks, embers and notch sparks (ballistic, with gravity), stroke heads, orb flares, the
pulse ring, breath from the mouth, mist, dust.

## Round 2 (12-05, after the critic's 4/10): what changed
- Masses, not a slab: bodyInv applies the head's drop, sway and roll late across the brow wings, by a delay field
  (0 at the skull, +2 f at the wing roots, +4 f at the tips; none on the crest, crescent and wheel). Head hit is
  60 px; shoulders answer at 55.8 / 56.4 with overshoot (own springs); tassels swing on their own frequencies and
  settle in 6-8 frames (re-kicked lightly by each chuckle). Chest still leads (42), head lift now 45-52.5.
- Face acting: lookUp() 45.8-53.2 raises brows and eye ridges 11 px and clenches the jaw; laughKey() at 58 and 65
  (heh-heh flutter) pushes the cheeks up, squeezes the eye ridges down, widens the grin and opens the mouth.
  The open mouth is DRAWN: a dark cavity under the art's upper teeth, the lower teeth are the art's own row
  mirrored, the lip and chin travel down (also a 17 px shout on the hit 54.3-60). Head cock 61-71.5 is 0.155 rad
  (~9 deg) plus a 14 px drift; the roll shears the neck and reaches the crown and wheel at 35%.
- Reveal: camera tilt ends at 43 and holds (push only -35 vh to 76). A light front runs down the forms at an even
  pace 43-50.5 with a 70 px edge and a bright rim; wings twitch (44 / 44.4) and the brow flinches (45.4) as it passes.
- Cel pass on the body below the crescent: local average tone (8 taps at 15 px) thresholded into shadow / light /
  highlight tones measured from the art, ink kept where the art is much darker than its neighbourhood; the teeth
  keep their own drawing. The bust tapers into the dark (side margin widens downward, noisy edge), bottom into mist.
- Notch: wind-back 10 deg with snap overshoot at 45.8, trembling hold to 51; turn 51.4-54 cubic; no shutter blur:
  drawn arc smears with dry-brush speed lines only between 51.4 and 54; the orbs stop dragging behind the hub
  during the landing so 54 lands on one sharp frame; overshoot 0.085 rad, rock back. Hub white-out removed (ring
  starts outside the wheel at r 290; the clack no longer brightens the traced hub disc).
- World on the hit: a mist ripple front runs outward (and lights the mist), dust and specks kick out then float up,
  dust puffs and grit thrown off both ridge tops at 56.2 / 56.8, a light pulse runs out along the ridge tops 55-57.5.
