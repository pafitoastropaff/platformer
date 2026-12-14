extends PathFollow2D
class_name Path


@export var speed: float = 0.1


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	progress_ratio += speed * delta 
