# Frog Platformer

A small 2D platformer made in **Godot 4.7** (GDScript, GL Compatibility renderer). You play Ninja Frog: run, double jump, wall jump and dash through three stages, collect fruit, avoid traps, and reach the flag.

## Controls

| Action       | Keys          |
|--------------|---------------|
| Move         | A / D, ← / →  |
| Jump / double jump / wall jump | Space |
| Dash         | Shift         |
| Menus        | Arrow keys + Space/Enter, or mouse |

## Features

- Main menu with level select
- 3 stages (one screen, two screens, three screens) chained by end flags, then a "You Win" screen with run stats
- HUD: fruit counter, deaths, run timer
- Checkpoints. After a death you respawn at the last one you touched.
- Enemies (Mask Dude) that patrol and turn at walls and ledges. Touching one kills you; jump on its head to defeat it.
- Hazards and gadgets: spikes, spinning saws (can patrol), trampolines, moving one-way platforms
- Fruit "Collected" animation, hit animation on death
- Retro sound effects and looping menu/stage music, synthesized by a script (see [audio/README.md](audio/README.md))

## Running

1. Install [Godot 4.7](https://godotengine.org/download/) (standard build, not .NET).
2. Open `project.godot` in Godot and press **F5**. Or from a terminal:

```powershell
& "C:\path\to\Godot_v4.7-stable_win64_console.exe" --path .
```

## Tests

Headless tests live in `tests/`. They play through every stage, the menus, death and respawn, checkpoints, enemies, the traps, audio and the HUD:

```powershell
./tests/run_tests.ps1 -Godot "C:\path\to\Godot_v4.7-stable_win64_console.exe"
```

## Exporting (Windows)

The project has a **Windows Desktop** export preset that builds a single `build/windows/FrogPlatformer.exe`.

1. In the Godot editor: **Editor > Manage Export Templates > Download and Install** (once per Godot version).
2. **Project > Export**, select **Windows Desktop**, then **Export Project**. Or from a terminal:

```powershell
mkdir build/windows -Force
& "C:\path\to\Godot_v4.7-stable_win64_console.exe" --headless --path . --export-release "Windows Desktop" build/windows/FrogPlatformer.exe
```

## Project layout

```
scenes/prefabs/   player, enemy, fruit, flag, spike, checkpoint, saw, trampoline, moving_platform
scenes/stages/    stage_1..3 (Stage root + Background + Terrain TileMapLayer + HUD)
scenes/ui/        main_menu, hud, win
scripts/          one script per prefab/scene; autoloads game_manager.gd and audio_manager.gd
resources/        terrain_tileset.tres (shared by every stage)
audio/            sfx/ and music/ .wav files (see audio/README.md)
tests/            headless test scripts and run_tests.ps1
tools/            build_levels.gd (stage_2/3 layouts), make_sounds.gd (all sounds)
assets/           Pixel Adventure art (unchanged)
```

## Adding a stage

stage_2 and stage_3 are built by `tools/build_levels.gd`; to change them, edit that script and run it (see its header). For a new hand-made stage:

1. Duplicate a stage scene in `scenes/stages/`, rename the root node, and paint the `Terrain` layer.
2. Set `fall_limit` and `camera_limits` on the root node in the Inspector.
3. Set the previous stage's `Flag > Next Stage` to the new scene.
4. Add the path to `STAGES` in `scripts/game_manager.gd` so it appears in level select.

## Credits

- **Art:** [Pixel Adventure](https://pixelfrog-assets.itch.io/pixel-adventure-1) by **Pixel Frog**, released under [Creative Commons Zero (CC0 1.0)](https://creativecommons.org/publicdomain/zero/1.0/). Attribution is not required, but it's given here with thanks.
  `assets/20 Enemies.png` is a preview image for Pixel Adventure 2, a separate pack. Its enemies are not included in this project.
- **Engine:** [Godot Engine](https://godotengine.org), MIT license.
- **Font:** Godot's default UI font.
