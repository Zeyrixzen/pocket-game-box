# Game Box

One iPhone app that will hold several small offline games behind a menu. Made with
Godot 4.8 (GDScript), built on Windows, turned into an unsigned `.ipa` by GitHub
Actions, and installed on one iPhone with SideStore. No Mac, no App Store and no paid
Apple account.

The owner is a beginner. Do as much as possible yourself. When they have to do
something, give exact steps, one at a time, in plain language.

## Rules

1. **Never change the bundle ID** `com.pocketgamebox.sideload`. A different ID installs
   as a separate app and the saves are lost. It is set in `export_presets.cfg` and
   checked in the workflow.
2. **Updates must never break old saves.** Save only through `SaveManager`. If the save
   layout changes, raise `SAVE_VERSION`, add a step to `_migrate()`, keep all older
   steps, and add a test that loads an old save.
3. **No features that need a paid Apple account:** no push notifications, iCloud or
   Game Center.
4. **The app must work fully offline** and respect the notch and home bar
   (`SafeAreaContainer`).
5. **Everything must be free.** Warn the owner before anything could cost money. The
   repo must stay public: Mac builds are free there but limited in private repos. Never
   use the `-large` or `-xlarge` runners.
6. **Only use assets we made or that are free to use,** and list each in `LICENSES.md`.
7. **The repo is public.** No passwords, keys, real names, private email addresses or
   paths that contain a user name. Commit with the GitHub noreply address (already set
   in this repo's local Git config).
8. **Never ask for the owner's passwords.** They type them in themselves.
9. **Do not say something works on the iPhone until the owner has confirmed it.**
10. **Ask before publishing something new or deleting files.** Commit after every
    working step.

## Layout

| Path | What it is |
|---|---|
| `project.godot` | Settings. `config/version` is the only place for the version number |
| `core/` | Shared by all games: `save_manager.gd` (autoload `SaveManager`), `safe_area_container.gd` |
| `games/<game id>/` | One folder per game. `test_app` is the Phase 1 test app and the current start scene |
| `assets/icon/` | App icon. `icon.svg` is the source, `icon.png` (1024x1024, no transparency) is what the app uses |
| `tests/run_tests.gd` | Automatic checks, left out of the app |
| `export_presets.cfg` | iOS export settings. The team ID is a placeholder, because SideStore signs the app |
| `.github/workflows/build-ios.yml` | Build, check and release of the `.ipa` |

Saves are in `user://save.json`, grouped by game ID. Each game picks its own ID once and
keeps it.

A free Apple account allows only 3 installed apps, and SideStore is one of them. So new
games go into this app behind a menu and do not become separate apps.

## Commands (PowerShell, in the project folder)

Godot was installed with winget (`GodotEngine.GodotEngine`), GitHub CLI too (`GitHub.cli`).

```powershell
# After adding or renaming files
Godot_v4.8-stable_win64_console.exe --headless --path . --import

# Automatic checks
Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd

# Play it on the PC, with or without a pretend notch
Godot_v4.8-stable_win64_console.exe --path .
Godot_v4.8-stable_win64_console.exe --path . -- --simulate-notch
```

## Releasing an update

1. Make the change, run the checks, and try it on the PC.
2. Raise `config/version` in `project.godot`, for example `1.0.0` to `1.0.1`. A version
   that was already released is built but not published again.
3. Commit and push to `main`. The build starts by itself.
4. Watch it: `gh run list --limit 1`, then `gh run watch <id> --exit-status`. If it fails:
   `gh run view <id> --log-failed`.
5. The workflow publishes the release `v<version>` with `GameBox-<version>.ipa`.
6. The owner installs it **over** the old app and does not delete the old one, because
   deleting an app also deletes its saves:
   1. Turn on Wi-Fi and connect LocalDevVPN.
   2. Open the repo's Releases page in Safari and download the `.ipa`.
   3. In SideStore, go to My Apps, tap **+** and pick the file.
   4. Open the app, and check the version number and the saved progress.

The iPhone part of step 6 has not been tried yet. Correct it once it has been.

## SideStore

- Always follow the current instructions: https://docs.sidestore.io/docs/installation/prerequisites
- The PC is only needed for the first setup, which uses iloader and iTunes.
- Apps expire after 7 days unless SideStore refreshes them. Refreshing needs Wi-Fi and
  LocalDevVPN. Playing does not.

## Good to know

- Godot 4.8 has separate Mac downloads per processor (`macos.arm64`, `macos.x86_64`).
  Older guides use `macos.universal`, which no longer exists.
- Godot cannot export for iOS without a team ID, so the preset has ten zeros.
- The workflow pins Godot by checksum and GitHub's actions by commit. Update both on
  purpose, never automatically.
- Vibration does nothing on a PC.

## Status

Phase 1 (test app) is in progress. Phase 2 (a real game) starts only when every box is
ticked by the owner.

- [x] Runs on the PC, automatic checks pass
- [ ] GitHub builds a valid `.ipa`
- [ ] Installed on the iPhone with SideStore
- [ ] iPhone: vibration works
- [ ] iPhone: the counter survives fully closing the app
- [ ] iPhone: the 3D object is shown and turns smoothly
- [ ] iPhone: works in flight mode
- [ ] iPhone: nothing is hidden by the notch or home bar
- [ ] iPhone: an update with a higher version keeps the counter
