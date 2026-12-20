extends RigidBody3D

@onready var box_mesh: MeshInstance3D = $Mesh
@onready var weight_label: Label3D = $WeightLabel

@export_group("Box Color")
@export_range(0.0, 1.0) var red: float = 1.0
@export_range(0.0, 1.0) var green: float = 1.0
@export_range(0.0, 1.0) var blue: float = 1.0

func _ready() -> void:
	update_color()
	update_weight()

func update_color() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(red, green, blue)
	box_mesh.material_override = material

func update_weight() -> void:
	weight_label.text = str(mass) + " kg"
