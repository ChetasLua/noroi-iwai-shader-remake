# f1 rig: Sukuna praying, out of the ink (src_clean.png, 1080×1920, y down)

72 frames (24 fps units, f fractional), 90 output frames. Beat = 9 f. All coordinates are reference pixels.

## The figure (one, front view, cropped at the forearms)

| joint / feature | where |
|---|---|
| head | face centre (545, 1190), radii (122, 138); hairline about y 1070, spikes to y 900; chin hidden behind the hands, about (545, 1316) |
| neck pivot | (545, 1300), inside the scarf collar |
| eyes (shut in the art) | lash lines: left (458, 1178)–(512, 1183), right (575, 1178)–(640, 1172); lower lid line about 11 px under |
| brows | left (460, 1150)–(520, 1178), right (560, 1170)–(640, 1140) |
| second eye marks | y 1220 beside the nose, left alone |
| nose, mouth | tip at (543, 1205) behind the index fingertips; mouth fully hidden |
| ears | (405, 1190), (690, 1185) |
| shoulders | under the robe, about (200, 1420) and (880, 1420) |
| elbows | off the bottom of the art: about (240, 1970) and (752, 1940) |
| wrists (black bands) | (452, 1530), (642, 1530) |
| hands | folded fingers / knuckles y 1340–1400; index fingers steepled from knuckles (492, 1338), (598, 1338) to the shared tip (543, 1208) |
| loose | hair spikes (root (545, 1085), reach 190), scarf collar (ellipse (540, 1345) r (275, 128)), wide sleeves (|x − 540| > 150, y > 1380) |

Hidden or cropped: mouth, chin, upper arms (in the sleeves), elbows, everything below the chest.

## Layers (shot.json, back to front; masks/make_parts.py)

| layer | what |
|---|---|
| bg | the eyed mass; inpainted under the figure |
| whole | never painted: the old whole-figure silhouette, kept only as a distance field for the red rim light |
| body | robe + scarf; continues 36 px under the head and 34 px under the arms |
| head | hair, face, ears, cut along the collar; continues under the fingers |
| arml, armr | each hand with its forearm (hands mask split at x 545); both have distance fields (cast shadow, under-paint tests) |

## Drawn in the shader

- **The four eyes of the mass** (bg loop): shut = one dark seam with a faint red crack, from frame 0; on its beat
  (f 0, 9, 18, 27) the almond opens over ~4 output frames (cubic ease-out, one frame wide past open, settle) with
  heavy ink lids thinning to the corners; a drawn dark-blood iris, black pupil and highlight sit under the lids,
  start on him, dart on their own clocks and fix on him again at 52. Lids fade once the whole mass opens (30-50).
- **His open eyes** (`drawEye`): left opens first, right 1.3 f later; a contemptuous squint snaps in at 58.5
  (lids -30 %, slit pupils narrow); pupils look down, up and off toward the mass, then dart to the lens at 61.8 and hold.
- **Nose under the fingertips** (`facePatch`): lit ridge, soft shade both sides, bridge line, nostril wing.
- **Slam smear** (one output frame, 44): drybrush ink dragged from three earlier hand poses. **White frame** (45):
  full frame bone white, only his ink stays black.
- **Ink reveal**: recedes from the hands, down the sleeves last, in vertical strands; persistent droplets are left
  where the front passes, then shrink and fall (no per-frame dither).
- Shade on the chest between the arms; cast shadow of the parted hands; ink dashes thrown by the slam.

## Acting

| frames (24 fps) | what happens |
|---|---|
| camera | near-locked: one slow push (view 708 -> 662) over the whole shot, a 30 px tilt up with the head (50-58), a 2.5 % jolt on the slam. No zoom carries the acting |
| 0-27 | Breath on an irregular ~29-frame cycle: chest first, scarf fills and rolls (f-2.2), shoulders a beat later (f-3 / f-4.2), lapels (f-3.5). Head roll on two sines, hair trails it 3-7 f. Each eye behind opens on its beat; brows twitch, fingers press, the gust pushes hair, scarf, sleeves |
| 28-32.4 | Fingers part: each hand turns at its wrist joint above the band (WJ_L / WJ_R), forearms stay straight and only swing slightly about the elbows; wrist bands stay on the forearm |
| 32.4-34.6 | Hold open, drifting a hair further and lower |
| 34.6-36 | Slam (linear close, smear frame at out 44) |
| 36 | White frame; hands land past the lock (pressed, -0.30) and recoil (damped cos); elbows kick in, fingers flex; shoulders drop and bounce, chest exhales, head nods, scarf slumps; ring (70 px) through the mass, tendrils flare, red motes thrown outward 160 px from the hands |
| 42-49.4 | Settle, then chin dips (anticipation, last 3 output frames) |
| 49.4-55 | Head lift on an arc: -3.05 bow (about 30 px), roll leads, overshoot at 54.2, settle; hair trails by spike; hands follow 1 f late and rise 20 px so the fingertips stay on the nose bridge; tendrils rise 45 px and flex late toward their tips; eyes crack and burn from 49.5, open on 53.8 |
| 54+ | Bloom: red light spreads from his eyes over 3-4 frames, lights his highlights and the background mass; blacks stay black, no full-frame wash |
| 57-72 | Squint, blink (63.7-66), pupil dart to lens and hold, slow finger-pressure shift, breath continues |
