extends Area3D
class_name IslandCheckpoint

signal activated(checkpoint_id: String, spawn_position: Vector3)

@export var checkpoint_id := "checkpoint_01"

var is_active := false
var beacon_light: OmniLight3D
var ring_material: StandardMaterial3D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	_build_trigger()
	_build_beacon()
	body_entered.connect(_on_body_entered)


func activate(body: Node3D) -> bool:
	if is_active or not body.is_in_group("player"):
		return false
	is_active = true
	ring_material.albedo_color = Color("58d6c7")
	ring_material.emission_enabled = true
	ring_material.emission = Color("58d6c7")
	ring_material.emission_energy_multiplier = 0.9
	beacon_light.light_color = Color("72f1db")
	beacon_light.light_energy = 1.45
	activated.emit(checkpoint_id, global_position + Vector3(0, 1.15, 0))
	return true


func _on_body_entered(body: Node3D) -> void:
	activate(body)


func _build_trigger() -> void:
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 1.25
	shape.height = 2.4
	collision.shape = shape
	collision.position.y = 1.2
	add_child(collision)


func _build_beacon() -> void:
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.8
	base_mesh.bottom_radius = 1.0
	base_mesh.height = 0.28
	base.mesh = base_mesh
	base.position.y = 0.14
	base.material_override = _material(Color("305170"))
	add_child(base)

	var ring := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.58
	ring_mesh.outer_radius = 0.82
	ring.mesh = ring_mesh
	ring.position.y = 0.36
	ring_material = _material(Color("f2b84b"))
	ring.material_override = ring_material
	add_child(ring)

	var beam := MeshInstance3D.new()
	var beam_mesh := CylinderMesh.new()
	beam_mesh.top_radius = 0.09
	beam_mesh.bottom_radius = 0.22
	beam_mesh.height = 2.6
	beam.mesh = beam_mesh
	beam.position.y = 1.55
	var beam_material := _material(Color("66d8e075"))
	beam_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam_material.emission_enabled = true
	beam_material.emission = Color("58d6c7")
	beam_material.emission_energy_multiplier = 0.55
	beam.material_override = beam_material
	add_child(beam)

	beacon_light = OmniLight3D.new()
	beacon_light.position.y = 1.4
	beacon_light.omni_range = 5.5
	beacon_light.light_color = Color("f2b84b")
	beacon_light.light_energy = 0.8
	add_child(beacon_light)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	return material
