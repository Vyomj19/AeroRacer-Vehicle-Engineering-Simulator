class_name TireTuningPanel
extends PanelContainer

var car_design: CarDesign = null
var car_builder = null
var is_initializing := false

var title_label: Label = null
var width_label: Label = null
var compound_label: Label = null
var pressure_label: Label = null
var rolling_resistance_label: Label = null
var stats_label: Label = null

var width_slider: HSlider = null
var compound_slider: HSlider = null
var pressure_slider: HSlider = null
var rolling_resistance_slider: HSlider = null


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

	name = "TireTuningPanel"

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
	margin.name = "TireMargin"
	add_child(margin)

	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)

	var vbox = VBoxContainer.new()
	vbox.name = "TireVBox"
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 12)

	title_label = Label.new()
	title_label.name = "TireTitleLabel"
	title_label.text = "TIRE TUNING"
	vbox.add_child(title_label)
	make_label(title_label, 24, true)

	width_label = Label.new()
	width_label.name = "TireWidthLabel"
	vbox.add_child(width_label)
	make_label(width_label, 18, false)

	width_slider = HSlider.new()
	width_slider.name = "TireWidthSlider"
	vbox.add_child(width_slider)
	setup_slider_visuals(width_slider)

	compound_label = Label.new()
	compound_label.name = "TireCompoundLabel"
	vbox.add_child(compound_label)
	make_label(compound_label, 18, false)

	compound_slider = HSlider.new()
	compound_slider.name = "TireCompoundSlider"
	vbox.add_child(compound_slider)
	setup_slider_visuals(compound_slider)

	pressure_label = Label.new()
	pressure_label.name = "TirePressureLabel"
	vbox.add_child(pressure_label)
	make_label(pressure_label, 18, false)

	pressure_slider = HSlider.new()
	pressure_slider.name = "TirePressureSlider"
	vbox.add_child(pressure_slider)
	setup_slider_visuals(pressure_slider)

	rolling_resistance_label = Label.new()
	rolling_resistance_label.name = "RollingResistanceLabel"
	vbox.add_child(rolling_resistance_label)
	make_label(rolling_resistance_label, 18, false)

	rolling_resistance_slider = HSlider.new()
	rolling_resistance_slider.name = "RollingResistanceSlider"
	vbox.add_child(rolling_resistance_slider)
	setup_slider_visuals(rolling_resistance_slider)

	stats_label = Label.new()
	stats_label.name = "TireStatsLabel"
	vbox.add_child(stats_label)
	make_label(stats_label, 18, false)

	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_label.size_flags_vertical = Control.SIZE_EXPAND_FILL


func setup_slider_defaults():
	width_slider.min_value = 205.0
	width_slider.max_value = 335.0
	width_slider.step = 5.0

	compound_slider.min_value = 0.0
	compound_slider.max_value = 2.0
	compound_slider.step = 1.0

	pressure_slider.min_value = 24.0
	pressure_slider.max_value = 40.0
	pressure_slider.step = 0.5

	rolling_resistance_slider.min_value = -1.0
	rolling_resistance_slider.max_value = 1.0
	rolling_resistance_slider.step = 0.05

	if GameState.has_saved_tire_setup:
		width_slider.value = GameState.saved_tire_width_mm
		compound_slider.value = GameState.saved_tire_compound_index
		pressure_slider.value = GameState.saved_tire_pressure_psi
		rolling_resistance_slider.value = GameState.saved_tire_rolling_resistance_bias
	else:
		width_slider.value = 245.0
		compound_slider.value = 1.0
		pressure_slider.value = 32.0
		rolling_resistance_slider.value = 0.0


func connect_sliders():
	if not width_slider.value_changed.is_connected(_on_tires_changed):
		width_slider.value_changed.connect(_on_tires_changed)

	if not compound_slider.value_changed.is_connected(_on_tires_changed):
		compound_slider.value_changed.connect(_on_tires_changed)

	if not pressure_slider.value_changed.is_connected(_on_tires_changed):
		pressure_slider.value_changed.connect(_on_tires_changed)

	if not rolling_resistance_slider.value_changed.is_connected(_on_tires_changed):
		rolling_resistance_slider.value_changed.connect(_on_tires_changed)


func _on_tires_changed(_value):
	if not is_initializing:
		GameState.save_tire_setup(
			width_slider.value,
			int(round(compound_slider.value)),
			pressure_slider.value,
			rolling_resistance_slider.value
		)

	apply_current_setup_to_car()
	update_display()


func apply_current_setup_to_car():
	if car_design == null:
		car_design = GameState.get_selected_car()

	if car_design == null:
		return

	if car_design.tires != null and car_design.tires.has_method("apply_setup"):
		car_design.tires.apply_setup(
			width_slider.value,
			int(round(compound_slider.value)),
			pressure_slider.value,
			rolling_resistance_slider.value
		)

	if car_builder != null:
		if car_builder.has_method("update_tire_width_from_mm"):
			car_builder.update_tire_width_from_mm(width_slider.value)
		elif car_builder.has_method("update_tire_width"):
			car_builder.update_tire_width(width_slider.value)
		elif car_builder.has_method("update_tires_visual"):
			car_builder.update_tires_visual(width_slider.value)

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		car_design.apply_wind_tunnel_result(GameState.saved_wind_tunnel_result)
	else:
		car_design.calculate_stats()


func update_display():
	if width_label == null:
		return

	var compound_name = get_compound_display_name(int(round(compound_slider.value)))

	width_label.text = "Tire Width: " + str(snapped(width_slider.value, 1.0)) + " mm"
	compound_label.text = "Compound: " + compound_name
	pressure_label.text = "Pressure: " + str(snapped(pressure_slider.value, 0.1)) + " psi"
	rolling_resistance_label.text = "Rolling Resistance Bias: " + str(snapped(rolling_resistance_slider.value, 0.05))

	var top_speed_kmh := 0.0
	var grip := 0.0
	var turn_speed := 0.0
	var friction := 0.0
	var tire_mass := 0.0
	var tire_grip_multiplier := 0.0
	var rolling_resistance_multiplier := 0.0
	var total_mass := 0.0

	if car_design != null:
		top_speed_kmh = (car_design.top_speed / 10.0) * 3.6
		grip = car_design.grip
		turn_speed = car_design.turn_speed
		friction = car_design.friction
		total_mass = car_design.total_mass_kg

		if car_design.tires != null:
			tire_mass = car_design.tires.get_mass_kg()
			tire_grip_multiplier = car_design.tires.get_grip_multiplier()
			rolling_resistance_multiplier = car_design.tires.get_rolling_resistance_multiplier()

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
		+ "Tire Mass: " + str(snapped(tire_mass, 0.1)) + " kg\n\n"

		+ "TIRE MODEL\n"
		+ "-------------------------\n"
		+ "Grip Multiplier: " + str(snapped(tire_grip_multiplier, 0.01)) + "\n"
		+ "Rolling Resistance Multiplier: " + str(snapped(rolling_resistance_multiplier, 0.01)) + "\n\n"

		+ "ENGINEERING TRADEOFF\n"
		+ "-------------------------\n"
		+ "Wider and softer tires increase grip but add mass and rolling resistance.\n\n"
		+ "Narrower and harder tires reduce resistance but lose cornering performance.\n\n"
		+ "Pressure affects contact patch efficiency. 32 psi is the current ideal."
	)


func get_setup_type_text() -> String:
	var width = width_slider.value
	var compound_value = int(round(compound_slider.value))
	var resistance = rolling_resistance_slider.value

	if width >= 295.0 and compound_value == 2:
		return "Setup Type: Maximum Grip / Slick Tire Build"

	if width <= 225.0 and compound_value == 0:
		return "Setup Type: Low Resistance / Efficiency Build"

	if resistance > 0.4:
		return "Setup Type: High Resistance Experimental Build"

	if resistance < -0.4:
		return "Setup Type: Low Drag Tire Build"

	return "Setup Type: Balanced Tire Setup"


func get_compound_display_name(index: int) -> String:
	if index <= 0:
		return "Eco / Hard"

	if index == 1:
		return "Sport"

	return "Slick / Soft"


func make_label(label: Label, font_size: int, is_header: bool):
	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	if is_header:
		label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	else:
		label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 1.0))


func setup_slider_visuals(slider: HSlider):
	slider.custom_minimum_size = Vector2(600, 30)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
