# frog-platformer

A 2D platformer built in **Godot 4.7** (GL Compatibility renderer, GDScript). The art is the Pixel Adventure pack in `assets/`. The player character is Ninja Frog.

## Project structure

```
project.godot          Engine config: 640x360 viewport, canvas_items stretch, input map
assets/                Pixel Adventure art. DO NOT MODIFY (including *.import files)
scripts/
  player.gd            Player (CharacterBody2D): run, double jump, wall slide/jump, dash, die(), Camera2D
  flag.gd              Area2D level exit; `@export var next_stage: PackedScene`
  fruit.gd             Area2D pickup; frees itself on contact
  spike.gd             Area2D hazard; calls Player.die()
  stage.gd             Stage root (class_name Stage): exported fall_limit, camera_limits
  win.gd               You Win screen: Restart (first_stage path) and Quit
  game_manager.gd      Autoload GameManager: current_level, fruit (banked on stage clear), deaths
resources/
  terrain_tileset.tres Shared 16x16 terrain TileSet used by every stage
scenes/
  prefabs/             player, flag, fruit, spike (one prefab per gameplay object)
  stages/              stage_1 -> stage_2 -> stage_3 -> ui/win, chained through Flag.next_stage
  ui/win.tscn          You Win screen
```

Stage scene layout:
`StageN (Node2D, stage.gd)` > `Background (TextureRect, 640x360)`, `Terrain (TileMapLayer, shared TileSet)`, then `Player`, `Flag`, `Fruit*`, `Spike*` instances. The player is found through the `"player"` group, never by node name.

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

## Editing scenes from a script (no MCP)

Run scene-editing scripts in **editor mode** so UIDs are kept:

```powershell
& "<GODOT>" --headless -e --path . --script C:/abs/path/edit.gd --quit-after 600
& "<GODOT>" --headless --path . --import   # refresh the UID cache afterwards
```

Without `-e`, `ResourceSaver.save()` drops every `uid="..."` from the saved `.tscn`. Load the scene with `instantiate(PackedScene.GEN_EDIT_STATE_MAIN)`, edit it, then `pack()` it back into the same loaded `PackedScene` and save. The exit code 255 and "RID leaked" lines on editor shutdown are harmless.

## Known issues (remaining after Step 2)

All three stages have the same tile layout (stage_2 and stage_3 still need designing in the editor); `Fruit5` and `Fruit7` overlap at (382, 311).
