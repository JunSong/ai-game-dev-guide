extends SceneTree

const TEST_SAVE_PATH := "/tmp/ai_game_dev_episode_07_test_save.json"
const SaveManagerScript = preload("res://scripts/save_manager.gd")

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var save_manager = SaveManagerScript.new(TEST_SAVE_PATH)
	save_manager.clear_save()

	var level_one_scene := load("res://episode_07.tscn") as PackedScene
	_assert(level_one_scene != null, "episode 07 level one scene loads")
	var level_one = level_one_scene.instantiate()
	level_one.save_path_override = TEST_SAVE_PATH
	level_one.auto_change_scene = false
	root.add_child(level_one)
	await process_frame
	await physics_frame
	await process_frame

	var player = level_one.get_node("Player")
	var checkpoint = level_one.get_node("Checkpoint_01")
	_assert(checkpoint.activate(player), "player activates the real Area3D checkpoint")
	await process_frame
	var checkpoint_position: Vector3 = level_one.active_checkpoint_position
	_assert(level_one.active_checkpoint_id == "level_01_mid", "checkpoint id is stored in game state")
	_assert(player.spawn_position.is_equal_approx(checkpoint_position), "respawn position moves to the checkpoint")

	var saved_after_checkpoint: Dictionary = save_manager.load_progress()
	_assert(int(saved_after_checkpoint.get("current_level", 0)) == 1, "checkpoint writes current level to JSON")
	_assert(str(saved_after_checkpoint.get("checkpoint_id", "")) == "level_01_mid", "checkpoint id survives JSON reload")

	level_one.queue_free()
	await process_frame

	var restored_level = level_one_scene.instantiate()
	restored_level.save_path_override = TEST_SAVE_PATH
	restored_level.auto_change_scene = false
	root.add_child(restored_level)
	await process_frame
	await physics_frame
	await process_frame
	var restored_position: Vector3 = restored_level.get_node("Player").global_position
	var horizontal_error := Vector2(restored_position.x, restored_position.z).distance_to(Vector2(checkpoint_position.x, checkpoint_position.z))
	_assert(horizontal_error < 0.05 and absf(restored_position.y - checkpoint_position.y) < 0.6, "fresh scene instance restores player at saved checkpoint")

	var next_scene: String = restored_level.complete_current_level(false)
	_assert(next_scene == "res://episode_07_level_02.tscn", "level one resolves the real level two scene")
	var saved_after_goal: Dictionary = save_manager.load_progress()
	_assert(int(saved_after_goal.get("current_level", 0)) == 2, "level completion advances save data to level two")
	_assert(1 in saved_after_goal.get("completed_levels", []), "completed level list contains level one")

	restored_level.queue_free()
	await process_frame

	var level_two_scene := load(next_scene) as PackedScene
	_assert(level_two_scene != null, "saved destination scene loads")
	var level_two = level_two_scene.instantiate()
	level_two.save_path_override = TEST_SAVE_PATH
	level_two.auto_change_scene = false
	root.add_child(level_two)
	await process_frame
	await physics_frame
	await process_frame
	_assert(level_two.level_id == 2, "second playable level runs with level id two")
	_assert(level_two.completed_levels.has(1), "second level restores completed level history")

	save_manager.clear_save()
	level_two.queue_free()
	await process_frame
	if failures == 0:
		print("EPISODE 07 PASSED: checkpoint + JSON save + reload + level transition")
	else:
		push_error("EPISODE 07 FAILED with %s assertion(s)" % failures)
	quit(0 if failures == 0 else 1)


func _assert(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
		return
	push_error("FAIL: " + message)
	failures += 1
