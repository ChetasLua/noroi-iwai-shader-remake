# d5 Hollow Purple: rig and acting

Art: `ref/gen/d5.png` (1920x1080). One figure, Gojo, front view seen from below, cropped at the waist. Arms spread
wide with the elbows low and the forearms up, both palms open and up. Red orb over his right hand (frame left),
blue orb over his left (frame right). Blindfold: no eyes to drive. Night sky, clouds, city below.

## Skeleton (reference pixels, y down)

| | frame-left arm (red) | frame-right arm (blue) |
|---|---|---|
| shoulder (on the seam, cut line) | 735,690 | 1185,700 |
| elbow (crease notch 470,770 to 460,980) | 478,875 | 1415,895 |
| wrist (inside the cuff) | 262,735 | 1655,745 |
| palm centre | 200,650 | 1730,660 |
| knuckle line (finger group root) | 190,610 | 1745,615 |
| orb centre, radius 74 | 189,475 | 1735,500 |

Upper arm 312 px at 145 degrees, forearm to palm 386 px at 217 degrees (y-down angles): the forearm is turned 72
degrees up from the upper arm. Head: face centre 965,305, radii about 105 x 110; blindfold 842..1085 x 187..295;
nose 962,292; mouth line 924..1012 at y 325..330, centre 968; chin 970,405; ears 852,330 and 1077,325; neck
pivot 962,418 (the neck runs under the standing collar, top edge y 420..426); hair root 965,262, spikes reach
about 230 px from it. Collar tips 790..905 x 410..530 and 1045..1150 x 415..530. Body pivot 960,760. Hidden or
cropped: everything below the waist, the eyes (blindfold), the neck base (under the collar).

What the plane of the drawing allows: the arms can swing in the picture plane (shoulder about 0.3 rad, elbow 0.9,
wrist 0.9). Bringing a palm to the chest would need the forearm to come at the lens, which this art cannot give,
so the hands do not go to the chest: he tosses the orbs up and his closing hands pull them in.

## Parts (back to front)

bg (filled under everything) / red, blue (orb swirls) / head (hair, face, neck; continues 30 px under the collar) /
body (torso and collar; continues 44 px under the arms) / arml / armr (shoulder seam to fingertips, one layer each).
All four figure parts share one palette. Cut lines follow the drawn shoulder seams and drop into the gap of sky
between sleeve and torso. `mkmask.py` makes the whole-figure mask, `mkparts.py` cuts it.

Drawn in the shader (not in the art): the open grin from f45.3 (white crescent with the art's ink line, anchored to
the traced mouth), the orb bodies, the white pinpoint and its cross flare, the two-tone impact frame, the purple
sphere, the lightning arcs (`bolt`), sky and city cloned into the places the arms uncover.

## Rig pieces added in the second pass

- `shoulderOff(f, side)`: offset of each shoulder joint. The body layer is `slide`d by it (radii 215 x 300 about the
  joint, so folds and the outer collar go with it) and the arm's root rides the same offset. Runs about 2 frames
  ahead of the elbow; the frame-right shoulder is 1.3 frames later than the left.
- Chest: `stretch` opens it 3.5 % on the wind-up and the thrust, hollows it 4.5 % on the gather and the squash.
- Head pitch: one scalar drives feature slide and head travel (13 px each per unit), with tilt beside it.
- `Arm.gr`: on release the arm grows away from its shoulder, more toward the hand (palm about 1.3x): the thrust at the lens.
- Orb path: quadratic curve whose start stays tied to the palm 2 frames late, control point = the toss, end = merge point.

## Acting (frames at 24 fps; output frame = f / 0.8)

| frames | what happens |
|---|---|
| 0..18 | As before: blue ignites in the frame-right hand, then red in the left at 9; wrists kick, head looks at each, body floats. Ignition rings are broken, uneven arcs. Camera is wider (1060..1076) so both hands stay in frame. |
| 19..27 | Wind-up, kept inside the frame: body sinks 14 px and pulls back 6 %, shoulders drop and open, chest opens, wrists cock a little, elbows and hands sink. Left side leads. |
| 27..36 | The toss. Shoulder lifts (25) -> shoulder turn (27) -> elbow (28.5) -> wrist whip (31) -> fingers flick. Body surges, head lifts. Camera holds wide until 30, then pushes. Orbs ride the palms, leave at 32.5 / 33.8 and go up off the hand. |
| 35..45 | The gather: the hands drive it. Shoulders roll in and hunch (from 33.5), elbows trail (36.5), wrists turn in and fingers curl (37..45), tremor grows from 38. Chest hollows, body leans in, chin dips to watch. Orbs hang at the top of the toss, then dive on curves (blue from higher), 2 frames behind the hands. |
| 42..45.2 | Squeeze: orbs pull into teardrops toward each other (42.2..44.4), touch at 44, smear, shrink; a white point with a cross flare opens between them. |
| 45.2..46 | One impact frame: black sky and coat, white silhouette edge, white on everything the point lights, radial needles. |
| 46..49 | Purple blooms from small to 1.2x and settles. Hands are kicked outward and recover, head snaps up and cocks with the grin (45.3..47), shoulders relax. Figure is lit from the sphere (chest, under the chin); sky is not veiled. Cloud undersides and city lights take violet. Arcs jump from the sphere to hands, collar and sky, redrawn every 2 output frames, with gaps. |
| 49.5..54 | Squash: fingers close tighter, shoulders hunch, head down, chest hollows, sphere is squeezed 16 %. |
| 54.. | Thrust: fingers open, wrists cock, forearms and palms grow toward the lens; body pushes forward (54..55.5) then rocks back 7 % (from 55.5); head thrown back. Flash is light from the sphere on the chest, sky dims. Cloud layer is pushed outward; the sphere's edge eats the figure into radial flecks of light ahead of it. White by about f64, with two frames of residual arcs. |

Delays: head = body at f-1.5; arms = body at f-0.8; orbs = hands at f-0.7; hair = head at f-4.5 (inertia from
tilt, sideways and vertical travel) plus gusts that differ per lock; collar tips flap on their own noise.
World: sky drifts against the camera, stars and windows twinkle, each orb lights sky and figure, rim lights
on the coat switch on with their orb and turn violet after the merge, streaks run into the sphere while it charges.
Camera: slow push, a glance toward each ignition, half-follows the float, kick on every beat event, push to the
sphere on release.
