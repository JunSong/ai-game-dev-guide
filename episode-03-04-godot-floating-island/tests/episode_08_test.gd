extends SceneTree

const TEST_SAVE_PATH := "/tmp/ai_game_dev_episode_08_test_save.json"
const SaveManagerScript = preload("res://scripts/save_manager.gd")

var failures := 0


func _initialize() -> void:
	create_timer(15.0).timeout.connect(_on_timeout)
	call_deferred("_run")


func _on_timeout() -> void:
	push_error("EPISODE 08 FAILED: test did not reach quit() within 15 seconds")
	quit(1)


func _run() -> void:
	var save_manager = SaveManagerScript.new(TEST_SAVE_PATH)
	save_manager.clear_save()
	var packed := load("res://episode_08.tscn") as PackedScene
	_assert(packed != null, "episode 08 scene loads")
	var game = packed.instantiate()
	game.save_path_override = TEST_SAVE_PATH
	root.add_child(game)

	_assert(get_nodes_in_group("episode_08_chunk").size() == 3, "three reusable island chunks are instantiated")
	_assert(game.get_node_or_null("Bridge_StartToRidge") != null, "start-to-ridge bridge exists")
	_assert(game.get_node_or_null("Bridge_RidgeToSummit") != null, "ridge-to-summit bridge exists")
	_assert(game.get_node_or_null("Checkpoint_02A") != null, "ridge checkpoint exists")
	_assert(game.get_node_or_null("Checkpoint_02B") != null, "summit checkpoint exists")
	_assert(game.total_coins == 4, "difficulty curve requires four coins")
	_assert(game.get_node_or_null("Coin04") != null, "fourth coin is placed on the second island route")
	_assert(game.get_node("Enemy").max_health == 3, "second-island enemy has three health")
	_assert(game.get_node("Enemy").chase_speed > 4.0, "second-island enemy chases faster")
	_assert(game.navigation_region.navigation_mesh.get_polygon_count() > 0, "second-island navigation mesh contains walkable polygons")

	var player = game.get_node("Player")
	var ridge_checkpoint = game.get_node("Checkpoint_02A")
	var summit_checkpoint = game.get_node("Checkpoint_02B")
	_assert(ridge_checkpoint.activate(player), "ridge checkpoint activates")
	_assert(summit_checkpoint.activate(player), "summit checkpoint activates")
	_assert(game.active_checkpoint_id == "level_02_summit", "later checkpoint replaces the earlier respawn point")

	_assert(not game.can_finish_level(), "goal remains locked before all conditions are met")
	game.coin_count = game.total_coins
	game.has_key = true
	_assert(game.gate.try_open(true), "golden key opens the final mechanism gate")
	game.get_node("Enemy").is_defeated = true
	_assert(game.can_finish_level(), "coins, key, gate and combat unlock the goal")

	save_manager.clear_save()
	game.free()
	if failures == 0:
		print("EPISODE 08 PASSED: reusable chunks + new route + difficulty curve")
	else:
		push_error("EPISODE 08 FAILED with %s assertion(s)" % failures)
	quit(0 if failures == 0 else 1)


func _assert(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
		return
	push_error("FAIL: " + message)
	failures += 1
