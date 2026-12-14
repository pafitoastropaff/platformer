extends CharacterBody2D

@export_category("Mouvement variable")
@export var move_speed = 250.0
@export var deceleration = 0.1
@export var gravity = 500.0
var mouvements := 0.0

@export_category("Jump Variable")
@export var jump_speed = 190.0
@export var  acceleration = 290.0
@export var jump_amount = 2

var _was_on_floor := false


func _physics_process(delta: float) -> void:
	velocity.y += gravity * delta

	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		jump_amount = 2
	_was_on_floor = on_floor

	horizontal_movement()
	jump_logic()
	set_animation()
	flip()
	move_and_slide()

func horizontal_movement():
	mouvements = Input.get_axis("gauche", "droite")

	if mouvements:
		velocity.x = mouvements * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed * deceleration)

func set_animation():
	var next := "walk" if velocity.x != 0.0 else "default"
	if $AnimatedSprite2D.animation != next:
		$AnimatedSprite2D.play(next)

func flip():
	if mouvements > 0:
		$AnimatedSprite2D.flip_h = true
	if mouvements < 0:
		$AnimatedSprite2D.flip_h = false

func jump_logic():
	var impulse: float = lerp(jump_speed, acceleration, 0.5)
	if is_on_floor() and Input.is_action_just_pressed("saut"):
		jump_amount -= 1
		velocity.y -= impulse
	elif not is_on_floor() and jump_amount > 0 and Input.is_action_just_pressed("saut"):
		jump_amount -= 1
		velocity.y -= impulse
	if not is_on_floor() and velocity.y < 0.0 and Input.is_action_just_released("saut"):
		velocity.y *= 0.3
