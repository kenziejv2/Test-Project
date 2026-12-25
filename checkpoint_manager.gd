extends Node

@export var player: CharacterBody3D
@export var checkpoints: Array[Area3D] = []
@export var reset_trigger: Area3D
@export var initial_spawn: Marker3D

var _active_transform: Transform3D

func _ready() -> void:
	if initial_spawn:
		_active_transform = initial_spawn.global_transform
	elif player:
		_active_transform = player.global_transform
	
	for cp in checkpoints:
		if cp and cp.has_signal("checkpoint_activated"):
			if not cp.checkpoint_activated.is_connected(_on_checkpoint_activated):
				cp.checkpoint_activated.connect(_on_checkpoint_activated)
	
	if reset_trigger and not reset_trigger.body_entered.is_connected(_on_reset_triggered):
		reset_trigger.body_entered.connect(_on_reset_triggered)

func get_active_spawn_transform() -> Transform3D:
	return _active_transform

func set_active_spawn_transform(new_transform: Transform3D) -> void:
	_active_transform = new_transform

func _on_checkpoint_activated(spawn_transform: Transform3D) -> void:
	_active_transform = spawn_transform

func _on_reset_triggered(body: Node3D) -> void:
	if player and body == player:
		respawn_player()

func respawn_player() -> void:
	if not player or not is_instance_valid(player):
		return
	if player.has_method("reset_for_respawn"):
		player.call("reset_for_respawn", _active_transform)
	else:
		player.velocity = Vector3.ZERO
		player.global_transform = _active_transform
