extends Control

var history_panel: PanelContainer = null
var history_label: Label = null

var back_main_menu_button: Button = null
var back_garage_button: Button = null
var clear_history_button: Button = null

var subtitle_label: Label = null
var test_button_box: HBoxContainer = null

var selected_history_index := -1
var test_buttons: Array[Button] = []


func _ready():
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = get_viewport_rect().size

	build_ui()
	populate_history()


func build_ui():
	for child in get_children():
		child.queue_free()

	var viewport_size = get_viewport_rect().size
	size = viewport_size

	var background = ColorRect.new()
	background.name = "Background"
	add_child(background)
	background.position = Vector2.ZERO
	background.size = viewport_size
	background.color = Color(0.26, 0.26, 0.26, 1.0)

	var title_label = Label.new()
	title_label.name = "TitleLabel"
	add_child(title_label)
	title_label.position = Vector2(60, 30)
	title_label.size = Vector2(viewport_size.x - 120, 45)
	title_label.text = "RACE TEST HISTORY"
	title_label.add_theme_font_size_override("font_size", 34)
	title_label.add_theme_color_override("font_color", Color.WHITE)

	subtitle_label = Label.new()
	subtitle_label.name = "SubtitleLabel"
	add_child(subtitle_label)
	subtitle_label.position = Vector2(60, 80)
	subtitle_label.size = Vector2(viewport_size.x - 120, 32)
	subtitle_label.text = "Saved race tests from this session."
	subtitle_label.add_theme_font_size_override("font_size", 17)
	subtitle_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9, 1.0))

	back_main_menu_button = Button.new()
	back_main_menu_button.name = "BackMainMenuButton"
	back_main_menu_button.text = "Back to Main Menu"
	add_child(back_main_menu_button)
	back_main_menu_button.position = Vector2(60, 125)
	back_main_menu_button.size = Vector2(190, 42)
	back_main_menu_button.pressed.connect(_on_back_main_menu_pressed)

	back_garage_button = Button.new()
	back_garage_button.name = "BackGarageButton"
	back_garage_button.text = "Back to Garage"
	add_child(back_garage_button)
	back_garage_button.position = Vector2(270, 125)
	back_garage_button.size = Vector2(170, 42)
	back_garage_button.pressed.connect(_on_back_garage_pressed)

	clear_history_button = Button.new()
	clear_history_button.name = "ClearHistoryButton"
	clear_history_button.text = "Clear History"
	add_child(clear_history_button)
	clear_history_button.position = Vector2(460, 125)
	clear_history_button.size = Vector2(150, 42)
	clear_history_button.pressed.connect(_on_clear_history_pressed)

	var test_buttons_panel = PanelContainer.new()
	test_buttons_panel.name = "TestButtonsPanel"
	add_child(test_buttons_panel)
	test_buttons_panel.position = Vector2(60, 180)
	test_buttons_panel.size = Vector2(viewport_size.x - 120, 48)
	test_buttons_panel.custom_minimum_size = test_buttons_panel.size

	var buttons_style = StyleBoxFlat.new()
	buttons_style.bg_color = Color(0.06, 0.06, 0.07, 0.95)
	buttons_style.border_color = Color(0.45, 0.45, 0.50, 1.0)
	buttons_style.set_border_width_all(1)
	buttons_style.set_corner_radius_all(8)
	buttons_style.content_margin_left = 12
	buttons_style.content_margin_top = 6
	buttons_style.content_margin_right = 12
	buttons_style.content_margin_bottom = 6
	test_buttons_panel.add_theme_stylebox_override("panel", buttons_style)

	var button_margin = MarginContainer.new()
	button_margin.name = "TestButtonsMargin"
	test_buttons_panel.add_child(button_margin)
	button_margin.add_theme_constant_override("margin_left", 8)
	button_margin.add_theme_constant_override("margin_top", 4)
	button_margin.add_theme_constant_override("margin_right", 8)
	button_margin.add_theme_constant_override("margin_bottom", 4)

	test_button_box = HBoxContainer.new()
	test_button_box.name = "TestButtonBox"
	button_margin.add_child(test_button_box)
	test_button_box.add_theme_constant_override("separation", 8)

	history_panel = PanelContainer.new()
	history_panel.name = "HistoryPanel"
	add_child(history_panel)
	history_panel.position = Vector2(60, 245)
	history_panel.size = Vector2(viewport_size.x - 120, viewport_size.y - 305)
	history_panel.custom_minimum_size = history_panel.size

	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.04, 0.04, 0.045, 1.0)
	panel_style.border_color = Color(0.78, 0.78, 0.82, 1.0)
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 24
	panel_style.content_margin_top = 20
	panel_style.content_margin_right = 24
	panel_style.content_margin_bottom = 20
	history_panel.add_theme_stylebox_override("panel", panel_style)

	var margin = MarginContainer.new()
	margin.name = "HistoryMargin"
	history_panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 16)

	var scroll = ScrollContainer.new()
	scroll.name = "HistoryScroll"
	margin.add_child(scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

	history_label = Label.new()
	history_label.name = "HistoryLabel"
	scroll.add_child(history_label)
	history_label.custom_minimum_size = Vector2(viewport_size.x - 200, 0)
	history_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	history_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	history_label.add_theme_font_size_override("font_size", 18)
	history_label.add_theme_color_override("font_color", Color.WHITE)


func populate_history():
	var history = GameState.get_race_test_history()

	if subtitle_label != null:
		subtitle_label.text = "Saved race tests from this session. Current saved tests: " + str(history.size())

	rebuild_test_buttons()

	if history_label == null:
		return

	if history.size() == 0:
		selected_history_index = -1
		history_label.text = (
			"NO RACE TESTS SAVED YET\n"
			+ "-------------------------\n"
			+ "Finish a race first, then return here without stopping the project.\n\n"
			+ "Once races are saved, this screen will show:\n"
			+ "- Body / chassis setup\n"
			+ "- Engine setup\n"
			+ "- Aero setup\n"
			+ "- Gearbox setup\n"
			+ "- Tire setup\n"
			+ "- Suspension setup\n"
			+ "- Wind tunnel coefficients\n"
			+ "- Race performance\n"
			+ "- Comparison against previous tests"
		)
		return

	if selected_history_index < 0 or selected_history_index >= history.size():
		selected_history_index = history.size() - 1

	show_selected_test()


func rebuild_test_buttons():
	if test_button_box == null:
		return

	for child in test_button_box.get_children():
		child.queue_free()

	test_buttons.clear()

	var history = GameState.get_race_test_history()

	for i in range(history.size()):
		var test_result = history[i]
		var test_number = get_value(test_result, "test_number", i + 1)

		var button = Button.new()
		button.name = "TestButton_" + str(test_number)
		button.text = "Test #" + str(test_number)
		test_button_box.add_child(button)
		button.custom_minimum_size = Vector2(105, 34)
		button.add_theme_font_size_override("font_size", 16)
		button.pressed.connect(_on_test_button_pressed.bind(i))
		test_buttons.append(button)

	update_test_button_visuals()


func update_test_button_visuals():
	var history = GameState.get_race_test_history()

	for i in range(test_buttons.size()):
		if i >= history.size():
			continue

		var button = test_buttons[i]
		var test_number = get_value(history[i], "test_number", i + 1)

		if i == selected_history_index:
			button.text = "▶ Test #" + str(test_number)
			button.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		else:
			button.text = "Test #" + str(test_number)
			button.add_theme_color_override("font_color", Color(0.86, 0.86, 0.86, 1.0))


func _on_test_button_pressed(index: int):
	selected_history_index = index
	show_selected_test()


func show_selected_test():
	var history = GameState.get_race_test_history()

	if history_label == null:
		return

	if selected_history_index < 0 or selected_history_index >= history.size():
		history_label.text = "No test selected."
		return

	update_test_button_visuals()

	var current_test = history[selected_history_index]
	var previous_test = null

	if selected_history_index > 0:
		previous_test = history[selected_history_index - 1]

	history_label.text = build_test_text(current_test, previous_test)


func build_test_text(test_result: Dictionary, previous_test) -> String:
	var text := ""

	text += "TEST #" + str(get_value(test_result, "test_number", "Unknown")) + "\n"
	text += "============================================================\n\n"

	text += "RACE PERFORMANCE\n"
	text += "-------------------------\n"
	text += "Total Time: " + format_time_value(get_float_value(test_result, "total_time", 999999.0)) + "\n"
	text += "Best Lap: " + format_time_value(get_float_value(test_result, "best_lap", 999999.0)) + "\n"
	text += "Previous Lap: " + format_time_value(get_float_value(test_result, "previous_lap", 999999.0)) + "\n"
	text += "Max Speed: " + format_saved_number(test_result, "max_speed_kmh", 0.1, " km/h") + "\n"
	text += "Average Speed: " + format_saved_number(test_result, "average_speed_kmh", 0.1, " km/h") + "\n"
	text += "Race Top Speed Model: " + format_saved_number(test_result, "race_top_speed_kmh", 0.1, " km/h") + "\n"
	text += "Race Grip Model: " + format_saved_number(test_result, "race_grip", 0.01, "") + "\n\n"

	text += "BODY / CHASSIS SETUP\n"
	text += "-------------------------\n"
	text += "Preset: " + format_saved_string(test_result, "body_preset_name") + "\n"
	text += "Base Chassis Mass: " + format_saved_number(test_result, "chassis_mass_kg", 0.1, " kg") + "\n"
	text += "Frontal Area Input: " + format_saved_number(test_result, "frontal_area_m2", 0.01, " m²") + "\n"
	text += "Base Drag Coefficient: " + format_saved_number(test_result, "base_drag_coefficient", 0.001, "") + "\n"
	text += "Stability Bias: " + format_saved_number(test_result, "body_stability_bias", 0.05, "") + "\n"
	text += "Front Weight Distribution: " + format_saved_number(test_result, "weight_distribution_front_percent", 0.1, "%") + "\n"
	text += "Chassis Stiffness: " + format_saved_number(test_result, "chassis_stiffness", 0.01, "") + "\n\n"

	text += "BODY / CHASSIS MODEL\n"
	text += "-------------------------\n"
	text += "Final Body Mass: " + format_saved_number(test_result, "body_final_mass_kg", 0.1, " kg") + "\n"
	text += "Final Frontal Area: " + format_saved_number(test_result, "body_final_frontal_area_m2", 0.01, " m²") + "\n"
	text += "Final Drag Coefficient: " + format_saved_number(test_result, "body_final_drag_coefficient", 0.001, "") + "\n"
	text += "Stability Multiplier: " + format_saved_number(test_result, "body_stability_multiplier", 0.01, "") + "\n"
	text += "Turn Response Multiplier: " + format_saved_number(test_result, "body_turn_response_multiplier", 0.01, "") + "\n\n"

	text += "ENGINE SETUP\n"
	text += "-------------------------\n"
	text += "Displacement: " + format_saved_number(test_result, "engine_displacement_l", 0.1, " L") + "\n"
	text += "Cylinders: " + format_saved_number(test_result, "engine_cylinder_count", 1.0, "") + "\n"
	text += "Aspiration: " + format_saved_string(test_result, "engine_aspiration_name") + "\n"
	text += "Compression Ratio: " + format_saved_number(test_result, "engine_compression_ratio", 0.1, ":1") + "\n"
	text += "Redline: " + format_saved_number(test_result, "engine_redline_rpm", 100.0, " rpm") + "\n"
	text += "Cooling Efficiency: " + format_saved_number(test_result, "engine_cooling_efficiency", 0.01, "") + "\n"
	text += "Reliability Bias: " + format_saved_number(test_result, "engine_reliability_bias", 0.05, "") + "\n\n"

	text += "ENGINE MODEL\n"
	text += "-------------------------\n"
	text += "Horsepower: " + format_saved_number(test_result, "engine_horsepower", 1.0, " hp") + "\n"
	text += "Torque: " + format_saved_number(test_result, "engine_torque_nm", 1.0, " Nm") + "\n"
	text += "Engine Mass: " + format_saved_number(test_result, "engine_mass_kg", 0.1, " kg") + "\n"
	text += "Heat Load: " + format_saved_number(test_result, "engine_heat_load", 0.01, "") + "\n"
	text += "Reliability Score: " + format_saved_number(test_result, "engine_reliability_score", 0.01, "") + "\n"
	text += "Response Multiplier: " + format_saved_number(test_result, "engine_response_multiplier", 0.01, "") + "\n\n"

	text += "AERO SETUP\n"
	text += "-------------------------\n"
	text += "Front Wing Width: " + format_saved_number(test_result, "front_wing_width", 0.01, " m") + "\n"
	text += "Front Wing Chord: " + format_saved_number(test_result, "front_wing_chord", 0.01, " m") + "\n"
	text += "Front Wing Angle: " + format_saved_number(test_result, "front_wing_angle", 0.1, "°") + "\n\n"
	text += "Rear Wing Width: " + format_saved_number(test_result, "rear_wing_width", 0.01, " m") + "\n"
	text += "Rear Wing Chord: " + format_saved_number(test_result, "rear_wing_chord", 0.01, " m") + "\n"
	text += "Rear Wing Angle: " + format_saved_number(test_result, "rear_wing_angle", 0.1, "°") + "\n"
	text += "Wind Tunnel Speed: " + format_saved_number(test_result, "wind_speed", 0.1, " m/s") + "\n\n"

	text += "GEARBOX SETUP\n"
	text += "-------------------------\n"
	text += "Gear Ratio: " + format_saved_number(test_result, "gear_ratio", 0.01, "") + "\n"
	text += "Acceleration Bias: " + format_saved_number(test_result, "acceleration_bias", 0.05, "") + "\n"
	text += "Top Speed Bias: " + format_saved_number(test_result, "top_speed_bias", 0.05, "") + "\n"
	text += "Shift Efficiency: " + format_saved_percent_ratio(test_result, "shift_efficiency") + "\n\n"

	text += "GEARBOX MODEL\n"
	text += "-------------------------\n"
	text += "Speed Multiplier: " + format_saved_number(test_result, "gearbox_speed_multiplier", 0.01, "") + "\n"
	text += "Acceleration Multiplier: " + format_saved_number(test_result, "gearbox_acceleration_multiplier", 0.01, "") + "\n"
	text += "Shift Quality Multiplier: " + format_saved_number(test_result, "gearbox_shift_quality_multiplier", 0.01, "") + "\n"
	text += "Gearbox Mass: " + format_saved_number(test_result, "gearbox_mass_kg", 0.1, " kg") + "\n\n"

	text += "TIRE SETUP\n"
	text += "-------------------------\n"
	text += "Tire Width: " + format_saved_number(test_result, "tire_width_mm", 1.0, " mm") + "\n"
	text += "Tire Compound: " + format_saved_string(test_result, "tire_compound_name") + "\n"
	text += "Tire Pressure: " + format_saved_number(test_result, "tire_pressure_psi", 0.1, " psi") + "\n"
	text += "Rolling Resistance Bias: " + format_saved_number(test_result, "tire_rolling_resistance_bias", 0.05, "") + "\n\n"

	text += "TIRE MODEL\n"
	text += "-------------------------\n"
	text += "Tire Grip Multiplier: " + format_saved_number(test_result, "tire_grip_multiplier", 0.01, "") + "\n"
	text += "Rolling Resistance Multiplier: " + format_saved_number(test_result, "tire_rolling_resistance_multiplier", 0.01, "") + "\n"
	text += "Tire Mass: " + format_saved_number(test_result, "tire_mass_kg", 0.1, " kg") + "\n\n"

	text += "SUSPENSION SETUP\n"
	text += "-------------------------\n"
	text += "Ride Height: " + format_saved_number(test_result, "ride_height_mm", 1.0, " mm") + "\n"
	text += "Spring Stiffness: " + format_saved_number(test_result, "spring_stiffness", 0.01, "") + "\n"
	text += "Damping: " + format_saved_number(test_result, "damping", 0.01, "") + "\n"
	text += "Camber: " + format_saved_number(test_result, "camber_deg", 0.1, "°") + "\n"
	text += "Stability Bias: " + format_saved_number(test_result, "stability_bias", 0.05, "") + "\n\n"

	text += "SUSPENSION MODEL\n"
	text += "-------------------------\n"
	text += "Handling Multiplier: " + format_saved_number(test_result, "suspension_handling_multiplier", 0.01, "") + "\n"
	text += "Grip Bonus: " + format_saved_number(test_result, "suspension_grip_bonus", 0.01, "") + "\n"
	text += "Stability Multiplier: " + format_saved_number(test_result, "suspension_stability_multiplier", 0.01, "") + "\n"
	text += "Aero Efficiency Multiplier: " + format_saved_number(test_result, "suspension_aero_efficiency_multiplier", 0.01, "") + "\n"
	text += "Suspension Mass: " + format_saved_number(test_result, "suspension_mass_kg", 0.1, " kg") + "\n\n"

	text += "WIND TUNNEL RESULT\n"
	text += "-------------------------\n"
	text += "Cd: " + format_saved_number(test_result, "cd", 0.001, "") + "\n"
	text += "C_downforce: " + format_saved_number(test_result, "c_downforce", 0.001, "") + "\n"
	text += "CdA: " + format_saved_number(test_result, "cda_m2", 0.001, " m²") + "\n"
	text += "ClA: " + format_saved_number(test_result, "cla_m2", 0.001, " m²") + "\n"
	text += "Front Aero Balance: " + format_saved_number(test_result, "front_aero_balance_percent", 0.1, "%") + "\n"
	text += "Aero Efficiency: " + format_saved_number(test_result, "aero_efficiency", 0.01, "") + "\n\n"

	text += "CAR MODEL\n"
	text += "-------------------------\n"
	text += "Total Mass: " + format_saved_number(test_result, "total_mass_kg", 0.1, " kg") + "\n\n"

	if previous_test != null:
		text += "COMPARISON VS PREVIOUS TEST\n"
		text += "-------------------------\n"
		text += build_comparison_text(test_result, previous_test)
	else:
		text += "COMPARISON VS PREVIOUS TEST\n"
		text += "-------------------------\n"
		text += "This is the first saved test.\n"

	return text


func build_comparison_text(current_test: Dictionary, previous_test: Dictionary) -> String:
	var text := ""

	text += compare_lower_is_better(current_test, previous_test, "Total Time", "total_time", 0.01, " s")
	text += compare_lower_is_better(current_test, previous_test, "Best Lap", "best_lap", 0.01, " s")
	text += compare_higher_is_better(current_test, previous_test, "Max Speed", "max_speed_kmh", 0.1, " km/h")
	text += compare_higher_is_better(current_test, previous_test, "Average Speed", "average_speed_kmh", 0.1, " km/h")
	text += compare_higher_is_better(current_test, previous_test, "Race Grip", "race_grip", 0.01, "")

	text += compare_raw_change(current_test, previous_test, "Body Preset Index", "body_preset_index", 1.0, "")
	text += compare_raw_change(current_test, previous_test, "Base Chassis Mass", "chassis_mass_kg", 0.1, " kg")
	text += compare_raw_change(current_test, previous_test, "Input Frontal Area", "frontal_area_m2", 0.01, " m²")
	text += compare_raw_change(current_test, previous_test, "Input Base Cd", "base_drag_coefficient", 0.001, "")
	text += compare_raw_change(current_test, previous_test, "Body Stability Bias", "body_stability_bias", 0.05, "")
	text += compare_raw_change(current_test, previous_test, "Weight Distribution", "weight_distribution_front_percent", 0.1, "%")
	text += compare_raw_change(current_test, previous_test, "Chassis Stiffness", "chassis_stiffness", 0.01, "")

	text += compare_lower_is_better(current_test, previous_test, "Final Body Mass", "body_final_mass_kg", 0.1, " kg")
	text += compare_lower_is_better(current_test, previous_test, "Final Frontal Area", "body_final_frontal_area_m2", 0.01, " m²")
	text += compare_lower_is_better(current_test, previous_test, "Final Body Cd", "body_final_drag_coefficient", 0.001, "")
	text += compare_higher_is_better(current_test, previous_test, "Body Stability Multiplier", "body_stability_multiplier", 0.01, "")
	text += compare_higher_is_better(current_test, previous_test, "Body Turn Response", "body_turn_response_multiplier", 0.01, "")

	text += compare_raw_change(current_test, previous_test, "Engine Displacement", "engine_displacement_l", 0.1, " L")
	text += compare_raw_change(current_test, previous_test, "Engine Cylinders", "engine_cylinder_count", 1.0, "")
	text += compare_raw_change(current_test, previous_test, "Compression Ratio", "engine_compression_ratio", 0.1, "")
	text += compare_raw_change(current_test, previous_test, "Redline", "engine_redline_rpm", 100.0, " rpm")
	text += compare_raw_change(current_test, previous_test, "Cooling Efficiency", "engine_cooling_efficiency", 0.01, "")
	text += compare_raw_change(current_test, previous_test, "Reliability Bias", "engine_reliability_bias", 0.05, "")

	text += compare_higher_is_better(current_test, previous_test, "Horsepower", "engine_horsepower", 1.0, " hp")
	text += compare_higher_is_better(current_test, previous_test, "Torque", "engine_torque_nm", 1.0, " Nm")
	text += compare_lower_is_better(current_test, previous_test, "Engine Mass", "engine_mass_kg", 0.1, " kg")
	text += compare_lower_is_better(current_test, previous_test, "Heat Load", "engine_heat_load", 0.01, "")
	text += compare_higher_is_better(current_test, previous_test, "Reliability Score", "engine_reliability_score", 0.01, "")
	text += compare_higher_is_better(current_test, previous_test, "Response Multiplier", "engine_response_multiplier", 0.01, "")

	text += compare_lower_is_better(current_test, previous_test, "CdA", "cda_m2", 0.001, " m²")
	text += compare_higher_is_better(current_test, previous_test, "ClA", "cla_m2", 0.001, " m²")

	text += compare_raw_change(current_test, previous_test, "Gear Ratio", "gear_ratio", 0.01, "")
	text += compare_raw_change(current_test, previous_test, "Acceleration Bias", "acceleration_bias", 0.05, "")
	text += compare_raw_change(current_test, previous_test, "Top Speed Bias", "top_speed_bias", 0.05, "")
	text += compare_higher_is_better(current_test, previous_test, "Shift Efficiency", "shift_efficiency", 0.01, "")
	text += compare_higher_is_better(current_test, previous_test, "Gearbox Speed Multiplier", "gearbox_speed_multiplier", 0.01, "")
	text += compare_higher_is_better(current_test, previous_test, "Gearbox Acceleration Multiplier", "gearbox_acceleration_multiplier", 0.01, "")

	text += compare_raw_change(current_test, previous_test, "Tire Width", "tire_width_mm", 1.0, " mm")
	text += compare_raw_change(current_test, previous_test, "Tire Pressure", "tire_pressure_psi", 0.1, " psi")
	text += compare_raw_change(current_test, previous_test, "Tire Rolling Resistance Bias", "tire_rolling_resistance_bias", 0.05, "")
	text += compare_higher_is_better(current_test, previous_test, "Tire Grip Multiplier", "tire_grip_multiplier", 0.01, "")
	text += compare_lower_is_better(current_test, previous_test, "Tire Rolling Resistance", "tire_rolling_resistance_multiplier", 0.01, "")
	text += compare_lower_is_better(current_test, previous_test, "Tire Mass", "tire_mass_kg", 0.1, " kg")

	text += compare_raw_change(current_test, previous_test, "Ride Height", "ride_height_mm", 1.0, " mm")
	text += compare_raw_change(current_test, previous_test, "Spring Stiffness", "spring_stiffness", 0.01, "")
	text += compare_raw_change(current_test, previous_test, "Damping", "damping", 0.01, "")
	text += compare_raw_change(current_test, previous_test, "Camber", "camber_deg", 0.1, "°")
	text += compare_raw_change(current_test, previous_test, "Stability Bias", "stability_bias", 0.05, "")
	text += compare_higher_is_better(current_test, previous_test, "Suspension Handling Multiplier", "suspension_handling_multiplier", 0.01, "")
	text += compare_higher_is_better(current_test, previous_test, "Suspension Grip Bonus", "suspension_grip_bonus", 0.01, "")
	text += compare_higher_is_better(current_test, previous_test, "Suspension Stability Multiplier", "suspension_stability_multiplier", 0.01, "")
	text += compare_higher_is_better(current_test, previous_test, "Suspension Aero Efficiency", "suspension_aero_efficiency_multiplier", 0.01, "")
	text += compare_lower_is_better(current_test, previous_test, "Suspension Mass", "suspension_mass_kg", 0.1, " kg")

	return text


func compare_lower_is_better(current_test: Dictionary, previous_test: Dictionary, label: String, key: String, snap_step: float, suffix: String) -> String:
	if is_missing_value(current_test, key) or is_missing_value(previous_test, key):
		return label + ": No comparison available for this pair.\n"

	var current_value = float(current_test[key])
	var previous_value = float(previous_test[key])
	var delta = current_value - previous_value

	if abs(delta) < 0.001:
		return label + ": No change.\n"

	if delta < 0.0:
		return label + ": Improved by " + str(snapped(abs(delta), snap_step)) + suffix + "\n"

	return label + ": Worse by " + str(snapped(abs(delta), snap_step)) + suffix + "\n"


func compare_higher_is_better(current_test: Dictionary, previous_test: Dictionary, label: String, key: String, snap_step: float, suffix: String) -> String:
	if is_missing_value(current_test, key) or is_missing_value(previous_test, key):
		return label + ": No comparison available for this pair.\n"

	var current_value = float(current_test[key])
	var previous_value = float(previous_test[key])
	var delta = current_value - previous_value

	if abs(delta) < 0.001:
		return label + ": No change.\n"

	if delta > 0.0:
		return label + ": Improved by " + str(snapped(abs(delta), snap_step)) + suffix + "\n"

	return label + ": Worse by " + str(snapped(abs(delta), snap_step)) + suffix + "\n"


func compare_raw_change(current_test: Dictionary, previous_test: Dictionary, label: String, key: String, snap_step: float, suffix: String) -> String:
	if is_missing_value(current_test, key) or is_missing_value(previous_test, key):
		return label + ": No comparison available for this pair.\n"

	var current_value = float(current_test[key])
	var previous_value = float(previous_test[key])
	var delta = current_value - previous_value

	if abs(delta) < 0.001:
		return label + ": No change.\n"

	return label + " Change: " + format_signed_number(delta, snap_step) + suffix + "\n"


func is_missing_value(dictionary: Dictionary, key: String) -> bool:
	if not dictionary.has(key):
		return true

	var value = dictionary[key]

	if value == null:
		return true

	if value is String:
		var text_value = str(value)

		if text_value == "" or text_value == "N/A" or text_value == "Not saved" or text_value == "Not saved yet":
			return true

		return false

	if typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT:
		var f = float(value)

		if is_equal_approx(f, -999.0):
			return true

		if is_equal_approx(f, -1.0):
			if key == "acceleration_bias":
				return false

			if key == "top_speed_bias":
				return false

			if key == "front_wing_angle":
				return false

			if key == "rear_wing_angle":
				return false

			if key == "tire_rolling_resistance_bias":
				return false

			if key == "camber_deg":
				return false

			if key == "stability_bias":
				return false

			if key == "suspension_grip_bonus":
				return false

			if key == "engine_reliability_bias":
				return false

			if key == "body_stability_bias":
				return false

			return true

	return false


func get_value(dictionary: Dictionary, key: String, fallback):
	if dictionary.has(key):
		return dictionary[key]

	return fallback


func get_float_value(dictionary: Dictionary, key: String, fallback: float) -> float:
	if dictionary.has(key):
		return float(dictionary[key])

	return fallback


func format_saved_number(dictionary: Dictionary, key: String, snap_step: float, suffix: String) -> String:
	if is_missing_value(dictionary, key):
		return "Not saved yet"

	return str(snapped(float(dictionary[key]), snap_step)) + suffix


func format_saved_string(dictionary: Dictionary, key: String) -> String:
	if is_missing_value(dictionary, key):
		return "Not saved yet"

	return str(dictionary[key])


func format_saved_percent_ratio(dictionary: Dictionary, key: String) -> String:
	if is_missing_value(dictionary, key):
		return "Not saved yet"

	return str(snapped(float(dictionary[key]) * 100.0, 0.1)) + "%"


func format_time_value(time_value: float) -> String:
	if time_value >= 999998.0:
		return "--.--"

	var minutes = int(time_value) / 60
	var seconds = fmod(time_value, 60.0)

	return "%02d:%05.2f" % [minutes, seconds]


func format_signed_number(value: float, snap_step: float = 0.01) -> String:
	var snapped_value = snapped(value, snap_step)

	if snapped_value > 0.0:
		return "+" + str(snapped_value)

	return str(snapped_value)


func _on_back_main_menu_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")


func _on_back_garage_pressed():
	get_tree().change_scene_to_file("res://scenes/garage/garage.tscn")


func _on_clear_history_pressed():
	GameState.clear_race_test_history()
	selected_history_index = -1
	populate_history()
