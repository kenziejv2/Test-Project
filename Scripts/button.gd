extends Area3D

@export var connected: StaticBody3D

var is_open := false

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("target_box") and not is_open:
		print("open")
		is_open = true
		set_door_state(is_open)

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("target_box") and is_open:
		print("box left, close")
		is_open = false
		set_door_state(is_open)

func set_door_state(open: bool) -> void:
	if connected:
		connected.visible = not open
		connected.get_node("CollisionShape3D").set_deferred("disabled", open)
