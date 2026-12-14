extends CharacterBody2D
class_name Slime
@export var health: int = 2

func _process(delta: float) -> void:
	if health <= 0:
		queue_free()
func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.is_in_group("Sword"):
		health -= 1

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		body.take_damage()
	
