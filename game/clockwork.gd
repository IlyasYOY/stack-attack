class_name StackClockwork
extends RefCounted
## Run-local flywheels. Trays start one immediately. The receiver winds
## the equipped slots, and a spent item leaves its flywheel behind.
const MAX_LEVEL := 3
var level := {"head": 0, "hands": 0, "feet": 0}
var guard_wait := 0.0
var loader_wait := 0.0
var flashes: Array[Dictionary] = []


func wind(slot: String) -> void:
	level[slot] = mini(MAX_LEVEL, int(level[slot]) + 1)


func advance(game: StackSimulation) -> void:
	while not flashes.is_empty() and game.ticks - int(flashes.front().tick) >= 33:
		flashes.pop_front()
	if level.head > 0:
		guard_wait = maxf(0, guard_wait - game.STEP)
		if guard_wait <= 0:
			_guard(game)
	if level.hands > 0:
		loader_wait = maxf(0, loader_wait - game.STEP)
		if loader_wait <= 0 and game.ticks % 12 == 0:
			_load(game)


func _fire(game: StackSimulation, slot: String, box: Dictionary) -> void:
	flashes.append({"slot": slot, "at": Vector2(box.x, box.y) + Vector2.ONE * 0.5, "tick": game.ticks})
	game.events.append({"type": "flywheel", "slot": slot})


func _guard(game: StackSimulation) -> void:
	# Intercept the closest inbound wooden load above the cap. A contact
	# already at head height still resolves through the ordinary hit rules.
	var target := {}
	var nearest := 1.6
	for box in game.crates:
		var gap := game.player.y - float(box.y) - 1.0
		if box.material == "metal" or box.vy < 1.0 or gap < 0.1 or gap >= nearest:
			continue
		if not game._overlap(box.x, 1, game.player.x, game.tuning.player_width):
			continue
		nearest = gap
		target = box
	if not target.is_empty():
		_fire(game, "head", target)
		game._destroy_crate(target)
		guard_wait = game.tuning.guard_interval / (1 + 0.5 * (int(level.head) - 1))


func _load(game: StackSimulation) -> void:
	# Only nudge a loose top crate into a completely empty column.
	# Never displace a support, a moving load, or a box the player holds.
	if game.is_pulling() or game.grabbed_crate_id >= 0 or game.is_strong_pushing():
		return
	var tops := {}
	for box in game.crates:
		if absf(box.x - box.target_x) > game.EPS or absf(box.x - roundf(box.x)) > game.EPS:
			return
		var col := roundi(box.x)
		if not tops.has(col) or box.y < tops[col].y:
			tops[col] = box
	for col in tops:
		var box: Dictionary = tops[col]
		if box.material != "wood" or box.vy != 0 or box.y >= game.tuning.rows - 1:
			continue
		if not game.crates.any(func(base: Dictionary) -> bool:
				return base.x == box.x and base.y == box.y + 1 and base.vy == 0):
			continue
		if absf(game.player.x + game.tuning.player_width * 0.5 - (col + 0.5)) > 2.5 + int(level.hands):
			continue
		for side in [-1, 1]:
			var dest := int(col) + int(side)
			if dest < 0 or dest >= game.tuning.columns or tops.has(dest):
				continue
			if game._overlap(mini(col, dest), 2.0, game.player.x, game.tuning.player_width, 0.0):
				continue
			_fire(game, "hands", box)
			box.target_x = float(dest)
			box.impulse = true
			loader_wait = game.tuning.loader_interval / (1 + 0.5 * (int(level.hands) - 1))
			return
