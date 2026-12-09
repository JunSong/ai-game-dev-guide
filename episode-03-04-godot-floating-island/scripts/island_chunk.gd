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
	_make_static_box("Ground", size, Vector3(0, -0.5, 0), ground_color, false)
	_make_island_layers(size, ground_color, cliff_color)
	for index in obstacles.size():
		_make_static_box(
			"Rock_%02d" % (index + 1),
			Vector3(1.25, 1.25, 1.25),
			obstacles[index] + Vector3(0, 0.72, 0),
			Color("777083"),
			false
		)
		_make_rock_visual(obstacles[index] + Vector3(0, 0.50, 0), 0.82, "RockArt_%02d" % (index + 1))


func _make_static_box(node_name: String, size: Vector3, at: Vector3, color: Color, visible_mesh := true) -> StaticBody3D:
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
	if visible_mesh:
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


func _make_island_layers(size: Vector3, ground_color: Color, cliff_color: Color) -> void:
	_make_scaled_cylinder("GrassTop", 1.0, 0.98, 0.48, Vector3(0, -0.24, 0), ground_color, Vector2(size.x * 0.5, size.z * 0.5), 12)
	_make_scaled_cylinder("WarmSoil", 0.97, 0.86, 0.72, Vector3(0, -0.82, 0), Color("bd7042"), Vector2(size.x * 0.5, size.z * 0.5), 12)
	_make_scaled_cylinder("RockCliff", 0.84, 0.48, 2.9, Vector3(0, -2.62, 0), cliff_color, Vector2(size.x * 0.5, size.z * 0.5), 10)
	_make_rock_visual(Vector3(-size.x * 0.22, -3.45, size.z * 0.22), 0.46, "FloatingRockA")
	_make_rock_visual(Vector3(size.x * 0.28, -3.55, -size.z * 0.18), 0.34, "FloatingRockB")


func _make_scaled_cylinder(node_name: String, top_radius: float, bottom_radius: float, height: float, at: Vector3, color: Color, footprint: Vector2, segments: int) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	instance.mesh = mesh
	instance.position = at
	instance.scale = Vector3(footprint.x, 1.0, footprint.y)
	instance.material_override = _material(color)
	add_child(instance)
	return instance


func _make_rock_visual(at: Vector3, scale_value: float, node_name: String) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	for data in [
		[Vector3.ZERO, Vector3(1.0, 0.72, 0.86), Color("70687d")],
		[Vector3(scale_value * 0.5, 0, -scale_value * 0.16), Vector3(0.54, 0.48, 0.62), Color("91879d")],
	]:
		var instance := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = scale_value
		mesh.height = scale_value * 2.0
		mesh.radial_segments = 7
		mesh.rings = 4
		instance.mesh = mesh
		instance.position = data[0]
		instance.scale = data[1]
		instance.material_override = _material(data[2])
		root.add_child(instance)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	material.metallic = 0.0
	return material
