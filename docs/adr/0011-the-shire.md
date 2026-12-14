---
status: accepted
---

# The Shire: a run starts in any Area already reached, chosen by walking

Every run started in the Town and walked the whole road of Areas, so reaching the Countryside again meant replaying the Town, the Harbour and the Plague Pits first. On 2026-12-09 the user asked for an overworld in the manner of Thronefall: zoomed out on a field, the Lead Rat walking with a swarm and choosing where to play. It was settled in a grilling session and named the **Shire**.

## The decision

- Play on the title opens the Shire. The title keeps Play, Settings and Quit. The Nest and the Starstone move onto the Shire as places, and the title's The Nest and The Starstone entries go.
- A run can start in any Area a run has reached before (`Run.furthest_area` and every Area before it on the road), at that Area's difficulty step. It walks on from there as usual.
- A later start brings nothing but the Nest's lasting boosts. It is a fresh Colony, like a Town start, against harder townsfolk.
- Choosing is done with the Colony's own verb: hold Surge on a threshold and the rats gnaw it through in about 1.5 s. The Nest's burrow and the Starstone are bitten the same way.
- The land of an Area not yet reached is hidden under black page. The first time the Shire is shown after a run reached a new Area, the black page is cut away from it once.
- The very first Play still shows the Telling and then a Town run. The Shire is reached from the next Play on. After a run the player lands on the Shire in front of the threshold they left from.

## The look: a printed scroll (the user's decision, 2026-12-09)

After seeing the first build the user asked for the Shire to look like a map: "some sort of scroll map but then in our style", with map parts popping up a plate when the rat comes near, as in Thronefall. Their reference is `docs/reference/woodcut/shire_scroll_map_by_the_user.png`.

- The Shire is one flat printed scroll laid on the ground: cold pale paper (about 224, 239, 251), rolled at both ends, torn black along its top and foot.
- Each Area is a small black woodcut vignette of its buildings standing on the paper (the Town a walled city with its gate and spire, the Harbour a quay with a warehouse and a moored boat, the Plague Pits a church with our red cross and its graves, the Countryside a farmstead with a bare tree). The Nest is a burrow in a bank, and the Starstone is a red stone in a ring of black stones. White roads edged in black join them, with one teal river, its bridges, pine woods, ploughland and mountains between.
- The behaviour stays the same: the real Lead Rat and Colony walk the scroll, a plate rises near a landmark, Surge gnaws its door through, ink covers an unreached Area until its reveal, and after a run the rat lands back at the last landmark. The camera is close and pans over a scroll larger than the screen.

## After a death (second beta, 2026-12-13)

Until the second beta Continue on the results went straight to the Shire, and nothing offered to go again. The user settled the way after a death in a grilling session (docs/work/gods/feedback_beta2.md, row D2).

- The death page leads to the results: time, Death Toll, Colony at its height, Bones, and what slew the Lead Rat. Their first button is Go to the Nest, with Try again beside it.
- The Nest spends Bones as before. Its way out is Try again, with the Area named, beside The Shire.
- Try again starts a fresh Run in the Area the dead Run began in, as a start from that Area's door would: a new Colony with only the Nest's boosts. Nothing of the dead Run's street comes with it.
- Either button settles the Run once: the wallet, the Bests, the count of Runs and the seed.
- A player can die and Try again many times without seeing the Shire. A new Area reached meanwhile keeps its reveal for the next time the Shire is shown.
- Only an ordinary Run's death goes this way. The First Night keeps its own way through the Nest back to its lesson (ADR 0013), and a won Run lands on the Shire.

For an ordinary death this replaces the line above that after a run the player lands on the Shire in front of the threshold they left from.

## Considered options

- Separate, finite levels like Thronefall's were rejected: Endless is one long road (docs/adr/0006).
- Keeping the Town as the only start with the Shire as a hub was rejected, because it changes nothing about replaying the early road.
- Catch-up Perk hands or a Bones multiplier for a later start were rejected by the user: the Nest is the carry between runs.
- One winding road of Areas in order was rejected for open land with the Areas set about it.
- A small real 3D field (the Countryside's field streets with 3D thresholds) was built first and set aside: the user saw it and wanted a map. A flat printed map had been rejected for it at first; see the look below.

## Consequences

The road's order still decides difficulty and what Walk on leads to, and the Areas table (`scripts/modes/endless/areas.gd`) stays the one source of truth. A run started in the Harbour never visits the Town. Bests stay global, and a per-Area best is added for the threshold's plate. Debug flags that start a run directly (`--area=`, the probes) keep skipping both the title and the Shire.
