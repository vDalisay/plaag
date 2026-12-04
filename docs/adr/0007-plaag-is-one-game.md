---
status: accepted
---

# Plaag is one game

ADR-0006 made Endless the game; this records that the other two are gone. Prospect and the Candle game were deleted from the code, data and checks on 2026-12-04, with everything only they used: Districts, the Scroll Map, the Upgrade Tree, Years, the Outcry and Decay, the Candle's Rounds and timer. Shared code no longer asks which mode it is in. The last version with all three games is the git tag `pre-one-game-removal`.

## Consequences

- The Run keeps only what Endless carries between runs: the wallet, the Nest's ranks, the Church's tally and the count of runs, in the same Endless save as before. Saves of the removed games are never read, and their keys in an older Endless save are ignored and dropped at the next save.
- Some code names outlive the words they came from: the town's base script and scene are still called district, the Endless run's scene and director still say round, and the town's definition is still a DistrictDef. They name parts of Endless, not the retired terms.
- The title card and results still print the date "Year of Our Lord 1347"; it is a date on the page, not the removed Year.