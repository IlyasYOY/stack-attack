class_name StackTuning
extends Resource
## Prototype values, kept separate from the rules and the viewport.
@export var columns: int = 10
@export var rows: int = 11
@export var player_speed: float = 3.6
@export var player_width: float = 0.56
@export var player_height: float = 0.88
@export var gravity: float = 24.0
@export var jump_speed: float = 8.8
@export var crate_gravity: float = 17.0
@export var crate_fall_speed: float = 6.0
@export var push_speed: float = 3.1
@export var crane_speed: float = 3.0
@export var crane_wait_min: float = 0.35
@export var crane_wait_max: float = 1.1
@export var crane_open_time: float = 0.23
@export var points_per_line: int = 100
@export var clear_flash_time: float = 0.22
@export var collapse_time: float = 0.25

@export_group("Dash")
@export var dash_distance := 2.0
@export var dash_boot_distance := 3.0
@export var dash_duration := 0.16
@export var dash_recovery := 1.4
@export var dash_push_speed := 9.0

@export_group("Deliveries")
@export var batch_min := 6
@export var batch_max := 10
@export var pattern_chance := 0.7
@export var tower_limit := 7
@export var iron_chance := 0.10
@export var spring_chance := 0.07
@export var tools_chance := 0.05
@export var spring_height := 3.0
@export var chain_limit := 4

@export_group("Shift progression")
@export var deliveries_per_step := 5.0
@export var batch_speed_step := 0.20
@export var max_delivery_rate := 1.6
@export var guard_interval := 16.0
@export var loader_interval := 9.0
@export var dash_haste := 0.28
