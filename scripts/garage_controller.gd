extends Node3D

@onready var car_builder = $Car
@onready var camera_pivot = $CameraPivot

@onready var top_bar = $CanvasLayer/TopBar
@onready var left_panel = $CanvasLayer/LeftPanel
@onready var right_panel = $CanvasLayer/RightPanel

@onready var top_hbox = $CanvasLayer/TopBar/MarginContainer/HBoxContainer
@onready var spacer = get_node_or_null("CanvasLayer/TopBar/MarginContainer/HBoxContainer/Spacer")

@onready var aero_panel = $CanvasLayer/RightPanel/MarginContainer/VBoxContainer/AeroPanel
@onready var tire_panel = get_node_or_null("CanvasLayer/RightPanel/MarginContainer/VBoxContainer/TirePanel")
@onready var suspension_panel = get_node_or_null("CanvasLayer/RightPanel/MarginContainer/VBoxContainer/SuspensionPanel")
@onready var body_panel = get_node_or_null("CanvasLayer/RightPanel/MarginContainer/VBoxContainer/BodyPanel")
@onready var engine_panel = get_node_or_null("CanvasLayer/RightPanel/MarginContainer/VBoxContainer/EnginePanel")

@onready var tuning_title_label = $CanvasLayer/RightPanel/MarginContainer/VBoxContainer/TuningTitleLabel
@onready var active_panel_name_label = $CanvasLayer/RightPanel/MarginContainer/VBoxContainer/ActivePanelNameLabel
@onready var right_separator = get_node_or_null("CanvasLayer/RightPanel/MarginContainer/VBoxContainer/HSeparator")

@onready var left_vbox = $CanvasLayer/LeftPanel/MarginContainer/VBoxContainer
var details_scroll = null
@onready var details_label = $CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/DetailsLabel
@onready var details_title_label = get_node_or_null("CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/DetailsTitleLabel")
@onready var parts_button_label = $CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/PartsButtonLabel
@onready var components_button = get_node_or_null("CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/ComponentsButton")
@onready var left_separator = get_node_or_null("CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/HSeparator")

@onready var back_button = $CanvasLayer/TopBar/MarginContainer/HBoxContainer/BackButton
@onready var explode_button = $CanvasLayer/TopBar/MarginContainer/HBoxContainer/ExplodeButton
@onready var reset_camera_button = $CanvasLayer/TopBar/MarginContainer/HBoxContainer/ResetCameraButton
@onready var title_label = $CanvasLayer/TopBar/MarginContainer/HBoxContainer/TitleLabel

@onready var body_button = get_node_or_null("CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/ComponentsButton/BodyButton")
@onready var engine_button = get_node_or_null("CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/ComponentsButton/EngineButton")
@onready var aero_button = get_node_or_null("CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/ComponentsButton/AeroButton")
@onready var tires_button = get_node_or_null("CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/ComponentsButton/TiresButton")
@onready var suspension_button = get_node_or_null("CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/ComponentsButton/SuspensionButton")
@onready var gearbox_button = get_node_or_null("CanvasLayer/LeftPanel/MarginContainer/VBoxContainer/ComponentsButton/GearboxButton")

@onready var hover_hint_label = get_node_or_null("CanvasLayer/HoverHintLabel")

var car_design: CarDesign

var placeholder_panel: PanelContainer = null
var placeholder_label: Label = null
var race_history_button: Button = null

var gearbox_tuning_panel: GearboxPanel = null
var tire_tuning_panel: TireTuningPanel = null
var suspension_tuning_panel: SuspensionTuningPanel = null
var engine_tuning_panel: EngineTuningPanel = null
var body_tuning_panel: BodyTuningPanel = null

var wind_tunnel_button: Button = null
var engineering_lab_button: Button = null

var preset_balanced_button: Button = null
var preset_acceleration_button: Button = null
var preset_grip_button: Button = null
var preset_velocity_button: Button = null

func _ready():
	car_design = GameState.get_selected_car()

	setup_layout()
	setup_static_text()
	setup_all_tuning_panels()
	setup_race_history_button()
	setup_wind_tunnel_button()
	setup_engineering_lab_button()
	setup_preset_buttons()
	connect_buttons()

	if aero_panel != null:
		aero_panel.setup(car_builder, car_design)

	show_panel("Aero")

func setup_layout():
	top_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	left_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	right_panel.mouse_filter = Control.MOUSE_FILTER_STOP

	top_bar.anchor_left = 0.0
	top_bar.anchor_top = 0.0
	top_bar.anchor_right = 1.0
	top_bar.anchor_bottom = 0.0
	top_bar.offset_left = 10
	top_bar.offset_top = 8
	top_bar.offset_right = -10
	top_bar.offset_bottom = 58
	top_bar.custom_minimum_size = Vector2(0, 50)

	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.add_theme_constant_override("separation", 18)

	if spacer != null:
		spacer.visible = false

	left_panel.anchor_left = 0.0
	left_panel.anchor_top = 0.0
	left_panel.anchor_right = 0.0
	left_panel.anchor_bottom = 1.0
	left_panel.offset_left = 10
	left_panel.offset_top = 70
	left_panel.offset_right = 340
	left_panel.offset_bottom = -10
	left_panel.custom_minimum_size = Vector2(330, 0)

	right_panel.anchor_left = 1.0
	right_panel.anchor_top = 0.0
	right_panel.anchor_right = 1.0
	right_panel.anchor_bottom = 1.0
	right_panel.offset_left = -680
	right_panel.offset_top = 70
	right_panel.offset_right = -10
	right_panel.offset_bottom = -10
	right_panel.custom_minimum_size = Vector2(670, 0)

	if left_separator != null:
		left_separator.visible = false

	if right_separator != null:
		right_separator.visible = false

	var details_top_spacer = left_vbox.get_node_or_null("DetailsTopSpacer")

	if details_top_spacer == null:
		details_top_spacer = Control.new()
		details_top_spacer.name = "DetailsTopSpacer"
		left_vbox.add_child(details_top_spacer)

	details_top_spacer.custom_minimum_size = Vector2(0, 40)

	var middle_spacer = left_vbox.get_node_or_null("LeftMiddleSpacer")

	if middle_spacer == null:
		middle_spacer = Control.new()
		middle_spacer.name = "LeftMiddleSpacer"
		left_vbox.add_child(middle_spacer)

	middle_spacer.custom_minimum_size = Vector2(0, 40)

	left_vbox.move_child(details_top_spacer, 0)
	left_vbox.move_child(details_label, 1)
	left_vbox.move_child(middle_spacer, 2)
	left_vbox.move_child(parts_button_label, 3)

	if components_button != null:
		left_vbox.move_child(components_button, 4)
		left_vbox.add_theme_constant_override("separation", 10)

	make_label_readable(title_label, 22, true)
	make_label_readable(parts_button_label, 20, true)
	make_label_readable(details_title_label, 20, true)
	make_label_readable(details_label, 18, false)
	make_label_readable(tuning_title_label, 22, true)
	make_label_readable(active_panel_name_label, 20, true)

	if hover_hint_label != null:
		make_label_readable(hover_hint_label, 18, false)

	make_button_readable(back_button, 17)
	make_button_readable(explode_button, 17)
	make_button_readable(reset_camera_button, 17)

	back_button.custom_minimum_size = Vector2(115, 36)
	explode_button.custom_minimum_size = Vector2(125, 36)
	reset_camera_button.custom_minimum_size = Vector2(170, 36)

	if components_button != null:
		components_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		components_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		components_button.custom_minimum_size = Vector2(0, 270)
		components_button.add_theme_constant_override("separation", 12)

		for child in components_button.get_children():
			if child is Button:
				make_button_readable(child, 18)
				child.custom_minimum_size = Vector2(0, 40)
				child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				child.alignment = HORIZONTAL_ALIGNMENT_CENTER

	parts_button_label.custom_minimum_size = Vector2(0, 36)

	if details_title_label != null:
		details_title_label.custom_minimum_size = Vector2(0, 36)

	details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	details_label.custom_minimum_size = Vector2(300, 170)

	if details_title_label != null:
		details_title_label.visible = false

	setup_panel_style(top_bar)
	setup_panel_style(left_panel)
	setup_panel_style(right_panel)


func setup_static_text():
	title_label.text = "Aeroracer Garage"

	back_button.text = "Back"
	explode_button.text = "Explode"
	reset_camera_button.text = "Reset Camera"

	parts_button_label.text = "SYSTEMS"

	if details_title_label != null:
		details_title_label.text = "CAR DETAILS"

	tuning_title_label.text = "TUNING PANEL"
	active_panel_name_label.text = "Aerodynamics"

	details_label.text = (
		"Select a system or part to inspect.\n\n"
		+ "Change parameters.\n\n"
		+ "Run tests.\n\n"
		+ "Compare performance."
	)

	if body_button != null:
		body_button.text = "Body"

	if engine_button != null:
		engine_button.text = "Engine"

	if aero_button != null:
		aero_button.text = "Aero"

	if tires_button != null:
		tires_button.text = "Tires"

	if suspension_button != null:
		suspension_button.text = "Suspension"

	if gearbox_button != null:
		gearbox_button.text = "Gearbox"

	if hover_hint_label != null:
		hover_hint_label.text = "Change parameters, run tests, compare performance."


func setup_all_tuning_panels():
	setup_placeholder_panel()
	setup_gearbox_panel()
	setup_tire_panel()
	setup_suspension_panel()
	setup_engine_panel()
	setup_body_panel()


func setup_placeholder_panel():
	var right_vbox = active_panel_name_label.get_parent()

	if right_vbox == null:
		return

	placeholder_panel = right_vbox.get_node_or_null("PlaceholderTuningPanel")

	if placeholder_panel == null:
		placeholder_panel = PanelContainer.new()
		placeholder_panel.name = "PlaceholderTuningPanel"
		right_vbox.add_child(placeholder_panel)

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.04, 0.05, 0.92)
	style.border_color = Color(0.35, 0.35, 0.42, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 18
	style.content_margin_top = 18
	style.content_margin_right = 18
	style.content_margin_bottom = 18
	placeholder_panel.add_theme_stylebox_override("panel", style)

	placeholder_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	placeholder_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var margin = placeholder_panel.get_node_or_null("PlaceholderMargin")

	if margin == null:
		margin = MarginContainer.new()
		margin.name = "PlaceholderMargin"
		placeholder_panel.add_child(margin)

	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)

	placeholder_label = margin.get_node_or_null("PlaceholderLabel")

	if placeholder_label == null:
		placeholder_label = Label.new()
		placeholder_label.name = "PlaceholderLabel"
		margin.add_child(placeholder_label)

	placeholder_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	placeholder_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	placeholder_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	placeholder_label.add_theme_font_size_override("font_size", 20)
	placeholder_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95, 1.0))

	placeholder_panel.visible = false


func setup_gearbox_panel():
	var right_vbox = active_panel_name_label.get_parent()

	if right_vbox == null:
		return

	gearbox_tuning_panel = right_vbox.get_node_or_null("GearboxTuningPanel")

	if gearbox_tuning_panel == null:
		gearbox_tuning_panel = GearboxPanel.new()
		gearbox_tuning_panel.name = "GearboxTuningPanel"
		right_vbox.add_child(gearbox_tuning_panel)

	gearbox_tuning_panel.setup(car_design)
	gearbox_tuning_panel.visible = false


func setup_tire_panel():
	var right_vbox = active_panel_name_label.get_parent()

	if right_vbox == null:
		return

	tire_tuning_panel = right_vbox.get_node_or_null("TireTuningPanel")

	if tire_tuning_panel == null:
		tire_tuning_panel = TireTuningPanel.new()
		tire_tuning_panel.name = "TireTuningPanel"
		right_vbox.add_child(tire_tuning_panel)

	tire_tuning_panel.setup(car_design, car_builder)
	tire_tuning_panel.visible = false


func setup_suspension_panel():
	var right_vbox = active_panel_name_label.get_parent()

	if right_vbox == null:
		return

	suspension_tuning_panel = right_vbox.get_node_or_null("SuspensionTuningPanel")

	if suspension_tuning_panel == null:
		suspension_tuning_panel = SuspensionTuningPanel.new()
		suspension_tuning_panel.name = "SuspensionTuningPanel"
		right_vbox.add_child(suspension_tuning_panel)

	suspension_tuning_panel.setup(car_design, car_builder)
	suspension_tuning_panel.visible = false


func setup_engine_panel():
	var right_vbox = active_panel_name_label.get_parent()

	if right_vbox == null:
		return

	engine_tuning_panel = right_vbox.get_node_or_null("EngineTuningPanel")

	if engine_tuning_panel == null:
		engine_tuning_panel = EngineTuningPanel.new()
		engine_tuning_panel.name = "EngineTuningPanel"
		right_vbox.add_child(engine_tuning_panel)

	engine_tuning_panel.setup(car_design)
	engine_tuning_panel.visible = false


func setup_body_panel():
	var right_vbox = active_panel_name_label.get_parent()

	if right_vbox == null:
		return

	body_tuning_panel = right_vbox.get_node_or_null("BodyTuningPanel")

	if body_tuning_panel == null:
		body_tuning_panel = BodyTuningPanel.new()
		body_tuning_panel.name = "BodyTuningPanel"
		right_vbox.add_child(body_tuning_panel)

	body_tuning_panel.setup(car_design)
	body_tuning_panel.visible = false


func setup_race_history_button():
	if left_vbox == null:
		return

	race_history_button = left_vbox.get_node_or_null("ShowRaceHistoryButton")

	if race_history_button == null:
		race_history_button = Button.new()
		race_history_button.name = "ShowRaceHistoryButton"
		race_history_button.text = "Race History"
		left_vbox.add_child(race_history_button)

	race_history_button.custom_minimum_size = Vector2(0, 42)
	race_history_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	race_history_button.add_theme_font_size_override("font_size", 18)
	race_history_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	race_history_button.mouse_filter = Control.MOUSE_FILTER_STOP

	make_button_readable(race_history_button, 18)


func find_button_by_name(root: Node, button_name: String) -> Button:
	if root.name == button_name and root is Button:
		return root

	for child in root.get_children():
		var found = find_button_by_name(child, button_name)
		if found != null:
			return found

	return null


func connect_buttons():
	var real_back_button = find_button_by_name($CanvasLayer, "BackButton")
	var real_explode_button = find_button_by_name($CanvasLayer, "ExplodeButton")
	var real_reset_button = find_button_by_name($CanvasLayer, "ResetCameraButton")

	if real_back_button != null:
		real_back_button.disabled = false
		real_back_button.visible = true
		real_back_button.mouse_filter = Control.MOUSE_FILTER_STOP

		if not real_back_button.pressed.is_connected(_on_back_pressed):
			real_back_button.pressed.connect(_on_back_pressed)

	if real_explode_button != null:
		real_explode_button.disabled = false
		real_explode_button.visible = true
		real_explode_button.mouse_filter = Control.MOUSE_FILTER_STOP

		if not real_explode_button.pressed.is_connected(_on_explode_pressed):
			real_explode_button.pressed.connect(_on_explode_pressed)

	if real_reset_button != null:
		real_reset_button.disabled = false
		real_reset_button.visible = true
		real_reset_button.mouse_filter = Control.MOUSE_FILTER_STOP

		if not real_reset_button.pressed.is_connected(_on_reset_camera_pressed):
			real_reset_button.pressed.connect(_on_reset_camera_pressed)

	connect_panel_button(body_button, "Body")
	connect_panel_button(engine_button, "Engine")
	connect_panel_button(aero_button, "Aero")
	connect_panel_button(tires_button, "Tires")
	connect_panel_button(suspension_button, "Suspension")
	connect_panel_button(gearbox_button, "Gearbox")

	if race_history_button != null:
		if not race_history_button.pressed.is_connected(_on_race_history_pressed):
			race_history_button.pressed.connect(_on_race_history_pressed)


func connect_panel_button(button: Button, panel_name: String):
	if button == null:
		return

	var panel_callable = Callable(self, "show_panel").bind(panel_name)

	if not button.pressed.is_connected(panel_callable):
		button.pressed.connect(panel_callable)


func show_panel(panel_name: String):
	hide_all_tuning_panels()

	match panel_name:
		"Aero":
			if aero_panel != null:
				aero_panel.visible = true

			active_panel_name_label.text = "Aerodynamics"
			details_label.text = (
				"AERODYNAMICS\n\n"
				+ "Adjust front and rear wing geometry.\n\n"
				+ "Run a wind tunnel test.\n\n"
				+ "Use measured aero coefficients for performance prediction.\n\n"
				+ "Race results are saved into the engineering test history."
			)

		"Gearbox":
			if gearbox_tuning_panel != null:
				gearbox_tuning_panel.visible = true

			active_panel_name_label.text = "Gearbox"
			details_label.text = (
				"GEARBOX\n\n"
				+ "Tune gear ratio, acceleration bias, top speed bias, and shift efficiency.\n\n"
				+ "This system controls the acceleration/top-speed tradeoff."
			)

		"Tires":
			if tire_tuning_panel != null:
				tire_tuning_panel.visible = true

			active_panel_name_label.text = "Tires"
			details_label.text = (
				"TIRES\n\n"
				+ "Tune tire width, compound, pressure, and rolling resistance.\n\n"
				+ "This system controls grip, mass, rolling resistance, and cornering performance."
			)

		"Suspension":
			if suspension_tuning_panel != null:
				suspension_tuning_panel.visible = true

			active_panel_name_label.text = "Suspension"
			details_label.text = (
				"SUSPENSION\n\n"
				+ "Tune ride height, spring stiffness, damping, camber, and stability bias.\n\n"
				+ "This system controls cornering response, stability, grip, and aero efficiency."
			)

		"Engine":
			if engine_tuning_panel != null:
				engine_tuning_panel.visible = true

			active_panel_name_label.text = "Engine"
			details_label.text = (
				"ENGINE\n\n"
				+ "Tune displacement, cylinders, aspiration, compression, redline, cooling, and reliability.\n\n"
				+ "This system controls power, torque, heat, reliability, engine mass, acceleration, and top speed."
			)

		"Body":
			if body_tuning_panel != null:
				body_tuning_panel.visible = true

			active_panel_name_label.text = "Body / Chassis"
			details_label.text = (
				"BODY / CHASSIS\n\n"
				+ "Tune body preset, chassis mass, frontal area, base drag, stability, weight distribution, and chassis stiffness.\n\n"
				+ "This system controls mass, drag, stability, cornering response, acceleration, and top speed."
			)


func show_placeholder_panel(title: String, body: String):
	if placeholder_panel == null or placeholder_label == null:
		return

	placeholder_panel.visible = true

	placeholder_label.text = (
		title + "\n"
		+ "-------------------------\n\n"
		+ body
	)


func hide_all_tuning_panels():
	if aero_panel != null:
		aero_panel.visible = false

	if tire_panel != null:
		tire_panel.visible = false

	if suspension_panel != null:
		suspension_panel.visible = false

	if body_panel != null:
		body_panel.visible = false

	if engine_panel != null:
		engine_panel.visible = false

	if placeholder_panel != null:
		placeholder_panel.visible = false

	if gearbox_tuning_panel != null:
		gearbox_tuning_panel.visible = false

	if tire_tuning_panel != null:
		tire_tuning_panel.visible = false

	if suspension_tuning_panel != null:
		suspension_tuning_panel.visible = false

	if engine_tuning_panel != null:
		engine_tuning_panel.visible = false

	if body_tuning_panel != null:
		body_tuning_panel.visible = false


func make_label_readable(label: Label, font_size: int, is_header: bool):
	if label == null:
		return

	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	if is_header:
		label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	else:
		label.add_theme_color_override("font_color", Color(0.88, 0.88, 0.88, 1.0))


func make_button_readable(button: Button, font_size: int):
	if button == null:
		return

	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95, 1.0))
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func setup_panel_style(panel: Control):
	if panel == null:
		return

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.055, 0.065, 0.94)
	style.border_color = Color(0.38, 0.38, 0.42, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_top = 12
	style.content_margin_right = 12
	style.content_margin_bottom = 12

	panel.add_theme_stylebox_override("panel", style)


func _on_race_history_pressed():
	get_tree().change_scene_to_file("res://scenes/race/race_history.tscn")


func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")




func _on_reset_camera_pressed():
	if camera_pivot != null and camera_pivot.has_method("reset_camera"):
		camera_pivot.reset_camera()


func _on_explode_pressed():
	if car_builder != null and car_builder.has_method("toggle_exploded_view"):
		car_builder.toggle_exploded_view()
	elif car_builder != null and car_builder.has_method("toggle_explode"):
		car_builder.toggle_explode()
	else:
		details_label.text = (
			"EXPLODED VIEW\n\n"
			+ "Exploded view needs to be rebuilt for the new procedural car."
		)
		
		
		





func setup_engineering_lab_button():
	if left_vbox == null:
		return

	engineering_lab_button = left_vbox.get_node_or_null("EngineeringLabButton")

	if engineering_lab_button == null:
		engineering_lab_button = Button.new()
		engineering_lab_button.name = "EngineeringLabButton"
		engineering_lab_button.text = "Engineering Lab"
		left_vbox.add_child(engineering_lab_button)

	engineering_lab_button.custom_minimum_size = Vector2(0, 42)
	engineering_lab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	engineering_lab_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	engineering_lab_button.mouse_filter = Control.MOUSE_FILTER_STOP

	make_button_readable(engineering_lab_button, 18)

	if not engineering_lab_button.pressed.is_connected(_on_engineering_lab_pressed):
		engineering_lab_button.pressed.connect(_on_engineering_lab_pressed)


func _on_engineering_lab_pressed():
	if GameState.has_method("set_engineering_lab_return_scene"):
		GameState.set_engineering_lab_return_scene("res://scenes/garage/garage.tscn")

	get_tree().change_scene_to_file("res://scenes/engineering_lab/engineering_test_lab.tscn")




	if details_label != null:
		details_label.text = (
			"ENGINEERING LAB\n\n"
			+ "Could not find the engineering test lab scene.\n\n"
			+ "Expected path:\n"
			+ "res://scenes/engineering_lab/engineering_test_lab.tscn"
		)






func setup_preset_buttons():
	if left_vbox == null:
		return

	var preset_panel = left_vbox.get_node_or_null("PresetPanel")

	if preset_panel == null:
		preset_panel = PanelContainer.new()
		preset_panel.name = "PresetPanel"
		left_vbox.add_child(preset_panel)

	preset_panel.custom_minimum_size = Vector2(0, 0)
	preset_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	setup_preset_panel_style(preset_panel)

	for child in preset_panel.get_children():
		child.queue_free()

	var margin = MarginContainer.new()
	margin.name = "PresetMargin"
	preset_panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)

	var vbox = VBoxContainer.new()
	vbox.name = "PresetVBox"
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)

	var title = Label.new()
	title.text = "CAR PRESETS"
	vbox.add_child(title)
	make_label_readable(title, 18, true)

	preset_balanced_button = make_preset_button("Balanced")
	vbox.add_child(preset_balanced_button)
	preset_balanced_button.pressed.connect(func(): apply_car_preset("balanced"))

	preset_acceleration_button = make_preset_button("Acceleration")
	vbox.add_child(preset_acceleration_button)
	preset_acceleration_button.pressed.connect(func(): apply_car_preset("acceleration"))

	preset_grip_button = make_preset_button("Grip")
	vbox.add_child(preset_grip_button)
	preset_grip_button.pressed.connect(func(): apply_car_preset("grip"))

	preset_velocity_button = make_preset_button("Velocity")
	vbox.add_child(preset_velocity_button)
	preset_velocity_button.pressed.connect(func(): apply_car_preset("velocity"))


func make_preset_button(button_text: String) -> Button:
	var button = Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(0, 38)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	make_button_readable(button, 16)
	return button


func setup_preset_panel_style(panel: PanelContainer):
	if panel == null:
		return

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.035, 0.045, 0.96)
	style.border_color = Color(0.35, 0.35, 0.42, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 8
	style.content_margin_top = 8
	style.content_margin_right = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)


func apply_car_preset(preset_name: String):
	var preset = get_car_preset_data(preset_name)

	if preset.is_empty():
		return

	if GameState.has_method("clear_wind_tunnel_result"):
		GameState.clear_wind_tunnel_result()

	apply_preset_to_gamestate(preset)

	if GameState.has_method("recalculate_selected_car"):
		GameState.recalculate_selected_car()

	car_design = GameState.get_selected_car()

	if car_design != null:
		car_design.calculate_stats()

	refresh_garage_after_preset(preset_name)
	show_preset_details(preset_name, preset)



func apply_preset_to_gamestate(preset: Dictionary):
	var body = preset["body"]
	var engine = preset["engine"]
	var gearbox = preset["gearbox"]
	var tires = preset["tires"]
	var suspension = preset["suspension"]
	var aero = preset["aero"]

	if GameState.has_method("save_body_setup"):
		GameState.save_body_setup(
			int(body["preset_index"]),
			float(body["mass"]),
			float(body["frontal_area"]),
			float(body["drag"]),
			float(body["stability"]),
			float(body["front_weight"]),
			float(body["stiffness"])
		)

	if GameState.has_method("save_engine_setup"):
		GameState.save_engine_setup(
			float(engine["displacement"]),
			int(engine["cylinders"]),
			int(engine["aspiration"]),
			float(engine["compression"]),
			float(engine["redline"]),
			float(engine["cooling"]),
			float(engine["reliability"])
		)

	if GameState.has_method("save_gearbox_setup"):
		GameState.save_gearbox_setup(
			float(gearbox["ratio"]),
			float(gearbox["accel_bias"]),
			float(gearbox["speed_bias"]),
			float(gearbox["shift_efficiency"])
		)

	if GameState.has_method("save_tire_setup"):
		GameState.save_tire_setup(
			float(tires["width"]),
			int(tires["compound"]),
			float(tires["pressure"]),
			float(tires["rolling_bias"])
		)

	if GameState.has_method("save_suspension_setup"):
		GameState.save_suspension_setup(
			float(suspension["ride_height"]),
			float(suspension["spring"]),
			float(suspension["damping"]),
			float(suspension["camber"]),
			float(suspension["stability"])
		)

	if GameState.has_method("save_aero_geometry"):
		GameState.save_aero_geometry(
			float(aero["front_width"]),
			float(aero["front_chord"]),
			float(aero["front_angle"]),
			float(aero["rear_width"]),
			float(aero["rear_chord"]),
			float(aero["rear_angle"]),
			float(aero["wind_speed"])
		)


func get_car_preset_data(preset_name: String) -> Dictionary:
	match preset_name:
		"balanced":
			return {
				"display_name": "Balanced",
				"description": "A neutral all-round setup with stable handling, decent acceleration, and reasonable top speed.",
				"body": {"preset_index": 1, "mass": 640.0, "frontal_area": 1.75, "drag": 0.31, "stability": 0.20, "front_weight": 48.5, "stiffness": 1.10},
				"engine": {"displacement": 2.5, "cylinders": 6, "aspiration": 0, "compression": 11.0, "redline": 7800.0, "cooling": 1.00, "reliability": 0.00},
				"gearbox": {"ratio": 1.00, "accel_bias": 0.00, "speed_bias": 0.00, "shift_efficiency": 0.93},
				"tires": {"width": 285.0, "compound": 1, "pressure": 31.0, "rolling_bias": 0.00},
				"suspension": {"ride_height": 90.0, "spring": 1.10, "damping": 1.05, "camber": -1.8, "stability": 0.15},
				"aero": {"front_width": 2.10, "front_chord": 0.36, "front_angle": 6.0, "rear_width": 1.85, "rear_chord": 0.34, "rear_angle": 8.0, "wind_speed": 40.0}
			}

		"acceleration":
			return {
				"display_name": "Acceleration Focus",
				"description": "Light chassis, strong engine response, short gearing, and good tire grip for launch and corner exit.",
				"body": {"preset_index": 0, "mass": 520.0, "frontal_area": 1.85, "drag": 0.34, "stability": 0.10, "front_weight": 47.0, "stiffness": 1.10},
				"engine": {"displacement": 3.0, "cylinders": 6, "aspiration": 1, "compression": 11.0, "redline": 8200.0, "cooling": 1.00, "reliability": -0.10},
				"gearbox": {"ratio": 1.38, "accel_bias": 0.95, "speed_bias": -0.65, "shift_efficiency": 0.91},
				"tires": {"width": 315.0, "compound": 2, "pressure": 28.0, "rolling_bias": 0.05},
				"suspension": {"ride_height": 95.0, "spring": 1.15, "damping": 1.05, "camber": -2.0, "stability": 0.20},
				"aero": {"front_width": 2.05, "front_chord": 0.34, "front_angle": 5.0, "rear_width": 1.78, "rear_chord": 0.31, "rear_angle": 6.0, "wind_speed": 40.0}
			}

		"grip":
			return {
				"display_name": "Grip Focus",
				"description": "Wide soft tires, stable body, high-downforce aero, and planted suspension for corner speed.",
				"body": {"preset_index": 3, "mass": 760.0, "frontal_area": 2.10, "drag": 0.38, "stability": 0.85, "front_weight": 50.0, "stiffness": 1.35},
				"engine": {"displacement": 2.0, "cylinders": 4, "aspiration": 0, "compression": 10.8, "redline": 7200.0, "cooling": 1.05, "reliability": 0.25},
				"gearbox": {"ratio": 1.1, "accel_bias": 0.20, "speed_bias": -0.25, "shift_efficiency": 0.93},
				"tires": {"width": 335.0, "compound": 2, "pressure": 28.0, "rolling_bias": 0.12},
				"suspension": {"ride_height": 80.0, "spring": 1.35, "damping": 1.25, "camber": -2.8, "stability": 0.65},
				"aero": {"front_width": 2.35, "front_chord": 0.43, "front_angle": 12.0, "rear_width": 2.05, "rear_chord": 0.42, "rear_angle": 16.0, "wind_speed": 40.0}
			}

		"velocity":
			return {
				"display_name": "Velocity Focus",
				"description": "Low drag, long gearing, high-speed engine setup, and reduced rolling resistance for top speed.",
				"body": {"preset_index": 2, "mass": 620.0, "frontal_area": 1.45, "drag": 0.22, "stability": -0.25, "front_weight": 46.0, "stiffness": 0.95},
				"engine": {"displacement": 3.5, "cylinders": 8, "aspiration": 1, "compression": 11.3, "redline": 8600.0, "cooling": 1.00, "reliability": -0.25},
				"gearbox": {"ratio": 0.76, "accel_bias": -0.45, "speed_bias": 0.95, "shift_efficiency": 0.95},
				"tires": {"width": 265.0, "compound": 1, "pressure": 34.0, "rolling_bias": -0.10},
				"suspension": {"ride_height": 75.0, "spring": 1.00, "damping": 0.95, "camber": -1.4, "stability": -0.10},
				"aero": {"front_width": 1.75, "front_chord": 0.26, "front_angle": 2.0, "rear_width": 1.45, "rear_chord": 0.24, "rear_angle": 3.0, "wind_speed": 40.0}
			}

	return {}


func refresh_garage_after_preset(preset_name: String):
	var current_panel_name = get_current_visible_panel_name()

	if current_panel_name == "":
		current_panel_name = "Aero"

	car_design = GameState.get_selected_car()

	if car_design != null:
		car_design.calculate_stats()

	
	sync_car_builder_from_saved_setup()

	
	
	rebuild_dynamic_tuning_panels_after_preset()

	
	
	sync_aero_panel_after_preset()

	show_panel(current_panel_name)

	if hover_hint_label != null:
		hover_hint_label.text = "Preset applied: " + preset_name.capitalize()


func get_current_visible_panel_name() -> String:
	if aero_panel != null and aero_panel.visible:
		return "Aero"

	if gearbox_tuning_panel != null and gearbox_tuning_panel.visible:
		return "Gearbox"

	if tire_tuning_panel != null and tire_tuning_panel.visible:
		return "Tires"

	if suspension_tuning_panel != null and suspension_tuning_panel.visible:
		return "Suspension"

	if engine_tuning_panel != null and engine_tuning_panel.visible:
		return "Engine"

	if body_tuning_panel != null and body_tuning_panel.visible:
		return "Body"

	return ""


func sync_car_builder_from_saved_setup():
	if car_builder == null:
		return

	
	if GameState.has_saved_aero_geometry:
		car_builder.set("front_wing_width", GameState.saved_front_wing_width)
		car_builder.set("front_wing_chord", GameState.saved_front_wing_chord)
		car_builder.set("front_wing_angle_deg", GameState.saved_front_wing_angle)

		car_builder.set("rear_wing_width", GameState.saved_rear_wing_width)
		car_builder.set("rear_wing_chord", GameState.saved_rear_wing_chord)
		car_builder.set("rear_wing_angle_deg", GameState.saved_rear_wing_angle)

	
	if GameState.has_saved_tire_setup:
		car_builder.set("tire_width", GameState.saved_tire_width_mm / 1000.0)

	
	if GameState.has_saved_suspension_setup:
		car_builder.set("ride_height", GameState.saved_ride_height_mm / 1000.0)

	if car_builder.has_method("build_car"):
		car_builder.build_car()
	elif car_builder.has_method("rebuild_car"):
		car_builder.rebuild_car()
	elif car_builder.has_method("update_visuals"):
		car_builder.update_visuals()


func rebuild_dynamic_tuning_panels_after_preset():
	remove_dynamic_tuning_panel(gearbox_tuning_panel)
	remove_dynamic_tuning_panel(tire_tuning_panel)
	remove_dynamic_tuning_panel(suspension_tuning_panel)
	remove_dynamic_tuning_panel(engine_tuning_panel)
	remove_dynamic_tuning_panel(body_tuning_panel)

	gearbox_tuning_panel = null
	tire_tuning_panel = null
	suspension_tuning_panel = null
	engine_tuning_panel = null
	body_tuning_panel = null

	setup_gearbox_panel()
	setup_tire_panel()
	setup_suspension_panel()
	setup_engine_panel()
	setup_body_panel()

	hide_all_tuning_panels()


func remove_dynamic_tuning_panel(panel: Control):
	if panel == null:
		return

	var parent = panel.get_parent()

	if parent != null:
		parent.remove_child(panel)

	panel.queue_free()


func sync_aero_panel_after_preset():
	if aero_panel == null:
		return

	var ordered_nodes: Array = []
	collect_nodes_in_display_order(aero_panel, ordered_nodes)

	var last_label_text := ""

	for node in ordered_nodes:
		if node is Label:
			last_label_text = String(node.text)

		elif node is HSlider:
			var target_value = get_aero_value_for_label(last_label_text)

			if target_value != null:
				set_slider_value_without_signal(node, float(target_value))


func collect_nodes_in_display_order(node: Node, output: Array):
	output.append(node)

	for child in node.get_children():
		collect_nodes_in_display_order(child, output)


func get_aero_value_for_label(label_text: String):
	var label = label_text.to_lower()

	if label.find("front wing width") >= 0:
		return GameState.saved_front_wing_width

	if label.find("front wing chord") >= 0:
		return GameState.saved_front_wing_chord

	if label.find("front wing angle") >= 0:
		return GameState.saved_front_wing_angle

	if label.find("rear wing width") >= 0:
		return GameState.saved_rear_wing_width

	if label.find("rear wing chord") >= 0:
		return GameState.saved_rear_wing_chord

	if label.find("rear wing angle") >= 0:
		return GameState.saved_rear_wing_angle

	if label.find("wind speed") >= 0:
		return GameState.saved_wind_speed

	return null


func set_slider_value_without_signal(slider: HSlider, value: float):
	if slider == null:
		return

	if slider.has_method("set_value_no_signal"):
		slider.set_value_no_signal(value)
	else:
		slider.value = value


func show_preset_details(preset_name: String, preset: Dictionary):
	var preset_display_name = preset_name.capitalize()
	var body = preset["body"]
	var engine = preset["engine"]
	var gearbox = preset["gearbox"]
	var tires = preset["tires"]
	var suspension = preset["suspension"]
	var aero = preset["aero"]

	var top_speed_kmh := 0.0
	var grip_value := 0.0
	var mass_value := 0.0

	if car_design != null:
		top_speed_kmh = (car_design.top_speed / 10.0) * 3.6
		grip_value = car_design.grip
		mass_value = car_design.total_mass_kg

	if details_label != null:
		details_label.text = (
			String(preset["display_name"]).to_upper() + " PRESET\n\n"
			+ String(preset["description"]) + "\n\n"
			+ "CURRENT MODEL\n"
			+ "Top Speed: " + str(snapped(top_speed_kmh, 0.1)) + " km/h\n"
			+ "Grip: " + str(snapped(grip_value, 0.01)) + "\n"
			+ "Mass: " + str(snapped(mass_value, 0.1)) + " kg\n\n"
			+ "SETUP VALUES\n"
			+ "Body Mass: " + str(body["mass"]) + " kg\n"
			+ "Engine: " + str(engine["displacement"]) + "L / " + str(engine["cylinders"]) + " cyl\n"
			+ "Gear Ratio: " + str(gearbox["ratio"]) + "\n"
			+ "Tires: " + str(tires["width"]) + " mm\n"
			+ "Ride Height: " + str(suspension["ride_height"]) + " mm\n"
			+ "Aero Angles: F " + str(aero["front_angle"]) + "° / R " + str(aero["rear_angle"]) + "°\n\n"
			+ "Wind tunnel result cleared because the aero geometry changed. Run the wind tunnel again for measured aero coefficients."
		)


func setup_wind_tunnel_button():
	if left_vbox == null:
		return

	wind_tunnel_button = left_vbox.get_node_or_null("WindTunnelButton")

	if wind_tunnel_button == null:
		wind_tunnel_button = Button.new()
		wind_tunnel_button.name = "WindTunnelButton"
		wind_tunnel_button.text = "Wind Tunnel"
		left_vbox.add_child(wind_tunnel_button)

	wind_tunnel_button.custom_minimum_size = Vector2(0, 42)
	wind_tunnel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wind_tunnel_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	wind_tunnel_button.mouse_filter = Control.MOUSE_FILTER_STOP

	if has_method("make_button_readable"):
		make_button_readable(wind_tunnel_button, 18)

	if not wind_tunnel_button.pressed.is_connected(_on_wind_tunnel_pressed):
		wind_tunnel_button.pressed.connect(_on_wind_tunnel_pressed)


func _on_wind_tunnel_pressed():
	if GameState.has_method("set_wind_tunnel_return_scene"):
		GameState.set_wind_tunnel_return_scene("res://scenes/garage/garage.tscn")

		get_tree().change_scene_to_file("res://scenes/wind_tunnel/wind_tunnel_scene.tscn")




	if details_label != null:
		details_label.text = (
			"WIND TUNNEL\n\n"
			+ "Could not find the wind tunnel scene.\n\n"
			+ "Expected path:\n"
			+ "res://scenes/wind_tunnel/wind_tunnel_scene.tscn"
		)
