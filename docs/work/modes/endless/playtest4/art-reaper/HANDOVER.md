# Reaper and birds: handover

Branch `playtest4-art-reaper`. Asked: "Also remodel the reaper a bit. i find it looks goofy with the eyes. Also the bird flying animation should be improved as well."

## Done

**Death.** New figure in `reaper_meshes.gd`: a deep crooked hood, a beaked rat's skull lit on one side with empty torn sockets, no red eyes, no white mouth. Long sleeves, bone hands, a torn hem and a train that trails the walk. It has 8 key drawings (about 2,490 triangles each), a swing of 15 held drawings over the same 1.25 s, a scythe of 212 triangles gripped at the old pivot, and three train strips of about 65. Scale, timings, hit sweep and dancers' rules are unchanged. The walk rocks and bobs. Standing, Death goes on reaping as before: the swing is its idle, so there is no separate idle drawing. Dancers' own eyes are now two uneven torn slits. Hood, scythe and Shroud emblems are redrawn, so the awakening picture and the picker card carry the same Death.

**Birds.** New meshes in `bird_meshes.gd`. Pigeon and crow have 10 drawings each (252 to 314 triangles), hens 354 to 367, the rooster 459 to 463. They stand with folded wings, look up, crouch and burst off the ground. The flap holds at 12 drawings a second, each bird at its own phase; the tips bend and the body rises on the downstroke. The flock peels off one side with each bird on its own arc, glides and banks, and brakes into a landing with a flare. Shadows part from the bird with height. Birds that are gone are drawn until off the page. Catching, gains and startle distances are unchanged. Crows in Endless use `street_crows.gd`; Candle's `scripts/world/crows.gd` is untouched. A landing bird now holds its height over a house instead of sinking through the roof.

**Reduced motion.** No walking rock or bob for Death, no bank or rise for the birds; the held drawings and the swing's own lean remain.

## Rounds

| Round | Found | Changed |
| --- | --- | --- |
| Offline previews | shapes and ink share | first cuts |
| r1, r1b, 1080p | strong silhouette; hands and skull thin at 34 m; pigeons muddy | heavier bones, rim 0.068, skull 12 % larger |
| r2, r2b, 1080p | Death good; pigeons read | black hood, pale shoulder, bone rump and underwing |
| r3, r3b, 3440x1440 | Death excellent at 13, 34 and 55 m; crows lost over water | paler thin key on the bones |
| r4, r4b, reduced motion | poses hold; birds sank into a roof | hold height over houses |
| r6b, r7b, 1080p, landing | flare, touch and fold read | none |

Sheets beside this file: `death-swing-13m`, `death-walk-34m`, `death-page`, `pigeons-flush-13m`, `pigeons-flush-30m`, `pigeons-land`, `hens-13m`, `crows`, `emblem`.

## Numbers

Danse build, `perf-crowd` 400, `perf-adults` 220, 1920x1080: 164 to 305 fps over 20 samples, worst 164 (asked 90). Meshes are cut on worker threads and inked one a frame.

`--endless-check` without a seed, three runs today: 36 of 38, 38 of 38, and 36 of 38. The two failures are always the drawn shaft and Hollow Fangs; the art-bosses and raids lanes record the same two on `horde` 953dde2. The last of the three is on the final code.

## Not done, and weak

- Standing pigeons at 30 m and beyond are still dark blobs where they bunch.
- Death's face cannot be read at 70 m; the silhouette and scythe carry it.
- Dancers in front bury Death's hem and most of the train.
- Crows and their shadows are nearly lost over dark water. Pigeons cast no shadow there.
- The landing films are staged, starting 3 to 5 m up, and the birds overlap in them. The final landing rule over houses has only one film, without a house under the birds.
- The four new scripts have no `.uid` files yet; the editor writes them on its next import.
- No frame rate was measured after the last small edits (a thinner key on Death, the landing rule).

## Hooks in others' files

- `probe.gd`, 4 lines: `--art-film=` for the development film `art_film.gd`.
- `round.gd`, `_gather_crows`, 4 lines: the Endless crows.
- `titan.gd`: `_draw_death()`. `street_figures.gd`: Death's cutting and inking; the old great and scythe pools are gone. `shroud_meshes.gd`: `great` removed, `_face` eyes.
- `prey.gd`: pigeon flight, hen beat, drawing. `prey_figures.gd`: bird meshes and poses.
- `picker_cuts.gd` and `docs/work/modes/endless/picker/src/things.py`: the three emblems.
