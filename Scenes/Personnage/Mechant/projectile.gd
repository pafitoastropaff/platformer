extends Area2D

@export var speed: float = 200.0
@export var lifetime: float = 4.0

var direction: Vector2 = Vector2.LEFT

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	collision_layer = 0
	collision_mask = 9
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(lifetime).timeout.connect(queue_free)
	_orient()

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

# Le sprite de la boule de feu pointe vers la GAUCHE (la queue de flammes est à droite).
# direction.angle() suppose un sprite qui pointe vers la droite, donc on ajoute PI.
func _orient() -> void:
	rotation = direction.angle() + PI
	# après une rotation de 180°, le sprite serait à l'envers : on le retourne verticalement
	sprite.flip_v = direction.x > 0.0

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.take_damage()
	queue_free()
