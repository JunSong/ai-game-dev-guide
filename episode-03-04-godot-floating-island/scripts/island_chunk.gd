extends Node3D
class_name IslandChunk

var chunk_id := ""
var floor_size := Vector3.ZERO


func configure(
	identifier: String,
	at: Vector3,
	size: Vector3,
	ground_color: Color,
	cliff_color: Color,
	obstacles: Array[Vector3] = []
) -> void:
	chunk_id = identifier
	name = "IslandChunk_%s" % identifier
	position = at
	floor_size = size
	add_to_group("episode_08_chunk")
	_make_static_box("Ground", size, Vector3(0, -0.5, 0), ground_color)
	_make_mesh_box("Cliff", Vector3(size.x - 0.7, 3.0, size.z - 0.7), Vector3(0, -2.45, 0), cliff_color)
	for index in obstacles.size():
		_make_static_box(
			"Rock_%02d" % (index + 1),
			Vector3(1.35, 1.45, 1.35),
			obstacles[index] + Vector3(0, 0.72, 0),
			Color("87879d")
		)


func _make_static_box(node_name: String, size: Vector3, at: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = at
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	_make_mesh_box("Mesh", size, Vector3.ZERO, color, body)
	add_child(body)
	return body


func _make_mesh_box(
	node_name: String,
	size: Vector3,
	at: Vector3,
	color: Color,
	parent: Node3D = null
) -> MeshInstance3D:
	var target_parent: Node3D = self if parent == null else parent
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.84
	mesh_instance.material_override = material
	target_parent.add_child(mesh_instance)
	return mesh_instance
