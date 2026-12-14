extends Node3D

@export var connected_door: StaticBody3D
@export var open_when_blocked: bool = false

@onready var raycast: RayCast3D = $RayCast3D
@onready var beam_mesh: MeshInstance3D = $BeamMesh

var _beam_active: bool = false

func _physics_process(_delta: float) -> void:
	raycast.force_raycast_update()

	var max_length := raycast.target_position.length()
	var current_length := max_length
	var blocked := false

	if raycast.is_colliding():
		var collider := raycast.get_collider()
		var is_floor_or_door: bool = collider != null and collider.name == "Floor" or collider.is_in_group("doors")
		
		if not is_floor_or_door:
			var hit_point := raycast.get_collision_point()
			current_length = global_position.distance_to(hit_point)
			blocked = true
			print("Laser hit: ", raycast.get_collider().name)

	_update_beam_visual(current_length)

	var should_open := blocked if open_when_blocked else not blocked
	if should_open != _beam_active:
		_beam_active = should_open
		print("Door open state -> ", _beam_active)
		_set_door_state(_beam_active)

func _update_beam_visual(length: float) -> void:
	if not beam_mesh:
		return
	var dir := raycast.target_position.normalized()
	beam_mesh.position = dir * (length * 0.5)
	
	var s := beam_mesh.scale
	s.y = length
	beam_mesh.scale = s

func _set_door_state(open: bool) -> void:
	if not connected_door:
		return
	connected_door.visible = not open
	var shape := connected_door.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if shape:
		shape.set_deferred("disabled", open)
