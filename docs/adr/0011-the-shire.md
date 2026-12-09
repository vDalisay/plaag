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

## Considered options

- Separate, finite levels like Thronefall's were rejected: Endless is one long road (docs/adr/0006).
- Keeping the Town as the only start with the Shire as a hub was rejected, because it changes nothing about replaying the early road.
- Catch-up Perk hands or a Bones multiplier for a later start were rejected by the user: the Nest is the carry between runs.
- One winding road of Areas in order was rejected for open land with the Areas set about it.
- A flat printed map was rejected for a small real 3D field under the same page pass, so the Lead Rat, the Colony and Surge are the real ones.

## Consequences

The road's order still decides difficulty and what Walk on leads to, and the Areas table (`scripts/modes/endless/areas.gd`) stays the one source of truth. A run started in the Harbour never visits the Town. Bests stay global, and a per-Area best is added for the threshold's plate. Debug flags that start a run directly (`--area=`, the probes) keep skipping both the title and the Shire.
