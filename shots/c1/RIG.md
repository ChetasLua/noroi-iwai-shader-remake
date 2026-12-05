# c1 — The veil comes down over Shibuya (72 f, rendered at 30 fps = 90 frames)

No hero figure. High wide view of the scramble crossing at night; the cast is the place. Everything below is
measured on `ref/gen/c1.png` (1920×1080, y down).

## Cast, measurements, layers

| element | where (ref px) | layer(s) | how it is cut |
|---|---|---|---|
| veil (black ink, top) | curtain y 0–450, tongues to y≈470 | `ink` (coverage only) + drawn runs, beads, drops | black connected to the top edge (`make_masks.py`) |
| screens, windows, headlights, lamps | 20 big screens (boxes in `BOX[]`), window bands, 9 cars' headlights, 5 street lamps | `lights` | colour (`make_masks.py`) |
| walkers on the carriageway | polygon (425,848)…(1560,822)…(1470,1080),(440,1080); people 18 px tall at y≈820, 36 px at y≈1040 | `crowd0..3`, 127 blobs, shared palette | colour distance from the asphalt→stripe line; 4-colouring so blobs whose boxes touch are in different layers; per-blob box, heading, pace, seed in `BLOB[]`/`BPAR[]` |
| trees | 10 street trees (crowns y 610–800), near bushes bottom-left (0–130, 760–1080) and bottom-right (1540–1920, 880–1080) | `trees` | teal colour test |
| signal | pole x 1826–1899 (collars y 766–796, 924–975); arm (1817,793)→(1505,847); end bracket (1471–1511, 836–875); head (1416–1704, 859–984); lamp centre (1626, 925.6) r 36; lower bracket (1700–1818, 897–951) | `signal` | polygons + its own dark paint |
| the moving car | bottom-left, centre (325,1032), heading (−0.89, 0.45) | in `plate` + `lights`, moved with `slide` | — |
| static city | everything else | `plate` (holes where movers were drawn), `back` (ring round trees/signal, continues under them), `bg` (coarse filler) | `make_parts.py` |

**Road (rigid).** On the carriageway (`onRoad`) the plate is never warped. Three kinds of pixel are repainted by
`roadVote` (a vote of clean plate samples along the local zebra direction `FIELD[]`, all-round where the field is
unsure, sampled at a fixed pixel size so nothing changes with the zoom): walker holes, the ink ring each walker left
in the plate (`crowdDist < 3`, from the crowd distance layers) and the baked walker shadows (road-coloured pixels
whose up-right ray `-LS` reaches a walker, `inBakedShadow`). Lit stripe (208,208,227) or lit asphalt (62,75,118) comes
out. Shadows are then cast again per walker (below). Colours measured on the art: shadowed stripe (97,106,144),
shadowed asphalt (32,44,74); shadow direction `LS` = (-0.87, 0.49), length 1.25 H.

## Acting, on the frame timeline (24 fps frame numbers; one beat = 9)

**Veil.** The whole ink mass comes down: `veilDrop(x,f)` = 280 px × (0.3u + 0.7u²) eased in, + an 8 px lurch on each
blackout, scaled per lobe (valueNoise over 150 px, 0.72–1.28) with a slow bulge; the curtain also stretches 1.22×.
Tongues fatten by up to 6.5 px (dilation in 3 sub-steps so thin tongues do not comb). Buildings disappear under it;
the edge advances about a third of the frame by f71. Twelve fat drips hang from the drawn tongue tips (`TIP[]`,
measured from masks/ink.png): each grows with ease-in over a 26–40 frame cycle, the bead swells 0.9→1.6×, the neck
pinches in the last 22 %, it lets go (the drip recoils), the drop falls 14τ + 6τ² (out of frame in ~8 frames) as a
teardrop whose tail is half its speed, with a thread that snaps in 2 frames. No free-floating dots.

**Lights.** Each block fails on its beat (f36 x<470, f45 x>1295, f54 470–940, f63 940–1295): 3 frames of on/off
stutter (screens, windows, lamps, the street ambient), then the block pops (screens fold to a hot line in 1.2 f, line
gone by 2.6 f; lamps and headlights die like filaments in ~1.2 f), the remaining windows ripple out from the block's
centre over 5 frames (2.2 for the last block). Lit paint baked into the plate (screens and windows under the lights
mask, lamp pools) dies with the same timing (`em × killP` → 8 %). Dead screens are near-black glass with a dim
diagonal sheen. `allOut` forces everything but the signal dark by f65.8; the dead city ambient drops to 0.12.
Walker shadows go out with their block's light.

**Walkers** (127 blobs; `walker()` builds each one's state). Kinds: tiny fragments (stay), groups (slide rigid as one
silhouette), singles (2·B.w within 1.3× the depth height `Hy`). Every walker is on its own twos, with heading, pace
P.z × 0.032 × H px/f (they cross a good part of the zebra in the shot), step 10.5–14 frames, phase, lag and one of four
tempers (0 slows and stares, stops; 1 head down, stops dead late; 2 hurries then bolts; 3 backs away then runs back).
Singles: the traced body rides rigid above a curved hem (0.42 H, tilting with the hips) with bob (up at passing, dip at
contact), side-to-side weight shift, lean, the duck on each blackout, heads whipping toward the dying quarter. Below
the hem the legs are DRAWN in the figure's own trouser colour (sampled from the layer): pelvis, thigh and shin by knee
IK (leg 0.465 H), dark shoes, thin ink line; stance feet are planted (move back exactly at walking speed), swing feet
lift 0.045 H and swing forward eased; the far leg is drawn first and darker. Every walker casts its own shadow from
the posed body (two legs from the feet, body, head; groups one capsule) in the art's shadow colours.

**Trees.** Unchanged: leaves in moving air, a gust down through them one frame after each blackout.

**Signal.** Arm + head hang off the pole and ring after each blackout as before. The glow builds over 6 frames
(f61.5–67.5), then breathes once a beat (±16 %); red spills onto the dead city (luminance-weighted, 420 px), plus a
near wash on the pole, heads and road.

**Cars.** Bottom-left car as before (rolls, brakes at f37). The seven cars on the left road (`CAR[]` boxes) are now
moved rigidly down their lanes (0.012 × width px/f, growing 0.65 %/px of descent), the vacated spot filled with the
road colour measured behind each; each brakes 1–2.5 frames after its block dies. Headlights travel with the car.

**Camera.** Hand-held push 1040→850 px view height toward the signal, fbm drift and roll, a kick and 4 px shake on
each blackout.

## Known limits
- Static plate people not in the crowd masks keep their baked shadows; stripe ends next to old walker positions
  still show some dashed edges from the trace (rigid, no longer flickering).
- Drawn legs are simple two-segment legs; at the far end of the crossing they read as small dark V shapes.
