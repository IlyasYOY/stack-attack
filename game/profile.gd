class_name StackProfile
extends RefCounted
const SAVE_PATH := "user://stack-attack-profile-v1.json"
const SAVE_VERSION := 4
const LANGUAGES := ["system", "en", "ru", "es"]
const MATCH_METRICS := ["duration_ms", "score", "lines", "crates", "best_combo"]
const MAX_EXACT_JSON_INTEGER := 9007199254740991
const DAYS_IN_MONTH := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
static var _timestamp_pattern := RegEx.create_from_string(
	r"\A([0-9]{4})-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])T(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]\z")
var music := 0.45
var effects := 0.75
var language := "system"
var vibration := true
var records: Array[Dictionary] = []
var matches: Array[Dictionary] = []
var last_error := ""
var path: String


func _init(save_path: String = SAVE_PATH) -> void:
	path = save_path
	load_profile()


static func resolve_locale(preference: String, system_locale: String) -> String:
	var locale := system_locale if preference == "system" else preference
	var language_code := locale.strip_edges().to_lower().replace("-", "_").get_slice("_", 0)
	return language_code if language_code in ["ru", "es"] else "en"


func _volume(value: Variant, fallback: float) -> float:
	if (value is float or value is int) and is_finite(float(value)):
		return clampf(float(value), 0.0, 1.0)
	return fallback


func _valid_timestamp(value: Variant) -> bool:
	if not value is String:
		return false
	var parts := _timestamp_pattern.search(value)
	if parts == null:
		return false
	var year := int(parts.get_string(1))
	var month := int(parts.get_string(2))
	var is_leap_year := year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)
	var max_day: int = DAYS_IN_MONTH[month - 1] + int(month == 2 and is_leap_year)
	return int(parts.get_string(3)) <= max_day


func _validated_match(entry: Variant) -> Dictionary:
	if not entry is Dictionary:
		return {}
	var ended_at: Variant = entry.get("ended_at")
	var reason: Variant = entry.get("reason")
	if not _valid_timestamp(ended_at) or reason not in StackSimulation.LOSS_REASONS:
		return {}
	var result := {"ended_at": ended_at, "reason": reason}
	if entry.get("score_rules") == StackSimulation.SCORE_RULES:
		result.score_rules = StackSimulation.SCORE_RULES
	for key in MATCH_METRICS:
		var value: Variant = entry.get(key)
		if not _valid_count(value):
			return {}
		result[key] = int(value)
	# Older matches recorded cleared rows, but had no record of individual destruction.
	var broken: Variant = entry.get("broken_crates")
	if _valid_count(broken):
		result.broken_crates = int(broken)
	return result


func _valid_count(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= 0 \
		and value <= MAX_EXACT_JSON_INTEGER and value == floorf(value)


func load_profile() -> void:
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		last_error = "Could not read save data"
		return
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or not parser.data is Dictionary:
		last_error = "Save damaged. Using defaults."
		return
	var data: Dictionary = parser.data
	language = data.language if data.get("language") in LANGUAGES else "system"
	music = _volume(data.get("music"), music)
	effects = _volume(data.get("effects"), effects)
	if data.get("vibration") is bool:
		vibration = data.vibration
	records.clear()
	var saved: Variant = data.get("records", [])
	if saved is Array:
		for entry in saved:
			if entry is Dictionary and (entry.get("score") is float or entry.get("score") is int):
				if not is_finite(float(entry.score)):
					continue
				var value := int(entry.score)
				if value >= 0 and value <= 100000000:
					records.append({"score": value, "date": str(entry.get("date", "")).left(32)})
	records.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.score) > int(b.score))
	if records.size() > 10:
		records.resize(10)
	matches.clear()
	var saved_matches: Variant = data.get("matches", [])
	if saved_matches is Array:
		for entry in saved_matches:
			var result := _validated_match(entry)
			if not result.is_empty():
				matches.append(result)


func save_profile() -> bool:
	last_error = ""
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		last_error = "Could not save data"
		return false
	var contents := JSON.stringify({"version": SAVE_VERSION, "music": music,
		"language": language, "effects": effects, "vibration": vibration, "records": records, "matches": matches}, "", true, true).to_utf8_buffer()
	var stored := file.store_buffer(contents)
	file.flush()
	file.close()
	# Godot's flush does not report errors. Check the complete temporary file before replacing the save.
	if not stored or FileAccess.get_file_as_bytes(temporary) != contents or DirAccess.rename_absolute(temporary, path) != OK:
		DirAccess.remove_absolute(temporary)
		last_error = "Could not save data"
		return false
	return true


func add_match(result: Dictionary) -> void:
	var entry := _validated_match(result)
	if entry.is_empty():
		return
	matches.push_front(entry)
	save_profile()


func statistics() -> Dictionary:
	var result := {"played": matches.size(), "best_score": 0,
		"total_lines": 0, "total_crates": 0, "max_lines": 0, "best_combo": 0,
		"crushed": 0, "overflow": 0, "average_duration_ms": 0, "max_duration_ms": 0}
	var total_duration_ms := 0.0
	var current_best := -1
	for record in records:
		result.best_score = maxi(result.best_score, record.score)
	for entry in matches:
		if entry.has("score_rules"):
			current_best = maxi(current_best, entry.score)
		else:
			result.best_score = maxi(result.best_score, entry.score)
		result.total_lines += entry.lines
		result.total_crates += entry.crates
		if entry.has("broken_crates"):
			result.total_broken_crates = result.get("total_broken_crates", 0) + int(entry.broken_crates)
		result.max_lines = maxi(result.max_lines, entry.lines)
		result.best_combo = maxi(result.best_combo, entry.best_combo)
		result[entry.reason] = int(result.get(entry.reason, 0)) + 1
		result.max_duration_ms = maxi(result.max_duration_ms, entry.duration_ms)
		total_duration_ms += entry.duration_ms
	if current_best >= 0:
		if not records.is_empty() or matches.any(func(m: Dictionary) -> bool: return not m.has("score_rules")):
			result.legacy_best_score = result.best_score
		result.best_score = current_best
	if not matches.is_empty():
		result.average_duration_ms = roundi(total_duration_ms / matches.size())
	return result
