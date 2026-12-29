extends Node

enum DoorMode { HIDE_AND_DISABLE, SLIDE_OFFSET }

@export var required_buttons: Array[Area3D] = []
@export var target_door: Node3D
@export var require_continuous_hold: bool = true
@export var min_active_buttons: int = 0 # 0 = all buttons in required_buttons

@export_group("Door Behavior")
@export var door_mode: DoorMode = DoorMode.HIDE_AND_DISABLE
@export var open_offset: Vector3 = Vector3(0, 3.0, 0)
@export var invert_logic: bool = false # true = door opens when NOT satisfied

var _is_open: bool = false
var _closed_position: Vector3

func _ready() -> void:
	if target_door:
		_closed_position = target_door.position

	for button in required_buttons:
		if button and button.has_signal("state_changed"):
			button.state_changed.connect(_on_button_state_changed)

	_evaluate_gate(true)

func _on_button_state_changed(_button: Node, _is_pressed: bool) -> void:
	_evaluate_gate(false)

func _evaluate_gate(force_apply: bool) -> void:
	if required_buttons.is_empty():
		_apply_door_state(false, force_apply)
		return

	var active_count := 0
	var valid_count := 0
	for button in required_buttons:
		if button != null:
			valid_count += 1
			if bool(button.get("is_pressed")):
				active_count += 1

	var target_needed: int = valid_count if min_active_buttons <= 0 else min(min_active_buttons, valid_count)
	var condition_met := active_count >= target_needed
	var should_open := (not condition_met) if invert_logic else condition_met

	if should_open:
		_apply_door_state(true, force_apply)
	elif require_continuous_hold:
		_apply_door_state(false, force_apply)

func _apply_door_state(open: bool, force: bool) -> void:
	if not force and open == _is_open:
		return
	_is_open = open

	if not target_door:
		return

	match door_mode:
		DoorMode.HIDE_AND_DISABLE:
			target_door.visible = not open
			var shape := _find_collision_shape(target_door)
			if shape:
				shape.set_deferred("disabled", open)
		DoorMode.SLIDE_OFFSET:
			target_door.position = (_closed_position + open_offset) if open else _closed_position

func _find_collision_shape(node: Node) -> CollisionShape3D:
	if node is CollisionShape3D:
		return node as CollisionShape3D
	for child in node.get_children():
		var found := _find_collision_shape(child)
		if found:
			return found
	return null
