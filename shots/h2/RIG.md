# h2 rig: Yuji runs through fire (p1), then trades four blows with Sukuna (p2)

72 frames at 24 fps (p1 36 + p2 36), rendered at 30 fps, joined with `python3 engine/join.py shots/h2 p1 p2`.
Beats: 0, 9, 18, 27 in each part (shot f0, 9, 18, 27, 36, 45, 54, 63). Coordinates are reference pixels, y down.
Angles: + is clockwise on screen.

## p1: side tracking run (key.png rows 0..1080 = art, rows 1080..2160 = the fire plate with him painted out)

View: side, facing right. Figure drawn at scale 0.82 about the ground anchor (890, 1006) so he runs tall.

Skeleton (art):
- Head: neck (1262, 318); eye (1351, 259), half 15 x 13; mouth/jaw (1342, 309), half 18 x 10; hair roots (1300, 240).
- Near arm (drawn swung back): shoulder (1040, 275), elbow (800, 265), fist (640, 370).
- Far arm (drawn forward): shoulder (1165, 335), elbow (1275, 515), fist (1405, 395). Tinted darker (far side).
- Pelvis (890, 620), waist (1010, 480), spine direction (0.774, -0.633).
- Near leg: hip (890, 625), knee (1170, 710), ankle (1290, 925). Far leg: hip (895, 612), knee (650, 665), ankle (395, 705).
- Loose: hood (root 1228, 345), jacket tail (root 870, 505), torn trouser cuffs.

Parts (masks from parts.py): bg, farm, fleg, nleg, head, body, narm (back to front as listed in shot.json, the shader
draws far arm, far leg, pelvis cloth, near leg, head, body, near arm). Palettes: arm (both arms), cloth (legs, body).

Acting: he is running flat out toward a fight, jaw locked, teeth bared. 18-frame stride, contacts on the beats (near
foot f0 and 18, far foot f9 and 27).
- Legs: two-bone IK on each layer (thigh, shin, foot as rigid pieces with round caps); the planted foot's ball rides
  the road at exactly the plate's scroll speed, the heel peels and the toe rolls off before toe-off, the recovery leg
  folds high (kick grows after f14). Torn cuffs flutter late.
- Body: bob (fast drop on contact, slow rise), forward lean that deepens f25-34, shoulders counter-twist against the
  hips at the waist (0.065 rad on the stride plus a 9-frame variation) at f - 1.5.
- Arms swing against the legs; forearms follow through at f - 1.2..1.3; shoulders slide with the chest twist.
- Head rides the chest at f - 2.5 with its own lagging bob (dips after contact, lifts at push-off, a 13-frame nod); jaw opens on each push-off and wide for the yell f26-30; brow
  drops for the yell; eyes glance down the road f10-16; one blink f14.5-17.7 (drawn lid + lash line, 1-2-1).
- Hair roots/tips at f - 4.5 with flutter; hood (scarf) at f - 6 and jacket tail at f - 5 drag and whip (bigger swing).
- World: fire plate scrolls and wraps (road at ground speed, flames slower), flames flare on landings, embers,
  a dark contact shadow fused to each planted sole (125 x 13 px) plus a soft body shadow, a bigger dust wedge torn up
  behind each contact and 10 chips thrown back (the last four are embers); white slashes on f9, 18, 27; camera
  tracks, whips in at f18 and pushes in to a chest-up framing f27-36 (view 600 px tall, not 405: less upscaling).

## p2: four blows (key.png = ref/gen/h2b.png)

### Yuji (left, 3/4 profile facing right; legs cropped)
- Hip pivot (230, 1060) off frame; waist (330, 770); neck (470, 505).
- Punching arm: shoulder (535, 585), elbow (760, 540), fist (975, 505). Back fist at the hip: wrist/cuff (140, 812).
- Eye (548, 358), half 24 x 17, tilt 0.35; brow (560, 335); mouth (548, 455), half 32 x 15; face centre (500, 390).
- Hair roots (440, 300). Hood around (150, 420).
- Parts: yhead, ybody (coat + hood), yfist (back fist), yarm (punching arm). Palette ycloth for body, fist, arm.

### Sukuna (right, 3/4 profile facing left; legs cropped)
- Hip pivot (1560, 1080); waist (1500, 800); neck (1495, 455).
- Guard forearm (raised, takes the punches): elbow (1085, 630), wrist (1190, 285).
- Claw hand: wrist in the sleeve (1890, 735), knuckles (1775, 690).
- Eye (1420, 302), half 29 x 16, tilt -0.5; mouth (1445, 388), half 48 x 22; face centre (1420, 330); hair (1470, 245).
- Big sleeves: left hem around (1030, 840), right around (1880, 900).
- Parts: sarm, shead, sbody, sclaw. Palette sskin for forearm and claw.

### Acting
Yuji is all-in and furious; Sukuna is amused, barely moved, enjoying it. Different clocks: Yuji works on the 9-frame
blow cycle; Sukuna idles on 23 and 9.7-frame sways, laughs on a 3.1-frame chuckle, flexes the claw on 13 and 5.3.

Every blow is a beat (tb = frames since the beat):
- tb 0..0.9: the impact frame (1-2 output frames): both figures flat black silhouettes on paper white, black rays,
  the star with an ink rim. Then a hard return to colour.
- tb 0..3: contact held. Yuji is pressed in (+18 px plus whatever Sukuna's forearm gives) so the fist sits against
  the forearm's side; the forearm turns back at the elbow under it (0.03-0.12 rad by blow) and squashes at the
  contact; the fist squashes; Sukuna's body is pushed 12-26 px (blow 3: he pushes INTO it).
- tb 3..4.5: recoil: Yuji's torso thrown back 50 / 64 / 92 px (blows 1-3), head snaps back, the arm bounces off
  with the elbow bending, brow lifts; settles over tb 4.6..8.6. Sukuna's forearm springs back (2.4 Hz).
- tb 4.4..7.2: wind-up: hips back 34 px and down 16, chest leans back, shoulder back 0.32, elbow cocked 0.9,
  arm foreshortened 12 %, back fist pushed forward; he yells (jaw 0.75, lid squint) while he coils.
- tb 7.2..9: a 2-frame smear into the next contact.
- Chain: hips lead at f + 0.6..1, chest f + 0.5 / f - 1, head f - 1.5, hair f - 4.5, hood f - 2.5..3.
- Sukuna: grin widens (jaw + mouth corner) and the claw clenches a frame after each hit; sleeves whip at f - 1.5
  and f - 2.5; eyes and face track the cocked fist; he braces the forearm as it comes. Laughs f10.5-18 (jaw,
  shoulders, head tips back), blink f13-16; chin forward f18.5-26 and claw rises after blow 3; blink f31.5-34.5.
- f27 blow 4 (tight on the fists, view 540 px): no release: they lock and grind with a tremble to the end.
- Camera: wide, close on Yuji, close on Sukuna, tight on the fists (cuts on the beats); it does NOT follow the
  figures (so their recoil reads); shake after the impact frame, roll per blow.
- World: flames waver and lick upward on their own (warped fire plate, fbm flicker); every hit throws a blast and a
  travelling heat ring outward from the contact, rays, 20 embers and sparks blown out and falling; fire rim light on
  each figure's silhouette edge; a warm light pulse on both after the impact frame.

## Drawn pieces
- Eyelids (p1 Yuji, p2 Yuji squint, p2 Sukuna blinks): the head layer's own flat skin (sampled from the traced
  layer, so it matches exactly) down to one lash line in the art's ink colour; no rim.
- p1: a clean trouser leg under each traced leg (thigh and shin as tapered capsules from the IK, the art's flat
  trouser colour (sRGB 0.149, 0.127, 0.19) with a thin ink line), so the torn cloth sits on a readable leg
  with a clear knee; pelvis trouser cloth that joins the two thigh roots; contact shadows, dust, chips and embers.
- p2: the impact frames (silhouettes, rays, inked star); Sukuna's forearm is drawn a second time over Yuji's fist
  near the contact, with its ink edge and a contact shadow in the fist, so the fist presses against its side.
- p2: the paint under the moving arms is replaced by fire taken from beside it (the inpaint blur showed as a ghost
  arm); a sliver of sleeve outline in the coat cut and a sliver of collar line in the head cut are masked off.
