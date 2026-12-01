---
status: accepted
---

# Concept-sheet art direction: light parchment, six-colour palette, any model

On 2026-11-29 the look moved from the dark parchment of `docs/reference_style.png` (heavy
hatching, solid-black rats, red reserved for plague) to the user's concept sheets in
`docs/concept/` (F01-F06 characters, E02-E06 environments, A-series six-frame animation sheets):
light warm parchment, flat fills from six colours (cream, ink black, brick red, ochre, slate
blue, sage), a bold outer contour with thin inner lines, hatched drop shadows and drawn surface
detail (fur, shingle, thatch, wood grain). The look must come from the engine (shared materials,
textures and post-processing), so a new model only needs palette colours and a surface type to
fit in. The first deliverable is a playable slice of District 1.

## Consequences

The non-obvious parts, so nobody "fixes" them back:

- **Red no longer means plague.** Brick red is an ordinary palette colour on cloaks, awnings and
  roofs. Infection shows as dark ink blotches spreading over the person instead. The old
  "typed townsfolk never wear red" rule in the dev contracts is retired.
- **Colony rats are brown, not solid ink.** Some are piebald, as on F05. The Lead Rat is the
  "Bristle" design (F04 / A22) with a red blaze on its back.
- **The camera is orthographic at about 65 degrees.** The character sheets are drawn nearly
  straight down while the environment maps are oblique; 65 degrees keeps characters reading like
  the sheets and still shows a sliver of wall under each roof.
- **Poses step at about 12 fps** to match the six-drawing sheets. Movement across the ground
  stays smooth.
- **Decay ages the page** (browning, stains, ink bleed, fading colour) rather than dimming the
  light, which fought the bright concept.
- **District 1 keeps the Slums layout but is dressed and renamed as The Market Square.** The
  Medieval Village MegaKit is replaced by a bespoke kit modelled to E05/E06.
- **Corpses become Skeletons** lying with the tool of their trade, as on the sheets.
- **Models are made by Astra (Codex, gpt-6.2-astra) in Blender** and reviewed by Opus from
  in-game screenshots at the gameplay camera beside the matching concept crop, never from Blender
  renders alone.
- **The in-game HUD gets the parchment treatment** with a thin vine border; full-screen
  interstitials and cutscenes stay dark and simple.

## Considered options

- **Post-processing only.** Any model would work untouched, but outlines and hatching alone
  cannot draw fur strokes, shingle rows or wood grain, so the result came out flatter than the
  sheets.
- **Restyling the MegaKit.** It was fastest, but its roofs, which dominate the view at 65
  degrees, don't match E05.
- **Keeping red for plague by recolouring the concept.** It would have thrown away a third of
  the palette's warmth.
