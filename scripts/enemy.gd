extends Node2D
## Walking enemy: patrols left and right, turning at walls and ledges.
## Touching it kills the player; landing on its head defeats it.

const STOMP_BOUNCE := 260.0
## How far above the enemy's centre the player's centre must be to count as a stomp.
const STOMP_MARGIN := 6.0

@export var speed := 40.0
## 1 walks right first, -1 walks left first.
@export_range(-1, 1, 2) var direction := 1

var is_dead := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var wall_check: RayCast2D = $WallCheck
@onready var floor_check: RayCast2D = $FloorCheck

func _ready() -> void:
	sprite.play("run")
	hitbox.body_entered.connect(_on_body_entered)
	_face(direction)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if _hits_terrain(wall_check) or not _hits_terrain(floor_check):
		_face(-direction)
	position.x += direction * speed * delta

func _face(dir: int) -> void:
	direction = dir
	sprite.flip_h = dir < 0
	wall_check.target_position.x = absf(wall_check.target_position.x) * dir
	floor_check.position.x = absf(floor_check.position.x) * dir
	wall_check.force_raycast_update()
	floor_check.force_raycast_update()

## Only terrain counts, so the player or a platform never turns the enemy around.
func _hits_terrain(ray: RayCast2D) -> bool:
	return ray.is_colliding() and ray.get_collider() is TileMapLayer

func _on_body_entered(body: Node2D) -> void:
	if is_dead or not body.is_in_group("player"):
		return
	var player := body as Player
	if player.velocity.y > 0.0 and player.global_position.y < global_position.y - STOMP_MARGIN:
		player.bounce(STOMP_BOUNCE)
		_defeat()
	else:
		player.die()

func _defeat() -> void:
	is_dead = true
	hitbox.set_deferred("monitoring", false)
	AudioManager.play_sfx(&"stomp")
	sprite.play("hit")
	await sprite.animation_finished
	queue_free()
