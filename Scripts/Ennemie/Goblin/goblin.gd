extends CharacterBody2D

@export var speed: float = 100.0
@export var gravity: float = 800.0
@export var health: int = 3

@onready var sprite: Sprite2D = $Sprite2D
@onready var visuals: Node2D = $Node2D
@onready var ground_detector: RayCast2D = $Node2D/Ground
@onready var wall_detector: RayCast2D = $Node2D/Wall
@onready var hitbox: Area2D = $Hitbox     # INFLIGE des dégâts au joueur (détecte le joueur)
@onready var hurtbox: Area2D = $Hurtbox   # REÇOIT des dégâts de l'épée (détecte l'épée)

var direction: int = 1
var _turn_cooldown := 0.0

func _ready() -> void:
	collision_layer = 4
	collision_mask = 8
	ground_detector.collision_mask = 8
	wall_detector.collision_mask = 8
	_update_facing()
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)

func _physics_process(delta: float) -> void:
	if _turn_cooldown > 0.0:
		_turn_cooldown -= delta
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0
		if _turn_cooldown <= 0.0 and (wall_detector.is_colliding() or not ground_detector.is_colliding()):
			_turn()
			_turn_cooldown = 0.25

	velocity.x = direction * speed
	move_and_slide()
	_check_player_contact()

# --- Goblin -> Joueur ---
# Tant que le joueur touche le gobelin, on appelle take_damage() sur le joueur.
# C'est le joueur qui gère son invincibilité (voir grim_soul.gd).
func _check_player_contact() -> void:
	for body in hitbox.get_overlapping_bodies():
		if body is Player:
			body.take_damage()

# --- Joueur -> Goblin ---
func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Sword"):
		take_damage()

func take_damage() -> void:
	health -= 1
	# flash rouge pour voir qu'on a touché
	sprite.modulate = Color(1, 0.4, 0.4)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.2)
	if health <= 0:
		queue_free()

func _turn() -> void:
	direction *= -1
	_update_facing()
	ground_detector.force_raycast_update()
	wall_detector.force_raycast_update()

func _update_facing() -> void:
	sprite.flip_h = direction > 0
	visuals.scale.x = direction
