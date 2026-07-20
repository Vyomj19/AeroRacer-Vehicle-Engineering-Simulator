extends Control

@onready var aero_title_label = $AeroTitleLabel

@onready var width_label = $RearWingWidthLabel
@onready var chord_label = $RearWingChordLabel
@onready var angle_label = $RearWingAngleLabel
@onready var wind_speed_label = $WindSpeedLabel

@onready var width_slider = $RearWingWidthSlider
@onready var chord_slider = $RearWingChordSlider
@onready var angle_slider = $RearWingAngleSlider
@onready var wind_speed_slider = $WindSpeedSlider

@onready var run_wind_tunnel_button = $RunWindTunnelButton

@onready var stats_label = $AeroStatsLabel
@onready var wind_tunnel_results_label = $WindTunnelResultsLabel

var car_builder
var car_design: CarDesign
var latest_wind_tunnel_result: WindTunnelResult = null
var is_initializing := false

var front_width_label: Label = null
var front_chord_label: Label = null
var front_angle_label: Label = null

var front_width_slider: HSlider = null
var front_chord_slider: HSlider = null
var front_angle_slider: HSlider = null

var view_report_button: Button = null
var report_popup: AcceptDialog = null
var report_label: Label = null

var latest_report_text := ""


func setup(builder_ref, design_ref):
	is_initializing = true

	car_builder = builder_ref
	car_design = design_ref

	setup_static_text()
	setup_front_wing_controls()
	setup_report_popup()
	setup_view_report_button()
	setup_slider_defaults()
	setup_readability()

	width_slider.value_changed.connect(_on_aero_changed)
	chord_slider.value_changed.connect(_on_aero_changed)
	angle_slider.value_changed.connect(_on_aero_changed)
	wind_speed_slider.value_changed.connect(_on_wind_speed_changed)

	front_width_slider.value_changed.connect(_on_aero_changed)
	front_chord_slider.value_changed.connect(_on_aero_changed)
	front_angle_slider.value_changed.connect(_on_aero_changed)

	run_wind_tunnel_button.pressed.connect(_on_run_wind_tunnel_pressed)
	view_report_button.pressed.connect(_on_view_report_pressed)

	_on_aero_changed(0.0)

	is_initializing = false


func setup_static_text():
	aero_title_label.text = "AERODYNAMICS"

	width_label.text = "Rear Wing Width"
	chord_label.text = "Rear Wing Chord"
	angle_label.text = "Rear Wing Angle"
	wind_speed_label.text = "Wind Speed"

	run_wind_tunnel_button.text = "Run Wind Tunnel"

	stats_label.text = "Adjust aero settings, then run wind tunnel."
	wind_tunnel_results_label.text = "No wind tunnel test run yet."


func setup_front_wing_controls():
	var parent = width_label.get_parent()



	front_width_label = Label.new()
	front_width_label.name = "FrontWingWidthLabel"
	front_width_label.text = "Front Wing Width"
	parent.add_child(front_width_label)

	front_width_slider = HSlider.new()
	front_width_slider.name = "FrontWingWidthSlider"
	parent.add_child(front_width_slider)

	front_chord_label = Label.new()
	front_chord_label.name = "FrontWingChordLabel"
	front_chord_label.text = "Front Wing Chord"
	parent.add_child(front_chord_label)

	front_chord_slider = HSlider.new()
	front_chord_slider.name = "FrontWingChordSlider"
	parent.add_child(front_chord_slider)

	front_angle_label = Label.new()
	front_angle_label.name = "FrontWingAngleLabel"
	front_angle_label.text = "Front Wing Angle"
	parent.add_child(front_angle_label)

	front_angle_slider = HSlider.new()
	front_angle_slider.name = "FrontWingAngleSlider"
	parent.add_child(front_angle_slider)

	parent.move_child(front_width_label, aero_title_label.get_index() + 1)
	parent.move_child(front_width_slider, front_width_label.get_index() + 1)
	parent.move_child(front_chord_label, front_width_slider.get_index() + 1)
	parent.move_child(front_chord_slider, front_chord_label.get_index() + 1)
	parent.move_child(front_angle_label, front_chord_slider.get_index() + 1)
	parent.move_child(front_angle_slider, front_angle_label.get_index() + 1)


func setup_view_report_button():
	var parent = wind_tunnel_results_label.get_parent()



	view_report_button = Button.new()
	view_report_button.name = "ViewWindTunnelReportButton"
	view_report_button.text = "View Wind Tunnel Report"
	parent.add_child(view_report_button)

	view_report_button.custom_minimum_size = Vector2(600, 38)
	view_report_button.add_theme_font_size_override("font_size", 18)
	view_report_button.disabled = true

	parent.move_child(view_report_button, wind_tunnel_results_label.get_index() + 1)


func setup_report_popup():
	report_popup = AcceptDialog.new()
	report_popup.name = "WindTunnelReportPopup"
	report_popup.title = "Wind Tunnel Report"
	add_child(report_popup)

	report_popup.min_size = Vector2i(950, 720)
	report_popup.unresizable = false

	var content_panel = PanelContainer.new()
	content_panel.name = "PopupContentPanel"
	report_popup.add_child(content_panel)

	content_panel.custom_minimum_size = Vector2(900, 620)
	content_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.08, 0.08, 0.09, 1.0)
	panel_style.border_color = Color(0.35, 0.35, 0.42, 1.0)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 18
	panel_style.content_margin_top = 18
	panel_style.content_margin_right = 18
	panel_style.content_margin_bottom = 18
	content_panel.add_theme_stylebox_override("panel", panel_style)

	var margin = MarginContainer.new()
	margin.name = "PopupMargin"
	content_panel.add_child(margin)

	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 14)

	var scroll = ScrollContainer.new()
	scroll.name = "PopupScroll"
	margin.add_child(scroll)

	scroll.custom_minimum_size = Vector2(840, 560)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

	report_label = Label.new()
	report_label.name = "PopupReportLabel"
	scroll.add_child(report_label)

	report_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	report_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	report_label.add_theme_font_size_override("font_size", 22)
	report_label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.96, 1.0))
	report_label.text = "No wind tunnel report available yet."


func setup_readability():
	var labels = [
		aero_title_label,
		width_label,
		chord_label,
		angle_label,
		wind_speed_label,
		stats_label,
		wind_tunnel_results_label,
		front_width_label,
		front_chord_label,
		front_angle_label
	]

	for label in labels:
		if label == null:
			continue

		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 1.0))
		label.add_theme_font_size_override("font_size", 17)

	aero_title_label.add_theme_font_size_override("font_size", 22)
	aero_title_label.add_theme_color_override("font_color", Color.WHITE)

	width_label.add_theme_font_size_override("font_size", 18)
	chord_label.add_theme_font_size_override("font_size", 18)
	angle_label.add_theme_font_size_override("font_size", 18)
	wind_speed_label.add_theme_font_size_override("font_size", 18)

	if front_width_label != null:
		front_width_label.add_theme_font_size_override("font_size", 18)
	if front_chord_label != null:
		front_chord_label.add_theme_font_size_override("font_size", 18)
	if front_angle_label != null:
		front_angle_label.add_theme_font_size_override("font_size", 18)

	stats_label.add_theme_font_size_override("font_size", 17)
	wind_tunnel_results_label.add_theme_font_size_override("font_size", 16)

	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	stats_label.custom_minimum_size.x = 600
	wind_tunnel_results_label.custom_minimum_size.x = 600

	width_slider.custom_minimum_size = Vector2(600, 28)
	chord_slider.custom_minimum_size = Vector2(600, 28)
	angle_slider.custom_minimum_size = Vector2(600, 28)
	wind_speed_slider.custom_minimum_size = Vector2(600, 28)

	if front_width_slider != null:
		front_width_slider.custom_minimum_size = Vector2(600, 28)
	if front_chord_slider != null:
		front_chord_slider.custom_minimum_size = Vector2(600, 28)
	if front_angle_slider != null:
		front_angle_slider.custom_minimum_size = Vector2(600, 28)

	run_wind_tunnel_button.add_theme_font_size_override("font_size", 18)
	run_wind_tunnel_button.custom_minimum_size = Vector2(600, 38)


func setup_slider_defaults():
	front_width_slider.min_value = 1.2
	front_width_slider.max_value = 2.4
	front_width_slider.step = 0.05

	front_chord_slider.min_value = 0.15
	front_chord_slider.max_value = 0.7
	front_chord_slider.step = 0.01

	front_angle_slider.min_value = -18.0
	front_angle_slider.max_value = 18.0
	front_angle_slider.step = 0.5

	width_slider.min_value = 1.2
	width_slider.max_value = 2.4
	width_slider.step = 0.05

	chord_slider.min_value = 0.15
	chord_slider.max_value = 0.7
	chord_slider.step = 0.01

	angle_slider.min_value = -18.0
	angle_slider.max_value = 18.0
	angle_slider.step = 0.5

	wind_speed_slider.min_value = 10.0
	wind_speed_slider.max_value = 80.0
	wind_speed_slider.step = 1.0

	if GameState.has_saved_aero_geometry:
		front_width_slider.value = GameState.saved_front_wing_width
		front_chord_slider.value = GameState.saved_front_wing_chord
		front_angle_slider.value = GameState.saved_front_wing_angle

		width_slider.value = GameState.saved_rear_wing_width
		chord_slider.value = GameState.saved_rear_wing_chord
		angle_slider.value = GameState.saved_rear_wing_angle

		wind_speed_slider.value = GameState.saved_wind_speed
	else:
		front_width_slider.value = 2.15
		front_chord_slider.value = 0.38
		front_angle_slider.value = 6.0

		if car_builder != null:
			width_slider.value = car_builder.rear_wing_width
			chord_slider.value = car_builder.rear_wing_chord
			angle_slider.value = car_builder.rear_wing_angle_deg
		else:
			width_slider.value = 1.85
			chord_slider.value = 0.34
			angle_slider.value = 8.0

		wind_speed_slider.value = 40.0

	apply_geometry_to_car_builder()


func apply_geometry_to_car_builder():
	if car_builder == null:
		return

	if car_builder.has_method("update_aero_wings"):
		car_builder.update_aero_wings(
			front_width_slider.value,
			front_chord_slider.value,
			front_angle_slider.value,
			width_slider.value,
			chord_slider.value,
			angle_slider.value
		)
		return

	if car_builder.has_method("update_front_wing"):
		car_builder.update_front_wing(
			front_width_slider.value,
			front_chord_slider.value,
			front_angle_slider.value
		)

	if car_builder.has_method("update_rear_wing"):
		car_builder.update_rear_wing(
			width_slider.value,
			chord_slider.value,
			angle_slider.value
		)


func save_current_aero_geometry():
	GameState.save_aero_geometry(
		front_width_slider.value,
		front_chord_slider.value,
		front_angle_slider.value,
		width_slider.value,
		chord_slider.value,
		angle_slider.value,
		wind_speed_slider.value
	)


func _on_aero_changed(_value):
	apply_geometry_to_car_builder()

	if not is_initializing:
		save_current_aero_geometry()
		GameState.clear_wind_tunnel_result()

	stats_label.text = (
		"AERODYNAMICS\n"
		+ "-------------------------\n"
		+ "Front Wing Width: " + str(snapped(front_width_slider.value, 0.01)) + " m\n"
		+ "Front Wing Chord: " + str(snapped(front_chord_slider.value, 0.01)) + " m\n"
		+ "Front Wing Angle: " + str(snapped(front_angle_slider.value, 0.1)) + "°\n\n"
		+ "Rear Wing Width: " + str(snapped(width_slider.value, 0.01)) + " m\n"
		+ "Rear Wing Chord: " + str(snapped(chord_slider.value, 0.01)) + " m\n"
		+ "Rear Wing Angle: " + str(snapped(angle_slider.value, 0.1)) + "°\n"
		+ "Wind Speed: " + str(snapped(wind_speed_slider.value, 0.1)) + " m/s\n\n"
		+ "Current wind tunnel result is stale.\n"
		+ "Run test again after changing geometry."
	)

	wind_tunnel_results_label.text = "No active report. Run wind tunnel to generate a compact summary."
	view_report_button.disabled = true
	latest_report_text = ""


func _on_wind_speed_changed(_value):
	wind_speed_label.text = "Wind Speed: " + str(snapped(wind_speed_slider.value, 0.1)) + " m/s"

	if not is_initializing:
		save_current_aero_geometry()

	if latest_wind_tunnel_result != null:
		_on_run_wind_tunnel_pressed()


func _on_run_wind_tunnel_pressed():
	save_current_aero_geometry()

	var params := {
		"wind_speed_mps": wind_speed_slider.value,

		"air_density_kg_m3": 1.225,
		"air_viscosity_pa_s": 0.0000181,
		"speed_of_sound_mps": 343.0,

		"reference_area_m2": 1.35,
		"car_length_m": 4.8,

		"body_cd": 0.62,
		"floor_downforce_coefficient": 0.85,

		"front_wing_width_m": front_width_slider.value,
		"front_wing_chord_m": front_chord_slider.value,
		"front_wing_angle_deg": front_angle_slider.value,

		"rear_wing_width_m": width_slider.value,
		"rear_wing_chord_m": chord_slider.value,
		"rear_wing_angle_deg": angle_slider.value
	}

	latest_wind_tunnel_result = WindTunnelSolver.run_test(params)

	if car_design == null:
		car_design = GameState.get_selected_car()

	GameState.set_selected_car(car_design)
	GameState.save_wind_tunnel_result(latest_wind_tunnel_result)
	car_design = GameState.get_selected_car()

	var race_top_speed_kmh: float = 0.0
	var race_grip: float = 0.0

	if car_design != null:
		race_top_speed_kmh = (car_design.top_speed / 10.0) * 3.6
		race_grip = car_design.grip

	var downforce_at_30_mps: float = AeroPhysics.downforce_from_cla(
		30.0,
		latest_wind_tunnel_result.cla_m2
	)

	latest_report_text = build_full_report_text(
		race_top_speed_kmh,
		race_grip,
		downforce_at_30_mps
	)

	report_label.text = latest_report_text
	view_report_button.disabled = false

	stats_label.text = (
		"AERODYNAMICS\n"
		+ "-------------------------\n"
		+ "Front Wing Angle: " + str(snapped(front_angle_slider.value, 0.1)) + "°\n"
		+ "Rear Wing Angle: " + str(snapped(angle_slider.value, 0.1)) + "°\n"
		+ "Wind Speed: " + str(snapped(wind_speed_slider.value, 0.1)) + " m/s\n\n"
		+ "Wind tunnel result is valid and saved."
	)

	wind_tunnel_results_label.text = (
		"COMPACT WIND TUNNEL SUMMARY\n"
		+ "-------------------------\n"
		+ "CdA: " + str(snapped(latest_wind_tunnel_result.cda_m2, 0.001)) + " m²\n"
		+ "ClA: " + str(snapped(latest_wind_tunnel_result.cla_m2, 0.001)) + " m²\n"
		+ "Front Balance: " + str(snapped(latest_wind_tunnel_result.front_aero_balance_percent, 0.1)) + "%\n"
		+ "Race Top Speed: " + str(snapped(race_top_speed_kmh, 0.1)) + " km/h\n"
		+ "Race Grip: " + str(snapped(race_grip, 0.01)) + "\n\n"
		+ "Full report moved to popup."
	)

	_on_view_report_pressed()


func build_full_report_text(race_top_speed_kmh: float, race_grip: float, downforce_at_30_mps: float) -> String:
	return (
		latest_wind_tunnel_result.get_display_text()
		+ "\n\nGARAGE GEOMETRY\n"
		+ "-------------------------\n"
		+ "Front Wing Width: " + str(snapped(front_width_slider.value, 0.01)) + " m\n"
		+ "Front Wing Chord: " + str(snapped(front_chord_slider.value, 0.01)) + " m\n"
		+ "Front Wing Angle: " + str(snapped(front_angle_slider.value, 0.1)) + "°\n"
		+ "Rear Wing Width: " + str(snapped(width_slider.value, 0.01)) + " m\n"
		+ "Rear Wing Chord: " + str(snapped(chord_slider.value, 0.01)) + " m\n"
		+ "Rear Wing Angle: " + str(snapped(angle_slider.value, 0.1)) + "°\n\n"

		+ "RACE MODEL PERFORMANCE\n"
		+ "-------------------------\n"
		+ "Race Top Speed: " + str(snapped(race_top_speed_kmh, 0.1)) + " km/h\n"
		+ "Race Grip: " + str(snapped(race_grip, 0.01)) + "\n\n"

		+ "WIND TUNNEL COMPARISON\n"
		+ "-------------------------\n"
		+ "Downforce at 30 m/s: " + str(snapped(downforce_at_30_mps, 1.0)) + " N"
	)


func _on_view_report_pressed():
	if latest_report_text == "":
		report_label.text = "No wind tunnel report available yet."
	else:
		report_label.text = latest_report_text

	report_popup.popup_centered(Vector2i(980, 760))
