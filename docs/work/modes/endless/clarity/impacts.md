# Enemy impacts, 13 December 2026

The shared blow now kicks the camera hardest beside the Lead Rat, easing to zero at 18 m. Camera settings still scale that kick and reduced motion disables it. The Executioner, Journeymen using the same swings, timed volleys, Ward attacks and elite casts use their contact positions. Repeated hazard damage does not repeat the camera kick. The Church's existing distance-scaled shake and its light remain separate.

The Executioner and Butcher carry a tapered enemy-ink stroke while moving. The ground behind them splits for 1.45 seconds. Each charge makes at most fourteen prints, with wider spacing at reduced effects. The already printed lane sits above the stroke. Attack times, warnings, target tests, damage, and the Butcher's initial four-circle hit stay as before.

## What ran

The isolated Godot 4.6.3 quick check passed in 1.45 s. In the actual Town, seed 17 with 100 starting rats, the Executioner swung at age 4.4 s and began a volley at 6.0 s. The [warning](impacts/warning.jpg) preceded the [charge](impacts/charge.jpg) and gave way to a [clear street](impacts/after.jpg). The run used `--endless-probe --god --seed=17 --boss=executioner --boss-watch=15 --boss-every=0.25 --boss-rats=100 --limit=11`, rendered at 1920 × 1080 with fixed FPS. Run `d59d27c4` passed in 26.21 s. An earlier capture exposed the stroke being hidden with the underlying DangerZone, so the stroke now lives on the visible effects layer and retires with the zone.

The same route with `--reduce-motion --effects=reduced` passed in 25.64 s (`1fbe6c3a`). The [reduced trail](impacts/reduced.jpg) has fewer prints. This shot precedes the final depth adjustment to keep the stroke visible over the hunter. Stills cannot establish how the kick feels.

Headless `--street-study=elites` on seed 43 (`47fd8069`) exercised warnings and casts for all eight wearers and their Trophy pickups. Its final four scheduled spawn checks failed because they exercised the old clock while Vigilance was active. The revised check (`40ff72a1`) passed with a warning and cast from all eight wearers and zero study errors. These checks do not establish spawn pacing or individual visual acceptance for every boss.
