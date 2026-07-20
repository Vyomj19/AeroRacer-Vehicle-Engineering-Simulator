class_name CarGearbox

var gear_ratio: float = 1.0
var acceleration_bias: float = 0.0
var top_speed_bias: float = 0.0
var shift_efficiency: float = 0.92

var final_drive_ratio: float = 1.0
var gear_count: int = 6
var efficiency: float = 0.92

var first_gear_ratio: float = 3.2
var top_gear_ratio: float = 0.85


func apply_setup(
	new_gear_ratio: float,
	new_acceleration_bias: float,
	new_top_speed_bias: float,
	new_shift_efficiency: float
):
	gear_ratio = clamp(new_gear_ratio, 0.75, 1.25)
	acceleration_bias = clamp(new_acceleration_bias, -1.0, 1.0)
	top_speed_bias = clamp(new_top_speed_bias, -1.0, 1.0)
	shift_efficiency = clamp(new_shift_efficiency, 0.75, 1.0)


	final_drive_ratio = gear_ratio
	efficiency = shift_efficiency

	first_gear_ratio = 3.2 + acceleration_bias * 0.65
	top_gear_ratio = 0.85 - top_speed_bias * 0.18

	first_gear_ratio = clamp(first_gear_ratio, 2.4, 4.1)
	top_gear_ratio = clamp(top_gear_ratio, 0.62, 1.08)


func get_effective_power(horsepower: float) -> float:
	return horsepower * shift_efficiency


func get_speed_multiplier() -> float:

	var ratio_effect = 1.0 / gear_ratio

	var top_speed_effect = 1.0 + top_speed_bias * 0.18

	var acceleration_tradeoff = 1.0 - acceleration_bias * 0.10

	var speed_multiplier = ratio_effect * top_speed_effect * acceleration_tradeoff

	return clamp(speed_multiplier, 0.72, 1.35)


func get_acceleration_multiplier() -> float:
	var ratio_effect = gear_ratio

	var acceleration_effect = 1.0 + acceleration_bias * 0.22

	var top_speed_tradeoff = 1.0 - top_speed_bias * 0.12

	var acceleration_multiplier = ratio_effect * acceleration_effect * top_speed_tradeoff

	return clamp(acceleration_multiplier, 0.65, 1.55)


func get_shift_quality_multiplier() -> float:
	var normalized = inverse_lerp(0.75, 1.0, shift_efficiency)

	return lerp(0.85, 1.08, normalized)


func get_mass_kg() -> float:
	var base_mass = 70.0 + gear_count * 2.5
	var tuning_mass = abs(acceleration_bias) * 5.0 + abs(top_speed_bias) * 5.0
	var efficiency_mass = (shift_efficiency - 0.75) * 30.0

	return base_mass + tuning_mass + efficiency_mass


func get_setup_summary() -> String:
	return (
		"Gear Ratio: " + str(snapped(gear_ratio, 0.01)) + "\n"
		+ "Acceleration Bias: " + str(snapped(acceleration_bias, 0.05)) + "\n"
		+ "Top Speed Bias: " + str(snapped(top_speed_bias, 0.05)) + "\n"
		+ "Shift Efficiency: " + str(snapped(shift_efficiency * 100.0, 0.1)) + "%\n"
		+ "Speed Multiplier: " + str(snapped(get_speed_multiplier(), 0.01)) + "\n"
		+ "Acceleration Multiplier: " + str(snapped(get_acceleration_multiplier(), 0.01)) + "\n"
		+ "Shift Quality Multiplier: " + str(snapped(get_shift_quality_multiplier(), 0.01))
	)
