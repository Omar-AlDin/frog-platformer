extends SceneTree
## Rebuilds the layout of stage_2 and stage_3 from the descriptions below.
##
## Run in editor mode so UIDs are kept:
##   godot --headless -e --path . --script res://tools/build_levels.gd --quit-after 600
##
## Keeps each stage's root, Background, Terrain, Player, Flag (and its
## next_stage) and HUD nodes; replaces all tiles and all Fruit/Spike/Saw/
## Trampoline/MovingPlatform/Checkpoint/Enemy instances. Coordinates are in tiles
## (16 px); row 0 is the top border and the map is 23 rows tall.

const TILE := 16
const ROWS := 23

const PREFABS := {
	"fruit": "res://scenes/prefabs/fruit.tscn",
	"spike": "res://scenes/prefabs/spike.tscn",
	"saw": "res://scenes/prefabs/saw.tscn",
	"trampoline": "res://scenes/prefabs/trampoline.tscn",
	"platform": "res://scenes/prefabs/moving_platform.tscn",
	"checkpoint": "res://scenes/prefabs/checkpoint.tscn",
	"enemy": "res://scenes/prefabs/enemy.tscn",
}
const REPLACED_PREFIXES: Array[String] = ["Fruit", "Spike", "Saw", "Trampoline", "MovingPlatform", "Checkpoint", "Enemy"]

## Ground themes: top-left atlas coords of a 3x3 block, plus border pieces.
const THEMES := {
	"grass": {"block": Vector2i(6, 0), "corner": Vector2i(12, 9), "h": Vector2i(13, 8), "v": Vector2i(15, 9)},
	"autumn": {"block": Vector2i(6, 4), "corner": Vector2i(12, 5), "h": Vector2i(13, 4), "v": Vector2i(15, 5)},
	"pink": {"block": Vector2i(6, 8), "corner": Vector2i(17, 9), "h": Vector2i(18, 8), "v": Vector2i(20, 9)},
}

func _initialize() -> void:
	_build("res://scenes/stages/stage_2.tscn", _stage_2())
	_build("res://scenes/stages/stage_3.tscn", _stage_3())
	quit()

# --- Level descriptions ------------------------------------------------------

## Stage 2: teaches the trampoline and the moving platform. 2 screens wide.
func _stage_2() -> Dictionary:
	var L := _level(80, "autumn", "res://assets/Background/Yellow.png")
	_ground(L, 1, 14, 19)                      # start
	_fruit_row(L, [6, 8, 10], 16)
	_enemy(L, 11, 19, -1)                     # first enemy: jump over or stomp
	_ground(L, 18, 26, 19)                     # 3-tile gap, then spikes
	_spikes(L, [22, 23], 19)
	_fruit_row(L, [22, 23], 15)
	_ground(L, 27, 35, 17)                     # step up 2
	_trampoline(L, 30, 17)
	_ground(L, 36, 39, 11)                     # tall pillar: needs the trampoline
	_fruit_row(L, [37, 38], 9)
	_ground(L, 40, 47, 19)                     # drop down, checkpoint
	_checkpoint(L, 43, 19)
	_platform(L, 49, 17, Vector2(112, 0), 2.0) # pit with a moving platform
	_fruit_row(L, [51, 53, 55], 14)
	_ground(L, 59, 78, 19)                     # finish
	_spikes(L, [64, 65], 19)
	_ground(L, 68, 72, 17)
	_fruit_row(L, [70], 14)
	_enemy(L, 77, 19, -1)                     # guards the flag
	L.player = _on_top(3, 19, 12)
	L.flag = _on_top(75, 19, 32)
	return L

## Stage 3: saws, moving platforms over pits, two checkpoints. 3 screens wide.
func _stage_3() -> Dictionary:
	var L := _level(120, "pink", "res://assets/Background/Purple.png")
	_ground(L, 1, 10, 19)                      # start
	_fruit_row(L, [6, 8], 16)
	_enemy(L, 9, 19, -1)
	_ground(L, 15, 22, 19)                     # 4-tile gap, half-buried saw
	_saw(L, Vector2(19 * TILE + 8, 19 * TILE), Vector2.ZERO, 1.0)
	_fruit_row(L, [19], 14)
	_platform(L, 24, 17, Vector2(96, 0), 1.6)  # long pit, two platforms
	_platform(L, 34, 17, Vector2(80, 0), 1.4)
	_fruit_row(L, [27, 36], 13)
	_ground(L, 41, 62, 19)                     # checkpoint 1, saw corridor
	_checkpoint(L, 44, 19)
	_saw(L, Vector2(48 * TILE + 8, 19 * TILE - 2), Vector2(128, 0), 1.5)
	_saw(L, Vector2(59 * TILE + 8, 11 * TILE), Vector2(0, 104), 1.0)
	_fruit_row(L, [52, 54], 14)
	_ground(L, 63, 69, 19)                     # trampoline up to a high pillar
	_trampoline(L, 64, 19)
	_ground(L, 70, 80, 11)
	_spikes(L, [75, 76], 11)
	_fruit_row(L, [72, 78], 9)
	_ground(L, 81, 92, 19)                     # checkpoint 2
	_checkpoint(L, 84, 19)
	_fruit_row(L, [88, 90], 16)
	_enemy(L, 91, 19, -1)
	_platform(L, 95, 17, Vector2(0, -48), 1.5) # final pit
	_platform(L, 99, 15, Vector2(48, 0), 1.2)
	_saw(L, Vector2(98 * TILE + 8, 7 * TILE), Vector2.ZERO, 1.0)
	_fruit_row(L, [100, 102], 12)
	_ground(L, 105, 118, 17)                   # finish
	_spikes(L, [109, 110], 17)
	_fruit_row(L, [112], 14)
	L.player = _on_top(3, 19, 12)
	L.flag = _on_top(115, 17, 32)
	return L

# --- Description helpers -----------------------------------------------------

func _level(width: int, theme: String, background: String) -> Dictionary:
	return {"width": width, "theme": theme, "background": background,
		"solid": {}, "things": [], "player": Vector2.ZERO, "flag": Vector2.ZERO}

## Solid ground from column x0 to x1 with its top at row `top`, down to the floor.
func _ground(L: Dictionary, x0: int, x1: int, top: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(top, ROWS - 1):
			L.solid[Vector2i(x, y)] = true

## Position for something standing on ground whose top is row `top`,
## with its origin `half_height` px above the surface.
func _on_top(x: int, top: int, half_height: float) -> Vector2:
	return Vector2(x * TILE + 8, top * TILE - half_height)

func _fruit_row(L: Dictionary, xs: Array, row: int) -> void:
	for x: int in xs:
		L.things.append({"kind": "fruit", "pos": Vector2(x * TILE + 8, row * TILE + 8)})

func _spikes(L: Dictionary, xs: Array, top: int) -> void:
	for x: int in xs:
		L.things.append({"kind": "spike", "pos": _on_top(x, top, 8)})

func _trampoline(L: Dictionary, x: int, top: int) -> void:
	L.things.append({"kind": "trampoline", "pos": _on_top(x, top, 14)})

func _checkpoint(L: Dictionary, x: int, top: int) -> void:
	L.things.append({"kind": "checkpoint", "pos": _on_top(x, top, 32)})

## A walking enemy; dir 1 starts walking right, -1 left.
func _enemy(L: Dictionary, x: int, top: int, dir: int) -> void:
	L.things.append({"kind": "enemy", "pos": _on_top(x, top, 12), "props": {"direction": dir}})

func _platform(L: Dictionary, x: int, row: int, travel: Vector2, seconds: float) -> void:
	L.things.append({"kind": "platform", "pos": Vector2(x * TILE + 8, row * TILE + 8),
		"props": {"travel": travel, "seconds_one_way": seconds}})

func _saw(L: Dictionary, pos: Vector2, travel: Vector2, seconds: float) -> void:
	L.things.append({"kind": "saw", "pos": pos, "props": {"travel": travel, "seconds_one_way": seconds}})

# --- Scene building ----------------------------------------------------------

func _build(path: String, L: Dictionary) -> void:
	var root := (load(path) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	var width: int = L.width

	for child in root.get_children():
		for prefix in REPLACED_PREFIXES:
			if String(child.name).begins_with(prefix):
				root.remove_child(child)
				child.free()
				break

	_paint(root.get_node("Terrain"), L)

	var bg: TextureRect = root.get_node("Background")
	bg.texture = load(L.background)
	bg.size = Vector2(width * TILE, ROWS * TILE)

	root.get_node("Player").position = L.player
	root.get_node("Flag").position = L.flag
	root.set("camera_limits", Rect2i(0, 0, width * TILE, 360))
	root.set("fall_limit", 400.0)

	var counts := {}
	var hud_index := root.get_node("HUD").get_index()
	for thing: Dictionary in L.things:
		var kind: String = thing.kind
		counts[kind] = counts.get(kind, 0) + 1
		var node: Node2D = (load(PREFABS[kind]) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
		node.name = _node_name(kind, counts[kind])
		node.position = thing.pos
		for key: String in thing.get("props", {}):
			node.set(key, thing.props[key])
		root.add_child(node)
		root.move_child(node, hud_index)
		hud_index += 1
		node.owner = root

	print(">> ", path, " width=", width, " tiles=", (root.get_node("Terrain") as TileMapLayer).get_used_cells().size(), " things=", counts)
	var packed: PackedScene = load(path)
	var err := packed.pack(root)
	if err == OK:
		err = ResourceSaver.save(packed, path)
	print(path, " save err=", err)
	root.free()

func _node_name(kind: String, n: int) -> String:
	var base: String = {"fruit": "Fruit", "spike": "Spike", "saw": "Saw", "trampoline": "Trampoline",
		"platform": "MovingPlatform", "checkpoint": "Checkpoint", "enemy": "Enemy"}[kind]
	return base if n == 1 else "%s%d" % [base, n]

func _paint(layer: TileMapLayer, L: Dictionary) -> void:
	layer.clear()
	var theme: Dictionary = THEMES[L.theme]
	var width: int = L.width
	var solid: Dictionary = L.solid
	var block: Vector2i = theme.block

	# Border: top row, side walls, and a floor only under ground (pits stay open).
	for x in range(width):
		layer.set_cell(Vector2i(x, 0), 0, theme.h)
		if x == 0 or x == width - 1 or solid.has(Vector2i(x, ROWS - 2)):
			layer.set_cell(Vector2i(x, ROWS - 1), 0, theme.h)
	for y in range(ROWS):
		layer.set_cell(Vector2i(0, y), 0, theme.v)
		layer.set_cell(Vector2i(width - 1, y), 0, theme.v)
	for c in [Vector2i(0, 0), Vector2i(width - 1, 0), Vector2i(0, ROWS - 1), Vector2i(width - 1, ROWS - 1)]:
		layer.set_cell(c, 0, theme.corner)

	var is_solid := func(c: Vector2i) -> bool:
		return solid.has(c) or c.x <= 0 or c.x >= width - 1 or c.y >= ROWS - 1
	for c: Vector2i in solid:
		var up: bool = solid.has(c + Vector2i.UP)
		var row := 0 if not up else 1
		var col := 1
		if not is_solid.call(c + Vector2i.LEFT):
			col = 0
		elif not is_solid.call(c + Vector2i.RIGHT):
			col = 2
		layer.set_cell(c, 0, block + Vector2i(col, row))
