# f4 Sukuna vs Mahoraga: rig and acting (72 f = 4 cuts of 18 f, beats on 0 and 9 of every cut)

Four cuts, each an engine shot of its own (`p1`..`p4`, `f` counts from 0 in each). The masks are cut by
`tools/masks.py` (run from the project root). All coordinates are reference pixels of the 1920x1080 key art, y
down (p1 traces a 2x copy of `f4a.png` so thin ink survives; its shader works in 1x pixels through a macro).
Angles: positive = clockwise on screen (the engine's `turn`/`bend` convention).

Characters: SUKUNA is cocky and playful, enjoying the fight: he moves late and lightly, grins, laughs.
MAHORAGA is a machine of weight: slow wind-ups, huge whole-body swings, a grin that never changes shape but
a jaw that bares further. They never share a clock: Mahoraga's curves are slower and heavier (spring 1.2-2 Hz,
long lags), Sukuna's are quick and springy (1.6-3 Hz, short lags).

## p1  `f4a.png`: the blade sweep and the duck (wide f0-8, close on Sukuna f9-17)

Mahoraga, 3/4 front, wide horse stance, blade arm (his right, frame left) thrown out flat to the left.
| part (layer) | skeleton |
|---|---|
| hips / waist (`m_low`, `m_torso`) | waist pivot 1470,600; hips 1470,620 |
| feet (planted, in `m_low`) | frame-left foot 1000,990 (shin from 1100,870); frame-right foot 1850,940 (knee 1760,840) |
| head (`m_head`) | neck 1490,445; face 1490,385 r 90x70; mouth 1488,402 half 32x12 (bared teeth); eyes 1455,378 / 1525,372 (tiny, kept) |
| wheel (`m_wheel`) | hub 1492,180; root on the head 1490,300 |
| blade arm (`m_armr`) | shoulder 1335,385; elbow 1120,352; wrist 880,345; blade tip 290,420 |
| claw arm (`m_arml`) | shoulder 1655,385; elbow 1760,425; wrist 1795,480; claws to 1830,520 |
| loose | white sash tail 1430-1520 x 610-790 (root 1475,612), pants hems 780-900 |

Sukuna, side/3-4, crouched low under the blade, right hand planted, left arm flung back for balance.
| part | skeleton |
|---|---|
| body (`s_body`) | hips 300,880; feet planted 70,1000 and 720,975 (robe covers the legs) |
| head (`s_head`) | neck 450,748; eye 468,688 half 13x6; mouth 505,712 half 22x9; hair root 455,665, spikes to 80 px |
| balance arm (`s_armb`) | shoulder 345,615; elbow 220,605; wrist 125,665; hand to 70,700 |
| planted hand (`s_hand`) | palm 455,1015, wrist under the sleeve 440,950 |

Acting:
- Mahoraga, one swing function `maSw(x)` (-1 wound .. +1 through, snap overshoot) read late down the chain:
  hips f, chest f-1, shoulder f-1.5, elbow f-2.5, wrist/blade f-3.5, head f-3, wheel f-4.5, sash f-5.
  f0-2 still coiling: chest leans back (+0.055), blade arm raised 0.30 rad and foreshortened (swinging from
  behind), elbow cocked 0.40, blade trailing. f1.5-5 the whip: hips lead and sink 13 px into the stance
  (knees give, feet stay planted), chest swings through, the arm unrolls from shoulder to blade tip, overshoots
  below level and settles; the claw arm flings back against it; the head follows 3 frames late and turns toward
  Sukuna (features slide 4 px); jaw bares wider on the strike (f2-9); the wheel lags and wobbles; sash and pants
  hems swing late. The white arc trails the blade from f2 to f7.
- Sukuna, own spring (`spring(f,3,1.6,5)`): f0-3 he is still up off his crouch (30 px, leaning back, hand in the
  air, balance arm low), a small rise at f1 is the anticipation; f3-5 drops under the blade: body falls fast and
  overshoots below the drawn pose, recovers slowly; the hand slaps flat on the ground at about f4.8 (splay, contact
  shadow) and stays planted while the body keeps sinking; the head ducks chin-down 3 frames late; the balance arm
  flings up and overshoots (shoulder, then elbow, then the limp wrist); hair is blown flat by the passing blade then
  springs back; robe hem bounces. Close (f9-17): he lifts his head to watch the arc thin overhead (eyes lead up,
  head 3 frames later), and laughs twice (jaw open at f10 and f13.5, chest heaves with it), hair still settling.

## p2  `f4c.png`: tight on Sukuna, lunging right (f9 snap in on the grin and claw)

Sukuna in profile facing right, layers `s_body`, `s_head`, `s_hand` (Mahoraga's layers exist but are off frame).
| part | skeleton |
|---|---|
| body | hips off frame 150,1000; chest 300,700; scarf 290-480 x 360-620; sleeve ends 0-300 x 280-560 |
| head | neck 470,590; face 545,470 r 110x120; eye 595,462 half 19x13 tilt 0.55; mouth 565,528 half 40x24; ear 470,440; hair root 500,410, spikes 220 px |
| claw hand | wrist 625,690; index knuckle 735,585 (tip 870,550); middle knuckle 765,625 (tip 880,630); ring curled 790,660; thumb root 700,725 (tip 830,745) |

Acting: f0 he arrives from the left already moving (overshoots his mark, settles). Hips lead: body pitched back
by the drag (-0.04), then pitches forward (+0.035, snap) at f1.5-5. Head whips back on arrival (lags 3 frames,
-0.07) then drives forward. The claw hand trails (wrist cocked back) then whips forward 1.5 frames after the body
and reaches, fingers splaying open; f9+ the claw slowly tightens, index first, then middle, ring, thumb last.
Eyes lead toward Mahoraga (iris slides right 2.5 px at f8-10) then the head turns into it. Grin: teeth clench on
arrival, then he laughs (jaw opens at f10.5 and f14; the eye squints with each laugh, chest heaves). Hair, scarf
and sleeves blow back in the wind of the lunge, the tips 6-8 frames late with per-lock flutter.

## p3  `f4b.png`: the palm closes on the slash and holds it

One huge clawed hand (Mahoraga's) seen close, layers `base` (palm + forearm), fingers `fa` (thumb, top),
`fb` (top finger), `fc`, `fd`, `fe` (curled fingers, top to bottom). The slash crosses at K = 880,572 along
(0.901, 0.434); it is redrawn in code exactly where the art has it so the hand can move against it.
| part | pivot (finger root on the palm) |
|---|---|
| fa thumb | 1240,90 |
| fb | 840,230 |
| fc | 430,470 |
| fd | 470,690 |
| fe | 600,880 |
| wrist (in `base`) | 1380,560, forearm to the right edge |

Acting: f0 the hand is open (each finger thrown out away from the grip, the thumb lifted); the fingers slam
shut one after another (fb f0.3, fc f0.8, fd f1.3, fe f1.8, thumb f2.4), each overshooting into the blade and
settling, the palm recoiling back along the slash with a scale punch. Held: the fingers tremble at their own
rates, the forearm tendons flex (wrist bend), the cracks pulse. f9 the slash shoves: the hand is driven back
along it 34 px, fingers lose a little grip (open 0.06) and re-clench one after another (f10-13).

## p4  `f4c.png` wide: the wheel turns, both coil, both lunge, white out

Same art and skeleton as p2 for Sukuna, plus Mahoraga facing left:
| part | skeleton |
|---|---|
| Mahoraga body (`m_body`) | hips off frame 1650,1050; chest 1450,700 |
| head (`m_head`) | neck 1330,620; face 1230,470; mouth (teeth) 1210,555 half 50x30; feathers to 1040-1640 |
| blade arm (`m_arm`, under the body at the shoulder) | shoulder 1610,440; elbow 1850,370; wrist 1800,235; blade tip 1490,265 |
| wheel | hub 1271,172 on its tilted plane; rides the head |

Acting: f0-3 the wheel clicks one notch (45 deg, overshoot): Mahoraga's whole body shudders with it (jiggle),
head jerks up; Sukuna's eyes flick up to the wheel and his head follows. f4-8 both coil, each their own way:
Sukuna leans back, head drops and pulls in, the claw draws back with the wrist cocked; Mahoraga twists back,
lowers his head, clenches the jaw and draws the blade arm back (shoulder, then elbow, then the blade lagging).
f9 both lunge (the halves slide toward the centre): Sukuna pitches forward, hand thrusting ahead of him with the
fingers splaying, jaw wide; Mahoraga's blade arm comes over toward Sukuna (shoulder first, elbow 1.5 frames, the
blade 3 frames late), head drives forward, jaw roars open; wheel lags. White out on the last two frames.

## Build notes

- 90 output frames = 23 + 22 + 23 + 22: `render.mjs` gives every 18-frame part 23 frames (round(22.5)), so p2 and
  p4 start half an output frame late (`f += 0.4` in their shaders) and their last frame (`frames/0022.jpg`) is
  deleted before `join.py`. Re-render p2/p4 the same way.
- p1: the background trace kept a white slab of the blade arm at 700-1000 x 300-386; the shader fills it from
  the sky mirrored about y 282. p4: the blade tip was traced into `m_head`; the shader cuts that wedge out of the
  head and paints it with the arm pose (`bladeTip`).

## Revision 2 (after the blind critic, qa/CRITIC.md): what the shot does now

- **Flashes.** All the milky white veils at cut starts and mid-cut (p1 f0/f2/f9, p2 g1, p3 f0/f2/f9, p4 f1/f10) are
  gone: cuts are hard. Impact frames only on hits: p3 one inverted frame when the grip locks (f4.45-5.15, output 51);
  p4 one inverted frame on the collision (f15.2-16) and then a hard smash to solid white (f >= 16, last 2 frames). The
  p4 rim-heat fog toward the clash point is cut to 0.35 of its old strength; the wheel click glow is tighter.
- **p3 grab, now keyed on the critic's timing.** f0-3 the hand is thrown OPEN (each finger 150 px out from the grip,
  turned 0.3-0.4 rad, 10% longer; a 0.14 extra spread as anticipation just before the snap) while the blade arrives
  (the palm slides 30 px along the slash into place by f4.8). The hollow of the palm left behind each finger is drawn
  (palm shadow colour darkening away from the grip, three ink creases). f3.0-5.0 the fingers slam shut one after
  another (fb 3.0, fc 3.2, fd 3.4, fe 3.6, thumb 3.85), each in 1.2 frames accelerating; while a finger slams it is
  drawn as a SMEAR (three trailing copies along its path, flattened to the hand's light tone with dry-brush streaks).
  They crush 0.3 past the drawing and settle into a held clench (-0.06) with a damped wobble; from f4.2 a strain
  tremble (up to 3.9 px per finger at its own rate) and three drawn tendons (tapered ink strokes with a light ridge)
  rise on the forearm. Camera punch, shake, crack glow and spark bite are retimed to the lock at f4.6-4.7. The shove
  at f9 (slip and re-clench) is unchanged.
- **Sukuna's faces.** A drawn open mouth (`mouthOpen` + `paintMouth`: the lower teeth row, lip and chin drop along
  the bite line, the gap is painted as dark throat, tongue low and an ink edge on both rows; the mouth also widens).
  p1 close: eyes track the arc overhead left to right (f8-15), the grin widens (f9-12) and both laughs open the mouth
  (6.5 px). p2: on the lunge (f1.2-4) the brow drops 5.5 px and the eye narrows, the mouth stretches open 13 px, eases
  shut by f9, then opens with each laugh; hair now lags the head by 2.5 frames (head angle sampled late). p4: a snarl
  key on contact, f10-13 (brow down, mouth open 15 px and wider, a wobble after).
- **p2 hand and cloth.** The hand no longer shares the head's bob (own small arc). Fingers splay 0.14-0.24 rad on the
  reach and clench 0.22-0.34 rad index to thumb from f9 (snap, staggered 0.8 f). Sleeve ends drag back 34 px on the
  arrival, snap forward on the stop (f2.5) and again on the snap-in (f9); the scarf end sways with the drag.
- **p4 forearm.** The reach is shorter (46 px, coil -22 px). Behind the hand layer's start line (the cuff line
  through 600,652) the forearm is no longer under-paint: `forearmRun` fetches it from the visible forearm by an
  oblique reflection along the arm, so the outline and shadow band run on; it is hidden wherever the sleeve covers
  the screen point and fades after 110 px. The hand gets a thin ink outline from its distance field so it never
  merges with the jaw.
- **p4 wheel.** Turns one spoke in the PICTURE plane (stays round): -45 deg to 0 over f0.2-2.6 accelerating, 8 deg
  overshoot, hard click with a quick ring flash.
- **p4 Mahoraga lunge.** Body pitches twice as far (-0.10), the shoulder drives in (extra turn about 1560,760), the
  head leads by 46 px half a frame early, the head feathers whip back 0.16 rad.
- **p1 Mahoraga.** Starts fully wound (arm up, chest coiled) at f0 and coils deeper to f1.5 before the whip. Hips twist
  over the planted feet (legs turn 0.6 of the hip twist), the chest turns 0.12 back / 0.06 through with a recoil
  wobble and narrows/broadens, the hakama hem flares 14 px plus a drag term from the twist, the head turns with the
  strike (features slide 9 px back, 10 px through). The arm overshoots past horizontal only modestly (it must clear
  Sukuna's head) and recoils.
- **p1 duck.** Anticipation rise 9 px f1.6-3.6, fast drop (spring 2 Hz from f3.3, overshoots below and bounces),
  knees and robe compress (vertical squash 11% about the ground, f3.9-7 plus a small second bounce), the hem balloons
  up 16 px on the drop, the head sinks 12 px into the hunched shoulders and tucks 0.22 rad, the planted hand
  flattens 10% wider on the slap.
- **p1 arc** now ends at the blade tip angle (3.26 rad) instead of curling past it.
