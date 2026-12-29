extends Area3D

func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		get_tree().call_deferred("change_scene_to_file", "res://Scenes/level3-5.tscn")
