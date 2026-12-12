class_name StackDeliveries
extends RefCounted
## Plan at the depot. Only a successful release advances the batch.
enum Pattern { RANDOM, EDGES, CENTER, STAIRS, PAIRS }

const STARTS := [[0, 1, 8], [9, 8, 1], [1, 1, 7], [8, 8, 2], [0, 2, 9], [9, 7, 0]]
var tuning: StackTuning
var pattern := Pattern.RANDOM
var remaining: int
var count := 0
var special_delivered := false
var overload_pending := false
var _rng := RandomNumberGenerator.new()
var _bag := []
var _last := -1
var _pair := -1
var _direction := 1
var start: Array


func _init(config: StackTuning, seed_value: int) -> void:
	tuning = config
	_rng.seed = seed_value ^ 0x753a11
	start = STARTS[_rng.randi_range(0, STARTS.size() - 1)]
	remaining = _rng.randi_range(tuning.batch_min, tuning.batch_max)


func delivered(special: String) -> void:
	count += 1
	special_delivered = special_delivered or special != ""
	remaining -= 1
	if remaining > 0:
		return
	if _bag.is_empty():
		_bag = Pattern.values()
	var index := _rng.randi_range(0, _bag.size() - 1)
	if _bag[index] == pattern:
		index = (index + 1) % _bag.size()
	pattern = _bag.pop_at(index)
	remaining = _rng.randi_range(tuning.batch_min, tuning.batch_max)
	_last = -1
	_pair = -1


func column(random_column: int, crates: Array[Dictionary], first_pass: bool) -> int:
	if first_pass and tuning.columns == 10 and random_column in [4, 5]:
		return 2 if random_column == 4 else 7
	if pattern == Pattern.RANDOM or _rng.randf() >= tuning.pattern_chance:
		return random_column
	var heights := PackedInt32Array()
	heights.resize(tuning.columns)
	for crate in crates:
		if absf(float(crate.vy)) < 0.01:
			heights[clampi(roundi(crate.x), 0, tuning.columns-1)] += 1
	var allowed := []
	for col in range(tuning.columns):
		if heights[col] > tuning.tower_limit:
			continue
		if pattern == Pattern.EDGES and col >= 3 and col < tuning.columns - 3:
			continue
		if pattern == Pattern.CENTER and absf(col + 0.5 - tuning.columns * 0.5) > 2:
			continue
		allowed.append(col)
	if allowed.is_empty():
		return random_column
	var chosen := int(allowed[_rng.randi_range(0, allowed.size() - 1)])
	if pattern == Pattern.STAIRS:
		if _last >= 0:
			if not allowed.has(_last + _direction):
				_direction *= -1
			if allowed.has(_last + _direction):
				chosen = _last + _direction
		_last = chosen
	elif pattern == Pattern.PAIRS:
		if allowed.has(_pair):
			chosen = _pair
			_pair = -1
		else:
			_pair = chosen
	return chosen


func cargo(roll: float) -> String:
	# Two loads may already be travelling. Reserve the next two if necessary.
	var guarantee := count >= 8 and not special_delivered
	if roll < tuning.iron_chance and not guarantee:
		return "metal"
	if overload_pending:
		overload_pending = false
		return "tools"
	if roll < tuning.iron_chance + tuning.spring_chance:
		return "spring"
	if guarantee or roll < tuning.iron_chance + tuning.spring_chance + tuning.tools_chance:
		return "tools"
	return "wood"
