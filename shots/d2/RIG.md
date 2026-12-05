# d2 RIG: Nobara and her nails (72 f = p1 36 f + p2 36 f, 30 fps output = 45 + 45 frames)

Frame numbers below are part frames (24 fps units, fractional). Shot frame = part frame (p1) or part frame + 36 (p2).

## p1 `d2a.png` (plate.png = the art with the baked nails/flame removed from behind her hand)

Nobara, 3/4 side view facing right, wide lunge stance, both feet on the ground.

Skeleton (reference px):
- waist 470,522; neck 478,300 (head bends at 486,292); head centre about 540,215
- hammer arm (screen left, raised): shoulder 388,308; elbow 290,212; wrist 322,150; hammer head 462,68
- open-hand arm (reaching right): shoulder 572,345; elbow 705,347; wrist 858,352; palm 905,350
- rear leg: hip 405,640; knee 222,802; ankle 118,958. Front leg: hip 520,640; knee 748,792; ankle 952,960
- eyes 523,215 (18 x 11) and 581,229 (11 x 10.5); mouth 547,277; hair roots 500,150 (back) and 612,172 (front lock)
- jacket tail 556,440; skirt hangs from 470,535

Layers (back to front): bg, farm (forearm + fist + hammer), uarm, legb, legf, torso, pelvis (belt + skirt), armf
(open-hand arm), head, nails (the five nails with flame, used only after the hit). All figure parts share palette
"nobara". Masks: `p1/mkparts.py`.

Drawn pieces: the lowered upper sleeve (the art only has it raised; a three-tone tube with fold lines and ink,
cross-faded inside the smear at f16.7-17.5); five steel nails before the hit (tapered shaft, flat head, two tones);
eyelids for one blink; impact star, smear arc, dust puffs, sparks.

Acting: furious, fully committed. Chain: pelvis -> chest (0.5 f late) -> head (1.6 f late, counter-turns to keep the
eyes on the nails) -> hair roots (3 f) -> front lock (4.5 f) -> jacket tail (3 f) -> skirt (3-5 f across its width).
- f0-10 sinks back and down over the rear leg (pelvis -34 px x, +15 px y), chest leans back, hammer shoulder hikes,
  elbow folds, wrist cocks; the open hand rises and its fingers spread; the five nails lift out of the palm one
  after another, tumble and line up heads toward the hammer.
- f10-16 hold at the top with a tremor in the hammer arm and the fingers; blue charge builds and dims the forest.
- f16-18 drives off the rear leg (pelvis +70 px, overshoot), chest whips forward, shoulder rolls down, the arm
  comes over the head (drawn in front of the head f17-18.9) with a white smear along the hammer path; jaw opens.
- f18 (beat) hammer meets the nail heads: star, white-blue frame, camera thrown back and shaken, a ring runs
  through the canopy, grass lies over, dust at the front foot.
- f18-36 follow-through: the arm is braked and carries down across the body, wrist breaks late, body jiggles and
  rises slowly; eyes flick after the nails (f18.3-20.5), one blink at about f27.6, jaw eases; hair, tail and skirt
  overshoot and settle. Each nail leaves on its own line and speed with a whipping flame tail and sparks.
- Feet: both shoes never move; each leg is solved from the moving hip to the fixed ankle (two bones, knee on its
  drawn side, part of the length change taken as foreshortening).
- Camera: creeps in f0-15, thrown back at the blow, shake and roll decay, then leans after the nails.

## p2 `ref/gen/d2b.png`

Nobara: 3/4 front, low angle, cropped at the skirt; one hand on her hip, the hammer across her shoulder.
- hips pivot 350,900; hammer lever pivot (shoulder) 480,358; neck 390,318; head centre about 345,205
- eyes 297,194 (22 x 15, slope -0.42) and 384,151 (24 x 13, slope -0.40); mouth 362,246 (slope -0.42)
- hair roots 300,90 (left curtain) and 490,140 (right side); hip-arm elbow about 665,640; hammer head 612,322
- legs and feet are cropped out of frame.

Curse: front view silhouette. centre 1290,560; neck 1290,265; waist 1290,700; left arm shoulder 905,465, elbow
775,640, wrist 748,800; right arm shoulder 1565,612, elbow 1770,695, wrist 1812,845. Spikes radiate from the centre.

Layers: bg, spikes, cbody, carml, carmr (palette "curse"), nbody, ham (hammer + fist + forearm), head.
Masks: `p2/mkparts.py`. Drawn pieces: lash line + cloned lid for the wink, burst rays, flecks, hammer glint.

Acting, curse (victim; nothing shares a clock with her):
- f0 (beat, "hairpin") every spike drives out from the inside on its own delay (0-3 f by angle), overshoots; the
  body pops, the chest arches, the head snaps back and wobbles; left arm is flung out (shoulder, then elbow 0.8 f
  later, then wrist 1.4 f later), right arm later and smaller; seams light up f0.6-3; outline ripples and boils.
- f9 (beat) cut closer: second surge, spikes jolt again, arms and head jiggle.
- f11-36 sags (squash, head drops, arms hang, wrists curl), sheds black and blue flecks.

Acting, Nobara (smug, finished with it):
- f0-8 still arriving in the pose: hammer swings up onto the shoulder and bounces, body turns, head comes round
  late, hair follows 3-4.5 f behind, skirt hem swings, face slides with the head turn, eyes on the curse.
- f18 (beat) close on her: closed smirk; f19.8 it breaks into the grin (jaw), f20.4 a wink of the far eye,
  f20.8 head tips, f20.9-22 eyes come from the curse to us.
- f23-33 four laughs of falling size through chest and shoulders (head and jaw follow); hammer lifts f23-26 and
  taps back on the shoulder on f27 (beat) with a glint, a small camera bump and a lever bounce.
- Camera: shake on the burst, cut-in on f9, push in on her from f18.

## After the critic (second pass; where this differs from the notes above, this is what the shot does)

p1
- Hit-stop: every body curve runs on `hs(f)`, which holds f18.0-18.55. Output frame 23 (f18.4) is the contact drawing:
  hammer head on the nail heads, star centred on the heads, the five drawn nails shoved 13-16 px and squashed 18%.
  The traced flaming nails take over at LAUNCH = f18.55. The follow-through after the hold is slower (arm time
  constant 2.0 f), so the hammer passes the contact point and reaches the low pose over about four output frames.
- Wind-up no longer holds at f10-16: pelvis goes a further 20 px back and 11 px down to f16.4, chest a further 0.07 rad,
  hammer shoulder a further 0.24 rad with the elbow and wrist cocking, shoulder hiking to f15.5, chin tucking f11-16.4.
- Nails before the hit: rise out of the palm (f0.3-9), turn as a loose cluster above the fingers, then are called into
  the row one after another (f9.5-16.6) with a small overshoot; fingers close a little and the wrist dips as they go.
- Nails after the hit: each keeps its own cruising speed (44-78 px/f) after the launch burst, yaws slightly, and is out
  of frame by about output frame 35-38. The flame stretches, thins, and breaks up from the far end (gone by f30);
  embers stay along each path, drift, rise, twinkle and fade to the cut.
- Follow-through f21-36: pelvis comes back 30 px and up 14 px, weight dips onto the front knee (f18.6-25.6), chest
  recovers 0.11 rad, hammer arm relaxes back with the wrist drooping, open arm sinks with elbow, wrist and fingers
  relaxing, shoulder and chest breathe harder, hair, jacket tail and skirt take one slow late swing (jiggle 0.8-1.1 Hz).
- World: the nails drag the foliage they pass; flash light on ground and trunks; her shadow is thrown long to the left
  by the flash and shrinks back; dust at the rear foot on the push-off (f16.2) and at the front foot on the lunge.
- Flash veil reduced to 0.17 for the contact frame only.

p2
- f0 is one hard impact frame (white field, black curse, Nobara in her own colours). No veil on the f18 cut.
- Curse: spikes fire 0-4 f apart (smooth function of angle), overshoot about 18% and recoil, surge again from f9;
  light runs out along them and dies down f11-18. Body is thrown (16 px side, 26 px up), jolts again on f9, and sags
  from f5 (was f11): squash, 14 px drop, head 0.30 rad, arms 0.26-0.30 rad, wrists 0.36-0.40 rad. Arm fling is larger
  (shoulder 0.55 / 0.42 rad). Nine black lumps fly off on the burst and nine more on f9 (drawn, tumbling, falling).
- Uncovered paint: background within 44 px of where the arms were drawn is laid flat teal; spike-layer scraps and body
  under-paint beneath the arms are hidden / kept black (they showed as blue blobs once the arms moved).
- Nobara wide (visible f0-9): hammer falls the last 0.30 rad onto the shoulder, lands f6.4, bounces twice; weight
  slides 14 px onto the hip and settles to f8.5; hip-arm elbow comes in; head arrives f1.5-8.8, hair behind it.
- Nobara close: closed smirk f18-20, mouth widens then opens from f20 (stretch + jaw), wink f20.4, head tilt 0.12 rad
  from f20.8 with the face sliding, laughs are larger through chest, shoulders and head, hair swings after the tilt
  and after the tap, hammer lift 0.10 rad and tap on f27. Body under the handle is jacket colour, so the lift opens no gap.
