extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed_scene := load("res://episode_06.tscn") as PackedScene
	_assert(packed_scene != null, "episode_06.tscn loads as the frozen episode 06 checkpoint")
	var game := packed_scene.instantiate()
	root.add_child(game)
	await process_frame
	await physics_frame
	await process_frame

	var player = game.get_node("Player")
	var enemy = game.get_node("Enemy")
	var gate = game.get_node("MechanismGate")
	var coin_01 = game.get_node("Coin01")
	var coin_02 = game.get_node("Coin02")
	var coin_03 = game.get_node("Coin03")
	var key = game.get_node("GoldenKey")

	_assert(game.total_coins == 3 and game.coin_count == 0, "episode starts with three uncollected coins")
	_assert(not game.has_key and not gate.is_open, "key and mechanism gate start locked")
	_assert(not game.can_finish_level(), "goal cannot finish before collecting requirements")

	_assert(coin_01.collect(player), "first coin can be collected")
	_assert(game.coin_count == 1, "coin signal increments HUD state")
	_assert(not coin_01.collect(player), "the same coin cannot be collected twice")

	_assert(key.collect(player), "golden key can be collected")
	_assert(game.has_key and gate.is_open, "key signal opens the mechanism gate")
	await physics_frame
	_assert(gate.gate_collision.disabled, "opened gate disables its blocking collision")

	coin_02.collect(player)
	coin_03.collect(player)
	_assert(game.coin_count == 3, "all three coins are counted")
	_assert(not game.can_finish_level(), "enemy still blocks final completion")

	enemy.take_damage(1, player.global_position)
	enemy.take_damage(1, player.global_position)
	_assert(enemy.is_defeated, "episode 05 combat still defeats the enemy")
	_assert(game.can_finish_level(), "coins + key + open gate + defeated enemy unlock the goal")

	if failures == 0:
		print("EPISODE 06 PASSED: coins + key + gate + completion conditions")
	else:
		push_error("EPISODE 06 FAILED with %s assertion(s)" % failures)
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)


func _assert(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
		return
	push_error("FAIL: " + message)
	failures += 1
