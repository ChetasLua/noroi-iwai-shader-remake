# g3 rig: spring hill, five sleepers in a pile, Nanami reading, one butterfly

All positions are reference pixels of `src.png` (1920x1080, y down). Time in 24 fps frames; one beat = 9.

## Layers (back to front)
bg | todo | itadori | tfist (Todo's fist on Itadori's hair) | megumi | gojo | ihand (Itadori's fist and sleeve on
Gojo's head) | nobara | nbody | nhead | butterfly. Masks come from `cut.py`: rough polygons per figure inside the old
whole-heap mask, shrunk to seeds, then a watershed finds the ink lines between figures. Lower layers continue
14-30 px under the ones that cover them.

## Skeletons
- **Todo** (3/4 front, reclining, the pillow of the pile). Head centre 835,290 (r 110x105), mouth 858,318, bun root
  748,242, chest centre 930,380, waist band 1090,470. Left arm: shoulder mound 665,320, forearm hidden
  (foreshortened), wrist 745,335, fist 745,375 lying on Itadori's hair. Right arm hangs along Megumi's back, hand
  1040,510. Legs: baggy trousers 1040-1290 x 420-700, one foot visible, ankle 1222,672, toe 1290,715. Other leg hidden.
- **Itadori** (face 3/4 toward us, on his stomach). Head centre 610,460, hair root 615,445, mouth 602,515, eyes shut
  560,492 and 640,468. Right arm: sleeve 640-800 x 507-613, wrist 660,565, fist 622,565 on Gojo's blindfold. Left
  shoulder 440,490 behind Gojo's hair. Body and legs hidden under Megumi and Todo.
- **Megumi** (3/4, on his side, head on Todo's chest). Head centre 890,465, hair root 890,455, ear 988,472, mouth
  890,518, neck 940,530, back 1000,640, knees hidden under Nobara's skirt, ankles 1135,760, both shoes 1120-1210 x
  715-840.
- **Gojo** (on his back, head toward the left, feet toward us). Head centre 560,680, blindfold 400-720 x 565-770,
  mouth 582,660, hair root 545,665 with locks reaching to 265,650. Chest 720,820. Right arm flung out: elbow 585,838,
  wrist 462,852, fist 420,855. Left arm under Nobara. Left boot: ankle 765,928, sole 770,1005. Right boot: ankle
  915,900, sole 945,985.
- **Nobara** (on her side on Gojo's chest). Head centre 790,660, mouth 752,708, hair ends 910,640 and 680,700, fist
  under her cheek 745,758, back 880,750, hip 955,850, knees about 1040,860, ankles 1100,880, shoes 1100-1180 x
  850-960, skirt hem corner 1120,832.
- **Nanami** (3/4, cross-legged, awake). Head centre 1440,410, neck 1452,500, lenses 1437,461 and 1511,445. Newspaper
  spine 1510,568 to 1500,700, his left hand 1405,648, right hand 1591,622. Front shoe ankle 1528,786, toe 1432,800.
- **Butterfly**: body 1114,148 in the art; lands at 390,515 on a lock of Gojo's hair.

## Acting (who they are right now, and what the body does)
Breath travels chest -> shoulder -> head with 1.5-3 f lags inside each figure; shared contact swell is reduced (Megumi
takes 15-55 % of Todo's rise, Nobara 55 % of Gojo's) so each sleeper reads on his own clock. Sleep events (round 3):
Itadori lip smack 10.5-17 (jaw + drawn mouth), Megumi's cheek rubs into Todo twice (6-18) and again 41-50, Gojo's
flung arm rides his chest 2.6 f late and the fist curls hard on 8, 31, 56, 66, boots roll on 36/44 (bigger waggles),
Nobara's boot toe twitches on 20.5 and 64. Everyone breathes on a different clock with a quick inhale and a slow exhale, big enough to read (round 2): Todo 52 f
(14 px chest rise, 3.5 % widen, head 5 px), Gojo 44 (11 px), Megumi 34 (shoulder 4 px + 6 % squash), Itadori 30
(6.5 px), Nobara 27 (8.5 % squash), Nanami 38 (4.5 px). Contact carries motion: Megumi's head rides Todo's chest 2 f late, Nobara rides
Gojo's chest 1.5 f late, the two fists ride what they rest on.

| frames | what happens |
|---|---|
| 0-18 | Gojo, sprawled and smug: lazy boot waggle (left 6-22, right later and smaller), fingers of the flung hand curl once (9-14). Nanami reads: head tracks a line and snaps back, taps his toe twice. Butterfly comes down from the sky. |
| 15-30 | A gust crosses left to right (Gojo's hair 15, Itadori 17, Todo's bun 18, Megumi 18, Nobara's hair and hem 19, Nanami's paper 22). Hair bends and springs back per figure; the corner of the newspaper flaps. Megumi, the light sleeper, tucks his head in (20-25) and only slowly lets go. |
| 23-34 | Todo pats Itadori in his sleep: fist lifts 23.5-25, lands 27 (beat), lifts again, lands 32, a third small one. Each landing presses Itadori's head and hair down (squash, hair springs), the arm mound gives. |
| 33-44 | Itadori nuzzles away from the pats: face turns into his sleeve, mouth mumbles, his fist drags across Gojo's blindfold; Gojo's head rocks under it. |
| 25-55 | Nanami: wrist cocks and the head glances at his right hand (25-31), thumb peels the corner (29.5-34). The hand carries the edge up (30-37.5; drawn whole on top of the leaf, turned about the wrist, with a drawn forearm: beige sleeve from behind the knee and a blue shirt cuff), the leaf rises slowly to vertical (33.5-38.5), hangs, then flops down under gravity (38.2-42) with the free edge trailing (drag), lands on 42, bounces up once (42-44) and settles by 47. The hand lets go, drops back and settles (39.5). The paper dips on 42; the left hand reaches in (38), pins (41-42.3) and re-grips (squeeze 42-46). Head tips toward the page (32-37), eyes lead and the head follows the leaf right to left 1 f late, then return (46-53); right shoulder lifts with the arm, chest turns slightly. The spread is new afterwards. |
| 41-48 | Todo's foot kicks once in a dream and settles. |
| 45-54 | Nobara curls up: small stretch out (42-45), knees draw in (45-52, overshoot, settle), skirt drags after, head burrows, mouth moves. |
| 54 | Butterfly lands (glide eased so it arrives on 54, not early). The lock under it dips 5 px with its weight and springs; Gojo's hair shivers. Itadori's nose wrinkles and near eye squeezes (55.5-61, a smaller second at 61.5). |
| 56-66 | Gojo feels it: boot twitch, fingers flex, mouth widens into a grin. Nanami notices: head turns toward the pile (57-63, glint crosses his lenses), paper sinks. |
| 59-68 | Megumi rubs his feet together. Todo lets out one long breath to the end. |

World: wind waves in the grass with the gust front, flowers nod, blossom branch bobs, clouds drift, cloud shadow
crosses, petals fall, butterfly shadow. Camera: slow push toward the pile with handheld breath, a lean-in on 54.

Drawn in the shader (not in the art): the turning leaf (the art's own right page resampled through a 3D turn
about the spine, back = the left page upside down, ink edge), the next right page (right page upside down, thumb
removed), thumbs re-keyed over the leaf, open mouths (Todo exhale snore, Itadori mumble 35/41, Megumi 49/60,
Nobara 47/53, Gojo's grin 55-72), Megumi's brow knit and Itadori's cheek scrunch (slides), outlined petals with slow
tumble, three resting petals (Itadori's cheek, lifted off by the gust at 17; Todo's shoulder lands 30; Nobara's hair
lands 47), lens glint, fist and butterfly contact shadows. Camera is now a small eased push (vh 1000->948) so the
breathing reads. Collar (round 3): a drawn jacket patch with its own outer ink contour and the head's shadow rises under Nanami's
left jaw (body space), and the neck under the chin is shadow-toned, so no grass shows between head and collar.
Gojo: a short soft chin line with shadow under the smile; the slack mouth (55-72) now opens smaller at the smile's inner
corner. Petals cast a soft offset shadow (stronger on figures), including the cheek petal on Itadori.
Butterfly: 4.4 f wingbeat (5.6 f braking), wings never below 30 % open, shaded underside when narrow, dark body and
antennae drawn unsquashed in every frame, bob per beat, stalls on 17 and 37, lands 54, wings fold
upright 52-59, one slow open-close 63-71.
