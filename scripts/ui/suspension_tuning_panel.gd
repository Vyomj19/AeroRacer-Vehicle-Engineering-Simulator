class_name SuspensionTuningPanel
extends PanelContainer

var car_design: CarDesign = null
var car_builder = null
var is_initializing := false

var title_label: Label = null
var ride_height_label: Label = null
var stiffness_label: Label = null
var damping_label: Label = null
var camber_label: Label = null
var stability_label: Label = null
var stats_label: Label = null

var ride_height_slider: HSlider = null
var stiffness_slider: HSlider = null
var damping_slider: HSlider = null
var camber_slider: HSlider = null
var stability_slider: HSlider = null


func setup(design_ref, builder_ref = null):
	is_initializing = true

	car_design = design_ref
	car_builder = builder_ref

	build_ui()
	setup_slider_defaults()
	connect_sliders()
	apply_current_setup_to_car()
	update_display()

	is_initializing = false


func build_ui():
	for child in get_children():
		child.queue_free()

	name = "SuspensionTuningPanel"

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.04, 0.05, 0.92)
	style.border_color = Color(0.35, 0.35, 0.42, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 18
	style.content_margin_top = 18
	style.content_margin_right = 18
	style.content_margin_bottom = 18
	add_theme_stylebox_override("panel", style)

	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	var margin = MarginContainer.new()
	margin.name = "SuspensionMargin"
	add_child(margin)

	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)

	var vbox = VBoxContainer.new()
	vbox.name = "SuspensionVBox"
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)

	title_label = Label.new()
	title_label.name = "SuspensionTitleLabel"
	title_label.text = "SUSPENSION TUNING"
	vbox.add_child(title_label)
	make_label(title_label, 24, true)

	ride_height_label = Label.new()
	ride_height_label.name = "RideHeightLabel"
	vbox.add_child(ride_height_label)
	make_label(ride_height_label, 18, false)

	ride_height_slider = HSlider.new()
	ride_height_slider.name = "RideHeightSlider"
	vbox.add_child(ride_height_slider)
	setup_slider_visuals(ride_height_slider)

	stiffness_label = Label.new()
	stiffness_label.name = "StiffnessLabel"
	vbox.add_child(stiffness_label)
	make_label(stiffness_label, 18, false)

	stiffness_slider = HSlider.new()
	stiffness_slider.name = "StiffnessSlider"
	vbox.add_child(stiffness_slider)
	setup_slider_visuals(stiffness_slider)

	damping_label = Label.new()
	damping_label.name = "DampingLabel"
	vbox.add_child(damping_label)
	make_label(damping_label, 18, false)

	damping_slider = HSlider.new()
	damping_slider.name = "DampingSlider"
	vbox.add_child(damping_slider)
	setup_slider_visuals(damping_slider)

	camber_label = Label.new()
	camber_label.name = "CamberLabel"
	vbox.add_child(camber_label)
	make_label(camber_label, 18, false)

	camber_slider = HSlider.new()
	camber_slider.name = "CamberSlider"
	vbox.add_child(camber_slider)
	setup_slider_visuals(camber_slider)

	stability_label = Label.new()
	stability_label.name = "StabilityLabel"
	vbox.add_child(stability_label)
	make_label(stability_label, 18, false)

	stability_slider = HSlider.new()
	stability_slider.name = "StabilitySlider"
	vbox.add_child(stability_slider)
	setup_slider_visuals(stability_slider)

	stats_label = Label.new()
	stats_label.name = "SuspensionStatsLabel"
	vbox.add_child(stats_label)
	make_label(stats_label, 18, false)

	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_label.size_flags_vertical = Control.SIZE_EXPAND_FILL


func setup_slider_defaults():
	ride_height_slider.min_value = 80.0
	ride_height_slider.max_value = 160.0
	ride_height_slider.step = 5.0

	stiffness_slider.min_value = 0.65
	stiffness_slider.max_value = 1.65
	stiffness_slider.step = 0.05

	damping_slider.min_value = 0.65
	damping_slider.max_value = 1.65
	damping_slider.step = 0.05

	camber_slider.min_value = -4.0
	camber_slider.max_value = 0.0
	camber_slider.step = 0.1

	stability_slider.min_value = -1.0
	stability_slider.max_value = 1.0
	stability_slider.step = 0.05

	if GameState.has_saved_suspension_setup:
		ride_height_slider.value = GameState.saved_ride_height_mm
		stiffness_slider.value = GameState.saved_spring_stiffness
		damping_slider.value = GameState.saved_damping
		camber_slider.value = GameState.saved_camber_deg
		stability_slider.value = GameState.saved_stability_bias
	else:
		ride_height_slider.value = 120.0
		stiffness_slider.value = 1.0
		damping_slider.value = 1.0
		camber_slider.value = -1.5
		stability_slider.value = 0.0


func connect_sliders():
	if not ride_height_slider.value_changed.is_connected(_on_suspension_changed):
		ride_height_slider.value_changed.connect(_on_suspension_changed)

	if not stiffness_slider.value_changed.is_connected(_on_suspension_changed):
		stiffness_slider.value_changed.connect(_on_suspension_changed)

	if not damping_slider.value_changed.is_connected(_on_suspension_changed):
		damping_slider.value_changed.connect(_on_suspension_changed)

	if not camber_slider.value_changed.is_connected(_on_suspension_changed):
		camber_slider.value_changed.connect(_on_suspension_changed)

	if not stability_slider.value_changed.is_connected(_on_suspension_changed):
		stability_slider.value_changed.connect(_on_suspension_changed)


func _on_suspension_changed(_value):
	if not is_initializing:
		GameState.save_suspension_setup(
			ride_height_slider.value,
			stiffness_slider.value,
			damping_slider.value,
			camber_slider.value,
			stability_slider.value
		)

	apply_current_setup_to_car()
	update_display()


func apply_current_setup_to_car():
	if car_design == null:
		car_design = GameState.get_selected_car()

	if car_design == null:
		return

	if car_design.suspension != null and car_design.suspension.has_method("apply_setup"):
		car_design.suspension.apply_setup(
			ride_height_slider.value,
			stiffness_slider.value,
			damping_slider.value,
			camber_slider.value,
			stability_slider.value
		)

	if car_builder != null:
		if car_builder.has_method("update_ride_height_from_mm"):
			car_builder.update_ride_height_from_mm(ride_height_slider.value)
		elif car_builder.has_method("update_suspension_visuals"):
			car_builder.update_suspension_visuals(ride_height_slider.value)

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		car_design.apply_wind_tunnel_result(GameState.saved_wind_tunnel_result)
	else:
		car_design.calculate_stats()


func update_display():
	if ride_height_label == null:
		return

	ride_height_label.text = "Ride Height: " + str(snapped(ride_height_slider.value, 1.0)) + " mm"
	stiffness_label.text = "Spring Stiffness: " + str(snapped(stiffness_slider.value, 0.01))
	damping_label.text = "Damping: " + str(snapped(damping_slider.value, 0.01))
	camber_label.text = "Camber: " + str(snapped(camber_slider.value, 0.1)) + "°"
	stability_label.text = "Stability Bias: " + str(snapped(stability_slider.value, 0.05))

	var top_speed_kmh := 0.0
	var grip := 0.0
	var turn_speed := 0.0
	var friction := 0.0
	var total_mass := 0.0

	var handling_multiplier := 0.0
	var grip_bonus := 0.0
	var stability_multiplier := 0.0
	var aero_efficiency_multiplier := 0.0
	var suspension_mass := 0.0

	if car_design != null:
		top_speed_kmh = (car_design.top_speed / 10.0) * 3.6
		grip = car_design.grip
		turn_speed = car_design.turn_speed
		friction = car_design.friction
		total_mass = car_design.total_mass_kg

		if car_design.suspension != null:
			handling_multiplier = car_design.suspension.get_handling_multiplier()
			grip_bonus = car_design.suspension.get_grip_bonus()
			stability_multiplier = car_design.suspension.get_stability_multiplier()
			aero_efficiency_multiplier = car_design.suspension.get_aero_efficiency_multiplier()
			suspension_mass = car_design.suspension.get_mass_kg()

	stats_label.text = (
		"\nCURRENT SETUP\n"
		+ "-------------------------\n"
		+ get_setup_type_text() + "\n\n"

		+ "PREDICTED PERFORMANCE\n"
		+ "-------------------------\n"
		+ "Race Top Speed: " + str(snapped(top_speed_kmh, 0.1)) + " km/h\n"
		+ "Race Grip: " + str(snapped(grip, 0.01)) + "\n"
		+ "Turn Speed: " + str(snapped(turn_speed, 0.01)) + "\n"
		+ "Friction / Coast Stat: " + str(snapped(friction, 0.1)) + "\n"
		+ "Total Mass: " + str(snapped(total_mass, 0.1)) + " kg\n"
		+ "Suspension Mass: " + str(snapped(suspension_mass, 0.1)) + " kg\n\n"

		+ "SUSPENSION MODEL\n"
		+ "-------------------------\n"
		+ "Handling Multiplier: " + str(snapped(handling_multiplier, 0.01)) + "\n"
		+ "Grip Bonus: " + str(snapped(grip_bonus, 0.01)) + "\n"
		+ "Stability Multiplier: " + str(snapped(stability_multiplier, 0.01)) + "\n"
		+ "Aero Efficiency Multiplier: " + str(snapped(aero_efficiency_multiplier, 0.01)) + "\n\n"

		+ "ENGINEERING TRADEOFF\n"
		+ "-------------------------\n"
		+ "Lower ride height improves aero and grip, but aggressive setups can reduce forgiveness.\n\n"
		+ "Stiffer suspension improves response but can make the car twitchier.\n\n"
		+ "Positive stability bias makes the car calmer. Negative stability bias makes it sharper."
	)


func get_setup_type_text() -> String:
	var ride_height = ride_height_slider.value
	var stiffness = stiffness_slider.value
	var stability = stability_slider.value

	if ride_height <= 95.0 and stiffness >= 1.35:
		return "Setup Type: Low / Stiff Track Setup"

	if ride_height >= 145.0 and stability >= 0.35:
		return "Setup Type: High Stability Forgiving Setup"

	if stability <= -0.45:
		return "Setup Type: Sharp Response / Agile Setup"

	if stability >= 0.45:
		return "Setup Type: Stable / Conservative Setup"

	return "Setup Type: Balanced Suspension Setup"


func make_label(label: Label, font_size: int, is_header: bool):
	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	if is_header:
		label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	else:
		label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 1.0))


func setup_slider_visuals(slider: HSlider):
	slider.custom_minimum_size = Vector2(600, 28)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
