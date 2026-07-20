class_name CarSuspension

var ride_height_mm: float = 120.0
var spring_stiffness: float = 1.0
var damping: float = 1.0
var camber_deg: float = -1.5
var stability_bias: float = 0.0


func apply_setup(
	new_ride_height_mm: float,
	new_spring_stiffness: float,
	new_damping: float,
	new_camber_deg: float,
	new_stability_bias: float
):
	ride_height_mm = clamp(new_ride_height_mm, 80.0, 160.0)
	spring_stiffness = clamp(new_spring_stiffness, 0.65, 1.65)
	damping = clamp(new_damping, 0.65, 1.65)
	camber_deg = clamp(new_camber_deg, -4.0, 0.0)
	stability_bias = clamp(new_stability_bias, -1.0, 1.0)



func get_handling_multiplier() -> float:
	var height_response = inverse_lerp(160.0, 80.0, ride_height_mm)
	var height_bonus = lerp(-0.08, 0.12, height_response)

	var stiffness_bonus = (spring_stiffness - 1.0) * 0.24
	var damping_bonus = (damping - 1.0) * 0.16
	var camber_bonus = abs(camber_deg + 1.5) * 0.035

	var stability_tradeoff = -stability_bias * 0.08

	var handling = 1.0 + height_bonus + stiffness_bonus + damping_bonus + camber_bonus + stability_tradeoff

	return clamp(handling, 0.65, 1.55)


func get_grip_bonus() -> float:
	var height_grip = inverse_lerp(160.0, 80.0, ride_height_mm) * 0.10
	var camber_grip = abs(camber_deg) * 0.025

	var stiffness_balance_penalty = abs(spring_stiffness - 1.15) * 0.045
	var damping_balance_penalty = abs(damping - 1.10) * 0.035

	var grip_bonus = height_grip + camber_grip - stiffness_balance_penalty - damping_balance_penalty

	return clamp(grip_bonus, -0.08, 0.22)


func get_stability_multiplier() -> float:
	var stability = 1.0

	stability += stability_bias * 0.16

	stability -= maxf(0.0, spring_stiffness - 1.25) * 0.10

	stability -= maxf(0.0, 0.95 - damping) * 0.12

	stability -= maxf(0.0, abs(camber_deg) - 2.8) * 0.025

	return clamp(stability, 0.75, 1.22)


func get_aero_efficiency_multiplier() -> float:
	var normalized = inverse_lerp(160.0, 80.0, ride_height_mm)

	return clamp(lerp(0.92, 1.08, normalized), 0.90, 1.10)


func get_comfort_penalty() -> float:
	return clamp(spring_stiffness * damping, 0.5, 1.8)


func get_mass_kg() -> float:
	var base_mass = 75.0
	var stiffness_mass = (spring_stiffness - 1.0) * 10.0
	var damping_mass = (damping - 1.0) * 7.0
	var stability_mass = abs(stability_bias) * 4.0

	return base_mass + stiffness_mass + damping_mass + stability_mass


func get_setup_summary() -> String:
	return (
		"Ride Height: " + str(snapped(ride_height_mm, 1.0)) + " mm\n"
		+ "Spring Stiffness: " + str(snapped(spring_stiffness, 0.01)) + "\n"
		+ "Damping: " + str(snapped(damping, 0.01)) + "\n"
		+ "Camber: " + str(snapped(camber_deg, 0.1)) + "°\n"
		+ "Stability Bias: " + str(snapped(stability_bias, 0.05)) + "\n"
		+ "Handling Multiplier: " + str(snapped(get_handling_multiplier(), 0.01)) + "\n"
		+ "Grip Bonus: " + str(snapped(get_grip_bonus(), 0.01)) + "\n"
		+ "Stability Multiplier: " + str(snapped(get_stability_multiplier(), 0.01)) + "\n"
		+ "Aero Efficiency Multiplier: " + str(snapped(get_aero_efficiency_multiplier(), 0.01)) + "\n"
		+ "Suspension Mass: " + str(snapped(get_mass_kg(), 0.1)) + " kg"
	)
