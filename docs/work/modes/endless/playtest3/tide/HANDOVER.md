# TIDE handover

No game windows may come to the foreground: headless runs only until the user says otherwise.

## Done
- Part 2, note 11. `titan.gd`: `fells`, `break_house`, `batter`, `fell`, `drown`, `_rebuilt`, `_lie`; `fallen_house.gd`: `open_ground`, `lay`, `breach`; `house.gd`: `come_down`, `shudder`. Perk `foundations`. All felling calls go through these; the Trebuchet calls `titan.fell` once (`siege_engine.gd`). The ship keeps the fairway without the Perk (`plague_ship.gd`, `_fairway`).
- `--endless-check --foundations-check` (`check_flow.gd`, `foundations`): 9 of 9 passed headless. A battered house stops the Lead Rat; a felled one is open for him, the swarm's field, one rat and the Crowd's paths.
- Part 1. `press.gd` (The Press, The Crush), Perks `press`, `muster` (its partner), `numbers`, `shoulder`; rows `tide` to `tide:6`; plate, emblems, short lines, dev menu. `living_tide.gd` (cycle, carrying, breaking, houses), `tide_figures.gd` (drawing), `shaders/ink/ink_tide*`. Probe: `--rats=n,n` (eight seconds each, kills or adds rats to the count).
- Two visual rounds, in the sheets here. Round 3 edits are in the code and have never been drawn.

## The design
Every rat of the Colony has a place on one breaking wave and is drawn from where it really stands. The outline (`_outline`) is cut 12 times a second; rats lie in furrows (`LANE`) with bone knife strokes between (`ink_tide_body`). Gather, roll with the Crowd on its face, break, run home (`_send_home` moves the real rats there). Width `0.9 sqrt(n)`, height `0.58 n^0.335`, reach `5 + 0.46 sqrt(n)`. Surge throws it.

What round 2 showed: the scale works, the form does not yet read as a wave. It is one black mass; the lip, the great rats and the foam were as small as the common rats; bone triangles at the ends of the sheet. Round 3 answers: rim cut inside each rat's outline (`edge`), the separate rim pass removed, great rats and pale claws much larger (`_trim`), end cuts masked by `tide_env`.

## Unverified
- `ink_tide_rat.gdshader` as it is now has never been compiled (headless does not).
- Round 3's look; The Press and The Crush in motion; the plate and emblems; batter, breach and fallen plan as drawn; the Trebuchet's stones, ship, Hellmouth, Bubo, Drowned God and Landmarks without the Perk in play; a fallen house after its street is put away and rebuilt.
- 60 fps: NOT met. Round 2's whole 30/100/400/1400 run: 51.7 fps average, p95 30.8 ms, p99 51.6 ms, warm-up and filming included and other engines possibly running. No baseline was taken.
- Kills against `danse`: not compared. The numbers so far (825 kills in that run) come from `--rats` and `--hold-stage=0`, so they are no balance figure.
- `_carried` raises `position.y`; check that nobody is left in the air when the Round ends or the form is put away mid-roll (`_put_away` does not run `_settle`).
- The great wave, two and three crests (stages 2 to 5), reduced motion and reduced effects.

## Next
1. Compile the shader and look at round 3, then at least one more: make the lip and hollow read from above (`_outline`, `_trim`, `ink_tide_body`).
2. Performance with 1400 rats against `danse` in the same probe; `page.rats` uploads every frame while gathering, `_wash` carries up to 90.
3. Compare kills with `danse` without `--rats`; tune `power` in `living_tide.gd` and `press.gd`.
4. Full `--endless-check` and `run_checks` (last full endless check passed before Part 1).
5. Optional recipe row in `docs/guidance/woodcut-animation.md`.

## Hooks in other lanes' files
`street_arms.gd` (gain list, press tick, `haste`, `scale_damage`), `titan.gd` (awaken, tick), `round.gd` (`muster` in `level_up`), `abominations.gd`, `awakening.gd`, `picker_emblems.gd`, `probe.gd`, and for Part 2 `effects`, `calamities`, `great_bubo`, `hellmouth`, `sickness`, `drowned_god`, `great_limb`, `plague_ship`, `siege_engine`, `street_figures.rubble`.

## Note
The scratchpad is shared between lanes. `film.ps1` was overwritten there by the glutton lane, and one TIDE launch at 13:00 ran their version in `plaag-p3-glutton` (run `20261203-120026-2372-db3b4216`, failed, rendered). It may have copied `king_*.jpg` files into their `builds/films`. Keep scripts under the worktree's own `builds/`.