extends CharacterBody3D
class_name TutorialPlayer

signal health_changed(current_health: int, maximum_health: int)
signal attack_started(hit_count: int)
signal died

@export var move_speed := 6.0
@export var acceleration := 22.0
@export var jump_velocity := 8.0
@export var max_health := 3
@export var attack_damage := 1
@export var attack_cooldown := 0.45
@export var invulnerability_duration := 1.0
@export var combat_enabled := true

var spawn_position := Vector3.ZERO
var health := 3
var attack_cooldown_remaining := 0.0
var invulnerability_remaining := 0.0
var is_dead := false
var attack_area: Area3D


func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position
	health = max_health
	_build_collision()
	_build_character()
	_build_attack_area()
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	attack_cooldown_remaining = maxf(0.0, attack_cooldown_remaining - delta)
	invulnerability_remaining = maxf(0.0, invulnerability_remaining - delta)
	if Input.is_action_just_pressed("attack"):
		perform_attack()

	if not is_on_floor():
		velocity.y -= 18.0 * delta
	if is_dead:
		move_and_slide()
		return

	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input_vector.x, 0.0, input_vector.y)
	if direction.length_squared() > 0.01:
		direction = direction.normalized()
		velocity.x = move_toward(velocity.x, direction.x * move_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * move_speed, acceleration * delta)
		$VisualRoot.rotation.y = lerp_angle($VisualRoot.rotation.y, atan2(direction.x, direction.z), delta * 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	move_and_slide()
	if global_position.y < -8.0:
		reset_to_spawn()


func reset_to_spawn() -> void:
	global_position = spawn_position
	velocity = Vector3.ZERO


func perform_attack() -> int:
	if not combat_enabled or is_dead or attack_cooldown_remaining > 0.0 or attack_area == null:
		return 0
	attack_cooldown_remaining = attack_cooldown
	var hit_count := 0
	for body in attack_area.get_overlapping_bodies():
		if body != self and body.has_method("take_damage"):
			body.take_damage(attack_damage, global_position)
			hit_count += 1
	attack_started.emit(hit_count)
	return hit_count


func take_damage(amount: int, source_position: Vector3 = Vector3.ZERO) -> bool:
	if not combat_enabled or is_dead or amount <= 0 or invulnerability_remaining > 0.0:
		return false
	health = maxi(0, health - amount)
	invulnerability_remaining = invulnerability_duration
	var knockback := global_position - source_position
	knockback.y = 0.0
	if knockback.length_squared() > 0.001:
		knockback = knockback.normalized()
		velocity += knockback * 5.0 + Vector3.UP * 3.0
	health_changed.emit(health, max_health)
	if health == 0:
		is_dead = true
		died.emit()
		_respawn_after_delay()
	return true


func reset_combat_state() -> void:
	health = max_health
	is_dead = false
	attack_cooldown_remaining = 0.0
	invulnerability_remaining = 0.0
	health_changed.emit(health, max_health)


func set_combat_enabled(enabled: bool) -> void:
	combat_enabled = enabled
	if attack_area != null:
		attack_area.monitoring = enabled
	var sword := get_node_or_null("VisualRoot/Sword") as MeshInstance3D
	if sword != null:
		sword.visible = enabled


func _respawn_after_delay() -> void:
	await get_tree().create_timer(0.8).timeout
	reset_to_spawn()
	reset_combat_state()
	invulnerability_remaining = invulnerability_duration


func _build_collision() -> void:
	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.55
	collision.shape = shape
	collision.position.y = 0.78
	add_child(collision)


func _build_character() -> void:
	var root := Node3D.new()
	root.name = "VisualRoot"
	add_child(root)

	# Rounded low-poly proportions match the red-hatted hero used throughout the video.
	_make_sphere(root, "Body", 0.48, Vector3(0, 0.91, 0), Vector3(0.92, 1.02, 0.72), Color("2f78b7"))
	_make_sphere(root, "Head", 0.49, Vector3(0, 1.53, 0.04), Vector3(1.0, 1.06, 0.92), Color("f2b184"), 14, 7)
	_make_sphere(root, "HairBack", 0.48, Vector3(0, 1.63, -0.13), Vector3(1.03, 0.88, 0.83), Color("70412d"), 12, 6)
	_make_sphere(root, "Face", 0.43, Vector3(0, 1.52, 0.13), Vector3(0.96, 1.0, 0.78), Color("f3b88d"), 14, 7)

	_make_sphere(root, "Cap", 0.55, Vector3(0, 1.93, -0.03), Vector3(1.05, 0.43, 0.96), Color("d94c36"), 12, 6)
	_make_box(root, "CapBrim", Vector3(0.58, 0.11, 0.34), Vector3(0, 1.83, 0.35), Color("b7352b"))
	_make_sphere(root, "CapTail", 0.22, Vector3(-0.38, 2.02, -0.22), Vector3(1.5, 0.62, 0.72), Color("d94c36"), 10, 5)

	_make_cylinder(root, "Scarf", 0.34, 0.18, Vector3(0, 1.15, 0.02), Color("c83d32"), 12)
	var scarf_tail := _make_box(root, "ScarfTail", Vector3(0.18, 0.62, 0.12), Vector3(-0.48, 1.12, -0.18), Color("c83d32"))
	scarf_tail.rotation_degrees.z = -48

	_make_sphere(root, "LeftArm", 0.19, Vector3(-0.47, 0.96, 0.03), Vector3(0.8, 1.45, 0.8), Color("9b5733"), 10, 5)
	_make_sphere(root, "RightArm", 0.19, Vector3(0.47, 0.98, 0.05), Vector3(0.8, 1.45, 0.8), Color("9b5733"), 10, 5)
	_make_cylinder(root, "LeftLeg", 0.16, 0.52, Vector3(-0.22, 0.35, 0), Color("6e432d"), 9)
	_make_cylinder(root, "RightLeg", 0.16, 0.52, Vector3(0.22, 0.35, 0), Color("6e432d"), 9)
	_make_sphere(root, "LeftBoot", 0.19, Vector3(-0.22, 0.12, 0.13), Vector3(0.95, 0.72, 1.28), Color("4a3228"), 10, 5)
	_make_sphere(root, "RightBoot", 0.19, Vector3(0.22, 0.12, 0.13), Vector3(0.95, 0.72, 1.28), Color("4a3228"), 10, 5)

	_make_box(root, "Backpack", Vector3(0.58, 0.65, 0.28), Vector3(0, 0.95, -0.42), Color("a96a3d"))
	var bedroll := _make_cylinder(root, "Bedroll", 0.18, 0.56, Vector3(0, 1.27, -0.48), Color("d7ae6a"), 10)
	bedroll.rotation_degrees.z = 90

	_make_sphere(root, "LeftEye", 0.065, Vector3(-0.16, 1.58, 0.48), Vector3(0.75, 1.18, 0.55), Color("342a2a"), 10, 5)
	_make_sphere(root, "RightEye", 0.065, Vector3(0.16, 1.58, 0.48), Vector3(0.75, 1.18, 0.55), Color("342a2a"), 10, 5)
	_make_box(root, "Smile", Vector3(0.16, 0.035, 0.025), Vector3(0, 1.39, 0.49), Color("8e3c38"))

	var sword := _make_box(root, "Sword", Vector3(0.10, 0.78, 0.08), Vector3(0.62, 0.92, 0.18), Color("e8edf3"))
	sword.rotation_degrees.z = -20
	var sword_guard := _make_box(root, "SwordGuard", Vector3(0.34, 0.08, 0.10), Vector3(0.49, 0.62, 0.18), Color("f2b642"))
	sword_guard.rotation_degrees.z = -20


func _build_attack_area() -> void:
	attack_area = Area3D.new()
	attack_area.name = "AttackArea"
	attack_area.collision_layer = 0
	attack_area.collision_mask = 4
	attack_area.monitoring = true
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.8, 1.5, 1.8)
	collision.shape = shape
	collision.position = Vector3(0, 0.8, 1.15)
	attack_area.add_child(collision)
	$VisualRoot.add_child(attack_area)


func _make_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)
	return mesh_instance


func _make_sphere(parent: Node3D, node_name: String, radius: float, at: Vector3, scale_value: Vector3, color: Color, segments := 12, rings := 6) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = segments
	mesh.rings = rings
	instance.mesh = mesh
	instance.position = at
	instance.scale = scale_value
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance


func _make_cylinder(parent: Node3D, node_name: String, radius: float, height: float, at: Vector3, color: Color, segments := 10) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments
	instance.mesh = mesh
	instance.position = at
	instance.material_override = _material(color)
	parent.add_child(instance)
	return instance


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	material.metallic = 0.0
	return material
