class_name StackWorldView
extends Control
## Workshop presentation driven by the cell simulation.
var model: StackSimulation:
	set(value):
		if model != value:
			_workshop_impacts.clear()
		model = value
var active := false
var clock := 0.0
var axis := 0.0
var field := Rect2()
var crane_rail := Rect2()
var cell := 24.0
var controls := {}
var pressed_actions: Array[String] = []
var line_caption := ""
var caption_life := 0.0
var keyboard_hints := false
var equipment_body := Rect2()
var equipment_strip := Rect2()
var side_hud := false
var score_rect := Rect2()
var pause_rect := Rect2()
var pickup_rect := Rect2()
var pickup_name_rect := Rect2()
var crush_progress := -1.0
var boots_exhaust_life := 0.0
var helmet_impacts: Array[Dictionary] = []
var gloves_break_life := 0.0
var gloves_break_origin := Vector2.ZERO
var gloves_break_facing := 1
var spring_steam_life := 0.0
var _spring_steam_origin := Vector2.ZERO
var _mallet_windup_age := -1.0
var _mallet_follow_age := -1.0
var _mallet_facing := 1
var _mallet_broke := false
var _mallet_impacts: Array[Dictionary] = []
var _workshop_impacts: Array[Dictionary] = []
const FONT: Font = preload("res://art/workshop_font.fnt")
const HERO_SIZE := Vector2(16, 24)
const HERO_OFFSET := Vector2(-1, -2)
const HERO_FRAME_PIXELS := Vector2(32, 48)
const HERO_FRAME_COLUMNS := {"idle": 0, "walk": 1, "jump": 2, "push": 3, "grab": 4}
const GROUND_ATLAS := preload("res://art/ground_equipment.png")
const GROUND_KINDS := ["boots", "helmet", "gloves", "mallet", "strong_arms", "speed_boots", "lamp_helmet", "spring_boots"]
const DASH_HERO := preload("res://art/hero_dash.png")
const HERO_BOOTS_ATLAS: Texture2D = preload("res://art/hero_rocket_boots.png")
const HERO_HELMET_ATLAS: Texture2D = preload("res://art/hero_helmet.png")
const HERO_GLOVES_ATLAS: Texture2D = preload("res://art/hero_work_gloves.png")
const HERO_MALLET_ATLAS: Texture2D = preload("res://art/hero_mallet.png")
const HERO_BONUS_GEAR: Texture2D = preload("res://art/hero_bonus_gear.png")
const WORKSHOP_GEAR: Texture2D = preload("res://art/hero_workshop_gear.png")
const WORKSHOP_GEAR_ROWS := ["watch_cap", "hunting_boots", "engineer_goggles", "slingshot"]
const WORKSHOP_GEAR_ORDER := [1, 3, 0, 2]
const WORKSHOP_ICONS := {
	"watch_cap": preload("res://art/watch_cap.png"),
	"engineer_goggles": preload("res://art/engineer_goggles.png"),
	"hunting_boots": preload("res://art/hunting_boots.png"),
	"slingshot": preload("res://art/slingshot.png"),
}
const METAL_TEXTURE: Texture2D = preload("res://art/crate_metal.png")
const TRAPS: Texture2D = preload("res://art/traps.png")
const MECHANIC: Texture2D = preload("res://art/crane_mechanic.png")
const WATCH_LIGHT := Color("8bdded")
const WARNING_LIGHT := Color("fd8274")
const WORKSHOP_EFFECT_LIFE := 0.36
const BONUS_GEAR_ROWS := ["strong_arms", "speed_boots", "spring_boots", "lamp_helmet"]
const BONUS_GEAR_DRAW_ORDER := [1, 2, 0, 3]
const LAMP_HELMET_FRAGMENTS: Texture2D = preload("res://art/lamp_helmet_fragments.png")
const SPRING_STEAM_TIME := 0.37
const MALLET_TEXTURE: Texture2D = preload("res://art/wooden_mallet.png")
const ACTION_ICONS := {
	"mallet": MALLET_TEXTURE, "lamp": preload("res://art/lamp_helmet.png"), "speed": preload("res://art/speed_boots.png"),
}
const MALLET_FRAGMENTS: Texture2D = preload("res://art/mallet_fragments.png")
const HERO_TEXTURES := {
	"idle": preload("res://art/hero_idle.png"), "walk": preload("res://art/hero_walk.png"),
	"jump": preload("res://art/hero_jump.png"), "push": preload("res://art/hero_push.png")}
const CRATE_TEXTURE: Texture2D = preload("res://art/crate_wood_variants.png")
const CRATE_TILE_SIZE := 48.0
const PIXELS_PER_CELL := 24.0
const CRANE_TRACK_Y := [-46.0, -34.0]
const CRANE_BODY := [Color("659a9a"), Color("da944f")]
const CRANE_LIGHT := [Color("a7c7bc"), Color("f6d18e")]
const CRANE_METAL := [Color("355762"), Color("785132")]
const CRANE_TOP := -52.0
const HUD_CLEARANCE_Y := 60.0
const TOUCH_BOTTOM_MARGIN := 32.0
const WAREHOUSE_FRAME := 13.0
const BADGE_WIDTH := 46.0
const BADGE_HEIGHT := 26.0
const KEYCAP_HEIGHT := 14.0
const STRIP_HEIGHT := 76.0
const SWAP_SIZE := 48.0
const SIDE_PANEL_WIDTH := 64.0
const ACTION_SIZE := 48.0
const ACTION_GAP := 2.0
const BADGE_PITCH := BADGE_HEIGHT + KEYCAP_HEIGHT + 4
const GRAB_ICONS: Texture2D = preload("res://art/glove_controls.png")
const GRAB_ICON_SIZE := Vector2(32, 32)
const INK := Color("102733")
const CREAM := Color("f4e3ba")
const GOLD := Color("d7a45a")
const CLEAR_GLOW_FRACTION := 0.30
const CLEAR_LIP_TIME := 0.08
const RAIL_BLUE := Color("80dbff")
const EFFECT_AMBER := Color("ffc276")
const EFFECT_DUST := Color("e9c598")
const BOOTS_EXHAUST_TIME := 0.20
const EXHAUST_FLAME := Color("ff803f")
const EXHAUST_CORE := Color("ffe6a0")
# The nozzle centers at the bottom of the jumping sprite in atlas pixels.
const JUMP_NOZZLES := [Vector2(7.5, 46), Vector2(21.5, 46)]
const HELMET_FLASH_TIME := 0.11
const HELMET_WOOD_TIME := 0.48
const HELMET_SHELL_TIME := 0.58
const HELMET_FRAGMENTS: Texture2D = preload("res://art/helmet_fragments.png")
const FRAGMENT_TILE := Vector2(20, 16)
const GLOVES_BREAK_TIME := 0.64
const GLOVE_FRAGMENTS: Texture2D = preload("res://art/glove_fragments.png")
const GLOVE_FRAGMENT_SIZE := Vector2(12, 8)
const MALLET_CONTACT_TIME := 0.055
const MALLET_RECOVERY_TIME := 0.19
const MALLET_DEBRIS_TIME := 0.54
const MALLET_GRIP := Vector2(16, 23)
# Horizontal flight, initial lift, and width in board pixels.
const WOOD_FLIGHT := [Vector3(-29, -21, 15), Vector3(30, -16, 14),
	Vector3(-42, -6, 6), Vector3(38, -2, 5), Vector3(14, -32, 6), Vector3(-11, -34, 4)]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(_layout)
	_layout()

func _layout() -> void:
	if model == null: return
	var landscape := size.x > size.y
	var hand_action := ""
	if model.gloves_charges > 0:
		hand_action = "grab"
	elif model.mallet_charges > 0:
		hand_action = "mallet"
	elif model.equipped_charges("slingshot") > 0:
		hand_action = "slingshot"
	var head_action := ""
	if model.lamp_helmet_equipped and model.lamp_helmet_charges > 0:
		head_action = "lamp"
	elif model.equipped_charges("watch_cap") > 0:
		head_action = "watch_cap"
	elif model.equipped_charges("engineer_goggles") > 0:
		head_action = "engineer_goggles"
	var item_buttons := not OS.has_feature("web") or DisplayServer.is_touchscreen_available()
	var has_hand := item_buttons and not hand_action.is_empty()
	var has_head := item_buttons and not head_action.is_empty()
	var has_speed := item_buttons and model.speed_boots_charges > 0
	var slots := maxi(5, 4 + int(has_hand) + int(has_head) + int(has_speed))
	# Keep the stage at the same scale with every loadout, even on a square display.
	var two_rows := slots * 50 + 10 > size.x
	if two_rows:
		slots = 4
	var tight := slots * 55 + 17 > size.x
	var margin := 6.0 if tight else 12.0
	var gap := 2.0 if tight else 7.0
	var button_width := clampf(floorf((size.x - 2*margin - (slots - 1) * gap) / slots), 48, 70)
	var button_size := Vector2(button_width, 52 if landscape else 60)
	var bottom := size.y - 12.0 - button_size.y
	var upper := bottom - button_size.y - 6 if two_rows else bottom
	var jump_x := size.x - margin - button_width
	var stride := button_width + gap
	controls = {"left": Rect2(Vector2(margin, bottom), button_size),
		"right": Rect2(Vector2(margin + stride, bottom), button_size),
		"jump": Rect2(Vector2(jump_x, bottom), button_size),
		"dash": Rect2(Vector2(jump_x - stride, bottom), button_size)}
	if has_hand:
		controls[hand_action] = Rect2(Vector2(jump_x if two_rows else jump_x - 2 * stride, upper), button_size)
	if has_speed:
		var speed_x := jump_x - (int(has_hand) + (0 if two_rows else 2)) * stride
		controls["speed"] = Rect2(Vector2(speed_x, upper), button_size)
	if has_head:
		controls[head_action] = Rect2(Vector2(margin if two_rows else margin + 2 * stride, upper), button_size)
	bottom = upper

	var frame := WAREHOUSE_FRAME + 3
	# Keep one centered stage for the demo, match and result. On short, wide
	# screens reserve equal margins so the equipment fits beside the stage.
	var strip_below := not landscape or size.x < 500
	var side_margin := frame if strip_below else frame + BADGE_WIDTH + 64 + SWAP_SIZE + 10
	var available_w := size.x - 2 * side_margin
	var rows_with_crane := model.tuning.rows - CRANE_TOP / PIXELS_PER_CELL
	var clearance := HUD_CLEARANCE_Y
	var lower_reserve := STRIP_HEIGHT + 10 if strip_below else 0.0
	var full_height := bottom - frame - 16 - lower_reserve
	var wide_cell := floorf(minf(available_w / model.tuning.columns, full_height / rows_with_crane))
	var rail_left := (size.x - model.tuning.columns * wide_cell) * 0.5 - wide_cell
	if landscape and rail_left >= 142:
		clearance = 8
	var available_h := bottom - frame - clearance - 8 - lower_reserve
	cell = floorf(minf(available_w / model.tuning.columns, available_h / rows_with_crane))
	# Compare against the normal layout before moving the HUD into the side margins.
	side_hud = false
	score_rect = Rect2(14, 10, 124, 46)
	pause_rect = Rect2(size.x - 66, 10, 48, 48)
	if maxf(size.x, size.y) <= 1.5 * minf(size.x, size.y):
		side_hud = _try_side_hud(rows_with_crane, frame, head_action, hand_action)
	if side_hud:
		return
	var rail_y := clearance + floorf((available_h - rows_with_crane * cell) * 0.5)
	_place_field(rail_y)
	if strip_below:
		var width := minf(size.x - 16, 400)
		equipment_strip = Rect2(floorf((size.x - width) * 0.5), ceilf(field.end.y + frame + 6), width, STRIP_HEIGHT)
		equipment_body = Rect2(equipment_strip.end.x - 40, equipment_strip.get_center().y - 24, 32, 48)
	else:
		equipment_strip = Rect2()
		var body_width := clampf(floorf(field.size.y / 6.0), 32, 64)
		var body_size := Vector2(body_width, body_width * 1.5)
		equipment_body = Rect2(Vector2(field.end.x + frame + BADGE_WIDTH + 4,
			clampf(field.get_center().y - body_size.y * 0.5, HUD_CLEARANCE_Y + 8, bottom - body_size.y - 55)).round(), body_size)
	# The stage uses the original row position. Move only the touch hitboxes
	# (also used for drawing), leaving room for the frame and equipment HUD.
	if OS.has_feature("android") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available()):
		var hud_bottom := equipment_strip.end.y if strip_below else field.end.y + frame
		var lift := clampf(_touch_bottom_margin(margin) - margin, 0.0, maxf(0.0, bottom - hud_bottom - 2.0))
		for action in controls:
			controls[action].position.y -= lift


func _safe_window() -> Rect2:
	var window := Rect2(Vector2.ZERO, size)
	if not OS.has_feature("android"):
		return window
	var safe := DisplayServer.get_display_safe_area()
	var pixels := Vector2(DisplayServer.window_get_size())
	if not safe.has_area() or pixels.x <= 0 or pixels.y <= 0:
		return window
	var scale_to_view := size / pixels
	return window.intersection(Rect2(Vector2(safe.position) * scale_to_view, Vector2(safe.size) * scale_to_view))


func _try_side_hud(rows_with_crane: float, frame: float, head: String, hand: String) -> bool:
	var safe := _safe_window()
	# Reserve all seven slots even when no gear is equipped. The four primary
	# actions must stay under the same fingers throughout a shift.
	var row_width := 7 * ACTION_SIZE + 6 * ACTION_GAP
	var edge := ceilf(maxf(safe.position.x, size.x - safe.end.x))
	var usable_width := size.x - 2 * edge
	if usable_width < row_width:
		return false
	var touch := OS.has_feature("android") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())
	var bottom_margin := maxf(TOUCH_BOTTOM_MARGIN, size.y - safe.end.y + 6) if touch else 12.0
	var row_y := size.y - bottom_margin - ACTION_SIZE
	var rail_top := ceilf(safe.position.y) + 8
	var height := row_y - frame - 8 - rail_top
	var width := usable_width - 2 * (frame + SIDE_PANEL_WIDTH)
	var candidate := floorf(minf(width / model.tuning.columns, height / rows_with_crane))
	# Reserve keycap space even in touch mode so switching input cannot move the badges.
	var portrait_y := rail_top + 2 + pause_rect.size.y + 14
	var badges_bottom := portrait_y + 48 + 11 + 3 * BADGE_PITCH
	if candidate <= cell or row_y < badges_bottom:
		return false

	cell = candidate
	_place_field(rail_top + floorf((height - rows_with_crane * cell) * 0.5))
	equipment_strip = Rect2()
	var column := minf(112, field.position.x - frame - edge)
	var center := edge + floorf(column * 0.5)
	var right := floorf(size.x - center)
	score_rect = Rect2(edge + 2, rail_top + 2, column - 4, 34)
	pause_rect = Rect2(right - 24, rail_top + 2, 48, 48)
	equipment_body = Rect2(right - 16, portrait_y, 32, 48)
	pickup_rect = Rect2(center - SWAP_SIZE * 0.5, row_y - 110, SWAP_SIZE, SWAP_SIZE)
	pickup_name_rect = Rect2(edge + 2, pickup_rect.end.y + 3, column - 4, 55)

	var margin := edge + minf(12, floorf((usable_width - row_width) * 0.5))
	var step := ACTION_SIZE + ACTION_GAP
	var mid := floorf((size.x - ACTION_SIZE) * 0.5)
	var last := floorf(size.x - margin - ACTION_SIZE)
	var positions := {"left": margin, "right": margin + step, "dash": last - step, "jump": last,
		"speed": mid}
	positions[head] = mid - step
	positions[hand] = mid + step
	for action in controls:
		controls[action] = Rect2(positions[action], row_y, ACTION_SIZE, ACTION_SIZE)
	return true


func _touch_bottom_margin(margin: float) -> float:
	if OS.has_feature("android"):
		var safe_area := DisplayServer.get_display_safe_area()
		var window_height := DisplayServer.window_get_size().y
		if safe_area.has_area() and window_height > 0:
			# Compare with the app window so a system bar outside it costs no extra space.
			var inset := maxf(0, window_height - safe_area.end.y) * size.y / window_height
			return maxf(TOUCH_BOTTOM_MARGIN, inset + margin)
	return TOUCH_BOTTOM_MARGIN

func _place_field(rail_y: float) -> void:
	var world_size := Vector2(model.tuning.columns, model.tuning.rows) * cell
	var left := floorf((size.x - world_size.x) * 0.5)
	var scale_to_view := cell / PIXELS_PER_CELL
	var top := rail_y - CRANE_TOP * scale_to_view
	field = Rect2(Vector2(left, top), world_size)
	var rail_margin := clampf(10.0 * scale_to_view, 0.0, maxf(0.0, left - 3.0))
	crane_rail = Rect2(Vector2(left - rail_margin, rail_y),
		Vector2(world_size.x + rail_margin * 2.0, (CRANE_TRACK_Y[1] + 6.0 - CRANE_TOP) * scale_to_view))
	queue_redraw()

static func ground_icon_region(kind: String) -> Rect2:
	return Rect2(GROUND_KINDS.find(kind) * 20, 0, 20, 16)


func slot_height(kind: String) -> float:
	if side_hud:
		return equipment_body.end.y + 24 + _slot_index(kind) * BADGE_PITCH
	var center := equipment_body.position.y + equipment_body.size.y * 0.54
	var hint_height := KEYCAP_HEIGHT if keyboard_hints else 0.0
	center -= hint_height * 0.5
	var spacing := maxf(BADGE_HEIGHT + hint_height + 4, equipment_body.size.y * 0.38)
	if kind in StackSimulation.SLOTS.head:
		return roundf(center - spacing)
	if kind in StackSimulation.SLOTS.feet:
		return roundf(center + spacing)
	return roundf(center)


func _slot_index(kind: String) -> int:
	if kind in StackSimulation.SLOTS.head:
		return 0
	if kind in StackSimulation.SLOTS.feet:
		return 2
	return 1


func strip_slot(kind: String) -> Rect2:
	var index := _slot_index(kind)
	var width := (equipment_body.position.x - equipment_strip.position.x - 12) / 3.0
	return Rect2(equipment_strip.position + Vector2(4 + index * width, 0 if keyboard_hints else 4),
		Vector2(width, SWAP_SIZE))


func badge_position(kind: String, plate_size: Vector2) -> Vector2:
	if side_hud:
		return (Vector2(equipment_body.get_center().x, slot_height(kind)) - plate_size * 0.5).round()
	if equipment_strip.has_area():
		var slot := strip_slot(kind)
		return Vector2(slot.position.x + 1, slot.get_center().y - plate_size.y * 0.5).round()
	return Vector2(equipment_body.position.x - BADGE_WIDTH - 4, slot_height(kind) - plate_size.y * 0.5).round()


func equipment_bottom() -> float:
	return maxf(equipment_body.end.y, slot_height("boots") + BADGE_HEIGHT * 0.5 + (KEYCAP_HEIGHT if keyboard_hints else 0.0))


func animate(delta: float) -> void:
	clock += delta
	caption_life = maxf(0.0, caption_life - delta)
	boots_exhaust_life = maxf(0.0, boots_exhaust_life - delta)
	gloves_break_life = maxf(0.0, gloves_break_life - delta)
	spring_steam_life = maxf(0.0, spring_steam_life - delta)
	if _mallet_windup_age >= 0.0:
		_mallet_windup_age += delta
		if _mallet_windup_age > StackSimulation.MALLET_WINDUP_TIME + MALLET_RECOVERY_TIME:
			cancel_mallet_swing()
	if _mallet_follow_age >= 0.0:
		_mallet_follow_age += delta
		if _mallet_follow_age >= MALLET_RECOVERY_TIME:
			_mallet_follow_age = -1.0
	for index in range(_mallet_impacts.size() - 1, -1, -1):
		_mallet_impacts[index].age += delta
		if _mallet_impacts[index].age >= MALLET_DEBRIS_TIME:
			_mallet_impacts.remove_at(index)
	for index in range(_workshop_impacts.size() - 1, -1, -1):
		_workshop_impacts[index].age += delta
		if _workshop_impacts[index].age >= WORKSHOP_EFFECT_LIFE:
			_workshop_impacts.remove_at(index)
	for index in range(helmet_impacts.size() - 1, -1, -1):
		var impact := helmet_impacts[index]
		impact.age += delta
		if impact.age >= (HELMET_SHELL_TIME if impact.broke else HELMET_WOOD_TIME):
			helmet_impacts.remove_at(index)
	queue_redraw()

func boots_jump_effect() -> void:
	boots_exhaust_life = BOOTS_EXHAUST_TIME

func spring_jump_effect(event: Dictionary) -> void:
	if bool(event.automatic):
		_spring_steam_origin = _crate_origin(float(event.player_x) + model.tuning.player_width * 0.5,
			float(event.player_y) + model.tuning.player_height)
		spring_steam_life = SPRING_STEAM_TIME

func reset_bonus_effects() -> void:
	spring_steam_life = 0.0
	_workshop_impacts.clear()

func workshop_effect(event: Dictionary) -> void:
	var kind := str(event.type)
	var tint: Color
	match kind:
		"watch_start", "watch_end", "watch_break", "trap_escape", "trap_disarmed", "crane_fixed":
			tint = WATCH_LIGHT
		"trap_open", "trap_caught", "crane_break", "mechanic_hit":
			tint = WARNING_LIGHT
		"trap_crushed", "mallet_ring", "metal_land", "metal_impact", "mechanic_land":
			tint = EFFECT_AMBER
		_:
			return
	var position: Vector2
	if kind.begins_with("watch_"):
		position = Vector2(float(event.player_x) + model.tuning.player_width * 0.5, float(event.player_y))
	elif event.has("position"):
		var origin: Variant = event.position
		if origin is Vector2:
			position = origin
		else:
			return
	else:
		position = Vector2(float(event.get("x", 0)), float(event.get("y", 0)))
		if kind.begins_with("metal_") or kind == "mallet_ring":
			position += Vector2(0.5, 0.7)
	_workshop_impacts.append({"position": position * PIXELS_PER_CELL,
		"kind": kind, "tint": tint, "age": 0.0, "contact": event.get("contact", "")})

func gloves_break(event: Dictionary) -> void:
	gloves_break_life = GLOVES_BREAK_TIME
	gloves_break_facing = int(event.facing)
	gloves_break_origin = _crate_origin(float(event.player_x) + model.tuning.player_width * 0.5,
		float(event.player_y) + model.tuning.player_height)

func mallet_swing(event: Dictionary) -> void:
	_mallet_windup_age = 0.0
	_mallet_follow_age = -1.0
	_mallet_facing = int(event.facing)
	_mallet_broke = false

func mallet_miss() -> void:
	_mallet_windup_age = -1.0
	_mallet_follow_age = 0.0

func mallet_hit(event: Dictionary) -> void:
	mallet_miss()
	_mallet_broke = bool(event.mallet_broke)
	var crate := _crate_origin(float(event.x), float(event.y))
	var center := crate + Vector2(12, 12)
	var player := _crate_origin(float(event.player_x), float(event.player_y))
	var contact := crate + Vector2(1.0 if _mallet_facing > 0 else PIXELS_PER_CELL - 1.0,
		clampf(player.y + 14.0 - crate.y, 3.0, PIXELS_PER_CELL - 3.0))
	_mallet_impacts.append({"age": 0.0, "crate": center, "contact": contact,
		"facing": _mallet_facing, "broke": _mallet_broke})

func cancel_mallet_swing() -> void:
	_mallet_windup_age = -1.0

func reset_mallet_effects() -> void:
	cancel_mallet_swing()
	_mallet_follow_age = -1.0
	_mallet_broke = false
	_mallet_impacts.clear()

func mallet_animation_phase() -> String:
	if _mallet_windup_age >= 0.0:
		return "windup"
	if _mallet_follow_age >= 0.0:
		return "strike" if _mallet_follow_age < MALLET_CONTACT_TIME else "recovery"
	return "none"

func lamp_break_effect(event: Dictionary) -> void:
	helmet_hit(event, true)

func helmet_hit(event: Dictionary, lamp: bool = false) -> void:
	var crate := _crate_origin(float(event.x), float(event.y))
	var player := _crate_origin(float(event.player_x), float(event.player_y))
	var head := player + HERO_OFFSET + Vector2(HERO_SIZE.x * 0.5, 1.0)
	var contact := Vector2(clampf(head.x, crate.x + 1.0, crate.x + PIXELS_PER_CELL - 1.0), head.y)
	helmet_impacts.append({"age": 0.0, "crate": crate + Vector2(12, 13),
		"head": head, "contact": contact,
		"jump": event.direction == "jump", "broke": bool(event.helmet_broke),
		"facing_left": model.facing < 0, "lamp": lamp})

func line_effect(chain: int) -> void:
	caption_life = 1.4
	line_caption = "+%d" % model.tuning.points_per_line if chain == 1 else tr_n("CHAIN · %d ROW", "CHAIN · %d ROWS", chain) % chain

func clear_animation_phase() -> String:
	if model == null or model.state != "clearing":
		return "none"
	if model.clear_elapsed >= model.tuning.clear_flash_time:
		return "collapse"
	if model.clear_elapsed < model.tuning.clear_flash_time * CLEAR_GLOW_FRACTION:
		return "glow"
	return "retreat"

func _draw() -> void:
	_draw_scenery()
	if model == null: return
	_draw_warehouse()
	_draw_equipment_body()
	if active and model.ticks - model.recharge_tick < 56:
		var pulse := Color(RAIL_BLUE, 1.0 - (model.ticks-model.recharge_tick)/56.0)
		for slot in model.SLOTS.values():
			var kind := model.equipped_in_slot(slot[0])
			if not kind.is_empty():
				var badge := Vector2(BADGE_WIDTH, BADGE_HEIGHT)
				var area := Rect2(badge_position(kind, badge), badge)
				draw_rect(area.grow(2), pulse, false, 2)
	if active:
		_draw_controls()
	if caption_life > 0.0 and active and model.state != "over":
		var width := FONT.get_string_size(line_caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		var font_size := clampi(floori(22 * (field.size.x - 8) / maxf(width, 1)), 10, 22)
		var at := Vector2(field.position.x, field.position.y + field.size.y * 0.3)
		draw_string_outline(FONT, at, line_caption, HORIZONTAL_ALIGNMENT_CENTER, field.size.x, font_size, 3, INK)
		draw_string(FONT, at, line_caption, HORIZONTAL_ALIGNMENT_CENTER, field.size.x, font_size, CREAM)

func _workshop_overload_light() -> float:
	if model == null:
		return 0.0
	var effect := model.overload
	var remaining := effect.phase_end - model.elapsed
	match effect.phase:
		StackCraneOverload.Phase.WARNING:
			return 0.45 * (1.0 - smoothstep(0.0, effect.WARNING_TIME, remaining))
		StackCraneOverload.Phase.ACTIVE:
			return 1.0
		StackCraneOverload.Phase.FADING:
			return smoothstep(0.0, effect.FADE_TIME, remaining)
	return 0.0

func _draw_scenery() -> void:
	var light := _workshop_overload_light()
	for band in range(24):
		draw_rect(Rect2(0, size.y * band / 24, size.x, size.y / 24 + 1), Color("233747").lerp(Color("102b38"), float(band) / 24))
	# Distant factory bays, amber windows and diagonal steel trusses replace the forest.
	for layer in range(2):
		for index in range(int(size.x / 74) + 2):
			var x := index * 74.0 - 18 + layer * 31
			var y := size.y * (0.18 + layer * 0.24) + fmod(index * 43.0, 83.0)
			var steel := Color("203240") if layer == 0 else Color("172e3a")
			draw_rect(Rect2(x, y, 58, size.y), steel)
			draw_rect(Rect2(x - 5, y + 17, 67, 6), Color("142b37"))
			draw_line(Vector2(x, y + 20), Vector2(x + 56, y + 67), Color("1b303d"), 6)
			for window in range(3):
				var tint := Color(0.72, 0.40, 0.18, 0.22 if index % 3 == 0 else 0.05)
				if (index + layer) % 3 == 1 and window != 1:
					tint = tint.lerp(Color("e9ba7a9c"), light)
				draw_rect(Rect2(x + 10 + window * 10, y + 9, 6, 12), tint)
	for side in [-1, 1]:
		var gx := size.x * (0.12 if side == -1 else 0.88)
		var gy := size.y * 0.32
		for tooth in range(12):
			var angle := tooth * TAU / 12
			draw_line(Vector2(gx, gy) + Vector2.from_angle(angle) * 24, Vector2(gx, gy) + Vector2.from_angle(angle) * 33, Color("294450"), 7)
		draw_circle(Vector2(gx, gy), 25, Color("294450"))
		draw_circle(Vector2(gx, gy), 15, Color("1b3441"))
		draw_circle(Vector2(gx, gy), 4, Color("294450").lerp(Color("6e9fa8"), light))
		if light > 0.0:
			# Only the upper rim and tooth tips facing the rails catch the reflection.
			var angle := -PI / 4 if side == -1 else -3 * PI / 4
			var gleam := Color(RAIL_BLUE, 0.53 * light)
			draw_arc(Vector2(gx, gy), 23, angle - 0.55, angle + 0.55, 7, gleam, 2)
			for tooth in range(2):
				var normal := Vector2.from_angle(angle + (tooth - 0.5) * TAU / 12)
				var tip := (Vector2(gx, gy) + normal * 32).round()
				draw_line(tip - normal.orthogonal() * 2, tip + normal.orthogonal() * 2, gleam, 2)
	var lx := score_rect.get_center().x if side_hud else size.x * 0.5
	var ly := score_rect.end.y + 18 if side_hud else minf(57, crane_rail.position.y - 24)
	var beam := PackedVector2Array([Vector2(lx-17,ly+13),Vector2(lx+17,ly+13),Vector2(lx+61,ly+104),Vector2(lx-61,ly+104)])
	draw_colored_polygon(beam, Color(0.96,0.69,0.31,0.11))
	for glow in [28,20,13]: draw_circle(Vector2(lx,ly+13),glow,Color(1.0,0.69,0.29,0.045))
	draw_line(Vector2(lx,score_rect.end.y if side_hud else 0),Vector2(lx,ly-13),Color("0b202b"),3)
	draw_rect(Rect2(lx-6,ly-14,12,10),Color("10232c"))
	draw_colored_polygon(PackedVector2Array([Vector2(lx-8,ly-7),Vector2(lx+8,ly-7),Vector2(lx+21,ly+11),Vector2(lx-21,ly+11)]),Color("0b1f29"))
	draw_line(Vector2(lx-20,ly+11),Vector2(lx+20,ly+11),GOLD.lerp(RAIL_BLUE, light * 0.55),2)
	draw_circle(Vector2(lx,ly+12),6,Color("f9c56f"))
	draw_circle(Vector2(lx,ly+12),4,Color("fff0be"))
	for index in range(5):
		var wx := 22.0 + index * maxf(70, size.x / 5)
		var wy := size.y * 0.74 + fmod(index * 21.0, 38)
		draw_rect(Rect2(wx-3,wy-3,31,22),Color("142a35"))
		for pane in range(3):
			var tint := Color(0.80, 0.46, 0.20, 0.17)
			if index % 2 == 0 and pane != 1:
				tint = tint.lerp(Color("9acdd8a6"), light)
			draw_rect(Rect2(wx+pane*9,wy,5,13), tint)
	for index in range(9):
		var point := Vector2(lx + sin(index*7.3+clock*0.18)*48, ly + 35 + fmod(index*13.0 + clock*5, 65))
		draw_rect(Rect2(point,Vector2.ONE),Color(0.97,0.74,0.4,0.17))
	# A restrained workbench stays scenery, with no new UI or interaction.
	var bench := size.y - 15
	draw_rect(Rect2(0,bench,size.x,15),Color("49362c"))
	draw_rect(Rect2(0,bench,size.x,3),Color("ae7442"))
	draw_line(Vector2(0,bench+6),Vector2(size.x,bench+6),Color("70482e"),2)
	draw_rect(Rect2(15,bench-16,13,16),Color("715347"))
	draw_rect(Rect2(17,bench-14,7,12),Color("a28266"))
	draw_rect(Rect2(28,bench-12,5,8),Color("715347"),false,2)

func hero_frame() -> String:
	if model.dash_remaining > 0: return "push"
	if model.grabbed_crate_id >= 0 or model.is_pulling(): return "grab"
	if not model.grounded: return "jump"
	if model.is_strong_pushing(): return "push"
	if absf(axis) > 0.1:
		for crate in model.crates:
			var gap := float(crate.x) - model.player.x - model.tuning.player_width if axis > 0 else model.player.x - float(crate.x) - 1
			if absf(gap) < 0.09 and model.player.y + model.tuning.player_height > float(crate.y) + 0.15 and model.player.y < float(crate.y) + 0.85:
				return "push"
		if int(clock * 9) % 2 == 0: return "walk"
	return "idle"

func _bolt(at: Vector2) -> void:
	draw_rect(Rect2(at-Vector2(2,2),Vector2(5,5)),Color("253b43"))
	draw_rect(Rect2(at-Vector2.ONE,Vector2(3,3)),Color("c9c5ad"))
	draw_rect(Rect2(at,Vector2.ONE),Color("697b7d"))

func _bracket(at: Vector2, flip: Vector2) -> void:
	draw_set_transform(at,0,flip)
	draw_colored_polygon(PackedVector2Array([Vector2(0,19),Vector2(0,0),Vector2(19,0),Vector2(19,6),Vector2(6,6),Vector2(6,19)]),Color("172d36"))
	draw_colored_polygon(PackedVector2Array([Vector2(1,18),Vector2(1,1),Vector2(18,1),Vector2(18,5),Vector2(5,5),Vector2(5,18)]),Color("7f8c8b"))
	draw_line(Vector2(2,17),Vector2(2,2),Color("b7bfad"),1)
	draw_line(Vector2(2,2),Vector2(17,2),Color("d4c9ad"),1)
	_bolt(Vector2(4,4));_bolt(Vector2(14,3));_bolt(Vector2(3,14))
	draw_set_transform(Vector2.ZERO)

func _crate_origin(column: float, row: float) -> Vector2:
	return (Vector2(column, row) * PIXELS_PER_CELL).round()

func _crane_cargo_origin(crane: Dictionary) -> Vector2:
	return _crate_origin(float(crane.x) - 0.5, StackSimulation.CRATE_RELEASE_Y)

func crane_cargo_rect(index: int) -> Rect2:
	var origin := _crane_cargo_origin(model.cranes[index])
	return Rect2(field.position + origin * cell / PIXELS_PER_CELL, Vector2.ONE * cell)

func _crane_center(cargo: Vector2, index: int) -> Vector2:
	return Vector2(cargo.x + PIXELS_PER_CELL * 0.5, CRANE_TRACK_Y[index])

func crane_trolley_center(index: int) -> Vector2:
	return field.position + _crane_center(_crane_cargo_origin(model.cranes[index]), index) * cell / PIXELS_PER_CELL

func _draw_cranes() -> void:
	var span := Rect2((crane_rail.position - field.position) * PIXELS_PER_CELL / cell,
		Vector2(crane_rail.size.x * PIXELS_PER_CELL / cell, 2.0 - CRANE_TOP))
	for index in range(CRANE_TRACK_Y.size()):
		_draw_crane_track(span, index)
		_draw_rail_discharge(span, index)
		var crane := model.cranes[index]
		if not bool(crane.waiting):
			_draw_crane(span, crane, index)
		_draw_crane_worker(index, crane)
	_draw_crane_end_stops(span)

func _draw_crane_track(span: Rect2, index: int) -> void:
	var y: float = CRANE_TRACK_Y[index]
	var body: Color = CRANE_BODY[index]
	draw_rect(Rect2(span.position.x, y - 4.0, span.size.x, 9.0), INK)
	draw_rect(Rect2(span.position.x, y - 3.0, span.size.x, 6.0), CRANE_METAL[index])
	draw_rect(Rect2(span.position.x, y - 3.0, span.size.x, 1.0), body.darkened(0.25))
	for x in range(5, int(model.tuning.columns * PIXELS_PER_CELL), 36):
		draw_rect(Rect2(x - 1, y - 1.0, 3.0, 3.0), INK)
		draw_rect(Rect2(x, y - 1.0, 1.0, 1.0), CRANE_LIGHT[index])

func _draw_rail_discharge(span: Rect2, index: int) -> void:
	var effect := model.overload
	if effect.phase == StackCraneOverload.Phase.NORMAL:
		return
	var y: float = CRANE_TRACK_Y[index]
	var frame := floori(model.elapsed * 9.0)
	var active := effect.phase == StackCraneOverload.Phase.ACTIVE
	var fading := effect.phase == StackCraneOverload.Phase.FADING
	var energy := clampf((effect.phase_end - model.elapsed) / effect.FADE_TIME, 0, 1) if fading else 1.0
	for spot in range(2):
		var x := 8 + posmod(frame * 13 + index * 57 + spot * 109, int(span.size.x) - 24)
		var tip := Vector2(x + roundf(span.position.x), y - 3 + posmod(frame + spot, 3))
		if active:
			# Stepped pixel arcs sit just above the rail, behind each trolley.
			for offset in [Vector2(-4, 0), Vector2(-2, -1), Vector2(0, -3), Vector2(2, -2), Vector2(4, -1)]:
				_draw_crane_rect(Rect2(tip + offset, Vector2(2, 2)), span, RAIL_BLUE)
			_draw_crane_rect(Rect2(tip + Vector2(0, -3), Vector2(2, 1)), span, Color("e2f8ff"))
		else:
			var tint := EFFECT_AMBER if (frame + spot + index) % 2 == 0 else RAIL_BLUE
			_draw_crane_rect(Rect2(tip, Vector2(2, 2)), span, Color(tint, energy))
			_draw_crane_rect(Rect2(tip + Vector2(3, -2), Vector2.ONE), span, Color(tint, energy))

func _draw_crane_end_stops(span: Rect2) -> void:
	var width := minf(StackCraneRepair.END_STOP_WIDTH, -span.position.x)
	if width < 2.0:
		return
	for x in [span.position.x, span.end.x - width]:
		draw_rect(Rect2(x, span.position.y, width, span.size.y), INK)
		draw_rect(Rect2(x + 1.0, span.position.y + 1.0, width - 2.0, span.size.y - 3.0), Color("304d57"))
		draw_rect(Rect2(x + 1.0, span.position.y + 1.0, 1.0, span.size.y - 3.0), Color("637d7d"))
		for y in CRANE_TRACK_Y:
			draw_rect(Rect2(x + 1.0, y - 2.0, width - 1.0, 4.0), Color("52696a"))
			draw_rect(Rect2(x + 2.0, y - 1.0, 1.0, 2.0), Color("aaa78c"))

func _draw_crane_rect(bounds: Rect2, span: Rect2, color: Color) -> void:
	var visible := bounds.intersection(span)
	if visible.has_area():
		draw_rect(visible, color)

func _crate_source(variant: int) -> Rect2:
	return Rect2(variant * CRATE_TILE_SIZE, 0, CRATE_TILE_SIZE, CRATE_TILE_SIZE)

func _draw_crate(bounds: Rect2, variant: int, material: String, tint: Color = Color.WHITE) -> void:
	if material == "metal":
		draw_texture_rect(METAL_TEXTURE, bounds, false, tint)
	else:
		draw_texture_rect_region(CRATE_TEXTURE, bounds, _crate_source(variant), tint)

func _draw_tool(kind: String, bounds: Rect2, tint := Color.WHITE) -> void:
	if WORKSHOP_ICONS.has(kind):
		draw_texture_rect(WORKSHOP_ICONS[kind], bounds, false, tint)
	else:
		draw_texture_rect_region(GROUND_ATLAS, bounds, ground_icon_region(kind), tint)


func _draw_cargo_detail(at: Vector2, crate: Dictionary) -> void:
	if crate.material == "metal":
		return
	var special := str(crate.get("special", ""))
	var age := model.ticks - int(crate.get("sprung", -100))
	if special == "tools":
		# Two brass-edged display windows and the same hinged catch as the trays.
		draw_rect(Rect2(at + Vector2(0,4), Vector2(24,16)), Color("e6aa4c"))
		draw_rect(Rect2(at + Vector2(1,5), Vector2(22,14)), INK)
		draw_rect(Rect2(at + Vector2(11,5), Vector2(2,14)), Color("865430"))
		for i in range(2):
			_draw_tool(crate.tools[i], Rect2(at + Vector2(i*12,6), Vector2(12,12)))
		draw_rect(Rect2(at + Vector2(9,18), Vector2(6,4)), INK)
		draw_rect(Rect2(at + Vector2(10,19), Vector2(4,2)), CREAM if sin(model.elapsed*7)>0 else GOLD)
	elif special == "spring" or age < 22:
		var compression := roundf(1 + sin(model.elapsed * 5))
		if age < 22:
			compression = 7.0 - 12.0 * sin(minf(1, age/14.0) * PI) if age < 14 else 7 + (age-14)*0.65
		var top := at + Vector2(0, compression)
		draw_rect(Rect2(at, Vector2(24,14)), INK)
		for i in range(5):
			var y := lerpf(top.y + 3, at.y + 13, i / 5.0)
			var end_y := lerpf(top.y + 3, at.y + 13, (i+1) / 5.0)
			var side := 5 if i%2 == 0 else 19
			draw_line(Vector2(at.x + side,y), Vector2(at.x + 24-side,end_y), RAIL_BLUE if i%2 else CREAM, 2)
		draw_rect(Rect2(top + Vector2(-1,0), Vector2(26,3)), Color("337c82"))
		draw_rect(Rect2(top, Vector2(24,1)), Color("b8f5de"))
		for x in [2, 10, 18]:
			draw_rect(Rect2(top + Vector2(x,1), Vector2(4,2)), GOLD)


func _draw_crane_crate(position: Vector2, span: Rect2, crane: Dictionary) -> void:
	var variant := int(crane.variant)
	var material := str(crane.material)
	var bounds := Rect2(position, Vector2.ONE * PIXELS_PER_CELL)
	var visible := bounds.intersection(span)
	if visible == bounds:
		_draw_crate(bounds, variant, material)
		_draw_cargo_detail(position, crane)
	elif visible.has_area():
		var source := Rect2(Vector2.ZERO, Vector2.ONE * PIXELS_PER_CELL)
		var texture := METAL_TEXTURE
		if material != "metal":
			source = _crate_source(variant)
			texture = CRATE_TEXTURE
		var texture_scale := source.size.x / PIXELS_PER_CELL
		source.position += (visible.position - bounds.position) * texture_scale
		source.size = visible.size * texture_scale
		draw_texture_rect_region(texture, visible, source)

func _draw_crane(span: Rect2, crane: Dictionary, index: int) -> void:
	var cargo := _crane_cargo_origin(crane)
	var center := _crane_center(cargo, index)
	if model.overload.phase == StackCraneOverload.Phase.ACTIVE \
			and not model.repair.workers[index].broken and model.state == "playing":
		var behind := -int(crane.direction)
		for stripe in range(2):
			var length := 9 - 4 * stripe
			var start_x := center.x + behind * (11 + stripe * 2) - (length if behind < 0 else 0)
			_draw_crane_rect(Rect2(start_x, center.y + stripe * 3 - 2, length, 1), span, RAIL_BLUE)
	var jaw_y := cargo.y - 2.0
	var body: Color = CRANE_BODY[index]
	var light: Color = CRANE_LIGHT[index]
	var metal: Color = CRANE_METAL[index]
	# The rear hoist reaches down behind the lower rail. Both jaws grip at the release height.
	_draw_crane_rect(Rect2(center.x - 3.0, center.y + 2.0, 6.0, jaw_y - center.y), span, INK)
	_draw_crane_rect(Rect2(center.x - 2.0, center.y + 3.0, 4.0, jaw_y - center.y - 2.0), span, metal)
	_draw_crane_rect(Rect2(center.x - 1.0, center.y + 3.0, 1.0, jaw_y - center.y - 2.0), span, light)
	_draw_crane_rect(Rect2(center.x - 10.0, center.y - 5.0, 20.0, 11.0), span, INK)
	_draw_crane_rect(Rect2(center.x - 9.0, center.y - 4.0, 18.0, 9.0), span, metal)
	_draw_crane_rect(Rect2(center.x - 8.0, center.y - 4.0, 16.0, 7.0), span, body)
	_draw_crane_rect(Rect2(center.x - 7.0, center.y - 4.0, 14.0, 1.0), span, light)
	for side in [-7.0, 5.0]:
		_draw_crane_rect(Rect2(center.x + side, center.y - 1.0, 2.0, 2.0), span, metal)

	if bool(crane.loaded):
		_draw_crane_crate(cargo, span, crane)
	var spread := StackCraneRepair.jaw_spread(float(crane.open_time), model.tuning.crane_open_time)
	_draw_crane_rect(Rect2(center.x - 6.0, jaw_y - 2.0, 12.0, 5.0), span, INK)
	_draw_crane_rect(Rect2(center.x - 5.0, jaw_y - 2.0, 10.0, 3.0), span, body)
	_draw_crane_rect(Rect2(center.x - 2.0, jaw_y - 2.0, 4.0, 1.0), span, light)
	for side: float in [-1.0, 1.0]:
		_draw_crane_jaw(span, Vector2(center.x, jaw_y), side, spread, body, light)
	if model.repair.workers[index].broken:
		_draw_broken_crane(center)

func _draw_crane_jaw(span: Rect2, joint: Vector2, side: float, spread: float, body: Color, light: Color) -> void:
	var shoulder := joint.x + 5.0 * side
	var wrist := joint.x + (9.0 + roundf(spread * 0.6)) * side
	var hinge := joint.x + (StackCraneRepair.JAW_HINGE_X + spread) * side
	var rise := roundf(spread * 0.33)
	var palm := Rect2(minf(shoulder, wrist) - 1.0, joint.y, absf(wrist - shoulder) + 3.0, 4.0)
	var arm := Rect2(minf(wrist, hinge) - 1.0, joint.y + 2.0, absf(hinge - wrist) + 3.0, 5.0)
	var finger := Rect2(hinge - 2.0, joint.y + 4.0, 5.0, 7.0 - rise)
	var toe := Rect2(hinge - (4.0 if side > 0.0 else 1.0), joint.y + 8.0 - rise, 5.0, 3.0)
	for part: Rect2 in [palm, arm, finger, toe]:
		_draw_crane_rect(part, span, INK)
	for part: Rect2 in [palm, arm, finger, toe]:
		_draw_crane_rect(part.grow(-1.0), span, body)
	_draw_crane_rect(Rect2(wrist, joint.y + 3.0, 1.0, 1.0), span, light)

func _draw_broken_crane(center: Vector2) -> void:
	var blink := int(clock * 11.0) % 2
	var tint := WARNING_LIGHT if blink == 0 else Color("d76a54")
	draw_rect(Rect2(center - Vector2(12, 7), Vector2(24, 14)), tint, false, 1)
	draw_rect(Rect2(center - Vector2(7, 2), Vector2(3, 3)), tint)
	var bolt := PackedVector2Array([Vector2(4, -4), Vector2(0, 1), Vector2(5, 1), Vector2(2, 6)])
	for i in range(bolt.size()):
		bolt[i] += center
	draw_polyline(bolt, tint, 1.5)
	for side: float in [-1.0, 1.0]:
		var spark := center + Vector2(side * (14 + blink), -3 + (side + 1) * 3)
		draw_line(spark, spark + Vector2(side * 3, -2), EFFECT_AMBER)

func _draw_mechanic_sprite(at: Vector2, frame: int, direction: float = 1.0) -> void:
	var dimensions := Vector2(25, 21)
	var bounds := Rect2(at - dimensions * 0.5, dimensions)
	bounds.size.x *= direction
	draw_texture_rect_region(MECHANIC, bounds, Rect2(frame * 36, 0, 36, 30))

func _draw_crane_worker(index: int, crane: Dictionary) -> void:
	var worker: Dictionary = model.repair.workers[index]
	var phase := str(worker.phase)
	if phase == "idle":
		return
	var at: Vector2 = model.repair.worker_position(model, index) * PIXELS_PER_CELL
	var direction := float(crane.direction)
	match phase:
		"climb":
			_draw_mechanic_sprite(at, int(clock * 10.0) % 2, direction)
		"repair":
			_draw_mechanic_sprite(at, 2 + int(float(worker.elapsed) * 6.0) % 2, direction)
			var position := at + Vector2(-10, -25)
			var progress := clampf(float(worker.elapsed) / StackCraneRepair.REPAIR_TIME, 0.0, 1.0)
			draw_rect(Rect2(position - Vector2.ONE, Vector2(22, 5)), INK)
			draw_rect(Rect2(position, Vector2(20, 3)), Color("355760"))
			draw_rect(Rect2(position, Vector2(20 * progress, 3)), WATCH_LIGHT)
			if int(float(worker.elapsed) * 12.0) % 6 == 0:
				_draw_crush_star(at + Vector2(10 * direction, -6), 0.8)
		"passenger":
			# The passenger pose faces left in the atlas.
			_draw_mechanic_sprite(at, 4, -direction)

func _draw_repair_flight() -> void:
	for shot in model.repair.shots:
		var from: Vector2 = shot.from * PIXELS_PER_CELL
		var target: Vector2 = shot.to * PIXELS_PER_CELL
		var fraction := clampf(float(shot.elapsed) / float(shot.duration), 0.0, 1.0)
		var count := maxi(1, ceili(from.distance_to(target) / 12.0))
		for i in range(count + 1):
			var t := float(i) / count
			var dot := StackCraneRepair.shot_position(shot, t) * PIXELS_PER_CELL
			draw_rect(Rect2(dot.round(), Vector2(2, 2)), Color(EFFECT_AMBER, 0.85 if t <= fraction else 0.36))
		var pebble: Vector2 = (shot.position * PIXELS_PER_CELL).round()
		draw_rect(Rect2(pebble - Vector2(2, 2), Vector2(5, 5)), Color(EFFECT_AMBER, 0.66))
		draw_rect(Rect2(pebble - Vector2.ONE, Vector2(3, 3)), CREAM)
	for worker in model.repair.fallen:
		_draw_mechanic_sprite(worker.position * PIXELS_PER_CELL, 5)

func _draw_traps() -> void:
	for trap in model.traps:
		var at := _crate_origin(float(trap.x), float(trap.y))
		var column := 0
		var sway := 0.0
		match str(trap.phase):
			"warning":
				column = 1
				sway = sin((StackSimulation.TRAP_WARNING_SECONDS - float(trap.timer)) * 52.0) * 1.5
			"open":
				column = 2
		var bounds := Rect2(at + Vector2(-11 + roundf(sway), -20), Vector2(22, 20))
		draw_texture_rect_region(TRAPS, bounds, Rect2(24 * column, 0, 24, 24))
		if column == 2:
			draw_rect(Rect2(at + Vector2(-2, -7), Vector2(5, 2)), WARNING_LIGHT)

func _draw_watch_aura(hero: Rect2) -> void:
	var origin := hero.get_center()
	var pulse := 0.5 + 0.5 * sin(clock * 15.0)
	var radius := 14.0 + roundf(2.0 * pulse)
	var tint := Color(WATCH_LIGHT, 0.66 + 0.28 * pulse)
	for start: float in [clock * 3.0, PI + clock * 3.0]:
		draw_arc(origin, radius, start, start + 1.95, 10, tint, 1.4)
	draw_rect(Rect2(origin + Vector2(-13, -13), Vector2(2, 4)), tint)
	draw_rect(Rect2(origin + Vector2(-9, -13), Vector2(2, 4)), tint)

func _draw_workshop_impacts(width: float, floor_y: float) -> void:
	for impact in _workshop_impacts:
		var age := float(impact.age) / WORKSHOP_EFFECT_LIFE
		var center: Vector2 = impact.position
		var tint := Color(impact.tint, 1.0 - age)
		var kind := str(impact.kind)
		if kind == "mechanic_land" and impact.contact == "wood":
			_draw_wood_fragments(center, float(impact.age), false, width, floor_y)
		if kind in ["watch_start", "watch_end", "trap_escape", "trap_disarmed", "trap_open"]:
			draw_arc(center + Vector2(0, -2), 4.0 + 13.0 * age, PI, TAU, 14, tint, 1.5)
		for direction: Vector2 in [Vector2(-1.0, -0.6), Vector2(-0.35, -1.0),
				Vector2(0.3, -0.75), Vector2(1.0, -0.4)]:
			var at := center + direction * (4.0 + age * 15.0)
			if at.x >= 0.0 and at.x <= width and at.y < floor_y:
				draw_rect(Rect2(at.round(), Vector2(3, 2)), tint)

func _draw_clearing_row(width: float, floor_y: float, phase: String) -> void:
	var row := Rect2(0.0, floor_y - PIXELS_PER_CELL, width, PIXELS_PER_CELL)
	var progress := model.clear_elapsed / model.tuning.clear_flash_time
	var retreat := inverse_lerp(CLEAR_GLOW_FRACTION, 1.0, progress) if phase == "retreat" else 0.0
	var depth: float = smoothstep(0.0, 1.0, retreat)
	var openness: float = smoothstep(0.0, 0.30, retreat)
	var glow: float = smoothstep(-0.04, 0.13, progress) * (1.0 - smoothstep(0.0, 0.24, retreat))
	var shadow: float = smoothstep(0.0, 0.82, retreat)
	var tint := Color(1.0 + 0.25 * glow, 1.0 + 0.12 * glow, 1.0 - 0.10 * glow)
	tint = tint.lerp(Color("62574b"), shadow)
	tint.a = 1.0 - smoothstep(0.62, 1.0, retreat)
	_draw_receiving_slot(row, openness)
	var width_scale := lerpf(1.0, 0.84, depth)
	var height := roundf(lerpf(PIXELS_PER_CELL, 12.0, depth))
	for crate in model.crates:
		if not model.is_clearing_crate(int(crate.id)):
			continue
		var x := _crate_origin(float(crate.x), float(crate.y)).x
		var left := roundf(lerpf(width * 0.5, x, width_scale))
		var right := roundf(lerpf(width * 0.5, x + PIXELS_PER_CELL, width_scale))
		_draw_crate(Rect2(left, floor_y - height, right - left, height), int(crate.variant), str(crate.material), tint)
		if depth < 0.1:
			_draw_cargo_detail(Vector2(left, floor_y-height), crate)
	_draw_receiving_lip(row, openness)
	if glow > 0.0:
		draw_rect(row.grow(1.0), Color(EFFECT_AMBER, glow * minf(0.75, 0.14 + model.chain * 0.14)), false, 2.0 + mini(4, model.chain))
		draw_rect(row.grow(-0.5), Color(EFFECT_AMBER, glow), false, 1.0)

func _draw_receiving_slot(row: Rect2, openness: float) -> void:
	if openness <= 0.0:
		return
	draw_rect(row, Color(Color("253b43"), openness))
	var inner := row.grow(-2.0)
	draw_rect(inner, Color(Color("0b202b"), openness))
	draw_rect(Rect2(inner.position, Vector2(inner.size.x, 1.0)), Color(Color("536b6d"), openness))
	for side: float in [-1.0, 1.0]:
		var rim_x := inner.get_center().x + inner.size.x * 0.5 * side
		var back_x := rim_x - 9.0 * side
		var points := PackedVector2Array([Vector2(rim_x, inner.position.y + 1.0),
			Vector2(back_x, inner.position.y + 6.0), Vector2(back_x, inner.end.y),
			Vector2(rim_x, inner.end.y)])
		draw_colored_polygon(points, Color(Color("192f39"), openness))

func _draw_receiving_lip(row: Rect2, openness: float) -> void:
	if openness <= 0.0:
		return
	var lip_y := row.end.y - 4.0
	draw_rect(Rect2(0.0, lip_y, row.size.x, 4.0), Color(Color("192f39"), openness))
	draw_rect(Rect2(1.0, lip_y + 1.0, row.size.x - 2.0, 1.0), Color(Color("627874"), openness))

func _draw_clear_dust(width: float, floor_y: float, elapsed: float) -> void:
	var collapse_time := model.tuning.collapse_time
	var progress := clampf(elapsed / collapse_time, 0.0, 1.0)
	var opacity: float = smoothstep(0.35, 0.54, progress) * (1.0 - smoothstep(0.75, 1.0, progress))
	if opacity <= 0.0:
		return
	for fraction: float in [0.12, 0.28]:
		var x := roundf(width * fraction)
		var rise := roundf(progress * 6.0)
		draw_rect(Rect2(x, floor_y - 2.0 - rise, 2.0, 2.0), Color(EFFECT_DUST, opacity * 0.90))
		draw_rect(Rect2(x + 4.0, floor_y - rise, 1.0, 1.0), Color(EFFECT_DUST, opacity * 0.69))

func _hero_bounds() -> Rect2:
	var at := Vector2(roundf(model.player.x * PIXELS_PER_CELL), roundf(model.player.y * PIXELS_PER_CELL))
	return Rect2(at + HERO_OFFSET, HERO_SIZE)

func _draw_hero(bounds: Rect2, frame: String) -> void:
	if model.facing < 0:
		bounds.size.x = -bounds.size.x
	var boots := model.boots_equipped
	var helmet := model.helmet_charges > 0
	var gloves := model.gloves_charges > 0
	var atlas := _hero_atlas(boots, helmet, gloves)
	if model.dash_remaining > 0 and frame == "push":
		var row := int(boots) + 2 * int(helmet) + 4 * int(gloves)
		draw_texture_rect_region(DASH_HERO, bounds, Rect2(0, row*48, 32, 48))
	elif atlas != null:
		draw_texture_rect_region(atlas, bounds, _hero_region(frame, boots, helmet, gloves))
	else:
		draw_texture_rect(HERO_TEXTURES[frame], bounds, false)
	_draw_bonus_gear(bounds, frame)

func _draw_bonus_gear(bounds: Rect2, frame: String) -> void:
	var present := [model.strong_arms_charges > 0 or model.is_strong_pushing(),
		model.speed_boots_charges > 0, model.spring_boots_charges > 0 or spring_steam_life > 0.0,
		model.lamp_helmet_equipped]
	var column: int = HERO_FRAME_COLUMNS[frame]
	for row in BONUS_GEAR_DRAW_ORDER:
		if present[row]:
			var source := Rect2(Vector2(column, row) * HERO_FRAME_PIXELS, HERO_FRAME_PIXELS)
			draw_texture_rect_region(HERO_BONUS_GEAR, bounds, source)
	for row in WORKSHOP_GEAR_ORDER:
		if model.equipped_charges(WORKSHOP_GEAR_ROWS[row]) >= 0:
			var source := Rect2(Vector2(column, row) * HERO_FRAME_PIXELS, HERO_FRAME_PIXELS)
			draw_texture_rect_region(WORKSHOP_GEAR, bounds, source)

func _draw_mallet_hero(bounds: Rect2, frame: String, transform: Transform2D) -> void:
	var phase := mallet_animation_phase()
	var carrying := model.mallet_charges > 0
	if phase == "none" and not carrying:
		_draw_hero(bounds, frame)
		return
	var facing := model.facing if phase == "none" else _mallet_facing
	var hand := Vector2(24.5, 36.5)
	if frame == "push":
		hand = Vector2(27.5, 35.5)
	var angle := 0.34
	var column := -1
	if phase == "windup":
		var progress := _mallet_windup_age / StackSimulation.MALLET_WINDUP_TIME
		column = 0
		hand = Vector2(28, 19)
		angle = lerpf(-0.82, 0.72, smoothstep(0.50, 1.0, progress))
	elif phase == "strike" or phase == "recovery":
		column = 1
		hand = Vector2(29, 33.5)
		angle = lerpf(1.44, 0.34, smoothstep(MALLET_CONTACT_TIME, MALLET_RECOVERY_TIME, _mallet_follow_age))
	if carrying or (phase == "strike" and _mallet_broke):
		if facing < 0:
			hand.x = HERO_FRAME_PIXELS.x - hand.x
		var grip := (bounds.position + hand / HERO_FRAME_PIXELS * bounds.size).round()
		var motion := Transform2D(angle * facing, Vector2(0.66 * facing, 0.66), 0.0, grip)
		draw_set_transform_matrix(transform * motion)
		draw_texture(MALLET_TEXTURE, -MALLET_GRIP)
		draw_set_transform_matrix(transform)
	if column < 0:
		_draw_hero(bounds, frame)
	else:
		var row := int(model.boots_equipped) + 2 * int(model.helmet_charges > 0)
		bounds.size.x *= facing
		var source := Rect2(Vector2(column, row) * HERO_FRAME_PIXELS, HERO_FRAME_PIXELS)
		draw_texture_rect_region(HERO_MALLET_ATLAS, bounds, source)
		_draw_bonus_gear(bounds, "idle")

static func pause_portrait(boots_equipped: bool, helmet_equipped: bool = false,
		gloves_equipped: bool = false, bonus_gear: Dictionary = {}) -> Texture2D:
	var atlas := _hero_atlas(boots_equipped, helmet_equipped, gloves_equipped)
	var idle_region := _hero_region("idle", boots_equipped, helmet_equipped, gloves_equipped)
	if bonus_gear.values().has(true):
		var image: Image = HERO_TEXTURES.idle.get_image() if atlas == null else atlas.get_image().get_region(Rect2i(idle_region))
		var overlays := HERO_BONUS_GEAR.get_image()
		for row in BONUS_GEAR_DRAW_ORDER:
			if bonus_gear.get(BONUS_GEAR_ROWS[row], false):
				var source := Rect2i(Vector2i(0, int(HERO_FRAME_PIXELS.y) * row), Vector2i(HERO_FRAME_PIXELS))
				image.blend_rect(overlays, source, Vector2i.ZERO)
		var workshop_gear := WORKSHOP_GEAR.get_image()
		for row in WORKSHOP_GEAR_ORDER:
			if bonus_gear.get(WORKSHOP_GEAR_ROWS[row], false):
				var source := Rect2i(Vector2i(0, int(HERO_FRAME_PIXELS.y) * row), Vector2i(HERO_FRAME_PIXELS))
				image.blend_rect(workshop_gear, source, Vector2i.ZERO)
		return ImageTexture.create_from_image(image)
	if atlas == null:
		return HERO_TEXTURES.idle
	var portrait := AtlasTexture.new()
	portrait.atlas = atlas
	portrait.region = idle_region
	portrait.filter_clip = true
	return portrait

static func _hero_atlas(boots_equipped: bool, helmet_equipped: bool, gloves_equipped: bool) -> Texture2D:
	if gloves_equipped:
		return HERO_GLOVES_ATLAS
	if helmet_equipped:
		return HERO_HELMET_ATLAS
	return HERO_BOOTS_ATLAS if boots_equipped else null

static func _hero_region(frame: String, boots_equipped: bool, helmet_equipped: bool,
		gloves_equipped: bool) -> Rect2:
	var column: int = HERO_FRAME_COLUMNS[frame]
	var row := 1 if boots_equipped and helmet_equipped else 0
	if gloves_equipped:
		row = int(boots_equipped) + 2 * int(helmet_equipped)
	return Rect2(Vector2(column, row) * HERO_FRAME_PIXELS, HERO_FRAME_PIXELS)

func _draw_glove_fragments(width: float, floor_y: float) -> void:
	if gloves_break_life <= 0.0:
		return
	var progress := 1.0 - gloves_break_life / GLOVES_BREAK_TIME
	var travel: float = smoothstep(0.0, 0.42, progress)
	var opacity: float = 1.0 - smoothstep(0.58, 1.0, progress)
	var floor_contact := minf(gloves_break_origin.y, floor_y)
	for index in range(3):
		var direction := float(index - 1) * gloves_break_facing
		var x := gloves_break_origin.x + direction * lerpf(4.0, 13.0, travel)
		var hop := roundf(sin(travel * PI) * (4.0 + index))
		var piece_size := Vector2(8, 5) if index < 2 else Vector2(6, 4)
		var at := Vector2(clampf(roundf(x - piece_size.x * 0.5), 0.0, width - piece_size.x),
			floor_contact - piece_size.y - hop)
		var source := Rect2(index * GLOVE_FRAGMENT_SIZE.x, 0, GLOVE_FRAGMENT_SIZE.x, GLOVE_FRAGMENT_SIZE.y)
		draw_texture_rect_region(GLOVE_FRAGMENTS, Rect2(at, piece_size), source, Color(Color.WHITE, opacity))

func _draw_helmet_impacts(width: float, floor_y: float) -> void:
	for impact in helmet_impacts:
		var age := float(impact.age)
		if age < HELMET_WOOD_TIME:
			_draw_wood_fragments(impact.crate, age, bool(impact.jump), width, floor_y)
		if bool(impact.broke):
			_draw_helmet_shell(impact.head, age, bool(impact.facing_left), width, floor_y, bool(impact.lamp))
		if age < HELMET_FLASH_TIME:
			_draw_helmet_flash(impact.contact, age, width)

func _draw_mallet_impacts(width: float, floor_y: float) -> void:
	for impact in _mallet_impacts:
		var age := float(impact.age)
		var facing := int(impact.facing)
		var contact: Vector2 = impact.contact
		if age < HELMET_WOOD_TIME:
			_draw_wood_fragments(impact.crate, age, false, width, floor_y)
		if age < MALLET_CONTACT_TIME * 1.7:
			var opacity: float = 1.0 - smoothstep(0.02, MALLET_CONTACT_TIME * 1.7, age)
			var flash := PackedVector2Array([Vector2(-4, 0), Vector2(2, -2), Vector2(5, -7),
				Vector2(6, -2), Vector2(11, -3), Vector2(7, 1), Vector2(9, 4),
				Vector2(4, 3), Vector2(5, 7), Vector2(1, 3)])
			for index in range(flash.size()):
				flash[index] = contact + Vector2(flash[index].x * facing, flash[index].y)
			draw_colored_polygon(flash, Color(EFFECT_AMBER, opacity))
			draw_rect(Rect2(contact - Vector2(1, 1), Vector2(3, 3)), Color(CREAM, opacity))
		if impact.broke and age >= MALLET_CONTACT_TIME:
			_draw_mallet_fragments(contact, facing, age - MALLET_CONTACT_TIME, width, floor_y)

func _draw_mallet_fragments(contact: Vector2, facing: int, age: float, width: float, floor_y: float) -> void:
	var progress := age / (MALLET_DEBRIS_TIME - MALLET_CONTACT_TIME)
	var opacity: float = 1.0 - smoothstep(0.64, 1.0, progress)
	for index in range(3):
		var drift := float([-11, 27, -23][index]) * facing
		var lift := float([16, 24, 10][index])
		var at := contact + Vector2(drift * progress, 64.0 * progress * progress - lift * progress)
		var piece := Vector2(13.0, 10.0) if index < 2 else Vector2(10.0, 8.0)
		var corner := (at - piece * 0.5).round().clamp(Vector2(0, -PIXELS_PER_CELL),
			Vector2(width, floor_y) - piece)
		var source := Rect2(index * 20.0, 0.0, 20.0, 16.0)
		piece.x *= facing
		draw_texture_rect_region(MALLET_FRAGMENTS, Rect2(corner, piece), source, Color(Color.WHITE, opacity))

func _draw_wood_fragments(origin: Vector2, age: float, jumped: bool, width: float, floor_y: float) -> void:
	var progress := age / HELMET_WOOD_TIME
	var travel := 1.0 - (1.0 - progress) * (1.0 - progress)
	var opacity: float = smoothstep(0.015, 0.045, age) * (1.0 - smoothstep(0.64, 1.0, progress))
	var lift := 5.0 if jumped else 0.0
	for index in range(WOOD_FLIGHT.size()):
		var flight: Vector3 = WOOD_FLIGHT[index]
		var offset := Vector2(flight.x * (0.12 + travel),
			(flight.y - lift) * travel + 43.0 * progress * progress)
		_draw_helmet_fragment(origin + offset, flight.z, index % 4, 0, opacity, false, width, floor_y)

func _draw_helmet_shell(head: Vector2, age: float, facing_left: bool, width: float, floor_y: float,
		lamp: bool) -> void:
	var progress := age / HELMET_SHELL_TIME
	var opacity: float = smoothstep(0.025, 0.062, age) * (1.0 - smoothstep(0.69, 1.0, progress))
	for index in range(2):
		var side := -1.0 if index == 0 else 1.0
		var drift := 29.0 * progress - 11.0 * progress * progress
		var fall := 63.0 * progress * progress - 42.0 * progress
		var at := head + Vector2(side * (4.0 + drift), fall - 4.0 - index * 2.0)
		_draw_helmet_fragment(at, 12.0, 1 - index if facing_left else index, 0 if lamp else 1,
			opacity, facing_left, width, floor_y, LAMP_HELMET_FRAGMENTS if lamp else HELMET_FRAGMENTS)

func _draw_helmet_fragment(at: Vector2, piece_width: float, column: int, row: int,
		opacity: float, flip: bool, width: float, floor_y: float,
		texture: Texture2D = HELMET_FRAGMENTS) -> void:
	var piece_size := Vector2(piece_width, roundf(piece_width * FRAGMENT_TILE.y / FRAGMENT_TILE.x))
	var corner := (at - piece_size * 0.5).round().clamp(
		Vector2(0, -PIXELS_PER_CELL), Vector2(width, floor_y) - piece_size)
	var source := Rect2(Vector2(column, row) * FRAGMENT_TILE, FRAGMENT_TILE)
	if flip:
		piece_size.x = -piece_size.x
	draw_texture_rect_region(texture, Rect2(corner, piece_size), source, Color(Color.WHITE, opacity))

func _draw_helmet_flash(contact: Vector2, age: float, width: float) -> void:
	var progress := age / HELMET_FLASH_TIME
	var alpha: float = 1.0 - smoothstep(0.40, 1.0, progress)
	var at := Vector2(clampf(contact.x, 16.0, width - 16.0), contact.y - 2.0)
	var rays := PackedVector2Array([Vector2(-16, -2), Vector2(-6, -4), Vector2(-10, -11),
		Vector2(-2, -6), Vector2(0, -14), Vector2(3, -6), Vector2(10, -11),
		Vector2(7, -4), Vector2(16, -2), Vector2(7, 0), Vector2(9, 3),
		Vector2(0, 1), Vector2(-9, 3), Vector2(-7, 0)])
	for index in range(rays.size()):
		rays[index] = at + (rays[index] * lerpf(0.88, 1.08, progress)).round()
	draw_colored_polygon(rays, Color(Color("e88a37"), alpha))
	draw_colored_polygon(PackedVector2Array([at + Vector2(-10, -2), at + Vector2(-2, -4),
		at + Vector2(0, -10), at + Vector2(2, -4), at + Vector2(10, -2),
		at + Vector2(0, 0)]), Color(Color("ffe7a1"), alpha))

func _draw_boots_exhaust(bounds: Rect2, floor_y: float) -> void:
	if boots_exhaust_life <= 0.0 or model.grounded or not model.boots_equipped:
		return
	var progress := 1.0 - boots_exhaust_life / BOOTS_EXHAUST_TIME
	var opacity: float = 1.0 - smoothstep(0.35, 1.0, progress)
	for nozzle: Vector2 in JUMP_NOZZLES:
		if model.facing < 0:
			nozzle.x = HERO_FRAME_PIXELS.x - nozzle.x
		var at := (bounds.position + nozzle / HERO_FRAME_PIXELS * bounds.size).round()
		var length := minf(roundf(lerpf(8.0, 2.0, progress)), floor_y - at.y)
		if length < 2.0:
			continue
		var shoulder := length / 3.0
		var taper := length * 0.8
		var flame := PackedVector2Array([at + Vector2(-1, 0), at + Vector2(1, 0),
			at + Vector2(2, shoulder), at + Vector2(1, taper), at + Vector2(0, length),
			at + Vector2(-1, taper), at + Vector2(-2, shoulder)])
		draw_colored_polygon(flame, Color(EXHAUST_FLAME, opacity))
		draw_rect(Rect2(at + Vector2(-1, 0), Vector2(2, roundf(shoulder))), Color(EXHAUST_CORE, opacity))

func _draw_spring_steam(width: float, floor_y: float) -> void:
	if spring_steam_life <= 0.0:
		return
	var elapsed := 1.0 - spring_steam_life / SPRING_STEAM_TIME
	var opacity: float = 1.0 - smoothstep(0.26, 1.0, elapsed)
	for index in range(5):
		var spread := float(index - 2)
		var radius := roundf(2.0 + absf(spread) * 0.35 + elapsed * 2.0)
		var center := _spring_steam_origin + Vector2(spread * (4.0 + elapsed * 6.0),
			-4.0 - elapsed * (13.0 - absf(spread) * 3.0))
		center.x = roundf(clampf(center.x, radius, width - radius))
		center.y = roundf(clampf(center.y, radius, floor_y - radius))
		draw_circle(center + Vector2(0, 1), radius + 1.0, Color(Color("80a39d"), opacity * 0.70))
		draw_circle(center, radius, Color(Color("e7ead2"), opacity))
		draw_rect(Rect2(center - Vector2(1, 2), Vector2(2, 1)), Color(Color("fff4d4"), opacity))

func _draw_speed_trail(bounds: Rect2, width: float) -> void:
	if not model.speed_boost_active:
		return
	var facing := float(model.facing)
	var center := bounds.get_center()
	for index in range(3):
		var x := center.x - (9.0 + index * 1.5) * facing
		var start := clampf(x, 0.0, width)
		var end := clampf(x - (13.0 - index * 2.0) * facing, 0.0, width)
		var y := roundf(center.y + 2.0 + index * 4.0)
		if absf(end - start) >= 2.0:
			draw_line(Vector2(start, y), Vector2(end, y), Color(Color("bddecb"), 0.62 - index * 0.12), 1.0)

func _draw_lamp_guides(width: float, floor_y: float) -> void:
	if model.lamp_active_time <= 0.0:
		return
	var fade := clampf(model.lamp_active_time * 4.0, 0.0, 1.0)
	var bounds := _hero_bounds()
	var facing := float(model.facing)
	var lens := bounds.get_center() + Vector2(6.0 * facing, -8.0)
	lens = lens.clamp(Vector2.ZERO, Vector2(width, floor_y))
	var far_x := clampf(lens.x + 55.0 * facing, 0.0, width)
	if absf(far_x - lens.x) >= 3.0:
		var spread := absf(far_x - lens.x) * 0.30
		var upper := Vector2(far_x, maxf(0.0, lens.y - spread))
		var lower := Vector2(far_x, minf(floor_y, lens.y + spread))
		draw_colored_polygon(PackedVector2Array([lens, upper, lower]), Color(EFFECT_AMBER, fade * 0.11))
		draw_colored_polygon(PackedVector2Array([lens, upper.lerp(lower, 0.25), upper.lerp(lower, 0.75)]),
			Color(CREAM, fade * 0.12))
	for column in model.lamp_columns():
		var x := (float(column) + 0.5) * PIXELS_PER_CELL
		for y in range(2, int(floor_y) - 7, 12):
			draw_rect(Rect2(x - 2.0, float(y), 4.0, 7.0), Color(INK, fade * 0.50))
			draw_rect(Rect2(x - 1.0, float(y) + 1.0, 2.0, 5.0), Color(CREAM, fade * 0.72))
		var mark := Vector2(x, floor_y - 7.0)
		draw_rect(Rect2(mark - Vector2(7, 2), Vector2(14, 4)), Color(EFFECT_AMBER, fade))
		draw_rect(Rect2(mark - Vector2(2, 7), Vector2(4, 14)), Color(EFFECT_AMBER, fade))
		draw_rect(Rect2(mark - Vector2(4, 1), Vector2(8, 2)), Color(CREAM, fade))
		draw_rect(Rect2(mark - Vector2(1, 4), Vector2(2, 8)), Color(CREAM, fade))

func _crush_strength() -> float:
	return smoothstep(0.0, 0.39, crush_progress)


func _crushed_height(strength: float) -> float:
	return roundf(lerpf(HERO_SIZE.y, 7.0, strength))


func _crush_star_opacity() -> float:
	return smoothstep(0.53, 0.74, crush_progress)


func crush_geometry(impact: Dictionary) -> Dictionary[String, Rect2]:
	var strength := _crush_strength()
	var floor_y := model.tuning.rows * PIXELS_PER_CELL
	var hero := _hero_bounds()
	var player_feet := roundf((model.player.y + model.tuning.player_height) * PIXELS_PER_CELL)
	var feet := roundf(lerpf(hero.end.y, minf(player_feet, floor_y), strength))
	hero.size.y = _crushed_height(strength)
	hero.position.y = feet - hero.size.y
	var overlap := roundf(4.0 * strength)
	var crate := _impact_crate_bounds(impact, hero.position.y + overlap, floor_y)
	# A nearby stack can stop the crate before it reaches the usual pose.
	hero.position.y = minf(hero.position.y, crate.end.y - overlap)
	hero = _spread_squashed_hero(hero, strength)
	var geometry: Dictionary[String, Rect2] = {"hero": hero, "crate": crate}
	return geometry

func _spread_squashed_hero(bounds: Rect2, strength: float) -> Rect2:
	var left := 0.0
	var right := model.tuning.columns * PIXELS_PER_CELL
	var center_x := bounds.get_center().x
	# Preserve the base pose while keeping any extra spread out of adjacent crates.
	for crate in model.crates:
		var at := _crate_origin(float(crate.x), float(crate.y))
		if at.y >= bounds.end.y or at.y + PIXELS_PER_CELL <= bounds.position.y:
			continue
		if at.x + PIXELS_PER_CELL <= center_x:
			left = maxf(left, at.x + PIXELS_PER_CELL)
		elif at.x >= center_x:
			right = minf(right, at.x)
	var spread := roundf(10.0 * strength)
	var x := maxf(bounds.position.x - spread, minf(left, bounds.position.x))
	var end_x := minf(bounds.end.x + spread, maxf(right, bounds.end.x))
	return Rect2(x, bounds.position.y, end_x - x, bounds.size.y)

func _impact_crate_bounds(impact: Dictionary, target_bottom: float, floor_y: float) -> Rect2:
	var x := float(impact.x)
	var bottom := float(impact.y) + 1.0
	var at := _crate_origin(x, float(impact.y))
	# The cosmetic descent stops at the same solid surfaces as a falling crate.
	for crate in model.crates:
		if float(crate.y) + StackSimulation.EPS < bottom or crate.id == impact.id:
			continue
		var other_x := float(crate.x)
		if x < other_x + 1.0 and x + 1.0 > other_x:
			floor_y = minf(floor_y, roundf(float(crate.y) * PIXELS_PER_CELL))
	at.y = maxf(at.y, minf(floor_y, target_bottom) - PIXELS_PER_CELL)
	return Rect2(at, Vector2.ONE * PIXELS_PER_CELL)

func _draw_crush(impact: Dictionary, width: float) -> void:
	var geometry := crush_geometry(impact)
	var pose := geometry["hero"]
	var crate := geometry["crate"]
	var reach: float = smoothstep(0.13, 0.40, crush_progress)
	_draw_hero(pose, hero_frame() if crush_progress == 0.0 else "idle")
	if reach > 0.0:
		for x in [pose.position.x, pose.end.x - 4.0]:
			var glove := Vector2(x, pose.end.y - 4.0)
			draw_rect(Rect2(glove, Vector2(4, 3)), Color(INK, reach))
			draw_rect(Rect2(glove + Vector2(1, 0), Vector2(2, 2)), Color(Color("f1bb83"), reach))
	_draw_crate(crate, int(impact.variant), str(impact.material))
	if reach > 0.0:
		var center := _hero_bounds().get_center().x
		for x in [center - 6.0, center + 2.0]:
			var boot := Vector2(x, pose.end.y - 5.0)
			draw_rect(Rect2(boot, Vector2(4, 5)), Color(INK, reach))
			draw_rect(Rect2(boot + Vector2(1, 1), Vector2(2, 3)), Color(Color("79583c"), reach))
	_draw_crush_marks(crate, pose.end.y, width)

func _draw_crush_marks(crate: Rect2, feet: float, width: float) -> void:
	var shock: float = smoothstep(-0.05, 0.10, crush_progress) * (1.0 - smoothstep(0.12, 0.36, crush_progress))
	var dust: float = 1.0 - smoothstep(0.13, 0.44, crush_progress)
	for side: float in [-1.0, 1.0]:
		var edge := crate.get_center().x + crate.size.x * side * 0.5
		if edge + side * 9.0 >= 0.0 and edge + side * 9.0 <= width:
			var contact := Vector2(edge, crate.end.y - 4.0)
			if shock > 0.0:
				draw_colored_polygon(PackedVector2Array([contact + Vector2(side, 2),
					contact + Vector2(side * 9, -7), contact + Vector2(side * 6, -1),
					contact + Vector2(side * 9, 0), contact + Vector2(side * 5, 2),
					contact + Vector2(side * 6, 4)]), Color(EFFECT_AMBER, shock))
			if dust > 0.0:
				draw_rect(Rect2(edge + side * 7.0 - 1.0, feet - 5.0, 3.0, 2.0), Color(EFFECT_DUST, dust * 0.78))
				draw_rect(Rect2(edge + side * 4.0 - 1.0, feet - 3.0, 2.0, 2.0), Color(EFFECT_DUST, dust * 0.62))
	var stars := _crush_star_opacity()
	if stars > 0.0:
		for index in range(-1, 2):
			var lift := 3.0 * absf(float(index)) + roundf((1.0 - stars) * 3.0)
			var center := Vector2(clampf(crate.get_center().x + index * 9.0, 3.0, width - 3.0),
				crate.position.y - 9.0 + lift)
			_draw_crush_star(center, stars)

func _draw_crush_star(center: Vector2, opacity: float) -> void:
	var shape := PackedVector2Array([center + Vector2(0, -3), center + Vector2(1, -1),
		center + Vector2(3, -1), center + Vector2(2, 1), center + Vector2(2, 3), center + Vector2(0, 2),
		center + Vector2(-2, 3), center + Vector2(-2, 1), center + Vector2(-3, -1), center + Vector2(-1, -1)])
	draw_colored_polygon(shape, Color(EFFECT_AMBER, opacity))
	draw_rect(Rect2(center, Vector2.ONE), Color(Color("fff0be"), opacity))

func _draw_choices() -> void:
	var anchors := {}
	for item in model.ground_items:
		if not item.has("choice"):
			continue
		var at := _crate_origin(item.x, item.y)
		var pulse := 0.5 + 0.5 * sin(model.elapsed*5)
		draw_circle(at - Vector2(0,9), 13 + pulse, Color(GOLD,0.10))
		draw_circle(at - Vector2(0,9), 10, Color(GOLD,0.15))
		draw_rect(Rect2(at - Vector2(8,18 + 4*pulse), Vector2(2,2)), CREAM)
		draw_rect(Rect2(at + Vector2(6,-22 + 3*pulse), Vector2(2,2)), GOLD)
		if anchors.has(item.choice):
			var origin: Vector2 = anchors[item.choice]
			var length := origin.distance_to(at)
			if length > 4:
				draw_dashed_line(origin - Vector2(0,2), at - Vector2(0,2), Color(GOLD,0.8), 1, 3)
		anchors[item.choice] = at
		draw_rect(Rect2(at - Vector2(12,4), Vector2(24,5)), INK)
		draw_rect(Rect2(at - Vector2(11,4), Vector2(22,2)), GOLD)
		draw_rect(Rect2(at - Vector2(3,3), Vector2(6,3)), Color("92603d"))
		draw_rect(Rect2(at - Vector2(2,3), Vector2(4,1)), CREAM)
	for item in model.rewards.retracting:
		var u := (model.ticks - int(item.tick)) / 24.0
		var at := _crate_origin(item.x, item.y)
		var extent := Vector2(20, 17) * (1.0 - u)
		_draw_tool(item.kind, Rect2(at - Vector2(extent.x*0.5, extent.y), extent), Color(Color.WHITE, 1.0-u))
		draw_rect(Rect2(at - Vector2(extent.x*0.5,2), Vector2(extent.x,2)), GOLD)


const FLYWHEEL_COLORS := {"head": Color("85e5ff"), "hands": Color("ffb448"), "feet": Color("90f5b2")}


func _flywheel_at(bounds: Rect2, slot: String) -> Vector2:
	var turn := model.elapsed * 3.0
	var offset := Vector2(sin(turn)*5, -17 + sin(turn*2)*2)
	if slot == "hands":
		offset = Vector2(-model.facing * 14, sin(turn)*4)
	elif slot == "feet":
		offset = Vector2(-model.facing * 9, 8 + sin(turn)*2)
	var at := (bounds.get_center() + offset).round()
	return at.clamp(Vector2(5,-16), Vector2(model.tuning.columns*PIXELS_PER_CELL-5, model.tuning.rows*PIXELS_PER_CELL-5))


func _draw_clockwork(bounds: Rect2) -> void:
	var works := model.clockwork
	for slot: String in FLYWHEEL_COLORS:
		var rank := int(works.level[slot])
		if rank == 0:
			continue
		var active_gear := (works.guard_wait <= 0 if slot == "head" else
			works.loader_wait <= 0 if slot == "hands" else model.dash_ready())
		var at := _flywheel_at(bounds, slot)
		var paint: Color = FLYWHEEL_COLORS[slot]
		var tint := paint if active_gear else paint.darkened(0.55)
		draw_circle(at, 5, Color(tint,0.2))
		draw_circle(at, 4, INK)
		for tooth in range(6):
			var angle := tooth * PI/3 + model.elapsed * (2+rank)
			var pos := at + (Vector2.from_angle(angle)*3.5).round()
			draw_rect(Rect2(pos-Vector2.ONE,Vector2(2,2)), tint)
		draw_circle(at, 2.7, tint)
		draw_circle(at, 1.4, CREAM if active_gear else INK)
		for i in range(rank):
			draw_rect(Rect2(at + Vector2((i-(rank-1)*0.5)*3-1,4), Vector2(2,1)), paint)
	for flash in works.flashes:
		var u := clampf((model.ticks-int(flash.tick))/33.0,0,1)
		var at: Vector2 = flash.at * PIXELS_PER_CELL
		var tint := Color(FLYWHEEL_COLORS[flash.slot], 1-u)
		draw_line(_flywheel_at(bounds, flash.slot), at, tint, 2.0)
		draw_arc(at, 5+14*u, 0, TAU, 16, tint, 1.5)
		for i in range(8):
			var p := at + Vector2.from_angle(i * PI/4) * (4+17*u)
			draw_rect(Rect2(p.round(),Vector2(2,2)), tint)


func _draw_recharge(bounds: Rect2, floor_y: float) -> void:
	var age := model.ticks - model.recharge_tick
	if age >= 56:
		return
	var end := bounds.get_center()
	var from := Vector2(end.x, floor_y)
	var color := Color(RAIL_BLUE, 1.0-age/56.0)
	var points := PackedVector2Array([from])
	for i in range(1, 9):
		var pos := from.lerp(end, minf(1, age/18.0)*i/8)
		pos.x += roundf(3.0*sin(i*7.0+age*0.5))
		points.append(pos)
	draw_polyline(points, color, 2)
	draw_arc(end, 11 + age/5.0, 0, TAU, 20, color, 1.5)


func _draw_dash(bounds: Rect2) -> void:
	if model.dash_dust_time > 0:
		var u := 1.0 - model.dash_dust_time / 0.18
		for i in range(6):
			var offset := Vector2((i - 2.5) * (1.0 + 2.6*u), -2 - (3 + i%3*3) * u)
			draw_rect(Rect2((model.dash_stop * PIXELS_PER_CELL + offset).round(), Vector2(3,2)),
				Color(EFFECT_DUST, 1.0-u))
	if model.dash_remaining <= 0:
		return
	var back := Vector2(-model.facing, 0)
	var neck := bounds.get_center() + back * 3
	for i in range(3):
		draw_line(neck + back * 4 + Vector2(0, i*5-3), neck + back * (28-i*6) + Vector2(0, i*5-3),
			Color("93e3df", 0.6-i*0.14), 2)
	for i in range(18):
		var at := neck + back * i + Vector2(0, roundf(1.6*sin(i*0.4+model.elapsed*42)))
		draw_rect(Rect2(at, Vector2(1,3)), Color("b84932"))
		draw_rect(Rect2(at, Vector2.ONE), Color("ffac51"))


func _draw_field_objects() -> void:
	var width := model.tuning.columns * PIXELS_PER_CELL
	var floor_y := model.tuning.rows * PIXELS_PER_CELL
	var phase := clear_animation_phase()
	var collapse_elapsed := model.clear_elapsed - model.tuning.clear_flash_time
	if phase == "glow" or phase == "retreat":
		_draw_clearing_row(width, floor_y, phase)
	elif phase == "collapse":
		var openness: float = 1.0 - smoothstep(0.0, CLEAR_LIP_TIME, collapse_elapsed)
		var row := Rect2(0.0, floor_y - PIXELS_PER_CELL, width, PIXELS_PER_CELL)
		_draw_receiving_slot(row, openness)
		_draw_receiving_lip(row, openness)
	var impact := {}
	for crate in model.crates:
		if float(crate.y) < -1.0 or model.is_clearing_crate(int(crate.id)):
			continue
		if crush_progress >= 0.0 and int(crate.id) == model.impact_crate_id:
			impact = crate
			continue
		var position := _crate_origin(float(crate.x), float(crate.y))
		_draw_crate(Rect2(position, Vector2.ONE * PIXELS_PER_CELL), int(crate.variant), str(crate.material))
		_draw_cargo_detail(position, crate)
	_draw_choices()
	for item in model.ground_items:
		var at := _crate_origin(float(item.x), float(item.y))
		var bounds := Rect2(at - Vector2(10, 16), Vector2(20, 16))
		if WORKSHOP_ICONS.has(item.kind):
			draw_texture_rect(WORKSHOP_ICONS[item.kind], Rect2(at - Vector2(10, 20), Vector2(20, 20)), false)
		else:
			draw_texture_rect_region(GROUND_ATLAS, bounds, ground_icon_region(item.kind))
		if item.get("row_splinters", false):
			var age := (model.ticks - int(item.born)) * StackSimulation.STEP
			if item.born >= 0 and age < HELMET_WOOD_TIME:
				_draw_wood_fragments(_crate_origin(item.x, item.origin_y), age, false, width, floor_y)
	_draw_traps()
	_draw_repair_flight()
	if impact.is_empty():
		var bounds := _hero_bounds()
		var compression := float(model.spring_charge_stages)
		if model.trap_hold_time > 0.0:
			compression += 2.0
		bounds.position.y += compression
		bounds.size.y -= compression
		_draw_lamp_guides(width, floor_y)
		_draw_speed_trail(bounds, width)
		if model.dash_remaining > 0:
			bounds.position += Vector2(-2, 5)
			bounds.size += Vector2(4, -5)
		_draw_dash(bounds)
		_draw_recharge(bounds, floor_y)
		_draw_clockwork(bounds)
		_draw_spring_steam(width, floor_y)
		_draw_boots_exhaust(bounds, floor_y)
		_draw_mallet_hero(bounds, hero_frame(), Transform2D(0, Vector2.ONE * cell / PIXELS_PER_CELL, 0, field.position))
		if model.watch_cap_active:
			_draw_watch_aura(bounds)
	else:
		_draw_crush(impact, width)
	_draw_workshop_impacts(width, floor_y)
	if active:
		_draw_helmet_impacts(width, floor_y)
		_draw_glove_fragments(width, floor_y)
		_draw_mallet_impacts(width, floor_y)
	if phase == "collapse":
		_draw_clear_dust(width, floor_y, collapse_elapsed)

func _draw_warehouse() -> void:
	var outer := field.grow(WAREHOUSE_FRAME)
	draw_rect(outer.grow(3),Color("0a1e28"))
	draw_rect(outer,Color("74442f"))
	draw_rect(outer.grow(-2),Color("ae6b36"))
	for offset in [3,7,11]:
		draw_line(outer.position+Vector2(offset,2),Vector2(outer.position.x+offset,outer.end.y-2),Color("cc8643"),1)
		draw_line(Vector2(outer.end.x-offset,outer.position.y+2),outer.end-Vector2(offset,2),Color("8d512e"),1)
	draw_line(outer.position+Vector2(3,3),Vector2(outer.end.x-3,outer.position.y+3),Color("efba6d"),2)
	draw_rect(field.grow(2),Color("0f2936"))
	draw_rect(field,Color("193a47"))
	for row in range(model.tuning.rows):
		for column in range(model.tuning.columns):
			if (row+column)%2 == 0: draw_rect(Rect2(field.position+Vector2(column,row)*cell,Vector2.ONE*cell),Color(0.15,0.29,0.34,0.17))
	for column in range(model.tuning.columns+1):
		draw_line(field.position+Vector2(column*cell,0),Vector2(field.position.x+column*cell,field.end.y),Color(0.30,0.49,0.52,0.28),1)
	for row in range(model.tuning.rows+1):
		draw_line(field.position+Vector2(0,row*cell),Vector2(field.end.x,field.position.y+row*cell),Color(0.30,0.49,0.52,0.28),1)
	_bracket(outer.position,Vector2.ONE)
	_bracket(Vector2(outer.end.x,outer.position.y),Vector2(-1,1))
	_bracket(Vector2(outer.position.x,outer.end.y),Vector2(1,-1))
	_bracket(outer.end,Vector2(-1,-1))
	draw_set_transform(field.position, 0.0, Vector2.ONE * cell / PIXELS_PER_CELL)
	_draw_cranes()
	_draw_field_objects()
	draw_set_transform(Vector2.ZERO)
	var floor_y := field.end.y
	draw_rect(Rect2(field.position.x-8,floor_y,field.size.x+16,8),Color("bc8549"))
	draw_rect(Rect2(field.position.x-7,floor_y+1,field.size.x+14,2),Color("f4ce89"))
	for tile in range(model.tuning.columns*2):
		var x := field.position.x+tile*cell*0.5
		draw_line(Vector2(x,floor_y+1),Vector2(x-2,floor_y+7),Color("79502e"),1)
		draw_line(Vector2(x+3,floor_y+5),Vector2(x+cell*.5-3,floor_y+5),Color("dca65f"),1)

func _draw_equipment_body() -> void:
	if equipment_strip.has_area():
		draw_rect(equipment_strip, Color("132c35"))
		draw_rect(equipment_strip, Color("567679"), false, 1)
	if equipment_strip.has_area() or side_hud:
		for kind in ["helmet", "gloves", "boots"]:
			if side_hud and not model.equipped_in_slot(kind).is_empty():
				continue
			var well := Rect2(badge_position(kind, Vector2(BADGE_WIDTH, BADGE_HEIGHT)), Vector2(BADGE_WIDTH, BADGE_HEIGHT))
			draw_rect(well, Color("10232c"))
			draw_rect(well, Color("39555b"), false, 1)
			draw_texture_rect_region(GROUND_ATLAS, Rect2(well.get_center() - Vector2(10, 8), Vector2(20, 16)),
				ground_icon_region(kind), Color(0.55, 0.65, 0.65, 0.7))
			if equipment_strip.has_area():
				var slot := strip_slot(kind)
				draw_line(Vector2(slot.end.x, slot.position.y + 8), Vector2(slot.end.x, slot.end.y - 8), Color("334c53"))
	var body := equipment_body
	var plate := body.grow(3)
	draw_rect(plate, Color("17323e"))
	draw_rect(plate, Color("45606a"), false, 1)
	for y in range(6, int(plate.size.y), 8):
		draw_line(plate.position + Vector2(1, y), plate.position + Vector2(4, y), Color("45606a"))
	var transform := Transform2D(0, body.size / HERO_SIZE, 0, body.position)
	draw_set_transform_matrix(transform)
	if crush_progress >= 0.0:
		var height := _crushed_height(_crush_strength())
		var pose := Rect2(0, HERO_SIZE.y - height, HERO_SIZE.x, height)
		_draw_hero(pose, hero_frame() if crush_progress == 0.0 else "idle")
		var stars := _crush_star_opacity()
		if stars > 0.0:
			_draw_crush_star(Vector2(8, pose.position.y - 6), stars)
	else:
		var compression := float(model.spring_charge_stages)
		var bounds := Rect2(Vector2(0, compression), HERO_SIZE - Vector2(0, compression))
		_draw_mallet_hero(bounds, hero_frame(), transform)
	draw_set_transform(Vector2.ZERO)


func _draw_controls() -> void:
	for action in controls:
		var rect: Rect2 = controls[action]
		var down: bool = (pressed_actions.has(action)
			or (action == "mallet" and mallet_animation_phase() != "none")
			or (action == "lamp" and model.lamp_active_time > 0.0)
			or (action == "watch_cap" and model.watch_cap_active))
		var grabbing: bool = action == "grab" and model.grabbed_crate_id >= 0
		var p := rect.position
		var s := rect.size
		var points := PackedVector2Array([p+Vector2(7,0),p+Vector2(s.x-7,0),p+Vector2(s.x,7),p+Vector2(s.x,s.y-7),p+Vector2(s.x-7,s.y),p+Vector2(7,s.y),p+Vector2(0,s.y-7),p+Vector2(0,7)])
		draw_colored_polygon(points, EFFECT_AMBER if grabbing else (GOLD if down else Color("6d8385")))
		var inside := rect.grow(-2)
		var a := inside.position
		var b := inside.end
		var fill := Color("443a30") if grabbing else (Color("34565d") if down else Color("193844"))
		draw_colored_polygon(PackedVector2Array([a+Vector2(5,0),Vector2(b.x-5,a.y),Vector2(b.x,a.y+5),b-Vector2(0,5),b-Vector2(5,0),Vector2(a.x+5,b.y),Vector2(a.x,b.y-5),a+Vector2(0,5)]), fill)
		draw_line(p+Vector2(7,3),p+Vector2(s.x-7,3), EFFECT_AMBER if grabbing else Color("b3c6b5"),1)
		for at in [p+Vector2(6,6),p+Vector2(s.x-7,6),p+Vector2(6,s.y-7),p+s-Vector2(7,7)]: _bolt(at)
		if action == "dash":
			var ready := model.dash_ready()
			if not ready:
				var level := 1.0 - clampf(model.dash_cooldown / model.tuning.dash_recovery, 0, 1)
				draw_rect(Rect2(a.x + 4, b.y - 4 - (inside.size.y - 8) * level,
					inside.size.x - 8, (inside.size.y - 8) * level), Color("28606b"))
			for dx: float in [-6.0, 6.0]:
				var c := rect.get_center() + Vector2(dx, -3 if keyboard_hints else 0)
				draw_polyline(PackedVector2Array([c + Vector2(-5,-9), c + Vector2(4,0),
					c + Vector2(-5,9)]), GOLD if ready else Color("829695"), 4)
			if keyboard_hints:
				draw_string(FONT, Vector2(p.x, b.y-4), "X", HORIZONTAL_ALIGNMENT_CENTER, s.x, 11, CREAM)
		elif action == "grab":
			var source := Rect2(Vector2(GRAB_ICON_SIZE.x if grabbing else 0.0, 0), GRAB_ICON_SIZE)
			var icon_at := rect.get_center() - GRAB_ICON_SIZE * 0.5
			if grabbing:
				icon_at.y -= 4.0
				var indicator := Vector2(rect.get_center().x, rect.end.y - 8.0)
				draw_circle(indicator, 5.0, Color(0.89, 0.51, 0.18, 0.22))
				draw_circle(indicator, 3.0, EFFECT_AMBER)
				draw_rect(Rect2(indicator - Vector2.ONE, Vector2(2, 2)), CREAM)
			draw_texture_rect_region(GRAB_ICONS, Rect2(icon_at, GRAB_ICON_SIZE), source)
		elif ACTION_ICONS.has(action) or WORKSHOP_ICONS.has(action):
			var icon_size := Vector2(32, 32)
			var icon: Texture2D = ACTION_ICONS.get(action, WORKSHOP_ICONS.get(action))
			draw_texture_rect(icon, Rect2(rect.get_center() - icon_size * 0.5, icon_size), false)
		else:
			var direction := Vector2.UP if action == "jump" else (Vector2.LEFT if action == "left" else Vector2.RIGHT)
			_draw_arrow(rect.get_center() + Vector2(1, 2), direction, Color("0b2632"))
			_draw_arrow(rect.get_center(), direction, CREAM)

func _draw_arrow(center: Vector2,direction: Vector2,color: Color) -> void:
	var normal := Vector2(-direction.y,direction.x)
	draw_colored_polygon(PackedVector2Array([center+direction*12,center-direction*2+normal*10,center-direction*2+normal*4,center-direction*12+normal*4,center-direction*12-normal*4,center-direction*2-normal*4,center-direction*2-normal*10]),color)
