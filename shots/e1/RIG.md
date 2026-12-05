# e1 The box: rig and acting

72 f at 24 fps (90 output frames). p1 = shot f0-45 (`e1a.png`), p2 = shot f45-72 (`e1b.png`). Beats every 9 f.

## p1 Gojo (front view, bust; arms, hands, legs cropped out of frame)

Skeleton, reference px: skull centre 950,420 (hair out to r 470-600); face centre 965,570; neck pivot 975,850
(inside the collar); left eye opening x 700-885, lash band y 404-431, lower lid y 463, iris 805,445 r 28; right
eye x 1045-1205, lash band y 392-419, lower lid y 451, iris 1118,430; nose 985,630; mouth line 885,712 to
1097,698, lower lip 995,750; chin 980,830; ears 600,520 and 1330,470; collar top y 740, shoulders leave frame at
y 1000; loose bands cross the chest from 0,700 to 700,1080 and from 1230,1080 to 1920,740.

Parts (masks from `mk_parts.py`): `head` (hair, face, neck; under-paint 40 px below the collar) with `face` (skin
and eyes) and `ink` (fine lines) overlays on the same pose; `torso` (collar, jacket; under-paint 30 px below the
bands); `rib` (the loose bands). Drawn in code: the lid that covers the eye (`lidDrop`: the white lash band
travels down as one piece over the iris, lid skin stretches behind it), head shadow on the wall, chin shadow on
the collar, band shadows on the jacket, the four hide panels with stitches, folds and an eye each that opens.

Drawn in code since the critic pass: the shut eye (`lidDrop` with `eyeCurves`: lash-band bottom and lower-lid curves
measured from the art; the band lands along the lower lid, no iris may show on the two shut frames), the pupils
(`pupilMask`, only on iris blue so lids and hair cover them), flat cel tones for skin, skin shadow and hair
(`flatCel`), ink thickened 0.7 px so hairlines run less broken, one trace speck beside the right iris removed.

Acting: he knows he is caught and is amused. Chain: eyes -> head (2-3 f late) -> hair roots (2 f) -> tips (7-9 f).
- f0-11 comes up out of a tilt, chin lifts; breathing lifts collar and bands.
- blink on ones: half f5.2, shut f6.0-7.6 (two output frames), half to f8.4; both eyes together.
- f15.6-17.2 eyes dart 11 px left to the first wall as it arrives, brows lift; f18 it lands; f18.4-21.2 head follows
  (features slide 13 px, lean, 5 px shift).
- f21.2-24.4 second blink; the gaze swaps to the right behind the shut frames (f22.8); f23.4-26.2 head follows right;
  f27 right wall lands.
- f28.6-31.4 chin drops (features 9 px, head 8 px, tilt); f29.2-30.6 eyes back to us from under the brow.
- f31.6-34.2 the smile changes once: both corners up and out (10% wider), lids narrow 12%, brows come down.
- f36 top and bottom land: small duck, hair shudders. f38-41 lids lower to a third.
Close (face keeps its size and is covered, never scaled): f37-39.2 the slit drops to a band across both eyes; f38.8-40.6
the right wall sweeps over one eye; his other eye is left whole in a small window (output 51-52); f41.4-43 the seam
shuts on it; black by f43.5.
Panels: straight hard edges (bow cut to a quarter), a hard-edged cast shadow band on the face plus a soft falloff;
each wobbles a little when it stops, its eye cracks open 2 f after landing, looks at his face, blinks once, shuts as
the box closes. Dust falls from the seams. Camera: slow push with drift and roll, a knock from the side of each landing.

## p2 the cube (no person)

Cube: centre as drawn 962,855, half size 120, tips over the floor edge at 842,975. Layers bg, lines, cube, shadow.
Contacts sit on output frames (f = 0.8 x output frame): T1 8.8 corner hit, T2 16.0 edge landing, TS 20.0 flat slap,
TT 21.8 tap, last small rock to f23.2, then still (output 85-89).
- f0-8.8 falls tumbling from 820 px up (in frame from the 4th frame after the cut), stretched; on the last two frames
  one opaque combed smear with speed lines trails it. Camera looks up the hall and follows it down.
- f8.8 contact frame: corner on the floor, body squashed 15%, shadow and reflection meet under it; then it stretches
  as it leaves. Rings bend the floor reflections, drops fly, the tube dims and swings, dust falls, camera knock.
- f8.8-16 bounces 150 px, still turning. f16 lands on its edge (squash 10%), falls over, slaps flat at f20, far edge
  lifts and taps at f21.8, one smaller rock, rest; rings die out; drawn shadow fades in; camera creeps in.
In the room's light: green-grey tint, green rim on edges turned to the tube, darker green sides turned away. Its
reflection in the wet floor is broken into rippled bands and fades with height; blob shadow tightens with height.
