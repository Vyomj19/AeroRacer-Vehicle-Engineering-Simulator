class_name CarDesign

var engine = CarEngine.new()
var body = CarBody.new()
var aero = CarAero.new()
var tires = CarTires.new()
var suspension = CarSuspension.new()
var gearbox = CarGearbox.new()

var latest_wind_tunnel_result: WindTunnelResult = null
var aero_test_valid := false

var top_speed: float = 0.0
var acceleration: float = 0.0
var grip: float = 0.0
var turn_speed: float = 0.0
var friction: float = 0.0

var total_mass_kg: float = 0.0
var frontal_area_m2: float = 0.0
var drag_coefficient: float = 0.0
var downforce_coefficient: float = 0.0

var tested_cda_m2: float = 0.0
var tested_cla_m2: float = 0.0

var effective_power_hp: float = 0.0
var engine_power_hp: float = 0.0
var top_speed_mps: float = 0.0
var gear_speed_limit_mps: float = 0.0
var tire_mu: float = 1.15
var rolling_resistance_coefficient: float = 0.015
var maximum_braking_force_n: float = 9000.0
var drive_force_multiplier: float = 1.0
var base_yaw_rate_rad: float = 2.4
var cornering_stiffness: float = 6.5
var stability_multiplier: float = 1.0
var handling_multiplier: float = 1.0


func calculate_stats():
	engine.calculate_engine_stats()

	total_mass_kg = (
		body.get_body_mass()
		+ engine.weight_kg
		+ tires.get_mass_kg()
		+ suspension.get_mass_kg()
		+ gearbox.get_mass_kg()
		+ aero.get_mass_kg()
	)

	frontal_area_m2 = body.get_frontal_area()

	var base_drag_coefficient = body.get_drag_coefficient() + aero.get_extra_drag_coefficient()
	var base_downforce_coefficient = aero.get_downforce_coefficient()

	drag_coefficient = base_drag_coefficient
	downforce_coefficient = base_downforce_coefficient

	var cda_m2 = drag_coefficient * frontal_area_m2
	var cla_m2 = downforce_coefficient * frontal_area_m2

	if aero_test_valid and latest_wind_tunnel_result != null:
		tested_cda_m2 = latest_wind_tunnel_result.cda_m2
		tested_cla_m2 = latest_wind_tunnel_result.cla_m2

		cda_m2 = tested_cda_m2
		cla_m2 = tested_cla_m2

		drag_coefficient = latest_wind_tunnel_result.cd
		downforce_coefficient = latest_wind_tunnel_result.c_downforce
	else:
		tested_cda_m2 = cda_m2
		tested_cla_m2 = cla_m2

	var suspension_aero_multiplier = suspension.get_aero_efficiency_multiplier()
	var suspension_adjusted_cla_m2 = cla_m2 * suspension_aero_multiplier

	engine_power_hp = engine.horsepower
	effective_power_hp = gearbox.get_effective_power(engine.horsepower)

	var calculated_top_speed_mps: float

	if aero_test_valid and latest_wind_tunnel_result != null:
		calculated_top_speed_mps = VehicleDynamics.calculate_top_speed_with_tested_aero(
			effective_power_hp,
			total_mass_kg,
			cda_m2,
			suspension_adjusted_cla_m2
		)
	else:
		calculated_top_speed_mps = VehicleDynamics.calculate_top_speed(
			effective_power_hp,
			total_mass_kg,
			drag_coefficient,
			frontal_area_m2
		)

	top_speed_mps = calculated_top_speed_mps * gearbox.get_speed_multiplier()
	gear_speed_limit_mps = maxf(top_speed_mps, 8.0)

	top_speed = top_speed_mps * 10.0

	var low_speed_accel_mps2: float

	if aero_test_valid and latest_wind_tunnel_result != null:
		low_speed_accel_mps2 = VehicleDynamics.calculate_acceleration_with_tested_aero(
			effective_power_hp,
			total_mass_kg,
			15.0,
			cda_m2,
			suspension_adjusted_cla_m2
		)
	else:
		low_speed_accel_mps2 = VehicleDynamics.calculate_acceleration(
			effective_power_hp,
			total_mass_kg,
			15.0,
			drag_coefficient,
			frontal_area_m2
		)

	var engine_response_multiplier := 1.0

	if engine != null and engine.has_method("get_engine_response_multiplier"):
		engine_response_multiplier = engine.get_engine_response_multiplier()

	drive_force_multiplier = (
		gearbox.get_acceleration_multiplier()
		* gearbox.get_shift_quality_multiplier()
		* engine_response_multiplier
		* 1.55
	)

	acceleration = (
		low_speed_accel_mps2
		* 120.0
		* drive_force_multiplier
	)

	var tire_grip_multiplier = tires.get_grip_multiplier()
	var suspension_handling_multiplier = suspension.get_handling_multiplier()
	var suspension_grip_bonus = suspension.get_grip_bonus()
	var suspension_stability_multiplier = suspension.get_stability_multiplier()

	var downforce_grip_bonus = calculate_downforce_grip_bonus(suspension_adjusted_cla_m2)

	stability_multiplier = body.get_stability_multiplier() * suspension_stability_multiplier
	handling_multiplier = suspension_handling_multiplier * body.get_rotation_penalty()

	grip = (
		0.78
		+ tire_grip_multiplier * 0.32
		+ suspension_grip_bonus
		+ downforce_grip_bonus
	)

	grip *= stability_multiplier

	tire_mu = (
		0.78
		+ tire_grip_multiplier * 0.34
		+ suspension_grip_bonus * 0.55
		+ (stability_multiplier - 1.0) * 0.18
	)

	tire_mu = clamp(tire_mu, 0.72, 1.85)

	rolling_resistance_coefficient = (
		VehicleDynamics.ROLLING_RESISTANCE_COEFF
		* tires.get_rolling_resistance_multiplier()
	)

	rolling_resistance_coefficient = clamp(rolling_resistance_coefficient, 0.008, 0.04)

	maximum_braking_force_n = total_mass_kg * VehicleDynamics.GRAVITY * (1.10 + tire_mu * 0.28)

	base_yaw_rate_rad = (
		1.75
		+ tire_grip_multiplier * 0.62
		+ suspension_handling_multiplier * 0.78
		+ body.get_rotation_penalty() * 0.45
	)

	base_yaw_rate_rad *= clamp(stability_multiplier, 0.82, 1.25)
	base_yaw_rate_rad = clamp(base_yaw_rate_rad, 1.35, 6.2)

	turn_speed = base_yaw_rate_rad

	cornering_stiffness = (
		3.4
		+ tire_grip_multiplier * 2.2
		+ suspension_handling_multiplier * 1.1
		+ suspension_stability_multiplier * 0.9
	)

	cornering_stiffness = clamp(cornering_stiffness, 3.0, 10.0)

	friction = (
		120.0
		+ rolling_resistance_coefficient * 8500.0
		+ tire_mu * 35.0
	)

	top_speed = clamp(top_speed, 140.0, 950.0)
	acceleration = clamp(acceleration, 60.0, 1600.0)
	grip = clamp(grip, 0.55, 2.45)
	turn_speed = clamp(turn_speed, 1.1, 6.4)
	friction = clamp(friction, 80.0, 650.0)


func calculate_downforce_grip_bonus(cla_m2: float) -> float:
	var reference_speed_mps = 30.0

	var downforce_n = VehicleDynamics.calculate_downforce_from_cla(
		reference_speed_mps,
		cla_m2
	)

	var vehicle_weight_n = total_mass_kg * VehicleDynamics.GRAVITY

	if vehicle_weight_n <= 0.0:
		return 0.0

	var downforce_to_weight_ratio = downforce_n / vehicle_weight_n

	return clamp(downforce_to_weight_ratio * 0.45, 0.0, 0.45)


func apply_wind_tunnel_result(result: WindTunnelResult):
	latest_wind_tunnel_result = result
	aero_test_valid = true

	drag_coefficient = result.cd
	downforce_coefficient = result.c_downforce
	tested_cda_m2 = result.cda_m2
	tested_cla_m2 = result.cla_m2

	calculate_stats()


func get_cda_m2() -> float:
	if tested_cda_m2 > 0.0:
		return tested_cda_m2

	return maxf(drag_coefficient * frontal_area_m2, 0.02)


func get_cla_m2() -> float:
	if tested_cla_m2 > 0.0:
		return tested_cla_m2

	return maxf(downforce_coefficient * frontal_area_m2, 0.0)


func get_effective_power_hp() -> float:
	return maxf(effective_power_hp, 1.0)


func get_mass_kg() -> float:
	return maxf(total_mass_kg, 1.0)


func get_tire_mu() -> float:
	return maxf(tire_mu, 0.2)


func get_rolling_resistance_coefficient() -> float:
	return maxf(rolling_resistance_coefficient, 0.001)


func get_maximum_braking_force_n() -> float:
	return maxf(maximum_braking_force_n, 100.0)


func get_drive_force_multiplier() -> float:
	return maxf(drive_force_multiplier, 0.05)


func get_gear_speed_limit_mps() -> float:
	return maxf(gear_speed_limit_mps, 8.0)


func get_base_yaw_rate_rad() -> float:
	return maxf(base_yaw_rate_rad, 0.4)


func get_cornering_stiffness() -> float:
	return maxf(cornering_stiffness, 0.5)
