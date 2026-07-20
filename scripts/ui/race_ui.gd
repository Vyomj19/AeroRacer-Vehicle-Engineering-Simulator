extends CanvasLayer

signal start_race_pressed

@onready var lap_label = $LapLabel
@onready var countdown_label = $CountdownLabel
@onready var leaderboard_label = $LeaderboardLabel

@onready var engineering_panel = $EngineeringPanel
@onready var engineering_label = $EngineeringPanel/EngineeringLabel

@onready var pre_race_panel = $PreRacePanel
@onready var start_race_button = $PreRacePanel/StartRaceButton
@onready var see_stats_button = $PreRacePanel/SeeStatsButton
@onready var pre_race_stats_label = $PreRacePanel/PreRaceStatsLabel


func setup():
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	countdown_label.visible = false

	engineering_panel.visible = false
	pre_race_panel.visible = true
	pre_race_stats_label.visible = false

	start_race_button.pressed.connect(_on_start_race_pressed)
	see_stats_button.pressed.connect(_on_see_stats_pressed)


func show_pre_race_screen():
	pre_race_panel.visible = true
	pre_race_stats_label.visible = false


func hide_pre_race_screen():
	pre_race_panel.visible = false


func _on_start_race_pressed():
	hide_pre_race_screen()
	start_race_pressed.emit()


func _on_see_stats_pressed():
	pre_race_stats_label.visible = not pre_race_stats_label.visible


func show_countdown_text(text_value: String):
	countdown_label.visible = true
	countdown_label.text = text_value


func hide_countdown():
	countdown_label.visible = false


func show_finish():
	countdown_label.visible = true
	countdown_label.text = "FINISH!"


func toggle_engineering_panel():
	engineering_panel.visible = not engineering_panel.visible


func update_lap_label(
	current_lap: int,
	total_laps: int,
	position: int,
	racer_count: int,
	current_lap_time: float,
	previous_lap_time: float,
	best_lap_time: float,
	total_elapsed_time: float,
	next_checkpoint: int,
	total_checkpoints: int,
	race_finished: bool
):
	var best_text = "--"
	if best_lap_time < 999999.0:
		best_text = str(snapped(best_lap_time, 0.01))

	var checkpoint_text = "Next CP: CP" + str(next_checkpoint)
	if next_checkpoint > total_checkpoints:
		checkpoint_text = "Finish line active"

	lap_label.text = (
		"Lap: " + str(current_lap) + "/" + str(total_laps)
		+ "\nPosition: " + str(position) + "/" + str(racer_count)
		+ "\nCurrent Lap: " + str(snapped(current_lap_time, 0.01))
		+ "\nPrevious Lap: " + str(snapped(previous_lap_time, 0.01))
		+ "\nBest Lap: " + best_text
		+ "\nTotal Time: " + str(snapped(total_elapsed_time, 0.01))
		+ "\n" + checkpoint_text
	)

	if race_finished:
		lap_label.text += "\nRACE FINISHED"


func update_leaderboard(sorted_racers: Array[RacerData]):
	var text = "Leaderboard\n"

	for i in range(sorted_racers.size()):
		text += str(i + 1) + ". " + sorted_racers[i].racer_name + "\n"

	leaderboard_label.text = text


func update_engineering_panel(car_design):
	var text = get_car_stats_text(car_design)

	if engineering_panel.visible:
		engineering_label.text = text

	if pre_race_stats_label.visible:
		pre_race_stats_label.text = text


func get_car_stats_text(car_design) -> String:
	var drag_at_60 = VehicleDynamics.calculate_drag_force(
		26.82,
		car_design.drag_coefficient,
		car_design.frontal_area_m2
	)

	var rolling = VehicleDynamics.calculate_rolling_resistance(car_design.total_mass_kg)

	return (
		"VEHICLE ENGINEERING\n"
		+ "-------------------------\n"

		+ "ENGINE\n"
		+ "Name: " + car_design.engine.name + "\n"
		+ "Displacement: " + str(car_design.engine.displacement_l) + " L\n"
		+ "Cylinders: " + str(car_design.engine.cylinder_count) + "\n"
		+ "Aspiration: " + car_design.engine.aspiration + "\n"
		+ "Compression: " + str(car_design.engine.compression_ratio) + ":1\n"
		+ "Horsepower: " + str(snapped(car_design.engine.horsepower, 0.1)) + " hp\n"
		+ "Torque: " + str(snapped(car_design.engine.torque_nm, 0.1)) + " Nm\n"
		+ "Redline: " + str(car_design.engine.redline_rpm) + " RPM\n"
		+ "Engine Weight: " + str(snapped(car_design.engine.weight_kg, 0.1)) + " kg\n\n"

		+ "BODY\n"
		+ "Length: " + str(snapped(car_design.body.body_length_m, 0.01)) + " m\n"
		+ "Width: " + str(snapped(car_design.body.body_width_m, 0.01)) + " m\n"
		+ "Height: " + str(snapped(car_design.body.body_height_m, 0.01)) + " m\n"
		+ "Wheelbase: " + str(snapped(car_design.body.wheelbase_m, 0.01)) + " m\n"
		+ "Front Overhang: " + str(snapped(car_design.body.front_overhang_m, 0.01)) + " m\n"
		+ "Rear Overhang: " + str(snapped(car_design.body.rear_overhang_m, 0.01)) + " m\n"
		+ "Track Width: " + str(snapped(car_design.body.track_width_m, 0.01)) + " m\n"
		+ "Material: " + car_design.body.material + "\n"
		+ "Nose Shape: " + car_design.body.nose_shape + "\n"
		+ "CG Height: " + str(snapped(car_design.body.center_of_gravity_height_m, 0.01)) + " m\n\n"

		+ "AERO\n"
		+ "Rear Wing Angle: " + str(car_design.aero.rear_wing_angle_deg) + " deg\n"
		+ "Rear Wing Area: " + str(snapped(car_design.aero.get_rear_wing_area(), 0.01)) + " m^2\n"
		+ "Splitter Length: " + str(snapped(car_design.aero.front_splitter_length_m, 0.01)) + " m\n"
		+ "Diffuser Angle: " + str(car_design.aero.diffuser_angle_deg) + " deg\n"
		+ "Flat Floor: " + str(car_design.aero.flat_floor) + "\n"
		+ "Cd Total: " + str(snapped(car_design.drag_coefficient, 0.01)) + "\n"
		+ "Downforce Coeff: " + str(snapped(car_design.downforce_coefficient, 0.01)) + "\n\n"

		+ "TIRES\n"
		+ "Width: " + str(car_design.tires.width_mm) + " mm\n"
		+ "Diameter: " + str(car_design.tires.diameter_in) + " in\n"
		+ "Compound: " + car_design.tires.compound + "\n"
		+ "Pressure: " + str(car_design.tires.pressure_psi) + " psi\n"
		+ "Grip Multiplier: " + str(snapped(car_design.tires.get_grip_multiplier(), 0.01)) + "\n\n"

		+ "SUSPENSION\n"
		+ "Ride Height: " + str(car_design.suspension.ride_height_mm) + " mm\n"
		+ "Spring Stiffness: " + str(car_design.suspension.spring_stiffness) + "\n"
		+ "Damping: " + str(car_design.suspension.damping) + "\n"
		+ "Camber: " + str(car_design.suspension.camber_deg) + " deg\n"
		+ "Handling Multiplier: " + str(snapped(car_design.suspension.get_handling_multiplier(), 0.01)) + "\n\n"

		+ "GEARBOX\n"
		+ "Gears: " + str(car_design.gearbox.gear_count) + "\n"
		+ "Final Drive: " + str(car_design.gearbox.final_drive_ratio) + "\n"
		+ "Efficiency: " + str(car_design.gearbox.efficiency) + "\n\n"

		+ "CALCULATED PERFORMANCE\n"
		+ "Total Mass: " + str(snapped(car_design.total_mass_kg, 0.1)) + " kg\n"
		+ "Frontal Area: " + str(snapped(car_design.frontal_area_m2, 0.01)) + " m^2\n"
		+ "Top Speed: " + str(snapped(car_design.top_speed, 0.1)) + " px/s\n"
		+ "Acceleration: " + str(snapped(car_design.acceleration, 0.1)) + " px/s^2\n"
		+ "Grip: " + str(snapped(car_design.grip, 0.01)) + "\n"
		+ "Turn Speed: " + str(snapped(car_design.turn_speed, 0.01)) + "\n"
		+ "Friction: " + str(snapped(car_design.friction, 0.1)) + "\n\n"

		+ "FORCES\n"
		+ "Drag @60mph: " + str(snapped(drag_at_60, 0.1)) + " N\n"
		+ "Rolling Resistance: " + str(snapped(rolling, 0.1)) + " N\n"
	)
