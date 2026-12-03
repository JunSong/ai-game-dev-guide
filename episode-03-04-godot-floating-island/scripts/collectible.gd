extends Area3D
class_name IslandCollectible

signal collected(kind: String, amount: int)

@export_enum("coin", "key") var kind := "coin"
@export var amount := 1

var is_collected := false
var base_height := 0.0
var elapsed := 0.0


func setup(item_kind: String, at: Vector3, item_amount := 1) -> void:
	kind = item_kind
	amount = item_amount
	position = at


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	monitoring = true
	base_height = position.y
	_build_collision()
	_build_visual()
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if is_collected:
		return
	elapsed += delta
	rotation.y += delta * 1.8
	position.y = base_height + sin(elapsed * 2.6) * 0.12


func collect(body: Node3D) -> bool:
	if is_collected or body == null or not body.is_in_group("player"):
		return false
	is_collected = true
	monitoring = false
	visible = false
	collected.emit(kind, amount)
	return true


func _on_body_entered(body: Node3D) -> void:
	collect(body)


func _build_collision() -> void:
	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var shape := SphereShape3D.new()
	shape.radius = 0.65
	collision.shape = shape
	add_child(collision)


func _build_visual() -> void:
	var root := Node3D.new()
	root.name = "VisualRoot"
	add_child(root)
	if kind == "key":
		_make_box(root, "KeyStem", Vector3(0.16, 0.16, 0.95), Vector3(0, 0, 0), Color("f4c45b"))
		_make_box(root, "KeyToothA", Vector3(0.28, 0.16, 0.18), Vector3(0.18, 0, 0.28), Color("f4c45b"))
		_make_box(root, "KeyToothB", Vector3(0.24, 0.16, 0.18), Vector3(0.15, 0, 0.48), Color("f4c45b"))
		var ring := TorusMesh.new()
		ring.inner_radius = 0.18
		ring.outer_radius = 0.34
		ring.rings = 12
		ring.ring_segments = 8
		var ring_mesh := MeshInstance3D.new()
		ring_mesh.name = "KeyRing"
		ring_mesh.mesh = ring
		ring_mesh.position.z = -0.48
		ring_mesh.rotation_degrees.x = 90
		ring_mesh.material_override = _material(Color("f4c45b"))
		root.add_child(ring_mesh)
	else:
		var coin := MeshInstance3D.new()
		coin.name = "Coin"
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.38
		cylinder.bottom_radius = 0.38
		cylinder.height = 0.12
		cylinder.radial_segments = 12
		coin.mesh = cylinder
		coin.rotation_degrees.z = 90
		coin.material_override = _material(Color("f7c843"))
		root.add_child(coin)


func _make_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	mesh_instance.material_override = _material(color)
	parent.add_child(mesh_instance)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.45
	material.roughness = 0.35
	return material
