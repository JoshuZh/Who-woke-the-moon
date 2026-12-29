<p align="center">
  <img src="docs/images/logo.png" alt="Who Woke the Moon?" width="520">
</p>

<h1 align="center">Who Woke the Moon?</h1>

<p align="center">
  A 3D horde survivor set in a candy-coloured bedtime dream, for one player or up to four friends online.
  <br>
  <b>Latest version: 3.6.0</b> · Windows · <a href="../../releases/latest">Download</a> · <a href="CHANGELOG.md">Changelog</a> · <a href="docs/building.md">Build from source</a>
</p>

<p align="center">
  <img src="docs/images/banner.jpg" alt="The heroes and the dreams under an angry moon" width="900">
</p>

---

## About

Something woke the moon, and now every bad dream in the house is out of bed. You play a sleepless toy animal on a long night through the dream: your weapons fire by themselves, the dreams come in crowds, and every star you pick up brings you closer to the next upgrade.

Above it all hangs the moon. While she dozes, you run free. When she opens her eyes, the dreams pretend to sleep, and anyone who moves in her light pays for it. In co-op that turns into the game’s favourite question: who woke the moon?

<p align="center">
  <img src="docs/images/meadow.jpg" alt="A hero in Dewy Downs with a chest and a new item" width="49%">
  <img src="docs/images/stampede.jpg" alt="A stampede warning across the meadow" width="49%">
</p>

## Features

- **16 heroes** who each bend the rules in their own way, from Dennis the goose to Tuck the tortoise
- **17 weapons, 17 charms and over 140 items**, with synergies, transformations and weapon tricks
- **21 dream places** on branching paths, from the bedroom to a fishbowl, a board game and a secret place over the moon
- **33 bosses** with their own set pieces, many with a second form
- **The moon**, who wakes as the night gets harder and punishes anyone who moves while she looks
- **Online co-op for up to 4 players** through Steam
- Devil’s deals, angel blessings, wishes, strange doors, a daily dream and a tutorial
- A storybook skill tree, dares that unlock new things, and three difficulties: Nap, Restless Night and Night Terror

<p align="center">
  <img src="docs/images/heroes.jpg" alt="Choosing a hero" width="49%">
  <img src="docs/images/dream-map.jpg" alt="The dream map of places and paths" width="49%">
</p>

## Download and play

1. Open the [Releases page](../../releases) and download `WhoWokeTheMoon-3.6.0-windows.zip`.
2. Unzip it anywhere. Keep all the files in the same folder.
3. Run `WhoWokeTheMoon.exe`.

Your first night teaches the basics as you play. Nap is the gentlest difficulty and a good place to start.

### System requirements

| | Minimum |
|---|---|
| OS | Windows 10 or 11, 64-bit |
| Graphics | Any card with OpenGL 3.3 support |
| Storage | About 200 MB |
| Online co-op | Steam running and signed in |

### Controls

| Action | Keyboard and mouse |
|---|---|
| Move | W A S D |
| Look | Mouse |
| Jump (hold to glide for some heroes) | Space |
| Slide (downhill is fastest) | Shift |
| Smash | Ctrl |
| First skill | Right mouse button |
| Second skill | Q |
| Gadget | F |
| Use things (chests, shrines, the gong) | E |
| Your build | Tab |

A gamepad works too. Every key can be changed in Settings.

## Playing with friends

Choose **Play with friends** on the title screen and invite friends through Steam. Everyone needs the same version of the game. Up to four players can share one night.

## What’s new in 3.6.0

The first night now teaches you as you go, the moon explains herself before she first looks, deaths tell you what hit you, hidden difficulty spikes are gone, and co-op levelling is fixed. See the [changelog](CHANGELOG.md) for the full list.

<p align="center">
  <img src="docs/images/first-night.jpg" alt="A first-night tip in its own box" width="820">
</p>

## Built with

- [Godot Engine 4.7](https://godotengine.org) (Compatibility renderer, typed GDScript)
- [GodotSteam](https://godotsteam.com) for Steam lobbies and invites
- Horde, a small C++ extension that moves and draws every foe, shot and star

## Project layout

The game’s source is a Godot project in [`project/`](project). Open `project/project.godot` in Godot 4.7.2 to run it.

| Folder | Contents |
|---|---|
| [`project/art/`](project/art) | Assets: 3D models, pixel textures, icons, sky, postcards and shaders |
| [`project/audio/`](project/audio) | Assets: music and sound effects |
| [`project/fonts/`](project/fonts) | Assets: fonts and their licences |
| [`project/core/`](project/core) | Code: game data, numbers, story and the skill tree |
| [`project/game/`](project/game) | Code: a night of play, heroes, weapons, bosses, the moon and co-op |
| [`project/ui/`](project/ui) | Code: menus, HUD and every page |
| [`project/net/`](project/net) | Code: online connection and Steam |
| [`project/bin/`](project/bin), [`project/addons/`](project/addons) | Libraries: the Horde extension and GodotSteam |
| [`docs/`](docs) | Guides, release notes, test checklists and screenshots |

More detail on every folder is in the [project guide](docs/project-guide.md). How to export a build and publish a release is in [building and releasing](docs/building.md).

## Feedback

Found a bug or have an idea? Open an [issue](../../issues) with what happened, which hero and place you were in, and whether you were playing alone or with friends.

## Copyright

© 2026 Josh. All rights reserved. The source is public so you can follow the game’s development, but the game, its code, art, music and writing may not be copied, redistributed or sold without permission. Third-party parts keep their own licences: see [LICENSE.md](LICENSE.md).
