extends CharacterBody2D

@export var move_speed := 220.0
@export var gravity := 900.0
@export var jump_speed := 320.0
@export var jump_amount := 2

var _facing := 1.0
var _attacking := false
var _was_on_floor := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	collision_layer = 1
	collision_mask = 9
	sprite.sprite_frames.set_animation_loop("attaque", false)
	if not sprite.animation_finished.is_connected(_on_animation_finished):
		sprite.animation_finished.connect(_on_animation_finished)

func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		jump_amount = 2
	_was_on_floor = on_floor

	if not on_floor:
		velocity.y += gravity * delta

	var axis := Input.get_axis("gauche", "droite")
	if not _attacking:
		if axis:
			velocity.x = axis * move_speed
			_facing = axis
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed)
	sprite.flip_h = _facing < 0.0

	if on_floor and Input.is_action_just_pressed("saut"):
		jump_amount -= 1
		velocity.y = -jump_speed
	elif not on_floor and jump_amount > 0 and Input.is_action_just_pressed("saut"):
		jump_amount -= 1
		velocity.y = -jump_speed
	elif not on_floor and velocity.y < 0.0 and Input.is_action_just_released("saut"):
		velocity.y *= 0.45

	if not _attacking and Input.is_action_just_pressed("sword"):
		_attacking = true
		sprite.play("attaque")

	if not _attacking:
		var next := "run" if axis != 0.0 else "idle"
		if sprite.animation != next:
			sprite.play(next)

	move_and_slide()

func _on_animation_finished() -> void:
	if sprite.animation == "attaque":
		_attacking = false
