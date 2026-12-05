# b6 rig: Sunset, five backs at the guard rail

Art: ref/gen/b6.png (1920x1080). Every figure is a BACK view: no eyes, lids or mouths are visible, so faces act
through head tilts, the back of the head sliding across as it turns, shoulders and breath. Wind blows right to left.

## Skeletons (reference pixels, y down)

**Gojo** (standing in front of the rail, hands in pockets). Head centre 415,366 (r 38x45), blindfold band y 372-398,
right ear 452,398, neck pivot 430,414, collar top y 418. Shoulders L 350,470 R 506,470; elbows L 338,600 R 525,600;
wrists in the pockets L 372,690 R 505,690 (hands hidden). Waist 428,660; jacket hem y 705. Hips L 385,720 R 470,720;
knees L 385,880 R 470,885; ankles L 365,1032 R 465,1038; shoes to y 1075 (planted). Hair: crown 415,366, spikes to
350,350 and 425,300.

**Nanami** (standing, hands in pockets). Head 1562,415 (r 33x40), ears 1528,440 and 1596,436, neck pivot 1562,458,
blue collar y 455-465. Shoulders L 1497,506 R 1650,502; elbows L 1487,620 R 1668,615; wrists in pockets L 1505,705
R 1650,700. Waist 1570,660; jacket hem y 728, back vent 1590-1600 x 650-730. Hips L 1530,740 R 1610,740; knees
L 1545,880 R 1605,880; ankles L 1555,1035 R 1608,1035 (planted). Forelock tuft root 1585,402, tip 1622,395.

**Nobara** (sitting on the rail, arms straight, hands planted on the rail). Head 762,625 (r 38x40), neck pivot
762,668. Hair lock streams left to 672,605..690,640. Shoulders L 708,690 R 820,690; elbows L 692,775 R 828,775;
hands on the rail L 660,858 R 848,858 (planted). Belt 760,772; seat 760,865. Knees hidden by the rail. Lower legs
come out under the rail at y 928: L 736, R 777; shoes y 988-1037.

**Yuji** (sitting hunched, arms forward and hidden by his back). Head 962,602 (r 46x44), ears 928,632 and 996,632,
neck pivot 960,650, hood 900-1026 x 648-700. Shoulders L 895,690 R 1035,690; waist 960,790; seat 960,865; thigh
bulges L 870,830 R 1052,830. Lower legs under the rail from y 928: L 902, R 1017; boots y 968-1035.

**Megumi** (sitting hunched, arms forward, hidden). Head 1172,602 (r 48x46), ears 1137,632 and 1207,630, neck pivot
1172,648, collar y 640-670. Shoulders L 1112,694 R 1240,690; waist 1175,790; seat 1175,865; thigh bulges L 1090,830
R 1262,830. Lower legs from y 928: L 1120, R 1205; boots y 968-1032.

Hidden / cropped: all faces, all hands except Nobara's, the seated knees (behind the rail), Yuji's and Megumi's arms.

## Layers (back to front)

bg (inpainted) / legs (the trio's six lower legs under the rail, seeded GrabCut) / meg / yuji / nob / gojo / nanami.
Nanami uses masks/nanami3.png (contour smoothed, gap between the legs closed so the art there travels with him) and
`outline` 1.9 so his silhouette is one ink line. Old masks cleaned by colour (sky and bushes between Gojo's and Nanami's legs removed, specks dropped). Necks, waists,
knees and elbows bend inside the layers. Behind the three seated bodies the background is rebuilt in the shader by
mirroring the city sideways across each silhouette edge (layerDist), so a leaning body uncovers houses, not blur.

Drawn pieces: white impact strokes at the two shoulder hits; birds; window lights.

## Acting (24 fps frame numbers; beats every 9)

- **Wind**: steady from the right, gusts at f18, f36, f48 and f60. The wind comes from the right, so each gust
  reaches Nanami first and Gojo last (delays: Nanami 0, Megumi 3, Yuji 5.5, Nobara 8, Gojo 11 frames). On each
  gust (`gEv` flick, `gJig` spring-back): hair spikes on all five heads bend downwind and spring back (Nanami's
  forelock lifts, Gojo's tufts follow through), jacket hems flick, Nobara's skirt pleats flick, Yuji's hood edge
  lifts and drops, Nanami's vent opens, and `cloth()` slides the folds and highlight slashes inside every back
  without moving the outline. Breathing is larger and on a different rate per person.
- **Nobara's hair**: a wave runs root to tip with the tips lagging and curling; in two lulls (f9-22, f46-56) the
  lock falls back toward the neck and shortens, then the next gust whips it out.
- **Reaction to the ink** (lands f58), staggered: Yuji f60.5 straightens, head tips back, hood bunches at the
  nape; Megumi f62.5 shoulders rise and pull in, head f63.5; Nobara f63.5 presses on the rail, elbows lock,
  shoulders come up, head f64.5; Gojo f65 tips his head to one side; Nanami f66 left forearm lifts and the hand
  comes half out of the pocket (the art's own wrist skin is stretched, nothing drawn).
- **Yuji** (restless, playful): heel jitters f0-12. f7-12 head turns to Megumi. f12-22 leans away
  (anticipation), f21-27 swings right from the seat: waist, then chest 1.5 f late, head 3 f late, hood and spikes
  later; left boot lifts and swings out as counterweight. **f27 shoulder hits Megumi** (stroke marks, hood bounces).
  f27-31 rebounds half way. **f36 Megumi's shove** throws him left past upright (spring), right boot lifts.
  f38-55 laughs: shoulders bounce, head back.
- **Megumi** (still, guarded): only breath and hair until f27. f27-30 knocked right from the waist, head left
  behind, spikes whip, left boot comes off the ground and stamps back at f34, right boot steps out to brace.
  f29-33 head turns at Yuji. f32-36 shoves back with the left elbow and the whole back, f36 contact,
  settles by f45, looks away f45-53.
- **Nobara** (leaning on her hands): soles stay planted on the road; her knees wag (shear from the sole up, periods
  21 and 25 frames) and the heels lift about 3 px, until f61-65.
  f29-33 head tilts over to the boys (hair lock swings late). f35-55 laughs: shoulders pump between planted hands,
  head tips back, leans away, knees wag wider.
- **Gojo** (amused): f8-14 head turns down to the kids, f14-27 weight moves onto the right
  leg: hips travel 12 px over planted shoes, left knee goes soft, spine and shoulders counter. f29-42 chuckles
  (shoulders bob, elbows flare). **f53 head snaps up first**, before the drop falls; hips square up, elbows pull in.
- **Nanami** (tired, apart): weight on the right leg. f29-34 glances at the noise, f36-46 sighs: shoulders rise
  and drop, head dips, elbows move; f41-53 shifts onto the left leg, right knee softens. f56 looks up second.
- **World**: crane up f0-50 (unchanged), clouds drift by height, sun sinks and shimmers, windows light up one by
  one, a flock crosses the sky and scatters at f54, grass and trees lean in the gusts, leaves blow.
- **Ink** (unchanged timing: drop f54-58, lands f58). `inkBlot`: the blot slams out in one frame, overshoots,
  recoils and settles; seven tapered fingers shoot out at their own speeds and stop; nine drops fly on arcs under
  gravity, stick, and start to run. No soft halo: the colour dies in a hard-edged grey stain with a darker rim
  that follows the black 2.5-3 frames late, bleeds around the blot and runs ahead along each drip; the bar at the
  top has an uneven edge that sags into the drips.

Tried and removed: a drawn cheek sliding out past the ear on head turns. It read as a second ear, off model.
