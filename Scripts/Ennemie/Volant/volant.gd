extends CharacterBody2D
class_name Volant

@export var health: int = 2
@export var detection_range: float = 400.0
@export var fire_cooldown: float = 2.0
@export var move_speed: float = 60.0       
@export var keep_distance: float = 220.0

# Chargé directement dans le code : plus aucun risque que l'inspecteur ou un merge le vide.
const PROJECTILE := preload("res://Scenes/Personnage/Mechant/projectile.tscn")

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $anim
@onready var hitbox: Area2D = $Hitbox
@onready var shoot_timer: Timer = $ShootTimer
@onready var muzzle: Marker2D = $Muzzle

var player: Node2D = null
var time := 0.0
var warned := false

func _ready() -> void:

	collision_layer = 4
	collision_mask = 0
	hitbox.collision_layer = 4
	hitbox.collision_mask = 2
	hitbox.area_entered.connect(_on_hitbox_area_entered)

	shoot_timer.wait_time = fire_cooldown
	shoot_timer.timeout.connect(_on_shoot_timer_timeout)
	shoot_timer.start()
	anim.play("move")

func _physics_process(delta: float) -> void:
	if player == null:
		player = _find_player()

	time += delta
	var vx := 0.0

	if player != null:
		var dist := global_position.distance_to(player.global_position)
		var dir_x := signf(player.global_position.x - global_position.x)
		if dist <= detection_range * 1.5:
			if dist > keep_distance:
				vx = dir_x * move_speed
			elif dist < keep_distance * 0.6:
				vx = -dir_x * move_speed

		var face_right := player.global_position.x > global_position.x
		sprite.flip_h = face_right
		muzzle.position.x = 10.0 if face_right else -10.0

	velocity = Vector2(vx, sin(time * 3.0) * 30.0)
	move_and_slide()


func _find_player() -> Node2D:
	var found := get_tree().get_first_node_in_group("Player")
	if found:
		return found
	for n in get_tree().root.find_children("*", "CharacterBody2D", true, false):
		if n is Player:
			return n
	if not warned and time > 1.0:
		warned = true
		push_warning("Volant : joueur introuvable (pas de noeud Player dans la scène ?)")
	return null

func _on_shoot_timer_timeout() -> void:
	if player == null:
		return
	if global_position.distance_to(player.global_position) > detection_range:
		return
	var p = PROJECTILE.instantiate()
	p.direction = (player.global_position - muzzle.global_position).normalized()  # AVANT add_child
	get_tree().current_scene.add_child(p)
	p.global_position = muzzle.global_position

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Sword"):
		health -= 1
		if health <= 0:
			queue_free()
