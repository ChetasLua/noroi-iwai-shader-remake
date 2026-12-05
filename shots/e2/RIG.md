# e2 rig: Nanami, embers then the sea (72 f = p1 36 f + p2 36 f)

## p1 `e2a.png`: side view, walking right, black silhouette with an orange rim. Exhausted, head hung.
Skeleton (reference px): head centre (1022,112) r 60x75; neck (978,190); shoulder (965,248); elbow (1016,398);
wrist (1056,552), hand to (1050,645); pelvis (925,612); coat hem (812,565)-(856,588)-(1005,604).
Leg A (drawn forward, far leg): hip (945,612) knee (995,800) ankle (1050,985) heel (1047,1040) toe (1160,1022).
Leg B (drawn behind, near leg): hip (905,612) knee (818,790) ankle (735,975) heel (695,1028) toe (838,1040).
Far arm hidden by the body; face has no features (silhouette). Ground line y = 1040.

Layers: bg, embers, legA, legB, body (coat + head), arm (polygons inside the old whole-figure mask, one palette).
Drawn in code: the coat's front edge under the arm (lit rim), a pelvis fill under the hem, the legs' rim light
(rebuilt every frame from the posed silhouette normal: only edges facing away from the other leg are lit, as in
the art), the far arm (the arm layer posed again, dimmed, behind everything), contact shadows, heel sparks.

Acting, f = part frame. One full cycle = 36 f, stride 520 px, ground scrolls 14.4 px/f under the feet.
- Legs: two-bone IK from the feet. Each foot: heel strike (toe up) -> flat -> heel peels, pivot on the toe ->
  swing (toe-off pitch, knee folds, 20 px clearance) -> heel strike. A lands f0 and f36, B lands f18; B leaves
  the ground f3.6, A f21.6. A planted contact point is fixed to the scrolling ground.
- Hips sink 9 px onto each landing and climb 9 px over the standing leg (fast down, slow up); the f18 landing
  is heavier (+3 px, bigger pulses below).
- Torso pitches forward on each landing 1.5 f after the hips, upper back 2.8 f after; from f22.5 he straightens.
- Head: drops on each landing 3 f late, then lifts 0.2 rad toward the whitening light f23-33; hair tips 4.5 f
  behind the head, plus heat-draught flutter.
- Near arm: forward as drawn at f2, back by 0.30 rad at f20, forward again; elbow straightens 3.5 f late, the
  hand drags at the wrist. Far arm does the opposite and shows ahead of the chest around f14-26.
- Coat: back tail and front skirt swing on their own phases, with a wobble after the f18 landing.
- World: embers rise and fall behind in two depths, sparks kicked up by each heel, shadows under bearing soles,
  camera starts on the legs, tilts up and pulls back, riding the hips late. f27-35 embers go white, white-out.

## p2 `e2b.png`: back 3/4 view, cropped at the thighs, hands in pockets, head over his left shoulder, goggles.
Skeleton: skull centre (1320,175) r 105x130; neck base (1335,262); lens (1243,168); mouth (1258,232);
ear (1362,185); shoulders (1200,400) and (1500,390); elbows (1200,650) and (1515,650); hands in pockets
(1150,870) and (1460,820); spine base (1345,640); belt y 770; hips (1300,830). Legs and feet out of frame.
Eyes hidden by the lenses.

Layers: bg, head (hair, face, neck, continued 26 px under the collar), body, ink (line work, sampled with each
part's pose). Drawn in code: surf wash (water film, foam lace, wet sand), collar shadow on the neck, lens glint,
sand shadow.

Acting:
- f0-8 out of white. f0-14 he breathes in: shoulders rise 3 px, chest widens, elbows open (2-3 f late).
- f13-18 small wind-up: head eases a touch further away, shoulders with it.
- f18-27 the head comes round toward us: neck turn 0.05 rad plus the face sliding 13 px round the skull, fast
  out with a small overshoot; hair locks arrive 3.5 f late and wobble from f24; lens glint f20-33.
- f20-> the shoulder line follows (spring), elbows trade places 2 f after that.
- f21-35 weight settles onto the other leg: hips slide 7 px and tip; long breath out.
- Wind all through, in gusts: shirt ripples run down the cloth, the hem lifts late, trousers flutter on the
  wind side. Sea: swell, rollers, glints, the wash runs up the sand and starts back. Camera pushes in from f17.

## Revision after the critic (shots/e2/qa/CRITIC.md); where this differs from the notes above, this is what the shot does

### p1
- Camera: the whole man is in frame from f0 (view 1034 -> 1080 px tall, slow pull back and pan); no tilt up from the legs.
- Near arm: plain pendulum against the near leg, -0.10 rad (forward of the art, elbow bent 0.2) at f2 to +0.46 at f20;
  elbow straightens 3.5 f late, hand trails. Far arm: opposite swing, drawn 7% smaller, pure black, no rim, so the two
  hands never read as one fist that stays in front.
- Shoulders turn against the hips (`twist`): chest slides 6.5 px and the back fills 3.5%, each arm root moves with it.
- Lean, head nod on each heel strike, coat tail and front skirt swings are about doubled.
- Legs: the rim light is rebuilt wholly from the posed silhouette (the traced rim polygons are no longer used); the
  thigh top shows only under the coat or pelvis (`hemY`); the ankle turn blends over 62 px; where the legs overlap
  the near leg keeps a lit contour.
- Heel sparks: burst at the contact frame from a ground-fixed point, thrown low ahead and behind on arcs, dead in
  5-7 f, painted behind the legs. Nothing rides the foot.
- White-out (f27.5-35.6): light floods up from the horizon, the embers go white and draw out into rising streaks.
  He stays solid black and is eaten from his edges inward f29-34.5 (arm and hand first, legs, then coat and head),
  with a hot edge. No ember halo growth.

### p2
- f0-10 out of white: glitter path and water first, then sand, then sky; he comes last, over-exposed, the glare
  wrapping his edges, core first.
- Breeze from screen left, two gusts (peaks about f8 and f26), read late by distance from the collar (62 px per
  frame): lee side of the shirt and the right sleeve fill by up to 10 px, the blouse over the belt sags 5 px, sleeve
  rolls lift 6.5 f late, hair 3.5 f late, trousers 8 f late. Four fold wedges in the shirt's shade colour are drawn
  in code under the line work and open and close with the gust; two more crease the collar and near shoulder on the look.
- f-3-12 breath in (shoulders 5 px), out from f22. f6-16 weight onto one hip (hips 9 px, tip 0.022, shoulders tilt back).
- f12.5-18.5 small dip away; f16 the face slides round the skull (17 px), f18 the neck follows (0.085 rad, overshoot),
  f20.5 the shoulder line opens (0.034 rad, spring), elbows 2 f after. Lens glint f20-33.
- Camera: slow drift; the push in starts at f26, after the look has landed, and reaches about a quarter of its travel.
- Sea: clouds drift, painted foam drifts in, three drawn foam lines roll in at different speeds, the wash runs
  ~100 px up the sand by f15 and drains from f17 leaving a dark wet band. The sky gradient is painted smooth in
  code (clouds kept); clean sand is laid over the blurred cut-out fill beside his hip.
