# h4 — Two fists (72 f = p1 36 f + p2 36 f; 30 fps output 45 + 45 frames)

## p1 — the wind-up (`p1/key.png`, masks cut by `p1/tools/cut.py`)

Both are bust shots in profile, cropped at the chest; legs, hips and the far arm are off frame. Each figure is three
layers: head (hair, face, ear, neck; under-painted 44 px in under the collar), body (jacket + hood / kimono + scarf),
arm (the raised fist). Order: Yuji head, body, arm; Sukuna arm, head, body (his fist is behind his sleeve; hood and
scarf wrap the necks). Layers continue their edge colours past the picture edge so bodies may travel inward.

| | Yuji (left, faces right) | Sukuna (right, faces left) |
|---|---|---|
| head centre / crown | (500,390) / (472,345) | (1400,380) / (1440,318) |
| neck pivot | (436,476) | (1516,482) |
| eye (centre, half size) | (578,374) 20×11, brow sits on it: no blink | (1322,383) 24×11, brow sits on it: no blink |
| mouth | (572,476) 28×20 gritted teeth | (1318,482) 44×20 grin |
| fist / wrist / elbow | (150,265) / (62,268) / off frame ≈(−150,392) | (1768,265) / under sleeve / ≈(1895,545) |
| near shoulder | (75,440) | under the sleeve (1700,430) |
| waist pivot (off frame) | (120,1080) | (1800,1080) |
| loose things | hood back (262,418), hair spikes | scarf (1610,500), kimono sleeve, swept hair |

Acting. Yuji is furious and all effort; Sukuna is amused and in no hurry. Different clocks throughout.

- **Yuji** f0–8 glare, hard fast breath (17 f) through the teeth, a small dip toward Sukuna f3–9 (anticipation).
  f8–20 wind-up from the hips: body slides back 40 px, leans and sinks, chest narrows (hips f, shoulder f−1.5,
  arm f−2.5 with overshoot at f21, wrist curl f−3.5, head f−2.5 counter-turning chin down so the eyes stay locked,
  hair f−2…−6). Jaw clenches f9–18. Eyes flick to Sukuna's fist f11–19. f24+ breath held, fist tightens, arm,
  shoulder and hood shake with strain. f32.2 launch: body drives in, jaw opens to the yell, arm fires, hair streams.
- **Sukuna** f2–12 three chuckles: jaw opens, head tips back and bobs, shoulders bounce, scarf follows late.
  f13–27 a lazy draw-back (slide 40 px), the fist rolling on its wrist f9–28, sleeve turning with the forearm,
  chin sinking (f−2), eyes dropping to Yuji's fist f14–23 and back. Slow breath (31 f), slow weight shift.
  f24+ no shaking: the grin widens, the face leans in, kimono, scarf and hair lift in his aura. f33 he goes.
- World: city sits behind (slower zoom than the figures), haze crawls, dust rises then hangs, rubble lifts from f23,
  aura halos climb both silhouettes from f24, tension lines in the last beat, wind streaks on the launch. Camera:
  slow push with a little drift, no shake.

## p2 — the hit (`p2/clean.png`: arms on top, sky plate below; ring and cracks drawn in code)

No figures: two forearms. Left = Yuji: sleeve to x 490, shirt cuff 470–520, wrist (600,566), fist (850,580),
knuckles x 945. Right = Sukuna: knuckles x 957, fist (1065,570), wrist (1335,560), bands 1440–1550, sleeve root
(1560,520) hanging to the lower right.

- f0–18 the last metre: 420 px each, slow then 60 px/frame into contact. Yuji's comes straight, rising from 50 px
  below, the whole arm shaking, wrist locking early, fist tightening f10–17, jacket cuff flapping. Sukuna's drops in
  from 74 px above on a tilted arm, wrist cocked until the last instant, sleeve streaming behind and rippling.
- f18 contact: knuckles squash 7 % and spring back, both bounce 5 px and lean in again, the meeting line see-saws
  as each pushes, a shock ripple runs up both arms, Yuji's cuff whips forward, Sukuna's sleeve keeps going and
  settles over ~10 f; flash, ring, cracks; the ring bends the sky as it passes; clouds drift throughout.
- f22–36 the picture breaks into shards that fall into white (unchanged structure, the arms keep moving inside).
- Camera: eased push with drift and a slight roll that levels at contact; kick on the hit; out to full for the break.

## Revision 2 (after the 4/10 critique): what changed

- Yuji (early, tight): dip toward Sukuna f1.5-7, coil f6-15 (body back 22 px, sinks 10, leans 0.035 rad, shoulder
  hunches 14 px, fist cocked up 0.22 rad on a turn masked to the fist only by the fist/sleeve line
  (y-280) = 0.59(x-45)), overshoot at f15, held and shaking f15-31.5 with tremor growing, fist squeezing and pulsing.
  Face: brow drops 6 px, eye narrows 16 %, cheek snarls 6 px, nostril flares, teeth clamp f9-16, eye flicks to
  Sukuna's fist f11-19. Launch f31.6: the body scales toward the lens about the left edge (no edge strip), arm fires.
- Sukuna (late, loose, bigger): four chuckles f2-12 plus one at f25 (jaw, head tips back 0.075 rad, shoulders
  bounce 4 px); lazy wind-up f12-30 (slides 52 px, leans 0.05 rad, fist up 0.22 rad, sleeve with it) still moving
  while Yuji is held, settles f30+. Grin pulls wider f19-28, lower lid lifts f21-28, eyes drop to Yuji's fist
  f14-23. Launch f32.8 toward the lens about the right edge.
- Aura: drawn flame tongues off the silhouette, noise sampled at the foot point (distance gradient) so tongues stay
  attached; Yuji blue-white, on 2s, longest on his front; Sukuna crimson with a hot core, on 3s, heavier.
- Sky above the skyline repainted from its gradient (kills the cut-out halos), thin drifting haze; bigger rubble.
- p2: approach eases in hard (0.30x + 0.70x^4), 2-frame smear, arcs instead of different start heights, knuckles
  overlap 7 px on contact then rebound 16 px with decaying shake; squash 13 %; jagged branching cracks that grow
  over ~3 frames and define the shards; ring of uneven width that breaks up; clouds blown outward; outer shards
  come at the lens, inner ones fall away; pre-contact white blob removed; Yuji's ink line thickened to match.

## Revision 3 (after the second 4/10 critique): what the shot now does

- p1 drawings hold on 2s (`f = on2s(f)` for every figure pose; camera, dust and haze stay on 1s). Yuji's strain
  tremor runs on raw frames (`gF`) at higher frequency and lives mostly in the fist (fist-masked tremor 2.4x, arm
  1.2x, body cloth noise cut and kept off the face side). Deeper coil: Yuji's body goes back 46 px, leans 0.065 rad,
  shoulder hunches (-14,-22), elbow swings back 0.09 rad. Sukuna's elbow pulls back 26 px behind him on his lazy clock.
- Faces: Yuji's brow crushes 10 px, cheek snarl 10 px, nostril flare 4 px, jaw clamps harder (open 0.58), eye
  narrows 26 % then squints hard f20-24 and flies open on the yell. Sukuna's head cocks (snap f17), the grin slides
  12 px and widens 12 %, more teeth f24-31, eye narrows 28 % f19-26.
- Aura: the outline-hugging halo and rim were cut to a trace; flame tongues now break into separate licks.
  Neck gaps (Yuji under the jaw, Sukuna left of the scarf) are backed by a shifted copy of each body's own cloth.
- p2 hands: Sukuna's arm scaled 0.86 and Yuji's 1.06 about the contact point so the fists match. The arm drives
  from behind: the sleeve/elbow end travels only 60 % of the fist's offset, so both sleeves are in frame from the
  first frame and the forearm extends to full length at contact. Wrist roll (Yuji bend 0.22 rad + fist squash,
  Sukuna fist squash) squares up over x 0.55-0.97; fists clench harder f12-17; smear f15-18 stretches each arm back
  from its knuckles 22 % plus two drybrush ghost copies trailing.
- Contact f18: fists meet and squash 20 % across the meeting line on the contact frame; from f18.7 both are thrown
  back ~30 px with a decaying shudder and grind back in; a 28 px camera jolt; core flash and star ramp in over a
  frame so the touch reads; Sukuna's sleeve and Yuji's cuff blow outward (blow, ~5 f decay).
- Break: centre shards go first, edges 1.6 f later; faster outward throw, real gravity (5.5 px/f^2 scaled by
  nearness), steady spin per shard; full white from f32.6 (last 3+ output frames held white).
