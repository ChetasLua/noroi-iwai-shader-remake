# a2 rig: Sukuna's four eyes (36 f, rendered 45 frames at 30 fps)

No person in frame: the four eyes are the character. Each is rigged as lids over an eyeball, measured by
`make_masks.py` (writes masks, `masks/rig.json`, `masks/_overlay.jpg`).

## Skeleton (reference pixels)

| eye | aperture centre | tilt (rad) | half length | pupil centre | wing points | drawn drips (x, top, tip) |
|---|---|---|---|---|---|---|
| TL | 423.7, 357.8 | 0.2555 | 220.0 | 444, 352 | left | 270 458-535; 282 460-624 |
| TR | 1486.2, 356.1 | -0.2653 | 225.1 | 1470, 347 | right | 1607 462-564; 1503 482-623 |
| BL | 602.7, 827.3 | 0.1637 | 105.3 | 613, 827 | left | 540 888-1009 |
| BR | 1312.7, 829.8 | -0.1431 | 104.4 | 1307, 822 | right | 1275 878-942; 1368 888-999 |

Upper and lower lid edges: 13 stations along each eye's axis (HU / HL tables in shot.glsl), Catmull-Rom between,
set a few pixels into the black lid ink so a moving edge is ink on iris.

Layers: bg (inpainted), tl, tr, bl, br (lids + iris + attached drips, shared palette), spl (all detached spatter).

Parts inside one eye layer (split by the lid curves in the shader, not by masks): upper lid with its brush strokes,
lower lid, eyeball (iris + slit), outer wing, inner tip, drips.

Repairs in code: BR's traced lower lid broke into striped blocks under the pupil (trace fault, ref x 1215-1355,
y 858-900). Over n 0..0.76 of BR's lower lid, up to 36 px below the lid line, the lid is sampled from BL's own lower
lid, mirrored end for end and seated on BR's lid curve (L_BL, same palette). The slit's squeeze (pupil x-scale)
fades out 6-28 px inside both lid lines so it never smears lid strokes. Drawn drips are hidden only below their
neck (DNECK, where the drip leaves the lid ink) through a column that opens from a point, so no square notch.

Drawn in code: the seam before an eye opens (tapers to points at both ends), the running bead of each drip, falling drops, flung droplets, ash,
miasma, the paper's light.

## Acting (24 fps frame numbers)

- TL, f0.6: torn open in 2.2 f, overshoots 14 %, settles. Eyeball rolls down from under the lid, pupil blown then
  slits. f4.6 looks right to where TR will open. f13-17 one slow blink (shut about 1 f) while the gaze drops to BL's
  place. f19.5-28 squints (upper 20 %, lower lid up 10 %) at the newcomers.
- TR, f9: lazy. Half open by f11, holds, the rest f13-16.4; lower lid held high until f16; pupil stays wide longest.
  Flinches 30 % at f18.6-22 when BL tears open.
- BL, f18: flutters. Open f19.7, twitches nearly shut f21.4, open again f23.6; lower lid tic f24-29.
- BR, f27: the accent. The slit is lit and bulging on beat 27 and held about one output frame longer than the
  others; the lids snap at f27.8 to 130 % in 1.3 f, pupil slits at once. Its splatter is thrown hardest and it flings
  11 droplets (the others 5) at 1.6x speed.
- All: gaze goes to the next eye's place about 4 f before its beat (TL first, the others 0.6-1.1 f late), small
  saccades on separate clocks (4.3, 5.6, 6.9, 8.2 f), pupils pinch when another eye flashes.
- f30 (stare): all four snap to the lens (gaze centred), widen (staggered 0 / 0.35 / 0.7 / 0.2 f), pupils to hairlines,
  lower lids creep up f31.5-36.
  The stare is never a held picture: each slit clenches to a hairline for about 1.5 output frames on the flash,
  one output frame after the last (CT = 30.1, 30.9, 31.7, 32.5: TL, TR, BL, BR), then lets go slightly wider and
  flickers on its own noise; the upper lid drops 4.5-7 % (per eye) right after its clench and holds with a small
  tremble; the pupils shiver (noise, 4-7 px, harder just after the clench).
- Follow-through: brush strokes above the upper lid trail the lid edge by 2.2 f; outer wing whips from T0+1.4
  (own frequency per eye) and again at f30.8; inner tip quivers from T0+2.0; whole eye kicks wider and flatter on
  opening.
- Rim: no bloom. On each opening a drawn rim in two flat tones (hot inner band, dark red outer band) with ragged
  noise edges hugs the lids, flares with the opening's pulse and draws back in; nothing is shaded by distance.
- World: seam glows along the lid line 5 f before eyes 2-4 open; spatter is thrown outward and lands by T0+3;
  droplets fly on ballistic arcs; drips run from T0+3.2 in 2-3 stick-slip surges (the bead hangs
  and swells, then slides with acceleration and stops); at the tip a bead swells, pinches off along a thinning neck
  and the drop falls with real acceleration, again on the punch (f30.6+); three new drips well out of the lower
  lids of TL, TR and BR on the flash (f30.4, 31.3, 32.0), hang and swell, then run accelerating; paper is lit by each eye; ash and miasma drift up.
- Camera: close on TL (viewH 764), whips out for TR from f7.6 (1004) and BL from f16.6 (1046), creeps in between
  beats, jolts on each tear, punch to 884 at f30 with shake, eases to 960.
