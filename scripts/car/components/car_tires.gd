class_name CarTires

var width_mm: float = 245.0
var diameter_in: float = 19.0
var compound: String = "sport" 
var compound_index: int = 1

var pressure_psi: float = 32.0
var rolling_resistance_bias: float = 0.0


func apply_setup(
	new_width_mm: float,
	new_compound_index: int,
	new_pressure_psi: float,
	new_rolling_resistance_bias: float
):
	width_mm = clamp(new_width_mm, 205.0, 335.0)
	compound_index = clamp(new_compound_index, 0, 2)
	pressure_psi = clamp(new_pressure_psi, 24.0, 40.0)
	rolling_resistance_bias = clamp(new_rolling_resistance_bias, -1.0, 1.0)

	compound = get_compound_name_from_index(compound_index)



func get_compound_name_from_index(index: int) -> String:
	if index <= 0:
		return "eco"

	if index == 1:
		return "sport"

	return "slick"


func get_compound_display_name() -> String:
	if compound == "eco":
		return "Eco / Hard"

	if compound == "sport":
		return "Sport"

	if compound == "slick":
		return "Slick / Soft"

	return "Unknown"


func get_compound_grip_factor() -> float:
	if compound == "eco":
		return 0.85
	elif compound == "sport":
		return 1.0
	elif compound == "slick":
		return 1.25

	return 1.0


func get_pressure_grip_factor() -> float:
	var ideal_pressure = 32.0
	var pressure_error = abs(pressure_psi - ideal_pressure)

	return clamp(1.0 - pressure_error * 0.015, 0.75, 1.05)


func get_width_grip_factor() -> float:
	var normalized_width_change = (width_mm - 245.0) / 245.0

	return clamp(1.0 + normalized_width_change * 0.65, 0.72, 1.28)


func get_grip_multiplier() -> float:
	var width_factor = get_width_grip_factor()
	var compound_factor = get_compound_grip_factor()
	var pressure_factor = get_pressure_grip_factor()

	return clamp(width_factor * compound_factor * pressure_factor, 0.65, 1.75)


func get_rolling_resistance_multiplier() -> float:
	var resistance = 1.0

	if compound == "eco":
		resistance -= 0.12
	elif compound == "slick":
		resistance += 0.18

	resistance += (width_mm - 245.0) * 0.001
	resistance += rolling_resistance_bias * 0.16

	return clamp(resistance, 0.72, 1.55)


func get_mass_kg() -> float:
	var width_mass = width_mm * 0.075
	var diameter_mass = diameter_in * 0.9
	var compound_mass = 0.0

	if compound == "slick":
		compound_mass = 2.5
	elif compound == "eco":
		compound_mass = -1.5

	return width_mass + diameter_mass + compound_mass


func get_setup_summary() -> String:
	return (
		"Tire Width: " + str(snapped(width_mm, 0.1)) + " mm\n"
		+ "Compound: " + get_compound_display_name() + "\n"
		+ "Pressure: " + str(snapped(pressure_psi, 0.1)) + " psi\n"
		+ "Rolling Resistance Bias: " + str(snapped(rolling_resistance_bias, 0.05)) + "\n"
		+ "Grip Multiplier: " + str(snapped(get_grip_multiplier(), 0.01)) + "\n"
		+ "Rolling Resistance Multiplier: " + str(snapped(get_rolling_resistance_multiplier(), 0.01)) + "\n"
		+ "Tire Mass: " + str(snapped(get_mass_kg(), 0.1)) + " kg"
	)
