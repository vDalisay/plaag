---
type: howto
title: Steam release guidance
description: How Plaag is built for Windows and uploaded to Steam with SteamPipe, its branches and version numbers, and the steps only a person takes.
---

# Steam release guidance

Plaag is sold on Steam as App **5805230**, under the store name "Black Death: Rise of the Ratking" (store page, Steamworks settings and package alike; Steam locks the name once the store page passes review). It has one depot, **5805231** ("Black Death Content"), which holds the Windows release export; the store package is 1995736. `tools/steam/release.ps1` cuts a commit into that depot. Read the Godot tooling guidance first: the release takes both engine slots while it imports, exports and smoke-tests.

## Files

| File | What it is |
|---|---|
| `tools/steam/release.ps1` | The pipeline: setup, login, export, smoke test, SteamPipe preview or upload |
| `tools/steam/app_build_5805230.vdf` | The app build. Run by hand it previews `builds/steam/content` and uploads nothing; the script writes a filled-in copy for every run |
| `tools/steam/depot_build_5805231.vdf` | The depot mapping: the whole export into the install folder, no `.pdb` or console wrapper |
| `tools/steam/version.txt` | `MAJOR.MINOR.PATCH` of the next release |
| `export_presets.cfg` | The "Windows Desktop" preset beside the Web one |
| `tools/steam/trailer.ps1`, `trailer_score.cs`, `main_capsule.png` | Films the trailer's shots from real Endless runs and raids (`tests/run_tests.ps1 -FixedFps` with the probe's `--frames` recorder, hidden desktop) and cuts them with ffmpeg into `builds/trailer/trailer.mp4`: no words until the end card (black, then the store's main capsule fades up with "Wishlist on Steam"; replace `main_capsule.png` when the capsule changes), and a score made from the cut's own marks by `trailer_score.cs`. `-CutOnly` cuts again from the filmed shots, `-Only <shot>` films one again, `-FilmOnly` films without cutting |

Everything a run makes lives below `builds/steam/` (ignored by git and the editor): `source/` (the commit's game files and their import cache), `content/` (the latest export, which SteamPipe reads), `output/` (SteamPipe's cache and logs), `runs/<time>-<version>-<branch>/` (every log of one run), `releases/<version>/` (the last build uploaded with that version) and `releases.log` (one line per run). Only the current version and the one before it stay on disk: every run deletes the run folders of any other version, and an upload moves `content/` into `releases/<version>` (replacing an earlier upload of the same version to another branch) and deletes the releases of any other version. The version before is the highest other version found, so cutting an older commit keeps the newest one beside it. Older builds stay on Steam's Builds page, which keeps every upload; `releases.log` keeps the history.

steamcmd lives outside the repository, in `%LOCALAPPDATA%\Plaag\steamcmd` (`-SteamRoot` or `PLAAG_STEAMCMD_ROOT` moves it), so every checkout and worktree shares one login. The origin is public and the Steamworks SDK licence forbids passing its binaries on: never commit steamcmd, anything from the SDK, `config/config.vdf` or a password.

## Once per machine

The script needs PowerShell 7 (`pwsh`), like the test runner; Windows PowerShell 5.1, the default terminal on Windows, refuses it. From a 5.1 prompt, run it as `pwsh -NoProfile -File ./tools/steam/release.ps1 <switches>`.

1. The Steamworks SDK sits at `C:/Users/Home/Desktop/steamworks/sdk` (`-Sdk` or `STEAMWORKS_SDK` for another place), and the Godot 4.6.3 export templates are installed.
2. `./tools/steam/release.ps1 -Setup` copies `steamcmd.exe` out of the SDK's ContentBuilder and lets it fetch the rest of itself from Valve.
3. In your own terminal, `pwsh -NoProfile -File ./tools/steam/release.ps1 -Login`. It asks for the Steam account name, then steamcmd asks for the password and the Steam Guard code. You type them; nothing stores them. Steam keeps a login token in the steamcmd folder and later runs use it without asking. Logging in again with the password issues a new Steam Guard prompt. Agents never run `-Login` and never type a password.

The account needs Steamworks rights to edit app metadata and publish changes for the app. A separate build account with only those rights is safer than the owner's account.

## Once in Steamworks

These were open when the pipeline was set up (2026-12-06); each is saved in the Steamworks site by a person.

- **Installation > General**: a launch option, executable `Plaag.exe`, operating system Windows, type "Launch (Default)".
- **Installation > Redistributables**: "no redistributables are needed". The Godot template links only system DLLs and the Colony library links the C runtime statically.
- **SteamPipe > Builds**: a branch named `beta`, the script's default target. Steamworks offers "Create new app branch" only once a build is live on `default`, so the first upload runs with `-NoSetLive`, a person sets that build live on `default` (before release that reaches only the developer comp package and any handed-out keys), then creates `beta` and releases normally. Give `beta` a password if testers outside the team should not opt in by themselves. Setting a build live asks for confirmation in a browser dialog, so it is done in an ordinary browser.
- **Publish**: Steamworks settings (launch options, depots, branches) reach the Steam client only once they are published on the Publish tab. Publishing settings does not release the game.

## Releasing

```powershell
./tools/steam/release.ps1 -Preview          # dry run: export, smoke test, SteamPipe preview; nothing is uploaded
./tools/steam/release.ps1                   # upload and set live on beta
./tools/steam/release.ps1 -Branch playtest  # upload and set live on another branch made in Steamworks
./tools/steam/release.ps1 -NoSetLive        # upload without setting it live (the app's first build)
./tools/steam/release.ps1 -Commit v0.2.0    # cut another commit than HEAD
./tools/steam/release.ps1 -Live             # asks you to type 'live <version>', uploads to beta, then says how to go live
```

A run does this, and stops at the first failure:

1. Resolves the commit (HEAD unless `-Commit`). The build is cut from the commit alone; uncommitted changes are left out, with a warning.
2. Writes the commit's game files to `builds/steam/source` with `git archive`, leaving out `docs`, `tools`, `native` and `.claude`. The import cache there is kept between runs; the first run seeds it from the checkout's `.godot` (or `-ImportCache <folder>`).
3. Stamps the version into the source copy's `project.godot` (`application/config/version`) and the preset's file and product versions, so `Plaag.exe` carries it in its file properties.
4. Takes both engine slots, imports headless and exports the "Windows Desktop" preset with the 4.6.3 engine. The editor runs with an isolated `APPDATA` holding a copy of the one template it needs, so it never touches this machine's editor settings. Any `ERROR:`, `SCRIPT ERROR:` or parse error in the export fails the run.
5. Smoke-tests the exported game headless with throwaway user data: the title, then a run with `--seed=43`, for a few hundred frames each. Any engine or script error fails the run. `-SkipSmoke` skips it.
6. Writes a copy of the app build with the run's description, branch and absolute folders, and runs steamcmd with the cached login only (`+@NoPromptForPassword 1`): with no token it fails instead of asking.

`-SkipSteam` stops after the smoke test, for an export on a machine without steamcmd. Even a SteamPipe preview needs the logged-in account: Steam answers an anonymous one with "Access Denied".

A run takes about a minute once the import cache is warm (import about 10 s, export about 6 s, smoke tests about 7 s, then SteamPipe); the first run on a machine imports everything. The depot holds three files, about 190 MB: `Plaag.exe`, `Plaag.pck` and the Colony library.

### Branches

| Branch | Who sees it | How a build gets there |
|---|---|---|
| `default` | Every owner of the game | Only by a person, on the Builds page in Steamworks. Valve does not let a build script set the default branch live, and the script refuses `-Branch default` |
| `beta` | Whoever opts in under the game's Properties > Betas (with the password, if it has one) | `release.ps1` with no branch |
| any other | The same, per branch | Create it on the Builds page first, then `-Branch <name>` |

Before release only accounts holding the developer comp package can install the game at all, whatever the branch.

`-Live` is the release-candidate path: it asks you to type `live <version>`, uploads and sets live on the beta branch, then prints the BuildID and the Builds page. Setting that build live on `default` is a person's click in Steamworks, which asks for confirmation there. Test the build from the beta branch in the Steam client first.

### Version numbers

The full version is `MAJOR.MINOR.PATCH.BUILD`. `tools/steam/version.txt` holds the first three; BUILD is the number of commits in the cut commit's history (`git rev-list --count`), so every commit has its own number and later commits on a branch count higher. The Steam build description reads `Plaag <version> <commit> <branch>`, with `-Note <text>` after it.

- PATCH: fixes to what is out.
- MINOR: an update that adds to the game.
- MAJOR: 1 at full release; Plaag stays 0.x before that.

Raise `version.txt` in a commit of its own before cutting the release it names.

## Only a person does these

- Logs steamcmd in, types the password and the Steam Guard code.
- Saves and publishes Steamworks settings and store pages, and submits them for Valve's review.
- Creates branches and sets a build live on `default`.
- Sets prices, discounts and the release date, and presses Release.
- Plays the build through Steam for five minutes (a release checklist item), from the beta branch with the developer comp package.
- Uploads trailers and art to the store page; only Opus draws them (see the woodcut-art skill).

## When it fails

- **Timed out waiting for both Godot slots**: another engine job is running; wait, or raise `-LockWaitSeconds`.
- **The export is missing a file / export failed**: read `runs/<run>/export.log`. A missing preset means the commit predates `export_presets.cfg`'s "Windows Desktop".
- **smoke-title or smoke-run failed**: the exported game logged an error; the lines are printed and the logs are in the run folder.
- **steamcmd has no valid cached login**: run `-Login` in your own terminal.
- **Failed to get application info / no rights**: the account lacks Steamworks rights for app 5805230.
- **A branch does not exist**: create it on the Builds page, then run again.
