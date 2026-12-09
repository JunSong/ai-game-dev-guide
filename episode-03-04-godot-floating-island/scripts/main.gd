extends Node3D
class_name FloatingIslandGame

const CELL_SIZE := 2.0
const OBSTACLE_CELLS := [Vector2i(-1, 0), Vector2i(1, -2), Vector2i(5, 1)]
const CollectibleScript = preload("res://scripts/collectible.gd")
const GateScript = preload("res://scripts/gate.gd")
const CheckpointScript = preload("res://scripts/checkpoint.gd")
const SaveManagerScript = preload("res://scripts/save_manager.gd")
const UIFont = preload("res://assets/fonts/NotoSansSC-Regular.otf")
const SKY_TOP := Color("4ba7e8")
const SKY_HORIZON := Color("bcecff")
const GRASS_LIGHT := Color("79c94b")
const GRASS_DARK := Color("3f963b")
const SOIL_WARM := Color("b76c3f")
const CLIFF_STONE := Color("70627b")
const WOOD_LIGHT := Color("c77b3d")
const WOOD_DARK := Color("6f3c24")

@export var enable_enemy_ai := true
@export var enable_combat := true
@export var enable_collectibles := true
@export var enable_persistence := false
@export var level_id := 1
@export_file("*.tscn") var next_level_scene := ""
@export var auto_change_scene := true
@export var save_path_override := ""

@onready var navigation_region: NavigationRegion3D = get_node_or_null("NavigationRegion3D")
@onready var player = $Player
@onready var enemy = get_node_or_null("Enemy")
@onready var patrol_a: Marker3D = get_node_or_null("PatrolA")
@onready var patrol_b: Marker3D = get_node_or_null("PatrolB")

var camera: Camera3D
var enemy_state_label: Label
var objective_label: Label
var win_panel: PanelContainer
var player_health_label: Label
var enemy_health_label: Label
var progress_label: Label
var gate_status_label: Label
var gate
var checkpoint
var checkpoint_label: Label
var save_manager
var active_checkpoint_id := "start"
var active_checkpoint_position := Vector3.ZERO
var completed_levels: Array[int] = []
var coin_count := 0
var total_coins := 3
var has_key := false
var level_completed := false


func _ready() -> void:
	var combat_active := enable_enemy_ai and enable_combat
	player.set_combat_enabled(combat_active)
	if enemy != null:
		enemy.set_combat_enabled(combat_active)
	_build_environment()
	_build_islands()
	if enable_enemy_ai and navigation_region != null:
		_build_navigation_mesh()
	_build_decorations()
	_build_goal()
	if enable_persistence:
		_build_checkpoint()
	if enable_collectibles:
		_build_episode_06_items()
	_build_camera()
	_build_ui()
	if enable_persistence:
		save_manager = SaveManagerScript.new(save_path_override)
		active_checkpoint_position = player.global_position
		_restore_progress()
	if enable_enemy_ai and enemy != null:
		enemy.state_changed.connect(_on_enemy_state_changed)
		if enable_combat:
			player.health_changed.connect(_on_player_health_changed)
			player.died.connect(_on_player_died)
			enemy.health_changed.connect(_on_enemy_health_changed)
			enemy.defeated.connect(_on_enemy_defeated)
		call_deferred("_configure_enemy")


func _process(delta: float) -> void:
	if camera != null and is_instance_valid(player):
		var desired: Vector3 = player.global_position + Vector3(11.0, 10.5, 13.5)
		camera.global_position = camera.global_position.lerp(desired, clampf(delta * 4.0, 0.0, 1.0))
		camera.look_at(player.global_position + Vector3(0, 0.75, 0), Vector3.UP)
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()


func _configure_enemy() -> void:
	if enemy == null or patrol_a == null or patrol_b == null:
		return
	var points: Array[Vector3] = [patrol_a.global_position, patrol_b.global_position]
	enemy.configure(player, points)


func _build_environment() -> void:
	var environment_node := WorldEnvironment.new()
	environment_node.name = "WorldEnvironment"
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = SKY_TOP
	sky_material.sky_horizon_color = SKY_HORIZON
	sky_material.ground_horizon_color = Color("d9f3e7")
	sky_material.ground_bottom_color = Color("79b7bb")
	sky_material.sun_angle_max = 18.0
	sky_material.sun_curve = 0.08
	sky.sky_material = sky_material
	environment.sky = sky
	environment.background_mode = Environment.BG_SKY
	environment.background_energy_multiplier = 0.82
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("9dccdf")
	environment.ambient_light_energy = 0.54
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.9
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 0.94
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 1.12
	environment_node.environment = environment
	add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.name = "DirectionalLight3D"
	sun.rotation_degrees = Vector3(-48, -34, 0)
	sun.light_color = Color("ffe4b6")
	sun.light_energy = 0.92
	sun.shadow_enabled = true
	sun.shadow_bias = 0.055
	add_child(sun)


func _build_islands() -> void:
	_make_static_box("LeftIsland", Vector3(16, 1, 14), Vector3(-5, -0.5, 0), GRASS_LIGHT, false)
	_make_static_box("RightIsland", Vector3(8, 1, 10), Vector3(11, -0.5, 0), GRASS_LIGHT, false)
	_make_island_visual("LeftIslandArt", Vector3(16, 1, 14), Vector3(-5, 0, 0), GRASS_LIGHT, SOIL_WARM, CLIFF_STONE)
	_make_island_visual("RightIslandArt", Vector3(8, 1, 10), Vector3(11, 0, 0), Color("8ad653"), Color("c97743"), Color("665a78"))
	_make_static_box("Bridge", Vector3(4, 0.55, 2.0), Vector3(5, -0.2, 0), WOOD_LIGHT, false)
	_make_rope_bridge("BridgeArt", Vector3(5, 0.03, 0), 4.3, 2.0)

	for cell in OBSTACLE_CELLS:
		var position := Vector3(cell.x * CELL_SIZE, 0.75, cell.y * CELL_SIZE)
		_make_static_box("Rock_%s_%s" % [cell.x, cell.y], Vector3(1.35, 1.35, 1.35), position, Color("7f7791"), false)
		_make_rock(position + Vector3(0, -0.15, 0), 0.9, "RockArt_%s_%s" % [cell.x, cell.y])


func _is_walkable_cell(cell: Vector2i) -> bool:
	var on_left: bool = cell.x >= -6 and cell.x <= 1 and abs(cell.y) <= 3
	var on_right: bool = cell.x >= 4 and cell.x <= 7 and abs(cell.y) <= 2
	var on_bridge: bool = (cell.x == 2 or cell.x == 3) and cell.y == 0
	return (on_left or on_right or on_bridge) and not OBSTACLE_CELLS.has(cell)


func _build_navigation_mesh() -> void:
	var navigation_mesh := NavigationMesh.new()
	navigation_mesh.agent_radius = 0.48
	navigation_mesh.agent_height = 1.1
	navigation_mesh.cell_size = 0.25
	navigation_mesh.cell_height = 0.25

	var min_x := -6
	var max_x := 8
	var min_z := -3
	var max_z := 4
	var z_count := max_z - min_z + 1
	var vertices := PackedVector3Array()
	for grid_x in range(min_x, max_x + 1):
		for grid_z in range(min_z, max_z + 1):
			vertices.append(Vector3(grid_x * CELL_SIZE - CELL_SIZE * 0.5, 0.05, grid_z * CELL_SIZE - CELL_SIZE * 0.5))
	navigation_mesh.vertices = vertices

	for cell_x in range(-6, 8):
		for cell_z in range(-3, 4):
			var cell := Vector2i(cell_x, cell_z)
			if not _is_walkable_cell(cell):
				continue
			var bottom_left := (cell_x - min_x) * z_count + (cell_z - min_z)
			var top_left := bottom_left + 1
			var bottom_right := bottom_left + z_count
			var top_right := bottom_right + 1
			navigation_mesh.add_polygon(PackedInt32Array([bottom_left, top_left, top_right, bottom_right]))

	navigation_region.navigation_mesh = navigation_mesh


func _build_decorations() -> void:
	for tree_position in [Vector3(-11, 0, -4.7), Vector3(-8.5, 0, -4.8), Vector3(-10, 0, 5), Vector3(0, 0, 5), Vector3(9, 0, -3.4), Vector3(13, 0, 3.5)]:
		_make_tree(tree_position)
	for flower_position in [Vector3(-8, 0.05, 2), Vector3(-4, 0.05, 5), Vector3(0, 0.05, -5), Vector3(9, 0.05, 3), Vector3(13, 0.05, -2)]:
		_make_flower(flower_position)
	for bush_position in [Vector3(-12, 0, 1.5), Vector3(-6, 0, -5.2), Vector3(-1, 0, 4.7), Vector3(9.5, 0, -3.8), Vector3(13.2, 0, 2.2)]:
		_make_bush(bush_position)
	for rock_position in [Vector3(-9, 0.0, -1.8), Vector3(-2.0, 0.0, -4.8), Vector3(10.5, 0.0, 3.3)]:
		_make_rock(rock_position, 0.45)
	_make_cloud(Vector3(-12, 7.5, -10), 1.7)
	_make_cloud(Vector3(11, 9.0, -15), 2.2)


func _make_tree(at: Vector3) -> void:
	var root := Node3D.new()
	root.position = at
	root.name = "PineTree"
	add_child(root)
	_make_cylinder(root, "Trunk", 0.28, 1.55, Vector3(0, 0.77, 0), Color("7d4528"), 7)
	for data in [[1.25, 1.35, 1.35, "277a47"], [1.03, 1.25, 1.95, "3f9c50"], [0.78, 1.08, 2.48, "65b95c"]]:
		var crown := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = data[0]
		cone.height = data[1]
		cone.radial_segments = 7
		crown.mesh = cone
		crown.position.y = data[2]
		crown.material_override = _material(Color(str(data[3])))
		crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		root.add_child(crown)


func _make_flower(at: Vector3) -> void:
	var root := Node3D.new()
	root.position = at
	root.name = "Flower"
	add_child(root)
	_make_cylinder(root, "Stem", 0.035, 0.34, Vector3(0, 0.17, 0), Color("2f8d45"), 6)
	for offset in [Vector3(0.12, 0.08, 0), Vector3(-0.12, 0.08, 0), Vector3(0, 0.08, 0.12), Vector3(0, 0.08, -0.12)]:
		var petal := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.11
		sphere.height = 0.12
		sphere.radial_segments = 8
		sphere.rings = 4
		petal.mesh = sphere
		petal.position = offset + Vector3(0, 0.3, 0)
		petal.material_override = _material(Color("fff7d1"))
		root.add_child(petal)
	var center := MeshInstance3D.new()
	var center_mesh := SphereMesh.new()
	center_mesh.radius = 0.09
	center_mesh.height = 0.12
	center_mesh.radial_segments = 8
	center_mesh.rings = 4
	center.mesh = center_mesh
	center.position.y = 0.38
	center.material_override = _material(Color("f6b93b"))
	root.add_child(center)


func _build_goal() -> void:
	var goal_root := Node3D.new()
	goal_root.name = "Goal"
	goal_root.position = Vector3(13, 0, 0)
	add_child(goal_root)
	_make_mesh_box(goal_root, "Pole", Vector3(0.16, 3.3, 0.16), Vector3(0, 1.65, 0), Color("6d452e"))
	_make_mesh_box(goal_root, "Flag", Vector3(1.25, 0.72, 0.08), Vector3(0.68, 2.7, 0), Color("ef7650"))
	var area := Area3D.new()
	area.name = "GoalArea"
	area.collision_layer = 0
	area.collision_mask = 2
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.2, 2.2, 2.2)
	collision.shape = shape
	collision.position.y = 1.1
	area.add_child(collision)
	goal_root.add_child(area)
	area.body_entered.connect(_on_goal_body_entered)


func _build_checkpoint() -> void:
	checkpoint = CheckpointScript.new()
	checkpoint.name = "Checkpoint_%02d" % level_id
	checkpoint.checkpoint_id = "level_%02d_mid" % level_id
	checkpoint.position = Vector3(-1.8 if level_id == 1 else 7.5, 0.0, 3.4 if level_id == 1 else -2.4)
	checkpoint.activated.connect(_on_checkpoint_activated)
	add_child(checkpoint)


func _on_checkpoint_activated(checkpoint_id: String, spawn_position: Vector3) -> void:
	active_checkpoint_id = checkpoint_id
	active_checkpoint_position = spawn_position
	player.spawn_position = spawn_position
	_save_progress(level_id, get_tree().current_scene.scene_file_path if get_tree().current_scene != null else "")
	if checkpoint_label != null:
		checkpoint_label.text = "存档点：已激活 · %s" % checkpoint_id
	if objective_label != null:
		objective_label.text = "检查点已保存：重新进入会从这里继续"


func _restore_progress() -> void:
	var progress: Dictionary = save_manager.load_progress()
	if progress.is_empty():
		return
	completed_levels.assign(progress.get("completed_levels", []))
	if int(progress.get("current_level", 1)) != level_id:
		return
	var saved_position: Array = progress.get("checkpoint_position", [])
	if saved_position.size() != 3:
		return
	active_checkpoint_id = str(progress.get("checkpoint_id", "start"))
	active_checkpoint_position = Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
	player.global_position = active_checkpoint_position
	player.spawn_position = active_checkpoint_position
	if checkpoint_label != null:
		checkpoint_label.text = "存档点：已读取 · %s" % active_checkpoint_id


func _save_progress(current_level: int, scene_path: String) -> bool:
	return save_manager.save_progress({
		"current_level": current_level,
		"scene_path": scene_path,
		"checkpoint_id": active_checkpoint_id,
		"checkpoint_position": [active_checkpoint_position.x, active_checkpoint_position.y, active_checkpoint_position.z],
		"completed_levels": completed_levels,
	})


func complete_current_level(perform_scene_change := true) -> String:
	level_completed = true
	if not completed_levels.has(level_id):
		completed_levels.append(level_id)
	completed_levels.sort()
	var destination_level := level_id + 1 if not next_level_scene.is_empty() else level_id
	_save_progress(destination_level, next_level_scene)
	if not next_level_scene.is_empty() and perform_scene_change and auto_change_scene:
		get_tree().change_scene_to_file.call_deferred(next_level_scene)
	return next_level_scene


func _build_episode_06_items() -> void:
	var coin_positions := [Vector3(-9.0, 1.0, -2.4), Vector3(-2.5, 1.0, 3.8), Vector3(10.0, 1.0, 2.7)]
	for index in coin_positions.size():
		var coin = CollectibleScript.new()
		coin.name = "Coin%02d" % (index + 1)
		coin.setup("coin", coin_positions[index])
		coin.collected.connect(_on_collectible_collected)
		add_child(coin)

	var key = CollectibleScript.new()
	key.name = "GoldenKey"
	key.setup("key", Vector3(0.0, 1.0, -3.7))
	key.collected.connect(_on_collectible_collected)
	add_child(key)

	gate = GateScript.new()
	gate.name = "MechanismGate"
	gate.position = Vector3(5.2, 0.0, 0.0)
	gate.opened.connect(_on_gate_opened)
	add_child(gate)


func _on_collectible_collected(kind: String, amount: int) -> void:
	if kind == "coin":
		coin_count = mini(total_coins, coin_count + amount)
		objective_label.text = "金币 %s / %s：继续探索浮岛" % [coin_count, total_coins]
	elif kind == "key":
		has_key = true
		objective_label.text = "获得金色钥匙：机关门正在打开"
		if gate != null:
			gate.try_open(true)
	_update_episode_06_ui()


func _on_gate_opened() -> void:
	if objective_label != null:
		objective_label.text = "机关门已打开：收齐金币并击败史莱姆"
	_update_episode_06_ui()


func _update_episode_06_ui() -> void:
	if progress_label != null:
		progress_label.text = "金币：%s / %s · 钥匙：%s" % [coin_count, total_coins, "已获得" if has_key else "未获得"]
	if gate_status_label != null:
		gate_status_label.text = "机关门：%s" % ["已开启" if gate != null and gate.is_open else "上锁"]


func can_finish_level() -> bool:
	var enemy_cleared: bool = enemy == null or enemy.is_defeated
	var gate_open: bool = gate != null and gate.is_open
	return enable_collectibles and coin_count == total_coins and has_key and gate_open and enemy_cleared


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "IsometricCamera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 16.8
	camera.current = true
	add_child(camera)
	camera.global_position = player.global_position + Vector3(11.0, 10.5, 13.5)
	camera.look_at(player.global_position + Vector3(0, 0.75, 0), Vector3.UP)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)

	objective_label = Label.new()
	objective_label.add_theme_font_override("font", UIFont)
	if enable_collectibles:
		objective_label.text = "目标：收集 3 枚金币和金色钥匙，打开机关门"
	elif not enable_enemy_ai:
		objective_label.text = "目标：穿过浮岛，到达终点"
	elif enable_combat:
		objective_label.text = "目标：按 J / 鼠标左键攻击史莱姆，避免被击中"
	else:
		objective_label.text = "目标：穿过浮岛，观察史莱姆的巡逻与追击"
	objective_label.position = Vector2(24, 22)
	objective_label.add_theme_font_size_override("font_size", 19)
	objective_label.add_theme_color_override("font_color", Color("fff9e8"))
	objective_label.add_theme_stylebox_override("normal", _label_box(Color("163a56d9"), Color("7dd3f4")))
	layer.add_child(objective_label)

	enemy_state_label = Label.new()
	enemy_state_label.add_theme_font_override("font", UIFont)
	enemy_state_label.text = "史莱姆：PATROL"
	enemy_state_label.visible = enable_enemy_ai
	enemy_state_label.position = Vector2(830, 22)
	enemy_state_label.add_theme_font_size_override("font_size", 18)
	enemy_state_label.add_theme_color_override("font_color", Color.WHITE)
	enemy_state_label.add_theme_stylebox_override("normal", _label_box(Color("713ecbd9"), Color("d9b7ff")))
	layer.add_child(enemy_state_label)

	player_health_label = Label.new()
	player_health_label.add_theme_font_override("font", UIFont)
	player_health_label.text = "玩家生命：%s / %s" % [player.health, player.max_health]
	player_health_label.visible = enable_enemy_ai and enable_combat
	player_health_label.position = Vector2(24, 70)
	player_health_label.add_theme_font_size_override("font_size", 17)
	player_health_label.add_theme_color_override("font_color", Color.WHITE)
	player_health_label.add_theme_stylebox_override("normal", _label_box(Color("c84b3ed9"), Color("ffc6a8")))
	layer.add_child(player_health_label)

	enemy_health_label = Label.new()
	enemy_health_label.add_theme_font_override("font", UIFont)
	enemy_health_label.text = "史莱姆生命：%s / %s" % [enemy.health, enemy.max_health] if enemy != null else ""
	enemy_health_label.visible = enable_enemy_ai and enable_combat
	enemy_health_label.position = Vector2(830, 70)
	enemy_health_label.add_theme_font_size_override("font_size", 17)
	enemy_health_label.add_theme_color_override("font_color", Color.WHITE)
	enemy_health_label.add_theme_stylebox_override("normal", _label_box(Color("713ecbd9"), Color("d9b7ff")))
	layer.add_child(enemy_health_label)

	progress_label = Label.new()
	progress_label.add_theme_font_override("font", UIFont)
	progress_label.text = "金币：0 / %s · 钥匙：未获得" % total_coins
	progress_label.visible = enable_collectibles
	progress_label.position = Vector2(24, 116)
	progress_label.add_theme_font_size_override("font_size", 17)
	progress_label.add_theme_color_override("font_color", Color("fff8d7"))
	progress_label.add_theme_stylebox_override("normal", _label_box(Color("9b6a24d9"), Color("ffd86e")))
	layer.add_child(progress_label)

	gate_status_label = Label.new()
	gate_status_label.add_theme_font_override("font", UIFont)
	gate_status_label.text = "机关门：上锁"
	gate_status_label.visible = enable_collectibles
	gate_status_label.position = Vector2(830, 116)
	gate_status_label.add_theme_font_size_override("font_size", 17)
	gate_status_label.add_theme_color_override("font_color", Color.WHITE)
	gate_status_label.add_theme_stylebox_override("normal", _label_box(Color("31586fd9"), Color("9fdcf2")))
	layer.add_child(gate_status_label)

	checkpoint_label = Label.new()
	checkpoint_label.add_theme_font_override("font", UIFont)
	checkpoint_label.text = "存档点：等待激活 · 第 %s 关" % level_id
	checkpoint_label.visible = enable_persistence
	checkpoint_label.position = Vector2(24, 162)
	checkpoint_label.add_theme_font_size_override("font_size", 17)
	checkpoint_label.add_theme_color_override("font_color", Color.WHITE)
	checkpoint_label.add_theme_stylebox_override("normal", _label_box(Color("176e69d9"), Color("8cebd8")))
	layer.add_child(checkpoint_label)

	var controls := Label.new()
	controls.add_theme_font_override("font", UIFont)
	controls.text = "WASD / 方向键移动 · Space 跳跃 · J / 鼠标左键攻击 · R 重开" if enable_combat else "WASD / 方向键移动 · Space 跳跃 · R 重开"
	controls.position = Vector2(24, 668)
	controls.add_theme_font_size_override("font_size", 16)
	controls.add_theme_color_override("font_color", Color("fff9e8"))
	controls.add_theme_stylebox_override("normal", _label_box(Color("163a56b8"), Color("7dd3f4"), 1))
	layer.add_child(controls)

	win_panel = PanelContainer.new()
	win_panel.visible = false
	win_panel.position = Vector2(330, 255)
	win_panel.size = Vector2(420, 170)
	win_panel.add_theme_stylebox_override("panel", _label_box(Color("173653f2"), Color("ffd46a"), 4))
	var win_label := Label.new()
	win_label.add_theme_font_override("font", UIFont)
	if enable_persistence:
		win_label.text = "检查点、读档与关卡切换已跑通！\n第 07 期真实工程验证完成"
	elif enable_collectibles:
		win_label.text = "金币、钥匙与机关门全部完成！\n第 06 期收集闭环已跑通\n按 R 重新开始"
	elif enable_combat:
		win_label.text = "史莱姆已被击败！\n第 05 期战斗系统已跑通\n按 R 重新开始"
	else:
		win_label.text = "到达终点！\n第 03、04 期工程已跑通\n按 R 重新开始"
	win_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	win_label.add_theme_font_size_override("font_size", 27)
	win_label.add_theme_color_override("font_color", Color.WHITE)
	win_panel.add_child(win_label)
	layer.add_child(win_panel)


func _on_enemy_state_changed(state_name: String) -> void:
	if enemy_state_label != null:
		enemy_state_label.text = "史莱姆：%s" % state_name


func _on_player_health_changed(current_health: int, maximum_health: int) -> void:
	if player_health_label != null:
		player_health_label.text = "玩家生命：%s / %s" % [current_health, maximum_health]


func _on_enemy_health_changed(current_health: int, maximum_health: int) -> void:
	if enemy_health_label != null:
		enemy_health_label.text = "史莱姆生命：%s / %s" % [current_health, maximum_health]


func _on_player_died() -> void:
	objective_label.text = "生命归零：即将从已保存的检查点重生" if enable_persistence else "生命归零：即将从起点重生"


func _on_enemy_defeated() -> void:
	if enable_collectibles:
		objective_label.text = "史莱姆已击败：继续收集金币并打开机关门"
		return
	objective_label.text = "完成：攻击、扣血、无敌时间与敌人死亡均已验证"
	win_panel.visible = true


func _on_goal_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if enable_collectibles:
			if gate == null or not gate.is_open:
				objective_label.text = "终点不可达：先找到金色钥匙打开机关门"
				return
			if coin_count < total_coins:
				objective_label.text = "还差 %s 枚金币" % (total_coins - coin_count)
				return
			if enemy != null and not enemy.is_defeated:
				objective_label.text = "最后条件：击败史莱姆"
				return
			level_completed = true
			win_panel.visible = true
			if enable_persistence:
				objective_label.text = "本关完成：进度已保存，正在进入下一关"
				complete_current_level()
			else:
				objective_label.text = "完成：金币、钥匙、机关门和终点闭环均已验证"
			return
		if enable_combat and enemy != null and not enemy.is_defeated:
			objective_label.text = "终点尚未解锁：先击败史莱姆"
			return
		win_panel.visible = true
	if enable_persistence:
		objective_label.text = "第 %s 关完成：进度已写入存档" % level_id
		complete_current_level()
	else:
		objective_label.text = "完成：浮岛、玩家、镜头与终点均已验证" if not enable_enemy_ai else "完成：浮岛、玩家、导航与敌人状态机均已验证"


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
		_make_mesh_box(body, "Mesh", size, Vector3.ZERO, color)
	add_child(body)
	return body


func _make_mesh_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	mesh_instance.material_override = _material(color)
	parent.add_child(mesh_instance)
	return mesh_instance


func _make_island_visual(node_name: String, size: Vector3, at: Vector3, grass_color: Color, soil_color: Color, stone_color: Color) -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	_make_scaled_cylinder(root, "GrassTop", 1.0, 0.98, 0.48, Vector3(0, -0.24, 0), grass_color, Vector2(size.x * 0.5, size.z * 0.5), 12)
	_make_scaled_cylinder(root, "WarmSoil", 0.97, 0.87, 0.72, Vector3(0, -0.82, 0), soil_color, Vector2(size.x * 0.5, size.z * 0.5), 12)
	_make_scaled_cylinder(root, "RockCliff", 0.84, 0.48, 2.9, Vector3(0, -2.62, 0), stone_color, Vector2(size.x * 0.5, size.z * 0.5), 10)
	for data in [
		[Vector3(-size.x * 0.25, -3.65, size.z * 0.23), 0.5],
		[Vector3(size.x * 0.18, -3.55, -size.z * 0.28), 0.42],
		[Vector3(size.x * 0.32, -3.45, size.z * 0.16), 0.34],
	]:
		_make_rock(root.to_global(data[0]), float(data[1]), "%s_FloatingRock" % node_name)
	return root


func _make_scaled_cylinder(parent: Node3D, node_name: String, top_radius: float, bottom_radius: float, height: float, at: Vector3, color: Color, footprint: Vector2, segments := 10) -> MeshInstance3D:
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
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(instance)
	return instance


func _make_cylinder(parent: Node3D, node_name: String, radius: float, height: float, at: Vector3, color: Color, segments := 8) -> MeshInstance3D:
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


func _make_rope_bridge(node_name: String, at: Vector3, length: float, width: float) -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	var plank_count := maxi(7, int(round(length / 0.42)))
	for index in plank_count:
		var ratio := float(index) / float(maxi(1, plank_count - 1))
		var x := lerpf(-length * 0.5, length * 0.5, ratio)
		var dip := -sin(ratio * PI) * 0.16
		_make_mesh_box(root, "Plank%02d" % index, Vector3(length / plank_count * 0.9, 0.16, width), Vector3(x, dip, 0), Color("c77b3d" if index % 2 == 0 else "a95f32"))
	for x in [-length * 0.5, length * 0.5]:
		for z in [-width * 0.52, width * 0.52]:
			_make_cylinder(root, "BridgePost", 0.09, 1.25, Vector3(x, 0.55, z), WOOD_DARK, 8)
	for z in [-width * 0.52, width * 0.52]:
		_make_mesh_box(root, "RopeRail", Vector3(length, 0.07, 0.07), Vector3(0, 0.92, z), Color("e1c18c"))


func _make_rock(at: Vector3, scale_value: float, node_name := "RockArt") -> void:
	var root := Node3D.new()
	root.name = node_name
	root.position = at
	add_child(root)
	for data in [
		[Vector3.ZERO, Vector3(1.0, 0.72, 0.86), Color("736b80")],
		[Vector3(scale_value * 0.52, scale_value * 0.05, -scale_value * 0.18), Vector3(0.55, 0.48, 0.62), Color("91879d")],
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


func _make_bush(at: Vector3) -> void:
	var root := Node3D.new()
	root.name = "LeafBush"
	root.position = at
	add_child(root)
	for data in [
		[Vector3(-0.42, 0.42, 0), 0.55, Color("3f9f4c")],
		[Vector3(0.3, 0.48, 0.12), 0.62, Color("65bd4f")],
		[Vector3(0, 0.68, -0.25), 0.52, Color("83d355")],
	]:
		var instance := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = float(data[1])
		mesh.height = float(data[1]) * 1.6
		mesh.radial_segments = 8
		mesh.rings = 4
		instance.mesh = mesh
		instance.position = data[0]
		instance.material_override = _material(data[2])
		root.add_child(instance)


func _make_cloud(at: Vector3, scale_value: float) -> void:
	var root := Node3D.new()
	root.name = "Cloud"
	root.position = at
	root.scale = Vector3.ONE * scale_value
	add_child(root)
	for data in [[Vector3(-0.55, 0, 0), 0.55], [Vector3.ZERO, 0.72], [Vector3(0.62, -0.02, 0.06), 0.5], [Vector3(0.08, 0.28, -0.08), 0.48]]:
		var puff := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = float(data[1])
		mesh.height = float(data[1]) * 1.45
		mesh.radial_segments = 10
		mesh.rings = 5
		puff.mesh = mesh
		puff.position = data[0]
		puff.material_override = _material(Color("f8fbff"))
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(puff)


func _make_windmill(at: Vector3) -> void:
	var root := Node3D.new()
	root.name = "StorybookWindmill"
	root.position = at
	root.rotation_degrees.y = -18
	add_child(root)
	_make_scaled_cylinder(root, "Tower", 0.72, 0.95, 2.8, Vector3(0, 1.4, 0), Color("f0d9b5"), Vector2(1.0, 1.0), 10)
	var roof := MeshInstance3D.new()
	var roof_mesh := CylinderMesh.new()
	roof_mesh.top_radius = 0.0
	roof_mesh.bottom_radius = 1.18
	roof_mesh.height = 1.15
	roof_mesh.radial_segments = 10
	roof.mesh = roof_mesh
	roof.position.y = 3.25
	roof.material_override = _material(Color("d95b3f"))
	root.add_child(roof)
	_make_mesh_box(root, "Door", Vector3(0.58, 1.05, 0.12), Vector3(0, 0.62, 0.91), Color("7a452d"))
	var hub := Node3D.new()
	hub.name = "WindmillBlades"
	hub.position = Vector3(0, 2.35, 1.08)
	hub.rotation_degrees.z = 15
	root.add_child(hub)
	for angle in [0.0, 90.0, 180.0, 270.0]:
		var radians := deg_to_rad(angle)
		var blade_position := Vector3(-sin(radians) * 0.82, cos(radians) * 0.82, 0)
		var blade := _make_mesh_box(hub, "Blade", Vector3(0.24, 1.75, 0.10), blade_position, Color("f3dfb6"))
		blade.rotation_degrees.z = angle
	var hub_mesh := _make_cylinder(hub, "Hub", 0.18, 0.24, Vector3.ZERO, Color("8a4d2f"), 10)
	hub_mesh.rotation_degrees.x = 90


func _make_waterfall(at: Vector3, width: float, height: float) -> void:
	var water := MeshInstance3D.new()
	water.name = "Waterfall"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, height, 0.10)
	water.mesh = mesh
	water.position = at
	var material := _material(Color("43c7e8aa"))
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true
	material.emission = Color("3fbfe2")
	material.emission_energy_multiplier = 0.45
	water.material_override = material
	add_child(water)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	material.metallic = 0.0
	return material


func _label_box(color: Color, border: Color, width := 2) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(12)
	box.content_margin_left = 11
	box.content_margin_right = 11
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	return box
