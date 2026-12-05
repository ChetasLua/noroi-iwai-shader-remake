# b5 rig — Nanami: the watch (p1 18 f, p2 18 f, p3 36 f; 90 frames at 30 fps)

Rebuild: `python3 shots/b5/cut.py` (masks + `p1/rig_plate.png`), `python3 shots/b5/mk.py` (rig.glsl + pN/main.glsl ->
pN/shot.glsl), trace p1 and p2 (p3 reuses p1's trace: copy `p1/build/data.f32`, `consts.glsl`, and `meta.json` with
frames 36), build and render p1 p2 p3, `rm shots/b5/p2/frames/0022.jpg` (18 f = 22.5 samples: p1 keeps 23, p2 keeps
22 and its shader starts 0.4 f in), then `python3 engine/join.py shots/b5 p1 p2 p3`.

## Figure (b5a, used by p1 and p3). 3/4 front, facing screen right and down at the watch. Cropped at the thighs.
Key-art pixels, y down. Plate is 2x; the watch arm sits in an atlas strip 800 px below the picture.

| part | where |
|---|---|
| head | centre 1450,175; neck joint 1425,262 (bend normal 0.65,-0.76, along the jaw); ear 1385,195 |
| glasses | lenses 1461,194 and 1505,203 (r about 13); eyes are hidden by the tinted lenses: no blink possible |
| brow / mouth | brow 1466,171; mouth corner 1444,252 |
| hair | right fringe spikes about 1540,152 (root 1500,105); left spikes 1362,136 (root 1410,112); crown 1470,64 |
| watch arm | shoulder 1632,338; elbow 1745,492 (folded to 40 degrees, bisector -0.839,-0.544); wrist 1528,440; fist 1415-1520 x 395-495 |
| bag arm | shoulder 1236,352; elbow 1222,610; grip 1214,925; paper bag below to the frame edge |
| trunk | waist 1430,760; tie root 1425,335 to tip 1427,548 |
| legs | hidden below mid-thigh by the frame: no knees or feet in the picture |

Layers back to front: bg, body, arml (sleeve + hand + bag), head (hair, face, ear, neck), armr (watch arm, atlas).
Drawn pieces (rig.glsl unless noted):
- the chest the forearm hid (jacket, tie with its dots, lapel edge, shirt sliver, side of the chest): painted into the plate by cut.py;
- `armUnder`: the upper arm under the folded forearm, in the jacket's shadow tone near the crook (it lies in the forearm's
  shadow), fitted inside the sleeve's outline so it never shows past the elbow; the forearm's top edge at the crook
  (only when the elbow is open more than 0.14 rad);
- the forearm's cast shadow (baked one removed, cast again from the posed arm; `P.shade` fades it as the arm leaves);
- `armHang` (p3): the watch arm hanging at his side. The art has only the folded arm, so once the forearm has left
  the frame the traced arm is swapped (f13.5-15.5, off screen) for a drawn one: shoulder line carried on from the
  body's, rounded sleeve head, outer contour, inner edge inked only below the armpit, hard armpit shadow, thin folds;
- mouth corner tick and cheek crease for the smile, over a 3.6 px lift of the corner (`P.smile`);
- p3 plate: the tree is mirrored about x 1775 over the blurred fill where the folded arm stood; the bakery's right-hand
  end follows the art's real silhouette (wall corner 824, awning end rail, valance end 853) with ink, the trim carried
  round the valance end and a lit return on the wall corner;
- p2: 7:22 on the dial (the art's two hands on the 6 are cloned out), red second hand.
The elbow has its own solver in rig.glsl (turn spread by angle about the joint, bisection): `bend()` doubles the
forearm on a fold this tight. Pose also has `shrug` (watch-side shoulder lift, px) and `twist` (chest turned, narrower).
Eyes sit behind tinted lenses: no blink; the brows do that work.

## Acting
p1 (he arrives and checks the time): f0 last step still landing (figure 9 px right, 1.2 % small, drops 6.5 px by f4,
recovers by f9, lean settles and keeps drifting). Eyes and face go first (f2-7), the head tips to the wrist f3-8.5,
BEFORE the wrist arrives, dips past and comes back, and nods again f13.5-17.5 as he reads; brows come down, knit at
f12.5-17.5. Arm: shoulder turn 0.085 (rigid) f0-7.5, elbow from -0.44 f1-8.5, both pass the pose and settle; the hand
drags and flicks at f10. The watch-side shoulder rises 9 px with the elbow and settles; the chest turns to the wrist
f2-9. Bag arm thrown forward by the stop, the bag a beat later and wider (0.26 rad, slow to die). Tie answers. Breath
on a 34 f cycle. Street: canopy sways, one bough over the lamp moves on its own, lamp reflections on the wet road
slip sideways row by row and break into travelling bars, lamps and window pulse.
p2 (watch insert, b5b: bg, torso, arm): unchanged motion (arm arriving, sleeve late, wrist roll, fingers close, chest
sinks and breathes, tick at f0/6/12 with knock and jolt). Recoloured in the shader to p1's Nanami (`toP1`): suit ->
grey-beige jacket, shirt -> dark blue, skin -> p1 skin; the steel bracelet is turned into the black leather strap.
p3 (he notices the students in the glass): f0-5 reads the watch (head tremor, breath). Brows jump f2.5-6.5, the face
slides to the glass f3.5-8.5, the head lifts and turns f5.5-11.5, past and back (hair trails 2.5-3.5 f). The arm lets
go f6.5-15.5: shoulder 0.5 rad, elbow opens 2.25 rad, wrist loose; the forearm swings down and out of the bottom right
of the frame, its shadow leaves the jacket by f10. Shoulders: the watch side drops 5.5 px, the body sinks 5 px f11-17
and both bounce back; chest squares up; bag arm and bag answer at f14-16; tie rocks. He breathes out f12-23. f18: a
hard-edged bar of warm light crosses each lens in 4 frames (far lens 0.7 f later) and is gone, eyes visible again;
mouth corner lifts f18.5-23.5 and holds, brows ease, chin a little higher, camera pushes in; the drawn hanging arm
swings once and settles. Reflections: three kids cross the glass right to left, entering at f1, f5 and f11 (short
spiky hair and hood, broad; tall with wild hair, hands in pockets; bob, small, arm swinging), own height, speed
(31/26.5/23 px per f), step (7.5/9.5/11.5 f), bounce, lean and head turn; the last one skips to catch up at f14. The
glass ripples their outline, each pane shifts the image so they break at the mullion, lamp-bright glass washes them
out, dim glass shows them, hair is a darker tone than the uniform.
