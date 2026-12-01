# Astra notes: Phase 0, round 1 (Opus review)

Plaag is a Godot 4.6.3 game at `C:\Users\Home\Documents\plaag`. Godot is at
`C:/Users/Home/Downloads/Godot_v4.6.3-stable_win64/Godot_v4.6.3-stable_win64_console.exe`.
Read first:
- `docs/work/modes/modes_plan.md` and `docs/work/modes/astra_brief_phase0.md`;
- your `docs/work/modes/phase0_report.md` and `phase0_hooks.md`;
- `GLOSSARY.md`.

Phase 0 is mostly good. Fix these two things. **Keep the generator, mode-config and hook APIs
documented in `phase0_hooks.md` stable**, because the Phase 1 jobs build on them.

## 1. Remove the 384-rat display cap (must fix)

`swarm_sim.gd` has `DISPLAY_LIMIT := 384` and "+N stacked". This applies in **every mode,
Candle included**. At 1,500 rats, Candle now draws only about a quarter of the Colony. That is
a visible gameplay and feel change, which the brief forbids. It also undercuts the whole horde
fantasy: seeing the huge Colony is the point of the game. The Candle 1,500-rat number rose from
about 152 to 217 fps, which is very likely the cap, not real sim savings.

Fix:
- **Draw every rat in every mode, up to `MAX_RATS`.** Remove the cap and the "+N stacked" HUD
  text. Alternatively, keep a safety-only cap above `MAX_RATS` that never triggers.
  - GPU time is about 1.5–2.1 ms. A MultiMesh with 3,000 instances is cheap, so rendering is not
    the bottleneck.
  - Undrawn rats are not an acceptable LOD. If needed, a far rat may update its transform at a
    lower cadence. It must still be drawn every frame at its last or extrapolated position.
- **Candle:** the sim behaviour and look must match pre-Phase 0. The spatial-bucket Bite lookup
  reuse is fine if it is behaviour-identical. The far-rat steering stagger must stay
  Endless-only, as you have it.
- **Re-benchmark with every rat drawn,** using the same method as your report (3 runs, medians,
  exclusive-fullscreen 3440 × 1440, GPU and physics ms):

  | Case | Target |
  |---|---|
  | Candle, 1 rat | — |
  | Candle, 1,500 rats | ≥ 100 fps |
  | Endless, 1,500 rats | — |
  | Endless, 3,000 rats | ≥ 60 fps |

  If a target fails, make the sim cheaper rather than hiding rats. Options:
  - more steering stagger for far rats in Endless;
  - cheaper separation, for example with fewer neighbour checks per tick;
  - moving hot loops to packed arrays.

  Report what you changed.
- Add a capture at 3,000 rats in Endless (gameplay camera, Surge held) to show the full horde,
  saved as `docs/work/modes/phase0_r1_horde.png`.

## 2. Chunks are far too sparse (must fix)

`phase0_modes.png` shows the Prospect and Endless starting areas as mostly empty parchment, with
one house, one stall and a patch of cobbles. The references are dense:
- `docs/concept/E02_market_square.webp`, `E03_churchyard.webp`, `E04_riverside_quarter.webp`
  and `E06b_street_details_topdown.webp`;
- the current Candle Market Square.

A town that never ends must look like a town: streets lined with continuous house fronts,
dressing along the frontages, and open space only where a square, churchyard or market is meant
to be.

Fix each chunk kind so that it reads as its own place at the gameplay camera.

**Every kind:**
- Its streets are lined on both sides with mostly continuous kit houses. Use the Year-appropriate
  kit variants already in use. Gaps are only for alleys, yards and the edge openings.
- The street surface follows the street (cobbles or packed earth with the ground marks), not a
  square patch.
- Dressing comes from the densify pass: barrels, crates, carts, sacks, benches, signs, laundry
  lines between houses (with the existing wind and cloth), lamp posts, and so on. Use the same
  density as the Market Square shopfronts.

**Each kind:**

| Kind | Look |
|---|---|
| alley | Narrow lane (about 3–4 m) between tight house backs and sides, with clutter, laundry overhead and puddles if available. |
| market | Stalls in rows on a cobbled open space, with the shopfront dressing from the Candle square. |
| square | Open cobbled space ringed by houses, with a centre feature such as a well, trough, cross or tree. |
| churchyard | Low walls, gravestones, a yew or tree, and a chapel edge, after E03. Use simple new kit pieces only if needed, drawn to the kit standard and audited. |
| riverside | A strip of water using the ink water shader and the `Water_` rule, a quay edge, mooring posts, nets and barrels, after E04. Houses on the land side. Water is a nav blocker unless a bridge crosses it. |
| merchant row | Larger, richer houses (the merchant District's kit) and shop signs. |
| well / chapel / granary | Landmarks: an obvious centrepiece readable at a glance (well with trough, chapel, granary barn) in a small square, plus their themed dressing. |

**Targets:**
- Measured at the gameplay camera over the 3 × 3 starting neighbourhood, the built footprint
  (houses plus large props) should cover within ±25% of the Candle Market Square's share.
  Measure and report both.
- No part of a frame should be more than about 40% bare ground, except a square, market or
  Landmark plaza.

**Keep:**
- 28 m chunks and the edge openings;
- seam traversal, with rats and townsfolk crossing seams;
- House bodies with doors and residents for Hide and Raid. Most houses in a chunk should be
  enterable, with doors on the street.
- the Scraps.

**Streaming:**
- no frame above 33 ms during the 5-minute walk;
- the build work stays staged across frames;
- the batcher is used for static kit if it is available for chunks.

## Verify

- **Candle District frames:** still pixel-identical (Y0 and Y2), checked the same way as
  before.
- **Captures:**
  - a top-down overview of one bounded Prospect Zone (3 × 3 chunks);
  - one gameplay-camera frame per chunk kind, 9 frames in a contact sheet
    `docs/work/modes/phase0_r1_chunks.png`;
  - the Prospect and Endless start frames again, `phase0_r1_modes.png`.
- **Bot and probe runs:**
  - Candle bot for 120 s;
  - Prospect bot for 120 s;
  - the Endless 5-minute walk, with frame times reported.
- **Perf table:** as in section 1.
- **Report:** append "Round 1" to `phase0_report.md` and update `phase0_hooks.md` only if
  something was added, not changed.
- Check `Get-Process Godot*` before benchmarks. Don't close processes that aren't yours; note
  any contention.
- Delete temporary files. No git commits.
