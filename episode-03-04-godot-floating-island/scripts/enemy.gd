extends CharacterBody3D
class_name PatrolEnemy

signal state_changed(state_name: String)

enum State { PATROL, CHASE, RETURN }

@export var patrol_speed := 2.2
@export var chase_speed := 3.5
@export var detection_radius := 5.0
@export var arrive_distance := 0.65

var state: State = State.PATROL
var target_player: CharacterBody3D
var patrol_points: Array[Vector3] = []
var patrol_index := 0
var agent: NavigationAgent3D
var detection_area: Area3D


func _ready() -> void:
	_build_collision()
	_build_slime()
	_build_navigation_agent()
	_build_detection_area()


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
	var body := MeshInstance3D.new()
	body.name = "SlimeBody"
	var sphere := SphereMesh.new()
	sphere.radius = 0.62
	sphere.height = 0.9
	sphere.radial_segments = 12
	sphere.rings = 6
	body.mesh = sphere
	body.position.y = 0.45
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("6953d6")
	material.roughness = 0.72
	body.material_override = material
	root.add_child(body)
	_make_eye(root, Vector3(-0.19, 0.55, 0.5))
	_make_eye(root, Vector3(0.19, 0.55, 0.5))


func _make_eye(parent: Node3D, at: Vector3) -> void:
	var eye := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.08
	mesh.height = 0.16
	eye.mesh = mesh
	eye.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("fff0a6")
	material.emission_enabled = true
	material.emission = Color("ffdf72")
	material.emission_energy_multiplier = 1.8
	eye.material_override = material
	parent.add_child(eye)
