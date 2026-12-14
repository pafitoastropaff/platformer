extends CharacterBody2D
class_name Player
@export_category("Mouvement variable")
@export var move_speed = 250.0
@export var deceleration = 0.1
@export var gravity = 500.0
var mouvements := 0.0

@export_category("Jump Variable")
@export var jump_speed = 250.0
@export var  acceleration = 300.0
@export var jump_amount = 2

@export_category("Wall Jump")
@export var wall_slide = 50.0
@onready var raycast_left: RayCast2D = $RayCast/Raycast_left
@onready var raycast_right: RayCast2D = $RayCast/Raycast_right
@export var wall_x_force = 300
@export var wall_y_force = -300
var is_wall_jumping = false

@export_category("Dash Variable")
@export var dash_speed = 600.0
@export var facing_right = true
@export var dash_gravity = 0
@export var dash_number = 1
var dash_key = 0
var is_dashing = false

@export_category("Sword Variable")
@export var is_attacking: bool = false

@export_category("Vie Variable")
@export var vie: int = 5
@export var invincibility_time: float = 1.0
var is_invincible: bool = false

var _was_on_floor := false
var _hurt_lock := 0.0
var _dead := false

func _ready() -> void:
	add_to_group("Player")
	collision_layer = 1
	collision_mask = 9
	$Area2D/SwordCollision.disabled = true

func _physics_process(delta: float) -> void:
	if _dead:
		return
	if _hurt_lock > 0.0:
		_hurt_lock -= delta

	var on_floor := is_on_floor()
	if on_floor and not _was_on_floor:
		jump_amount = 2
		dash_number = 1
	_was_on_floor = on_floor

	if is_dashing == false:
		velocity.y += gravity * delta
	elif is_dashing == true:
		velocity.y = dash_gravity

	wall_logic()
	horizontal_movement()
	jump()
	set_animation()
	flip()
	move_and_slide()

func _input(_event: InputEvent) -> void:
	if _dead or is_attacking or _hurt_lock > 0.0:
		return
	if Input.is_action_just_pressed("sword"):
		is_attacking = true

func horizontal_movement():
	if is_wall_jumping == false and is_dashing == false:
		mouvements = Input.get_axis("gauche", "droite")

		if mouvements:
			velocity.x = mouvements * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed * deceleration)
	if not is_wall_jumping and Input.is_action_just_pressed("dash") and dash_key == 0 and dash_number >= 1:
		dash_number -= 1
		dash_key = 1
		dash()

func set_animation():
	if _dead:
		return
	if is_attacking:
		_play("Attack")
		return
	if _hurt_lock > 0.0:
		_play("hurt")
		return
	if is_dashing:
		_play("dash")
	elif is_on_wall_only():
		_play("fell")
	elif velocity.y < 0.0:
		_play("jump")
	elif velocity.y > 20.0:
		_play("fell")
	elif velocity.x != 0.0:
		_play("walk")
	else:
		_play("idle")

func _play(anim_name: String) -> void:
	if $AnimationPlayer.current_animation != anim_name:
		$AnimationPlayer.play(anim_name)

func flip():
	if velocity.x > 0.0:
		$Sprite2D.scale.x = 1
		$Area2D/SwordCollision.position.x = 15
		facing_right = true

	if velocity.x < 0:
		$Sprite2D.scale.x = -1
		$Area2D/SwordCollision.position.x = -15
		facing_right = false

func jump():
	if is_wall_jumping:
		return
	var impulse: float = lerp(jump_speed, acceleration, 0.1)
	if is_on_floor():
		if Input.is_action_just_pressed("saut"):
			jump_amount -= 1
			velocity.y -= impulse
	elif jump_amount > 0 and Input.is_action_just_pressed("saut"):
		jump_amount -= 1
		velocity.y -= impulse
	if not is_on_floor() and velocity.y < 0.0 and Input.is_action_just_released("saut"):
		velocity.y *= 0.3

func wall_logic():
	if is_on_wall_only():
		velocity.y = 15
		if Input.is_action_just_pressed("saut"):
			if raycast_left.is_colliding():
				velocity = Vector2(wall_x_force, wall_y_force)
				wall_jumping()
			elif raycast_right.is_colliding():
				velocity = Vector2(-wall_x_force, wall_y_force)
				wall_jumping()

func wall_jumping():
	is_wall_jumping = true
	await get_tree().create_timer(0.12).timeout
	is_wall_jumping = false

func dash():
	if dash_key == 1:
		is_dashing = true
	else:
		is_dashing = false

	if facing_right:
		velocity.x = dash_speed
		fash_started()
	if !facing_right:
		velocity.x = -dash_speed
		fash_started()

func fash_started():
	if is_dashing == true:
		dash_key = 1
		await get_tree().create_timer(0.3).timeout
		is_dashing = false
		dash_key = 0
	else:
		return

func reset_states():
	is_attacking = false
	$Area2D/SwordCollision.disabled = true

func take_damage():
	if _dead or is_invincible:
		return
	vie -= 1
	is_invincible = true
	is_attacking = false
	$Area2D/SwordCollision.disabled = true
	if vie <= 0:
		_dead = true
		_play("die")
		set_physics_process(false)
		await get_tree().create_timer(1.0).timeout
		if is_inside_tree():
			get_tree().reload_current_scene()
		return
	_hurt_lock = 0.25
	_play("hurt")
	modulate.a = 0.45
	await get_tree().create_timer(invincibility_time).timeout
	if is_inside_tree() and not _dead:
		is_invincible = false
		modulate.a = 1.0
