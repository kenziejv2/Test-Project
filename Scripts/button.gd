extends Area3D

signal state_changed(button: Node, is_pressed: bool)

enum ActivationMode { PRESENCE, WEIGHT_BASED }

@export var activation_mode: ActivationMode = ActivationMode.PRESENCE
@export var box_group_name: String = "target_box"
@export var allow_player: bool = false
@export var allow_boxes: bool = true

@export_group("Weight Settings (Weight Mode Only)")
@export var required_weight: float = 1.0
@export var player_weight: float = 1.0
@export var box_weight: float = 1.0

@export_group("Visuals")
@export var button_mesh: MeshInstance3D
@export var active_color: Color = Color(0.2, 1.0, 0.4)
@export var idle_color: Color = Color(1.0, 0.25, 0.25)

var is_pressed: bool = false
var _tracked_bodies: Dictionary = {} # body -> float weight (1.0 in PRESENCE mode)
var _material: StandardMaterial3D

func _ready() -> void:
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

	if button_mesh:
		if button_mesh.material_override is StandardMaterial3D:
			_material = button_mesh.material_override as StandardMaterial3D
		else:
			_material = StandardMaterial3D.new()
			button_mesh.material_override = _material
		_apply_visual_state(false)

func _on_body_entered(body: Node3D) -> void:
	if not _can_activate(body):
		return
	_tracked_bodies[body] = _get_body_weight(body)
	_recalculate_state()

func _on_body_exited(body: Node3D) -> void:
	if _tracked_bodies.erase(body):
		_recalculate_state()

func _can_activate(body: Node3D) -> bool:
	if allow_boxes and body.is_in_group(box_group_name):
		return true
	if allow_player and body is CharacterBody3D:
		return true
	return false

func _get_body_weight(body: Node3D) -> float:
	if activation_mode == ActivationMode.PRESENCE:
		return 1.0
	if body.is_in_group(box_group_name):
		return box_weight
	if body is CharacterBody3D:
		return player_weight
	return 0.0

func _recalculate_state() -> void:
	for key in _tracked_bodies.keys():
		if not is_instance_valid(key):
			_tracked_bodies.erase(key)

	var next_pressed := false
	match activation_mode:
		ActivationMode.PRESENCE:
			next_pressed = _tracked_bodies.size() > 0
		ActivationMode.WEIGHT_BASED:
			var total := 0.0
			for w in _tracked_bodies.values():
				total += float(w)
			next_pressed = total >= required_weight

	if next_pressed != is_pressed:
		is_pressed = next_pressed
		_apply_visual_state(is_pressed)
		state_changed.emit(self, is_pressed)

func _apply_visual_state(pressed: bool) -> void:
	if _material:
		_material.albedo_color = active_color if pressed else idle_color
