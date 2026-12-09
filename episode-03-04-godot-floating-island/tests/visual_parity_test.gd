extends SceneTree

var failures := 0


func _initialize() -> void:
	create_timer(15.0).timeout.connect(_on_timeout)
	call_deferred("_run")


func _on_timeout() -> void:
	push_error("VISUAL PARITY FAILED: test did not reach quit() within 15 seconds")
	quit(1)


func _run() -> void:
	var packed := load("res://main.tscn") as PackedScene
	_assert(packed != null, "published scene loads")
	var game = packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var world_environment := game.get_node_or_null("WorldEnvironment") as WorldEnvironment
	_assert(world_environment != null, "storybook world environment exists")
	if world_environment != null and world_environment.environment != null:
		var environment := world_environment.environment
		_assert(environment.background_mode == Environment.BG_SKY, "blue procedural sky replaces the white backdrop")
		_assert(environment.adjustment_enabled, "art-direction color grading is enabled")
		_assert(environment.adjustment_brightness < 1.0, "exposure is reduced below the washed-out prototype")
		_assert(environment.adjustment_saturation > 1.0, "video palette saturation is restored")

	_assert(game.get_node_or_null("IslandChunk_START/GrassTop") != null, "start island has a rounded grass layer")
	_assert(game.get_node_or_null("IslandChunk_START/WarmSoil") != null, "start island has a warm soil rim")
	_assert(game.get_node_or_null("IslandChunk_START/RockCliff") != null, "start island has a tapered rock cliff")
	_assert(game.get_node_or_null("BridgeArt_StartToRidge") != null, "first bridge uses the wooden rope-bridge art")
	_assert(game.get_node_or_null("StorybookWindmill") != null, "video windmill landmark is represented in the level")
	_assert(game.get_node_or_null("Waterfall") != null, "video waterfall landmark is represented in the level")
	_assert(game.get_node_or_null("Player/VisualRoot/Cap") != null, "player uses the red-hatted hero silhouette")
	_assert(game.get_node_or_null("Player/VisualRoot/Scarf") != null, "player includes the red scarf from the video")
	_assert(game.get_node_or_null("Enemy/VisualRoot/SlimeBody") != null, "enemy uses the rounded purple slime silhouette")
	_assert(game.camera != null and game.camera.size <= 17.0, "camera is tightened around the illustrated play space")

	game.free()
	if failures == 0:
		print("VISUAL PARITY PASSED: published game follows the video art direction")
	else:
		push_error("VISUAL PARITY FAILED with %s assertion(s)" % failures)
	quit(0 if failures == 0 else 1)


func _assert(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
		return
	push_error("FAIL: " + message)
	failures += 1
