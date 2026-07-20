extends CharacterBody2D

const SPEED_SCALE := 10.0

const BRAKE_DECEL_MPS2 := 16.0
const REVERSE_ACCEL_MPS2 := 5.0
const MAX_REVERSE_SPEED_MPS := 18.0


const MIN_STEER_SPEED_MPS := 0.02



const USABLE_YAW_LIMIT_MULTIPLIER := 9.0

var current_speed := 0.0
var can_drive := false

var car_design: CarDesign

var debug_timer := 0.0

var last_forward_speed_mps := 0.0
var last_lateral_speed_mps := 0.0
var last_acceleration_mps2 := 0.0
var last_grip_usage := 0.0
var last_longitudinal_usage := 0.0
var last_slip_angle_deg := 0.0
var last_downforce_n := 0.0
var last_drag_force_n := 0.0
var last_drive_force_n := 0.0
var last_brake_force_n := 0.0
var last_steering_sensitivity_score := 0.0
var last_steering_factor := 0.0
var last_actual_yaw_rate := 0.0



var previous_longitudinal_accel_mps2 := 0.0
var previous_lateral_accel_mps2 := 0.0

var last_front_axle_load_n := 0.0
var last_rear_axle_load_n := 0.0
var last_longitudinal_weight_transfer_n := 0.0
var last_lateral_weight_transfer_n := 0.0


func _enter_tree():
	print("PLAYER CAR SCRIPT ACTIVE: ", get_script().resource_path)


func _ready():
	car_design = GameState.get_selected_car()

	if car_design != null:
		car_design.calculate_stats()

	print_current_stats()


func set_can_drive(value):
	can_drive = value


func _physics_process(delta):
	if car_design == null:
		car_design = GameState.get_selected_car()

	if car_design == null:
		velocity = Vector2.ZERO
		current_speed = 0.0
		move_and_slide()
		return

	if not can_drive:
		current_speed = 0.0
		velocity = Vector2.ZERO
		reset_live_telemetry()
		move_and_slide()
		return

	car_design.calculate_stats()

	var forward = get_forward_vector()
	var right = get_right_vector(forward)

	var forward_speed_mps = velocity.dot(forward) / SPEED_SCALE
	var lateral_speed_mps = velocity.dot(right) / SPEED_SCALE
	var previous_forward_speed_mps = forward_speed_mps

	var throttle := 0.0
	var brake := 0.0
	var steering_input := 0.0

	if Input.is_action_pressed("accelerate"):
		throttle = 1.0

	if Input.is_action_pressed("brake"):
		brake = 1.0

	if Input.is_action_pressed("turn_left"):
		steering_input -= 1.0

	if Input.is_action_pressed("turn_right"):
		steering_input += 1.0

	var force_state := {}

	
	
	var transfer_downforce_n = VehicleDynamics.calculate_downforce_from_cla(
		abs(forward_speed_mps),
		car_design.get_cla_m2()
	)

	var weight_transfer_state = VehicleDynamics.calculate_weight_transfer_state(
		car_design.get_mass_kg(),
		previous_longitudinal_accel_mps2,
		previous_lateral_accel_mps2,
		get_front_weight_fraction_for_transfer(),
		transfer_downforce_n,
		get_front_aero_fraction_for_transfer(),
		car_design.get_tire_mu(),
		get_cg_height_m_for_transfer()
	)

	var reverse_mode = false

	if brake > 0.0 and throttle <= 0.0 and forward_speed_mps <= 0.8:
		reverse_mode = true

	if throttle > 0.0 and forward_speed_mps < -0.6:
		brake = 1.0
		throttle = 0.0

	if reverse_mode:
		forward_speed_mps = move_toward(
			forward_speed_mps,
			-MAX_REVERSE_SPEED_MPS,
			REVERSE_ACCEL_MPS2 * delta
		)

		force_state = make_reverse_force_state()
	else:
		force_state = VehicleDynamics.calculate_longitudinal_force_state(
			car_design.get_effective_power_hp(),
			car_design.get_mass_kg(),
			forward_speed_mps,
			throttle,
			brake,
			car_design.get_cda_m2(),
			car_design.get_cla_m2(),
			car_design.get_tire_mu(),
			car_design.get_rolling_resistance_coefficient(),
			car_design.get_maximum_braking_force_n(),
			car_design.get_drive_force_multiplier(),
			car_design.get_gear_speed_limit_mps(),
			float(weight_transfer_state["drive_traction_limit_n"]),
			float(weight_transfer_state["braking_traction_limit_n"])
		)

		var acceleration_mps2 = float(force_state["acceleration_mps2"])
		forward_speed_mps += acceleration_mps2 * delta

	forward_speed_mps = apply_coast_deadzone(
		previous_forward_speed_mps,
		forward_speed_mps,
		throttle,
		brake
	)

	forward_speed_mps = clamp(forward_speed_mps, -MAX_REVERSE_SPEED_MPS, 120.0)

	var lateral_result = apply_grip_limited_turning(
		delta,
		forward_speed_mps,
		lateral_speed_mps,
		steering_input,
		float(force_state["longitudinal_usage"]),
		float(weight_transfer_state["lateral_grip_multiplier"])
	)

	forward_speed_mps = float(lateral_result["forward_speed_mps"])
	lateral_speed_mps = float(lateral_result["lateral_speed_mps"])

	var updated_forward = get_forward_vector()
	var updated_right = get_right_vector(updated_forward)

	velocity = (
		updated_forward * forward_speed_mps * SPEED_SCALE
		+ updated_right * lateral_speed_mps * SPEED_SCALE
	)

	current_speed = forward_speed_mps * SPEED_SCALE

	previous_longitudinal_accel_mps2 = float(force_state["acceleration_mps2"])
	previous_lateral_accel_mps2 = (
		forward_speed_mps
		* float(lateral_result["actual_yaw_rate"])
	)

	last_front_axle_load_n = float(weight_transfer_state["front_axle_load_n"])
	last_rear_axle_load_n = float(weight_transfer_state["rear_axle_load_n"])
	last_longitudinal_weight_transfer_n = float(weight_transfer_state["longitudinal_transfer_n"])
	last_lateral_weight_transfer_n = float(weight_transfer_state["lateral_transfer_n"])

	update_live_telemetry(
		forward_speed_mps,
		lateral_speed_mps,
		force_state,
		float(lateral_result["grip_usage"]),
		float(lateral_result["actual_yaw_rate"])
	)

	move_and_slide()

	debug_vehicle_state(delta)


func make_reverse_force_state() -> Dictionary:
	return {
		"acceleration_mps2": -REVERSE_ACCEL_MPS2,
		"net_force_n": 0.0,
		"drive_force_n": 0.0,
		"braking_force_n": 0.0,
		"drag_force_n": 0.0,
		"rolling_force_n": 0.0,
		"downforce_n": 0.0,
		"normal_force_n": car_design.get_mass_kg() * VehicleDynamics.GRAVITY,
		"tire_force_limit_n": car_design.get_tire_mu() * car_design.get_mass_kg() * VehicleDynamics.GRAVITY,
		"longitudinal_usage": 0.20,
		"redline_limited": false
	}


func apply_coast_deadzone(
	previous_speed_mps: float,
	new_speed_mps: float,
	throttle: float,
	brake: float
) -> float:
	if throttle > 0.0 or brake > 0.0:
		return new_speed_mps

	if abs(new_speed_mps) < 0.08:
		return 0.0

	if sign(previous_speed_mps) != 0.0 and sign(previous_speed_mps) != sign(new_speed_mps):
		return 0.0

	return new_speed_mps


func apply_grip_limited_turning(
	delta: float,
	forward_speed_mps: float,
	lateral_speed_mps: float,
	steering_input: float,
	longitudinal_usage: float,
	load_sensitive_grip_multiplier: float
) -> Dictionary:
	var abs_forward_speed = abs(forward_speed_mps)

	if abs_forward_speed < MIN_STEER_SPEED_MPS:
		lateral_speed_mps = move_toward(lateral_speed_mps, 0.0, 8.0 * delta)

		return {
			"forward_speed_mps": forward_speed_mps,
			"lateral_speed_mps": lateral_speed_mps,
			"grip_usage": 0.0,
			"actual_yaw_rate": 0.0
		}

	var steer_direction := 1.0

	if forward_speed_mps < -0.1:
		steer_direction = -1.0

	var downforce_n = VehicleDynamics.calculate_downforce_from_cla(
		abs_forward_speed,
		car_design.get_cla_m2()
	)

	var cornering_longitudinal_usage = longitudinal_usage

	if abs(steering_input) > 0.05:
		
		
		
		
		var low_speed_kmh = abs_forward_speed * 3.6
		var longitudinal_usage_multiplier := 0.58

		if forward_speed_mps > 0.0 and low_speed_kmh < 45.0:
			var low_speed_t = clamp(low_speed_kmh / 45.0, 0.0, 1.0)
			longitudinal_usage_multiplier = lerp(0.20, 0.58, low_speed_t)

		cornering_longitudinal_usage *= longitudinal_usage_multiplier

		if forward_speed_mps > 0.0 and low_speed_kmh < 45.0:
			var low_speed_t = clamp(low_speed_kmh / 45.0, 0.0, 1.0)
			var max_low_speed_cornering_usage = lerp(0.42, 0.78, low_speed_t)
			cornering_longitudinal_usage = minf(cornering_longitudinal_usage, max_low_speed_cornering_usage)

	var effective_tire_mu = (
		car_design.get_tire_mu()
		* load_sensitive_grip_multiplier
	)

	var maximum_lateral_accel = VehicleDynamics.calculate_max_lateral_acceleration(
		car_design.get_mass_kg(),
		effective_tire_mu,
		downforce_n,
		cornering_longitudinal_usage
	)

	var speed_steer_factor = get_smooth_steering_factor(abs_forward_speed)

	var requested_yaw_rate = (
		steering_input
		* car_design.get_base_yaw_rate_rad()
		* speed_steer_factor
		* steer_direction
	)

	var physical_yaw_limit = maximum_lateral_accel / maxf(abs_forward_speed, 3.0)
	var usable_yaw_limit = physical_yaw_limit * USABLE_YAW_LIMIT_MULTIPLIER

	
	
	if forward_speed_mps > 0.0 and abs(steering_input) > 0.05 and abs_forward_speed * 3.6 < 35.0:
		var low_speed_yaw_t = clamp((abs_forward_speed * 3.6) / 35.0, 0.0, 1.0)
		usable_yaw_limit *= lerp(1.85, 1.0, low_speed_yaw_t)

	var actual_yaw_rate = clamp(
		requested_yaw_rate,
		-usable_yaw_limit,
		usable_yaw_limit
	)

	rotation += actual_yaw_rate * delta

	var actual_lateral_accel = abs(forward_speed_mps * actual_yaw_rate)

	var grip_usage := 0.0

	if actual_lateral_accel > 0.01:
		grip_usage = actual_lateral_accel / maxf(maximum_lateral_accel, 0.01)

	var request_overload := 0.0

	if abs(requested_yaw_rate) > usable_yaw_limit and usable_yaw_limit > 0.01:
		request_overload = (abs(requested_yaw_rate) / usable_yaw_limit) - 1.0

	request_overload = clamp(request_overload, 0.0, 2.0)

	var lateral_grip_rate = car_design.get_cornering_stiffness()

	if grip_usage > 0.92:
		var overload = clamp(grip_usage - 0.92, 0.0, 1.0)
		lateral_grip_rate = lerp(lateral_grip_rate, lateral_grip_rate * 0.52, overload)

	var lateral_decay = exp(-lateral_grip_rate * delta)
	lateral_speed_mps *= lateral_decay

	if request_overload > 0.05 and abs(steering_input) > 0.05:
		var slip_direction = sign(steering_input) * steer_direction
		lateral_speed_mps += slip_direction * request_overload * 0.75 * delta

	var speed_scrub := 0.0

	if grip_usage > 1.0:
		speed_scrub += clamp(grip_usage - 1.0, 0.0, 1.5) * 0.85

	if request_overload > 0.5:
		speed_scrub += clamp(request_overload - 0.5, 0.0, 1.5) * 0.45

	if speed_scrub > 0.0:
		forward_speed_mps = move_toward(
			forward_speed_mps,
			0.0,
			speed_scrub * delta
		)

	return {
		"forward_speed_mps": forward_speed_mps,
		"lateral_speed_mps": lateral_speed_mps,
		"grip_usage": grip_usage,
		"actual_yaw_rate": actual_yaw_rate
	}






func get_front_weight_fraction_for_transfer() -> float:
	if car_design == null or car_design.body == null:
		return 0.50

	return clamp(
		car_design.body.weight_distribution_front_percent / 100.0,
		0.35,
		0.65
	)


func get_cg_height_m_for_transfer() -> float:
	var ride_height_mm := 80.0

	if car_design != null and car_design.suspension != null:
		ride_height_mm = car_design.suspension.ride_height_mm

	return clamp(
		0.46 + (ride_height_mm - 80.0) * 0.0015,
		0.42,
		0.52
	)


func get_front_aero_fraction_for_transfer() -> float:
	if (
		car_design != null
		and car_design.aero_test_valid
		and car_design.latest_wind_tunnel_result != null
	):
		return clamp(
			car_design.latest_wind_tunnel_result.front_aero_balance_percent / 100.0,
			0.0,
			1.0
		)

	return 0.50






func get_smooth_steering_factor(speed_mps: float) -> float:
	var speed_kmh = speed_mps * 3.6
	var sensitivity_score = get_steering_sensitivity_score(speed_kmh)

	last_steering_sensitivity_score = sensitivity_score

	var factor = sensitivity_score_to_steering_factor(sensitivity_score)

	last_steering_factor = factor

	return factor


func get_steering_sensitivity_score(speed_kmh: float) -> float:
	
	
	
	
	
	
	
	
	

	if speed_kmh <= 40.0:
		return 9.0

	if speed_kmh < 110.0:
		var t = smoothstep01((speed_kmh - 40.0) / 70.0)
		return lerp(9.0, 6.0, t)

	if speed_kmh < 150.0:
		var t = smoothstep01((speed_kmh - 110.0) / 40.0)
		return lerp(6.0, 5.5, t)

	if speed_kmh < 200.0:
		var t = smoothstep01((speed_kmh - 150.0) / 50.0)
		return lerp(5.5, 3.0, t)

	return 2.0


func sensitivity_score_to_steering_factor(score: float) -> float:
	score = clamp(score, 1.0, 10.0)

	return lerp(0.22, 1.25, (score - 1.0) / 9.0)


func smoothstep01(value: float) -> float:
	var t = clamp(value, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)






func update_live_telemetry(
	forward_speed_mps: float,
	lateral_speed_mps: float,
	force_state: Dictionary,
	grip_usage: float,
	actual_yaw_rate: float
):
	last_forward_speed_mps = forward_speed_mps
	last_lateral_speed_mps = lateral_speed_mps
	last_acceleration_mps2 = float(force_state["acceleration_mps2"])
	last_grip_usage = grip_usage
	last_longitudinal_usage = float(force_state["longitudinal_usage"])
	last_slip_angle_deg = VehicleDynamics.calculate_slip_angle_deg(forward_speed_mps, lateral_speed_mps)
	last_downforce_n = float(force_state["downforce_n"])
	last_drag_force_n = float(force_state["drag_force_n"])
	last_drive_force_n = float(force_state["drive_force_n"])
	last_brake_force_n = float(force_state["braking_force_n"])
	last_actual_yaw_rate = actual_yaw_rate


func reset_live_telemetry():
	last_forward_speed_mps = 0.0
	last_lateral_speed_mps = 0.0
	last_acceleration_mps2 = 0.0
	last_grip_usage = 0.0
	last_longitudinal_usage = 0.0
	last_slip_angle_deg = 0.0
	last_downforce_n = 0.0
	last_drag_force_n = 0.0
	last_drive_force_n = 0.0
	last_brake_force_n = 0.0
	last_steering_sensitivity_score = 0.0
	last_steering_factor = 0.0
	last_actual_yaw_rate = 0.0

	previous_longitudinal_accel_mps2 = 0.0
	previous_lateral_accel_mps2 = 0.0

	last_front_axle_load_n = 0.0
	last_rear_axle_load_n = 0.0
	last_longitudinal_weight_transfer_n = 0.0
	last_lateral_weight_transfer_n = 0.0


func get_forward_vector() -> Vector2:
	return Vector2.UP.rotated(rotation)


func get_right_vector(forward: Vector2) -> Vector2:
	return forward.rotated(PI * 0.5)


func debug_vehicle_state(delta):
	debug_timer += delta

	if debug_timer < 0.75:
		return

	debug_timer = 0.0

	var speed_kmh = velocity.length() / SPEED_SCALE * 3.6
	var forward_kmh = last_forward_speed_mps * 3.6
	var lateral_kmh = last_lateral_speed_mps * 3.6

	print(
		"PLAYER PHYSICS | Speed: ",
		snapped(speed_kmh, 0.1),
		" km/h | Forward: ",
		snapped(forward_kmh, 0.1),
		" km/h | Lateral: ",
		snapped(lateral_kmh, 0.1),
		" km/h | Accel: ",
		snapped(last_acceleration_mps2, 0.01),
		" m/s² | Grip Use: ",
		snapped(last_grip_usage, 0.01),
		" | Long Use: ",
		snapped(last_longitudinal_usage, 0.01),
		" | Slip: ",
		snapped(last_slip_angle_deg, 0.1),
		"° | Steer Score: ",
		snapped(last_steering_sensitivity_score, 0.1),
		" | Steer Factor: ",
		snapped(last_steering_factor, 0.01),
		" | Yaw Rate: ",
		snapped(last_actual_yaw_rate, 0.01)
	)


func print_current_stats():
	if car_design == null:
		print("ERROR: car_design is null in PlayerCar.")
		return

	
