# frog-platformer

A 2D platformer built in **Godot 4.7** (GL Compatibility renderer, GDScript). The art is the Pixel Adventure pack in `assets/`. The player character is Ninja Frog.

## Project structure

```
project.godot          Engine config: 640x360 viewport, input map, autoloads; main scene = ui/main_menu
assets/                Pixel Adventure art (CC0). DO NOT MODIFY (including *.import files)
scripts/
  player.gd            Player (CharacterBody2D): run, double jump, wall slide/jump, dash, die(), bounce(), Camera2D
  stage.gd             Stage root (class_name Stage): fall_limit, camera_limits; registers with GameManager
  flag.gd              Level exit; `@export var next_stage: PackedScene`
  fruit.gd             Pickup; plays "collected" then frees
  enemy.gd             Walking enemy: turns at walls/ledges (RayCasts), kills on touch, stomped from above
  spike.gd, saw.gd     Hazards; call Player.die(). Saw can patrol (travel, seconds_one_way)
  trampoline.gd        Calls Player.bounce() when landed on from above
  moving_platform.gd   One-way AnimatableBody2D that patrols (travel, seconds_one_way)
  mover.gd             Mover.ping_pong(): shared back-and-forth tween
  checkpoint.gd        Sets the stage respawn point in GameManager
  hud.gd, main_menu.gd, win.gd   UI scenes
  game_manager.gd      Autoload GameManager: STAGES list, current level, fruit, deaths, run timer, checkpoint
  audio_manager.gd     Autoload AudioManager: play_sfx(name), play_music(name); silent if file missing
resources/terrain_tileset.tres   Shared terrain TileSet
scenes/prefabs/        player, enemy, flag, fruit, spike, checkpoint, saw, trampoline, moving_platform
scenes/stages/         stage_1 -> stage_2 -> stage_3 -> ui/win (Flag.next_stage)
scenes/ui/             main_menu, hud, win
audio/                 sfx/ and music/ .wav files from tools/make_sounds.gd (see audio/README.md)
export_presets.cfg     Windows Desktop export preset -> build/windows/FrogPlatformer.exe
```

Stage scene layout:
`StageN (Node2D, stage.gd)` > `Background (TextureRect)`, `Terrain (TileMapLayer, shared TileSet)`, `Player`, `Flag`, `Fruit*`, `Spike*`, `HUD` (instanced). The player is found through the `"player"` group, never by node name. New stages must also be added to `GameManager.STAGES`.

## Input map (project.godot)

| Action       | Keys          |
|--------------|---------------|
| `move_left`  | A, Left       |
| `move_right` | D, Right      |
| `jump`       | Space         |
| `dash`       | Shift         |

## Conventions

- GDScript with **static typing** (`var x: float`, `:=` inference, typed function signatures with `-> void`).
- **Tabs** for indentation. Files are UTF-8, LF line endings (`.gitattributes` normalizes EOL).
- Constants are `UPPER_SNAKE_CASE`, nodes are referenced through typed `@onready var`.
- Signals are connected in code in `_ready()` (`body_entered.connect(...)`), not in the editor.
- Scene changes use `get_tree().call_deferred(...)` because they happen inside physics callbacks.
- One prefab per gameplay object in `scenes/prefabs/`. Levels instance the prefabs.

## Hard rules

- Never edit anything in `assets/`, any `*.import` file, or any `*.uid` file. Never hand-edit UIDs.
- Make `.tscn` changes through the Godot MCP scene tools or the editor. If a raw-text edit is risky (for example TileMap -> TileMapLayer), write down the editor steps instead.
- Work on a feature branch with small commits. Never push without asking.
- Anything that needs the editor UI (painting tiles, placing nodes visually, level layout) goes on a list for the owner.

## Running and testing

Godot 4.7 must be installed. Replace `<GODOT>` with the path to the Godot 4.7 executable (use the `_console.exe` build on Windows to get stdout).

```powershell
# Open the editor
& "<GODOT>" --path . -e

# Run the main scene and print errors/warnings to the console
& "<GODOT>" --path . --verbose

# Run a specific stage
& "<GODOT>" --path . res://scenes/stages/stage_1.tscn

# Headless import + script check (catches parse errors, missing resources)
& "<GODOT>" --headless --path . --import
& "<GODOT>" --headless --path . --quit-after 120
```

### Godot MCP

The Godot MCP server (`@coding-solo/godot-mcp`) gives Claude run_project, get_debug_output, stop_project and scene-editing tools:

```powershell
claude mcp add godot -e GODOT_PATH="<GODOT>" -- npx @coding-solo/godot-mcp
```

The server only loads at the start of a session. After every change: run the project, read the debug output, and fix errors before moving on.

## Tests

`tests/test_*.gd` are headless SceneTree scripts that drive real scenes and print `PASS`/`FAIL` lines. Run all of them, and run the game once, after every change:

```powershell
./tests/run_tests.ps1 -Godot "<GODOT>"          # or set $env:GODOT
./tests/run_tests.ps1 -Godot "<GODOT>" -Only test_traps
```

Test scripts must not reference `class_name` types such as `Stage` or `Player` directly: a `--script` file compiles before autoloads exist, so it fails with "Identifier not found: GameManager". Use `get_node`, `get()` and `get_script().get_global_name()` instead.

## Editing scenes from a script (no MCP)

Run scene-editing scripts in **editor mode** so UIDs are kept:

```powershell
& "<GODOT>" --headless -e --path . --script C:/abs/path/edit.gd --quit-after 600
& "<GODOT>" --headless --path . --import   # refresh the UID cache afterwards
```

Without `-e`, `ResourceSaver.save()` drops every `uid="..."` from the saved `.tscn`. Load the scene with `instantiate(PackedScene.GEN_EDIT_STATE_MAIN)`, edit it, then `pack()` it back into the same loaded `PackedScene` and save. The exit code 255 and "RID leaked" lines on editor shutdown are harmless.

## Level layouts

stage_2 and stage_3 are generated by `tools/build_levels.gd` (run in editor mode, see the file header). Edit the `_stage_2()` / `_stage_3()` descriptions there and re-run it rather than hand-editing those two scenes; `tests/test_levels.gd` plays their hard jumps with simulated input. Jump physics for design: single jump ~49 px (3 tiles) high and ~100 px far, double jump adds ~49 px, trampoline ~103 px, dash 68 px.

## Known issues

The pack has no enemy sprites, so the enemy uses the Mask Dude character. Export needs the 4.7 export templates installed (preset: `export_presets.cfg`, output `build/`, ignored by git). The sounds in `audio/` are synthesized by `tools/make_sounds.gd` (re-run it, then `--import`, to change them). Quitting while music plays prints "N resources still in use at exit": Godot frees a stopped playback on the next audio mix, which never comes at exit. It is harmless. Level difficulty has only been checked by the automated playthrough, not by a human.
