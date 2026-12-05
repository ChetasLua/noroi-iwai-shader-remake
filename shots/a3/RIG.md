# a3 — Title 呪 in ink (36 f at 24 fps, 45 output frames). No figure: the elements are the rig.

## Elements, measured on ref/gen/a3.png (1920x1080, y down)
- Paper: layer `bg` (inpainted under the ink).
- Kanji: layer `ink` (masks/kanji.png = the two large connected components of the old ink mask). Six strokes, split by
  `region()`; each has a brush path (`SP`), an impact centre (`PC`), an end point and end direction (`SE`, `ST`):
  0 口 left upright (420,310)->(460,760) | 1 口 top bar, right upright, bottom bar (560,320)->(780,330)->(560,640) |
  2 兄 mid bar, left upright, top bar (1180,410)->(860,440)->(800,170)->(1180,110) | 3 兄 corner and right upright
  (1180,110)->(1430,180)->(1180,420) | 4 left leg (940,500)->(470,1005) | 5 hook (1110,490)->(1040,850)->(1590,880)->(1420,610).
- Blots: layer `blot` (masks/blot.png = the 418 small components: three splatter clusters and dry-brush specks).
  Ten big ones are flight targets (`DR`): (397,152) (290,222) (356,203) (549,43) from stroke 0; (1509,496) (1681,354)
  (1592,449) (1417,531) from stroke 3; (435,926) (360,978) from stroke 4.

## Drawn in code (not in the art)
Two-frame slams: frame A = the brush ~2/3 along its path, the stroke thin (eroded 3-7 px), single dry-brush bristle
lines running ahead of the front along the path; frame B = landed, overshot fat (+3 px, soaks back over ~2 f),
spray thrown forward. Thrown specks, sheet ripple rings, red seep. Drips: one continuous signed-distance body per
column, measured from the ink edge straight above (traced on the distance field): root fillet, tail thinning with
length, tip bead that stretches with tip speed and rounds up when slow; heroes swell, run, then a drop separates and
falls clear, accelerating. Burn: one silhouette (kanji + blots, dilated 2 px, hook's dry-brush tail closed by +6 px
inside a capsule mask around the hook end, small boil on twos), 2 px hard red rim line, white-hot core with a smooth
warm edge; one smooth red glow off the kanji only (splatters get a rim, no halo); flame tongues in two flat cel tones
with heights traced continuously on the distance field; shock ring; 22 individual sparks (own origin on a stroke,
birth, speed, drift, life; a third flash for one frame) drawn as short hot streaks; spray lifting as sparks.
(Removed after critic 1: wet sheen, wet-edge creep texture, quantised 11 px flame terraces, ember particle grid,
far-field white bloom, art-alpha double edge in the burn.)

## Timeline (f in 24 fps frames; output frame n = f 0.8n)
- Frame A of stroke k at AF = 0, 3.2, 6.4, 8.8, 12.0, 15.2 (output 0, 4, 8, 11, 15, 19); the sweep starts 0.3 f
  before A, lasts 0.85 f (fast start), lands at AF+0.55; frame B (output 1, 5, 9, 12, 16, 20) is the hit frame:
  camera 14 px against the stroke direction, 26 px push-in, roll, paper darkened 13%; the next frame springs back
  5 px past rest; then still. Ripple, specks and blot bloom keyed to the landing.
- f6 on: drips start under laid strokes, each column on its own clock (delay up to 11 f, creep 2.5-6 f, hang, run).
- Hook lands f15.75; black kanji holds; f16.6-17.5 edge seeps red; camera breathes back.
- f17.5 CUT. Output 22: inverted frame (unchanged). Output 23: white flash with a faint grey-pink kanji ghost at the
  scale and place the fire opens on. f19.05 on: fire; the glow grows in over output 24-27, kanji overshoots +3.5% and
  snaps back, shock ring, sparks, drips keep running, heroes drop beads.
- Exposure f28.6-33.2 (output 36-41): additive pink lift of the ground, overall gain, kanji edge blooms out up to
  16 px, strokes crisp, then mix to white; output 42-44 pure white.
