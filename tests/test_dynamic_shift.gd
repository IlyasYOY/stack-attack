extends RefCounted

const STEP := StackSimulation.STEP
const DASH := {"dash_pressed": true}


static func _empty() -> StackSimulation:
	var game := StackSimulation.new()
	game.crates.clear()
	game.ground_items.clear()
	game.cranes_enabled = false
	game.player.x = 4.0
	return game


static func run(check: Callable) -> void:
	_dash(check)
	_starts(check)
	_deliveries(check)
	_loads(check)
	_progression(check)
	_contacts(check)
	_replay(check)
	_score_history(check)


static func _dash(check: Callable) -> void:
	for direction in [-1, 1]:
		for fps in [30, 60, 144]:
			var game := _empty()
			for i in range(fps):
				game.advance(1.0 / fps, 0 if i > 0 else direction, false, false, false, DASH if i == 0 else {})
			check.call(absf(game.player.x - (4 + 2 * direction)) < 0.0001 and game.ticks == 120,
				"Dash distance and tick count at %d FPS" % fps)
			check.call(absf(game.dash_cooldown - 0.4 - STEP) < 0.001, "Cooldown follows fixed ticks")
		var wall := _empty()
		wall.player.x = 0.2 if direction < 0 else 9.2
		wall.advance(.3, direction, false, false, false, DASH)
		check.call(wall.player.x >= 0 and wall.player.x + wall.tuning.player_width <= 10.001, "Dash stops at either wall")
	for material in ["wood", "metal", "pair", "spring", "tools"]:
		var game := _empty()
		var box := game.add_crate(5, 10, 0, -1, "metal" if material == "metal" else "wood")
		if material == "pair":
			game.add_crate(6, 10)
		elif material in ["spring", "tools"]:
			box.special = material
		game.strong_arms_charges = 1
		game.advance(.24, 0, false, false, false, DASH)
		check.call(box.x == 6 and game.player.x + game.tuning.player_width <= 5.001,
			"Dash starts one safe boosted cell for " + material)
		check.call(game.strong_arms_charges == (0 if material in ["metal", "pair"] else 1),
			"Only iron and a pair spend the final charge")
	var metal := _empty()
	metal.add_crate(5, 10, 0, -1, "metal")
	metal.advance(.2, 0, false, false, false, DASH)
	check.call(metal.crates[0].x == 5 and metal.player.x < 4.45, "No iron push without strong arms")
	var boost := _empty()
	boost.speed_boots_charges = 1
	boost.advance(0.25, 0, false, false, false, {"dash_pressed": true, "speed_held": true})
	check.call(absf(boost.player.x - 7) < 0.001 and boost.speed_boots_charges == 0, "Boost extends a single dash")
	var cap := _empty()
	cap.watch_cap_time = 3.0
	cap.advance(0.16, 0, false, false, false, {"dash_pressed": true, "watch_held": true})
	check.call(cap.player.x > 4.8 and cap.player.x < 5.1 and cap.dash_cooldown > 1.3, "Cap slows dash and recovery")
	var jump := _empty()
	jump.boots_equipped = true
	jump.boots_charges = 1
	jump.advance(.12, 0, true)
	jump.advance(.2, 0, false, false, false, DASH)
	check.call(jump.air_dash_used and jump.player_velocity.y < 0, "Air dash preserves rise")
	jump.dash_cooldown = 0
	check.call(not jump.dash_ready(), "Air dash locks before landing")
	jump.advance(STEP, 0, true)
	check.call(jump.dash_ready() and jump.boots_charges == 0, "Rocket kick resets the air restriction")
	var caught := _empty()
	caught.add_trap(5, 11).phase = "open"
	caught.advance(.2, 0, false, false, false, DASH)
	check.call(caught.loss_reason == "trap", "Dash has no trap immunity")
	var crush := _empty()
	crush.add_crate(5, 8.8, 6)
	crush.advance(.2, 0, false, false, false, DASH)
	check.call(crush.loss_reason == "crushed", "Dash has no crush immunity")
	var held := _empty()
	held.gloves_charges = 1
	held.advance(STEP, 1, false, true, false, DASH)
	check.call(held.dash_cooldown == 0, "Pull takes precedence")


static func _starts(check: Callable) -> void:
	var layouts := {}
	for seed_value in range(64):
		var game := StackSimulation.new(null, seed_value)
		layouts[str(game.deliveries.start)] = true
		check.call(game.ground_items.size() == 2 and game.ground_items[0].kind != game.ground_items[1].kind,
			"Two different tools at the start")
		check.call(game.crates.size() == 3 and game.crates.all(func(c): return c.x < 3 or c.x >= 7),
			"Both trays accessible on foot")
		check.call(game.cranes.all(func(c): return c.release_column not in [4,5]), "No opening drop at spawn")
		var selected: Dictionary = game.ground_items[seed_value % 2]
		game.player.x = selected.x - 0.28
		check.call(game.pick_up_nearest() == selected.kind and game.ground_items.is_empty()
			and game.pick_up_nearest().is_empty(), "Only one item per tray")
		game.reset(seed_value)
		check.call(game.clockwork.level.values().max() == 0 and game.rewards.retracting.is_empty(), "No carry-over")
	check.call(layouts.size() == 6, "All six opening layouts available")
	var opening := StackSimulation.new()
	var x := float(opening.ground_items[0].x)
	var crate := opening.add_crate(floorf(x), 9, 3)
	opening.advance(0.6, 0)
	check.call(opening.crates.has(crate) and crate.y == 10 and opening.ground_items.size() == 2, "Trays are not physical")
	opening.crates.clear()
	for i in range(10):
		opening.add_crate(i, 10)
	opening.advance(.6, 0)
	check.call(opening.ground_items.all(func(item): return not item.get("opening", false)), "Unused opening expires")


static func _deliveries(check: Callable) -> void:
	var game := _empty()
	var planner := game.deliveries
	var seen := {}
	for batch in range(26):
		var original := planner.pattern
		seen[original] = true
		check.call(planner.remaining >= 6 and planner.remaining <= 10, "Bounded batch")
		for i in range(planner.remaining):
			planner.delivered("")
		check.call(planner.pattern != original, "No repeated pattern across bags")
	check.call(seen.size() == 5 and is_equal_approx(game.delivery_rate(), 1.6), "All patterns and bounded difficulty")
	game.tuning.pattern_chance = 1.0
	planner.pattern = StackDeliveries.Pattern.CENTER
	for i in range(8):
		game.add_crate(4, 10-i)
	for i in range(30):
		check.call(planner.column(0, game.crates, false) in [3,5,6], "Never prefer a tower over seven high")
	planner.pattern = StackDeliveries.Pattern.PAIRS
	check.call(planner.column(2, [], false) == planner.column(7, [], false), "Paired loading")
	for seed_value in range(24):
		game.reset(seed_value)
		game.ground_items.clear()
		game.crates.clear()
		for i in range(10):
			var crane: Dictionary = game.cranes[i%2]
			crane.x = crane.release_column + 0.5
			game._try_crane_release(i%2)
			check.call(game.crates[0].special == crane.special and game.crates[0].tools == crane.tools,
				"Carry the special and actual tools through release")
			game.crates.clear()
			game._enter_crane(crane)
		check.call(game.deliveries.special_delivered, "Special within ten drops")
	game.deliveries.overload_pending = true
	check.call(game.deliveries.cargo(0.04) == "metal" and game.deliveries.cargo(0.6) == "tools"
		and game.deliveries.cargo(0.6) == "wood", "Overload converts only its first wooden load")


static func _loads(check: Callable) -> void:
	var game := _empty()
	game.add_crate(4, 10).special = "spring"
	game.player.y = 7
	game.grounded = false
	game.advance(.5, 0)
	check.call(game.crates[0].special == "" and game.player_velocity.y < 0, "A landing releases the spring")
	game.advance(.42, 0)
	check.call(absf(game.player.y - 6.12) < .04, "Spring reaches three cells")
	game.advance(.8, 0)
	check.call(game.grounded and game.player_velocity.y == 0, "Spring spent after one use")
	game = _empty()
	var crate := game.add_crate(4, 10)
	crate.special = "tools"
	crate.tools = ["gloves", "boots"]
	game._destroy_crate(crate)
	game.advance(.55, 0)
	game.mallet_charges = 1
	game.player.x = game.ground_items[0].x - .28
	check.call(game.pick_up_nearest() == "gloves" and game.ground_items.size() == 1
		and game.ground_items[0].kind == "mallet" and game.ground_items[0].charges == 1,
		"Tool choice preserves exchanged item and removes alternative")
	for kind in game.CAPACITIES:
		game = _empty()
		game.add_ground_item(kind, 4.3, 11, 1)
		game.pick_up_nearest()
		game._recharge()
		check.call(game.equipped_charges(kind) == 2, "Recover exactly one unit of " + kind)


static func _progression(check: Callable) -> void:
	const Boards = preload("res://game/qa_demo_boards.gd")
	var game := _empty()
	Boards.prepare_release(game, "flywheels")
	game.advance(2.2, 0)
	check.call(game.state == "playing" and game.broken_crates == 1 and game.crates.any(
		func(c): return c.x == 5 and c.y == 10), "Automatic guard and loader")
	game = _empty()
	game.clockwork.wind("feet")
	game.advance(1.2, 0, false, false, false, DASH)
	check.call(game.dash_ready(), "Foot gear recharges movement faster")
	Boards.prepare_release(game, "recharge")
	game.advance(1.1, 0)
	check.call(game.score == 300 and game.clockwork.level.values().min() == 2
		and game.helmet_charges == 5 and game.gloves_charges == 4 and game.boots_charges == 6,
		"Two overload rows restore both charges and flywheel levels")
	game = _empty()
	game.player.y -= 5
	for row in range(5):
		for col in range(10):
			game.add_crate(col, 10-row, 0, -1, "metal")
	game.advance(2.6, 0)
	check.call(game.score == 1400 and game.best_combo == 5, "Score multiplier caps at four")


static func _contacts(check: Callable) -> void:
	var game := _empty()
	game.repair.fallen.append({"position": Vector2(4.9, game.player.y - StackCraneRepair.FALL_HALF_HEIGHT - 0.21),
		"vy": 6.0, "crane": 0})
	game.advance(.2, 1, false, false, false, DASH)
	check.call(game.loss_reason == "mechanic", "No protection from a mechanic during a dash")
	game = _empty()
	game.hunting_boots_charges = 1
	game.add_trap(5, 11).phase = "open"
	game.advance(.12, 1, false, false, false, DASH)
	game.dash_cooldown = 0
	check.call(game.trap_hold_time > 0 and not game.dash_ready() and game.dash_remaining == 0,
		"Trap stops dash even with hunting boots")
	game = _empty()
	game.add_crate(5, 10).special = "spring"
	game.advance(.2, 1, false, false, false, DASH)
	check.call(game.crates[0].special == "spring" and game.grounded, "Side dash does not trigger a spring")
	game.player = Vector2(6.1, 7)
	game.grounded = false
	game.boots_equipped = true
	game.boots_charges = 1
	game.helmet_charges = 1
	game.advance(.47, 0)
	check.call(game.player_velocity.y < 0 and game.boots_charges == 1, "Spring leaves rocket charge untouched")
	game.add_crate(6, game.player.y - 1.25)
	game.advance(.05, 0)
	check.call(game.helmet_charges == 0 and game.broken_crates == 1, "Helmet breaks wood during bounce")
	game.advance(STEP, 0, true)
	check.call(game.boots_charges == 0 and game.player_velocity.y < 0, "Rocket kick after bounce")
	game = _empty()
	for col in range(10):
		var crate := game.add_crate(col, 10, 0, -1, "wood" if col in [1,8] else "metal")
		if crate.material == "wood":
			crate.special = "tools"
			crate.tools = ["helmet", "boots"]
	game.player.y -= 1
	game.advance(STEP, 0)
	check.call(not game.dash_ready(), "Receiver owns the field during a clear")
	game.advance(.75, 0, false, false, false, DASH)
	check.call(game.dash_cooldown == 0 and game.ground_items.size() == 4, "Each tool crate opens once on clear")
	game.player.x = game.ground_items[0].x - .28
	game.pick_up_nearest()
	check.call(game.ground_items.size() == 2 and game.ground_items[0].choice == game.ground_items[1].choice,
		"Choosing from one tray keeps the other pair intact")


static func _replay(check: Callable) -> void:
	var reference := []
	for fps in [30, 60, 144]:
		var game := StackSimulation.new(null, 7481)
		var frames := []
		for second in range(16):
			var axis := 1 if second % 2 == 0 else -1
			for i in range(fps):
				game.advance(1.0 / fps, axis, i == 0 and second % 3 == 1, false, false,
					DASH if i == 0 and second % 2 == 0 else {})
			frames.append([game.ticks, game.state, game.player, game.player_velocity, game.dash_cooldown,
				game.cranes.duplicate(true), game.crates.duplicate(true), game.ground_items.duplicate(true),
				game.score, game.deliveries.count])
			if game.state == "over":
				break
		if reference.is_empty():
			reference = frames
		check.call(frames == reference, "Seeded movement and deliveries match at %d FPS" % fps)


static func _score_history(check: Callable) -> void:
	var path := "user://test-dynamic-shift-%d.json" % Time.get_ticks_usec()
	var old := {"ended_at": "2026-11-15T19:30:20", "duration_ms": 8100, "score": 900,
		"lines": 9, "crates": 90, "best_combo": 1, "reason": "crushed", "broken_crates": 2}
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": 3, "matches": [old], "language": "es"}))
	file.close()
	var profile := StackProfile.new(path)
	var current := old.duplicate()
	current.score_rules = StackSimulation.SCORE_RULES
	current.score = 300
	current.lines = 2
	current.crates = 20
	current.best_combo = 2
	profile.add_match(current)
	var restored := StackProfile.new(path)
	var stats := restored.statistics()
	check.call(restored.matches == [current, old] and stats.best_score == 300
		and stats.legacy_best_score == 900 and restored.language == "es", "Separate score records survive reload")
	DirAccess.remove_absolute(path)
