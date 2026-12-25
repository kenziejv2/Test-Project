extends Area3D

@export var checkpoint_manager: Node
@export var player: CharacterBody3D

var start_transforms: Dictionary = {}

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	register_existing_body(get_tree().root)
	if not get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.connect(_on_node_added)

func register_existing_body(node: Node) -> void:
	_on_node_added(node)
	for child in node.get_children():
		register_existing_body(child)

func _on_node_added(node: Node) -> void:
	if node is PhysicsBody3D and not (node is StaticBody3D):
		_save_spawn.call_deferred(node)

func _save_spawn(body: PhysicsBody3D) -> void:
	if is_instance_valid(body):
		start_transforms[body] = body.global_transform

func _on_body_entered(body: Node3D) -> void:
	if body in start_transforms:
		_respawn_body.call_deferred(body)

func _get_respawn_transform(body: Node3D) -> Transform3D:
	if player and body == player and checkpoint_manager and checkpoint_manager.has_method("get_active_spawn_transform"):
		var cp_transform: Variant = checkpoint_manager.call("get_active_spawn_transform")
		if cp_transform is Transform3D:
			return cp_transform
	return start_transforms[body]

func _respawn_body(body: Node3D) -> void:
	if not is_instance_valid(body) or not (body in start_transforms):
		return

	var target_transform := _get_respawn_transform(body)

	if body is RigidBody3D:
		var rigid := body as RigidBody3D
		rigid.global_transform = target_transform
		rigid.linear_velocity = Vector3.ZERO
		rigid.angular_velocity = Vector3.ZERO
	elif body is CharacterBody3D:
		if body.has_method("reset_for_respawn"):
			body.call("reset_for_respawn", target_transform)
		else:
			body.velocity = Vector3.ZERO
			body.global_transform = target_transform
