# Project guide

The game is a Godot 4.7 project in the [`project/`](../project) folder. Open `project/project.godot` in the Godot editor to work on it.

Godot finds every file by its path inside the project (for example `res://art/models/goose.res`), so the folders below are fixed. Moving a file means changing every script that loads it.

## Repository

```
who-woke-the-moon/
├── README.md              front page
├── CHANGELOG.md           what changed in every version
├── LICENSE.md             copyright and third-party licences
├── THIRD-PARTY-NOTICES.txt  full licence texts (also shipped with the game)
├── docs/
│   ├── images/            screenshots and logo for the front page
│   ├── releases/          the text of each GitHub release
│   ├── testing/           checklists for testing by hand
│   ├── project-guide.md   this file
│   └── building.md        running, exporting and releasing the game
└── project/               the Godot project
```

## Inside `project/`

### Assets

| Folder | What is in it |
|---|---|
| `art/models/` | 536 low-poly meshes: heroes, foes, bosses, weapons, items and scenery (`.res`) |
| `art/low/` | 426 far-away and shadow-only versions of the models, used when crowds are large |
| `art/tex/` | 536 small pixel textures for the models |
| `art/ui/icons/` | 349 pixel-art icons for weapons, charms, items and skills |
| `art/ui/` | the game logo |
| `art/sky/` | painted sky layers |
| `art/ways/` | the postcard picture shown on each gate |
| `art/*.gdshader`, `art/*.gdshaderinc` | 35 shaders: the dream ground, creatures and outlines, shots, the moon and sun faces, warnings |
| `art/icon.png`, `art/icon.ico` | the window and Windows app icon |
| `audio/` | 94 sounds: 23 songs (`music_*.ogg`) and 71 sound effects |
| `fonts/` | Germania One (big titles), Jersey 15 (everything else), Jacquard 24, with their licences |

### Code

| Folder | What is in it |
|---|---|
| `main.gd`, `main.tscn` | the entry point: starts the game, the camera and the pages |
| `core/` | data: `db.gd` holds every number and name (heroes, weapons, items, places, bosses), `story.gd` the story pages, `nights.gd` wishes, doors and the daily dream, `stars.gd` the storybook skill tree, `copies.gd` item descriptions |
| `game/` | one night of play: `run.gd` (the rules of a night), `hero.gd` (moving and skills), `arsenal.gd` (weapons), `boss*.gd` (33 bosses and their set pieces), `world.gd` (land, sky and air), `gaze.gd` (the moon), `coop.gd` and `mate.gd` (playing together), `bot.gd` (a computer player), `options.gd` (settings), `progress.gd` (saved progress) and the rest of the night's systems |
| `ui/` | every page and the HUD, built in code: `kit.gd` (boxes and buttons), `menus.gd`, `hud.gd`, `skytree.gd`, `wheel.gd` (hero picker), `nightpages.gd` |
| `net/` | the connection: `link.gd` (ENet or a Steam lobby), `steam.gd` |

### Engine add-ons and libraries

| Folder | What is in it |
|---|---|
| `bin/` | the Horde extension, a small C++ library that moves and draws every foe, shot and star (Windows `.dll` and Linux `.so`) |
| `addons/godotsteam/` | GodotSteam 4.24 for Steam lobbies, invites and achievements (Windows libraries) |
| `horde.gdextension` | tells Godot where the Horde libraries are |
| `project.godot`, `export_presets.cfg` | project settings and the Windows and Linux export presets (full game and demo) |
| `steam_appid.txt` | Steam app ID used while testing (480 until the game has its own) |

## Not in this repository yet

- The C++ source of the Horde extension (`native/`). The built libraries in `bin/` are enough to run and export the game.
- The asset tools (model sculpting, music, store art) and the automated tests (`tools/`, `tests/`). Scripts that look for `res://tools/...` only do so when started with developer flags, so the game runs without them.
- Comments in the scripts. This upload was rebuilt from the 3.6.0 release build, which leaves comments out.
