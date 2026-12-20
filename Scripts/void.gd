extends Area3D

var start_transforms: Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	register_existing_body(get_tree().root)
	get_tree().node_added.connect(on_node_added)
	
func register_existing_body(node: Node) -> void:
	# Checking each nodes inside the main node
	on_node_added(node)
	for child in node.get_children():
		register_existing_body(child)

func on_node_added(node: Node) -> void:
	# To check if the added node is a PhysicsBody3D
	# but not StaticBody3D (they're static)
	if node is PhysicsBody3D and not node is StaticBody3D:
		save_spawn.call_deferred(node)

func save_spawn(body: PhysicsBody3D) -> void:
	# Add its starting point to the Dictionary
	if is_instance_valid(body):
		start_transforms[body] = body.global_transform

func _on_body_entered(body: Node3D) -> void:
	# If it's touching the area, then respawn it to its starting point
	if body in start_transforms:
		respawn_body.call_deferred(body)

func respawn_body(body: Node3D) -> void:
	if not is_instance_valid(body):
		pass
	
	# Here's the code to respawn objects to its starting point
	body.global_transform = start_transforms[body]
	
	# Reset the momentum of every object
	if body is RigidBody3D:
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
	else:
		body.velocity = Vector3.ZERO
