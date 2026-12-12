class_name StackRewards
extends RefCounted
## A choice is a pair of existing items sharing a retractable base.
const START := ["boots", "speed_boots", "spring_boots", "gloves", "strong_arms", "helmet", "mallet"]
var _rng := RandomNumberGenerator.new()
var _next := 0
var retracting: Array[Dictionary] = []


func _init(seed_value: int) -> void:
	_rng.seed = seed_value ^ 0x1645f9


func pair(pool: Array) -> Array:
	var choices := pool.duplicate()
	return [choices.pop_at(_rng.randi_range(0, choices.size()-1)),
		choices[_rng.randi_range(0, choices.size()-1)]]


func present(game, kinds: Array, center: Vector2, opening := false) -> void:
	_next += 1
	var spacing := 1.65 if opening else 0.84
	var x := clampf(center.x, spacing + 0.35, game.tuning.columns - spacing - 0.35)
	for index in range(2):
		var target := x + (index * 2 - 1) * spacing
		var item: Dictionary = game.add_ground_item(kinds[index], target if opening else center.x, center.y)
		item.choice = _next
		item.opening = opening
		item.destination = target
		item.born = game.ticks
		item.vy = 0.0 if opening else -5.0


func retire(items: Array[Dictionary], tick: int, picked: Dictionary = {}) -> void:
	for item in items.duplicate():
		if not item.has("choice"):
			continue
		if picked.is_empty():
			if not item.opening:
				continue
		elif item.choice != picked.choice or item.id == picked.id:
			continue
		retracting.append({"kind": item.kind, "x": item.x, "y": item.y, "tick": tick})
		items.erase(item)
	for key in ["choice", "opening", "destination"]:
		picked.erase(key)


func advance(tick: int) -> void:
	while not retracting.is_empty() and tick - int(retracting.front().tick) >= 24:
		retracting.pop_front()
