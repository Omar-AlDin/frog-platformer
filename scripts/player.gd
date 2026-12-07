class_name Player
extends CharacterBody2D

const SPEED := 160.0
const JUMP_VELOCITY := -310.0
const DASH_SPEED := 380.0
const WALL_SLIDE_SPEED := 45.0
const WALL_JUMP_PUSH := 200.0
const DEATH_DELAY := 0.6
const DEFAULT_FALL_LIMIT := 400.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var jumps_left := 2
var can_dash := true
var is_dashing := false
var is_dead := false
var fall_limit := DEFAULT_FALL_LIMIT

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var dash_timer: Timer = $DashTimer
@onready var camera: Camera2D = $Camera2D

func _ready() -> void:
	up_direction = Vector2.UP                  # (0, -1)
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	dash_timer.wait_time = 0.18
	dash_timer.one_shot = true
	dash_timer.timeout.connect(_on_dash_timeout)
	var stage := owner as Stage
	if stage:
		fall_limit = stage.fall_limit
		_apply_camera_limits(stage.camera_limits)
		if GameManager.has_checkpoint(stage.scene_file_path):
			global_position = GameManager.checkpoint_position
			camera.reset_smoothing()

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if is_dashing:
		move_and_slide()
		return

	var direction := Input.get_axis("move_left", "move_right")
	var grounded := is_on_floor()

	if grounded:
		jumps_left = 2
		can_dash = true

	# Always apply gravity so move_and_slide() maintains continuous floor contact
	if is_on_wall_only() and direction != 0 and velocity.y > 0:
		velocity.y = min(velocity.y + gravity * delta, WALL_SLIDE_SPEED)
	else:
		velocity.y += gravity * delta

	# Jump / Double Jump / Wall Jump
	if Input.is_action_just_pressed("jump"):
		if grounded:
			velocity.y = JUMP_VELOCITY
			jumps_left = 1
			AudioManager.play_sfx(&"jump", 0.05)
		elif is_on_wall_only() and direction != 0:
			velocity.y = JUMP_VELOCITY
			velocity.x = get_wall_normal().x * WALL_JUMP_PUSH
			jumps_left = 1
			can_dash = true
			sprite.flip_h = velocity.x < 0
			AudioManager.play_sfx(&"wall_jump", 0.05)
		elif jumps_left > 0:
			velocity.y = JUMP_VELOCITY
			jumps_left -= 1
			AudioManager.play_sfx(&"double_jump", 0.05)

	# Horizontal movement
	if direction != 0:
		velocity.x = direction * SPEED
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Dash
	if Input.is_action_just_pressed("dash") and can_dash:
		is_dashing = true
		can_dash = false
		var facing := -1.0 if sprite.flip_h else 1.0
		velocity = Vector2(facing * DASH_SPEED, 0)
		dash_timer.start()
		AudioManager.play_sfx(&"dash")

	move_and_slide()
	_update_animation(direction)
	if global_position.y > fall_limit:
		die()

func die() -> void:
	if is_dead:
		return
	is_dead = true
	GameManager.register_death()
	AudioManager.play_sfx(&"hit")
	is_dashing = false
	dash_timer.stop()
	velocity = Vector2.ZERO
	sprite.play("hit")
	await get_tree().create_timer(DEATH_DELAY).timeout
	get_tree().reload_current_scene()

## Launches the player upward (trampolines) and refills air moves.
func bounce(strength: float) -> void:
	if is_dead:
		return
	is_dashing = false
	dash_timer.stop()
	velocity.y = -strength
	jumps_left = 1
	can_dash = true

func _apply_camera_limits(limits: Rect2i) -> void:
	camera.limit_left = limits.position.x
	camera.limit_top = limits.position.y
	camera.limit_right = limits.end.x
	camera.limit_bottom = limits.end.y
	camera.reset_smoothing()

func _on_dash_timeout() -> void:
	is_dashing = false
	velocity.x = 0

func _update_animation(direction: float) -> void:
	if is_on_wall_only() and direction != 0 and not is_on_floor():
		sprite.play("wall_slide")
	elif not is_on_floor():
		if velocity.y < 0:
			sprite.play("double_jump" if jumps_left == 0 else "jump")
		else:
			sprite.play("fall")
	elif direction != 0:
		sprite.play("run")
	else:
		sprite.play("idle")
