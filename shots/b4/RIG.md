# b4 rig: Gojo over the manga wall (ref/3.jpg, 736 x 1308, y down)

One figure, front view, cropped at the thighs. Cocky, unhurried, showing off: he raises the two-finger sign, lets
the power light, then looks straight down the lens and opens the Six Eyes.

## Skeleton (reference pixels)
- pelvis (off the hero frame) 368,1250 · waist 368,1000 · neck 372,588 · face centre 368,500 · crown 368,452
- head: hair top y 287, hair x 239..490, blindfold y 443..505, chin y 585 (sits inside the collar)
- eyes under the blindfold 337,489 and 403,490 (half width 13, half height 6) · nose 365,533 · mouth 372,553 (hw 24)
- raised arm (his right, image left): shoulder tip 120,672 · elbow 140,932 (fully flexed) · wrist 168,705
  the forearm stands in front of the upper arm, so the art shows one sleeve shape for both
- hand: index+middle knuckle 152,566, tips 148,476 · thumb root 192,600, tip 205,548 · ring/little curled 170..200,575..630
- other arm (image right): shoulder 600,690, elbow about 650,930, hand in the pocket (below every framing but the first lit one)
- collar wings: 283,572 and 462,572 · hair roots on a 55 px ring about the crown, spikes 60..150 px long
- hidden / cropped: legs, both feet, the eyes (cloth), the upper right arm (behind the forearm)

## Parts (back to front), one palette family
bg (grey manga wall, inpainted) · head (hair, blindfold, face, neck; under the body 30 px) · body (jacket, collar,
pocket arm; under the arm 46 px) · upper arm (the arm layer drawn again, flat jacket dark, at the shoulder pose) ·
hand (skin; under the sleeve 30 px) · arm (forearm sleeve).
Masks: masks/gojo.png split by colour and position (skin = hand and face, everything above y 530 = head, sleeve polygon = arm).

## Drawn pieces (not in the art)
- Six Eyes seen through the cloth: almond lids, iris ring, pupil, hot core, lash streak; they ride the head.
- Upper arm behind the forearm (flat sleeve), so the forearm can move off it.
- Half-curled fingers before the flick: the two fingers foreshortened (to 42 %) and curled 0.6 rad at the knuckle,
  thumb folded 0.34 rad, ring/little knuckles drawn in 7 %. Forward order: foreshorten, curl, wrist.
- One even ink line (about 2 px) on every part's silhouette, from the silhouette distance averaged over 4 taps;
  off where an edge is a cut another part covers (hand below y 680, head below y 530).
- The cuff: a rounded two-tone lip (sleeve purple to jacket dark, inked) that wraps the wrist and rides the forearm.
- Wall: an inset hatched panel (x 103..237, y 447..713) where the trace left glow blobs behind the hand, so the
  page is whole while the arm is down; speed-line wedges (ink and light) on the ignition and the surge.
- Trace: head layer retraced with merge 10, min_area 3 (hair shadow in two clean tones).

## Acting (24 fps frame numbers f; output frame = f * 1.25; beats every 9)
| frames | body | head, hair | arm, hand | camera, world |
|---|---|---|---|---|
| 0-9 cut 1 | solid black shape, sunk 5 px, slow sway | head bowed, hair tips stir (tips trail roots) | arm below frame | push in + pan down the title panels, wall slides behind him at its own rate, light band crosses, a glint climbs his outline, line boil |
| 9-18 cut 2 | sway; hand-side shoulder lifts with the arm (9.5-18) | still bowed | forearm rises from behind the shoulder line 10.5-16 (275 px, tilted out 0.3 rad, bounce at 16), wrist trails, fingers half curled, all black | push in, camera rides up; white cut flash on the wall only |
| 18-27 cut 3 | rises, dips 23-27 | head lifts 15-23, hair 3 frames later | settles | push in; cyan rim crawls on the shape 20-27 |
| 27 ignite | chest swells and lifts, shoulders 2 frames later, leans back, collar wings flap | chin kicks up 2.5 late, hair puffs 5 late | spark behind the black fist at 27; fingers flick straight 28-30 (12 % past straight at 29.3, settled by 32), wrist turns into it 0.5 late, thumb 1.2 late, ring/little 1.8 late, hand pushes out of the cuff | aura lights at the hand and runs outward at 150 px/frame, colour follows one frame behind; short speed lines and a shock ring from the hand; camera tilts up him 28.5-42 (y 655 to 520) |
| 30-45 | weight drifts to image right, breathing; coat folds and shoulder line flutter in the updraft (wave up the cloth, grows with the aura); collar wings flutter and answer the head tilt | head cocks, turns toward his hand, smirk grows; updraft wakes the hair from 27, small, building to the surge | 36-45: two finger wags (bend at knuckles, wrist counters, thumb answers) | slow push; the aura's pressure runs out through the wall's ink, glow spill breathes with the aura edge |
| 45-54 anticipation | sinks 5 px, shoulders level | chin down, hair droops | hand pulls into the cuff, fingers half curl, elbow tucks | aura tightens, eyes glimmer, camera eases back |
| 54 surge | chest up 8 px and wider, shoulders up 7 px two frames late, leans back, collar flaps, coat flutter peaks | head snaps up (13 px nod) 2.5 late, smile widens 53-57.5, hair blasts 5 late | forearm jabs out, hand comes at the lens (1.07), fingers snap straight | Six Eyes open, cyan frame, punch in, page shakes, speed lines fly out for about 8 frames, second shock ring, motes rush |
| 58-72 | settles to image right | head cocks the other way, smile widest, hair swing eases | hand relaxes, slow idle | push holds, eyes pulse |

Delays: body f, shoulders f-2, forearm f-1, head and wrist f-2.5, fingers f-3.5 (flick: wrist 0.5, thumb 1.2, ring/little 1.8), hair f-5.5, hair tips a further 1.4 rad of phase.

## Known limits
- Black manga panels near him turn deep navy under the glow (upper left, output 72-77): page art, not an effect.
- The curled fist is the art's hand foreshortened and bent, not a redrawn hand; it is seen only as a black shape (output 20-35).
- The inset panel's frame is visible beside the hand under the aura.
