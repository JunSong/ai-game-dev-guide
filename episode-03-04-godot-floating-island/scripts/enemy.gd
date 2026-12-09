extends CharacterBody3D
class_name PatrolEnemy

signal state_changed(state_name: String)
signal health_changed(current_health: int, maximum_health: int)
signal defeated

enum State { PATROL, CHASE, RETURN }

@export var patrol_speed := 2.2
@export var chase_speed := 3.5
@export var detection_radius := 5.0
@export var arrive_distance := 0.65
@export var max_health := 2
@export var contact_damage := 1
@export var attack_cooldown := 1.0
@export var combat_enabled := true

var state: State = State.PATROL
var target_player: CharacterBody3D
var patrol_points: Array[Vector3] = []
var patrol_index := 0
var agent: NavigationAgent3D
var detection_area: Area3D
var health := 2
var attack_cooldown_remaining := 0.0
var is_defeated := false
var visual_time := 0.0


func _ready() -> void:
	health = max_health
	_build_collision()
	_build_slime()
	_build_navigation_agent()
	_build_detection_area()
	health_changed.emit(health, max_health)


func configure(player: CharacterBody3D, points: Array[Vector3]) -> void:
	target_player = player
	patrol_points = points
	patrol_index = 0
	_set_state(State.PATROL)
	_set_patrol_target()


func force_detect(player: CharacterBody3D) -> void:
	target_player = player
	_set_state(State.CHASE)


func force_lose() -> void:
	_set_state(State.RETURN)
	_set_return_target()


func _physics_process(delta: float) -> void:
	visual_time += delta
	var visual_root := get_node_or_null("VisualRoot") as Node3D
	if visual_root != null:
		visual_root.position.y = sin(visual_time * 4.2) * 0.045
		var squash := 1.0 + sin(visual_time * 4.2) * 0.035
		visual_root.scale = Vector3(1.0 / squash, squash, 1.0 / squash)
	attack_cooldown_remaining = maxf(0.0, attack_cooldown_remaining - delta)
	if is_defeated:
		return
	if not is_on_floor():
		velocity.y -= 18.0 * delta

	match state:
		State.PATROL:
			if _reached_target():
				patrol_index = (patrol_index + 1) % max(1, patrol_points.size())
				_set_patrol_target()
			_move_along_path(patrol_speed)
		State.CHASE:
			if is_instance_valid(target_player):
				agent.target_position = target_player.global_position
				_move_along_path(chase_speed)
				if global_position.distance_to(target_player.global_position) <= 1.45:
					deal_contact_damage(target_player)
		State.RETURN:
			if _reached_target():
				_set_state(State.PATROL)
				_set_patrol_target()
			else:
				_move_along_path(patrol_speed)

	move_and_slide()
	if global_position.y < -8.0 and patrol_points.size() > 0:
		global_position = patrol_points[patrol_index] + Vector3.UP
		velocity = Vector3.ZERO


func get_state_name() -> String:
	return State.keys()[state]


func deal_contact_damage(body: Node3D) -> bool:
	if not combat_enabled or is_defeated or attack_cooldown_remaining > 0.0 or body == null or not body.has_method("take_damage"):
		return false
	var damaged: bool = body.take_damage(contact_damage, global_position)
	if damaged:
		attack_cooldown_remaining = attack_cooldown
	return damaged


func take_damage(amount: int, source_position: Vector3 = Vector3.ZERO) -> bool:
	if not combat_enabled or is_defeated or amount <= 0:
		return false
	health = maxi(0, health - amount)
	var knockback := global_position - source_position
	knockback.y = 0.0
	if knockback.length_squared() > 0.001:
		velocity += knockback.normalized() * 4.0 + Vector3.UP * 2.0
	health_changed.emit(health, max_health)
	if health == 0:
		is_defeated = true
		collision_layer = 0
		$VisualRoot.visible = false
		set_physics_process(false)
		defeated.emit()
	return true


func reset_combat_state() -> void:
	health = max_health
	is_defeated = false
	attack_cooldown_remaining = 0.0
	collision_layer = 4
	$VisualRoot.visible = true
	set_physics_process(true)
	health_changed.emit(health, max_health)


func set_combat_enabled(enabled: bool) -> void:
	combat_enabled = enabled


func _move_along_path(speed: float) -> void:
	if agent == null or agent.is_navigation_finished():
		velocity.x = move_toward(velocity.x, 0.0, 0.25)
		velocity.z = move_toward(velocity.z, 0.0, 0.25)
		return
	var next_position := agent.get_next_path_position()
	var direction := next_position - global_position
	direction.y = 0.0
	if direction.length_squared() < 0.001:
		return
	direction = direction.normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	$VisualRoot.rotation.y = lerp_angle($VisualRoot.rotation.y, atan2(direction.x, direction.z), 0.18)


func _reached_target() -> bool:
	return agent != null and (agent.is_navigation_finished() or global_position.distance_to(agent.target_position) <= arrive_distance)


func _set_patrol_target() -> void:
	if patrol_points.size() > 0 and agent != null:
		agent.target_position = patrol_points[patrol_index]


func _set_return_target() -> void:
	if patrol_points.is_empty() or agent == null:
		return
	var nearest_index := 0
	var nearest_distance := INF
	for index in patrol_points.size():
		var distance := global_position.distance_squared_to(patrol_points[index])
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_index = index
	patrol_index = nearest_index
	agent.target_position = patrol_points[patrol_index]


func _set_state(next_state: State) -> void:
	if state == next_state and agent != null:
		state_changed.emit(get_state_name())
		return
	state = next_state
	state_changed.emit(get_state_name())


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		force_detect(body as CharacterBody3D)


func _on_body_exited(body: Node3D) -> void:
	if body == target_player:
		force_lose()


func _build_navigation_agent() -> void:
	agent = NavigationAgent3D.new()
	agent.name = "NavigationAgent3D"
	agent.path_height_offset = 0.0
	agent.radius = 0.48
	agent.height = 1.0
	agent.path_desired_distance = 0.35
	agent.target_desired_distance = arrive_distance
	add_child(agent)


func _build_detection_area() -> void:
	detection_area = Area3D.new()
	detection_area.name = "DetectionArea"
	detection_area.collision_layer = 8
	detection_area.collision_mask = 2
	detection_area.monitoring = true
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = detection_radius
	collision.shape = sphere
	detection_area.add_child(collision)
	add_child(detection_area)
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)


func _build_collision() -> void:
	var collision := CollisionShape3D.new()
	collision.name = "CollisionShape3D"
	var shape := CapsuleShape3D.new()
	shape.radius = 0.48
	shape.height = 0.9
	collision.shape = shape
	collision.position.y = 0.42
	add_child(collision)


func _build_slime() -> void:
	var root := Node3D.new()
	root.name = "VisualRoot"
	add_child(root)
	_make_sphere(root, "SlimeBody", 0.68, Vector3(0, 0.48, 0), Vector3(1.05, 0.76, 0.92), Color("9a4fe0"), 14, 7)
	_make_sphere(root, "SlimeHighlight", 0.28, Vector3(-0.23, 0.70, 0.40), Vector3(0.72, 0.42, 0.32), Color("d8a0ff"), 10, 5)
	_make_sphere(root, "LeftFoot", 0.29, Vector3(-0.34, 0.18, 0.02), Vector3(1.15, 0.58, 0.90), Color("823cc7"), 10, 5)
	_make_sphere(root, "RightFoot", 0.29, Vector3(0.34, 0.18, 0.02), Vector3(1.15, 0.58, 0.90), Color("823cc7"), 10, 5)
	_make_eye(root, Vector3(-0.20, 0.57, 0.55))
	_make_eye(root, Vector3(0.20, 0.57, 0.55))
	_make_sphere(root, "LeftBlush", 0.08, Vector3(-0.39, 0.43, 0.52), Vector3(1.15, 0.55, 0.35), Color("f28cb8"), 8, 4)
	_make_sphere(root, "RightBlush", 0.08, Vector3(0.39, 0.43, 0.52), Vector3(1.15, 0.55, 0.35), Color("f28cb8"), 8, 4)
	var mouth := MeshInstance3D.new()
	mouth.name = "Smile"
	var mouth_mesh := TorusMesh.new()
	mouth_mesh.inner_radius = 0.09
	mouth_mesh.outer_radius = 0.14
	mouth_mesh.rings = 10
	mouth_mesh.ring_segments = 6
	mouth.mesh = mouth_mesh
	mouth.position = Vector3(0, 0.39, 0.61)
	mouth.rotation_degrees.x = 90
	mouth.scale = Vector3(1.0, 0.55, 1.0)
	mouth.material_override = _material(Color("4b235f"))
	root.add_child(mouth)


func _make_eye(parent: Node3D, at: Vector3) -> void:
	_make_sphere(parent, "EyeWhite", 0.105, at, Vector3(0.86, 1.12, 0.62), Color("fffaf0"), 10, 5)
	_make_sphere(parent, "Pupil", 0.055, at + Vector3(0, -0.005, 0.075), Vector3(0.82, 1.12, 0.52), Color("34213d"), 9, 4)
	_make_sphere(parent, "EyeSpark", 0.018, at + Vector3(-0.016, 0.025, 0.112), Vector3.ONE, Color.WHITE, 7, 3)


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


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.74
	material.metallic = 0.0
	return material
