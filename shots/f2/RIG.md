# f2 rig: Malevolent Shrine rises (ref/gen/f2.png, 1920×1080, y down)

72 frames (24 fps units, f fractional), 90 output frames, beat = 9 f. No person in the shot: the shrine is the
creature. Front view, symmetric about x = 960, standing on the water line y = 768.

## Skeleton (reference pixels)

| part | layer | measured |
|---|---|---|
| body: pagoda, rib cage, gate, bone island | back | spire tip (960,10), top roof to y 150, spire root (960,128); rib cage centred (960,560), ribs spring from (960,655); island y 640–768 |
| far-left skull pillar (small) | pilLL | base joint (375,640), neck/mouth joint (373,592), mouth cavity y 580–615, head centre (372,500), horns above y 462, horn tips (250,356) (468,376) |
| left skull pillar (tall) | pilL | base (643,600), neck (645,512), cavity y 490–545, head (650,380), horns above y 332, tip (498,172) |
| right skull pillar (tall) | pilR | base (1283,598), neck (1283,510), cavity y 485–540, head (1275,380), horns above y 332, tip (1422,170) |
| far-right skull pillar (small) | pilRR | base (1547,640), neck (1548,592), cavity y 578–612, head (1548,500), horns above y 460, tip (1667,360) |
| centre skull | cskull | hangs on the ribs, pivot (958,335), tooth line y 440, fang tips (898,558) (1018,558), sockets (912,367) (1006,367) |
| hull, refl | never painted | hull = whole shrine silhouette (foam line, sky under it); refl = the painted reflection (replaced) |

Masks: `mkmask.py` (hull, refl), `mkparts.py` (polygons inside the hull; back = hull minus parts). The pillars are cut
at their feet where the bone heap covers them; nothing moves at that cut (the base bend ends above it).

## Drawn in the shader

- The reflection is not the painted one: it is the posed shrine sampled mirrored about the water line (squash 0.85),
  tinted, broken by streaks and bent by every ring, so it follows each jaw, lean and nod.
- Mouth opening (`gape`): the skull lifts and the cavity between the fang rows opens or shuts; the tongue ripples.
- Ink-cloud sky under the hull. Behind a tall pillar that has not come up yet the back shows an open gap (its
  under-paint is held back until the pillar stands in front of it).
- Blood threads and drops from 10 tips (eaves, fangs, horn tips), each with a splash ring and jet; boil, foam,
  spray; rings; ember sockets; slashes.

## Acting (frame timeline)

- **0–6** water boils and heaps up over the spot; camera framing locked (view 1000 px tall, no zoom), a slight tilt up
  with the spire. Body rises by pure vertical travel (790 px by f 23, fast then heavy), overshoots 9 px at ~24 and
  sinks back by 27; sheets hang off the eaves.
- **4–14** the pillars breach AFTER the body, each from its own depth (lags 70/150/100/190 px) and shoot up to catch
  it, each tearing its own foam hole; jaws clenched; each leans outward and swings upright on its own spring
  (from f 9 L, 11 R, 12 LL, 14 RR; 1.1–1.7 Hz), the skull answering 3 f late the other way, horns whipping 2.5 f after.
- **15 / 18.5 / 21.5 / 24.5** first roars, one after another: L one long roar, R barks twice, LL holds a howl,
  RR chatters. Each sends its own ring and kicks its trunk. Centre-skull sockets take fire 20–25, it lifts 19–26.
- **27** the centre skull slams down, lunges, fangs drop; whole mass squashes onto the water and rebounds; spire
  whips; the great ring spreads (4 crests).
- **27–54** ribs breathe (inhale 45–53), pillars sway and breathe on noise clocks, drops fall and splash, clouds
  shear and boil, camera creeps in hand-held. 46–53 every jaw clenches, centre skull lifts its chin.
- **54–71** 22 single slashes on a fixed schedule (SL_T / SL_Z), 3-6 alive at once; every skull screams at 54
  (L +0.8, R +1.3, LL +2.0, RR +2.6 f) and again, shorter, at 63. Negative impact frames on the five close hits only:
  output frames 68, 71, 72, 77, 80.

## Round 3 additions (answering qa/CRITIC.md)

- Landing weight: the mass heaves 2% past its height into f 21-29 (stretch about the water line), then squashes on 27.
- Pillars breathe on their own clocks (31/37/26/41 f, asymmetric), idle lean noise is larger and faster after 26;
  each pillar's sockets ignite 3 f before its own roar (eyes centred (377,487) (637,364) (1285,364) (1542,490),
  only dark socket pixels are tinted) and flare on its own scream delay after 54 and 63.
- Loose heap skulls (430,705) (205,708) (1488,705) (1712,708) (622,738) land tipped and rock flat on their own
  springs at 28.5/31/30/34.5/39, then jump on the cuts.
- Water: the surface domes over the roof (f 0-6) and over each pillar before it breaches, with a broken foam lip;
  the foam is clumps that hang on the silhouette. Spray is 60 ballistic drops (big first, then smaller) thrown in
  arcs from each breach, plus a low sheet all along the base on 27. Open water is calm with long soft highlights.
- Reflection: horizontal slivers of irregular length (rows widen with distance) that drift and merge, darker and
  more broken further out. Rings: a swell from the rise (1.5, 6), one heavy ring born along the whole base on 27
  (then 30.5, 35), ragged fronts, and they bend the reflection.
- Sky: far plane with its own parallax (moves and zooms less than the shrine), shearing bands, pulled in toward the
  shrine during the rise; a near plane of thin ink wisps moving faster. Edges sample mirrored, so no dead corners.
- Slashes: fixed where they land, draw on in about 1.5 f with a bright head, taper, hold as hair lines and open
  into thin dark-red slits. The picture parts along every slash (finite, fades with distance), not only the 5 long cuts.

## Round 4 (answering the 6/10 critique)

- Slashes: finite segments tapered at both ends, drawn across in half a frame, flare 1-2 frames and vanish; close
  and middle ones leave a faint dark scar for ~4 f. Depth: close = thick with a hot halo, middle, far = hair-thin,
  dimmer and drawn BEHIND the shrine (masked by its alpha). Each close/middle hit: the picture slides along the line
  (local, within its length, creeps back over ~6 f), the shrine shakes 2-3 frames perpendicular to the cut and
  settles (`gShake`, applied inside shrineAt so the reflection shakes too), a ring and a spray crown kick up where
  the line crosses the water. No pale cross-dissolve frame and no random dim frames any more.
- Mouths: `gape` uncovers instead of stretching: the upper jaw lifts, the gap shows the drawn throat at 1:1
  (mirrored back and forth through the top of the cavity band), shaded deeper in its middle; the red glow on the
  mouth is much weaker so the striations read.
- Rise: no zoom, vertical travel only, overshoot and settle; the water heaps 26 px against the rising mass with a dark
  body, pale pour streaks and a clumped foam crest; the opening dome is 46 px; each eave/horn tip pours a sheet as it
  clears (`clearF`) that lands 3.5-6 f later as a crown of drops + column + ring.
- Seat ring (27): one explicit ring from the base with a crest highlight and a dark trough behind it, thinning and
  fading over ~15 f; it bends the reflection.
- Hold: runnels of blood stream down the bones and lower tiers from surfacing until ~43 (fixed to the shrine);
  two runnels per pillar crawl out of each lower jaw and down the trunk on their own clocks (27-62); eyes heat-breathe
  out of phase (17/23/19/29 f, centre 21 f); jaws settle after the seat and breathe on the hold; the reflection
  wavers; clouds shear with stronger band parallax and change shape (time-varying warp).
- Sky/water at the start: the sky under the hull is hard-edged ink like the painted clouds and replaces the plate's
  blur halo; the replaced water under the reflection is a flat red with drawn horizontal ripple strokes.
