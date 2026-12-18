# Render-thread trial, 18 December 2026: reverted

The owner asked for `rendering/driver/threads/thread_model = 2` (Godot's separate render thread) to be tried and kept only if stable. It was tried on gods at 36da7aeb, in its own worktree, and **reverted**. Nothing from the trial is in the game.

## Speed

Packed fixed laps, 1920×1080, 144 fixed fps, 2 + 2 runs. Signatures and draw counts were exact in every run.

| | thread_model 1 (3f7b1759, 3 + 3) | thread_model 2 |
|---|---|---|
| Late lap 2 p95 / p99 | 10.17 / 11.98 | 7.43 / 9.97, 8.14 / 10.46 |
| Street lap 2 p95 / p99 | 7.05 / 8.21 | 6.30 / 7.84, 5.22 / 6.22 |

That is about 25 % off late lap 2: the render thread takes the scene sync off the main thread.

## Why it was reverted

Every Endless route was run rendered (`-Rendered -Resolution 1920x1080`, hidden desktop), 17 runs with each setting. Most failures happened with both settings. Those are rendered-only check timing and two real bugs, fixed separately in `docs/work/gods/routes_handover.md`.

One error appeared only with the render thread: `Condition "p_image.is_null() || p_image->is_empty()" is true` at `texture_storage.cpp` `_texture_2d_update`. It showed up in 3 of 17 runs: the boss review and both real-time full flows.

This is a race. Godot 4.6 queues a texture's `Image` for upload by reference. The font atlas gets each new glyph written into that same image while the render thread may still be copying it. Round one warmed the in-round HUD's glyphs to get around it (`round.gd` `_add_hud`). Church pages, cards, toasts and boss intros keep adding glyphs during play, so no warm-up covers everything.

The race costs a dropped upload for one frame: a blank letter or a stale fog density. Reading an image while it is reallocated can also crash. Godot warns at startup that this mode "can lead to project crashes or instability". On the owner's rule, which was to keep it only if it is stable, it stays off.

## To try again

Try again on a later Godot. Also check any change to how TextServer uploads its atlas: it should upload a copy, or upload on the render thread. When retrying:
1. run the 17-route rendered sweep (`builds/routes/rendered_sweep.ps1 -Tree <worktree>`) with the setting on;
2. count the `_texture_2d_update` errors against the same sweep with it off;
3. play a long session on the Steam beta before keeping it.
