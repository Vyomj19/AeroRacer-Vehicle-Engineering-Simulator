class_name CarBody

var body_preset_index: int = 1

var chassis_mass_kg: float = 650.0
var frontal_area_m2: float = 1.85
var base_drag_coefficient: float = 0.32

var stability_bias: float = 0.0
var weight_distribution_front_percent: float = 48.0
var chassis_stiffness: float = 1.0


func apply_setup(
	new_body_preset_index: int,
	new_chassis_mass_kg: float,
	new_frontal_area_m2: float,
	new_base_drag_coefficient: float,
	new_stability_bias: float,
	new_weight_distribution_front_percent: float,
	new_chassis_stiffness: float
):
	body_preset_index = clamp(new_body_preset_index, 0, 3)

	chassis_mass_kg = clamp(new_chassis_mass_kg, 450.0, 1000.0)
	frontal_area_m2 = clamp(new_frontal_area_m2, 1.20, 2.80)
	base_drag_coefficient = clamp(new_base_drag_coefficient, 0.22, 0.60)

	stability_bias = clamp(new_stability_bias, -1.0, 1.0)
	weight_distribution_front_percent = clamp(new_weight_distribution_front_percent, 40.0, 60.0)
	chassis_stiffness = clamp(new_chassis_stiffness, 0.70, 1.50)


func get_body_mass() -> float:
	var mass = chassis_mass_kg * get_preset_mass_multiplier()

	if chassis_stiffness > 1.0:
		mass += (chassis_stiffness - 1.0) * 45.0

	mass += abs(stability_bias) * 18.0

	return clamp(mass, 380.0, 1200.0)


func get_frontal_area() -> float:
	var area = frontal_area_m2 * get_preset_frontal_area_multiplier()
	return clamp(area, 1.10, 3.00)


func get_drag_coefficient() -> float:
	var cd = base_drag_coefficient * get_preset_drag_multiplier()

	if stability_bias > 0.0:
		cd += stability_bias * 0.025

	if chassis_stiffness < 1.0:
		cd += (1.0 - chassis_stiffness) * 0.025

	return clamp(cd, 0.18, 0.75)


func get_stability_multiplier() -> float:
	var stability = get_preset_stability_multiplier()

	stability += stability_bias * 0.16
	stability += (chassis_stiffness - 1.0) * 0.08

	var weight_distribution_error = abs(weight_distribution_front_percent - 48.0)
	stability -= weight_distribution_error * 0.006

	return clamp(stability, 0.75, 1.30)


func get_rotation_penalty() -> float:
	var response = get_preset_handling_multiplier()

	var mass_response = inverse_lerp(1150.0, 400.0, get_body_mass())
	response += mass_response * 0.10 - 0.05

	response += (chassis_stiffness - 1.0) * 0.10

	if stability_bias > 0.0:
		response -= stability_bias * 0.06
	else:
		response += abs(stability_bias) * 0.04

	var weight_distribution_error = abs(weight_distribution_front_percent - 48.0)
	response -= weight_distribution_error * 0.005

	return clamp(response, 0.72, 1.22)


func get_preset_mass_multiplier() -> float:
	match body_preset_index:
		0:
			return 0.86 # Lightweight
		1:
			return 1.00 # Balanced
		2:
			return 0.95 # Low Drag
		3:
			return 1.08 # High Stability
		_:
			return 1.00


func get_preset_frontal_area_multiplier() -> float:
	match body_preset_index:
		0:
			return 0.92
		1:
			return 1.00
		2:
			return 0.88
		3:
			return 1.06
		_:
			return 1.00


func get_preset_drag_multiplier() -> float:
	match body_preset_index:
		0:
			return 0.96
		1:
			return 1.00
		2:
			return 0.84
		3:
			return 1.10
		_:
			return 1.00


func get_preset_stability_multiplier() -> float:
	match body_preset_index:
		0:
			return 0.92
		1:
			return 1.00
		2:
			return 0.96
		3:
			return 1.14
		_:
			return 1.00


func get_preset_handling_multiplier() -> float:
	match body_preset_index:
		0:
			return 1.08
		1:
			return 1.00
		2:
			return 1.02
		3:
			return 0.96
		_:
			return 1.00


func get_body_preset_display_name() -> String:
	match body_preset_index:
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


func get_setup_summary() -> String:
	return (
		"Body Preset: " + get_body_preset_display_name() + "\n"
		+ "Base Chassis Mass: " + str(snapped(chassis_mass_kg, 0.1)) + " kg\n"
		+ "Final Body Mass: " + str(snapped(get_body_mass(), 0.1)) + " kg\n"
		+ "Frontal Area: " + str(snapped(get_frontal_area(), 0.01)) + " m²\n"
		+ "Drag Coefficient: " + str(snapped(get_drag_coefficient(), 0.001)) + "\n"
		+ "Stability Bias: " + str(snapped(stability_bias, 0.05)) + "\n"
		+ "Front Weight Distribution: " + str(snapped(weight_distribution_front_percent, 0.1)) + "%\n"
		+ "Chassis Stiffness: " + str(snapped(chassis_stiffness, 0.01)) + "\n"
		+ "Stability Multiplier: " + str(snapped(get_stability_multiplier(), 0.01)) + "\n"
		+ "Turn Response Multiplier: " + str(snapped(get_rotation_penalty(), 0.01))
	)
