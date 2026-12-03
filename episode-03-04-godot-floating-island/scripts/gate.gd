extends StaticBody3D
class_name IslandGate

signal opened

var is_open := false
var gate_collision: CollisionShape3D
var visual_root: Node3D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_build_gate()


func try_open(has_key: bool) -> bool:
	if is_open or not has_key:
		return false
	is_open = true
	gate_collision.set_deferred("disabled", true)
	visual_root.position.y = 3.2
	opened.emit()
	return true


func _build_gate() -> void:
	gate_collision = CollisionShape3D.new()
	gate_collision.name = "CollisionShape3D"
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.65, 3.2, 4.0)
	gate_collision.shape = shape
	gate_collision.position.y = 1.6
	add_child(gate_collision)

	visual_root = Node3D.new()
	visual_root.name = "VisualRoot"
	add_child(visual_root)
	_make_box("LeftPost", Vector3(0.55, 3.6, 0.55), Vector3(0, 1.8, -1.85), Color("375b76"))
	_make_box("RightPost", Vector3(0.55, 3.6, 0.55), Vector3(0, 1.8, 1.85), Color("375b76"))
	_make_box("GateBars", Vector3(0.36, 2.8, 3.25), Vector3(0, 1.4, 0), Color("d45b3f"))
	_make_box("Lock", Vector3(0.5, 0.58, 0.72), Vector3(-0.25, 1.55, 0), Color("f4c45b"))


func _make_box(node_name: String, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	mesh_instance.material_override = material
	visual_root.add_child(mesh_instance)
