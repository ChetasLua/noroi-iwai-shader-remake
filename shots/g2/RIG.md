# g2 Hands: rig and acting plan

108 frames at 24 fps (135 at 30 fps), two parts joined with `python3 engine/join.py shots/g2 p1 p2`.
p1 = shot f0-54 (`g2a`, atlas `p1/atlas.png`), p2 = shot f54-108 (`g2b`, `p2/src.png`). One beat = 9 frames.
Coordinates are reference pixels of each part's panel, y down.

## p1: the open hand, the snowflake, two hands that take the wrist

Atlas: three 1920x1080 panels stacked (y offset 0 / 1080 / 2160): 0 = empty snow field (bg), 1 = the original
picture (left hand, right hand and flake are traced from it), 2 = the open hand and forearm with the helping hands
painted out (so the wrist is whole before they arrive). Built by `p1/prep.py`.

### Skeleton (panel 2: the open hand, palm up, seen from above, fingers away from the lens)
- Wrist bend: (905, 625), bend toward the fingers (0.08, -1), soft 150. The forearm leaves the bottom of frame.
- Thumb knuckle (790, 380) -> tip (712, 140), half widths 240 / 66.
- Index (912, 262) -> (990, 22); middle (1032, 275) -> (1150, 22); ring (1125, 312) -> (1237, 98);
  little (1198, 378) -> (1292, 192). Each finger is a `finger()` warp: curl shortens it toward its knuckle (tip comes
  at the lens), splay turns it about the knuckle; the warp is limited to 1.16-1.36 x the finger length so it never
  reaches the next finger's tip.
- Torn sleeve: (520..815, 735..1100), swayed from (805, 850).
- Flake rests at (995, 395) on the palm.

### Left hand (panel 1, enters from the left): wrist (430, 790); thumb turns about (640, 700).
The four fingers the drawing hides behind the wrist are DRAWN (`fingersL`): a palm pad from (712, 772) to
(600, 985) and four two-segment fingers in the art's skin and shadow tone with a thin ink line and a lit upper edge,
painted UNDER the open arm so they close round the back of the wrist.

### Right hand (panel 1, enters from the right): wrist (1410, 925); index (1240, 850) -> (958, 872), middle+ring
(1235, 960) -> (932, 975). The patch of navy sleeve drawn between its fingers is removed (belongs to the arm).

### Acting (p1 frames)
- f0-9: a flake see-saws down (tumbles, turns), the fingers open and splay to catch it, thumb opens (anticipation);
  f9 it lands: fingers flinch (curl bump), a glint, the flake's shadow tightens on the palm as it comes down.
- f12-30: the flake melts: wet patch spreads, pulls into one drop (drawn water drop with highlights). The tired arm
  sags 14 px, the wrist droops, fingers slowly cup, the thumb folds in; hand-held tremor on two noise clocks.
- f24-36: the left hand arcs in from the lower left (anticipation lift on an arc, wrist cocked back -0.30, thumb
  open -0.52, sleeve trailing late), thumb closes 32.5-36.5, drawn fingers wrap the back of the wrist; grip on f36:
  the open hand is shoved and lifted, then flops (spring/jiggle), fingers twitch, the drop wobbles, the sleeve shakes,
  the camera feels the contact.
- f33-45: the right hand comes down from the upper right, heel first; its index lifted and spread, then laid down
  (44-48), middle+ring laid first (42-46); lands on f45: second smaller jolt through the open hand.
- f45-54: three hands hold; the open hand's fingers relax and curl around (38-53), the drop creeps down the palm
  crease, both helping hands breathe on their own slow clocks (periods 24 and 30 frames), warmth rises.
- World: snow field grass tufts lean in the wind (4 tufts, own clocks), spindrift runs over the ground, falling snow
  in three depths, each hand casts a shadow on the snow that closes in as it comes down. Camera: leans in on the palm
  0-26, opens out 23-43 to take in the hands, hand-held drift throughout.
- Arrivals: each helping hand swings in on an arc, turned 0.24 rad at the start (squared ease) so the wrist leads
  and the hand rotates into place; the right hand's index is lifted/spread (curl -0.16, splay 0.20) and middle+ring
  (-0.15 / -0.10) until they lay down 42-48. Motion smear is short (0.14 frame) so the shapes stay readable.
- The drawn left fingers close one after another (index first, 0.9 frame apart, 31.6-37.3).
- The squeeze (`squeeze()`, peak f46, then a held 35%): the left thumb presses (+0.06 rad), the bandage dents under
  it (`stretch` at (760, 705)), the drawn fingers tighten, the right hand's wrist and fingers press; the open hand
  answers: its fingers twitch (47) and then close slowly (48.5-54, `fCurl`).
- Camera: frames 0-26 lean from c (985, 410) vh 730 to (990, 462) vh 610, so the torn sleeve's edge is in frame from
  frame 0; it then opens to (960, 540) vh 1062. The hand-held drift starts at zero and eases in (no frame-0 jump).
- The flake's shadow is small and shows only in the last frames of its fall (no soft blot on the palm).
- The open hand's outer 2 px of traced outline are trimmed so the ink line reads thinner and more even.

## p2: the three faces at sunrise (`g2b`, layers bg, halo, yuji, megumi, nobara, faces)

Low angle, all three frontal/3-4, cropped at the chest. Layers: yuji (with under-paint below megumi and nobara),
megumi, nobara (all `dist`), faces = a fine-traced face layer over all three.

### Skeletons
- Megumi (left, 3/4 to his left): shoulder root (300, 1380); neck/head pivot (350, 655); hair crown (375, 450),
  sway root (345, 310); face centre (385, 470); eyes (305, 392) r(46,11) and (478, 426) r(44,11); mouth (380, 549).
- Yuji (centre, frontal, head tipped back): chest root (985, 1400); neck (985, 700); hair centre (965, 440);
  face (965, 455); brows (855, 325), (1050, 335); eyes shut in the laugh; jaw/mouth (980, 497) r(112, 36), tilted
  0.146 rad; scarf (690..1290, 650..960); tears from (846, 400) and (1074, 380).
- Nobara (right, 3/4): body root (1640, 2400); neck (1640, 780); bob crown (1590, 250), locks to y 800; face
  (1585, 500); visible eye (1612, 437) r(50,15) (the other is under the bandage); mouth (1585, 576).

### Look (p2)
- Trace: yuji / megumi / nobara at merge 8, min_area 2.5 (fewer facets); faces layer unchanged. The faces layer is
  clipped to its owner's silhouette (no stray hatching outside a head).
- Mountains are drawn in the shader (`mountains()`), not taken from the inpainted plate: a ridge of soft peaks
  (`mtnBase`) with small crags, a lit face toward the sun and a shade face split on a diagonal line off each peak,
  snow gullies along the slope, haze toward the bottom. The sun disc is clipped by the same ridge.
- The plate is mirrored about y = 16 above its top rows (the old clamp drew a white streak above Yuji).
- Camera: one tilt (c.y 712 -> 454 over 0-19) at fixed vh 880, then eases back to vh 1010; no zoom during the tilt.
- Sun light: `sunL` climbs from the horizon up (starts at f17 on the ridge, 9 frames later at the top, each over
  14 frames). The grade warms the highlights only and keeps the shadows cool (navy hair stays navy); there is no
  global add. The rim is gold only on edges that face the sun (layer distance sampled 9 px toward the sun); snow
  sparkle grows with the light; the burst eases in over 17-21 and stays round the sun.

### Acting (p2 frames; shot frame = 54 + f)
- Yuji's face acts on top of the plan below: jaw 0.84-1.5 with a fast tremble at the crest, closes on the sniff;
  cheeks ride up and squeeze the shut eyes with each "ha"; the grin widens at the crest; the sniff (22-28) draws the
  shoulders up 9 px, they drop late.
- Megumi: lids lower 30% at 31-38 (reaction to Yuji's laugh) and again 44-50; the far corner of his mouth lifts
  4.5 px at 31.5-35 (a few frames after Yuji throws his head back), eases, rises again after the bump.
- f0-18: camera tilts up from the coats to the faces (beat 72 = f18 lands on the faces), cool light.
  Yuji laugh-cries: chest heaves on an irregular "ha" rhythm (yShake), head nods a beat later, jaw opens with every
  ha, brows lift, hair shivers 3.5 frames late, tears run down both cheeks (drawn drops with trails, 2 + 2 over the
  shot), breath puffs. Megumi's eyes go to Yuji at f6.5-9, then his head turns to him (9-15), face slides across
  the skull, a small smile widens. Nobara watches, eyes on Yuji at f20.5, blinks at 6.5.
- f18: the sun breaks over the ridge: disc rises behind the mountains, burst, warm glow, rim light grows on all
  three (strongest toward the sun), snow on hair sparkles. A gust reaches Megumi's spikes, then Yuji's, then Nobara's
  bob, each late and with its own stiffness.
- f23-31: Yuji sniffs (head drops, brows down, jaw closes) then throws his head back laughing (27.5-30.5); snow
  clumps shake off his hair (29, 30.5). Megumi glances away (23.5-26), turns back partly (25-30).
- f29.5-36: Nobara anticipates (leans away 6 px), winds up, shoulders Yuji on f36 (body turn about her root, head
  turns in, her mouth widens into a grin, eye squints, laughing chest bounce 36.5-48).
- f36-39: Yuji is knocked toward Megumi (push spring), his head lags 2.5 frames, face left behind, snow falls from
  his hair, collar and Nobara's crown; on f39 he bumps Megumi, who rocks, lifts, blinks (40) and huffs a laugh
  (chuckle bounce, puff of breath at 41).
- f43-54: they settle against each other: Yuji's head comes down from the laugh, Megumi looks back at him (44-46)
  and turns his head (45-51), smile softens, eyes half-close; Nobara looks away (47-49) and blinks; a second smaller
  gust at 41. Camera eases back to hold all three with the sunrise; hand-held drift, a jolt on the shove.
- World: clouds drift, mountains parallax against the tilt, snow in three depths pushed by the wind and lit warm
  after the sun, breath puffs per person on their own rhythms (Megumi 3, 41; Yuji 7 and a laugh burst 29-38;
  Nobara 11, 37.5, 43).
