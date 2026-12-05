# f5 FUGA: rig and acting (ref/1.jpg, 675 x 1200, reference pixels, y down)

One figure (Sukuna in Yuji's body), seen from below and in front as he falls head-first at the lens through fire.
3/4 view from underneath. Legs and the far shoulder are cropped by the right image edge; the near shoulder and
elbow are inside the sleeve. Nothing stands on anything: he is in free fall, so "planted" does not apply.

## Skeleton (measured on gridded zooms)
- Root / body: dark shirt + brown hood. Fall pivot LUNGE (675,240) on the image edge. Hood: root (335,170), tip (165,90..200).
  Shirt hem: lower right edge, x 450..675, y 330..390.
- Head: neck N (268,262). Hair spikes x 20..200, y 165..360, roots about (205,275). Ear (200,215).
  Eye: centre (217,277), 10 px across, 17 px along (the eye stands upright in the image, brow on its left).
  Mouth: centre (230,343). Nose tip (272,320).
- Rear hand (the draw hand, two fingers at the lips): x 200..285, y 350..432, pivot (250,362), fingertips (238,430).
- Near arm: elbow E (365,280) hidden in the sleeve, wristband y 445..500, wrist W (350,472), knuckle line y 650.
  Fingers (measured from the arm mask): near pair x 280..357 (finger A 280..319, finger B 319..357, split at x 319.5),
  tips end ragged under the flames at y 716..745; far finger C x 395..479, axis (0.30,1), tip under flame at y ~711..730.
  Thumb joint T (452,596) pointing right to (645,620).
- Fire arrow: tail (378,742) under the fingers, tip (385,1140), two wings to both image edges.
- Fire string: rear fingertips -> near hand (262,522), baked string removed (masks/string.png), redrawn in the shader.

## Layers
bg (inpainted) · string (unused) · arrow · arm (continues 44 px under the sleeve, merge 8 to cut tone banding) ·
body (merge 7) · head · hand2 · ink. Arm, body, head, hand2 share the palette "fig".
Composite: body, head, hand2, string, arm, sleeve part of body again, then the arrow's own flames again over the
fingertips (until the loose, as drawn in the art).

## Drawn in code
- Fingers are three rigid copies of the art's own fingers (A x<319.5, B 319.5..378, C x>386 below the thumb), each
  turned about its knuckle and lengthened past it (`fingerInv`), composited over the palm with the finger areas taken
  out (`fingerMask`). Splaying opens real gaps instead of tearing one warp. Flame licks traced into the arm mask
  beside the fingertips are cut off per finger.
- Fingertip caps for A, B, C: ragged ends cut on a line and closed with an inked round cap cloned from the finger
  above the cut; they ride each finger's own map. Ink split on A's inner edge.
- Wristband stripes redrawn clean (`cleanStripes`): cubic centre curves fitted to the art, paint near an edge is
  taken from inside the stripe or from the band beside it.
- Upper eyelid + lash (squint at the flood, 1-2-1 blink 28-33, narrowing 36-40, wind-up, smug 60-64).
- Knuckle whitening on the coil (light knuckle planes go flat pale).
- Fire: the art's two dark knots are recoloured deep orange (cores). Flame tongues are separate drawn shapes
  (`flameTongues`): per cell, 8-frame life on twos (born, lick, torn off, dying drop), two flat tones + hard core.
  The 57-70 climb is four stacked flat flame-silhouette layers with leaning, tearing tongues (no blur gradient).
- Fire string, pinch flame, wake ribbon, afterburn, sparks, shock ring, embers, whip speed lines.
- Light: the firelight reaches each figure colour by distance from the arrow PLUS a delay that grows as the cel tone
  darkens (`litFig`), on a hard edge, so lit planes catch first and shadow planes hold; a thin hard rim rides the
  front; no soft halo. Before the flood: ignition light on the fingertips, the fire string lights the rear hand,
  lips and cheek. (Fixed: the arrow distance field saturates at 60 and was scaled by the tiny early grow, which
  glowed the whole frame brown at 18-22.)

## Acting (frames, 24 fps numbering; beats every 9)
Who: a king enjoying himself. Unhurried, precise, then one violent release.
- 0-18 dark. Arm small and limp, fingers curled; eye follows the falling spark, blink 9-11; arm reaches from 5.
- 17.5-27 the whisper "Fu-ga" in the string light: lips round, jaw drops, shut (jaw r 34x9). Light floods 18-31.
- 19-48 the draw as a tug of war (`drawS`): four eased pulls with holds (19-23, 27-31, 36-40, 44.5-48.5). Rear hand
  travels 44 px back along the string; the arm shoves at the lens and the elbow LOCKS with a jolt at 39.5
  (`lockE`); cuff bunches toward the wrist on each pull; cheek bunches; fingers re-grip in two beats (A at 31,
  B/C at 35), squeeze on each beat; hand tremor grows with tension. Camera holds the face to 25, one tilt to the
  hand 25-50, little shake.
- 45-54 wind-up; 50.5-54 coil: fingers curl tight, knuckles whiten.
- 54 loose, on one frame: all three fingers flung open and hyper-extended (`openK`, overshoot then settle with
  tremble 4-6 frames), thumb flicked back, wrist kicks, arm thrown up and back off the arrow line in ~2 frames
  (`rec`), rear hand flicks off, head snaps back, jaw wide, body recoils (root scale/turn snap), hair locks and
  hood whip late. Arrow leaves on the same frame (flash, ring, speed lines kept).
- 56.8-58.2 whip to the wide with speed lines and a landing shake; 57-70 flame silhouettes climb; white 65-71.
Hair: three lock groups by angle about the root, each its own rhythm on twos, plus head-delay drag and late whips.
Chain: root -> elbow (f-1) -> cuff lag (f-4.5) -> wrist (f-1.2) -> hand -> fingers (A f, B f-0.7, C f-1.3 before
the loose; together on it), thumb (f-1); root -> head (f-2) -> hair (f-7 + groups); root -> hood (f-5), hem wave.

## Known faults left
- The thumb tip is cut by the art's right edge and ragged; when the hand is thrown it shows a zigzag edge.
- Fingers in the open pose are the art's own fingers lengthened, not a redrawn open hand (no palm/finger joint change).
- The face is still small and dim during the whisper; mouth shapes are jaw stretches of the drawn open mouth.
