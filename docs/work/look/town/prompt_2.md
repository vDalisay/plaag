You did the first town liveliness pass in this checkout (see `docs/work/look/town/BRIEF.md` and your `REPORT.md`; your changes are uncommitted on `horde`). Continue from them. Same rules as the brief, and don't commit.

My review of real frames I took (`docs/work/look/town/review1_prospect.png`, `review1_endless.png`, plus your `after_market.png`), seed 43, windowed:

**Prospect: a real improvement.** Keep the rutted earth lanes, the grass, the herb bed, the hens and the pig pen.

**Endless and the market: the ground reads as stains.**
- In Endless's grey palette the mud and grass patches become large, hard-edged grey blotches. They read as dirty water stains over the page, not as earth and grass. Several are bigger than a house.
- Make the ground variation smaller in scale and lower in contrast. It should be broken up by texture: tufts, stones, trodden lines. Big flat tone shapes should not carry it. It must read as ground in every palette and Decay stage, including Endless's grey.
- Check the Prospect / Endless / Candle District palettes and the Year stages.

**Market (`after_market.png`).**
- A long dark gutter line runs straight through the middle of the cobbles, across the whole street and right under the Lead Rat. It reads as a glitch or a wall. Make gutters thin, broken and at the street edge (kerbside), or drop them.
- The cobble field still ends in hard rectangles at the left in Prospect. Fray the edges.

**Still not lively enough.** This is the main ask from the user: "add more models from the medieval era to make it look and feel more alive."
- Most of each frame is still open ground, with only a few props per street.
- Roughly double the dressing density along house fronts and in yards and plot corners, in intentional clusters:
  - laundry lines strung between neighbouring houses;
  - woodpiles against walls;
  - barrels and sacks by doors;
  - a cart with goods;
  - market stalls with wares;
  - a smithy corner;
  - animals in pens and loose hens.
- Use the props you made, and add more where a theme lacks character, e.g.:
  - a plague cart with shrouded bodies and boarded doors marked with a cross;
  - a well with a bucket in squares;
  - a dovecote or beehives in gardens;
  - a gallows or pillory in the square.
- Keep:
  - the street centres open, so the Colony can move;
  - the doors reachable;
  - the NavField / blocker checks green;
  - decorative pieces non-solid;
  - the performance budget.

Verify as before: the kit audit, the nav and door checks, and the performance comparison. Retake windowed 1920x1080 frames into `docs/work/look/town/`:
- `after2_prospect.png` and `after2_endless.png`, seed 43, same command as the baseline;
- `after2_market.png` and `after2_churchyard.png`, as you made them before.

Crop and zoom them. Update `REPORT.md`. Final message: what changed in this pass, checks and results, anything still weak.
