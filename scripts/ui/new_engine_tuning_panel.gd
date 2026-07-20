class_name EngineTuningPanel
extends PanelContainer

var car_design: CarDesign = null
var is_initializing := false

var title_label: Label = null

var displacement_label: Label = null
var cylinder_label: Label = null
var aspiration_label: Label = null
var compression_label: Label = null
var redline_label: Label = null
var cooling_label: Label = null
var reliability_label: Label = null
var stats_label: Label = null

var displacement_slider: HSlider = null
var cylinder_slider: HSlider = null
var aspiration_slider: HSlider = null
var compression_slider: HSlider = null
var redline_slider: HSlider = null
var cooling_slider: HSlider = null
var reliability_slider: HSlider = null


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

	name = "EngineTuningPanel"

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
	margin.name = "EngineMargin"
	add_child(margin)

	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)

	var vbox = VBoxContainer.new()
	vbox.name = "EngineVBox"
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)

	title_label = Label.new()
	title_label.text = "ENGINE TUNING"
	vbox.add_child(title_label)
	make_label(title_label, 24, true)

	displacement_label = Label.new()
	vbox.add_child(displacement_label)
	make_label(displacement_label, 18, false)

	displacement_slider = HSlider.new()
	vbox.add_child(displacement_slider)
	setup_slider_visuals(displacement_slider)

	cylinder_label = Label.new()
	vbox.add_child(cylinder_label)
	make_label(cylinder_label, 18, false)

	cylinder_slider = HSlider.new()
	vbox.add_child(cylinder_slider)
	setup_slider_visuals(cylinder_slider)

	aspiration_label = Label.new()
	vbox.add_child(aspiration_label)
	make_label(aspiration_label, 18, false)

	aspiration_slider = HSlider.new()
	vbox.add_child(aspiration_slider)
	setup_slider_visuals(aspiration_slider)

	compression_label = Label.new()
	vbox.add_child(compression_label)
	make_label(compression_label, 18, false)

	compression_slider = HSlider.new()
	vbox.add_child(compression_slider)
	setup_slider_visuals(compression_slider)

	redline_label = Label.new()
	vbox.add_child(redline_label)
	make_label(redline_label, 18, false)

	redline_slider = HSlider.new()
	vbox.add_child(redline_slider)
	setup_slider_visuals(redline_slider)

	cooling_label = Label.new()
	vbox.add_child(cooling_label)
	make_label(cooling_label, 18, false)

	cooling_slider = HSlider.new()
	vbox.add_child(cooling_slider)
	setup_slider_visuals(cooling_slider)

	reliability_label = Label.new()
	vbox.add_child(reliability_label)
	make_label(reliability_label, 18, false)

	reliability_slider = HSlider.new()
	vbox.add_child(reliability_slider)
	setup_slider_visuals(reliability_slider)

	stats_label = Label.new()
	vbox.add_child(stats_label)
	make_label(stats_label, 18, false)
	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_label.size_flags_vertical = Control.SIZE_EXPAND_FILL


func setup_slider_defaults():
	displacement_slider.min_value = 1.2
	displacement_slider.max_value = 6.5
	displacement_slider.step = 0.1

	cylinder_slider.min_value = 4
	cylinder_slider.max_value = 12
	cylinder_slider.step = 2

	aspiration_slider.min_value = 0
	aspiration_slider.max_value = 2
	aspiration_slider.step = 1

	compression_slider.min_value = 8.5
	compression_slider.max_value = 14.0
	compression_slider.step = 0.1

	redline_slider.min_value = 5500.0
	redline_slider.max_value = 9500.0
	redline_slider.step = 100.0

	cooling_slider.min_value = 0.75
	cooling_slider.max_value = 1.35
	cooling_slider.step = 0.05

	reliability_slider.min_value = -1.0
	reliability_slider.max_value = 1.0
	reliability_slider.step = 0.05

	if GameState.has_saved_engine_setup:
		displacement_slider.value = GameState.saved_engine_displacement_l
		cylinder_slider.value = GameState.saved_engine_cylinder_count
		aspiration_slider.value = GameState.saved_engine_aspiration_index
		compression_slider.value = GameState.saved_engine_compression_ratio
		redline_slider.value = GameState.saved_engine_redline_rpm
		cooling_slider.value = GameState.saved_engine_cooling_efficiency
		reliability_slider.value = GameState.saved_engine_reliability_bias
	else:
		displacement_slider.value = 2.0
		cylinder_slider.value = 4
		aspiration_slider.value = 0
		compression_slider.value = 10.5
		redline_slider.value = 7000.0
		cooling_slider.value = 1.0
		reliability_slider.value = 0.0


func connect_sliders():
	displacement_slider.value_changed.connect(_on_engine_changed)
	cylinder_slider.value_changed.connect(_on_engine_changed)
	aspiration_slider.value_changed.connect(_on_engine_changed)
	compression_slider.value_changed.connect(_on_engine_changed)
	redline_slider.value_changed.connect(_on_engine_changed)
	cooling_slider.value_changed.connect(_on_engine_changed)
	reliability_slider.value_changed.connect(_on_engine_changed)


func _on_engine_changed(_value):
	if not is_initializing:
		GameState.save_engine_setup(
			displacement_slider.value,
			int(cylinder_slider.value),
			int(aspiration_slider.value),
			compression_slider.value,
			redline_slider.value,
			cooling_slider.value,
			reliability_slider.value
		)

	apply_current_setup_to_car()
	update_display()


func apply_current_setup_to_car():
	if car_design == null:
		car_design = GameState.get_selected_car()

	if car_design == null:
		return

	if car_design.engine != null and car_design.engine.has_method("apply_setup"):
		car_design.engine.apply_setup(
			displacement_slider.value,
			int(cylinder_slider.value),
			int(aspiration_slider.value),
			compression_slider.value,
			redline_slider.value,
			cooling_slider.value,
			reliability_slider.value
		)

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		car_design.apply_wind_tunnel_result(GameState.saved_wind_tunnel_result)
	else:
		car_design.calculate_stats()


func update_display():
	if car_design == null:
		return

	displacement_label.text = "Displacement: " + str(snapped(displacement_slider.value, 0.1)) + " L"
	cylinder_label.text = "Cylinders: " + str(int(cylinder_slider.value))
	aspiration_label.text = "Aspiration: " + get_aspiration_display_name(int(aspiration_slider.value))
	compression_label.text = "Compression Ratio: " + str(snapped(compression_slider.value, 0.1)) + ":1"
	redline_label.text = "Redline: " + str(snapped(redline_slider.value, 100.0)) + " rpm"
	cooling_label.text = "Cooling Efficiency: " + str(snapped(cooling_slider.value, 0.01))
	reliability_label.text = "Reliability Bias: " + str(snapped(reliability_slider.value, 0.05))

	var top_speed_kmh := 0.0
	var acceleration := 0.0
	var grip := 0.0
	var total_mass := 0.0

	var horsepower := 0.0
	var torque_nm := 0.0
	var engine_mass := 0.0
	var heat_load := 0.0
	var reliability_score := 0.0
	var response_multiplier := 0.0

	if car_design != null:
		top_speed_kmh = (car_design.top_speed / 10.0) * 3.6
		acceleration = car_design.acceleration
		grip = car_design.grip
		total_mass = car_design.total_mass_kg

		if car_design.engine != null:
			horsepower = car_design.engine.horsepower
			torque_nm = car_design.engine.torque_nm
			engine_mass = car_design.engine.weight_kg
			heat_load = car_design.engine.heat_load
			reliability_score = car_design.engine.reliability_score
			response_multiplier = car_design.engine.get_engine_response_multiplier()

	stats_label.text = (
		"\nCURRENT SETUP\n"
		+ "-------------------------\n"
		+ get_setup_type_text() + "\n\n"

		+ "ENGINE MODEL\n"
		+ "-------------------------\n"
		+ "Horsepower: " + str(snapped(horsepower, 1.0)) + " hp\n"
		+ "Torque: " + str(snapped(torque_nm, 1.0)) + " Nm\n"
		+ "Engine Mass: " + str(snapped(engine_mass, 0.1)) + " kg\n"
		+ "Heat Load: " + str(snapped(heat_load, 0.01)) + "\n"
		+ "Reliability Score: " + str(snapped(reliability_score, 0.01)) + "\n"
		+ "Response Multiplier: " + str(snapped(response_multiplier, 0.01)) + "\n\n"

		+ "PREDICTED CAR PERFORMANCE\n"
		+ "-------------------------\n"
		+ "Race Top Speed: " + str(snapped(top_speed_kmh, 0.1)) + " km/h\n"
		+ "Acceleration Stat: " + str(snapped(acceleration, 0.1)) + "\n"
		+ "Race Grip: " + str(snapped(grip, 0.01)) + "\n"
		+ "Total Mass: " + str(snapped(total_mass, 0.1)) + " kg\n\n"

		+ "ENGINEERING TRADEOFF\n"
		+ "-------------------------\n"
		+ "More displacement, compression, boost, and redline increase power.\n\n"
		+ "Turbo and supercharged setups add power but also heat and mass.\n\n"
		+ "Cooling improves reliability but adds mass."
	)


func get_setup_type_text() -> String:
	var displacement = displacement_slider.value
	var aspiration_index = int(aspiration_slider.value)
	var redline = redline_slider.value
	var compression = compression_slider.value

	if aspiration_index == 1 and displacement >= 3.0:
		return "Setup Type: High-Power Turbo Build"

	if aspiration_index == 2:
		return "Setup Type: Supercharged Torque Build"

	if redline >= 8500.0 and compression >= 12.5:
		return "Setup Type: High-Revving NA Build"

	if displacement >= 5.0:
		return "Setup Type: Large Displacement Power Build"

	return "Setup Type: Balanced Engine Setup"


func get_aspiration_display_name(index: int) -> String:
	if index <= 0:
		return "Naturally Aspirated"

	if index == 1:
		return "Turbocharged"

	return "Supercharged"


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
