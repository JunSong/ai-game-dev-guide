extends CharacterBody3D
class_name TutorialPlayer

@export var move_speed := 6.0
@export var acceleration := 22.0
@export var jump_velocity := 8.0

var spawn_position := Vector3.ZERO


func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position
	_build_collision()
	_build_character()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 18.0 * delta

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
