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

	_make_box(root, "Body", Vector3(0.62, 0.62, 0.44), Vector3(0, 0.78, 0), Color("2f80b9"))
	_make_box(root, "Head", Vector3(0.56, 0.5, 0.5), Vector3(0, 1.36, 0), Color("f1b58b"))
	_make_box(root, "Cap", Vector3(0.72, 0.2, 0.62), Vector3(0, 1.69, -0.02), Color("ef4035"))
	_make_box(root, "CapBrim", Vector3(0.3, 0.1, 0.25), Vector3(0, 1.6, 0.34), Color("c92e28"))
	_make_box(root, "Backpack", Vector3(0.52, 0.55, 0.24), Vector3(0, 0.87, -0.33), Color("a55f2c"))
	_make_box(root, "LeftLeg", Vector3(0.22, 0.48, 0.24), Vector3(-0.19, 0.27, 0), Color("353a43"))
	_make_box(root, "RightLeg", Vector3(0.22, 0.48, 0.24), Vector3(0.19, 0.27, 0), Color("353a43"))
	_make_box(root, "LeftEye", Vector3(0.08, 0.08, 0.03), Vector3(-0.13, 1.4, 0.265), Color.WHITE)
	_make_box(root, "RightEye", Vector3(0.08, 0.08, 0.03), Vector3(0.13, 1.4, 0.265), Color.WHITE)
	_make_box(root, "Sword", Vector3(0.12, 0.75, 0.12), Vector3(0.58, 0.92, 0.18), Color("f4c45b"))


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


func _make_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, color: Color) -> void:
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
