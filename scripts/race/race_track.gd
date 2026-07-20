extends Node2D

@export var total_laps = 3
@export var total_checkpoints = 4







@export var ai_benchmark_mode := false
@export var benchmark_ai_path: NodePath = NodePath("AICarMedium")

var race_started = false
var race_finished = false

var race_start_time = 0.0
var lap_start_time = 0.0

var total_elapsed_time = 0.0
var current_lap_time = 0.0
var previous_lap_time = 0.0
var best_lap_time = 999999.0

var next_checkpoint = 1
var racers: Array[RacerData] = []

var benchmark_ai_car: Node = null

var speedometer_panel: PanelContainer = null
var speedometer_label: Label = null

var race_summary_panel: PanelContainer = null
var race_summary_label: Label = null
var race_again_button: Button = null
var main_menu_button: Button = null

var max_speed_kmh := 0.0
var speed_sum_kmh := 0.0
var speed_sample_count := 0





var telemetry_sample_count := 0

var telemetry_speed_sum_kmh := 0.0
var telemetry_max_speed_kmh := 0.0

var telemetry_acceleration_sum := 0.0
var telemetry_peak_acceleration := 0.0

var telemetry_braking_sum := 0.0
var telemetry_peak_braking := 0.0

var telemetry_grip_usage_sum := 0.0
var telemetry_max_grip_usage := 0.0

var telemetry_slip_angle_sum_deg := 0.0
var telemetry_max_slip_angle_deg := 0.0

var telemetry_downforce_sum_n := 0.0
var telemetry_max_downforce_n := 0.0

var telemetry_drag_sum_n := 0.0
var telemetry_max_drag_n := 0.0

var telemetry_throttle_sum := 0.0
var telemetry_brake_input_sum := 0.0

var telemetry_previous_speed_mps := -1.0





var sector_start_time := 0.0
var current_sector_number := 1
var current_lap_sector_times: Array = []
var last_lap_sector_times: Array = []
var best_sector_times: Array = []

var current_sector_telemetry: Dictionary = {}
var current_lap_sector_telemetry: Dictionary = {}
var last_lap_sector_telemetry: Dictionary = {}
var best_sector_telemetry: Dictionary = {}

@onready var leaderboard_manager = $LeaderboardManager
@onready var race_ui = $CanvasLayer


func _ready():
	setup_racers()
	sync_player_car_with_gamestate()
	race_ui.setup()
	setup_speedometer()
	setup_race_summary_panel()
	setup_signals()
	setup_ai()
	leaderboard_manager.setup(racers, $ProgressPath)


	lock_all_cars()
	update_ui()
	race_ui.show_pre_race_screen()
	race_ui.start_race_pressed.connect(start_countdown)
	$PlayerCar/P1Label.visible = true



func setup_racers():
	racers.clear()
	racers.append(RacerData.new("Player", $PlayerCar))
	racers.append(RacerData.new("Easy AI", $AICarEasy))
	racers.append(RacerData.new("Medium AI", $AICarMedium))
	racers.append(RacerData.new("Hard AI", $AICarHard))


func sync_player_car_with_gamestate():
	var saved_car = GameState.get_selected_car()

	if saved_car == null:
		return

	$PlayerCar.car_design = saved_car

	if GameState.has_method("force_apply_saved_aero_to_car"):
		GameState.force_apply_saved_aero_to_car($PlayerCar.car_design)
	else:
		$PlayerCar.car_design.calculate_stats()


func setup_signals():
	$FinishLine.body_entered.connect(_on_finish_line_body_entered)

	for checkpoint in $Checkpoints.get_children():
		checkpoint.body_entered.connect(_on_checkpoint_body_entered.bind(checkpoint.name))


func setup_ai():
	$AICarEasy.set_waypoints($AIWaypointsEasy.get_children())
	$AICarMedium.set_waypoints($AIWaypointsMedium.get_children())
	$AICarHard.set_waypoints($AIWaypointsHard.get_children())

	if ai_benchmark_mode:
		setup_ai_benchmark_mode()


func setup_ai_benchmark_mode():
	benchmark_ai_car = get_node_or_null(benchmark_ai_path)

	if benchmark_ai_car == null:
		push_error("AI Benchmark Mode: benchmark AI node was not found at " + str(benchmark_ai_path))
		ai_benchmark_mode = false
		return

	if not benchmark_ai_car.has_method("enable_benchmark_mode"):
		push_error("AI Benchmark Mode: benchmark AI is missing enable_benchmark_mode(). Use the updated ai_car.gd.")
		ai_benchmark_mode = false
		return

	var benchmark_design = GameState.get_selected_car()

	if benchmark_design == null:
		push_error("AI Benchmark Mode: no selected car preset was available.")
		ai_benchmark_mode = false
		return

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		if GameState.has_method("force_apply_saved_aero_to_car"):
			GameState.force_apply_saved_aero_to_car(benchmark_design)
		else:
			benchmark_design.calculate_stats()
	else:
		benchmark_design.calculate_stats()

	benchmark_ai_car.enable_benchmark_mode(benchmark_design)

	
	
	var cars_to_check = [$PlayerCar, $AICarEasy, $AICarMedium, $AICarHard]
	for car in cars_to_check:
		if car != benchmark_ai_car:
			disable_non_benchmark_car(car)




func disable_non_benchmark_car(car: Node):
	if car == null:
		return

	if car.has_method("set_can_drive"):
		car.set_can_drive(false)

	if car is CanvasItem:
		var canvas_item = car as CanvasItem
		canvas_item.visible = false

	if car is CollisionObject2D:
		var collision_car = car as CollisionObject2D
		collision_car.collision_layer = 0
		collision_car.collision_mask = 0


func get_tracked_race_car() -> Node:
	if ai_benchmark_mode:
		if benchmark_ai_car == null:
			benchmark_ai_car = get_node_or_null(benchmark_ai_path)
		return benchmark_ai_car

	return $PlayerCar


func get_tracked_car_design():
	var tracked_car = get_tracked_race_car()

	if tracked_car == null:
		return null

	if tracked_car.has_method("get_active_design"):
		var active_design = tracked_car.get_active_design()
		if active_design != null:
			return active_design

	var design = tracked_car.get("car_design")

	if design != null:
		return design

	return GameState.get_selected_car()


func is_tracked_race_body(body: Node) -> bool:
	var tracked_car = get_tracked_race_car()
	return tracked_car != null and body == tracked_car


func get_tracked_racer_name() -> String:
	if ai_benchmark_mode:
		return "Hard AI"

	return "Player"


func get_tracked_speed_kmh() -> float:
	var tracked_car = get_tracked_race_car()

	if tracked_car == null:
		return 0.0

	var estimated_mps = tracked_car.velocity.length() / 10.0
	return estimated_mps * 3.6


func get_tracked_race_position() -> int:
	if not ai_benchmark_mode:
		return leaderboard_manager.get_player_position()

	var sorted_racers = leaderboard_manager.get_sorted_racers()
	var tracked_name = get_tracked_racer_name()

	for i in range(sorted_racers.size()):
		var racer = sorted_racers[i]
		if racer != null and racer.racer_name == tracked_name:
			return i + 1

	return 1


func setup_speedometer():
	speedometer_panel = PanelContainer.new()
	speedometer_panel.name = "SpeedometerPanel"
	race_ui.add_child(speedometer_panel)

	speedometer_panel.anchor_left = 1.0
	speedometer_panel.anchor_top = 0.0
	speedometer_panel.anchor_right = 1.0
	speedometer_panel.anchor_bottom = 0.0
	speedometer_panel.offset_left = -350
	speedometer_panel.offset_top = 70
	speedometer_panel.offset_right = -20
	speedometer_panel.offset_bottom = 230
	speedometer_panel.z_index = 999
	speedometer_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.03, 0.03, 0.04, 0.92)
	style.border_color = Color(0.9, 0.9, 1.0, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_top = 14
	style.content_margin_right = 16
	style.content_margin_bottom = 14
	speedometer_panel.add_theme_stylebox_override("panel", style)

	var margin = MarginContainer.new()
	margin.name = "SpeedometerMargin"
	speedometer_panel.add_child(margin)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 8)

	speedometer_label = Label.new()
	speedometer_label.name = "SpeedometerLabel"
	margin.add_child(speedometer_label)

	speedometer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speedometer_label.add_theme_font_size_override("font_size", 24)
	speedometer_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	speedometer_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	update_speedometer()


func setup_race_summary_panel():
	race_summary_panel = PanelContainer.new()
	race_summary_panel.name = "RaceSummaryPanel"
	race_ui.add_child(race_summary_panel)

	race_summary_panel.anchor_left = 1.0
	race_summary_panel.anchor_top = 0.0
	race_summary_panel.anchor_right = 1.0
	race_summary_panel.anchor_bottom = 0.0

	race_summary_panel.offset_left = -620
	race_summary_panel.offset_top = 250
	race_summary_panel.offset_right = -20
	race_summary_panel.offset_bottom = 930

	race_summary_panel.z_index = 1000
	race_summary_panel.visible = false
	race_summary_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	race_summary_panel.custom_minimum_size = Vector2(600, 680)

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.025, 0.035, 0.96)
	style.border_color = Color(0.95, 0.95, 1.0, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_top = 14
	style.content_margin_right = 16
	style.content_margin_bottom = 14
	race_summary_panel.add_theme_stylebox_override("panel", style)

	var margin = MarginContainer.new()
	margin.name = "RaceSummaryMargin"
	race_summary_panel.add_child(margin)

	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 10)

	var vbox = VBoxContainer.new()
	vbox.name = "RaceSummaryVBox"
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)

	var scroll = ScrollContainer.new()
	scroll.name = "RaceSummaryScroll"
	vbox.add_child(scroll)

	scroll.custom_minimum_size = Vector2(560, 560)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO

	race_summary_label = Label.new()
	race_summary_label.name = "RaceSummaryLabel"
	scroll.add_child(race_summary_label)

	race_summary_label.custom_minimum_size = Vector2(535, 0)
	race_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	race_summary_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN

	race_summary_label.add_theme_font_size_override("font_size", 15)
	race_summary_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	race_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	race_summary_label.clip_text = false
	race_summary_label.text = "Race summary will appear here."

	var button_row = HBoxContainer.new()
	button_row.name = "RaceSummaryButtonRow"
	vbox.add_child(button_row)

	button_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button_row.alignment = BoxContainer.ALIGNMENT_CENTER
	button_row.add_theme_constant_override("separation", 12)

	race_again_button = Button.new()
	race_again_button.name = "RaceAgainButton"
	race_again_button.text = "Race Again"
	button_row.add_child(race_again_button)

	main_menu_button = Button.new()
	main_menu_button.name = "MainMenuButton"
	main_menu_button.text = "Main Menu"
	button_row.add_child(main_menu_button)

	race_again_button.custom_minimum_size = Vector2(140, 40)
	main_menu_button.custom_minimum_size = Vector2(140, 40)

	race_again_button.add_theme_font_size_override("font_size", 17)
	main_menu_button.add_theme_font_size_override("font_size", 17)

	if not race_again_button.pressed.is_connected(_on_race_again_pressed):
		race_again_button.pressed.connect(_on_race_again_pressed)

	if not main_menu_button.pressed.is_connected(_on_main_menu_pressed):
		main_menu_button.pressed.connect(_on_main_menu_pressed)


func start_countdown():
	reset_race_metrics()

	if race_summary_panel != null:
		race_summary_panel.visible = false

	race_ui.show_countdown_text("3")
	await get_tree().create_timer(1.0).timeout

	race_ui.show_countdown_text("2")
	await get_tree().create_timer(1.0).timeout

	race_ui.show_countdown_text("1")
	await get_tree().create_timer(1.0).timeout

	race_ui.show_countdown_text("GO!")
	$PlayerCar/P1Label.visible = false
	unlock_all_cars()

	race_started = true
	race_finished = false

	var now = Time.get_ticks_msec() / 1000.0
	race_start_time = now
	lap_start_time = now
	start_new_lap_sector_timing(now)

	if ai_benchmark_mode:
		var tracked_car = get_tracked_race_car()
		var tracked_racer = leaderboard_manager.get_racer_by_node(tracked_car)

		if tracked_racer != null:
			tracked_racer.has_started_race = true

	await get_tree().create_timer(0.8).timeout
	race_ui.hide_countdown()
	

func reset_race_metrics():
	max_speed_kmh = 0.0
	speed_sum_kmh = 0.0
	speed_sample_count = 0
	reset_race_telemetry()
	reset_sector_timing_and_telemetry(0.0)


func lock_all_cars():
	$PlayerCar.set_can_drive(false)
	$AICarEasy.set_can_drive(false)
	$AICarMedium.set_can_drive(false)
	$AICarHard.set_can_drive(false)


func unlock_all_cars():
	if ai_benchmark_mode:
		
		$PlayerCar.set_can_drive(false)
		$AICarEasy.set_can_drive(false)
		$AICarMedium.set_can_drive(false)
		$AICarHard.set_can_drive(false)

		if benchmark_ai_car == null:
			benchmark_ai_car = get_node_or_null(benchmark_ai_path)

		if benchmark_ai_car != null and benchmark_ai_car.has_method("set_can_drive"):
			benchmark_ai_car.set_can_drive(true)
		return

	$PlayerCar.set_can_drive(true)
	$AICarEasy.set_can_drive(true)
	$AICarMedium.set_can_drive(true)
	$AICarHard.set_can_drive(true)


func _process(delta):
	if InputMap.has_action("toggle_engineering_panel"):
		if Input.is_action_just_pressed("toggle_engineering_panel"):
			race_ui.toggle_engineering_panel()

	if race_started and not race_finished:
		var now = Time.get_ticks_msec() / 1000.0
		total_elapsed_time = now - race_start_time
		current_lap_time = now - lap_start_time

		leaderboard_manager.update_racer_progress()
		update_race_metrics()
		sample_race_telemetry(delta)

	update_ui()
	update_speedometer()


func update_race_metrics():
	var current_speed_kmh = get_tracked_speed_kmh()

	if current_speed_kmh > max_speed_kmh:
		max_speed_kmh = current_speed_kmh

	speed_sum_kmh += current_speed_kmh
	speed_sample_count += 1


func reset_race_telemetry():
	telemetry_sample_count = 0

	telemetry_speed_sum_kmh = 0.0
	telemetry_max_speed_kmh = 0.0

	telemetry_acceleration_sum = 0.0
	telemetry_peak_acceleration = 0.0

	telemetry_braking_sum = 0.0
	telemetry_peak_braking = 0.0

	telemetry_grip_usage_sum = 0.0
	telemetry_max_grip_usage = 0.0

	telemetry_slip_angle_sum_deg = 0.0
	telemetry_max_slip_angle_deg = 0.0

	telemetry_downforce_sum_n = 0.0
	telemetry_max_downforce_n = 0.0

	telemetry_drag_sum_n = 0.0
	telemetry_max_drag_n = 0.0

	telemetry_throttle_sum = 0.0
	telemetry_brake_input_sum = 0.0

	telemetry_previous_speed_mps = -1.0


func sample_race_telemetry(delta: float):
	var player = get_tracked_race_car()

	if player == null:
		return

	var safe_delta = maxf(delta, 0.001)
	var speed_kmh = get_tracked_speed_kmh()
	var speed_mps = speed_kmh / 3.6

	var calculated_accel_mps2 := 0.0

	if telemetry_previous_speed_mps >= 0.0:
		calculated_accel_mps2 = (speed_mps - telemetry_previous_speed_mps) / safe_delta

	telemetry_previous_speed_mps = speed_mps

	var acceleration_mps2 = get_player_float_from_keys(
		player,
		["last_positive_acceleration_mps2", "last_acceleration_mps2", "last_longitudinal_acceleration_mps2"],
		calculated_accel_mps2
	)

	var braking_mps2 = get_player_float_from_keys(
		player,
		["last_braking_mps2", "last_brake_acceleration_mps2", "last_deceleration_mps2"],
		maxf(-calculated_accel_mps2, 0.0)
	)

	acceleration_mps2 = maxf(acceleration_mps2, 0.0)
	braking_mps2 = maxf(braking_mps2, 0.0)

	var grip_usage = get_player_float_from_keys(
		player,
		["last_grip_usage", "last_total_grip_usage", "last_lateral_grip_usage"],
		0.0
	)

	var slip_angle_deg = absf(get_player_float_from_keys(
		player,
		["last_slip_angle_deg", "last_abs_slip_angle_deg", "last_vehicle_slip_angle_deg"],
		0.0
	))

	var downforce_n = get_player_float_from_keys(
		player,
		["last_downforce_n", "last_aero_downforce_n", "last_total_downforce_n"],
		estimate_current_downforce_n(speed_mps)
	)

	var drag_n = get_player_float_from_keys(
		player,
		["last_drag_force_n", "last_drag_n", "last_aero_drag_n"],
		estimate_current_drag_force_n(speed_mps)
	)

	var throttle_input = get_player_float_from_keys(
		player,
		["last_throttle_input", "throttle_input", "current_throttle_input"],
		-1.0
	)

	if throttle_input < 0.0:
		if ai_benchmark_mode:
			throttle_input = 0.0
		else:
			throttle_input = get_first_input_strength(["accelerate", "throttle", "move_forward", "ui_up"])

	var brake_input = get_player_float_from_keys(
		player,
		["last_brake_input", "brake_input", "current_brake_input"],
		-1.0
	)

	if brake_input < 0.0:
		if ai_benchmark_mode:
			brake_input = 0.0
		else:
			brake_input = get_first_input_strength(["brake", "decelerate", "reverse", "ui_down"])

	telemetry_sample_count += 1

	telemetry_speed_sum_kmh += speed_kmh
	telemetry_max_speed_kmh = maxf(telemetry_max_speed_kmh, speed_kmh)

	telemetry_acceleration_sum += acceleration_mps2
	telemetry_peak_acceleration = maxf(telemetry_peak_acceleration, acceleration_mps2)

	telemetry_braking_sum += braking_mps2
	telemetry_peak_braking = maxf(telemetry_peak_braking, braking_mps2)

	telemetry_grip_usage_sum += grip_usage
	telemetry_max_grip_usage = maxf(telemetry_max_grip_usage, grip_usage)

	telemetry_slip_angle_sum_deg += slip_angle_deg
	telemetry_max_slip_angle_deg = maxf(telemetry_max_slip_angle_deg, slip_angle_deg)

	telemetry_downforce_sum_n += downforce_n
	telemetry_max_downforce_n = maxf(telemetry_max_downforce_n, downforce_n)

	telemetry_drag_sum_n += drag_n
	telemetry_max_drag_n = maxf(telemetry_max_drag_n, drag_n)

	telemetry_throttle_sum += clamp(throttle_input, 0.0, 1.0)
	telemetry_brake_input_sum += clamp(brake_input, 0.0, 1.0)

	sample_current_sector_telemetry(
		speed_kmh,
		acceleration_mps2,
		braking_mps2,
		grip_usage,
		slip_angle_deg,
		downforce_n,
		drag_n,
		throttle_input,
		brake_input
	)


func get_player_float_from_keys(player: Object, property_names: Array, fallback: float) -> float:
	for property_name in property_names:
		var value = player.get(str(property_name))

		if value != null:
			return float(value)

	return fallback


func get_first_input_strength(action_names: Array) -> float:
	var strongest := 0.0

	for action_name in action_names:
		var action_string = str(action_name)

		if InputMap.has_action(action_string):
			strongest = maxf(strongest, Input.get_action_strength(action_string))

	return strongest


func get_current_cda_m2() -> float:
	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		return maxf(float(GameState.saved_wind_tunnel_result.cda_m2), 0.0)

	var design = get_tracked_car_design()

	if design != null and design.has_method("get_cda_m2"):
		return maxf(float(design.get_cda_m2()), 0.0)

	return 0.0


func get_current_cla_m2() -> float:
	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		return maxf(float(GameState.saved_wind_tunnel_result.cla_m2), 0.0)

	var design = get_tracked_car_design()

	if design != null and design.has_method("get_cla_m2"):
		return maxf(float(design.get_cla_m2()), 0.0)

	return 0.0


func estimate_current_drag_force_n(speed_mps: float) -> float:
	var air_density := 1.225
	var cda = get_current_cda_m2()

	return 0.5 * air_density * cda * speed_mps * speed_mps


func estimate_current_downforce_n(speed_mps: float) -> float:
	var air_density := 1.225
	var cla = get_current_cla_m2()

	return 0.5 * air_density * cla * speed_mps * speed_mps


func reset_sector_timing_and_telemetry(start_time: float = 0.0):
	sector_start_time = start_time
	current_sector_number = 1
	current_lap_sector_times = []
	last_lap_sector_times = []
	current_lap_sector_telemetry = {}
	last_lap_sector_telemetry = {}
	best_sector_telemetry = {}

	best_sector_times = []
	for _i in range(total_checkpoints):
		best_sector_times.append(999999.0)

	reset_current_sector_telemetry(1)


func start_new_lap_sector_timing(start_time: float):
	sector_start_time = start_time
	current_sector_number = 1
	current_lap_sector_times = []
	current_lap_sector_telemetry = {}
	reset_current_sector_telemetry(1)


func reset_current_sector_telemetry(sector_number: int):
	current_sector_telemetry = {
		"sector_number": sector_number,
		"sample_count": 0,
		"speed_sum_kmh": 0.0,
		"max_speed_kmh": 0.0,
		"acceleration_sum_mps2": 0.0,
		"peak_acceleration_mps2": 0.0,
		"braking_sum_mps2": 0.0,
		"peak_braking_mps2": 0.0,
		"grip_usage_sum": 0.0,
		"max_grip_usage": 0.0,
		"slip_angle_sum_deg": 0.0,
		"max_slip_angle_deg": 0.0,
		"downforce_sum_n": 0.0,
		"max_downforce_n": 0.0,
		"drag_force_sum_n": 0.0,
		"max_drag_force_n": 0.0,
		"throttle_sum": 0.0,
		"brake_sum": 0.0
	}


func sample_current_sector_telemetry(
	speed_kmh: float,
	acceleration_mps2: float,
	braking_mps2: float,
	grip_usage: float,
	slip_angle_deg: float,
	downforce_n: float,
	drag_n: float,
	throttle_input: float,
	brake_input: float
):
	if current_sector_telemetry.is_empty():
		reset_current_sector_telemetry(current_sector_number)

	current_sector_telemetry["sample_count"] = int(current_sector_telemetry.get("sample_count", 0)) + 1
	current_sector_telemetry["speed_sum_kmh"] = float(current_sector_telemetry.get("speed_sum_kmh", 0.0)) + speed_kmh
	current_sector_telemetry["max_speed_kmh"] = maxf(float(current_sector_telemetry.get("max_speed_kmh", 0.0)), speed_kmh)

	current_sector_telemetry["acceleration_sum_mps2"] = float(current_sector_telemetry.get("acceleration_sum_mps2", 0.0)) + acceleration_mps2
	current_sector_telemetry["peak_acceleration_mps2"] = maxf(float(current_sector_telemetry.get("peak_acceleration_mps2", 0.0)), acceleration_mps2)

	current_sector_telemetry["braking_sum_mps2"] = float(current_sector_telemetry.get("braking_sum_mps2", 0.0)) + braking_mps2
	current_sector_telemetry["peak_braking_mps2"] = maxf(float(current_sector_telemetry.get("peak_braking_mps2", 0.0)), braking_mps2)

	current_sector_telemetry["grip_usage_sum"] = float(current_sector_telemetry.get("grip_usage_sum", 0.0)) + grip_usage
	current_sector_telemetry["max_grip_usage"] = maxf(float(current_sector_telemetry.get("max_grip_usage", 0.0)), grip_usage)

	current_sector_telemetry["slip_angle_sum_deg"] = float(current_sector_telemetry.get("slip_angle_sum_deg", 0.0)) + absf(slip_angle_deg)
	current_sector_telemetry["max_slip_angle_deg"] = maxf(float(current_sector_telemetry.get("max_slip_angle_deg", 0.0)), absf(slip_angle_deg))

	current_sector_telemetry["downforce_sum_n"] = float(current_sector_telemetry.get("downforce_sum_n", 0.0)) + downforce_n
	current_sector_telemetry["max_downforce_n"] = maxf(float(current_sector_telemetry.get("max_downforce_n", 0.0)), downforce_n)

	current_sector_telemetry["drag_force_sum_n"] = float(current_sector_telemetry.get("drag_force_sum_n", 0.0)) + drag_n
	current_sector_telemetry["max_drag_force_n"] = maxf(float(current_sector_telemetry.get("max_drag_force_n", 0.0)), drag_n)

	current_sector_telemetry["throttle_sum"] = float(current_sector_telemetry.get("throttle_sum", 0.0)) + clamp(throttle_input, 0.0, 1.0)
	current_sector_telemetry["brake_sum"] = float(current_sector_telemetry.get("brake_sum", 0.0)) + clamp(brake_input, 0.0, 1.0)


func finalize_current_sector_telemetry() -> Dictionary:
	var sample_count = int(current_sector_telemetry.get("sample_count", 0))

	if sample_count <= 0:
		return {
			"sample_count": 0
		}

	var count = float(sample_count)

	return {
		"sample_count": sample_count,
		"avg_speed_kmh": float(current_sector_telemetry.get("speed_sum_kmh", 0.0)) / count,
		"max_speed_kmh": float(current_sector_telemetry.get("max_speed_kmh", 0.0)),
		"avg_acceleration_mps2": float(current_sector_telemetry.get("acceleration_sum_mps2", 0.0)) / count,
		"peak_acceleration_mps2": float(current_sector_telemetry.get("peak_acceleration_mps2", 0.0)),
		"avg_braking_mps2": float(current_sector_telemetry.get("braking_sum_mps2", 0.0)) / count,
		"peak_braking_mps2": float(current_sector_telemetry.get("peak_braking_mps2", 0.0)),
		"avg_grip_usage": float(current_sector_telemetry.get("grip_usage_sum", 0.0)) / count,
		"max_grip_usage": float(current_sector_telemetry.get("max_grip_usage", 0.0)),
		"avg_slip_angle_deg": float(current_sector_telemetry.get("slip_angle_sum_deg", 0.0)) / count,
		"max_slip_angle_deg": float(current_sector_telemetry.get("max_slip_angle_deg", 0.0)),
		"avg_downforce_n": float(current_sector_telemetry.get("downforce_sum_n", 0.0)) / count,
		"max_downforce_n": float(current_sector_telemetry.get("max_downforce_n", 0.0)),
		"avg_drag_force_n": float(current_sector_telemetry.get("drag_force_sum_n", 0.0)) / count,
		"max_drag_force_n": float(current_sector_telemetry.get("max_drag_force_n", 0.0)),
		"avg_throttle": float(current_sector_telemetry.get("throttle_sum", 0.0)) / count,
		"avg_brake": float(current_sector_telemetry.get("brake_sum", 0.0)) / count
	}


func record_sector_split(sector_index: int):
	if sector_index < 1 or sector_index > total_checkpoints:
		return

	var now = Time.get_ticks_msec() / 1000.0
	var sector_time = now - sector_start_time

	while current_lap_sector_times.size() < sector_index:
		current_lap_sector_times.append(-1.0)

	current_lap_sector_times[sector_index - 1] = sector_time
	current_lap_sector_telemetry[sector_index] = finalize_current_sector_telemetry()

	if best_sector_times.size() < total_checkpoints:
		best_sector_times = []
		for _i in range(total_checkpoints):
			best_sector_times.append(999999.0)

	if sector_time > 0.0 and sector_time < float(best_sector_times[sector_index - 1]):
		best_sector_times[sector_index - 1] = sector_time
		best_sector_telemetry[sector_index] = current_lap_sector_telemetry[sector_index].duplicate(true)

	sector_start_time = now
	current_sector_number = sector_index + 1
	reset_current_sector_telemetry(current_sector_number)


func finalize_completed_lap_sector_data(_lap_time: float):
	last_lap_sector_times = current_lap_sector_times.duplicate(true)
	last_lap_sector_telemetry = current_lap_sector_telemetry.duplicate(true)

	for i in range(min(last_lap_sector_times.size(), total_checkpoints)):
		var sector_time = float(last_lap_sector_times[i])
		if sector_time > 0.0 and best_sector_times.size() > i and sector_time < float(best_sector_times[i]):
			best_sector_times[i] = sector_time
			var sector_number = i + 1
			if last_lap_sector_telemetry.has(sector_number):
				best_sector_telemetry[sector_number] = last_lap_sector_telemetry[sector_number].duplicate(true)


func build_sector_timing_and_telemetry_summary() -> Dictionary:
	var output := {}
	output["sector_count"] = total_checkpoints

	for sector_number in range(1, total_checkpoints + 1):
		var sector_index = sector_number - 1
		var sector_time := -1.0
		var best_time := -1.0

		if last_lap_sector_times.size() > sector_index:
			sector_time = float(last_lap_sector_times[sector_index])

		if best_sector_times.size() > sector_index and float(best_sector_times[sector_index]) < 999998.0:
			best_time = float(best_sector_times[sector_index])

		var prefix = "sector_" + str(sector_number) + "_"
		output[prefix + "time"] = sector_time
		output[prefix + "best_time"] = best_time

		var telemetry: Dictionary = {}
		if last_lap_sector_telemetry.has(sector_number):
			telemetry = last_lap_sector_telemetry[sector_number]

		output[prefix + "sample_count"] = int(telemetry.get("sample_count", 0))
		output[prefix + "avg_speed_kmh"] = float(telemetry.get("avg_speed_kmh", -1.0))
		output[prefix + "max_speed_kmh"] = float(telemetry.get("max_speed_kmh", -1.0))
		output[prefix + "avg_acceleration_mps2"] = float(telemetry.get("avg_acceleration_mps2", -1.0))
		output[prefix + "peak_acceleration_mps2"] = float(telemetry.get("peak_acceleration_mps2", -1.0))
		output[prefix + "avg_braking_mps2"] = float(telemetry.get("avg_braking_mps2", -1.0))
		output[prefix + "peak_braking_mps2"] = float(telemetry.get("peak_braking_mps2", -1.0))
		output[prefix + "avg_grip_usage"] = float(telemetry.get("avg_grip_usage", -1.0))
		output[prefix + "max_grip_usage"] = float(telemetry.get("max_grip_usage", -1.0))
		output[prefix + "avg_slip_angle_deg"] = float(telemetry.get("avg_slip_angle_deg", -1.0))
		output[prefix + "max_slip_angle_deg"] = float(telemetry.get("max_slip_angle_deg", -1.0))
		output[prefix + "avg_downforce_n"] = float(telemetry.get("avg_downforce_n", -1.0))
		output[prefix + "max_downforce_n"] = float(telemetry.get("max_downforce_n", -1.0))
		output[prefix + "avg_drag_force_n"] = float(telemetry.get("avg_drag_force_n", -1.0))
		output[prefix + "max_drag_force_n"] = float(telemetry.get("max_drag_force_n", -1.0))
		output[prefix + "avg_throttle"] = float(telemetry.get("avg_throttle", -1.0))
		output[prefix + "avg_brake"] = float(telemetry.get("avg_brake", -1.0))

	return output


func build_race_sector_summary_text() -> String:
	if last_lap_sector_times.size() == 0:
		return "SECTOR TIMING / TELEMETRY\n-------------------------\nNo sector data saved yet. Run a fresh race with sector telemetry enabled.\n"

	var text := ""
	text += "SECTOR TIMING / TELEMETRY\n"
	text += "-------------------------\n"

	for sector_number in range(1, total_checkpoints + 1):
		var sector_index = sector_number - 1
		var sector_time := -1.0
		if last_lap_sector_times.size() > sector_index:
			sector_time = float(last_lap_sector_times[sector_index])

		var telemetry: Dictionary = {}
		if last_lap_sector_telemetry.has(sector_number):
			telemetry = last_lap_sector_telemetry[sector_number]

		text += "Sector " + str(sector_number) + ": " + format_time(sector_time) + " | "
		text += "Avg Speed " + str(snapped(float(telemetry.get("avg_speed_kmh", -1.0)), 0.1)) + " km/h | "
		text += "Grip " + str(snapped(float(telemetry.get("avg_grip_usage", -1.0)) * 100.0, 0.1)) + "% | "
		text += "Slip " + str(snapped(float(telemetry.get("max_slip_angle_deg", -1.0)), 0.1)) + "°\n"

	return text


func build_race_telemetry_summary() -> Dictionary:
	if telemetry_sample_count <= 0:
		return {
			"telemetry_sample_count": 0
		}

	var sample_count = float(telemetry_sample_count)

	return {
		"telemetry_sample_count": telemetry_sample_count,

		"average_speed_telemetry_kmh": telemetry_speed_sum_kmh / sample_count,
		"max_speed_telemetry_kmh": telemetry_max_speed_kmh,

		"average_acceleration_mps2": telemetry_acceleration_sum / sample_count,
		"peak_acceleration_mps2": telemetry_peak_acceleration,

		"average_braking_mps2": telemetry_braking_sum / sample_count,
		"peak_braking_mps2": telemetry_peak_braking,

		"average_grip_usage": telemetry_grip_usage_sum / sample_count,
		"max_grip_usage": telemetry_max_grip_usage,

		"average_slip_angle_deg": telemetry_slip_angle_sum_deg / sample_count,
		"max_slip_angle_deg": telemetry_max_slip_angle_deg,

		"average_downforce_n": telemetry_downforce_sum_n / sample_count,
		"max_downforce_n": telemetry_max_downforce_n,

		"average_drag_force_n": telemetry_drag_sum_n / sample_count,
		"max_drag_force_n": telemetry_max_drag_n,

		"average_throttle_input": telemetry_throttle_sum / sample_count,
		"average_brake_input": telemetry_brake_input_sum / sample_count
	}


func get_player_speed_kmh() -> float:
	
	
	return get_tracked_speed_kmh()


func update_speedometer():
	if speedometer_label == null:
		return

	var player_car = get_tracked_race_car()
	var estimated_kmh = get_tracked_speed_kmh()

	var top_speed_kmh = 0.0
	var grip_value = 0.0
	var horsepower_value = 0.0
	var total_mass_value = 0.0
	var aero_status = "No Aero Test"

	var design = get_tracked_car_design()

	if design == null:
		design = GameState.get_selected_car()

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		if design != null and not design.aero_test_valid:
			GameState.force_apply_saved_aero_to_car(design)

	if design != null:
		top_speed_kmh = (design.top_speed / 10.0) * 3.6
		grip_value = design.grip
		total_mass_value = design.get_mass_kg()

		if design.engine != null:
			horsepower_value = design.engine.horsepower

		if design.aero_test_valid:
			aero_status = "Wind Tunnel Active"

	var speedometer_title = "SPEEDOMETER"
	if ai_benchmark_mode:
		speedometer_title = "AI BENCHMARK SPEED"

	speedometer_label.text = (
		speedometer_title + "\n"
		+ str(snapped(estimated_kmh, 1.0)) + " km/h\n\n"
		+ "Top Speed: " + str(snapped(top_speed_kmh, 1.0)) + " km/h\n"
		+ "Power: " + str(snapped(horsepower_value, 1.0)) + " hp\n"
		+ "Grip: " + str(snapped(grip_value, 0.01)) + "\n"
		+ "Mass: " + str(snapped(total_mass_value, 1.0)) + " kg\n"
		+ aero_status
	)


func save_current_race_test():
	var design = get_tracked_car_design()

	if design == null:
		design = GameState.get_selected_car()

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		GameState.force_apply_saved_aero_to_car(design)

	var average_speed_kmh := 0.0

	if speed_sample_count > 0:
		average_speed_kmh = speed_sum_kmh / float(speed_sample_count)

	var body_preset_index := -1
	var body_preset_name := "Not saved"
	var chassis_mass_kg := -1.0
	var frontal_area_m2 := -1.0
	var base_drag_coefficient := -1.0
	var body_stability_bias := -999.0
	var weight_distribution_front_percent := -1.0
	var chassis_stiffness := -1.0
	var body_final_mass_kg := -1.0
	var body_final_frontal_area_m2 := -1.0
	var body_final_drag_coefficient := -1.0
	var body_stability_multiplier := -1.0
	var body_turn_response_multiplier := -1.0

	var front_wing_angle := -999.0
	var front_wing_width := -1.0
	var front_wing_chord := -1.0
	var rear_wing_angle := -999.0
	var rear_wing_width := -1.0
	var rear_wing_chord := -1.0
	var wind_speed := -1.0

	if GameState.has_saved_aero_geometry:
		front_wing_angle = GameState.saved_front_wing_angle
		front_wing_width = GameState.saved_front_wing_width
		front_wing_chord = GameState.saved_front_wing_chord
		rear_wing_angle = GameState.saved_rear_wing_angle
		rear_wing_width = GameState.saved_rear_wing_width
		rear_wing_chord = GameState.saved_rear_wing_chord
		wind_speed = GameState.saved_wind_speed

	var cda_m2 := -1.0
	var cla_m2 := -1.0
	var cd := -1.0
	var c_downforce := -1.0
	var front_aero_balance_percent := -1.0
	var aero_efficiency := -1.0

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		cda_m2 = GameState.saved_wind_tunnel_result.cda_m2
		cla_m2 = GameState.saved_wind_tunnel_result.cla_m2
		cd = GameState.saved_wind_tunnel_result.cd
		c_downforce = GameState.saved_wind_tunnel_result.c_downforce
		front_aero_balance_percent = GameState.saved_wind_tunnel_result.front_aero_balance_percent
		aero_efficiency = GameState.saved_wind_tunnel_result.aero_efficiency

	var race_top_speed_kmh := -1.0
	var race_grip := -1.0
	var total_mass_kg := -1.0

	var engine_displacement_l := -1.0
	var engine_cylinder_count := -1
	var engine_aspiration_index := -1
	var engine_aspiration_name := "Not saved"
	var engine_compression_ratio := -1.0
	var engine_redline_rpm := -1.0
	var engine_cooling_efficiency := -1.0
	var engine_reliability_bias := -999.0
	var engine_horsepower := -1.0
	var engine_torque_nm := -1.0
	var engine_mass_kg := -1.0
	var engine_heat_load := -1.0
	var engine_reliability_score := -1.0
	var engine_response_multiplier := -1.0

	var gear_ratio := -1.0
	var acceleration_bias := -999.0
	var top_speed_bias := -999.0
	var shift_efficiency := -1.0
	var gearbox_mass_kg := -1.0
	var gearbox_speed_multiplier := -1.0
	var gearbox_acceleration_multiplier := -1.0
	var gearbox_shift_quality_multiplier := -1.0

	var tire_width_mm := -1.0
	var tire_compound_index := -1
	var tire_compound_name := "Not saved"
	var tire_pressure_psi := -1.0
	var tire_rolling_resistance_bias := -999.0
	var tire_grip_multiplier := -1.0
	var tire_rolling_resistance_multiplier := -1.0
	var tire_mass_kg := -1.0

	var ride_height_mm := -1.0
	var spring_stiffness := -1.0
	var damping := -1.0
	var camber_deg := -999.0
	var stability_bias := -999.0
	var suspension_handling_multiplier := -1.0
	var suspension_grip_bonus := -999.0
	var suspension_stability_multiplier := -1.0
	var suspension_aero_efficiency_multiplier := -1.0
	var suspension_mass_kg := -1.0

	if design != null:
		race_top_speed_kmh = (design.top_speed / 10.0) * 3.6
		race_grip = design.grip
		total_mass_kg = design.get_mass_kg()
		
		if design.body != null:
			body_preset_index = design.body.body_preset_index
			body_preset_name = design.body.get_body_preset_display_name()
			chassis_mass_kg = design.body.chassis_mass_kg
			frontal_area_m2 = design.body.frontal_area_m2
			base_drag_coefficient = design.body.base_drag_coefficient
			body_stability_bias = design.body.stability_bias
			weight_distribution_front_percent = design.body.weight_distribution_front_percent
			chassis_stiffness = design.body.chassis_stiffness
			body_final_mass_kg = design.body.get_body_mass()
			body_final_frontal_area_m2 = design.body.get_frontal_area()
			body_final_drag_coefficient = design.body.get_drag_coefficient()
			body_stability_multiplier = design.body.get_stability_multiplier()
			body_turn_response_multiplier = design.body.get_rotation_penalty()

		if design.engine != null:
			engine_displacement_l = design.engine.displacement_l
			engine_cylinder_count = design.engine.cylinder_count
			engine_aspiration_index = design.engine.aspiration_index
			engine_aspiration_name = design.engine.get_aspiration_display_name()
			engine_compression_ratio = design.engine.compression_ratio
			engine_redline_rpm = design.engine.redline_rpm
			engine_cooling_efficiency = design.engine.cooling_efficiency
			engine_reliability_bias = design.engine.reliability_bias
			engine_horsepower = design.engine.horsepower
			engine_torque_nm = design.engine.torque_nm
			engine_mass_kg = design.engine.weight_kg
			engine_heat_load = design.engine.heat_load
			engine_reliability_score = design.engine.reliability_score
			engine_response_multiplier = design.engine.get_engine_response_multiplier()

		if design.gearbox != null:
			gear_ratio = design.gearbox.gear_ratio
			acceleration_bias = design.gearbox.acceleration_bias
			top_speed_bias = design.gearbox.top_speed_bias
			shift_efficiency = design.gearbox.shift_efficiency
			gearbox_mass_kg = design.gearbox.get_mass_kg()
			gearbox_speed_multiplier = design.gearbox.get_speed_multiplier()
			gearbox_acceleration_multiplier = design.gearbox.get_acceleration_multiplier()
			gearbox_shift_quality_multiplier = design.gearbox.get_shift_quality_multiplier()

		if design.tires != null:
			tire_width_mm = design.tires.width_mm
			tire_compound_index = design.tires.compound_index
			tire_compound_name = design.tires.get_compound_display_name()
			tire_pressure_psi = design.tires.pressure_psi
			tire_rolling_resistance_bias = design.tires.rolling_resistance_bias
			tire_grip_multiplier = design.tires.get_grip_multiplier()
			tire_rolling_resistance_multiplier = design.tires.get_rolling_resistance_multiplier()
			tire_mass_kg = design.tires.get_mass_kg()

		if design.suspension != null:
			ride_height_mm = design.suspension.ride_height_mm
			spring_stiffness = design.suspension.spring_stiffness
			damping = design.suspension.damping
			camber_deg = design.suspension.camber_deg
			stability_bias = design.suspension.stability_bias
			suspension_handling_multiplier = design.suspension.get_handling_multiplier()
			suspension_grip_bonus = design.suspension.get_grip_bonus()
			suspension_stability_multiplier = design.suspension.get_stability_multiplier()
			suspension_aero_efficiency_multiplier = design.suspension.get_aero_efficiency_multiplier()
			suspension_mass_kg = design.suspension.get_mass_kg()

	if GameState.has_saved_body_setup:
		body_preset_index = GameState.saved_body_preset_index
		body_preset_name = get_body_preset_name_from_index(body_preset_index)
		chassis_mass_kg = GameState.saved_chassis_mass_kg
		frontal_area_m2 = GameState.saved_frontal_area_m2
		base_drag_coefficient = GameState.saved_base_drag_coefficient
		body_stability_bias = GameState.saved_body_stability_bias
		weight_distribution_front_percent = GameState.saved_weight_distribution_front_percent
		chassis_stiffness = GameState.saved_chassis_stiffness

	if GameState.has_saved_engine_setup:
		engine_displacement_l = GameState.saved_engine_displacement_l
		engine_cylinder_count = GameState.saved_engine_cylinder_count
		engine_aspiration_index = GameState.saved_engine_aspiration_index
		engine_aspiration_name = get_engine_aspiration_name_from_index(engine_aspiration_index)
		engine_compression_ratio = GameState.saved_engine_compression_ratio
		engine_redline_rpm = GameState.saved_engine_redline_rpm
		engine_cooling_efficiency = GameState.saved_engine_cooling_efficiency
		engine_reliability_bias = GameState.saved_engine_reliability_bias

	if GameState.has_saved_gearbox_setup:
		gear_ratio = GameState.saved_gear_ratio
		acceleration_bias = GameState.saved_acceleration_bias
		top_speed_bias = GameState.saved_top_speed_bias
		shift_efficiency = GameState.saved_shift_efficiency

	if GameState.has_saved_tire_setup:
		tire_width_mm = GameState.saved_tire_width_mm
		tire_compound_index = GameState.saved_tire_compound_index
		tire_compound_name = get_tire_compound_name_from_index(tire_compound_index)
		tire_pressure_psi = GameState.saved_tire_pressure_psi
		tire_rolling_resistance_bias = GameState.saved_tire_rolling_resistance_bias

	if GameState.has_saved_suspension_setup:
		ride_height_mm = GameState.saved_ride_height_mm
		spring_stiffness = GameState.saved_spring_stiffness
		damping = GameState.saved_damping
		camber_deg = GameState.saved_camber_deg
		stability_bias = GameState.saved_stability_bias

	var test_result := {
		"total_time": total_elapsed_time,
		"best_lap": best_lap_time,
		"previous_lap": previous_lap_time,
		"max_speed_kmh": max_speed_kmh,
		"average_speed_kmh": average_speed_kmh,

		"body_preset_index": body_preset_index,
		"body_preset_name": body_preset_name,
		"chassis_mass_kg": chassis_mass_kg,
		"frontal_area_m2": frontal_area_m2,
		"base_drag_coefficient": base_drag_coefficient,
		"body_stability_bias": body_stability_bias,
		"weight_distribution_front_percent": weight_distribution_front_percent,
		"chassis_stiffness": chassis_stiffness,
		"body_final_mass_kg": body_final_mass_kg,
		"body_final_frontal_area_m2": body_final_frontal_area_m2,
		"body_final_drag_coefficient": body_final_drag_coefficient,
		"body_stability_multiplier": body_stability_multiplier,
		"body_turn_response_multiplier": body_turn_response_multiplier,

		"engine_displacement_l": engine_displacement_l,
		"engine_cylinder_count": engine_cylinder_count,
		"engine_aspiration_index": engine_aspiration_index,
		"engine_aspiration_name": engine_aspiration_name,
		"engine_compression_ratio": engine_compression_ratio,
		"engine_redline_rpm": engine_redline_rpm,
		"engine_cooling_efficiency": engine_cooling_efficiency,
		"engine_reliability_bias": engine_reliability_bias,
		"engine_horsepower": engine_horsepower,
		"engine_torque_nm": engine_torque_nm,
		"engine_mass_kg": engine_mass_kg,
		"engine_heat_load": engine_heat_load,
		"engine_reliability_score": engine_reliability_score,
		"engine_response_multiplier": engine_response_multiplier,

		"front_wing_angle": front_wing_angle,
		"front_wing_width": front_wing_width,
		"front_wing_chord": front_wing_chord,
		"rear_wing_angle": rear_wing_angle,
		"rear_wing_width": rear_wing_width,
		"rear_wing_chord": rear_wing_chord,
		"wind_speed": wind_speed,

		"cd": cd,
		"c_downforce": c_downforce,
		"cda_m2": cda_m2,
		"cla_m2": cla_m2,
		"front_aero_balance_percent": front_aero_balance_percent,
		"aero_efficiency": aero_efficiency,

		"gear_ratio": gear_ratio,
		"acceleration_bias": acceleration_bias,
		"top_speed_bias": top_speed_bias,
		"shift_efficiency": shift_efficiency,
		"gearbox_mass_kg": gearbox_mass_kg,
		"gearbox_speed_multiplier": gearbox_speed_multiplier,
		"gearbox_acceleration_multiplier": gearbox_acceleration_multiplier,
		"gearbox_shift_quality_multiplier": gearbox_shift_quality_multiplier,

		"tire_width_mm": tire_width_mm,
		"tire_compound_index": tire_compound_index,
		"tire_compound_name": tire_compound_name,
		"tire_pressure_psi": tire_pressure_psi,
		"tire_rolling_resistance_bias": tire_rolling_resistance_bias,
		"tire_grip_multiplier": tire_grip_multiplier,
		"tire_rolling_resistance_multiplier": tire_rolling_resistance_multiplier,
		"tire_mass_kg": tire_mass_kg,

		"ride_height_mm": ride_height_mm,
		"spring_stiffness": spring_stiffness,
		"damping": damping,
		"camber_deg": camber_deg,
		"stability_bias": stability_bias,
		"suspension_handling_multiplier": suspension_handling_multiplier,
		"suspension_grip_bonus": suspension_grip_bonus,
		"suspension_stability_multiplier": suspension_stability_multiplier,
		"suspension_aero_efficiency_multiplier": suspension_aero_efficiency_multiplier,
		"suspension_mass_kg": suspension_mass_kg,

		"race_top_speed_kmh": race_top_speed_kmh,
		"race_grip": race_grip,
		"total_mass_kg": total_mass_kg
	}

	if ai_benchmark_mode:
		test_result["test_type"] = "AI Benchmark Race"
		test_result["test_category"] = "benchmark"
		test_result["result_type"] = "AI Benchmark"
		test_result["benchmark_mode"] = true
		test_result["benchmark_driver"] = get_tracked_racer_name()
		test_result["quick_sim_eligible"] = false
		test_result["lap_sim_eligible"] = true
		test_result["calibration_eligible"] = true
	else:
		test_result["test_type"] = "Circuit Race"
		test_result["test_category"] = "race"
		test_result["result_type"] = "Real Race"
		test_result["benchmark_mode"] = false
		test_result["quick_sim_eligible"] = true
		test_result["lap_sim_eligible"] = true
		test_result["calibration_eligible"] = true

	var telemetry_summary = build_race_telemetry_summary()

	for key in telemetry_summary.keys():
		test_result[key] = telemetry_summary[key]

	var sector_summary = build_sector_timing_and_telemetry_summary()

	for key in sector_summary.keys():
		test_result[key] = sector_summary[key]

	GameState.save_race_test_result(test_result)


func update_race_summary():
	if race_summary_label == null:
		return

	var design = get_tracked_car_design()

	if design == null:
		design = GameState.get_selected_car()

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		GameState.force_apply_saved_aero_to_car(design)

	var average_speed_kmh := 0.0

	if speed_sample_count > 0:
		average_speed_kmh = speed_sum_kmh / float(speed_sample_count)

	var telemetry_summary = build_race_telemetry_summary()	
	var telemetry_average_grip_usage_text = str(snapped(float(telemetry_summary.get("average_grip_usage", 0.0)) * 100.0, 0.1)) + "%"
	var telemetry_max_grip_usage_text = str(snapped(float(telemetry_summary.get("max_grip_usage", 0.0)) * 100.0, 0.1)) + "%"
	var telemetry_average_slip_text = str(snapped(float(telemetry_summary.get("average_slip_angle_deg", 0.0)), 0.1)) + "°"
	var telemetry_max_slip_text = str(snapped(float(telemetry_summary.get("max_slip_angle_deg", 0.0)), 0.1)) + "°"
	var telemetry_peak_accel_text = str(snapped(float(telemetry_summary.get("peak_acceleration_mps2", 0.0)), 0.01)) + " m/s²"
	var telemetry_peak_brake_text = str(snapped(float(telemetry_summary.get("peak_braking_mps2", 0.0)), 0.01)) + " m/s²"
	var telemetry_average_downforce_text = str(snapped(float(telemetry_summary.get("average_downforce_n", 0.0)), 1.0)) + " N"
	var telemetry_max_downforce_text = str(snapped(float(telemetry_summary.get("max_downforce_n", 0.0)), 1.0)) + " N"
	var telemetry_average_drag_text = str(snapped(float(telemetry_summary.get("average_drag_force_n", 0.0)), 1.0)) + " N"
	var telemetry_max_drag_text = str(snapped(float(telemetry_summary.get("max_drag_force_n", 0.0)), 1.0)) + " N"

	var aero_status = "No Aero Test"
	var race_top_speed_kmh = 0.0
	var race_grip = 0.0
	var total_mass_text = "N/A"

	var cda_text = "N/A"
	var cla_text = "N/A"
	var aero_balance_text = "N/A"
	var aero_efficiency_text = "N/A"

	if design != null:
		race_top_speed_kmh = (design.top_speed / 10.0) * 3.6
		race_grip = design.grip
		total_mass_text = str(snapped(design.get_mass_kg(), 0.1)) + " kg"

		if design.aero_test_valid:
			aero_status = "Wind Tunnel Active"

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		cda_text = str(snapped(GameState.saved_wind_tunnel_result.cda_m2, 0.001))
		cla_text = str(snapped(GameState.saved_wind_tunnel_result.cla_m2, 0.001))
		aero_balance_text = str(snapped(GameState.saved_wind_tunnel_result.front_aero_balance_percent, 0.1)) + "%"
		aero_efficiency_text = str(snapped(GameState.saved_wind_tunnel_result.aero_efficiency, 0.01))

	var body_preset_text = "N/A"
	var chassis_mass_text = "N/A"
	var frontal_area_text = "N/A"
	var base_cd_text = "N/A"
	var body_stability_bias_text = "N/A"
	var weight_distribution_text = "N/A"
	var chassis_stiffness_text = "N/A"

	var body_final_mass_text = "N/A"
	var body_final_area_text = "N/A"
	var body_final_cd_text = "N/A"
	var body_stability_multiplier_text = "N/A"
	var body_turn_response_text = "N/A"

	if design != null and design.body != null:
		body_preset_text = design.body.get_body_preset_display_name()
		chassis_mass_text = str(snapped(design.body.chassis_mass_kg, 0.1)) + " kg"
		frontal_area_text = str(snapped(design.body.frontal_area_m2, 0.01)) + " m²"
		base_cd_text = str(snapped(design.body.base_drag_coefficient, 0.001))
		body_stability_bias_text = str(snapped(design.body.stability_bias, 0.05))
		weight_distribution_text = str(snapped(design.body.weight_distribution_front_percent, 0.1)) + "%"
		chassis_stiffness_text = str(snapped(design.body.chassis_stiffness, 0.01))

		body_final_mass_text = str(snapped(design.body.get_body_mass(), 0.1)) + " kg"
		body_final_area_text = str(snapped(design.body.get_frontal_area(), 0.01)) + " m²"
		body_final_cd_text = str(snapped(design.body.get_drag_coefficient(), 0.001))
		body_stability_multiplier_text = str(snapped(design.body.get_stability_multiplier(), 0.01))
		body_turn_response_text = str(snapped(design.body.get_rotation_penalty(), 0.01))

	var engine_displacement_text = "N/A"
	var engine_cylinders_text = "N/A"
	var engine_aspiration_text = "N/A"
	var engine_compression_text = "N/A"
	var engine_redline_text = "N/A"
	var engine_cooling_text = "N/A"
	var engine_reliability_bias_text = "N/A"

	var engine_horsepower_text = "N/A"
	var engine_torque_text = "N/A"
	var engine_mass_text = "N/A"
	var engine_heat_text = "N/A"
	var engine_reliability_score_text = "N/A"
	var engine_response_text = "N/A"

	if design != null and design.engine != null:
		engine_displacement_text = str(snapped(design.engine.displacement_l, 0.1)) + " L"
		engine_cylinders_text = str(design.engine.cylinder_count)
		engine_aspiration_text = design.engine.get_aspiration_display_name()
		engine_compression_text = str(snapped(design.engine.compression_ratio, 0.1)) + ":1"
		engine_redline_text = str(snapped(design.engine.redline_rpm, 100.0)) + " rpm"
		engine_cooling_text = str(snapped(design.engine.cooling_efficiency, 0.01))
		engine_reliability_bias_text = str(snapped(design.engine.reliability_bias, 0.05))

		engine_horsepower_text = str(snapped(design.engine.horsepower, 1.0)) + " hp"
		engine_torque_text = str(snapped(design.engine.torque_nm, 1.0)) + " Nm"
		engine_mass_text = str(snapped(design.engine.weight_kg, 0.1)) + " kg"
		engine_heat_text = str(snapped(design.engine.heat_load, 0.01))
		engine_reliability_score_text = str(snapped(design.engine.reliability_score, 0.01))
		engine_response_text = str(snapped(design.engine.get_engine_response_multiplier(), 0.01))

	var front_wing_angle_text = "N/A"
	var front_wing_width_text = "N/A"
	var front_wing_chord_text = "N/A"
	var rear_wing_angle_text = "N/A"
	var rear_wing_width_text = "N/A"
	var rear_wing_chord_text = "N/A"

	if GameState.has_saved_aero_geometry:
		front_wing_angle_text = str(snapped(GameState.saved_front_wing_angle, 0.1)) + "°"
		front_wing_width_text = str(snapped(GameState.saved_front_wing_width, 0.01)) + " m"
		front_wing_chord_text = str(snapped(GameState.saved_front_wing_chord, 0.01)) + " m"
		rear_wing_angle_text = str(snapped(GameState.saved_rear_wing_angle, 0.1)) + "°"
		rear_wing_width_text = str(snapped(GameState.saved_rear_wing_width, 0.01)) + " m"
		rear_wing_chord_text = str(snapped(GameState.saved_rear_wing_chord, 0.01)) + " m"

	var gear_ratio_text = "N/A"
	var acceleration_bias_text = "N/A"
	var top_speed_bias_text = "N/A"
	var shift_efficiency_text = "N/A"

	if design != null and design.gearbox != null:
		gear_ratio_text = str(snapped(design.gearbox.gear_ratio, 0.01))
		acceleration_bias_text = str(snapped(design.gearbox.acceleration_bias, 0.05))
		top_speed_bias_text = str(snapped(design.gearbox.top_speed_bias, 0.05))
		shift_efficiency_text = str(snapped(design.gearbox.shift_efficiency * 100.0, 0.1)) + "%"

	var tire_width_text = "N/A"
	var tire_compound_text = "N/A"
	var tire_pressure_text = "N/A"
	var tire_resistance_bias_text = "N/A"

	if design != null and design.tires != null:
		tire_width_text = str(snapped(design.tires.width_mm, 1.0)) + " mm"
		tire_compound_text = design.tires.get_compound_display_name()
		tire_pressure_text = str(snapped(design.tires.pressure_psi, 0.1)) + " psi"
		tire_resistance_bias_text = str(snapped(design.tires.rolling_resistance_bias, 0.05))

	var ride_height_text = "N/A"
	var spring_stiffness_text = "N/A"
	var damping_text = "N/A"
	var camber_text = "N/A"
	var stability_bias_text = "N/A"

	var suspension_handling_text = "N/A"
	var suspension_grip_bonus_text = "N/A"
	var suspension_stability_text = "N/A"
	var suspension_aero_efficiency_text = "N/A"
	var suspension_mass_text = "N/A"

	if design != null and design.suspension != null:
		ride_height_text = str(snapped(design.suspension.ride_height_mm, 1.0)) + " mm"
		spring_stiffness_text = str(snapped(design.suspension.spring_stiffness, 0.01))
		damping_text = str(snapped(design.suspension.damping, 0.01))
		camber_text = str(snapped(design.suspension.camber_deg, 0.1)) + "°"
		stability_bias_text = str(snapped(design.suspension.stability_bias, 0.05))

		suspension_handling_text = str(snapped(design.suspension.get_handling_multiplier(), 0.01))
		suspension_grip_bonus_text = str(snapped(design.suspension.get_grip_bonus(), 0.01))
		suspension_stability_text = str(snapped(design.suspension.get_stability_multiplier(), 0.01))
		suspension_aero_efficiency_text = str(snapped(design.suspension.get_aero_efficiency_multiplier(), 0.01))
		suspension_mass_text = str(snapped(design.suspension.get_mass_kg(), 0.1)) + " kg"

	var sector_summary_text = build_race_sector_summary_text()
	var comparison_text = get_previous_test_comparison_text()

	var summary_title = "RACE SUMMARY"
	if ai_benchmark_mode:
		summary_title = "AI BENCHMARK RACE SUMMARY"

	race_summary_label.text = (
		summary_title + "\n"
		+ "-------------------------\n"
		+ "Total Time: " + format_time(total_elapsed_time) + "\n"
		+ "Best Lap: " + format_time(best_lap_time) + "\n"
		+ "Max Speed: " + str(snapped(max_speed_kmh, 1.0)) + " km/h\n"
		+ "Avg Speed: " + str(snapped(average_speed_kmh, 1.0)) + " km/h\n\n"

		+ "BODY / CHASSIS SETUP\n"
		+ "-------------------------\n"
		+ "Preset: " + body_preset_text + "\n"
		+ "Base Chassis Mass: " + chassis_mass_text + "\n"
		+ "Frontal Area Input: " + frontal_area_text + "\n"
		+ "Base Drag Coefficient: " + base_cd_text + "\n"
		+ "Stability Bias: " + body_stability_bias_text + "\n"
		+ "Front Weight Distribution: " + weight_distribution_text + "\n"
		+ "Chassis Stiffness: " + chassis_stiffness_text + "\n\n"

		+ "BODY / CHASSIS MODEL\n"
		+ "-------------------------\n"
		+ "Final Body Mass: " + body_final_mass_text + "\n"
		+ "Final Frontal Area: " + body_final_area_text + "\n"
		+ "Final Drag Coefficient: " + body_final_cd_text + "\n"
		+ "Stability Multiplier: " + body_stability_multiplier_text + "\n"
		+ "Turn Response Multiplier: " + body_turn_response_text + "\n\n"

		+ "ENGINE SETUP\n"
		+ "-------------------------\n"
		+ "Displacement: " + engine_displacement_text + "\n"
		+ "Cylinders: " + engine_cylinders_text + "\n"
		+ "Aspiration: " + engine_aspiration_text + "\n"
		+ "Compression Ratio: " + engine_compression_text + "\n"
		+ "Redline: " + engine_redline_text + "\n"
		+ "Cooling Efficiency: " + engine_cooling_text + "\n"
		+ "Reliability Bias: " + engine_reliability_bias_text + "\n\n"

		+ "ENGINE MODEL\n"
		+ "-------------------------\n"
		+ "Horsepower: " + engine_horsepower_text + "\n"
		+ "Torque: " + engine_torque_text + "\n"
		+ "Engine Mass: " + engine_mass_text + "\n"
		+ "Heat Load: " + engine_heat_text + "\n"
		+ "Reliability Score: " + engine_reliability_score_text + "\n"
		+ "Response Multiplier: " + engine_response_text + "\n\n"

		+ "AERO SETUP\n"
		+ "-------------------------\n"
		+ "Front Wing: " + front_wing_angle_text + " | " + front_wing_width_text + " x " + front_wing_chord_text + "\n"
		+ "Rear Wing: " + rear_wing_angle_text + " | " + rear_wing_width_text + " x " + rear_wing_chord_text + "\n\n"

		+ "GEARBOX SETUP\n"
		+ "-------------------------\n"
		+ "Gear Ratio: " + gear_ratio_text + "\n"
		+ "Acceleration Bias: " + acceleration_bias_text + "\n"
		+ "Top Speed Bias: " + top_speed_bias_text + "\n"
		+ "Shift Efficiency: " + shift_efficiency_text + "\n\n"

		+ "TIRE SETUP\n"
		+ "-------------------------\n"
		+ "Width: " + tire_width_text + "\n"
		+ "Compound: " + tire_compound_text + "\n"
		+ "Pressure: " + tire_pressure_text + "\n"
		+ "Rolling Resistance Bias: " + tire_resistance_bias_text + "\n\n"

		+ "SUSPENSION SETUP\n"
		+ "-------------------------\n"
		+ "Ride Height: " + ride_height_text + "\n"
		+ "Spring Stiffness: " + spring_stiffness_text + "\n"
		+ "Damping: " + damping_text + "\n"
		+ "Camber: " + camber_text + "\n"
		+ "Stability Bias: " + stability_bias_text + "\n\n"

		+ "SUSPENSION MODEL\n"
		+ "-------------------------\n"
		+ "Handling Multiplier: " + suspension_handling_text + "\n"
		+ "Grip Bonus: " + suspension_grip_bonus_text + "\n"
		+ "Stability Multiplier: " + suspension_stability_text + "\n"
		+ "Aero Efficiency Multiplier: " + suspension_aero_efficiency_text + "\n"
		+ "Suspension Mass: " + suspension_mass_text + "\n\n"

		+ "RACE MODEL\n"
		+ "-------------------------\n"
		+ "Race Top Speed: " + str(snapped(race_top_speed_kmh, 1.0)) + " km/h\n"
		+ "Race Grip: " + str(snapped(race_grip, 0.01)) + "\n"
		+ "Total Mass: " + total_mass_text + "\n"
		+ "CdA: " + cda_text + " m²\n"
		+ "ClA: " + cla_text + " m²\n"
		+ "Front Balance: " + aero_balance_text + "\n"
		+ "Aero Efficiency: " + aero_efficiency_text + "\n"
		+ aero_status
		+ "\n\n"

		+ "RACE TELEMETRY\n"
		+ "-------------------------\n"
		+ "Avg Grip Usage: " + telemetry_average_grip_usage_text + "\n"
		+ "Max Grip Usage: " + telemetry_max_grip_usage_text + "\n"
		+ "Avg Slip Angle: " + telemetry_average_slip_text + "\n"
		+ "Max Slip Angle: " + telemetry_max_slip_text + "\n"
		+ "Peak Acceleration: " + telemetry_peak_accel_text + "\n"
		+ "Peak Braking: " + telemetry_peak_brake_text + "\n"
		+ "Avg Downforce: " + telemetry_average_downforce_text + "\n"
		+ "Max Downforce: " + telemetry_max_downforce_text + "\n"
		+ "Avg Drag Force: " + telemetry_average_drag_text + "\n"
		+ "Max Drag Force: " + telemetry_max_drag_text
		+ "\n\n"
		+ sector_summary_text
		+ comparison_text
	)

	if race_summary_label != null:
		race_summary_label.custom_minimum_size = Vector2(535, 0)


func get_previous_test_comparison_text() -> String:
	var history = GameState.get_race_test_history()

	if history.size() < 2:
		return ""

	var current_test = history[history.size() - 1]
	var current_type = str(current_test.get("test_type", ""))
	var previous_test: Dictionary = {}

	for i in range(history.size() - 2, -1, -1):
		var candidate = history[i]

		if typeof(candidate) != TYPE_DICTIONARY:
			continue

		if str(candidate.get("test_type", "")) == current_type:
			previous_test = candidate
			break

	if previous_test.is_empty():
		return ""

	var lap_delta = get_test_float(current_test, "best_lap", 0.0) - get_test_float(previous_test, "best_lap", 0.0)
	var speed_delta = get_test_float(current_test, "max_speed_kmh", 0.0) - get_test_float(previous_test, "max_speed_kmh", 0.0)
	var avg_speed_delta = get_test_float(current_test, "average_speed_kmh", 0.0) - get_test_float(previous_test, "average_speed_kmh", 0.0)
	var max_grip_usage_delta = get_test_float(current_test, "max_grip_usage", 0.0) - get_test_float(previous_test, "max_grip_usage", 0.0)
	var max_slip_angle_delta = get_test_float(current_test, "max_slip_angle_deg", 0.0) - get_test_float(previous_test, "max_slip_angle_deg", 0.0)
	var peak_accel_delta = get_test_float(current_test, "peak_acceleration_mps2", 0.0) - get_test_float(previous_test, "peak_acceleration_mps2", 0.0)
	var peak_brake_delta = get_test_float(current_test, "peak_braking_mps2", 0.0) - get_test_float(previous_test, "peak_braking_mps2", 0.0)
	var avg_downforce_delta = get_test_float(current_test, "average_downforce_n", 0.0) - get_test_float(previous_test, "average_downforce_n", 0.0)
	var avg_drag_delta = get_test_float(current_test, "average_drag_force_n", 0.0) - get_test_float(previous_test, "average_drag_force_n", 0.0)

	var body_mass_delta = get_test_float(current_test, "body_final_mass_kg", 0.0) - get_test_float(previous_test, "body_final_mass_kg", 0.0)
	var body_area_delta = get_test_float(current_test, "body_final_frontal_area_m2", 0.0) - get_test_float(previous_test, "body_final_frontal_area_m2", 0.0)
	var body_cd_delta = get_test_float(current_test, "body_final_drag_coefficient", 0.0) - get_test_float(previous_test, "body_final_drag_coefficient", 0.0)
	var body_stability_delta = get_test_float(current_test, "body_stability_multiplier", 0.0) - get_test_float(previous_test, "body_stability_multiplier", 0.0)
	var body_turn_delta = get_test_float(current_test, "body_turn_response_multiplier", 0.0) - get_test_float(previous_test, "body_turn_response_multiplier", 0.0)

	var hp_delta = get_test_float(current_test, "engine_horsepower", 0.0) - get_test_float(previous_test, "engine_horsepower", 0.0)
	var torque_delta = get_test_float(current_test, "engine_torque_nm", 0.0) - get_test_float(previous_test, "engine_torque_nm", 0.0)
	var engine_mass_delta = get_test_float(current_test, "engine_mass_kg", 0.0) - get_test_float(previous_test, "engine_mass_kg", 0.0)
	var heat_delta = get_test_float(current_test, "engine_heat_load", 0.0) - get_test_float(previous_test, "engine_heat_load", 0.0)
	var reliability_delta = get_test_float(current_test, "engine_reliability_score", 0.0) - get_test_float(previous_test, "engine_reliability_score", 0.0)
	var response_delta = get_test_float(current_test, "engine_response_multiplier", 0.0) - get_test_float(previous_test, "engine_response_multiplier", 0.0)

	var cda_delta = get_test_float(current_test, "cda_m2", 0.0) - get_test_float(previous_test, "cda_m2", 0.0)
	var cla_delta = get_test_float(current_test, "cla_m2", 0.0) - get_test_float(previous_test, "cla_m2", 0.0)
	var grip_delta = get_test_float(current_test, "race_grip", 0.0) - get_test_float(previous_test, "race_grip", 0.0)
	var balance_delta = get_test_float(current_test, "front_aero_balance_percent", 0.0) - get_test_float(previous_test, "front_aero_balance_percent", 0.0)

	var gear_ratio_delta = get_test_float(current_test, "gear_ratio", 0.0) - get_test_float(previous_test, "gear_ratio", 0.0)
	var tire_width_delta = get_test_float(current_test, "tire_width_mm", 0.0) - get_test_float(previous_test, "tire_width_mm", 0.0)
	var tire_grip_delta = get_test_float(current_test, "tire_grip_multiplier", 0.0) - get_test_float(previous_test, "tire_grip_multiplier", 0.0)

	var ride_height_delta = get_test_float(current_test, "ride_height_mm", 0.0) - get_test_float(previous_test, "ride_height_mm", 0.0)
	var spring_delta = get_test_float(current_test, "spring_stiffness", 0.0) - get_test_float(previous_test, "spring_stiffness", 0.0)
	var damping_delta = get_test_float(current_test, "damping", 0.0) - get_test_float(previous_test, "damping", 0.0)
	var camber_delta = get_test_float(current_test, "camber_deg", 0.0) - get_test_float(previous_test, "camber_deg", 0.0)
	var stability_bias_delta = get_test_float(current_test, "stability_bias", 0.0) - get_test_float(previous_test, "stability_bias", 0.0)
	var suspension_handling_delta = get_test_float(current_test, "suspension_handling_multiplier", 0.0) - get_test_float(previous_test, "suspension_handling_multiplier", 0.0)
	var suspension_grip_bonus_delta = get_test_float(current_test, "suspension_grip_bonus", 0.0) - get_test_float(previous_test, "suspension_grip_bonus", 0.0)
	var suspension_stability_delta = get_test_float(current_test, "suspension_stability_multiplier", 0.0) - get_test_float(previous_test, "suspension_stability_multiplier", 0.0)

	return (
		"\n\nVS PREVIOUS TEST\n"
		+ "-------------------------\n"
		+ "Best Lap Change: " + format_signed_time(lap_delta) + "\n"
		+ "Max Speed Change: " + format_signed_number(speed_delta, 0.1) + " km/h\n"
		+ "Avg Speed Change: " + format_signed_number(avg_speed_delta, 0.1) + " km/h\n"
		+ "Max Grip Usage Change: " + format_signed_number(max_grip_usage_delta * 100.0, 0.1) + "%\n"
		+ "Max Slip Angle Change: " + format_signed_number(max_slip_angle_delta, 0.1) + "°\n"
		+ "Peak Accel Change: " + format_signed_number(peak_accel_delta, 0.01) + " m/s²\n"
		+ "Peak Braking Change: " + format_signed_number(peak_brake_delta, 0.01) + " m/s²\n"
		+ "Avg Downforce Change: " + format_signed_number(avg_downforce_delta, 1.0) + " N\n"
		+ "Avg Drag Change: " + format_signed_number(avg_drag_delta, 1.0) + " N\n"
		+ "Body Mass Change: " + format_signed_number(body_mass_delta, 0.1) + " kg\n"
		+ "Body Frontal Area Change: " + format_signed_number(body_area_delta, 0.01) + " m²\n"
		+ "Body Cd Change: " + format_signed_number(body_cd_delta, 0.001) + "\n"
		+ "Body Stability Change: " + format_signed_number(body_stability_delta, 0.01) + "\n"
		+ "Body Turn Response Change: " + format_signed_number(body_turn_delta, 0.01) + "\n"
		+ "Horsepower Change: " + format_signed_number(hp_delta, 1.0) + " hp\n"
		+ "Torque Change: " + format_signed_number(torque_delta, 1.0) + " Nm\n"
		+ "Engine Mass Change: " + format_signed_number(engine_mass_delta, 0.1) + " kg\n"
		+ "Heat Load Change: " + format_signed_number(heat_delta, 0.01) + "\n"
		+ "Reliability Change: " + format_signed_number(reliability_delta, 0.01) + "\n"
		+ "Response Change: " + format_signed_number(response_delta, 0.01) + "\n"
		+ "Grip Change: " + format_signed_number(grip_delta, 0.01) + "\n"
		+ "CdA Change: " + format_signed_number(cda_delta, 0.001) + " m²\n"
		+ "ClA Change: " + format_signed_number(cla_delta, 0.001) + " m²\n"
		+ "Front Balance Change: " + format_signed_number(balance_delta, 0.1) + "%\n"
		+ "Gear Ratio Change: " + format_signed_number(gear_ratio_delta, 0.01) + "\n"
		+ "Tire Width Change: " + format_signed_number(tire_width_delta, 1.0) + " mm\n"
		+ "Tire Grip Multiplier Change: " + format_signed_number(tire_grip_delta, 0.01) + "\n"
		+ "Ride Height Change: " + format_signed_number(ride_height_delta, 1.0) + " mm\n"
		+ "Spring Stiffness Change: " + format_signed_number(spring_delta, 0.01) + "\n"
		+ "Damping Change: " + format_signed_number(damping_delta, 0.01) + "\n"
		+ "Camber Change: " + format_signed_number(camber_delta, 0.1) + "°\n"
		+ "Stability Bias Change: " + format_signed_number(stability_bias_delta, 0.05) + "\n"
		+ "Suspension Handling Change: " + format_signed_number(suspension_handling_delta, 0.01) + "\n"
		+ "Suspension Grip Bonus Change: " + format_signed_number(suspension_grip_bonus_delta, 0.01) + "\n"
		+ "Suspension Stability Change: " + format_signed_number(suspension_stability_delta, 0.01)
	)


func get_body_preset_name_from_index(index: int) -> String:
	match index:
		0:
			return "Lightweight"
		1:
			return "Balanced"
		2:
			return "Low Drag"
		3:
			return "High Stability"
		_:
			return "Unknown"


func get_engine_aspiration_name_from_index(index: int) -> String:
	if index <= 0:
		return "Naturally Aspirated"

	if index == 1:
		return "Turbocharged"

	return "Supercharged"


func get_tire_compound_name_from_index(index: int) -> String:
	if index <= 0:
		return "Eco / Hard"

	if index == 1:
		return "Sport"

	return "Slick / Soft"


func get_test_float(test_result: Dictionary, key: String, fallback: float) -> float:
	if test_result.has(key):
		return float(test_result[key])

	return fallback


func format_time(time_value: float) -> String:
	if time_value >= 999998.0:
		return "--.--"

	var minutes = int(time_value) / 60
	var seconds = fmod(time_value, 60.0)

	return "%02d:%05.2f" % [minutes, seconds]


func format_signed_number(value: float, snap_step: float = 0.01) -> String:
	var snapped_value = snapped(value, snap_step)

	if snapped_value > 0.0:
		return "+" + str(snapped_value)

	return str(snapped_value)


func format_signed_time(value: float) -> String:
	if value > 0.0:
		return "+" + format_time(abs(value))

	if value < 0.0:
		return "-" + format_time(abs(value))

	return "00:00.00"


func _on_checkpoint_body_entered(body, checkpoint_name):
	if not is_tracked_race_body(body):
		return

	var expected_checkpoint = "CP" + str(next_checkpoint)

	if checkpoint_name == expected_checkpoint:
		record_sector_split(next_checkpoint)
		next_checkpoint += 1


func _on_finish_line_body_entered(body):
	if not race_started or race_finished:
		return

	var racer = leaderboard_manager.get_racer_by_node(body)

	if racer == null:
		return

	leaderboard_manager.update_racer_progress()

	var track_length = leaderboard_manager.track_length

	if racer.lap_progress < track_length * 0.65:
		return

	if not racer.has_started_race:
		racer.has_started_race = true
		return

	racer.completed_laps += 1
	racer.current_lap = min(racer.completed_laps + 1, total_laps)
	racer.lap_progress = 0.0
	racer.total_progress = racer.completed_laps * track_length

	if is_tracked_race_body(body):
		if next_checkpoint <= total_checkpoints:
			return

		var now = Time.get_ticks_msec() / 1000.0
		previous_lap_time = now - lap_start_time
		best_lap_time = min(best_lap_time, previous_lap_time)
		finalize_completed_lap_sector_data(previous_lap_time)

		if racer.completed_laps >= total_laps:
			finish_race()
			return

		lap_start_time = now
		next_checkpoint = 1
		start_new_lap_sector_timing(now)

	update_ui()


func finish_race():
	race_finished = true
	total_elapsed_time = (Time.get_ticks_msec() / 1000.0) - race_start_time

	lock_all_cars()
	race_ui.show_finish()

	save_current_race_test()
	update_race_summary()

	if race_summary_panel != null:
		race_summary_panel.visible = true

	update_ui()


func update_ui():
	var tracked_car = get_tracked_race_car()

	if tracked_car == null:
		return

	var tracked_racer = leaderboard_manager.get_racer_by_node(tracked_car)

	if tracked_racer == null:
		return

	race_ui.update_lap_label(
		tracked_racer.current_lap,
		total_laps,
		get_tracked_race_position(),
		racers.size(),
		current_lap_time,
		previous_lap_time,
		best_lap_time,
		total_elapsed_time,
		next_checkpoint,
		total_checkpoints,
		race_finished
	)

	race_ui.update_leaderboard(leaderboard_manager.get_sorted_racers())


func _on_race_again_pressed():
	get_tree().reload_current_scene()


func _on_main_menu_pressed():			
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
