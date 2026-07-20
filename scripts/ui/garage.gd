extends Node3D

@onready var title_label = $CanvasLayer/TitleLabel
@onready var back_button = $CanvasLayer/BackButton
@onready var details_label = $CanvasLayer/DetailsLabel

@onready var body_button = $CanvasLayer/ComponentButtons/BodyButton
@onready var engine_button = $CanvasLayer/ComponentButtons/EngineButton
@onready var aero_button = $CanvasLayer/ComponentButtons/AeroButton
@onready var tires_button = $CanvasLayer/ComponentButtons/TiresButton
@onready var suspension_button = $CanvasLayer/ComponentButtons/SuspensionButton
@onready var gearbox_button = $CanvasLayer/ComponentButtons/GearboxButton

var car_design: CarDesign

func _ready():
	car_design = GameState.get_selected_car()
	car_design.calculate_stats()

	title_label.text = "Garage"
	back_button.pressed.connect(_on_back_pressed)

	body_button.pressed.connect(show_body)
	engine_button.pressed.connect(show_engine)
	aero_button.pressed.connect(show_aero)
	tires_button.pressed.connect(show_tires)
	suspension_button.pressed.connect(show_suspension)
	gearbox_button.pressed.connect(show_gearbox)

	show_summary()

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")

func show_summary():
	details_label.text = (
		"SELECTED CAR SUMMARY\n"
		+ "-------------------------\n"
		+ "Top Speed: " + str(snapped(car_design.top_speed, 0.1)) + " px/s\n"
		+ "Acceleration: " + str(snapped(car_design.acceleration, 0.1)) + " px/s²\n"
		+ "Grip: " + str(snapped(car_design.grip, 0.01)) + "\n"
		+ "Turn Speed: " + str(snapped(car_design.turn_speed, 0.01)) + "\n"
		+ "Mass: " + str(snapped(car_design.total_mass_kg, 0.1)) + " kg\n"
	)

func show_body():
	details_label.text = (
		"BODY\n"
		+ "-------------------------\n"
		+ "Length: " + str(car_design.body.body_length_m) + " m\n"
		+ "Width: " + str(car_design.body.body_width_m) + " m\n"
		+ "Height: " + str(car_design.body.body_height_m) + " m\n"
		+ "Wheelbase: " + str(car_design.body.wheelbase_m) + " m\n"
		+ "Front Overhang: " + str(car_design.body.front_overhang_m) + " m\n"
		+ "Rear Overhang: " + str(car_design.body.rear_overhang_m) + " m\n"
		+ "Material: " + car_design.body.material + "\n"
		+ "Nose Shape: " + car_design.body.nose_shape + "\n"
	)

func show_engine():
	details_label.text = (
		"ENGINE\n"
		+ "-------------------------\n"
		+ "Name: " + car_design.engine.name + "\n"
		+ "Displacement: " + str(car_design.engine.displacement_l) + " L\n"
		+ "Cylinders: " + str(car_design.engine.cylinder_count) + "\n"
		+ "Aspiration: " + car_design.engine.aspiration + "\n"
		+ "Horsepower: " + str(snapped(car_design.engine.horsepower, 0.1)) + " hp\n"
		+ "Torque: " + str(snapped(car_design.engine.torque_nm, 0.1)) + " Nm\n"
	)

func show_aero():
	details_label.text = (
		"AERO\n"
		+ "-------------------------\n"
		+ "Rear Wing Angle: " + str(car_design.aero.rear_wing_angle_deg) + "°\n"
		+ "Rear Wing Area: " + str(snapped(car_design.aero.get_rear_wing_area(), 0.01)) + " m²\n"
		+ "Splitter Length: " + str(car_design.aero.front_splitter_length_m) + " m\n"
		+ "Diffuser Angle: " + str(car_design.aero.diffuser_angle_deg) + "°\n"
		+ "Flat Floor: " + str(car_design.aero.flat_floor) + "\n"
		+ "Cd Total: " + str(snapped(car_design.drag_coefficient, 0.01)) + "\n"
		+ "Downforce Coeff: " + str(snapped(car_design.downforce_coefficient, 0.01)) + "\n"
	)

func show_tires():
	details_label.text = (
		"TIRES\n"
		+ "-------------------------\n"
		+ "Width: " + str(car_design.tires.width_mm) + " mm\n"
		+ "Diameter: " + str(car_design.tires.diameter_in) + " in\n"
		+ "Compound: " + car_design.tires.compound + "\n"
		+ "Pressure: " + str(car_design.tires.pressure_psi) + " psi\n"
		+ "Grip Multiplier: " + str(snapped(car_design.tires.get_grip_multiplier(), 0.01)) + "\n"
	)

func show_suspension():
	details_label.text = (
		"SUSPENSION\n"
		+ "-------------------------\n"
		+ "Ride Height: " + str(car_design.suspension.ride_height_mm) + " mm\n"
		+ "Spring Stiffness: " + str(car_design.suspension.spring_stiffness) + "\n"
		+ "Damping: " + str(car_design.suspension.damping) + "\n"
		+ "Camber: " + str(car_design.suspension.camber_deg) + "°\n"
		+ "Handling Multiplier: " + str(snapped(car_design.suspension.get_handling_multiplier(), 0.01)) + "\n"
	)

func show_gearbox():
	details_label.text = (
		"GEARBOX\n"
		+ "-------------------------\n"
		+ "Gears: " + str(car_design.gearbox.gear_count) + "\n"
		+ "Final Drive: " + str(car_design.gearbox.final_drive_ratio) + "\n"
		+ "First Gear: " + str(car_design.gearbox.first_gear_ratio) + "\n"
		+ "Top Gear: " + str(car_design.gearbox.top_gear_ratio) + "\n"
		+ "Efficiency: " + str(car_design.gearbox.efficiency) + "\n"
	)
