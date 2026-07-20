class_name CarEngine

var name: String = "Stock 2.0L I4"

var displacement_l: float = 2.0
var cylinder_count: int = 4
var aspiration: String = "naturally_aspirated" 
var aspiration_index: int = 0

var compression_ratio: float = 10.5
var redline_rpm: float = 7000.0

var cooling_efficiency: float = 1.0
var reliability_bias: float = 0.0

var horsepower: float = 250.0
var torque_nm: float = 320.0
var weight_kg: float = 160.0

var heat_load: float = 1.0
var reliability_score: float = 1.0


func apply_setup(
	new_displacement_l: float,
	new_cylinder_count: int,
	new_aspiration_index: int,
	new_compression_ratio: float,
	new_redline_rpm: float,
	new_cooling_efficiency: float,
	new_reliability_bias: float
):
	displacement_l = clamp(new_displacement_l, 1.2, 6.5)
	cylinder_count = clamp(new_cylinder_count, 4, 12)
	aspiration_index = clamp(new_aspiration_index, 0, 2)
	compression_ratio = clamp(new_compression_ratio, 8.5, 14.0)
	redline_rpm = clamp(new_redline_rpm, 5500.0, 9500.0)
	cooling_efficiency = clamp(new_cooling_efficiency, 0.75, 1.35)
	reliability_bias = clamp(new_reliability_bias, -1.0, 1.0)

	aspiration = get_aspiration_name_from_index(aspiration_index)

	calculate_engine_stats()


func calculate_engine_stats():
	var base_power = displacement_l * 85.0
	var cylinder_bonus = cylinder_count * 3.0
	var compression_bonus = (compression_ratio - 10.0) * 12.0
	var redline_bonus = (redline_rpm - 7000.0) * 0.018

	var aspiration_multiplier = get_aspiration_power_multiplier()

	horsepower = (base_power + cylinder_bonus + compression_bonus + redline_bonus) * aspiration_multiplier

	torque_nm = displacement_l * 145.0 * get_aspiration_torque_multiplier()
	torque_nm += (compression_ratio - 10.0) * 8.0

	weight_kg = 95.0 + displacement_l * 28.0 + cylinder_count * 6.0

	if aspiration == "turbo":
		weight_kg += 28.0
	elif aspiration == "supercharged":
		weight_kg += 35.0

	weight_kg += maxf(0.0, cooling_efficiency - 1.0) * 28.0

	calculate_heat_and_reliability()

	horsepower *= get_reliability_power_multiplier()

	horsepower = clamp(horsepower, 90.0, 950.0)
	torque_nm = clamp(torque_nm, 120.0, 1200.0)
	weight_kg = clamp(weight_kg, 95.0, 420.0)


func calculate_heat_and_reliability():
	var power_density = horsepower / maxf(displacement_l, 0.1)
	var compression_heat = (compression_ratio - 10.0) * 0.08
	var redline_heat = (redline_rpm - 7000.0) / 2500.0

	var aspiration_heat = 0.0

	if aspiration == "turbo":
		aspiration_heat = 0.35
	elif aspiration == "supercharged":
		aspiration_heat = 0.28

	heat_load = 1.0
	heat_load += power_density / 420.0
	heat_load += compression_heat
	heat_load += redline_heat * 0.22
	heat_load += aspiration_heat
	heat_load -= (cooling_efficiency - 1.0) * 0.65

	heat_load = clamp(heat_load, 0.65, 2.20)

	reliability_score = 1.15
	reliability_score -= maxf(0.0, heat_load - 1.0) * 0.35
	reliability_score -= maxf(0.0, compression_ratio - 12.0) * 0.035
	reliability_score -= maxf(0.0, redline_rpm - 8000.0) / 10000.0
	reliability_score += reliability_bias * 0.15

	reliability_score = clamp(reliability_score, 0.65, 1.20)


func get_reliability_power_multiplier() -> float:
	return clamp(0.82 + reliability_score * 0.18, 0.78, 1.06)


func get_aspiration_power_multiplier() -> float:
	if aspiration == "turbo":
		return 1.45

	if aspiration == "supercharged":
		return 1.35

	return 1.0


func get_aspiration_torque_multiplier() -> float:
	if aspiration == "turbo":
		return 1.42

	if aspiration == "supercharged":
		return 1.48

	return 1.0


func get_aspiration_name_from_index(index: int) -> String:
	if index <= 0:
		return "naturally_aspirated"

	if index == 1:
		return "turbo"

	return "supercharged"


func get_aspiration_display_name() -> String:
	if aspiration == "naturally_aspirated":
		return "Naturally Aspirated"

	if aspiration == "turbo":
		return "Turbocharged"

	if aspiration == "supercharged":
		return "Supercharged"

	return "Unknown"


func get_power_to_weight(vehicle_mass_kg: float) -> float:
	if vehicle_mass_kg <= 0.0:
		return 0.0

	return horsepower / vehicle_mass_kg


func get_engine_response_multiplier() -> float:
	var response = 1.0

	if aspiration == "turbo":
		response -= 0.08
	elif aspiration == "supercharged":
		response += 0.05

	response += (compression_ratio - 10.5) * 0.015
	response += (redline_rpm - 7000.0) / 30000.0

	return clamp(response, 0.80, 1.20)


func get_setup_summary() -> String:
	return (
		"Displacement: " + str(snapped(displacement_l, 0.1)) + " L\n"
		+ "Cylinders: " + str(cylinder_count) + "\n"
		+ "Aspiration: " + get_aspiration_display_name() + "\n"
		+ "Compression Ratio: " + str(snapped(compression_ratio, 0.1)) + ":1\n"
		+ "Redline: " + str(snapped(redline_rpm, 100.0)) + " rpm\n"
		+ "Cooling Efficiency: " + str(snapped(cooling_efficiency, 0.01)) + "\n"
		+ "Reliability Bias: " + str(snapped(reliability_bias, 0.05)) + "\n\n"

		+ "Horsepower: " + str(snapped(horsepower, 1.0)) + " hp\n"
		+ "Torque: " + str(snapped(torque_nm, 1.0)) + " Nm\n"
		+ "Engine Mass: " + str(snapped(weight_kg, 0.1)) + " kg\n"
		+ "Heat Load: " + str(snapped(heat_load, 0.01)) + "\n"
		+ "Reliability Score: " + str(snapped(reliability_score, 0.01)) + "\n"
		+ "Response Multiplier: " + str(snapped(get_engine_response_multiplier(), 0.01))
	)
