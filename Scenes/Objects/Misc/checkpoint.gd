extends Area3D

signal checkpoint_activated(spawn_transform: Transform3D)

@export var spawn_point: Marker3D
@export var one_shot: bool = false

var _activated: bool = false

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func get_spawn_transform() -> Transform3D:
	if spawn_point:
		return spawn_point.global_transform
	return global_transform

func _on_body_entered(body: Node3D) -> void:
	if one_shot and _activated:
		return
	if body is CharacterBody3D:
		_activated = true
		checkpoint_activated.emit(get_spawn_transform())
