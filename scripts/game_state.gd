extends Node

var selected_car: CarDesign = null

var saved_front_wing_width := 2.15
var saved_front_wing_chord := 0.38
var saved_front_wing_angle := 6.0

var saved_rear_wing_width := 1.85
var saved_rear_wing_chord := 0.34
var saved_rear_wing_angle := 8.0

var saved_wind_speed := 40.0
var has_saved_aero_geometry := false

var saved_wind_tunnel_result: WindTunnelResult = null
var saved_aero_test_valid := false

var saved_gear_ratio := 1.0
var saved_acceleration_bias := 0.0
var saved_top_speed_bias := 0.0
var saved_shift_efficiency := 0.92
var has_saved_gearbox_setup := true

var saved_tire_width_mm := 245.0
var saved_tire_compound_index := 1
var saved_tire_pressure_psi := 32.0
var saved_tire_rolling_resistance_bias := 0.0
var has_saved_tire_setup := true

var saved_ride_height_mm := 120.0
var saved_spring_stiffness := 1.0
var saved_damping := 1.0
var saved_camber_deg := -1.5
var saved_stability_bias := 0.0
var has_saved_suspension_setup := true

var saved_engine_displacement_l := 2.0
var saved_engine_cylinder_count := 4
var saved_engine_aspiration_index := 0
var saved_engine_compression_ratio := 10.5
var saved_engine_redline_rpm := 7000.0
var saved_engine_cooling_efficiency := 1.0
var saved_engine_reliability_bias := 0.0
var has_saved_engine_setup := true

var race_test_history: Array = []
var race_test_counter := 0

var saved_body_preset_index := 1
var saved_chassis_mass_kg := 650.0
var saved_frontal_area_m2 := 1.85
var saved_base_drag_coefficient := 0.32
var saved_body_stability_bias := 0.0
var saved_weight_distribution_front_percent := 48.0
var saved_chassis_stiffness := 1.0
var has_saved_body_setup := true

func get_selected_car() -> CarDesign:
	if selected_car == null:
		selected_car = CarDesign.new()

	apply_all_saved_setups_to_car(selected_car)

	if saved_aero_test_valid and saved_wind_tunnel_result != null:
		selected_car.apply_wind_tunnel_result(saved_wind_tunnel_result)
	else:
		selected_car.calculate_stats()

	return selected_car

var wind_tunnel_return_scene_path := "res://scenes/garage/garage.tscn"


func set_wind_tunnel_return_scene(path: String):
	wind_tunnel_return_scene_path = path


func get_wind_tunnel_return_scene() -> String:
	return wind_tunnel_return_scene_path


func set_selected_car(car: CarDesign):
	selected_car = car

	if selected_car == null:
		return

	apply_all_saved_setups_to_car(selected_car)

	if saved_aero_test_valid and saved_wind_tunnel_result != null:
		selected_car.apply_wind_tunnel_result(saved_wind_tunnel_result)
	else:
		selected_car.calculate_stats()


func apply_all_saved_setups_to_car(car: CarDesign):
	if car == null:
		return

	apply_saved_gearbox_to_car(car)
	apply_saved_tires_to_car(car)
	apply_saved_suspension_to_car(car)
	apply_saved_engine_to_car(car)
	apply_saved_body_to_car(car)
	

func recalculate_selected_car():
	if selected_car == null:
		return

	apply_all_saved_setups_to_car(selected_car)

	if saved_aero_test_valid and saved_wind_tunnel_result != null:
		selected_car.apply_wind_tunnel_result(saved_wind_tunnel_result)
	else:
		selected_car.calculate_stats()


func save_aero_geometry(
	front_width: float,
	front_chord: float,
	front_angle: float,
	rear_width: float,
	rear_chord: float,
	rear_angle: float,
	wind_speed: float
):
	saved_front_wing_width = front_width
	saved_front_wing_chord = front_chord
	saved_front_wing_angle = front_angle

	saved_rear_wing_width = rear_width
	saved_rear_wing_chord = rear_chord
	saved_rear_wing_angle = rear_angle

	saved_wind_speed = wind_speed
	has_saved_aero_geometry = true



func save_gearbox_setup(
	gear_ratio: float,
	acceleration_bias: float,
	top_speed_bias: float,
	shift_efficiency: float
):
	saved_gear_ratio = gear_ratio
	saved_acceleration_bias = acceleration_bias
	saved_top_speed_bias = top_speed_bias
	saved_shift_efficiency = shift_efficiency
	has_saved_gearbox_setup = true

	recalculate_selected_car()



func apply_saved_gearbox_to_car(car: CarDesign):
	if car == null:
		return

	if car.gearbox == null:
		return

	if car.gearbox.has_method("apply_setup"):
		car.gearbox.apply_setup(
			saved_gear_ratio,
			saved_acceleration_bias,
			saved_top_speed_bias,
			saved_shift_efficiency
		)
	else:
		return

func save_tire_setup(
	width_mm: float,
	compound_index: int,
	pressure_psi: float,
	rolling_resistance_bias: float
):
	saved_tire_width_mm = width_mm
	saved_tire_compound_index = compound_index
	saved_tire_pressure_psi = pressure_psi
	saved_tire_rolling_resistance_bias = rolling_resistance_bias
	has_saved_tire_setup = true

	recalculate_selected_car()



func apply_saved_tires_to_car(car: CarDesign):
	if car == null:
		return

	if car.tires == null:
		return

	if car.tires.has_method("apply_setup"):
		car.tires.apply_setup(
			saved_tire_width_mm,
			saved_tire_compound_index,
			saved_tire_pressure_psi,
			saved_tire_rolling_resistance_bias
		)
	else:
		return

func save_suspension_setup(
	ride_height_mm: float,
	spring_stiffness: float,
	damping: float,
	camber_deg: float,
	stability_bias: float
):
	saved_ride_height_mm = ride_height_mm
	saved_spring_stiffness = spring_stiffness
	saved_damping = damping
	saved_camber_deg = camber_deg
	saved_stability_bias = stability_bias
	has_saved_suspension_setup = true

	recalculate_selected_car()



func apply_saved_suspension_to_car(car: CarDesign):
	if car == null:
		return

	if car.suspension == null:
		return

	if car.suspension.has_method("apply_setup"):
		car.suspension.apply_setup(
			saved_ride_height_mm,
			saved_spring_stiffness,
			saved_damping,
			saved_camber_deg,
			saved_stability_bias
		)
	else:
		return

func clear_wind_tunnel_result():
	saved_wind_tunnel_result = null
	saved_aero_test_valid = false

	if selected_car != null:
		apply_all_saved_setups_to_car(selected_car)
		selected_car.latest_wind_tunnel_result = null
		selected_car.aero_test_valid = false
		selected_car.calculate_stats()



func save_wind_tunnel_result(result: WindTunnelResult):
	saved_wind_tunnel_result = result
	saved_aero_test_valid = true

	if selected_car == null:
		selected_car = CarDesign.new()

	apply_all_saved_setups_to_car(selected_car)
	selected_car.apply_wind_tunnel_result(saved_wind_tunnel_result)



func force_apply_saved_aero_to_car(car: CarDesign):
	if car == null:
		return

	apply_all_saved_setups_to_car(car)

	if saved_aero_test_valid and saved_wind_tunnel_result != null:
		car.apply_wind_tunnel_result(saved_wind_tunnel_result)
		selected_car = car

	else:
		car.calculate_stats()


func save_race_test_result(test_result: Dictionary):
	race_test_counter += 1

	var saved_snapshot: Dictionary = test_result.duplicate(true)
	saved_snapshot["test_number"] = race_test_counter

	race_test_history.append(saved_snapshot)


func get_race_test_history() -> Array:
	return race_test_history.duplicate(true)

func save_quick_sim_test_result(test_result: Dictionary) -> bool:
	if test_result == null or test_result.is_empty():
		return false

	save_race_test_result(test_result)
	return true


func clear_race_test_history():
	race_test_history.clear()
	race_test_counter = 0
	
	
func save_engine_setup(
	displacement_l: float,
	cylinder_count: int,
	aspiration_index: int,
	compression_ratio: float,
	redline_rpm: float,
	cooling_efficiency: float,
	reliability_bias: float
):
	saved_engine_displacement_l = displacement_l
	saved_engine_cylinder_count = cylinder_count
	saved_engine_aspiration_index = aspiration_index
	saved_engine_compression_ratio = compression_ratio
	saved_engine_redline_rpm = redline_rpm
	saved_engine_cooling_efficiency = cooling_efficiency
	saved_engine_reliability_bias = reliability_bias
	has_saved_engine_setup = true

	recalculate_selected_car()


func apply_saved_engine_to_car(car: CarDesign):
	if car == null:
		return

	if car.engine == null:
		return

	if car.engine.has_method("apply_setup"):
		car.engine.apply_setup(
			saved_engine_displacement_l,
			saved_engine_cylinder_count,
			saved_engine_aspiration_index,
			saved_engine_compression_ratio,
			saved_engine_redline_rpm,
			saved_engine_cooling_efficiency,
			saved_engine_reliability_bias
		)
	else:
		return


func save_body_setup(
	body_preset_index: int,
	chassis_mass_kg: float,
	frontal_area_m2: float,
	base_drag_coefficient: float,
	body_stability_bias: float,
	weight_distribution_front_percent: float,
	chassis_stiffness: float
):
	saved_body_preset_index = body_preset_index
	saved_chassis_mass_kg = chassis_mass_kg
	saved_frontal_area_m2 = frontal_area_m2
	saved_base_drag_coefficient = base_drag_coefficient
	saved_body_stability_bias = body_stability_bias
	saved_weight_distribution_front_percent = weight_distribution_front_percent
	saved_chassis_stiffness = chassis_stiffness
	has_saved_body_setup = true

	recalculate_selected_car()


func apply_saved_body_to_car(car: CarDesign):
	if car == null:
		return

	if car.body == null:
		return

	if car.body.has_method("apply_setup"):
		car.body.apply_setup(
			saved_body_preset_index,
			saved_chassis_mass_kg,
			saved_frontal_area_m2,
			saved_base_drag_coefficient,
			saved_body_stability_bias,
			saved_weight_distribution_front_percent,
			saved_chassis_stiffness
		)
		
		
var engineering_lab_return_scene_path := "res://scenes/garage/garage.tscn"


func set_engineering_lab_return_scene(path: String):
	engineering_lab_return_scene_path = path


func get_engineering_lab_return_scene() -> String:
	return engineering_lab_return_scene_path
