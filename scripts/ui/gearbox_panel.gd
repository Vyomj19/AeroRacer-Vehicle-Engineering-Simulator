class_name GearboxPanel
extends PanelContainer

var car_design: CarDesign = null
var is_initializing := false

var title_label: Label = null
var gear_ratio_label: Label = null
var acceleration_bias_label: Label = null
var top_speed_bias_label: Label = null
var shift_efficiency_label: Label = null
var stats_label: Label = null

var gear_ratio_slider: HSlider = null
var acceleration_bias_slider: HSlider = null
var top_speed_bias_slider: HSlider = null
var shift_efficiency_slider: HSlider = null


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

	name = "GearboxPanel"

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
	margin.name = "GearboxMargin"
	add_child(margin)

	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)

	var vbox = VBoxContainer.new()
	vbox.name = "GearboxVBox"
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 12)

	title_label = Label.new()
	title_label.name = "GearboxTitleLabel"
	title_label.text = "GEARBOX TUNING"
	vbox.add_child(title_label)
	make_label(title_label, 24, true)

	gear_ratio_label = Label.new()
	gear_ratio_label.name = "GearRatioLabel"
	vbox.add_child(gear_ratio_label)
	make_label(gear_ratio_label, 18, false)

	gear_ratio_slider = HSlider.new()
	gear_ratio_slider.name = "GearRatioSlider"
	vbox.add_child(gear_ratio_slider)
	setup_slider_visuals(gear_ratio_slider)

	acceleration_bias_label = Label.new()
	acceleration_bias_label.name = "AccelerationBiasLabel"
	vbox.add_child(acceleration_bias_label)
	make_label(acceleration_bias_label, 18, false)

	acceleration_bias_slider = HSlider.new()
	acceleration_bias_slider.name = "AccelerationBiasSlider"
	vbox.add_child(acceleration_bias_slider)
	setup_slider_visuals(acceleration_bias_slider)

	top_speed_bias_label = Label.new()
	top_speed_bias_label.name = "TopSpeedBiasLabel"
	vbox.add_child(top_speed_bias_label)
	make_label(top_speed_bias_label, 18, false)

	top_speed_bias_slider = HSlider.new()
	top_speed_bias_slider.name = "TopSpeedBiasSlider"
	vbox.add_child(top_speed_bias_slider)
	setup_slider_visuals(top_speed_bias_slider)

	shift_efficiency_label = Label.new()
	shift_efficiency_label.name = "ShiftEfficiencyLabel"
	vbox.add_child(shift_efficiency_label)
	make_label(shift_efficiency_label, 18, false)

	shift_efficiency_slider = HSlider.new()
	shift_efficiency_slider.name = "ShiftEfficiencySlider"
	vbox.add_child(shift_efficiency_slider)
	setup_slider_visuals(shift_efficiency_slider)

	stats_label = Label.new()
	stats_label.name = "GearboxStatsLabel"
	vbox.add_child(stats_label)
	make_label(stats_label, 18, false)

	stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_label.size_flags_vertical = Control.SIZE_EXPAND_FILL


func setup_slider_defaults():
	gear_ratio_slider.min_value = 0.75
	gear_ratio_slider.max_value = 1.25
	gear_ratio_slider.step = 0.01

	acceleration_bias_slider.min_value = -1.0
	acceleration_bias_slider.max_value = 1.0
	acceleration_bias_slider.step = 0.05

	top_speed_bias_slider.min_value = -1.0
	top_speed_bias_slider.max_value = 1.0
	top_speed_bias_slider.step = 0.05

	shift_efficiency_slider.min_value = 0.75
	shift_efficiency_slider.max_value = 1.0
	shift_efficiency_slider.step = 0.01

	if GameState.has_saved_gearbox_setup:
		gear_ratio_slider.value = GameState.saved_gear_ratio
		acceleration_bias_slider.value = GameState.saved_acceleration_bias
		top_speed_bias_slider.value = GameState.saved_top_speed_bias
		shift_efficiency_slider.value = GameState.saved_shift_efficiency
	else:
		gear_ratio_slider.value = 1.0
		acceleration_bias_slider.value = 0.0
		top_speed_bias_slider.value = 0.0
		shift_efficiency_slider.value = 0.92


func connect_sliders():
	if not gear_ratio_slider.value_changed.is_connected(_on_gearbox_changed):
		gear_ratio_slider.value_changed.connect(_on_gearbox_changed)

	if not acceleration_bias_slider.value_changed.is_connected(_on_gearbox_changed):
		acceleration_bias_slider.value_changed.connect(_on_gearbox_changed)

	if not top_speed_bias_slider.value_changed.is_connected(_on_gearbox_changed):
		top_speed_bias_slider.value_changed.connect(_on_gearbox_changed)

	if not shift_efficiency_slider.value_changed.is_connected(_on_gearbox_changed):
		shift_efficiency_slider.value_changed.connect(_on_gearbox_changed)


func _on_gearbox_changed(_value):
	if not is_initializing:
		GameState.save_gearbox_setup(
			gear_ratio_slider.value,
			acceleration_bias_slider.value,
			top_speed_bias_slider.value,
			shift_efficiency_slider.value
		)

	apply_current_setup_to_car()
	update_display()


func apply_current_setup_to_car():
	if car_design == null:
		car_design = GameState.get_selected_car()

	if car_design == null:
		return

	if car_design.gearbox != null and car_design.gearbox.has_method("apply_setup"):
		car_design.gearbox.apply_setup(
			gear_ratio_slider.value,
			acceleration_bias_slider.value,
			top_speed_bias_slider.value,
			shift_efficiency_slider.value
		)

	if GameState.saved_aero_test_valid and GameState.saved_wind_tunnel_result != null:
		car_design.apply_wind_tunnel_result(GameState.saved_wind_tunnel_result)
	else:
		car_design.calculate_stats()


func update_display():
	if gear_ratio_label == null:
		return

	gear_ratio_label.text = "Gear Ratio: " + str(snapped(gear_ratio_slider.value, 0.01))
	acceleration_bias_label.text = "Acceleration Bias: " + str(snapped(acceleration_bias_slider.value, 0.05))
	top_speed_bias_label.text = "Top Speed Bias: " + str(snapped(top_speed_bias_slider.value, 0.05))
	shift_efficiency_label.text = "Shift Efficiency: " + str(snapped(shift_efficiency_slider.value * 100.0, 0.1)) + "%"

	var setup_type = get_setup_type_text()

	var top_speed_kmh := 0.0
	var acceleration_stat := 0.0
	var total_mass := 0.0
	var gearbox_mass := 0.0
	var speed_multiplier := 1.0
	var acceleration_multiplier := 1.0
	var shift_quality_multiplier := 1.0

	if car_design != null:
		top_speed_kmh = (car_design.top_speed / 10.0) * 3.6
		acceleration_stat = car_design.acceleration
		total_mass = car_design.total_mass_kg

		if car_design.gearbox != null:
			gearbox_mass = car_design.gearbox.get_mass_kg()
			speed_multiplier = car_design.gearbox.get_speed_multiplier()
			acceleration_multiplier = car_design.gearbox.get_acceleration_multiplier()
			shift_quality_multiplier = car_design.gearbox.get_shift_quality_multiplier()

	stats_label.text = (
		"\nCURRENT SETUP\n"
		+ "-------------------------\n"
		+ setup_type + "\n\n"

		+ "PREDICTED PERFORMANCE\n"
		+ "-------------------------\n"
		+ "Top Speed: " + str(snapped(top_speed_kmh, 0.1)) + " km/h\n"
		+ "Acceleration Stat: " + str(snapped(acceleration_stat, 0.1)) + "\n"
		+ "Total Mass: " + str(snapped(total_mass, 0.1)) + " kg\n"
		+ "Gearbox Mass: " + str(snapped(gearbox_mass, 0.1)) + " kg\n\n"

		+ "GEARBOX MULTIPLIERS\n"
		+ "-------------------------\n"
		+ "Speed Multiplier: " + str(snapped(speed_multiplier, 0.01)) + "\n"
		+ "Acceleration Multiplier: " + str(snapped(acceleration_multiplier, 0.01)) + "\n"
		+ "Shift Quality Multiplier: " + str(snapped(shift_quality_multiplier, 0.01)) + "\n\n"

		+ "ENGINEERING TRADEOFF\n"
		+ "-------------------------\n"
		+ "Shorter gearing improves acceleration but lowers top speed.\n\n"
		+ "Longer gearing improves top speed but weakens launch and corner exit.\n\n"
		+ "Shift efficiency controls how much engine power reaches the wheels."
	)


func get_setup_type_text() -> String:
	var ratio = gear_ratio_slider.value
	var accel = acceleration_bias_slider.value
	var speed = top_speed_bias_slider.value

	if ratio > 1.1 and accel > 0.25:
		return "Setup Type: Short Gear / Acceleration Build"

	if ratio < 0.9 and speed > 0.25:
		return "Setup Type: Long Gear / Top Speed Build"

	if accel > 0.2 and speed > 0.2:
		return "Setup Type: Aggressive Hybrid Build"

	if accel < -0.2 and speed < -0.2:
		return "Setup Type: Conservative Efficiency Build"

	return "Setup Type: Balanced Gearbox"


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
