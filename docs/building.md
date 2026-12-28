# Building and releasing

## What you need

- [Godot 4.7.2](https://godotengine.org/download/archive/) (standard version, not .NET)
- Godot 4.7.2 export templates, installed from the editor under **Editor > Manage Export Templates**
- Steam running and signed in, if you want to test online co-op

## Run the game from source

1. Open Godot and choose **Import**, then pick `project/project.godot`.
2. The first time, Godot imports every texture, model and sound. This takes a few minutes.
3. Press **F5** (or the play button) to start the game.

Useful start options (add them under **Debug > Customize Run Instances**, after `--`):

| Option | What it does |
|---|---|
| `--fresh` | ignores your saved progress, good for testing |
| `--demo` | runs the demo edition |
| `--host 2` / `--join 127.0.0.1` | co-op on one machine, with `--autopilot` for a computer player |

## Export a Windows build

1. In Godot, open **Project > Export**.
2. Pick the **Windows** preset (or **Windows Demo** for the demo).
3. Click **Export Project** and save to `build/windows/WhoWokeTheMoon.exe`.
4. Copy these files next to the exe:
   - `project/bin/libhorde.windows.template_release.x86_64.dll`
   - `project/addons/godotsteam/win64/libgodotsteam.windows.template_release.x86_64.dll`
   - `project/addons/godotsteam/win64/steam_api64.dll`
   - `THIRD-PARTY-NOTICES.txt`, renamed to `LICENSES.txt`
5. Zip the folder as `WhoWokeTheMoon-<version>-windows.zip`.

Before each release, update the version in three places: `config/version` in `project/project.godot`, the two `application/*_version` lines of each Windows preset in `project/export_presets.cfg`, and `CHANGELOG.md`. If players on the old and new versions can no longer play together, raise `Coop.VERSION` in `project/game/coop.gd`.

## Publish a release on GitHub

Builds are never committed. They go on the Releases page:

1. On the repository page, open **Releases > Draft a new release**.
2. Under **Choose a tag**, type `v3.6.0` (the new version) and choose **Create new tag on publish**. Target: `main`.
3. Title: `Who Woke the Moon? 3.6.0`.
4. Paste the text of [`docs/releases/v3.6.0.md`](releases/v3.6.0.md) into the description.
5. Drag `WhoWokeTheMoon-3.6.0-windows.zip` into the files box and wait for it to upload.
6. Click **Publish release**.

The **Download** link on the front page always points to the newest release.
