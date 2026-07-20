class_name CarAero

var rear_wing_angle_deg: float = 10.0
var rear_wing_width_m: float = 1.4
var rear_wing_chord_m: float = 0.35
var rear_wing_height_m: float = 0.8

var front_splitter_length_m: float = 0.10
var diffuser_angle_deg: float = 8.0
var flat_floor: bool = false

func get_rear_wing_area() -> float:
	return rear_wing_width_m * rear_wing_chord_m

func get_downforce_coefficient() -> float:
	var coeff = 0.20

	coeff += get_rear_wing_area() * 0.35
	coeff += rear_wing_angle_deg * 0.025
	coeff += front_splitter_length_m * 0.8
	coeff += diffuser_angle_deg * 0.025

	if flat_floor:
		coeff += 0.18

	return clamp(coeff, 0.1, 2.2)

func get_extra_drag_coefficient() -> float:
	var drag = 0.0

	drag += get_rear_wing_area() * 0.08
	drag += rear_wing_angle_deg * 0.006
	drag += front_splitter_length_m * 0.12
	drag += diffuser_angle_deg * 0.004

	if flat_floor:
		drag += 0.02

	return clamp(drag, 0.0, 0.6)

func get_mass_kg() -> float:
	var mass = 8.0
	mass += get_rear_wing_area() * 12.0
	mass += front_splitter_length_m * 15.0

	if flat_floor:
		mass += 18.0

	return mass
