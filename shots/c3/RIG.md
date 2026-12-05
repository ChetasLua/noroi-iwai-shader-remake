# c3 — Hands (72 f = 4 x 18 f, 160 BPM, one beat = 9 f)

No whole figures: four hand close-ups. Each hand is rigged as a hand (wrist, knuckle rows, single fingers), and what
it holds or casts is rigged as its own thing. Coordinates are reference pixels of each part's image (1920x1080, y down).
A positive angle turns clockwise on screen.

## Frame count (engine gap, worked around)
An 18 f part is 22.5 output frames at 30 fps; render.mjs rounds every part to 23 and join.py then gives 92.
Output frame n of the shot is shot frame 0.8 n, so p1 = n 0..22 (23 frames), p2 = n 23..44 (22, local f starts at
0.4), p3 = n 45..67 (23), p4 = n 68..89 (22, local f starts at 0.4). p2 and p4 add 0.4 to f in the shader and their
last rendered frame (0022.jpg) is deleted before join. Build: see the bottom of this file.

## p1 c3a — dog sign and wolf shadow (layers bg, wolf, hands)
View: two hands in profile from the left, palms together, fingers to the right; shadow on a flat wall.
Skeleton: wrists (150,900) off the lower left. Rear thumb ("ear 1") root (385,520) tip (428,383); front thumb
("ear 2") root (530,538) tip (578,405); the gap between them runs x = 468 + 0.23 (540 - y). Index/middle/ring knuckle
row (640,710), tips (930,675) (955,727) (930,775). Little finger root (612,868) tip (812,930); it is parted from the
ring finger along y = 843 - 0.07 (x - 600). Sleeves and cuffs lower left, cropped by the frame.
Wolf: scale pivot (640,1110) under the hands; ear roots (1095,240) and (1270,195), tips (1100,20) (1320,42); mouth
corner (1440,576), lower jaw to (1680,720); eye (1404,322).
Acting (confident, practised): 
- 0-6 hands sweep in from the lower left (330 px), overshoot and settle; wrists roll level 0.5-8.
- 2-7 the three long fingers trail 0.2 rad behind the palm and level out.
- 4.5-9 the thumbs unfold one after the other (ear 1 from the left, ear 2 a frame later from the right), overshoot.
- 10-13 the little finger drops 0.24 rad: the bite. Quivers after. 13 and 14.5: the thumbs twitch.
- Wolf 0.5-11.5 rears up from behind the hands (scale 0.16 -> 1), nose-down 0.3 rad and tossing level with
  overshoot; ears laid back until 8 / 9.2 then spring up; jaw shut until 11 then snaps open past the drawing, one
  frame after the little finger; eye narrows 10.5-15; ears twitch at 14.3 / 15.8, 1.3 f after the thumbs and larger.
  Hackles boil more than the muzzle. Landing wobble at 11.
- Lamp: wall light gutters, hot spot drifts; penumbra and the hands' contact shadow follow the posed shapes.
- Camera: tight on the hands, pulls out with the rise, handheld drift, slow push after 12.

## p2 c3b — nails (layers bg, core (alpha only), body, hammer, fist, nails)
View: Nobara front, cropped under the eyes; right fist at the lens holding three nails; left hand holds the hammer.
Skeleton: neck (840,255), mouth (820,146), nose (800,60); hair locks left root (470,20) length 300, right root
(1100,0) length 150. Right wrist (1400,880) inside the cuff. Nails head -> tip: A (1100,195)->(1262,545),
B (1387,92)->(1375,712), C (1675,190)->(1490,520). Thumb pad (1240,640). Hammer wrist (200,1010), head (520,520).
Eyes are out of frame.
Acting (cocky): 
- 0-6.5 the punch: fist comes from low and small (0.76) to full size with overshoot, wrist rolls in 0.1 rad.
- 2.5-8.5 the nails come out of the grip late: A and C swing out 0.26 rad about their tips, B is pushed up 60 px by
  the thumb (the thumb pad slides with it); then all three ring at their own rates (4.5, 5.3, 6.1 Hz).
- 1-9 the hammer arm cocks back against the punch (0.19 rad about its wrist), keeps creeping to 18, twitches at 9.
- 1.5-9.5 torso gives back; reaching sleeve stretches with the fist; head tips toward the fist from 3, the face
  slides 7 px with it from 2; hair locks swing from 2 (left) and 3.2 (right) at different rates and settle.
- 8-12 grip squeeze; 9 glint on B, 10 on A, 11 on C (stars follow the posed heads).
- Wall: flat teal as in the art, light bands drift; the glow is redrawn from the posed nails; sparks rise.
- Camera: push-in 0-7 to the fist, kick on 9, drift.

## p3 c3c — bandaged fist (layers bg, aura (cleared), fist)
View: right fist from the front, knuckles up, forearm rising out of the sleeve.
Skeleton: cuff (850,900), wrist (800,700), knuckle row y 250-330, fist centre (900,430), thumb (1190,420).
Drawn piece (built, then switched off: it read as a stiff rod beside the frayed cloth of the art): a loose bandage tail leaving the wrap at (600,715), five 42 px segments that curl, two-tone, ink line.
Acting (rage held in):
- 0-9 the clench shakes the arm: sleeve 4 px (2 f late), forearm 0.022 rad about the cuff (1 f late), fist 0.045 rad
  about the wrist; amplitude builds to 9. Fingers squeeze and the thumb bears down in pulses.
- 8.3-9 everything stops dead. The clench stays tight and tightens slowly to 18.
- (off) The tail whips behind the shake (each segment 1.1 f later than the one above), then keeps swinging and settles after 9.
- Rubble chips are shaken loose 0.5-7, hop, then hang and drift up after 9. Ruins tremble 3 f late.
- Energy: arcs re-struck on twos while shaking, on threes and crawling after; burst and flash on 9.
- Camera: tight and following the fist a little, snaps wider on 9, slow push.

## p4 c3d — crossed fingers (layers bg, hand)
View: right hand from the palm side, index and middle crossed, thumb beside them, sleeve below.
Skeleton: wrist (930,860), knuckles (900,450), mid-finger joints (935,240), fingertips (960,40), thumb joint
(1075,545) tip (1118,338). Fingers and thumb are parted along x = 1055 above y = 420.
Acting (certain, unhurried power):
- 0-7 the hand comes up 340 px from below, ease-out; the wrist leads tilted 0.22 rad and rights itself with overshoot.
- 2-10 the crossed fingers trail 0.22 rad at the knuckles, 3.2-11 another 0.18 rad at the mid joints: a whip.
- 6.5-10 the thumb closes 0.15 rad and locks: beat 9. Fine tension tremor after.
- Sleeve stretches while rising, bunches and its cuff swings on after the stop (6-12).
- Light: dim until the sign locks, swells from 5-9.5, flash on 9; rays turn faster after 9; motes stream outward.
- Camera: slow push the whole part, kick on 9.

## Second pass (after qa/CRITIC.md): what the shot does now, where it differs from the notes above
p1: wrists lead by 0.32 rad; the three long fingers trail 0.44 rad (2.6-9), the little finger trails last (from 3.4);
sleeves and cuffs bend 0.14 rad behind the wrist (pivot (300,800)) and swing on after 6. Ear 2 (front thumb) lies
0.66 rad forward and flicks up from 4, ear 1 (rear thumb) 0.52 rad back and up from 5.6. The bite drops the little
finger 0.44 rad. From 7 the hands strain: fingers and thumbs tremble, the hands press 10 px forward as the wolf rears
and give on the bite. Wolf: solid black and hard-edged from its first frame (no fade, no penumbra); it comes up from
under the frame edge behind the hands (150 px slide over 0.5-3.5) and its fur edge ripples more while it grows. The
hands' contact shadow follows the posed little finger and is not sampled outside the picture.
p2: the three nails are DRAWN (`nail()`): tapered shaft in the art's two greys with one light line, tilted disc head,
3 px ink; the traced nails layer is only used as a mask. Thumb, index, middle and ring pads close on the nails one
after the other (3-9.5, `slide`, 11-16 px) and squeeze on 8-12 with the knuckle rising. Torso gives 0.03 rad, hair
swings 0.20 / 0.22 rad and answers the glint, chin dips 7 px and the mouth sets on 9. The flash on 9 is an exposure
frame (lights burn out, darks stay), not a veil.
p3: shake is 2.5x larger and comes in bursts: sleeve/wrist drive (9 px, 0.05 rad at the cuff), the fist follows 1.2 f
later (0.11 rad about the wrist). Stop at 8.6-9 with one frame of overshoot. On the stop the fist locks: knuckles
rise one after the other (8.4-12.6, 9-12 px), finger pads curl under, thumb digs in 13 px. The traced torn ends of the
wrap at (1000,910) and (590,650) flap behind the shake and settle after 9 (`sway`). The drawn tail is ON again as a
cloth ribbon (9 pieces of 24 px, uneven width, travelling wave, frayed end, two-tone, 2.2 px ink) and swings on after
the stop. Flash on 9 is an exposure frame.
p4: the sign is made on screen. The art only holds the crossed pose, so until f 4.1 the art's rear finger (the sliver
right of the line (963,37)-(992,108)-(984,192)) is hidden and a drawn finger (flat dark skin, ink line, knuckle
(992,400)) starts 0.5 rad open and swings in behind the front finger, riding the same knuckle and mid-joint bends; on
4.1 it is swapped for the art's finger. Wrist leads 0.30 rad, fingers trail 0.28 + 0.22 rad, thumb closes 0.30 rad on
the beat, cuff lags 0.10 rad and swings on. Light: the art's cyan outline is painted as ink until the light comes,
then becomes the rim; the hand deepens to a cool dark silhouette (x0.42), the rim thins 9 -> 3.5 px and the light
eats up to 7 px of the edge; bloom sits behind the hand.

## Build
```
python3 shots/c3/mkmasks.py; python3 shots/c3/mkmasks2.py /tmp/ov.jpg
for p in p1 p2 p3 p4; do python3 engine/trace.py shots/c3/$p; python3 engine/build.py shots/c3/$p; node engine/render.mjs shots/c3/$p; done
rm shots/c3/p2/frames/0022.jpg shots/c3/p4/frames/0022.jpg
python3 engine/join.py shots/c3 p1 p2 p3 p4
```
