class_name VehicleDynamics

const AIR_DENSITY := 1.225
const ROLLING_RESISTANCE_COEFF := 0.015
const GRAVITY := 9.81
const DRIVETRAIN_EFFICIENCY := 0.88

const DEFAULT_WHEELBASE_M := 2.60
const DEFAULT_TRACK_WIDTH_M := 1.62
const BASE_CG_HEIGHT_M := 0.46
const TIRE_LOAD_SENSITIVITY_EXPONENT := 0.10
const MAX_LATERAL_TRANSFER_FRACTION := 0.45
const DEFAULT_FRONT_BRAKE_BIAS := 0.62


static func horsepower_to_watts(hp: float) -> float:
	return hp * 745.7


static func calculate_drag_force(speed_mps: float, drag_coefficient: float, frontal_area_m2: float) -> float:
	return 0.5 * AIR_DENSITY * drag_coefficient * frontal_area_m2 * speed_mps * speed_mps


static func calculate_drag_force_from_cda(speed_mps: float, cda_m2: float) -> float:
	return 0.5 * AIR_DENSITY * cda_m2 * speed_mps * speed_mps


static func calculate_downforce_from_cla(speed_mps: float, cla_m2: float) -> float:
	return 0.5 * AIR_DENSITY * cla_m2 * speed_mps * speed_mps


static func calculate_rolling_resistance(mass_kg: float) -> float:
	return ROLLING_RESISTANCE_COEFF * mass_kg * GRAVITY


static func calculate_rolling_resistance_custom(mass_kg: float, rolling_resistance_coefficient: float) -> float:
	return rolling_resistance_coefficient * mass_kg * GRAVITY


static func calculate_rolling_resistance_with_downforce(mass_kg: float, downforce_n: float) -> float:
	var normal_force = mass_kg * GRAVITY + downforce_n
	return ROLLING_RESISTANCE_COEFF * normal_force


static func calculate_rolling_resistance_with_downforce_custom(
	mass_kg: float,
	downforce_n: float,
	rolling_resistance_coefficient: float
) -> float:
	var normal_force = mass_kg * GRAVITY + downforce_n
	return rolling_resistance_coefficient * normal_force


static func calculate_load_sensitive_tire_capacity(
	base_mu: float,
	tire_load_n: float,
	reference_load_n: float
) -> float:
	var safe_load = maxf(tire_load_n, 1.0)
	var safe_reference = maxf(reference_load_n, 1.0)
	var load_ratio = safe_load / safe_reference

	var effective_mu = (
		base_mu
		* pow(
			load_ratio,
			-TIRE_LOAD_SENSITIVITY_EXPONENT
		)
	)

	return effective_mu * safe_load


static func calculate_weight_transfer_state(
	mass_kg: float,
	longitudinal_accel_mps2: float,
	lateral_accel_mps2: float,
	front_weight_fraction: float,
	downforce_n: float,
	front_aero_fraction: float,
	tire_mu: float,
	cg_height_m: float = BASE_CG_HEIGHT_M,
	wheelbase_m: float = DEFAULT_WHEELBASE_M,
	track_width_m: float = DEFAULT_TRACK_WIDTH_M
) -> Dictionary:
	var mass = maxf(mass_kg, 1.0)
	var weight_n = mass * GRAVITY

	var front_fraction = clamp(front_weight_fraction, 0.35, 0.65)
	var rear_fraction = 1.0 - front_fraction
	var aero_front_fraction = clamp(front_aero_fraction, 0.0, 1.0)

	var front_axle_n = (
		weight_n * front_fraction
		+ downforce_n * aero_front_fraction
	)

	var rear_axle_n = (
		weight_n * rear_fraction
		+ downforce_n * (1.0 - aero_front_fraction)
	)

	var longitudinal_transfer_n = (
		mass
		* longitudinal_accel_mps2
		* cg_height_m
		/ maxf(wheelbase_m, 0.1)
	)

	front_axle_n -= longitudinal_transfer_n
	rear_axle_n += longitudinal_transfer_n

	front_axle_n = maxf(front_axle_n, 1.0)
	rear_axle_n = maxf(rear_axle_n, 1.0)

	var total_normal_n = front_axle_n + rear_axle_n

	var total_lateral_transfer_n = (
		mass
		* absf(lateral_accel_mps2)
		* cg_height_m
		/ maxf(track_width_m, 0.1)
	)

	var front_load_share = front_axle_n / maxf(total_normal_n, 1.0)
	var rear_load_share = rear_axle_n / maxf(total_normal_n, 1.0)

	var front_lateral_transfer_n = total_lateral_transfer_n * front_load_share
	var rear_lateral_transfer_n = total_lateral_transfer_n * rear_load_share

	front_lateral_transfer_n = minf(
		front_lateral_transfer_n,
		front_axle_n * MAX_LATERAL_TRANSFER_FRACTION
	)

	rear_lateral_transfer_n = minf(
		rear_lateral_transfer_n,
		rear_axle_n * MAX_LATERAL_TRANSFER_FRACTION
	)

	var front_left_n = front_axle_n * 0.5
	var front_right_n = front_axle_n * 0.5
	var rear_left_n = rear_axle_n * 0.5
	var rear_right_n = rear_axle_n * 0.5

	if lateral_accel_mps2 >= 0.0:
		front_left_n -= front_lateral_transfer_n
		front_right_n += front_lateral_transfer_n
		rear_left_n -= rear_lateral_transfer_n
		rear_right_n += rear_lateral_transfer_n
	else:
		front_left_n += front_lateral_transfer_n
		front_right_n -= front_lateral_transfer_n
		rear_left_n += rear_lateral_transfer_n
		rear_right_n -= rear_lateral_transfer_n

	front_left_n = maxf(front_left_n, 1.0)
	front_right_n = maxf(front_right_n, 1.0)
	rear_left_n = maxf(rear_left_n, 1.0)
	rear_right_n = maxf(rear_right_n, 1.0)

	var reference_tire_load_n = total_normal_n / 4.0

	var front_left_capacity = calculate_load_sensitive_tire_capacity(
		tire_mu,
		front_left_n,
		reference_tire_load_n
	)
	var front_right_capacity = calculate_load_sensitive_tire_capacity(
		tire_mu,
		front_right_n,
		reference_tire_load_n
	)
	var rear_left_capacity = calculate_load_sensitive_tire_capacity(
		tire_mu,
		rear_left_n,
		reference_tire_load_n
	)
	var rear_right_capacity = calculate_load_sensitive_tire_capacity(
		tire_mu,
		rear_right_n,
		reference_tire_load_n
	)

	var front_capacity_n = front_left_capacity + front_right_capacity
	var rear_capacity_n = rear_left_capacity + rear_right_capacity
	var total_capacity_n = front_capacity_n + rear_capacity_n

	var ideal_capacity_n = tire_mu * total_normal_n
	var lateral_grip_multiplier = total_capacity_n / maxf(ideal_capacity_n, 1.0)

	var drive_traction_limit_n = rear_capacity_n

	var front_bias = DEFAULT_FRONT_BRAKE_BIAS
	var rear_bias = 1.0 - front_bias

	var brake_limit_front = front_capacity_n / maxf(front_bias, 0.01)
	var brake_limit_rear = rear_capacity_n / maxf(rear_bias, 0.01)
	var braking_traction_limit_n = minf(brake_limit_front, brake_limit_rear)

	return {
		"front_left_load_n": front_left_n,
		"front_right_load_n": front_right_n,
		"rear_left_load_n": rear_left_n,
		"rear_right_load_n": rear_right_n,
		"front_axle_load_n": front_axle_n,
		"rear_axle_load_n": rear_axle_n,
		"longitudinal_transfer_n": longitudinal_transfer_n,
		"lateral_transfer_n": total_lateral_transfer_n,
		"front_tire_capacity_n": front_capacity_n,
		"rear_tire_capacity_n": rear_capacity_n,
		"total_tire_capacity_n": total_capacity_n,
		"drive_traction_limit_n": drive_traction_limit_n,
		"braking_traction_limit_n": braking_traction_limit_n,
		"lateral_grip_multiplier": lateral_grip_multiplier
	}


static func calculate_drive_force(power_hp: float, speed_mps: float) -> float:
	var power_watts = horsepower_to_watts(power_hp) * DRIVETRAIN_EFFICIENCY

	if speed_mps < 1.0:
		speed_mps = 1.0

	return power_watts / speed_mps


static func calculate_acceleration(
	power_hp: float,
	mass_kg: float,
	speed_mps: float,
	drag_coefficient: float,
	frontal_area_m2: float
) -> float:
	var drive_force = calculate_drive_force(power_hp, speed_mps)
	var drag_force = calculate_drag_force(speed_mps, drag_coefficient, frontal_area_m2)
	var rolling_force = calculate_rolling_resistance(mass_kg)

	var net_force = drive_force - drag_force - rolling_force
	return net_force / maxf(mass_kg, 1.0)


static func calculate_acceleration_with_tested_aero(
	power_hp: float,
	mass_kg: float,
	speed_mps: float,
	cda_m2: float,
	cla_m2: float
) -> float:
	var drive_force = calculate_drive_force(power_hp, speed_mps)
	var drag_force = calculate_drag_force_from_cda(speed_mps, cda_m2)
	var downforce = calculate_downforce_from_cla(speed_mps, cla_m2)
	var rolling_force = calculate_rolling_resistance_with_downforce(mass_kg, downforce)

	var net_force = drive_force - drag_force - rolling_force
	return net_force / maxf(mass_kg, 1.0)


static func calculate_top_speed(
	power_hp: float,
	mass_kg: float,
	drag_coefficient: float,
	frontal_area_m2: float
) -> float:
	var best_speed = 0.0

	for speed_kph in range(1, 451):
		var speed_mps = float(speed_kph) / 3.6

		var acceleration = calculate_acceleration(
			power_hp,
			mass_kg,
			speed_mps,
			drag_coefficient,
			frontal_area_m2
		)

		if acceleration > 0.0:
			best_speed = speed_mps
		else:
			break

	return best_speed


static func calculate_top_speed_with_tested_aero(
	power_hp: float,
	mass_kg: float,
	cda_m2: float,
	cla_m2: float
) -> float:
	var best_speed = 0.0

	for speed_kph in range(1, 501):
		var speed_mps = float(speed_kph) / 3.6

		var acceleration = calculate_acceleration_with_tested_aero(
			power_hp,
			mass_kg,
			speed_mps,
			cda_m2,
			cla_m2
		)

		if acceleration > 0.0:
			best_speed = speed_mps
		else:
			break

	return best_speed


static func calculate_live_forward_acceleration(
	power_hp: float,
	mass_kg: float,
	speed_mps: float,
	cda_m2: float,
	cla_m2: float,
	tire_mu: float
) -> float:
	var state = calculate_longitudinal_force_state(
		power_hp,
		mass_kg,
		speed_mps,
		1.0,
		0.0,
		cda_m2,
		cla_m2,
		tire_mu,
		ROLLING_RESISTANCE_COEFF,
		mass_kg * GRAVITY * 1.35,
		1.0,
		999.0
	)

	return float(state["acceleration_mps2"])


static func calculate_live_coast_deceleration(
	mass_kg: float,
	speed_mps: float,
	cda_m2: float,
	cla_m2: float
) -> float:
	var abs_speed = abs(speed_mps)

	if abs_speed < 0.05:
		return 0.0

	var downforce = calculate_downforce_from_cla(abs_speed, cla_m2)
	var drag_force = calculate_drag_force_from_cda(abs_speed, cda_m2)
	var rolling_force = calculate_rolling_resistance_with_downforce(mass_kg, downforce)

	var resistive_force = drag_force + rolling_force
	return resistive_force / maxf(mass_kg, 1.0)


static func calculate_longitudinal_force_state(
	power_hp: float,
	mass_kg: float,
	signed_speed_mps: float,
	throttle: float,
	brake: float,
	cda_m2: float,
	cla_m2: float,
	tire_mu: float,
	rolling_resistance_coefficient: float,
	maximum_braking_force_n: float,
	drive_force_multiplier: float,
	gear_speed_limit_mps: float,
	drive_traction_limit_override_n: float = -1.0,
	braking_traction_limit_override_n: float = -1.0
) -> Dictionary:
	mass_kg = maxf(mass_kg, 1.0)
	power_hp = maxf(power_hp, 1.0)
	cda_m2 = maxf(cda_m2, 0.02)
	cla_m2 = maxf(cla_m2, 0.0)
	tire_mu = maxf(tire_mu, 0.2)
	rolling_resistance_coefficient = maxf(rolling_resistance_coefficient, 0.001)
	maximum_braking_force_n = maxf(maximum_braking_force_n, 100.0)
	drive_force_multiplier = maxf(drive_force_multiplier, 0.05)

	throttle = clamp(throttle, 0.0, 1.0)
	brake = clamp(brake, 0.0, 1.0)

	var abs_speed = abs(signed_speed_mps)
	var speed_sign = get_speed_sign(signed_speed_mps)

	var downforce_n = calculate_downforce_from_cla(abs_speed, cla_m2)
	var normal_force_n = mass_kg * GRAVITY + downforce_n
	var tire_force_limit_n = maxf(tire_mu * normal_force_n, 1.0)

	var safe_power_speed = maxf(abs_speed, 5.0)
	var power_watts = horsepower_to_watts(power_hp) * DRIVETRAIN_EFFICIENCY * 1.18
	var raw_drive_force_n = (power_watts / safe_power_speed) * throttle * drive_force_multiplier

	if gear_speed_limit_mps > 1.0 and signed_speed_mps > 0.0:
		var speed_ratio = abs_speed / gear_speed_limit_mps

		if speed_ratio > 0.96:
			var redline_taper = clamp((1.08 - speed_ratio) / 0.12, 0.0, 1.0)
			raw_drive_force_n *= redline_taper

	var raw_braking_force_n = brake * maximum_braking_force_n

	var drive_force_limit_n = tire_force_limit_n
	var braking_force_limit_n = tire_force_limit_n

	if drive_traction_limit_override_n > 0.0:
		drive_force_limit_n = minf(
			drive_force_limit_n,
			drive_traction_limit_override_n
		)

	if braking_traction_limit_override_n > 0.0:
		braking_force_limit_n = minf(
			braking_force_limit_n,
			braking_traction_limit_override_n
		)

	drive_force_limit_n = maxf(drive_force_limit_n, 1.0)
	braking_force_limit_n = maxf(braking_force_limit_n, 1.0)

	var drive_usage_request = abs(raw_drive_force_n) / drive_force_limit_n
	var brake_usage_request = abs(raw_braking_force_n) / braking_force_limit_n
	var longitudinal_usage = drive_usage_request + brake_usage_request

	var force_scale := 1.0

	if longitudinal_usage > 1.0:
		force_scale = 1.0 / longitudinal_usage

	var drive_force_n = raw_drive_force_n * force_scale
	var braking_force_n = raw_braking_force_n * force_scale

	var drag_force_n = calculate_drag_force_from_cda(abs_speed, cda_m2)
	var rolling_force_n = calculate_rolling_resistance_with_downforce_custom(
		mass_kg,
		downforce_n,
		rolling_resistance_coefficient
	)

	if abs_speed < 0.10 and throttle <= 0.0 and brake <= 0.0:
		rolling_force_n = 0.0

	var signed_drag_force_n = -speed_sign * drag_force_n
	var signed_rolling_force_n = -speed_sign * rolling_force_n
	var signed_braking_force_n = -speed_sign * braking_force_n

	var net_force_n = (
		drive_force_n
		+ signed_drag_force_n
		+ signed_rolling_force_n
		+ signed_braking_force_n
	)

	var acceleration_mps2 = net_force_n / mass_kg

	return {
		"acceleration_mps2": acceleration_mps2,
		"net_force_n": net_force_n,
		"drive_force_n": drive_force_n,
		"braking_force_n": braking_force_n,
		"drag_force_n": drag_force_n,
		"rolling_force_n": rolling_force_n,
		"downforce_n": downforce_n,
		"normal_force_n": normal_force_n,
		"tire_force_limit_n": tire_force_limit_n,
		"drive_traction_limit_n": drive_force_limit_n,
		"braking_traction_limit_n": braking_force_limit_n,
		"longitudinal_usage": clamp(longitudinal_usage, 0.0, 2.0),
		"redline_limited": raw_drive_force_n <= 1.0 and throttle > 0.0
	}


static func calculate_remaining_lateral_fraction(longitudinal_usage: float) -> float:
	longitudinal_usage = clamp(longitudinal_usage, 0.0, 1.2)

	var remaining = 1.0 - longitudinal_usage * longitudinal_usage

	if remaining <= 0.0:
		return 0.0

	return sqrt(remaining)


static func calculate_max_lateral_acceleration(
	mass_kg: float,
	tire_mu: float,
	downforce_n: float,
	longitudinal_usage: float
) -> float:
	mass_kg = maxf(mass_kg, 1.0)

	var normal_force = mass_kg * GRAVITY + maxf(downforce_n, 0.0)
	var tire_force_limit = tire_mu * normal_force
	var remaining_fraction = calculate_remaining_lateral_fraction(longitudinal_usage)
	var lateral_force_available = tire_force_limit * remaining_fraction

	return lateral_force_available / mass_kg


static func calculate_relative_air_velocity(car_velocity_mps: Vector2, wind_velocity_mps: Vector2) -> Vector2:
	return car_velocity_mps - wind_velocity_mps


static func calculate_air_speed_from_vectors(car_velocity_mps: Vector2, wind_velocity_mps: Vector2) -> float:
	return calculate_relative_air_velocity(car_velocity_mps, wind_velocity_mps).length()


static func calculate_side_force(
	lateral_air_speed_mps: float,
	side_area_m2: float,
	side_force_coefficient: float
) -> float:
	return (
		0.5
		* AIR_DENSITY
		* side_area_m2
		* side_force_coefficient
		* lateral_air_speed_mps
		* abs(lateral_air_speed_mps)
	)


static func calculate_slip_angle_deg(forward_speed_mps: float, lateral_speed_mps: float) -> float:
	if abs(forward_speed_mps) < 0.2:
		return 0.0

	return rad_to_deg(atan2(lateral_speed_mps, abs(forward_speed_mps)))


static func get_speed_sign(value: float) -> float:
	if value > 0.05:
		return 1.0

	if value < -0.05:
		return -1.0

	return 0.0
