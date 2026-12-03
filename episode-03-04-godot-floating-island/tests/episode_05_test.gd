extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed_scene := load("res://main.tscn") as PackedScene
	_assert(packed_scene != null, "main.tscn can be loaded as the episode 05 checkpoint")
	var game := packed_scene.instantiate()
	root.add_child(game)
	await process_frame
	await physics_frame
	await process_frame

	var player := game.get_node("Player") as TutorialPlayer
	var enemy := game.get_node("Enemy") as PatrolEnemy
	_assert(player.max_health == 3 and player.health == 3, "player starts with three health points")
	_assert(player.get_node_or_null("VisualRoot/AttackArea") != null, "player attack area exists")
	_assert(enemy.max_health == 2 and enemy.health == 2, "enemy starts with two health points")

	var first_hit: bool = player.take_damage(1, enemy.global_position)
	_assert(first_hit and player.health == 2, "enemy contact damage removes one health point")
	var blocked_hit: bool = player.take_damage(1, enemy.global_position)
	_assert(not blocked_hit and player.health == 2, "invulnerability blocks repeated immediate damage")
	player.invulnerability_remaining = 0.0
	player.take_damage(2, enemy.global_position)
	_assert(player.health == 0 and player.is_dead, "zero health enters the death state")
	player.reset_combat_state()
	_assert(player.health == 3 and not player.is_dead, "combat reset restores player health")

	var first_attack: bool = enemy.take_damage(1, player.global_position)
	_assert(first_attack and enemy.health == 1 and not enemy.is_defeated, "first attack damages the enemy")
	var final_attack: bool = enemy.take_damage(1, player.global_position)
	_assert(final_attack and enemy.health == 0 and enemy.is_defeated, "second attack defeats the enemy")
	_assert(not enemy.get_node("VisualRoot").visible, "defeated enemy visual is hidden")

	if failures == 0:
		print("EPISODE 05 PASSED: attack + health + invulnerability + death + enemy defeat")
	else:
		push_error("EPISODE 05 FAILED with %s assertion(s)" % failures)
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)


func _assert(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
		return
	push_error("FAIL: " + message)
	failures += 1
