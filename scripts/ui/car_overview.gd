extends CharacterBody2D

@export_enum("Easy", "Medium", "Hard") var difficulty = "Medium"

const SPEED_SCALE := 10.0

const MIN_STEER_SPEED_MPS := 0.02
const USABLE_YAW_LIMIT_MULTIPLIER := 9.0
const MAX_STEERING_INPUT_ANGLE := 1.15
const MAX_AI_SPEED_MPS := 120.0



const AI_MIN_LOOKAHEAD_POINTS := 1
const AI_MAX_LOOKAHEAD_POINTS := 4


const AI_LOW_SPEED_TURN_BOOST_KMH := 35.0
const AI_LOW_SPEED_TURN_BOOST := 1.65


const AI_CORNER_BRAKE_START_KMH := 75.0
const AI_TURN_DEMAND_SLOWDOWN_STRENGTH := 0.82

var waypoint_reach_distance = 80.0
var corner_slowdown_distance = 220.0
var mistake_strength = 0.0


var max_speed = 220.0
var acceleration = 300.0
var turn_speed = 3.8
var corner_speed_multiplier = 0.65

var current_speed = 0.0
var current_waypoint_index = 0
var waypoints = []
var can_drive = false

var drive_time := 0.0

var ai_design: CarDesign = null
var profile_name := "Balanced"

var debug_timer := 0.0

var last_forward_speed_mps := 0.0
var last_lateral_speed_mps := 0.0
var last_acceleration_mps2 := 0.0
var last_grip_usage := 0.0
var last_longitudinal_usage := 0.0
var last_slip_angle_deg := 0.0
var last_steering_sensitivity_score := 0.0
var last_steering_factor := 0.0
var last_actual_yaw_rate := 0.0
var last_target_speed_mps := 0.0
var last_turn_demand := 0.0
var last_lookahead_index := 0


func _ready():
	apply_difficulty()


func set_can_drive(value):
	can_drive = value

	if value:
		drive_time = 0.0
		apply_difficulty()


func set_waypoints(new_waypoints):
	waypoints = new_waypoints



func apply_difficulty():
	ai_design = CarDesign.new()

	if difficulty == "Easy":
		apply_grip_focused_setup(ai_design)

	elif difficulty == "Medium":
		apply_acceleration_focused_setup(ai_design)

	elif difficulty == "Hard":
		apply_speed_focused_setup(ai_design)

	ai_design.calculate_stats()

	max_speed = ai_design.top_speed
	turn_speed = ai_design.turn_speed

	print_ai_setup_summary()


func apply_grip_focused_setup(car: CarDesign):
	profile_name = "Grip Focus"

	
	
	if car.body != null and car.body.has_method("apply_setup"):
		car.body.apply_setup(
			3,      
			760.0,  
			2.10,   
			0.38,   
			0.85,   
			50.0,   
			1.35    
		)

	
	
	if car.engine != null and car.engine.has_method("apply_setup"):
		car.engine.apply_setup(
			2.0,    
			4,      
			0,      
			10.8,   
			7200.0, 
			1.05,   
			0.25    
		)

	
	
	if car.gearbox != null and car.gearbox.has_method("apply_setup"):
		car.gearbox.apply_setup(
			1.12,   
			0.35,   
			-0.25,  
			0.93    
		)

	
	
	if car.tires != null and car.tires.has_method("apply_setup"):
		car.tires.apply_setup(
			335.0,  
			2,      
			28.0,   
			0.12    
		)

	
	
	if car.suspension != null and car.suspension.has_method("apply_setup"):
		car.suspension.apply_setup(
			80.0,   
			1.35,   
			1.25,   
			-2.8,   
			0.65    
		)

	waypoint_reach_distance = 120.0
	corner_slowdown_distance = 280.0
	corner_speed_multiplier = 0.74
	mistake_strength = 10.0


func apply_acceleration_focused_setup(car: CarDesign):
	profile_name = "Acceleration Focus"

	
	
	if car.body != null and car.body.has_method("apply_setup"):
		car.body.apply_setup(
			0,      
			520.0,  
			1.85,   
			0.34,   
			0.10,   
			47.0,   
			1.10    
		)

	
	
	if car.engine != null and car.engine.has_method("apply_setup"):
		car.engine.apply_setup(
			3.0,
			6,
			1,
			11.0,
			8200.0,
			1.00,
			-0.10
		)

	
	
	if car.gearbox != null and car.gearbox.has_method("apply_setup"):
		car.gearbox.apply_setup(
			1.38,
			0.95,
			-0.65,
			0.91
		)

	
	
	if car.tires != null and car.tires.has_method("apply_setup"):
		car.tires.apply_setup(
			295.0,
			2,
			30.0,
			0.05
		)

	
	
	if car.suspension != null and car.suspension.has_method("apply_setup"):
		car.suspension.apply_setup(
			95.0,
			1.15,
			1.05,
			-2.0,
			0.20
		)

	waypoint_reach_distance = 100.0
	corner_slowdown_distance = 270.0
	corner_speed_multiplier = 0.67
	mistake_strength = 5.0


func apply_speed_focused_setup(car: CarDesign):
	profile_name = "Speed Focus"

	
	
	if car.body != null and car.body.has_method("apply_setup"):
		car.body.apply_setup(
			2,      
			620.0,  
			1.45,   
			0.22,   
			-0.25,  
			46.0,   
			0.95    
		)

	
	
	if car.engine != null and car.engine.has_method("apply_setup"):
		car.engine.apply_setup(
			3.5,
			8,
			1,
			11.3,
			8600.0,
			1.00,
			-0.25
		)

	
	
	if car.gearbox != null and car.gearbox.has_method("apply_setup"):
		car.gearbox.apply_setup(
			0.76,
			-0.45,
			0.95,
			0.95
		)

	
	
	if car.tires != null and car.tires.has_method("apply_setup"):
		car.tires.apply_setup(
			265.0,
			1,
			34.0,
			-0.10
		)

	
	
	if car.suspension != null and car.suspension.has_method("apply_setup"):
		car.suspension.apply_setup(
			75.0,
			1.00,
			0.95,
			-1.4,
			-0.10
		)

	waypoint_reach_distance = 95.0
	corner_slowdown_distance = 330.0
	corner_speed_multiplier = 0.58
	mistake_strength = 0.0


func print_ai_setup_summary():
	if ai_design == null:
		return

	print(
		name,
		" REAL SETUP | ",
		profile_name,
		" | Top Speed: ",
		snapped((ai_design.top_speed / SPEED_SCALE) * 3.6, 0.1),
		" km/h | HP: ",
		snapped(ai_design.engine.horsepower, 1.0),
		" | Mass: ",
		snapped(ai_design.total_mass_kg, 1.0),
		" kg | Grip: ",
		snapped(ai_design.grip, 0.01),
		" | Tire Mu: ",
		snapped(ai_design.tire_mu, 0.01),
		" | Turn Speed: ",
		snapped(ai_design.turn_speed, 0.01),
		" | CdA: ",
		snapped(ai_design.get_cda_m2(), 0.001),
		" | ClA: ",
		snapped(ai_design.get_cla_m2(), 0.001)
	)






func _physics_process(delta):
	if not can_drive:
		current_speed = 0.0
		velocity = Vector2.ZERO
		drive_time = 0.0
		reset_live_telemetry()
		move_and_slide()
		return

	drive_time += delta

	if waypoints.size() == 0:
		velocity = Vector2.ZERO
		reset_live_telemetry()
		move_and_slide()
		return

	if ai_design == null:
		apply_difficulty()

	if ai_design == null:
		velocity = Vector2.ZERO
		reset_live_telemetry()
		move_and_slide()
		return

	ai_design.calculate_stats()

	update_waypoint_target()

	var target = get_current_target_position()
	var to_target = target - global_position

	if to_target.length() < 1.0:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var forward = get_forward_vector()
	var right = get_right_vector(forward)

	var forward_speed_mps = velocity.dot(forward) / SPEED_SCALE
	var lateral_speed_mps = velocity.dot(right) / SPEED_SCALE
	var previous_forward_speed_mps = forward_speed_mps

	var angle_error = forward.angle_to(to_target.normalized())
	var steering_input = clamp(angle_error / MAX_STEERING_INPUT_ANGLE, -1.0, 1.0)

	var target_speed_mps = calculate_ai_target_speed_mps(angle_error)
	last_target_speed_mps = target_speed_mps

	var throttle := 0.0
	var brake := 0.0

	if forward_speed_mps < target_speed_mps:
		throttle = 1.0
	else:
		brake = calculate_brake_input(forward_speed_mps, target_speed_mps)

	var force_state = VehicleDynamics.calculate_longitudinal_force_state(
		ai_design.get_effective_power_hp(),
		ai_design.get_mass_kg(),
		forward_speed_mps,
		throttle,
		brake,
		ai_design.get_cda_m2(),
		ai_design.get_cla_m2(),
		ai_design.get_tire_mu(),
		ai_design.get_rolling_resistance_coefficient(),
		ai_design.get_maximum_braking_force_n(),
		ai_design.get_drive_force_multiplier(),
		ai_design.get_gear_speed_limit_mps()
	)

	var acceleration_mps2 = float(force_state["acceleration_mps2"])
	forward_speed_mps += acceleration_mps2 * delta

	forward_speed_mps = apply_ai_coast_deadzone(
		previous_forward_speed_mps,
		forward_speed_mps,
		throttle,
		brake
	)

	forward_speed_mps = clamp(forward_speed_mps, 0.0, MAX_AI_SPEED_MPS)

	var lateral_result = apply_ai_grip_limited_turning(
		delta,
		forward_speed_mps,
		lateral_speed_mps,
		steering_input,
		float(force_state["longitudinal_usage"])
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

	update_live_telemetry(
		forward_speed_mps,
		lateral_speed_mps,
		force_state,
		float(lateral_result["grip_usage"]),
		float(lateral_result["actual_yaw_rate"])
	)

	move_and_slide()

	debug_ai_state(delta)






func update_waypoint_target():
	if waypoints.size() == 0:
		return

	var target = waypoints[current_waypoint_index].global_position
	var distance_to_target = global_position.distance_to(target)

	var speed_kmh = velocity.length() / SPEED_SCALE * 3.6

	
	
	var dynamic_reach_distance = waypoint_reach_distance

	if drive_time > 1.5:
		dynamic_reach_distance += clamp(speed_kmh * 0.25, 0.0, 45.0)

	if distance_to_target < dynamic_reach_distance:
		current_waypoint_index += 1

		if current_waypoint_index >= waypoints.size():
			current_waypoint_index = 0


func get_current_target_position() -> Vector2:
	if waypoints.size() == 0:
		return global_position

	var current_wp = waypoints[current_waypoint_index].global_position

	
	
	if drive_time < 2.0:
		last_lookahead_index = current_waypoint_index
		return current_wp

	var target_index = get_lookahead_waypoint_index()
	last_lookahead_index = target_index

	var target = waypoints[target_index].global_position

	var blend_amount = get_race_line_blend_amount()
	var blended_target = current_wp.lerp(target, blend_amount)

	if mistake_strength > 0.0:
		var mistake_offset = Vector2(
			sin(Time.get_ticks_msec() * 0.0015 + current_waypoint_index) * mistake_strength,
			cos(Time.get_ticks_msec() * 0.0012 + current_waypoint_index) * mistake_strength
		)

		blended_target += mistake_offset

	return blended_target


func get_lookahead_waypoint_index() -> int:
	if waypoints.size() == 0:
		return 0

	var speed_kmh = velocity.length() / SPEED_SCALE * 3.6
	var upcoming_turn = get_upcoming_turn_amount()

	var lookahead_points = AI_MIN_LOOKAHEAD_POINTS

	
	
	if upcoming_turn > 0.85:
		lookahead_points = 1

	elif upcoming_turn > 0.45:
		if speed_kmh > 90.0:
			lookahead_points = 2
		else:
			lookahead_points = 1

	else:
		if speed_kmh > 45.0:
			lookahead_points = 2

		if speed_kmh > 95.0:
			lookahead_points = 3

		if speed_kmh > 145.0:
			lookahead_points = 4

	lookahead_points = clamp(
		lookahead_points,
		AI_MIN_LOOKAHEAD_POINTS,
		AI_MAX_LOOKAHEAD_POINTS
	)

	var target_index = current_waypoint_index + lookahead_points

	while target_index >= waypoints.size():
		target_index -= waypoints.size()

	return target_index


func get_race_line_blend_amount() -> float:
	var speed_kmh = velocity.length() / SPEED_SCALE * 3.6
	var upcoming_turn = get_upcoming_turn_amount()

	
	if upcoming_turn > 0.85:
		return 0.35

	if upcoming_turn > 0.45:
		return 0.45

	if speed_kmh < 40.0:
		return 0.35

	if speed_kmh < 90.0:
		var t = smoothstep01((speed_kmh - 40.0) / 50.0)
		return lerp(0.35, 0.55, t)

	if speed_kmh < 150.0:
		var t = smoothstep01((speed_kmh - 90.0) / 60.0)
		return lerp(0.55, 0.72, t)

	return 0.82


func calculate_ai_target_speed_mps(angle_error: float) -> float:
	if ai_design == null:
		return 20.0

	var top_speed_mps = ai_design.get_gear_speed_limit_mps()
	var upcoming_turn = get_upcoming_turn_amount()
	var current_turn = abs(angle_error)

	var turn_demand = max(current_turn, upcoming_turn)
	turn_demand = clamp(turn_demand / 1.25, 0.0, 1.0)

	last_turn_demand = turn_demand

	var speed_kmh = current_speed / SPEED_SCALE * 3.6
	var high_speed_caution = clamp((speed_kmh - AI_CORNER_BRAKE_START_KMH) / 100.0, 0.0, 1.0)

	var minimum_corner_speed_mps = 24.0

	if difficulty == "Easy":
		
		minimum_corner_speed_mps = 30.0

	elif difficulty == "Medium":
		
		minimum_corner_speed_mps = 25.0

	elif difficulty == "Hard":
		
		minimum_corner_speed_mps = 21.0

	var high_speed_target = top_speed_mps * 0.96

	
	var corner_target = lerp(
		high_speed_target,
		minimum_corner_speed_mps,
		turn_demand * AI_TURN_DEMAND_SLOWDOWN_STRENGTH
	)

	
	if difficulty == "Easy":
		
		corner_target *= lerp(1.0, 1.08, turn_demand)

	elif difficulty == "Medium":
		
		corner_target *= lerp(1.0, 0.98, turn_demand)

	elif difficulty == "Hard":
		
		corner_target *= lerp(1.0, 0.82, turn_demand)

	
	corner_target *= lerp(1.0, 0.78, high_speed_caution * turn_demand)

	return clamp(corner_target, minimum_corner_speed_mps, high_speed_target)


func calculate_brake_input(forward_speed_mps: float, target_speed_mps: float) -> float:
	var overspeed = forward_speed_mps - target_speed_mps

	if overspeed <= 0.0:
		return 0.0

	if overspeed < 1.5:
		return 0.25

	if overspeed < 3.5:
		return 0.55

	if overspeed < 7.0:
		return 0.85

	return 1.0


func get_upcoming_turn_amount() -> float:
	if waypoints.size() < 3:
		return 0.0

	var current_wp = waypoints[current_waypoint_index].global_position

	var next_index = current_waypoint_index + 1
	if next_index >= waypoints.size():
		next_index = 0

	var after_next_index = next_index + 1
	if after_next_index >= waypoints.size():
		after_next_index = 0

	var next_wp = waypoints[next_index].global_position
	var after_next_wp = waypoints[after_next_index].global_position

	var current_direction = (next_wp - current_wp).normalized()
	var next_direction = (after_next_wp - next_wp).normalized()

	var immediate_turn = abs(current_direction.angle_to(next_direction))

	
	var far_index = after_next_index + 1
	if far_index >= waypoints.size():
		far_index = 0

	var far_wp = waypoints[far_index].global_position
	var far_direction = (far_wp - after_next_wp).normalized()
	var far_turn = abs(next_direction.angle_to(far_direction))

	return max(immediate_turn, far_turn * 0.75)






func apply_ai_grip_limited_turning(
	delta: float,
	forward_speed_mps: float,
	lateral_speed_mps: float,
	steering_input: float,
	longitudinal_usage: float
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

	var downforce_n = VehicleDynamics.calculate_downforce_from_cla(
		abs_forward_speed,
		ai_design.get_cla_m2()
	)

	var cornering_longitudinal_usage = longitudinal_usage

	if abs(steering_input) > 0.05:
		cornering_longitudinal_usage *= 0.58

	var maximum_lateral_accel = VehicleDynamics.calculate_max_lateral_acceleration(
		ai_design.get_mass_kg(),
		ai_design.get_tire_mu(),
		downforce_n,
		cornering_longitudinal_usage
	)

	var speed_steer_factor = get_smooth_steering_factor(abs_forward_speed)

	var speed_kmh = abs_forward_speed * 3.6
	var low_speed_turn_boost = 1.0

	if speed_kmh < AI_LOW_SPEED_TURN_BOOST_KMH:
		var t = smoothstep01(1.0 - (speed_kmh / AI_LOW_SPEED_TURN_BOOST_KMH))
		low_speed_turn_boost = lerp(1.0, AI_LOW_SPEED_TURN_BOOST, t)

	var requested_yaw_rate = (
		steering_input
		* ai_design.get_base_yaw_rate_rad()
		* speed_steer_factor
		* low_speed_turn_boost
	)

	var physical_yaw_limit = maximum_lateral_accel / maxf(abs_forward_speed, 3.0)
	var usable_yaw_limit = physical_yaw_limit * USABLE_YAW_LIMIT_MULTIPLIER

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

	var lateral_grip_rate = ai_design.get_cornering_stiffness()

	if grip_usage > 0.92:
		var overload = clamp(grip_usage - 0.92, 0.0, 1.0)
		lateral_grip_rate = lerp(lateral_grip_rate, lateral_grip_rate * 0.52, overload)

	var lateral_decay = exp(-lateral_grip_rate * delta)
	lateral_speed_mps *= lateral_decay

	if request_overload > 0.05 and abs(steering_input) > 0.05:
		var slip_direction = sign(steering_input)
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


func apply_ai_coast_deadzone(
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
	last_actual_yaw_rate = actual_yaw_rate


func reset_live_telemetry():
	last_forward_speed_mps = 0.0
	last_lateral_speed_mps = 0.0
	last_acceleration_mps2 = 0.0
	last_grip_usage = 0.0
	last_longitudinal_usage = 0.0
	last_slip_angle_deg = 0.0
	last_steering_sensitivity_score = 0.0
	last_steering_factor = 0.0
	last_actual_yaw_rate = 0.0
	last_target_speed_mps = 0.0
	last_turn_demand = 0.0
	last_lookahead_index = 0


func get_forward_vector() -> Vector2:
	return Vector2.UP.rotated(rotation)


func get_right_vector(forward: Vector2) -> Vector2:
	return forward.rotated(PI * 0.5)


func debug_ai_state(delta):
	debug_timer += delta

	if debug_timer < 1.0:
		return

	debug_timer = 0.0

	if ai_design == null:
		return

	var speed_kmh = velocity.length() / SPEED_SCALE * 3.6
	var forward_kmh = last_forward_speed_mps * 3.6
	var target_kmh = last_target_speed_mps * 3.6
