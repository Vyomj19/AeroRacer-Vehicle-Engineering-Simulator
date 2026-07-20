extends CharacterBody2D

@export_enum("Easy", "Medium", "Hard") var difficulty = "Medium"

var waypoint_reach_distance = 80.0
var max_speed = 220.0

var acceleration = 300.0

var turn_speed = 3.8
var corner_slowdown_distance = 220.0
var corner_speed_multiplier = 0.65
var mistake_strength = 0.0

const EASY_PLAYER_SPEED_RATIO := 0.92
const MEDIUM_PLAYER_SPEED_RATIO := 0.95
const HARD_PLAYER_SPEED_RATIO := 0.98

const SPEED_SCALE := 10.0

const BENCHMARK_USABLE_YAW_LIMIT_MULTIPLIER := 9.0
const BENCHMARK_CORNER_SPEED_SAFETY := 0.94
const BENCHMARK_BRAKING_BUFFER_M := 5.0

var current_speed = 0.0
var current_waypoint_index = 0
var waypoints = []
var can_drive = false

var player_design: CarDesign = null


var benchmark_mode := false
var benchmark_design: CarDesign = null

var last_forward_speed_mps := 0.0
var last_acceleration_mps2 := 0.0
var last_positive_acceleration_mps2 := 0.0
var last_braking_mps2 := 0.0
var last_grip_usage := 0.0
var last_longitudinal_usage := 0.0
var last_slip_angle_deg := 0.0
var last_downforce_n := 0.0
var last_drag_force_n := 0.0
var last_drive_force_n := 0.0
var last_brake_force_n := 0.0
var last_throttle_input := 0.0
var last_brake_input := 0.0
var last_actual_yaw_rate := 0.0

var previous_longitudinal_accel_mps2 := 0.0
var previous_lateral_accel_mps2 := 0.0

var last_front_axle_load_n := 0.0
var last_rear_axle_load_n := 0.0
var last_longitudinal_weight_transfer_n := 0.0
var last_lateral_weight_transfer_n := 0.0


func _ready():
	apply_difficulty()


func set_can_drive(value):
	can_drive = value

	if value:
		if benchmark_mode:
			apply_benchmark_driver_settings()
		else:
			apply_difficulty()


func get_player_design() -> CarDesign:
	player_design = GameState.get_selected_car()

	if player_design != null:
		player_design.calculate_stats()

	return player_design


func get_active_design() -> CarDesign:
	if benchmark_mode and benchmark_design != null:
		benchmark_design.calculate_stats()
		return benchmark_design

	return get_player_design()


func get_player_top_speed() -> float:
	var design = get_player_design()

	if design == null:
		return 400.0

	return maxf(design.top_speed, 1.0)


func enable_benchmark_mode(design: CarDesign):
	benchmark_mode = true
	benchmark_design = design
	current_speed = 0.0
	current_waypoint_index = 0
	reset_benchmark_telemetry()

	if benchmark_design != null:
		benchmark_design.calculate_stats()

	apply_benchmark_driver_settings()




func disable_benchmark_mode():
	benchmark_mode = false
	benchmark_design = null
	current_speed = 0.0
	reset_benchmark_telemetry()
	apply_difficulty()


func apply_benchmark_driver_settings():
	var design = benchmark_design

	if design == null:
		design = GameState.get_selected_car()

	if design == null:
		return

	design.calculate_stats()

	waypoint_reach_distance = 75.0
	corner_slowdown_distance = 260.0
	turn_speed = 7.5
	corner_speed_multiplier = 1.0
	mistake_strength = 0.0

	max_speed = maxf(design.top_speed, 1.0)


	acceleration = 650.0


func apply_difficulty():
	var player_top_speed = get_player_top_speed()

	if difficulty == "Easy":
		max_speed = player_top_speed * EASY_PLAYER_SPEED_RATIO
		acceleration = 330.0
		turn_speed = 7.5
		waypoint_reach_distance = 75.0
		corner_slowdown_distance = 185.0
		corner_speed_multiplier = 0.88
		mistake_strength = 35.0

	elif difficulty == "Medium":
		max_speed = player_top_speed * MEDIUM_PLAYER_SPEED_RATIO
		acceleration = 420.0
		turn_speed = 7.5
		waypoint_reach_distance = 75.0
		corner_slowdown_distance = 185.0
		corner_speed_multiplier = 0.88
		mistake_strength = 12.0

	elif difficulty == "Hard":
		max_speed = player_top_speed * HARD_PLAYER_SPEED_RATIO
		acceleration = 550.0
		turn_speed = 7.5
		waypoint_reach_distance = 75.0
		corner_slowdown_distance = 185.0
		corner_speed_multiplier = 0.88
		mistake_strength = 2.0




func set_waypoints(new_waypoints):
	waypoints = new_waypoints


func _physics_process(delta):
	if not can_drive:
		current_speed = 0.0
		velocity = Vector2.ZERO

		if benchmark_mode:
			reset_benchmark_telemetry()

		move_and_slide()
		return

	if waypoints.size() == 0:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if benchmark_mode:
		run_benchmark_physics(delta)
		return

	run_normal_ai_physics(delta)



func run_normal_ai_physics(delta: float):
	var target = waypoints[current_waypoint_index].global_position
	var to_target = target - global_position

	if to_target.length() < waypoint_reach_distance:
		current_waypoint_index += 1

		if current_waypoint_index >= waypoints.size():
			current_waypoint_index = 0

	target = waypoints[current_waypoint_index].global_position

	var mistake_offset = Vector2.ZERO

	if mistake_strength > 0:
		mistake_offset = Vector2(
			sin(Time.get_ticks_msec() * 0.0015 + current_waypoint_index) * mistake_strength,
			cos(Time.get_ticks_msec() * 0.0012 + current_waypoint_index) * mistake_strength
		)

	target += mistake_offset
	to_target = target - global_position

	var desired_angle = Vector2.UP.angle_to(to_target)
	rotation = lerp_angle(rotation, desired_angle, turn_speed * delta)

	var target_speed = max_speed

	if should_slow_for_corner():
		target_speed = max_speed * corner_speed_multiplier

	handle_ai_speed(delta, target_speed)

	current_speed = clamp(current_speed, 0.0, max_speed)

	velocity = Vector2.UP.rotated(rotation) * current_speed
	move_and_slide()


func handle_ai_speed(delta, target_speed: float):
	target_speed = maxf(target_speed, 1.0)

	if current_speed < target_speed:
		var accel_units = calculate_ai_force_acceleration()
		current_speed += accel_units * delta
	else:
		current_speed = move_toward(
			current_speed,
			target_speed,
			acceleration * delta
		)


func calculate_ai_force_acceleration() -> float:
	var design = get_player_design()

	if design == null:
		return acceleration

	var speed_mps = current_speed / SPEED_SCALE

	var difficulty_power_multiplier := 1.0

	if difficulty == "Easy":
		difficulty_power_multiplier = 0.88
	elif difficulty == "Medium":
		difficulty_power_multiplier = 0.96
	elif difficulty == "Hard":
		difficulty_power_multiplier = 1.04

	var state = VehicleDynamics.calculate_longitudinal_force_state(
		design.get_effective_power_hp() * difficulty_power_multiplier,
		design.get_mass_kg(),
		speed_mps,
		1.0,
		0.0,
		design.get_cda_m2(),
		design.get_cla_m2(),
		design.get_tire_mu(),
		design.get_rolling_resistance_coefficient(),
		design.get_maximum_braking_force_n(),
		design.get_drive_force_multiplier() * difficulty_power_multiplier,
		max_speed / SPEED_SCALE
	)

	var accel_mps2 = maxf(float(state["acceleration_mps2"]), 0.0)

	return accel_mps2 * SPEED_SCALE


func should_slow_for_corner():
	if waypoints.size() < 3:
		return false

	var current_wp = waypoints[current_waypoint_index].global_position

	var next_index = current_waypoint_index + 1

	if next_index >= waypoints.size():
		next_index = 0

	var next_wp = waypoints[next_index].global_position

	var distance_to_wp = global_position.distance_to(current_wp)

	if distance_to_wp > corner_slowdown_distance:
		return false

	var current_direction = (current_wp - global_position).normalized()
	var next_direction = (next_wp - current_wp).normalized()

	var turn_amount = abs(current_direction.angle_to(next_direction))

	return turn_amount > 0.45


func run_benchmark_physics(delta: float):
	var design = get_active_design()

	if design == null:
		current_speed = 0.0
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var target = waypoints[current_waypoint_index].global_position
	var to_target = target - global_position

	if to_target.length() < waypoint_reach_distance:
		current_waypoint_index += 1

		if current_waypoint_index >= waypoints.size():
			current_waypoint_index = 0

	target = waypoints[current_waypoint_index].global_position
	to_target = target - global_position

	var desired_angle = Vector2.UP.angle_to(to_target)

	var weight_transfer_state = get_benchmark_weight_transfer_state(design)

	var corner_target_speed = calculate_benchmark_corner_target_speed(weight_transfer_state)
	var target_speed = max_speed

	if should_benchmark_brake_for_corner(corner_target_speed, weight_transfer_state):
		target_speed = minf(target_speed, corner_target_speed)

	var force_state = handle_benchmark_speed(delta, target_speed, weight_transfer_state)
	var actual_yaw_rate = apply_benchmark_steering(
		delta,
		desired_angle,
		force_state,
		weight_transfer_state
	)

	current_speed = clamp(current_speed, 0.0, max_speed)
	velocity = Vector2.UP.rotated(rotation) * current_speed

	previous_longitudinal_accel_mps2 = float(force_state.get("acceleration_mps2", 0.0))
	previous_lateral_accel_mps2 = (
		(current_speed / SPEED_SCALE)
		* actual_yaw_rate
	)

	last_front_axle_load_n = float(weight_transfer_state["front_axle_load_n"])
	last_rear_axle_load_n = float(weight_transfer_state["rear_axle_load_n"])
	last_longitudinal_weight_transfer_n = float(weight_transfer_state["longitudinal_transfer_n"])
	last_lateral_weight_transfer_n = float(weight_transfer_state["lateral_transfer_n"])

	update_benchmark_telemetry(
		force_state,
		actual_yaw_rate,
		weight_transfer_state
	)

	move_and_slide()


func handle_benchmark_speed(
	delta: float,
	target_speed: float,
	weight_transfer_state: Dictionary
) -> Dictionary:
	var design = get_active_design()

	if design == null:
		return make_empty_benchmark_force_state()

	target_speed = clamp(target_speed, 0.0, max_speed)

	var throttle := 0.0
	var brake := 0.0
	var speed_deadband_units := 3.0

	if current_speed < target_speed - speed_deadband_units:
		throttle = 1.0
	elif current_speed > target_speed + speed_deadband_units:
		brake = 1.0

	var speed_mps = current_speed / SPEED_SCALE

	var state = VehicleDynamics.calculate_longitudinal_force_state(
		design.get_effective_power_hp(),
		design.get_mass_kg(),
		speed_mps,
		throttle,
		brake,
		design.get_cda_m2(),
		design.get_cla_m2(),
		design.get_tire_mu(),
		design.get_rolling_resistance_coefficient(),
		design.get_maximum_braking_force_n(),
		design.get_drive_force_multiplier(),
		design.get_gear_speed_limit_mps(),
		float(weight_transfer_state["drive_traction_limit_n"]),
		float(weight_transfer_state["braking_traction_limit_n"])
	)

	var acceleration_mps2 = float(state["acceleration_mps2"])
	current_speed += acceleration_mps2 * SPEED_SCALE * delta
	current_speed = clamp(current_speed, 0.0, max_speed)

	last_throttle_input = throttle
	last_brake_input = brake

	return state


func calculate_benchmark_corner_target_speed(weight_transfer_state: Dictionary) -> float:
	var design = get_active_design()

	if design == null or waypoints.size() < 3:
		return max_speed

	var current_wp = waypoints[current_waypoint_index].global_position

	var next_index = current_waypoint_index + 1
	if next_index >= waypoints.size():
		next_index = 0

	var next_wp = waypoints[next_index].global_position

	var current_direction = (current_wp - global_position).normalized()
	var next_direction = (next_wp - current_wp).normalized()
	var turn_amount = abs(current_direction.angle_to(next_direction))

	if turn_amount < 0.30:
		return max_speed

	var waypoint_spacing_m = maxf(current_wp.distance_to(next_wp) / SPEED_SCALE, 1.0)
	var estimated_radius_m = clamp(
		waypoint_spacing_m / maxf(turn_amount, 0.25),
		6.0,
		80.0
	)

	var speed_mps = current_speed / SPEED_SCALE
	var downforce_n = VehicleDynamics.calculate_downforce_from_cla(
		speed_mps,
		design.get_cla_m2()
	)

	var effective_tire_mu = (
		design.get_tire_mu()
		* float(weight_transfer_state["lateral_grip_multiplier"])
	)

	var maximum_lateral_accel = VehicleDynamics.calculate_max_lateral_acceleration(
		design.get_mass_kg(),
		effective_tire_mu,
		downforce_n,
		0.0
	)

	var physical_corner_speed_mps = sqrt(
		maxf(maximum_lateral_accel * estimated_radius_m, 0.0)
	)

	physical_corner_speed_mps *= BENCHMARK_CORNER_SPEED_SAFETY

	var severity = clamp((turn_amount - 0.30) / 1.15, 0.0, 1.0)
	var max_speed_mps = max_speed / SPEED_SCALE
	var blended_target_mps = lerp(
		max_speed_mps,
		physical_corner_speed_mps,
		severity
	)

	return clamp(
		blended_target_mps * SPEED_SCALE,
		1.0,
		max_speed
	)


func should_benchmark_brake_for_corner(
	corner_target_speed_units: float,
	weight_transfer_state: Dictionary
) -> bool:
	var design = get_active_design()

	if design == null or waypoints.size() < 3:
		return false

	if corner_target_speed_units >= max_speed * 0.995:
		return false

	var current_wp = waypoints[current_waypoint_index].global_position
	var distance_to_corner_m = global_position.distance_to(current_wp) / SPEED_SCALE

	var current_speed_mps = current_speed / SPEED_SCALE
	var target_speed_mps = corner_target_speed_units / SPEED_SCALE

	if current_speed_mps <= target_speed_mps:
		return false

	var brake_state = VehicleDynamics.calculate_longitudinal_force_state(
		design.get_effective_power_hp(),
		design.get_mass_kg(),
		current_speed_mps,
		0.0,
		1.0,
		design.get_cda_m2(),
		design.get_cla_m2(),
		design.get_tire_mu(),
		design.get_rolling_resistance_coefficient(),
		design.get_maximum_braking_force_n(),
		design.get_drive_force_multiplier(),
		design.get_gear_speed_limit_mps(),
		float(weight_transfer_state["drive_traction_limit_n"]),
		float(weight_transfer_state["braking_traction_limit_n"])
	)

	var braking_accel_mps2 = maxf(-float(brake_state["acceleration_mps2"]), 0.5)

	var braking_distance_m = (
		current_speed_mps * current_speed_mps
		- target_speed_mps * target_speed_mps
	) / (2.0 * braking_accel_mps2)

	braking_distance_m = maxf(braking_distance_m, 0.0)

	return distance_to_corner_m <= braking_distance_m + BENCHMARK_BRAKING_BUFFER_M


func apply_benchmark_steering(
	delta: float,
	desired_angle: float,
	force_state: Dictionary,
	weight_transfer_state: Dictionary
) -> float:
	var design = get_active_design()

	if design == null:
		return 0.0

	var speed_mps = maxf(current_speed / SPEED_SCALE, 0.0)
	var downforce_n = VehicleDynamics.calculate_downforce_from_cla(
		speed_mps,
		design.get_cla_m2()
	)

	var longitudinal_usage = clamp(
		float(force_state.get("longitudinal_usage", 0.0)),
		0.0,
		1.0
	)

	if absf(wrapf(desired_angle - rotation, -PI, PI)) > 0.05:
		longitudinal_usage *= 0.58

	var effective_tire_mu = (
		design.get_tire_mu()
		* float(weight_transfer_state["lateral_grip_multiplier"])
	)

	var maximum_lateral_accel = VehicleDynamics.calculate_max_lateral_acceleration(
		design.get_mass_kg(),
		effective_tire_mu,
		downforce_n,
		longitudinal_usage
	)

	var physical_yaw_limit = maximum_lateral_accel / maxf(speed_mps, 3.0)
	var usable_yaw_limit = physical_yaw_limit * BENCHMARK_USABLE_YAW_LIMIT_MULTIPLIER

	var requested_yaw_limit = design.get_base_yaw_rate_rad() * get_benchmark_steering_factor(speed_mps)
	var actual_yaw_limit = minf(maxf(requested_yaw_limit, 0.05), usable_yaw_limit)

	var angle_error = wrapf(desired_angle - rotation, -PI, PI)
	var max_rotation_step = actual_yaw_limit * delta
	var rotation_step = clamp(angle_error, -max_rotation_step, max_rotation_step)

	rotation += rotation_step

	if delta <= 0.0001:
		return 0.0

	return rotation_step / delta


func get_benchmark_weight_transfer_state(design: CarDesign) -> Dictionary:
	var speed_mps = current_speed / SPEED_SCALE
	var downforce_n = VehicleDynamics.calculate_downforce_from_cla(
		absf(speed_mps),
		design.get_cla_m2()
	)

	return VehicleDynamics.calculate_weight_transfer_state(
		design.get_mass_kg(),
		previous_longitudinal_accel_mps2,
		previous_lateral_accel_mps2,
		get_benchmark_front_weight_fraction(design),
		downforce_n,
		get_benchmark_front_aero_fraction(design),
		design.get_tire_mu(),
		get_benchmark_cg_height_m(design)
	)


func get_benchmark_front_weight_fraction(design: CarDesign) -> float:
	if design == null or design.body == null:
		return 0.50

	return clamp(
		design.body.weight_distribution_front_percent / 100.0,
		0.35,
		0.65
	)


func get_benchmark_cg_height_m(design: CarDesign) -> float:
	var ride_height_mm := 80.0

	if design != null and design.suspension != null:
		ride_height_mm = design.suspension.ride_height_mm

	return clamp(
		0.46 + (ride_height_mm - 80.0) * 0.0015,
		0.42,
		0.52
	)


func get_benchmark_front_aero_fraction(design: CarDesign) -> float:
	if (
		design != null
		and design.aero_test_valid
		and design.latest_wind_tunnel_result != null
	):
		return clamp(
			design.latest_wind_tunnel_result.front_aero_balance_percent / 100.0,
			0.0,
			1.0
		)

	return 0.50


func get_benchmark_steering_factor(speed_mps: float) -> float:
	var speed_kmh = speed_mps * 3.6
	var sensitivity_score := 2.0

	if speed_kmh <= 40.0:
		sensitivity_score = 9.0
	elif speed_kmh < 110.0:
		var t1 = smoothstep01((speed_kmh - 40.0) / 70.0)
		sensitivity_score = lerp(9.0, 6.0, t1)
	elif speed_kmh < 150.0:
		var t2 = smoothstep01((speed_kmh - 110.0) / 40.0)
		sensitivity_score = lerp(6.0, 5.5, t2)
	elif speed_kmh < 200.0:
		var t3 = smoothstep01((speed_kmh - 150.0) / 50.0)
		sensitivity_score = lerp(5.5, 3.0, t3)

	return lerp(0.22, 1.25, (sensitivity_score - 1.0) / 9.0)


func smoothstep01(value: float) -> float:
	var t = clamp(value, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func update_benchmark_telemetry(
	force_state: Dictionary,
	actual_yaw_rate: float,
	weight_transfer_state: Dictionary
):
	var design = get_active_design()

	if design == null:
		reset_benchmark_telemetry()
		return

	var speed_mps = current_speed / SPEED_SCALE

	last_forward_speed_mps = speed_mps
	last_acceleration_mps2 = float(force_state.get("acceleration_mps2", 0.0))
	last_positive_acceleration_mps2 = maxf(last_acceleration_mps2, 0.0)
	last_braking_mps2 = maxf(-last_acceleration_mps2, 0.0)

	last_longitudinal_usage = clamp(
		float(force_state.get("longitudinal_usage", 0.0)),
		0.0,
		1.0
	)

	last_downforce_n = float(force_state.get("downforce_n", 0.0))
	last_drag_force_n = float(force_state.get("drag_force_n", 0.0))
	last_drive_force_n = float(force_state.get("drive_force_n", 0.0))
	last_brake_force_n = float(force_state.get("braking_force_n", 0.0))
	last_actual_yaw_rate = actual_yaw_rate

	var effective_tire_mu = (
		design.get_tire_mu()
		* float(weight_transfer_state["lateral_grip_multiplier"])
	)

	var maximum_lateral_accel = VehicleDynamics.calculate_max_lateral_acceleration(
		design.get_mass_kg(),
		effective_tire_mu,
		last_downforce_n,
		last_longitudinal_usage
	)

	var actual_lateral_accel = absf(speed_mps * actual_yaw_rate)
	last_grip_usage = 0.0

	if maximum_lateral_accel > 0.01:
		last_grip_usage = clamp(
			actual_lateral_accel / maximum_lateral_accel,
			0.0,
			2.0
		)
	last_slip_angle_deg = 0.0


func reset_benchmark_telemetry():
	last_forward_speed_mps = 0.0
	last_acceleration_mps2 = 0.0
	last_positive_acceleration_mps2 = 0.0
	last_braking_mps2 = 0.0
	last_grip_usage = 0.0
	last_longitudinal_usage = 0.0
	last_slip_angle_deg = 0.0
	last_downforce_n = 0.0
	last_drag_force_n = 0.0
	last_drive_force_n = 0.0
	last_brake_force_n = 0.0
	last_throttle_input = 0.0
	last_brake_input = 0.0
	last_actual_yaw_rate = 0.0

	previous_longitudinal_accel_mps2 = 0.0
	previous_lateral_accel_mps2 = 0.0

	last_front_axle_load_n = 0.0
	last_rear_axle_load_n = 0.0
	last_longitudinal_weight_transfer_n = 0.0
	last_lateral_weight_transfer_n = 0.0


func make_empty_benchmark_force_state() -> Dictionary:
	return {
		"acceleration_mps2": 0.0,
		"drive_force_n": 0.0,
		"braking_force_n": 0.0,
		"drag_force_n": 0.0,
		"downforce_n": 0.0,
		"longitudinal_usage": 0.0
	}
