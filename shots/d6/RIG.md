# d6 Unlimited Void: rig and acting (72 f at 24 fps, 90 output frames; cut at f18)

Build: trace + build + render p1 and p2, delete p1/frames/0022.jpg (18 f and 54 f each round UP at 30 fps, 23 + 68 = 91;
dropping p1's last, fully white frame gives 90), then `python3 engine/join.py shots/d6 p1 p2`.

## p1 (f0-18, ref/gen/c3d.png): the hand sign

Figure: one right forearm seen from the palm side, cropped by the frame bottom. No face, no second hand.
Skeleton (reference px): elbow far below frame (arc pivot 950,1500) · cuff rim front edge 745,826 → 910,888 → 1028,908 →
1145,868 · wrist 940,862 (sides x 824 and 1030) · knuckle line of the two raised fingers through 905,425, normal
(-0.39,-0.92) · their middle joints 930,235 · back finger (index): base left 860,430, tip peeks right at 1000,90 ·
front finger (middle): knuckle 966,392, tip 950,25 · thumb: base joint 1112,618, middle joint 1122,468, tip 1120,330,
its left side hidden behind the curled fingers · ring and little finger curled into the palm (not separate).

Layers (masks/): sleeve (cuff + sleeve to the frame bottom), thumb (behind the fist, under-paint 70 under it), hand
(palm, curled fingers, back finger; under-paint under the front finger and into the cuff), fing (front finger), arm
(whole silhouette, distance field only). Drawn in code: the flat inside of the cuff behind the wrist, the wrist's
two inked sides where it leaves the cuff, and the BACK FINGER'S UPPER HALF (`backFinger`: two tapered capsules,
knuckle side 840,323 → 945,143 → tip 992,98, shadow mauve with a lit pad at the tip, ink line, cyan rim). The art
hides that half behind the front finger and showed only a sliver, so the sign read as one fat finger; the sliver and
the under-paint above the knuckle are removed and the drawn finger stands in. The front finger's upper joints wrap
0.25 rad left over it (`wrap_`), so the two tips part: front tip left, back tip right, an X. Where the front finger
lies on the back one its cyan rim becomes ink; the back tip's lit pad is cut by the front finger's cast shadow.
Clean-up: cyan outline wedges at the thumb web and beside the wrist are removed, pale specks in the cloth are
recoloured, pinholes in the cuff are backed with cloth.

Acting: a decisive, practised gesture. The forearm punches up, the hand is loose until it arrives, then locks.
| f | what |
|---|---|
| 0 | the hand is already solid: a dark backlit silhouette that gains its colour over 3 frames (no fade from white) |
| 0-5 | forearm rises 340 px (ease-out), leaning 0.13 rad right and swinging upright; stretched 15% along the travel; sleeve 0.3 f behind |
| 0-6 | wrist lags the forearm (hand tips back up to 0.2 rad), raised fingers bent 0.3 rad at the knuckles, middle joints 0.9 f later |
| 3-7 | front finger sweeps across the back finger (0.24 rad → 0), its tip trailing; presses 0.045 past |
| 6-10 | after the back finger has arrived (f6) the front finger's upper joints wrap over it (0.25 rad, 6% overshoot, settle), then press 0.035 tighter through the hold |
| 3-8 | arrival: 5% overshoot of the rise, squash, wrist rings (2.6 Hz), fingers whip 0.07 past straight, cuff flares and rings, folds shiver, camera bumped |
| 3.5-9 | thumb (open 0.26 rad, tip joint too) accelerates shut and lands ON the beat f9, small rebound |
| 9 | beat: grip tightens (2.8% squeeze), rim light on the arm, shock ring, rays kick, camera punches in |
| 9-11 | landing: the hand drops 7 px as the sign locks, wrist and knuckles ring, the cuff answers a frame late (jiggle + flare from f10) |
| 9.8-17 | effort: hand strains 16 px up out of the cuff (cuff follows at 45%, 1.2 f late); wrist, knuckles, front finger and thumb each shake on their own frequency, growing with the light |
| 9.6-16 | the light EATS the arm: a hard-edged front works inward from the silhouette (62 px deep by f15.8), its edge redrawn every 1.6 f, a thin cyan line on the front; the palm's core is closed by a shrinking ellipse f13.2-15.9; what is left darkens against the glare; full white from f16.7 |
Rays: every ray edge breathes on its own (three angular waves), the burst spins up on arrival and on the beat, shards
of light fly outward along lanes. Camera rides up with the punch, pans with the lean, pushes 960 → 840, shakes with the swell.

## p2 (f18-72, ref/gen/d6.png): the void

Elements: the black sun (centre 955,511, r 209), its corona, the swirl bands and white/cyan ribbons, the stars, light
falling in, and the tiny man (silhouette, side view, 160 px wide, flat black).
Man's skeleton: head 294,920 r 13 (hair to r 19) · neck 304,932 · shoulder 319,929 · far elbow 338,912, far hand 361,886 ·
near hand 329,910 · hip 326,963 · knee 352,944 · ankle 390,943, shoe toe 401,930 · coat root 298,950, tails to 244,972
and 261,986. One leg is drawn (the other is hidden behind it).
One layer (fig); parts are taken from it by region weights that sum to 1 (arms, leg, coat, head, torso), each sampled
through its own pose; joints are filled with drawn discs / capsules.

Acting (p2 frames; the clock of everything stops at 36):
| f | what |
|---|---|
| 0-2 | world inverted; on f0 it is hit (11% scale pop, 16 px shake dying in a frame), then a flash |
| 2-36 | camera falls toward the sun (1010 → 600) on a cubic ease: slow start, fastest at the stop; roll grows with it; jolted on f9, 18, 27 |
| 2-36 | swirl winds inward, its clock accelerating (3x faster at the stop than at the start); winding and inflow are stronger near the sun, so bands shear thin as they close in; ribbons ripple |
| 2-36 | flame teeth of the inner bands (out to 260 px from the rim) are redrawn: each tooth's length is scaled 0.45-1.6 by four standing waves (periods 2.6-4.2 f) fixed to the paint, so teeth grow out and are sucked back in place; tips lick sideways; white tongues on the rim pulse on their own |
| 2-36 | stars (bright specks with dark either side) twinkle hard on separate phases; thin streaks and wider white/cyan tatters fall along the spiral faster than the paint (`fallers`) |
| 9, 18, 27 | the pull heaves: winding jumps ahead, corona flares, sun rim swells, the man is yanked inward |
| 2-36 | the man is carried clockwise round and in on a tightening spiral (r 769 → 295, 1.35 rad, accelerating), shrinking to 0.33 (about half on screen). Tumble is uneven (`spinAt`: fast over the top, slow as he hangs, 5.2 rad + 0.5 per heave). Limbs are thrown late by the tumble rate of 1-2.5 f earlier (`whip`) on top of a flail: arms 6.6 f cycle + faster second wave, forearm later; leg 7.8 f cycle, knee folds one way, foot last; coat tails point away from his travel, so they swing through and snap over as he flips; head rolls |
| 36 | everything stops dead, mid-flail, at full colour and top speed |
| 36.4-37.2 | one output frame of hard black/white contrast |
| 37.2-46 | colour drains to pale grey-blue; f46-54 hold (no motion at all) |
