extends Control

func _ready() -> void:
	$VBoxContainer/Start.pressed.connect(_on_start_pressed)
	$VBoxContainer/Quit.pressed.connect(_on_quit_pressed)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Niveau/tutoriel.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
