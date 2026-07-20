class_name AeroPhysics
extends RefCounted

const AIR_DENSITY := 1.225
const G := 9.81


static func dynamic_pressure(speed_mps: float, air_density: float = AIR_DENSITY) -> float:
	return 0.5 * air_density * speed_mps * speed_mps


static func drag_force_from_cda(speed_mps: float, cda_m2: float, air_density: float = AIR_DENSITY) -> float:
	var q := dynamic_pressure(speed_mps, air_density)
	return q * cda_m2


static func downforce_from_cla(speed_mps: float, cla_m2: float, air_density: float = AIR_DENSITY) -> float:
	var q := dynamic_pressure(speed_mps, air_density)
	return q * cla_m2


static func rolling_resistance_force(
	mass_kg: float,
	downforce_n: float,
	rolling_resistance_coefficient: float = 0.015
) -> float:
	var normal_force := mass_kg * G + downforce_n
	return rolling_resistance_coefficient * normal_force


static func power_required(
	speed_mps: float,
	mass_kg: float,
	cda_m2: float,
	cla_m2: float,
	rolling_resistance_coefficient: float = 0.015
) -> float:
	var drag := drag_force_from_cda(speed_mps, cda_m2)
	var downforce := downforce_from_cla(speed_mps, cla_m2)
	var rolling := rolling_resistance_force(mass_kg, downforce, rolling_resistance_coefficient)

	return (drag + rolling) * speed_mps


static func solve_top_speed(
	wheel_power_watts: float,
	mass_kg: float,
	cda_m2: float,
	cla_m2: float,
	rolling_resistance_coefficient: float = 0.015
) -> float:
	var best_speed := 0.0

	for speed_kph in range(1, 401):
		var speed_mps := float(speed_kph) / 3.6
		var required_power := power_required(
			speed_mps,
			mass_kg,
			cda_m2,
			cla_m2,
			rolling_resistance_coefficient
		)

		if required_power <= wheel_power_watts:
			best_speed = speed_mps
		else:
			break

	return best_speed


static func corner_speed_from_grip(
	mass_kg: float,
	turn_radius_m: float,
	friction_coefficient: float,
	downforce_n: float
) -> float:
	var available_lateral_force := friction_coefficient * (mass_kg * G + downforce_n)
	var speed_squared := (available_lateral_force * turn_radius_m) / mass_kg
	return sqrt(maxf(speed_squared, 0.0))
