# Rats: the Colony's own rats, the Lead Rat, Blight motes and deaths

Opus art lane, branch `rats` (from `horde` at d865e79), 2026-12-05.

The user asked for one look across the Adult, the Pup and the Lead Rat. The Adult should look like the title page's rats, the Pup should be redrawn, and the Lead should look like the crowned rat in the HUD's health mark. Deaths should be obvious, with no body left. Kills drop Blight that the rats pick up. The behaviour, the counts and the Blight's value and timing are unchanged. Only the drawing and its animation changed.

## What changed

**Adult and Pup** (`scripts/modes/endless/colony_cut.gd`, `shaders/ink/colony_cut*`)
- Both are cut on the spine of the title page's rats and the great rats (`rat_meshes.gd` Spine).
- Hide:
  - The hide is shaped joint by joint: a full loin, a narrow waist and a pointed snout.
  - Twelve raked bone gouges are cut in families along the back and flanks. They taper and come in uneven lengths.
  - Ten tufts of fur.
- Head:
  - Ears are ragged and unrimmed, with a bone crescent and a slit, so the hollow never reads as an eye.
  - Eyes are red gems.
- Legs and tail:
  - The legs are thin and tucked in, with three toes.
  - The tail is thin and has seven joints.
- The Pup is the Adult's young:
  - About 0.6 of the Adult's length and rounder in the girth.
  - A short snout, ears 1.6 times as big and eyes 1.5 times as big.
  - Three gouges and a short, thick tail.
- Eleven drawings:
  - stand
  - trot ×4 (halfway from stand to the run)
  - gallop ×4
  - meal ×2
- Each drawing is baked into one pose texture per kind. The mesh is indexed, with one column per unique vertex.
- The shader steps at 12 drawings a second. It picks the drawing from the sim's stride (`COLOR.a`), with a phase for each rat.
- The shader also keeps two things from the old VAT shader (`swarm_rat_vat`): rats climb the body field, and Reduced motion keeps a thrown rat on the ground.
- A fresh hit turns the cuts red.
- The bone rim (0.045 m, never under 1.4 px) goes round the hide and legs only, with the pixel floor right for the orthographic camera. Ears, cuts, eyes and tail have no rim.
- No green enemy outline.
- `scripts/game/colony.gd` gained `_swarm_looks()` and `_lay_bodies()`.
  - Endless overrides `_swarm_looks()` with the cut look.
  - Headless keeps the old GLB + VAT, since nothing is drawn there.

**Lead Rat** (`rat_meshes.gd` with `lead: true` in `lead_figure.gd`'s coat)
- Body:
  - Black, with long gouges in place of the nick rows.
  - One jagged ruff of nine uneven spikes behind the head.
  - Fewer tufts.
- Head:
  - The snout is 1.38 times as long.
  - The eye is an almond with a bone ring and a red iris.
  - The ears lie back.
  - The buck teeth are longer.
- When it bites, the jaw drops in a V with a red floor and red gums, as the HUD mark does.
- The snap drawing holds the jaw slightly open.
- The rim is 0.055 m (was 0.035).
- The crown is untouched.

**Blight motes** (`blight_motes.gd`, `scripts/modes/endless/cut_marks.gd`, `shaders/ink/cut_mark*`)
- Each mote is a ring gnawed off the meter's tail, tipped over:
  - The raw face is up and red, with a bone light.
  - Black teeth of torn skin bite into the red.
  - The side of the ring shows, with the meter's two bone nicks across it.
- The motes are red first, so a mote is never taken for a rat. Black and red, with a bone rim.
- Drawings:
  - lying
  - rocked, used for a twitch of two drawings in every 13
  - flying, face first
- It is thrown out of the body in two stepped drawings.
- Pulled motes fly face first to the Lead Rat.
- When a Colony rat takes a mote, a flight of three drawings carries it to the nearest rat's mouth (`query_crowd().nearest`). This is drawing only: the Blight is still counted on touch, as before.
- Drawing:
  - One MultiMesh holds 150 motes and 32 flights.
  - Each instance's colour says which drawing to show (red) and how far it is lifted (alpha).
  - Drawn sizes are 0.34, 0.44 and 0.56.
- The old puff mesh and `vfx_solid` are no longer used here.

**Deaths** (`rat_burst.gd`, `cut_marks.gd`)
- Five drawings, 0.42 s:
  1. A black blot of six round-headed tongues with bays between, one tongue long. It is struck at 1.15 times size, with a red heart.
  2. The blot tears into eight splinters of three sizes, with bone end-grain on the larger ones. A torn red core, two red teardrops and a tooth.
  3. The splinters fly further and fewer are left.
  4. Fewer again.
  5. Three specks and the tooth landing last.
- Nothing is left lying.
- There are two cuts of the burst, at random angles. The Lead's burst is the same at 2.2 times size.
- Each burst is one instance (the old burst used four).
- The cap stays at 40 live bursts, recycling the oldest. `burst()` and `total_bursts` are unchanged.

**Film** (`scripts/modes/endless/rats_film.gd`, `--rats-film`, hooked in `probe.gd`)
- It films the Colony small and large, Pup beside Adult, the Lead close up and in a crowd, motes lying, taken and pulled, and bursts one at a time and by the dozen.
- It checks:
  - motes dropped
  - colony took
  - lead took
  - blow hit
  - bursts at least one for every death
  - no body nodes
- `--rats-look=colony|lead|motes|burst` makes quick looks.

**Guidance:** three rows were added to the recipes table in `docs/guidance/woodcut-animation.md`.

## Frame cost (1920x1080, hidden desktop)

The run: `--endless-probe --god --seed=43 --perf-adults=1000 --uncapped --profile-from=8 --limit=40`, with about 1020 followers. Each side was run twice.

| | fps | frame p50 ms | frame p95 ms | render CPU p95 ms | GPU p95 ms |
|---|---|---|---|---|---|
| before | 318.3 / 311.0 | 2.55 / 2.66 | 5.37 / 5.48 | 1.30 / 1.40 | 1.70 / 1.74 |
| after | 327.5 / 344.7 | 2.52 / 2.39 | 5.11 / 4.96 | 1.27 / 1.14 | 1.78 / 1.77 |

- Overall frame time is no worse; it is a little better.
- GPU p95 is about 0.05 ms higher: the cut rat has more vertices than the GLB, and the rim pass draws it again.
- Motes and bursts only cost anything while they are alive. A burst is one instance of about 3,600 vertices per cut.

## Films (`films/`)

`before_*` were taken with the old art, and `after_*` from the same film with the new art, at 1920x1080 and 3440x1440 (`*_sheet.jpg` is the contact sheet).

`after_1080_look_*` are close looks taken while cutting:
- Motes at 4 m and 13 m.
- The burst's strike and tear at 6 m.
- A mass death's strike at 13 m.
- Pups among Adults at 4 m.

`after_1080_blight_film_colony_pickup.jpg` and `after_1080_rat_burst_film_mid_burst.jpg` come from the older `--blight-film` and `--rat-burst-film`, which still pass.

The most telling:
- `after_1080_look_pups_adults_4m.jpg`: Adults, Pups and the Lead at 4 m (compare `before_1080_close_gathered.jpg`).
- `after_1080_lead_bite_gape.jpg`: the Lead's V jaw, red floor, eye ring and ruff (compare `before_1080_lead_bite_gape.jpg`).
- `after_1080_motes_on_swarm_13.jpg`: motes in a swarm of 400 at 13 m (compare `before_1080_motes_on_swarm_13.jpg`).
- `after_1080_look_burst_strike_6m.jpg` then `after_1080_look_burst_torn_6m.jpg`: one death, drawings 1 and 2.
- `after_1080_look_burst_many_strike_13m.jpg`: 36 deaths at once.

## Checks

- `--rats-film`:
  - 1080: ok. Motes dropped 9, colony took 11, lead took 3, blow hit 99, bursts 101 for 99 dead, no bodies.
  - 3440: ok. Blow hit 90, bursts 92 for 90 dead.
- `--blight-film`: ok. The colony took 3, the Lead 5.
- `--rat-burst-film`: ok. 21 killed, 21 bursts, no fallen node.
- `--endless-check`: 45 checks, 0 failed on seed 43; 45 checks, 0 failed on seed 57.
- Quick suite: 18 checks, 0 failures.

## Weak spots

- **Adult at 4-6 m:** it reads as a black body raked with bone. The head is small, and the ears only read close.
- **Pups at 23 m and wider:** Pups and Adults merge there.
- **The Lead's two eyes from above:** with their bone rings they look a little like a mask at 4 m, the price of the HUD's eye ring. In a crowd the Lead is still found by its red line and crown (the game's), not by its own cut.
- **Mote rim:** the bone rim is a fixed width in metres, so it is an even outline at close views (about 2 px at 13 m).
- **Mote bone light:** it turns with each mote's angle, so it is not always upper left.
- **Bursts over the black crowd:** they read mostly by their red. The splinters' thin bone rim is close to the pixel floor at 13 m.
- **The blot's bone cut** hardly shows.
- **The tooth** is only readable at 6 m and closer.
- **Burst cap:** at 40 live bursts, only the latest 40 of a mass death of 90 show.
- **Burst cuts:** with only two, repeats can be faintly seen in a mass death.
- **Older little rats:** `Rats.little()` (tide figures, the press, street figures) still uses the old lighter cut, so those rats do not yet match the new Adult. Redrawing it is the next piece of art for consistency. It needs the same stand and gallop poses, at the Adult's 0.92 size.
- **Headless runs** use the old GLB, so headless checks do not exercise the cut look.
- **`.uid` files:** none were generated for the new scripts and shaders; Godot makes them on the next editor import.

## Re-running

```
pwsh -NoProfile -Command "& ./tests/run_tests.ps1 -Check endless -Rendered -Resolution 1920x1080 -TimeoutSeconds 400 -LockWaitSeconds 600 -Arguments @('--endless-probe','--seed=43','--rats-film')"
```

Add `'--rats-look=motes'` (or `colony`, `lead`, `burst`, `marks`) for a quick look.

## Rats 2

Opus art lane, branch `rats2` (from `horde` at 3b744b5), 2026-12-05.

The user saw the new rats in the game and asked for two things. First, the Lead Rat's eyes and fangs looked goofy and should look mean and cool. Second, the swarm rats' markings should vary more. Behaviour, counts and poses are unchanged.

### What changed

**Lead Rat** (`rat_meshes.gd`, only where `lead` is set; the great rats and the little rats are untouched)
- **Eyes:** the round bone ring and red iris are gone. Each eye is now a narrow bone slit slanting down toward the snout, with a small red glint in its front corner (`_glare`, `_lens`).
- **Brows:** a heavy black brow stands off the skull over each eye (`BROW`). A bone cut of light runs along its top and dies out over the temple. From above, the two brows make a V down the snout, and the eyes look out from the dark under them.
- **Fangs:** two sabre fangs replace the buck teeth (`_fangs`). They hang from each side of the snout near its tip, splay out past the jaw and hook back, and are uneven in length. From above they stand off the snout like tusks.
- **Bite:** the V gape keeps its red floor and gums. It now also has four uneven teeth up each jaw bone into the red, with the lower fang at the front (`JAW_TEETH`).
- **Smaller changes:**
  - The cut along the snout now runs back into the V of the brows, and the cut over one brow is gone.
  - Two whiskers, swept back, instead of three on each side.
  - One cut on each ear.
- **Kept:** the jagged ruff, the crown, the red line, the rim and every pose.

**Swarm variety** (`colony_cut.gd`, `shaders/ink/colony_cut.gdshaderinc`, with small changes in `colony.gd` and `fallen_rats.gd`)
- **The seed:** every rat has a seed, carried in the coat colour that the native sim already writes.
  - `ColonyCut.palette()` sets the sim's coats so that the coat's blue share is the seed. A hit's red leaves that share alone.
  - No native rebuild was needed.
- **One mesh:** every mark a rat might carry is in the one mesh.
  - Each corner is tagged with the trait that shows it (the rat has it, or the rat lacks it) and with the families that cut it.
  - A torn ear, a bitten tail and the like move corners to a second place, baked in a third row of the pose texture.
  - The vertex shader reads the seed and closes whatever a rat lacks to nothing, before any texture fetch.
  - Still one MultiMesh per kind and one draw per pass.
- **What the seed picks.** The odds are in `trait_of()`. Shares were measured over 4000 seeds across the whole swarm (`--rats-look=marks` prints them):

| | Adult | Pup | Share of the swarm |
|---|---|---|---|
| Family of gouges | 6 | 3 | F0 (the old cut) 28 %, F1-F5 about 14 % each |
| A gouge left out / cut short | 1 in 6 / 1 in 3 | cut short only | per gouge |
| Paler hide | yes | yes | 6 % |
| Bone splash (shoulders, right flank or rump) | yes | yes | 12 % |
| Scar (slash, three claws, lost eye) | yes | no | about 3.5 % each |
| Torn ear, each side | yes | no | 6 % |
| Bitten tail (two-joint stump) | yes | no | 7 % |
| Shaggy (seven more locks) / sleek (four fewer) | yes | yes | 21 % / 20 % |

- **The Adult's six families:**
  - F0: the old raked ridge, flank and haunch rows.
  - F1: an eel line down the ridge, low streaks and the scruff.
  - F2: ridge rows, a saddle off the shoulders and the scruff.
  - F3: low streaks, a fan on the rump and haunch hooks.
  - F4: flank rows and the eel.
  - F5: two great slashes, haunch hooks and the scruff.
- **The Pup's three families:** two or three gouges each, cut differently.
- **Paler hide:** the hide is cut in WOOD, the second black. Its cuts stay bone, and its legs and tail stay black, because a mid-grey tail would be a grey line. In the four-ink page it falls in the hatched seam rather than the flat fourth ink.
- **Bone splash:** a cluster of broad, toothed knife strokes side by side, never a clean blob.
- **Seeds over a rat's life:**
  - A Pup keeps its seed when it grows up.
  - The piebald coat (one rat in five, set by the sim) and the clamped red flash of a fresh hit carry no seed. Those rats wear the plain F0 cut.
- **The dead:** the dead in the street (`fallen_rats.gd`) now take palette coats, so their hurt tint still reads.
- **Mesh size:**

| | Vertices / indices now | Before |
|---|---|---|
| Adult | 700 / 1947 | 408 / 1368 |
| Pup | 508 / 1557 | 360 / 1314 |

- **Film:** `--rats-look=marks` lays out a gallery of 25 rats chosen by seed, one for each family and each trait, plus a Pup row, a plain rat and a hurt rat. It films the gallery standing, galloping and at 13 m.

### Frame cost (1920x1080, hidden desktop, about 1020 followers)

This used the same run as above. Other Godot runs shared the machine during this lane, so identical runs swung by up to 30 % in frame time. Before and after runs were therefore interleaved, and the ranges are given.

| | Runs | fps | Frame p50 ms | Frame p95 ms | Render CPU p95 ms | GPU p95 ms |
|---|---|---|---|---|---|---|
| Before | 6 | 243-307 (median 280) | 2.67-3.62 | 5.65-7.31 | 1.47-1.96 | 1.77-1.79 |
| After | 6 | 202-319 (median 272) | 2.56-4.40 | 5.50-8.16 | 1.41-2.12 | 1.94-2.00 (outliers 2.82, 3.26) |

- **CPU:** no cost that can be measured. The quietest runs were 307 fps (5.65 ms p95) before and 319 fps (5.50 ms p95) after.
- **GPU:** p95 rose by about 0.15-0.2 ms. The Adult has 1.7 times the vertices and the rim pass draws it again. Hidden vertices skip the texture fetches but are still submitted.

### Films (`films2/`)

- `before_*` were taken with the old art at 3b744b5, and `after_*` with the new art. Both come from `--rats-look=lead` and `--rats-look=colony`, at 1920x1080 and 3440x1440.
- At 3440 only the key shots were kept.
- `after_1080_marks_*` is the gallery.

The most telling:
- `after_1080_lead_gape.jpg` against `before_1080_lead_gape.jpg`: the Lead biting, close up. Slit eyes under the brows, the fangs, and teeth in the red V.
- `after_1080_lead_sitting.jpg` and `after_1080_lead_gathered.jpg`: the Lead at rest, the fangs and glare from the side.
- `after_1080_lead_crowd_13_gape.jpg` against the `before_` frame: the Lead in a crowd at 13 m. The swarm is no longer a field of identical stripes.
- `after_1080_close_gathered.jpg` against the `before_` frame: about 20 rats close up.
- `after_1080_400_13.jpg` against the `before_` frame: about 400 rats at 13 m.
- `after_1080_marks_row1_1.jpg` to `after_1080_marks_row4_1.jpg`: the gallery, row by row.
- `after_3440_lead_gape.jpg` and `after_3440_lead_crowd_13.jpg`: the same shots on the wide page.

### Checks

- `--rats-film` (`lead`, `colony`, `marks`): ok at both sizes.
- `--endless-check`, headless: 45 checks, 0 failed on seed 43; 45 checks, 0 failed on seed 57.
- Quick suite: 18 checks, 0 failures.
- `--endless-check` **rendered**, seed 43: 1 of 45 checks fails ("Results": the Lead does not die under four blows through Lard). It fails the same way at 3b744b5 with this lane's changes stashed, so the failure is older than this lane.

### Weak spots

- **Plain rats:** piebald rats (one in five) carry no seed and wear the plain F0 cut, which is why F0 is 28 % of the swarm.
- **The hit flash:** a fresh hit's colour is clamped to pure red for about 70 ms. During that time the seed is lost, so a torn ear, a bitten tail, a splash or a family pops back to the plain cut for those frames.
- **Small marks:** torn ears and bitten tails only read at 4-6 m. At 13 m the variety reads through the splashes, the paler hides and the different shapes of the families.
- **Foreshortening:** the camera's 62° pitch foreshortens marks on a rat's north flank when it faces east or west. The scars were set high on the back for this.
- **The paler hide:** close up it is a flat dusky tone. The four-ink page hatches it only once the colour drains.
- **The Lead at 13 m:** its face is small. The brows and fangs read as a darker, toothier head, but the crowd still finds it by its red line and crown.
- **GPU cost:** about 0.15-0.2 ms more at p95 for 1000 rats.
- **Headless runs** still use the old GLB, so headless checks do not exercise the cut or the seeds.
- **Films:** a townsman walks through a few gallery cells.
