# Rings and oaths · 2026-12-13

The Rings lane started clean at `6e6949e8` on `gods-rings`. Eight Abominations now share one dealer. Two Patrons and a third god can Manifest together. Each answers Surge and replaces only its own weapon. Carrion Feast is parked pending review because it appears in neither list. Wrath records and announces each Patron that turns. The bosses, sleeping Perks, Trophies of Wrath, renouncing, Bone Wyrm, Pale Rider and new emblems belong to later lanes.

Seed 43, Town, first minute, isolated Godot 4.6.3 Endless probes with `--bot --quick-hands --spared --nest=wide_hand:2,grasp:2`. The probe advances the next hand and the bot chooses through the picker. These are accelerated observations. Logs live under `builds/test-runs/<run>/endless/godot.log`. Each probe exited 0.

| Setup and run | What happened |
|---|---|
| Empty build, 35 s · `20261213-142312-30376-48f18517` · 24.42 s | Needle Teeth swore to the Black Mother at 4.3 s. She manifested at 9.9 s. Plague-bearers swore to the Great Bubo at 15.5 s. Royal Guard and Sewer Brutes were Temptations at 16.6 and 17.7 s. Confluent Pox led to the Great Bubo at 21 s. Both reached stage one with 72 and 39 kills respectively. Two Giants, no Wrath. |
| `--build=rat_king --rats=340,600 --limit=35` · `20261213-142354-28144-90aaf2f8` · 43.25 s | At 344 followers no Giants fed before Sewer Brutes at 2.1 s. One Giant by 3.2 s. Knotted Tails swore to the Rat King at 8.8 s. Three Giants knotted at 13.2 s on taking the legendary. Mass grew from 286 to 818. |
| Living Tide and Drowned God granted, `--build=rat_king --rats=230 --limit=50` · `20261213-143236-12976-7a29ad3b` · 17.23 s | At 234 followers mass stayed zero until The Giants' Table at 14.3 s. One Giant had mass 60 by 15.4 s. The Rat King joined both Patrons at 16.6 s as a Temptation. Both Patrons ended in Wrath. |

The final repeat (`20261213-144718-30860-f39c5362`, exit 0 in 37.80 s) reproduced the oaths, Temptations and arrivals. The Black Mother reached stage one with 51 kills while the Great Bubo had 31 at stage zero. The quick suite passed 138 checks, Endless 336, trades 14, the quest tour 41 and the First Night 61. The rendered hands and street were staged for review. The stills and full command record are in `builds/gods-rings/`.

Godot could not read the Windows root certificate store. The game checks passed with a temporary project override pointing to the installed CA bundle, removed after each job. The editor import generated the script UID and completed its scan, but the runner still flagged the certificate error (exit 1).
