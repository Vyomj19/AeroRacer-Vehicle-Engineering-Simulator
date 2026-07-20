class_name BodyTuningPanel
extends PanelContainer

var car_design: CarDesign = null
var is_initializing := false

var title_label: Label = null

var preset_label: Label = null
var mass_label: Label = null
var frontal_area_label: Label = null
var drag_label: Label = null
var stability_label: Label = null
var weight_distribution_label: Label = null
var stiffness_label: Label = null
var stats_label: Label = null

var preset_slider: HSlider = null
var mass_slider: HSlider = null
var frontal_area_slider: HSlider = null
var drag_slider: HSlider = null
var stability_slider: HSlider = null
var weight_distribution_slider: HSlider = null
var stiffness_slider: HSlider = null


func setup(design_ref):
	is_initializing = true

	car_design = design_ref

	build_ui()
	setup_slider_defaults()
	connect_sliders()
	apply_current_setup_to_car()
	update_display()

	is_initializing = false


func build_ui():
	for child in get_children():
		child.queue_free()

	name = "BodyTuningPanel"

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
	margin.name = "BodyMargin"
	add_child(margin)

	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)

	var scroll = ScrollContainer.new()
	scroll.name = "BodyScroll"
	margin.add_child(scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO

	var vbox = VBoxContainer.new()
	vbox.name = "BodyVBox"
	scroll.add_child(vbox)
	vbox.custom_minimum_size = Vector2(600, 0)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)

	title_label = Label.new()
	title_label.text = "BODY / CHASSIS TUNING"
	vbox.add_child(title_label)
	make_label(title_label, 24, true)

	preset_label = Label.new()
	vbox.add_child(preset_label)
	make_label(preset_label, 18, false)

	preset_slider = HSlider.new()
	vbox.add_child(preset_slider)
	setup_slider_visuals(preset_slider)

	mass_label = Label.new()
	vbox.add_child(mass_label)
	make_label(mass_label, 18, false)

	mass_slider = HSlider.new()
	vbox.add_child(mass_slider)
	setup_slider_visuals(mass_slider)

	frontal_area_label = Label.new()
	vbox.add_child(frontal_area_label)
	make_label(frontal_area_label, 18, false)

	frontal_area_slider = HSlider.new()
	vbox.add_child(frontal_area_slider)
	setup_slider_visuals(frontal_area_slider)

	drag_label = Label.new()
	vbox.add_child(drag_label)
	make_label(drag_label, 18, false)

	drag_slider = HSlider.new()
	vbox.add_child(drag_slider)
	setup_slider_visuals(drag_slider)

	stability_label = Label.new()
	vbox.add_child(stability_label)
	make_label(stability_label, 18, false)

	stability_slider = HSlider.new()
	vbox.add_child(stability_slider)
	setup_slider_visuals(stability_slider)

	weight_distribution_label = Label.new()
	vbox.add_child(weight_distribution_label)
	make_label(weight_distribution_label, 18, false)

	weight_distribution_slider = HSlider.new()
	vbox.add_child(weight_distribution_slider)
	setup_slider_visuals(weight_distribution_slider)

	stiffness_label = Label.new()
	vbox.add_child(stiffness_label)
	make_label(stiffness_label, 18, false)

	stiffness_slider = HSlider.new()
	vbox.add_child(stiffness_slider)
	setup_slider_visuals(stiffness_slider)

	stats_label = Label.new()
	vbox.add_child(stats_label)
	make_label(stats_label, 18, false)
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func setup_slider_defaults():
	preset_slider.min_value = 0
	preset_slider.max_value = 3
	preset_slider.step = 1

	mass_slider.min_value = 450.0
	mass_slider.max_value = 1000.0
	mass_slider.step = 25.0

	frontal_area_slider.min_value = 1.20
	frontal_area_slider.max_value = 2.80
	frontal_area_slider.step = 0.05

	drag_slider.min_value = 0.22
	drag_slider.max_value = 0.60
	drag_slider.step = 0.01

	stability_slider.min_value = -1.0
	stability_slider.max_value = 1.0
	stability_slider.step = 0.05

	weight_distribution_slider.min_value = 40.0
	weight_distribution_slider.max_value = 60.0
	weight_distribution_slider.step = 0.5

	stiffness_slider.min_value = 0.70
	stiffness_slider.max_value = 1.50
	stiffness_slider.step = 0.05

	if GameState.has_saved_body_setup:
		preset_slider.value = GameState.saved_body_preset_index
		mass_slider.value = GameState.saved_chassis_mass_kg
		frontal_area_slider.value = GameState.saved_frontal_area_m2
		drag_slider.value = GameState.saved_base_drag_coefficient
		stability_slider.value = GameState.saved_body_stability_bias
		weight_distribution_slider.value = GameState.saved_weight_distribution_front_percent
		stiffness_slider.value = GameState.saved_chassis_stiffness
	else:
		preset_slider.value = 1
		mass_slider.value = 650.0
		frontal_area_slider.value = 1.85
		drag_slider.value = 0.32
		stability_slider.value = 0.0
		weight_distribution_slider.value = 48.0
		stiffness_slider.value = 1.0


func connect_sliders():
	if not preset_slider.value_changed.is_connected(_on_body_changed):
		preset_slider.value_changed.connect(_on_body_changed)

	if not mass_slider.value_changed.is_connected(_on_body_changed):
		mass_slider.value_changed.connect(_on_body_changed)

	if not frontal_area_slider.value_changed.is_connected(_on_body_changed):
		frontal_area_slider.value_changed.connect(_on_body_changed)

	if not drag_slider.value_changed.is_connected(_on_body_changed):
		drag_slider.value_changed.connect(_on_body_changed)

	if not stability_slider.value_changed.is_connected(_on_body_changed):
		stability_slider.value_changed.connect(_on_body_changed)

	if not weight_distribution_slider.value_changed.is_connected(_on_body_changed):
		weight_distribution_slider.value_changed.connect(_on_body_changed)

	if not stiffness_slider.value_changed.is_connected(_on_body_changed):
		stiffness_slider.value_changed.connect(_on_body_changed)


func _on_body_changed(_value):
	if not is_initializing:
		GameState.save_body_setup(
			int(round(preset_slider.value)),
			mass_slider.value,
			frontal_area_slider.value,
			drag_slider.value,
			stability_slider.value,
			weight_distribution_slider.value,
			stiffness_slider.value
		)

	apply_current_setup_to_car()
	update_display()


func apply_current_setup_to_car():
	if car_design == null:
		car_design = GameState.get_selected_car()

	if car_design == null:
		return

	if car_design.body != null and car_design.body.has_method("apply_setup"):
		car_design.body.apply_setup(
			int(round(preset_slider.value)),
			mass_slider.value,
			frontal_area_slider.value,
			drag_slider.value,
			stability_slider.value,
			weight_distribution_slider.value,
			stiffness_slider.value
		)

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		car_design.apply_wind_tunnel_result(GameState.saved_wind_tunnel_result)
	else:
		car_design.calculate_stats()


func update_display():
	if car_design == null:
		return

	var preset_index = int(round(preset_slider.value))

	preset_label.text = "Body Preset: " + get_body_preset_display_name(preset_index)
	mass_label.text = "Base Chassis Mass: " + str(snapped(mass_slider.value, 1.0)) + " kg"
	frontal_area_label.text = "Frontal Area: " + str(snapped(frontal_area_slider.value, 0.01)) + " m²"
	drag_label.text = "Base Drag Coefficient: " + str(snapped(drag_slider.value, 0.01))
	stability_label.text = "Stability Bias: " + str(snapped(stability_slider.value, 0.05))
	weight_distribution_label.text = "Front Weight Distribution: " + str(snapped(weight_distribution_slider.value, 0.1)) + "%"
	stiffness_label.text = "Chassis Stiffness: " + str(snapped(stiffness_slider.value, 0.01))

	var top_speed_kmh := 0.0
	var acceleration := 0.0
	var grip := 0.0
	var turn_speed := 0.0
	var total_mass := 0.0

	var final_body_mass := 0.0
	var final_frontal_area := 0.0
	var final_cd := 0.0
	var stability_multiplier := 0.0
	var turn_response := 0.0

	if car_design != null:
		top_speed_kmh = (car_design.top_speed / 10.0) * 3.6
		acceleration = car_design.acceleration
		grip = car_design.grip
		turn_speed = car_design.turn_speed
		total_mass = car_design.total_mass_kg

		if car_design.body != null:
			final_body_mass = car_design.body.get_body_mass()
			final_frontal_area = car_design.body.get_frontal_area()
			final_cd = car_design.body.get_drag_coefficient()
			stability_multiplier = car_design.body.get_stability_multiplier()
			turn_response = car_design.body.get_rotation_penalty()

	stats_label.text = (
		"\nCURRENT SETUP\n"
		+ "-------------------------\n"
		+ get_setup_type_text() + "\n\n"

		+ "BODY / CHASSIS MODEL\n"
		+ "-------------------------\n"
		+ "Final Body Mass: " + str(snapped(final_body_mass, 0.1)) + " kg\n"
		+ "Final Frontal Area: " + str(snapped(final_frontal_area, 0.01)) + " m²\n"
		+ "Final Drag Coefficient: " + str(snapped(final_cd, 0.001)) + "\n"
		+ "Stability Multiplier: " + str(snapped(stability_multiplier, 0.01)) + "\n"
		+ "Turn Response Multiplier: " + str(snapped(turn_response, 0.01)) + "\n\n"

		+ "PREDICTED CAR PERFORMANCE\n"
		+ "-------------------------\n"
		+ "Race Top Speed: " + str(snapped(top_speed_kmh, 0.1)) + " km/h\n"
		+ "Acceleration Stat: " + str(snapped(acceleration, 0.1)) + "\n"
		+ "Race Grip: " + str(snapped(grip, 0.01)) + "\n"
		+ "Turn Speed: " + str(snapped(turn_speed, 0.01)) + "\n"
		+ "Total Mass: " + str(snapped(total_mass, 0.1)) + " kg\n\n"

		+ "ENGINEERING TRADEOFF\n"
		+ "-------------------------\n"
		+ "Lightweight bodies improve acceleration and response but reduce stability.\n\n"
		+ "Low-drag bodies improve top speed but may reduce stability.\n\n"
		+ "High-stability chassis improve control but add mass and drag."
	)


func get_setup_type_text() -> String:
	var preset_index = int(round(preset_slider.value))
	var mass = mass_slider.value
	var cd = drag_slider.value
	var stability = stability_slider.value
	var stiffness = stiffness_slider.value

	if preset_index == 0 or mass <= 525.0:
		return "Setup Type: Lightweight Agile Chassis"

	if preset_index == 2 or cd <= 0.27:
		return "Setup Type: Low Drag Top-Speed Body"

	if preset_index == 3 or stability >= 0.50:
		return "Setup Type: High Stability Chassis"

	if stiffness >= 1.30:
		return "Setup Type: Stiff Track Chassis"

	return "Setup Type: Balanced Body / Chassis"


func get_body_preset_display_name(index: int) -> String:
	match index:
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
