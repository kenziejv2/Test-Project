extends CharacterBody3D

@export var movement_speed := 5.0
@export var crouch_speed := 2.5
@export var standing_height := 1.8
@export var crouch_height := 1.5
@export var jump_power := 4.5
@export var mouse_senv := 0.003
@export var throw_str := 20.0
@export var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@export var label_pickup: Label

@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var cam: Camera3D = $Camera3D
@onready var ray_cast: RayCast3D = $Camera3D/RayCast3D
@onready var hold_node: Marker3D = $Camera3D/Marker3D

var held_object: RigidBody3D = null
var is_crouching := false
var standing_head_y: float
var crouching_head_y: float

func _ready() -> void:
	standing_head_y = cam.position.y
	var height_diff := standing_height - crouch_height
	crouching_head_y = standing_head_y - height_diff
	
	if label_pickup:
		label_pickup.visible = false
		label_pickup.text = "PRESS [F] TO PICK UP"
	
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_senv)
		cam.rotate_x(-event.relative.y * mouse_senv)
		cam.rotation.x = clamp(cam.rotation.x, deg_to_rad(-85), deg_to_rad(85))
	
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if event.is_action_pressed("interact"):
		if held_object:
			drop_obj(true)
		else:
			try_pickup_obj()

func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	# Crouch
	if not Input.is_action_pressed("crouch") and is_crouching and can_stand_up():
		is_crouching = false
	elif Input.is_action_pressed("crouch"):
		is_crouching = true
	upd_crouch_state(delta)
	
	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_power
	
	# Movement
	var curr_speed := crouch_speed if is_crouching else movement_speed
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var dir := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if dir:
		velocity.x = dir.x * curr_speed
		velocity.z = dir.z * curr_speed
	else:
		velocity.x = move_toward(velocity.x, 0, curr_speed)
		velocity.z = move_toward(velocity.z, 0, curr_speed)
	
	move_and_slide()

	# Box Collision
	for i in get_slide_collision_count():
		var collision := get_slide_collision(i)
		var collider := collision.get_collider()
	
		if collider is RigidBody3D:
			var push_dir := -collision.get_normal()
			collider.apply_impulse(push_dir * 3.0, collision.get_position() - collider.global_position)

	# Picking Object
	if held_object and is_instance_valid(held_object):
		if label_pickup:
			label_pickup.visible = true
			label_pickup.text = "PRESS [F] TO THROW"
		
		var target_pos := hold_node.global_position
		var current_pos := held_object.global_position
		held_object.linear_velocity = (target_pos - current_pos) * 15.0
	else:
		held_object = null
		if label_pickup:
			if ray_cast.is_colliding() and ray_cast.get_collider() is RigidBody3D:
				label_pickup.visible = true
				label_pickup.text = "PRESS [F] TO PICK UP"
			else:
				label_pickup.visible = false

func drop_obj(throw: bool = false) -> void:
	if held_object and is_instance_valid(held_object):
		held_object.gravity_scale = 1.0
		if throw:
			var throw_dir := -cam.global_transform.basis.z
			held_object.apply_impulse(throw_dir * throw_str)
	held_object = null

func try_pickup_obj() -> void:
	if ray_cast.is_colliding():
		var collider := ray_cast.get_collider()
		if collider is RigidBody3D:
			held_object = collider
			held_object.freeze = false
			held_object.gravity_scale = 0.0

func can_stand_up() -> bool:
	var space_state := get_world_3d().direct_space_state
	var check_dist := standing_height - crouch_height
	var from := global_position + Vector3(0, crouch_height * 0.5, 0)
	var to := from + Vector3(0, check_dist, 0)
	
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [self]
	var hit := space_state.intersect_ray(query)
	return hit.is_empty()

func upd_crouch_state(delta: float) -> void:
	var target_height := crouch_height if is_crouching else standing_height
	var target_head_y := crouching_head_y if is_crouching else standing_head_y
	
	if collision_shape.shape is CapsuleShape3D:
		var capsule := collision_shape.shape as CapsuleShape3D
		capsule.height = lerp(capsule.height, target_height, 15.0 * delta)
	
	cam.position.y = lerp(cam.position.y, target_head_y, 15.0 * delta)

func reset_for_respawn(target_transform: Transform3D) -> void:
	# Release any held box so it stops tugging or floating
	if held_object and is_instance_valid(held_object):
		held_object.gravity_scale = 1.0
	held_object = null
	
	# Reset crouch, head height, and velocity
	is_crouching = false
	velocity = Vector3.ZERO
	if collision_shape and collision_shape.shape is CapsuleShape3D:
		(collision_shape.shape as CapsuleShape3D).height = standing_height
	if cam:
		cam.position.y = standing_head_y
	
	# Apply normalized basis
	var clean_basis := target_transform.basis.orthonormalized()
	global_transform = Transform3D(clean_basis, target_transform.origin)
