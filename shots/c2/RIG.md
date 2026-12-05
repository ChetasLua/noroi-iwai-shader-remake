# c2 rig: Eyes in the dark

One figure (Yuji, bust, 3/4 view looking back over his left shoulder to screen right), one hand (Mahito's, from
screen right, palm down), a wall of 44 eyes, the tunnel. 72 frames, beats every 9.

## Skeleton (reference pixels, 1920x1080, y down)

Yuji, cropped at the chest; arms and legs are out of frame.
- head centre (715,395), face radii about (215,240); hair crown root (700,330), spikes out to 330 px
- neck pivot (650,730); chin (805,695); ear (455,430)
- left eye (screen) centre (682,344) half size (66,44), pupil (711,344); far eye centre (884,384) half (37,43), pupil (889,380)
- brows about (700,270); mouth (gritted teeth) centre (772,557) half (68,20); sweat bead (592,484)
- hood rim runs (495,800) -> (730,700) -> (880,640) in FRONT of the neck; hood interior is behind it
- near shoulder off frame left; far shoulder top about (1060,770), covered by the hand in the art
- lean pivot (620,1500), far below frame

Hand: wrist (1400,800); knuckle row from (1050,650) along (0.72,0.69) for 159 px (four fingers); fingers point
(-0.6,0.8), 150-190 px long, middle joints 88 px down; thumb hidden; forearm leaves to the lower right and is drawn
fading into the dark at x 1560-1600. Touch point on the shoulder (1060,860).

## Layers

bg (eyes, tunnel, breath puff; inpainted under the rest) < body (jacket + whole hood) < head (hair, face, ear,
neck; cut from the old whole-figure mask by colour) < rim (the part of the hood in front of the neck, painted again
over the head) < hand. body continues 40 px under the head, the head 40 px under the rim.

Drawn in the shader: both pupils (the art's are painted out with the eye's own white; brown iris, ink ring, dot),
upper lids for the winces, the jacket shoulder where the hand lay, the hand's cast shadow, the dark gap between the
two rows of teeth (a lens along the art's own tooth line, as tall as the jaw is open, only over tooth colour).

## Acting

He is alone on the platform and something is behind him. Eyes lead, head follows 1-3 frames later, the chest and
shoulders react, the hood is 2.5 frames behind the jacket, hair 3-7 frames behind the head (each lock its own lag).

- 0-2.8: looking away to screen left (head tilted and features slid left, pupils far left). An eye opens behind him.
- 1.4: pupils snap right; 2.8-7.8 the head whips round to the drawn pose with overshoot, hair trails and rings.
- 9 (three eyes): gasp (chest up, jaw drops), head jerks back, pupils jump up to one eye, 12.6 down to another.
- 18 (six): sharper gasp, chin lifts, three saccades (18.4, 20.6, 22.4); shoulders have started to climb.
- 27 (all the small ones, also on the LEFT wall): pupils whip left at 27.5, head follows 28.4-32.5, body leans with it.
- 36 (the big ones): wince (lids, kept shallow so the pupils never leave the whites), biggest gasp, head whips back
  36.4 and ducks straight down (no counter-jerk or counter-lean any more: they fought the turn and popped the
  picture), shoulders jump up with overshoot, pupils shrink (never below 0.58 of drawn size) and fix on the big red eye, then flick between the big ones (40.4, 44.2, 48). Trembling grows.
- 44.5-54: the hand reaches in from the right out of the dark, wrist cocked, fingers lifted and feeling the air,
  its shadow running ahead of it on the jacket. He does not see it.
- 54: palm lands (wrist flexes past flat and back), the shoulder drops about 17 px under it within a frame and
  recovers to 6 px by 57; the hood fold gives 1.3 frames later; brows pinch up 54.4; pupils snap to the hand side
  55.0-55.8; the head jerks away from the hand at 55.4; the shoulders' flinch up comes after, at 55.6; fingers drape one
  in a quick wave (53.6, 53.95, 54.3, 54.65, bottom finger first; wider spacing tore the fingers apart), each pressing past rest. He freezes: breath held high,
  jaw clenches, pupils to pinpricks, eyes snap front, no more panting, no puff.
- 57-61: his pupils creep further down toward the hand; the head does not dare follow.
- 60: snap push-in on his eyes; shudder through head, body, hair, jaw; the bead runs. In the hold the pupils
  quiver, both lower lids twitch on their own clocks (62.6, 63.4, 66.2, 67.4, 68.4, 69.6, 70.3), the jaw trembles,
  fringe and spikes shake 2 frames behind the head. 63.5-68.5: the fingers ripple
  (lift and drop in sequence) and the grip tightens.

Mouth: the jaw opens on every exhale (with the puff) and shuts on the inhale, wider on each gasp, clenched under the
hand, trembling from 48 and hard after 60. Hair: outer spikes as before plus a shudder term; the fringe over forehead
and temple (dead before) trails the head turn by 2 frames and rings after 36.8, 55.8 and 60.
Hand: lit fingertips first, wrist last, over 47.6-53; the forearm fades to black past the wrist stitches and its
alpha is gone before the sleeve end, so no stub.

Eye wall: three depths by size (half width >100, >56, rest): nearer eyes scale and spread more as the camera
closes (and less as it pulls back), slide against camera travel, and creep 5% toward him after opening. The art's
own eye position is kept dark under them.
Eye wall acting: every eye opens on its beat with a spring overshoot, rolls on its own saccade clock, then locks onto
him (onto the hand after 52-55); lids narrow and widen on their own clocks, small ones blink; the red eye's slit
dilates when the hand lands; the toothed eye chomps (45-52, 64-70); all narrow after 54.
Tunnel: tubes flicker on the platform side, fog drifts, light from each opening rims his far edges.
Camera: pulls back as eyes open, follows his look left and back on eased ramps (no overshoot), leans to the hand, snaps in at 60; hand-held drift.

Not done: a full blink (a drawn shut lid read as goggles on these wide eyes; he only winces).
