extends "res://scripts/main.gd"
class_name Episode08Game

const IslandChunkScript = preload("res://scripts/island_chunk.gd")

const EPISODE_08_OBSTACLE_CELLS := [
	Vector2i(-5, 1),
	Vector2i(0, -1),
	Vector2i(4, 1),
	Vector2i(6, -1),
]

var checkpoints: Array[Node] = []


func _ready() -> void:
	total_coins = 4
	super._ready()
	if objective_label != null:
		objective_label.text = "目标：穿过三段浮岛，收集 4 枚金币并完成最终战斗"
	if progress_label != null:
		progress_label.text = "金币：0 / 4 · 钥匙：未获得"
	if win_panel != null and win_panel.get_child_count() > 0:
		var win_label := win_panel.get_child(0) as Label
		win_label.text = "第二座浮岛挑战完成！\n模块复用、路线变化与难度曲线已验证"


func _build_islands() -> void:
	_add_chunk(
		"START",
		Vector3(-9, 0, 1),
		Vector3(10, 1, 10),
		Color("77cb4f"),
		Color("71627b"),
		[Vector3(-2, 0, 2), Vector3(2.2, 0, -2.1)]
	)
	_add_chunk(
		"RIDGE",
		Vector3(0, 0, -1),
		Vector3(7, 1, 8),
		Color("57b84b"),
		Color("655871"),
		[Vector3(0.2, 0, 0.1), Vector3(2.1, 0, -2.1)]
	)
	_add_chunk(
		"SUMMIT",
		Vector3(10, 0, 1),
		Vector3(8, 1, 10),
		Color("8bd454"),
		Color("74637f"),
		[Vector3(-2.0, 0, 2.2), Vector3(1.8, 0, -2.0)]
	)
	_make_static_box("Bridge_StartToRidge", Vector3(2.5, 0.5, 1.6), Vector3(-3.9, -0.22, -1), Color("b96d32"), false)
	_make_static_box("Bridge_RidgeToSummit", Vector3(3.2, 0.5, 1.35), Vector3(4.8, -0.22, 0), Color("a8602d"), false)
	_make_rope_bridge("BridgeArt_StartToRidge", Vector3(-3.9, 0.03, -1), 2.7, 1.6)
	_make_rope_bridge("BridgeArt_RidgeToSummit", Vector3(4.8, 0.03, 0), 3.4, 1.35)


func _add_chunk(
	identifier: String,
	at: Vector3,
	size: Vector3,
	ground_color: Color,
	cliff_color: Color,
	obstacles: Array[Vector3]
) -> void:
	var chunk = IslandChunkScript.new()
	chunk.configure(identifier, at, size, ground_color, cliff_color, obstacles)
	add_child(chunk)


func _is_walkable_cell(cell: Vector2i) -> bool:
	var on_start := cell.x >= -7 and cell.x <= -2 and cell.y >= -2 and cell.y <= 2
	var on_ridge := cell.x >= -1 and cell.x <= 1 and cell.y >= -2 and cell.y <= 1
	var on_summit := cell.x >= 3 and cell.x <= 7 and cell.y >= -2 and cell.y <= 2
	var on_bridge := (cell.x == 2 and cell.y == 0) or (cell.x == -2 and cell.y == -1)
	return (on_start or on_ridge or on_summit or on_bridge) and not EPISODE_08_OBSTACLE_CELLS.has(cell)


func _build_navigation_mesh() -> void:
	var navigation_mesh := NavigationMesh.new()
	navigation_mesh.agent_radius = 0.48
	navigation_mesh.agent_height = 1.1
	navigation_mesh.cell_size = 0.25
	navigation_mesh.cell_height = 0.25

	var min_x := -7
	var max_x := 8
	var min_z := -3
	var max_z := 3
	var z_count := max_z - min_z + 1
	var vertices := PackedVector3Array()
	for grid_x in range(min_x, max_x + 1):
		for grid_z in range(min_z, max_z + 1):
			vertices.append(Vector3(grid_x * CELL_SIZE - CELL_SIZE * 0.5, 0.05, grid_z * CELL_SIZE - CELL_SIZE * 0.5))
	navigation_mesh.vertices = vertices

	for cell_x in range(min_x, max_x):
		for cell_z in range(min_z, max_z):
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
	for tree_position in [
		Vector3(-12.2, 0, -2.9), Vector3(-6.8, 0, 4.3),
		Vector3(-1.6, 0, -4.2), Vector3(1.8, 0, 2.2),
		Vector3(8.2, 0, 4.4), Vector3(12.6, 0, -3.0),
	]:
		_make_tree(tree_position)
	for flower_position in [
		Vector3(-11, 0.05, 3), Vector3(-6, 0.05, -2),
		Vector3(-2, 0.05, 1), Vector3(7, 0.05, -2.8), Vector3(12, 0.05, 3),
	]:
		_make_flower(flower_position)
	for bush_position in [
		Vector3(-11.8, 0, 3.6), Vector3(-6.2, 0, -3.2),
		Vector3(-1.0, 0, 2.3), Vector3(7.2, 0, 3.8), Vector3(12.2, 0, 2.5),
	]:
		_make_bush(bush_position)
	for rock_position in [Vector3(-7.8, 0, -3.4), Vector3(0.6, 0, 2.5), Vector3(9.0, 0, -3.3)]:
		_make_rock(rock_position, 0.42)
	_make_windmill(Vector3(-9.0, 0, -2.35))
	_make_waterfall(Vector3(-7.0, -1.65, 5.0), 1.5, 3.2)
	_make_cloud(Vector3(-12.0, 8.0, -12.0), 1.8)
	_make_cloud(Vector3(9.5, 9.5, -14.0), 2.1)


func _build_goal() -> void:
	var goal_root := Node3D.new()
	goal_root.name = "Goal"
	goal_root.position = Vector3(12.3, 0, 1.5)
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
	_add_checkpoint("level_02_ridge", Vector3(-2.0, 0.0, 1.8), "Checkpoint_02A")
	_add_checkpoint("level_02_summit", Vector3(7.2, 0.0, -2.2), "Checkpoint_02B")
	checkpoint = checkpoints[0]


func _add_checkpoint(checkpoint_id: String, at: Vector3, node_name: String) -> void:
	var item = CheckpointScript.new()
	item.name = node_name
	item.checkpoint_id = checkpoint_id
	item.position = at
	item.activated.connect(_on_checkpoint_activated)
	add_child(item)
	checkpoints.append(item)


func _build_episode_06_items() -> void:
	var coin_positions := [
		Vector3(-11.2, 1.0, -2.4),
		Vector3(-5.7, 1.0, 3.4),
		Vector3(0.7, 1.0, 2.1),
		Vector3(11.0, 1.0, -2.8),
	]
	for index in coin_positions.size():
		var coin = CollectibleScript.new()
		coin.name = "Coin%02d" % (index + 1)
		coin.setup("coin", coin_positions[index])
		coin.collected.connect(_on_collectible_collected)
		add_child(coin)

	var key = CollectibleScript.new()
	key.name = "GoldenKey"
	key.setup("key", Vector3(1.9, 1.0, -3.6))
	key.collected.connect(_on_collectible_collected)
	add_child(key)

	gate = GateScript.new()
	gate.name = "MechanismGate"
	gate.position = Vector3(6.2, 0.0, 0.0)
	gate.opened.connect(_on_gate_opened)
	add_child(gate)


func _on_goal_body_entered(body: Node3D) -> void:
	super._on_goal_body_entered(body)
	if body.is_in_group("player") and level_completed and objective_label != null:
		objective_label.text = "第二座浮岛完成：模块复用、路线变化与难度曲线已验证"
