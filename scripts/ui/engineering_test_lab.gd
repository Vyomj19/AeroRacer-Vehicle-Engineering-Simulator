extends Control
var straight_line_result_label: Label = null
var straight_line_run_button: Button = null
var skidpad_result_label: Label = null
var skidpad_run_button: Button = null
var braking_result_label: Label = null
var braking_run_button: Button = null
var apply_suggested_setup_button: Button = null





class LineChart:
	extends Control

	var chart_title := "Metric"
	var metric_suffix := ""
	var lower_is_better := false
	var selected_index := -1

	var points: Array = []
	var labels: Array = []

	var bg_color := Color(0.018, 0.018, 0.026, 1.0)
	var grid_color := Color(0.18, 0.18, 0.22, 0.55)
	var axis_color := Color(0.55, 0.55, 0.62, 0.8)
	var line_color := Color(0.25, 0.75, 1.0, 1.0)
	var point_color := Color(0.95, 0.95, 1.0, 1.0)
	var best_color := Color(0.2, 1.0, 0.35, 1.0)
	var selected_color := Color(1.0, 0.85, 0.2, 1.0)
	var text_color := Color(0.9, 0.9, 0.95, 1.0)

	func _ready():
		custom_minimum_size = Vector2(500, 260)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_chart_data(new_title: String, new_points: Array, new_labels: Array, new_suffix: String, new_lower_is_better: bool, new_selected_index: int):
		chart_title = new_title
		points = new_points
		labels = new_labels
		metric_suffix = new_suffix
		lower_is_better = new_lower_is_better
		selected_index = new_selected_index
		queue_redraw()

	func _draw():
		var rect = Rect2(Vector2.ZERO, size)
		draw_rect(rect, bg_color, true)

		var font = get_theme_default_font()
		if font == null:
			return

		if points.size() == 0:
			draw_string(font, Vector2(18, 42), "No graph data available.", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, text_color)
			return

		var padding_left := 68.0
		var padding_right := 28.0
		var padding_top := 52.0
		var padding_bottom := 46.0

		var graph_left := padding_left
		var graph_top := padding_top
		var graph_right := size.x - padding_right
		var graph_bottom := size.y - padding_bottom
		var graph_width := graph_right - graph_left
		var graph_height := graph_bottom - graph_top

		if graph_width <= 20.0 or graph_height <= 20.0:
			return

		draw_string(font, Vector2(18, 30), chart_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, text_color)

		var min_value = points[0]
		var max_value = points[0]

		for value in points:
			min_value = min(min_value, value)
			max_value = max(max_value, value)

		if abs(max_value - min_value) < 0.0001:
			max_value += 1.0
			min_value -= 1.0

		draw_grid(graph_left, graph_top, graph_right, graph_bottom)
		draw_axis_labels(font, graph_left, graph_top, graph_bottom, min_value, max_value)

		var chart_points: Array = []

		for i in range(points.size()):
			var x_ratio := 0.0
			if points.size() > 1:
				x_ratio = float(i) / float(points.size() - 1)

			var y_ratio = (points[i] - min_value) / (max_value - min_value)
			var px = graph_left + x_ratio * graph_width
			var py = graph_bottom - y_ratio * graph_height
			chart_points.append(Vector2(px, py))

		if chart_points.size() >= 2:
			for i in range(chart_points.size() - 1):
				draw_line(chart_points[i], chart_points[i + 1], line_color, 3.0, true)

		var best_index = get_best_index()

		for i in range(chart_points.size()):
			var color = point_color
			var radius := 5.0

			if i == best_index:
				color = best_color
				radius = 7.0

			if i == selected_index:
				color = selected_color
				radius = 8.0

			draw_circle(chart_points[i], radius, color)

		for i in range(labels.size()):
			if i >= chart_points.size():
				continue

			if i == 0 or i == labels.size() - 1 or i == selected_index or i == best_index:
				draw_string(font, Vector2(chart_points[i].x - 14, graph_bottom + 24), labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)

		draw_legend(font, graph_right - 240, 24)

	func draw_grid(left: float, top: float, right: float, bottom: float):
		for i in range(6):
			var t = float(i) / 5.0
			var y = lerp(top, bottom, t)
			draw_line(Vector2(left, y), Vector2(right, y), grid_color, 1.0)

		for i in range(6):
			var t = float(i) / 5.0
			var x = lerp(left, right, t)
			draw_line(Vector2(x, top), Vector2(x, bottom), grid_color, 1.0)

		draw_line(Vector2(left, top), Vector2(left, bottom), axis_color, 1.5)
		draw_line(Vector2(left, bottom), Vector2(right, bottom), axis_color, 1.5)

	func draw_axis_labels(font, left: float, top: float, bottom: float, min_value: float, max_value: float):
		draw_string(font, Vector2(8, top + 6), format_value(max_value), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)
		draw_string(font, Vector2(8, bottom), format_value(min_value), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)

	func draw_legend(font, x: float, y: float):
		draw_circle(Vector2(x, y), 5.0, point_color)
		draw_string(font, Vector2(x + 12, y + 5), "Run", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)

		draw_circle(Vector2(x + 68, y), 6.0, best_color)
		draw_string(font, Vector2(x + 80, y + 5), "Best", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)

		draw_circle(Vector2(x + 146, y), 7.0, selected_color)
		draw_string(font, Vector2(x + 158, y + 5), "Selected", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)

	func get_best_index() -> int:
		if points.size() == 0:
			return -1

		var best_index := 0
		var best_value = points[0]

		for i in range(points.size()):
			if lower_is_better:
				if points[i] < best_value:
					best_value = points[i]
					best_index = i
			else:
				if points[i] > best_value:
					best_value = points[i]
					best_index = i

		return best_index

	func format_value(value: float) -> String:
		if abs(value) >= 100.0:
			return str(snapped(value, 0.1)) + metric_suffix
		if abs(value) >= 10.0:
			return str(snapped(value, 0.01)) + metric_suffix
		return str(snapped(value, 0.001)) + metric_suffix






class ScatterChart:
	extends Control

	var chart_title := "Correlation"
	var x_title := "X"
	var y_title := "Y"
	var x_suffix := ""
	var y_suffix := ""
	var y_lower_is_better := false
	var selected_pair_index := -1

	var pairs: Array = []

	var bg_color := Color(0.018, 0.018, 0.026, 1.0)
	var grid_color := Color(0.18, 0.18, 0.22, 0.55)
	var axis_color := Color(0.55, 0.55, 0.62, 0.8)
	var point_color := Color(0.95, 0.95, 1.0, 1.0)
	var best_color := Color(0.2, 1.0, 0.35, 1.0)
	var selected_color := Color(1.0, 0.85, 0.2, 1.0)
	var regression_color := Color(0.25, 0.75, 1.0, 0.9)
	var text_color := Color(0.9, 0.9, 0.95, 1.0)

	func _ready():
		custom_minimum_size = Vector2(500, 300)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_scatter_data(new_title: String, new_pairs: Array, new_x_title: String, new_y_title: String, new_x_suffix: String, new_y_suffix: String, new_y_lower_is_better: bool, new_selected_pair_index: int):
		chart_title = new_title
		pairs = new_pairs
		x_title = new_x_title
		y_title = new_y_title
		x_suffix = new_x_suffix
		y_suffix = new_y_suffix
		y_lower_is_better = new_y_lower_is_better
		selected_pair_index = new_selected_pair_index
		queue_redraw()

	func _draw():
		var rect = Rect2(Vector2.ZERO, size)
		draw_rect(rect, bg_color, true)

		var font = get_theme_default_font()
		if font == null:
			return

		if pairs.size() == 0:
			draw_string(font, Vector2(18, 42), "No correlation data available.", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, text_color)
			return

		var padding_left := 82.0
		var padding_right := 34.0
		var padding_top := 56.0
		var padding_bottom := 62.0

		var graph_left := padding_left
		var graph_top := padding_top
		var graph_right := size.x - padding_right
		var graph_bottom := size.y - padding_bottom

		if graph_right - graph_left <= 20.0 or graph_bottom - graph_top <= 20.0:
			return

		draw_string(font, Vector2(18, 30), chart_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, text_color)

		var ranges = get_ranges()
		var min_x = ranges["min_x"]
		var max_x = ranges["max_x"]
		var min_y = ranges["min_y"]
		var max_y = ranges["max_y"]

		draw_grid(graph_left, graph_top, graph_right, graph_bottom)
		draw_axis_labels(font, graph_left, graph_top, graph_right, graph_bottom, min_x, max_x, min_y, max_y)
		draw_regression_line(graph_left, graph_top, graph_right, graph_bottom, min_x, max_x, min_y, max_y)

		var best_index = get_best_y_index()

		for i in range(pairs.size()):
			var pair: Dictionary = pairs[i]
			var px = map_x(float(pair["x"]), graph_left, graph_right, min_x, max_x)
			var py = map_y(float(pair["y"]), graph_top, graph_bottom, min_y, max_y)

			var color = point_color
			var radius := 5.5

			if i == best_index:
				color = best_color
				radius = 7.5

			if i == selected_pair_index:
				color = selected_color
				radius = 8.5

			draw_circle(Vector2(px, py), radius, color)

			if i == selected_pair_index or i == best_index:
				draw_string(font, Vector2(px + 8, py - 8), str(pair["label"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, text_color)

		draw_legend(font, graph_right - 250, 24)

	func get_ranges() -> Dictionary:
		var min_x = float(pairs[0]["x"])
		var max_x = float(pairs[0]["x"])
		var min_y = float(pairs[0]["y"])
		var max_y = float(pairs[0]["y"])

		for pair in pairs:
			var x = float(pair["x"])
			var y = float(pair["y"])
			min_x = min(min_x, x)
			max_x = max(max_x, x)
			min_y = min(min_y, y)
			max_y = max(max_y, y)

		if abs(max_x - min_x) < 0.0001:
			max_x += 1.0
			min_x -= 1.0

		if abs(max_y - min_y) < 0.0001:
			max_y += 1.0
			min_y -= 1.0

		var x_margin = abs(max_x - min_x) * 0.08
		var y_margin = abs(max_y - min_y) * 0.08

		return {
			"min_x": min_x - x_margin,
			"max_x": max_x + x_margin,
			"min_y": min_y - y_margin,
			"max_y": max_y + y_margin
		}

	func draw_grid(left: float, top: float, right: float, bottom: float):
		for i in range(6):
			var t = float(i) / 5.0
			var y = lerp(top, bottom, t)
			draw_line(Vector2(left, y), Vector2(right, y), grid_color, 1.0)

		for i in range(6):
			var t = float(i) / 5.0
			var x = lerp(left, right, t)
			draw_line(Vector2(x, top), Vector2(x, bottom), grid_color, 1.0)

		draw_line(Vector2(left, top), Vector2(left, bottom), axis_color, 1.5)
		draw_line(Vector2(left, bottom), Vector2(right, bottom), axis_color, 1.5)

	func draw_axis_labels(font, left: float, top: float, right: float, bottom: float, min_x: float, max_x: float, min_y: float, max_y: float):
		draw_string(font, Vector2(8, top + 6), format_y_value(max_y), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, text_color)
		draw_string(font, Vector2(8, bottom), format_y_value(min_y), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, text_color)

		draw_string(font, Vector2(left, bottom + 24), format_x_value(min_x), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, text_color)
		draw_string(font, Vector2(right - 72, bottom + 24), format_x_value(max_x), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, text_color)

		draw_string(font, Vector2(left + 120, bottom + 48), x_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)
		draw_string(font, Vector2(8, top - 18), y_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)

	func draw_regression_line(left: float, top: float, right: float, bottom: float, min_x: float, max_x: float, min_y: float, max_y: float):
		if pairs.size() < 2:
			return

		var mean_x := 0.0
		var mean_y := 0.0

		for pair in pairs:
			mean_x += float(pair["x"])
			mean_y += float(pair["y"])

		mean_x /= float(pairs.size())
		mean_y /= float(pairs.size())

		var numerator := 0.0
		var denominator := 0.0

		for pair in pairs:
			var dx = float(pair["x"]) - mean_x
			var dy = float(pair["y"]) - mean_y
			numerator += dx * dy
			denominator += dx * dx

		if abs(denominator) < 0.000001:
			return

		var slope = numerator / denominator
		var intercept = mean_y - slope * mean_x

		var y1 = slope * min_x + intercept
		var y2 = slope * max_x + intercept

		var p1 = Vector2(map_x(min_x, left, right, min_x, max_x), map_y(y1, top, bottom, min_y, max_y))
		var p2 = Vector2(map_x(max_x, left, right, min_x, max_x), map_y(y2, top, bottom, min_y, max_y))

		draw_line(p1, p2, regression_color, 2.5, true)

	func draw_legend(font, x: float, y: float):
		draw_line(Vector2(x - 4, y), Vector2(x + 20, y), regression_color, 2.5)
		draw_string(font, Vector2(x + 28, y + 5), "Trend", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)

		draw_circle(Vector2(x + 96, y), 6.0, best_color)
		draw_string(font, Vector2(x + 108, y + 5), "Best Y", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)

		draw_circle(Vector2(x + 184, y), 7.0, selected_color)
		draw_string(font, Vector2(x + 196, y + 5), "Selected", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, text_color)

	func map_x(value: float, left: float, right: float, min_x: float, max_x: float) -> float:
		return left + ((value - min_x) / (max_x - min_x)) * (right - left)

	func map_y(value: float, top: float, bottom: float, min_y: float, max_y: float) -> float:
		return bottom - ((value - min_y) / (max_y - min_y)) * (bottom - top)

	func get_best_y_index() -> int:
		if pairs.size() == 0:
			return -1

		var best_index := 0
		var best_value = float(pairs[0]["y"])

		for i in range(pairs.size()):
			var value = float(pairs[i]["y"])
			if y_lower_is_better:
				if value < best_value:
					best_value = value
					best_index = i
			else:
				if value > best_value:
					best_value = value
					best_index = i

		return best_index

	func format_x_value(value: float) -> String:
		return format_value(value, x_suffix)

	func format_y_value(value: float) -> String:
		return format_value(value, y_suffix)

	func format_value(value: float, suffix: String) -> String:
		if abs(value) >= 100.0:
			return str(snapped(value, 0.1)) + suffix
		if abs(value) >= 10.0:
			return str(snapped(value, 0.01)) + suffix
		return str(snapped(value, 0.001)) + suffix






var history: Array = []
var selected_index := -1

var test_list_vbox: VBoxContainer = null

var selected_label: Label = null
var comparison_label: Label = null
var trends_label: Label = null
var status_label: Label = null
var insight_label: Label = null
var correlation_insight_label: Label = null
var sweep_result_label: Label = null
var sweep_status_label: Label = null

var chart_panel: PanelContainer = null
var chart: Control = null
var metric_dropdown: OptionButton = null

var correlation_panel: PanelContainer = null
var scatter_chart: Control = null
var x_metric_dropdown: OptionButton = null
var y_metric_dropdown: OptionButton = null

var sweep_panel: PanelContainer = null
var sweep_parameter_dropdown: OptionButton = null
var sweep_start_input: LineEdit = null
var sweep_end_input: LineEdit = null
var sweep_step_input: LineEdit = null
var sweep_rows: Array = []
var best_sweep_row: Dictionary = {}

const FONT_TITLE := 30
const FONT_SECTION_TITLE := 23
const FONT_BODY := 18
const FONT_HINT := 16
const FONT_STATUS := 16
const FONT_BUTTON := 17

func _ready():
	anchor_left = 0.0
	anchor_top = 0.0
	anchor_right = 1.0
	anchor_bottom = 1.0

	build_ui()
	load_history()
	populate_test_list()

	if history.size() > 0:
		var best_index = get_best_lap_index()
		if best_index >= 0:
			select_test(best_index)
		else:
			select_test(history.size() - 1)
	else:
		update_empty_state()
		update_visual_chart()
		update_correlation_chart()





func build_ui():
	var background = ColorRect.new()
	background.name = "Background"
	add_child(background)
	background.anchor_left = 0.0
	background.anchor_top = 0.0
	background.anchor_right = 1.0
	background.anchor_bottom = 1.0
	background.color = Color(0.02, 0.02, 0.028, 1.0)

	var root_margin = MarginContainer.new()
	root_margin.name = "RootMargin"
	add_child(root_margin)
	root_margin.anchor_left = 0.0
	root_margin.anchor_top = 0.0
	root_margin.anchor_right = 1.0
	root_margin.anchor_bottom = 1.0
	root_margin.add_theme_constant_override("margin_left", 18)
	root_margin.add_theme_constant_override("margin_top", 14)
	root_margin.add_theme_constant_override("margin_right", 18)
	root_margin.add_theme_constant_override("margin_bottom", 14)

	var main_vbox = VBoxContainer.new()
	root_margin.add_child(main_vbox)
	main_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_theme_constant_override("separation", 12)

	main_vbox.add_child(build_top_bar())

	var content_hbox = HBoxContainer.new()
	main_vbox.add_child(content_hbox)
	content_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_hbox.add_theme_constant_override("separation", 14)

	content_hbox.add_child(build_test_list_panel())
	content_hbox.add_child(build_analysis_panel())

func build_top_bar() -> Control:
	var panel = PanelContainer.new()
	panel.name = "TopBar"
	panel.custom_minimum_size = Vector2(0, 70)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	setup_panel_style(panel)

	var margin = MarginContainer.new()
	panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 10)

	var hbox = HBoxContainer.new()
	margin.add_child(hbox)
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 12)

	var title = Label.new()
	title.text = "AERORACER ENGINEERING TEST LAB"
	hbox.add_child(title)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	make_label(title, FONT_TITLE, true)

	var refresh_button = Button.new()
	refresh_button.text = "Refresh"
	hbox.add_child(refresh_button)
	refresh_button.custom_minimum_size = Vector2(110, 38)
	make_button(refresh_button)
	refresh_button.pressed.connect(_on_refresh_pressed)


	straight_line_run_button = Button.new()
	straight_line_run_button.text = "Straight-Line"
	hbox.add_child(straight_line_run_button)
	straight_line_run_button.custom_minimum_size = Vector2(150, 38)
	make_button(straight_line_run_button)
	straight_line_run_button.pressed.connect(run_straight_line_test)

	skidpad_run_button = Button.new()
	skidpad_run_button.text = "Skidpad"
	hbox.add_child(skidpad_run_button)
	skidpad_run_button.custom_minimum_size = Vector2(125, 38)
	make_button(skidpad_run_button)
	skidpad_run_button.pressed.connect(run_skidpad_test)

	braking_run_button = Button.new()
	braking_run_button.text = "Braking"
	hbox.add_child(braking_run_button)
	braking_run_button.custom_minimum_size = Vector2(125, 38)
	make_button(braking_run_button)
	braking_run_button.pressed.connect(run_braking_test)

	var quick_sim_button = Button.new()
	quick_sim_button.text = "Quick Sim"
	hbox.add_child(quick_sim_button)
	quick_sim_button.custom_minimum_size = Vector2(130, 38)
	make_button(quick_sim_button)
	quick_sim_button.pressed.connect(_on_quick_sim_pressed)

	apply_suggested_setup_button = Button.new()
	apply_suggested_setup_button.text = "Apply Setup"
	hbox.add_child(apply_suggested_setup_button)
	apply_suggested_setup_button.custom_minimum_size = Vector2(145, 38)
	make_button(apply_suggested_setup_button)
	apply_suggested_setup_button.disabled = true
	apply_suggested_setup_button.tooltip_text = "Select a real race with telemetry and diagnosis output."
	apply_suggested_setup_button.pressed.connect(_on_apply_suggested_setup_pressed)

	var export_button = Button.new()
	export_button.text = "Export CSV"
	hbox.add_child(export_button)
	export_button.custom_minimum_size = Vector2(130, 38)
	make_button(export_button)
	export_button.pressed.connect(_on_export_csv_pressed)

	var back_button = Button.new()
	back_button.text = "Back"
	hbox.add_child(back_button)
	back_button.custom_minimum_size = Vector2(100, 38)
	make_button(back_button)
	back_button.pressed.connect(_on_back_pressed)

	status_label = Label.new()
	status_label.text = "Ready."
	hbox.add_child(status_label)
	status_label.custom_minimum_size = Vector2(270, 0)
	make_label(status_label, FONT_STATUS, false)

	return panel

func build_test_list_panel() -> Control:
	var panel = PanelContainer.new()
	panel.name = "TestListPanel"
	panel.custom_minimum_size = Vector2(350, 0)
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_panel_style(panel)

	var margin = MarginContainer.new()
	panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)

	var title = Label.new()
	title.text = "SAVED TEST RUNS"
	vbox.add_child(title)
	make_label(title, FONT_SECTION_TITLE, true)

	var hint = Label.new()
	hint.text = "Select a run to inspect setup, aero, and race performance."
	vbox.add_child(hint)
	make_label(hint, FONT_HINT, false)

	var scroll = ScrollContainer.new()
	vbox.add_child(scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	test_list_vbox = VBoxContainer.new()
	scroll.add_child(test_list_vbox)
	test_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	test_list_vbox.add_theme_constant_override("separation", 8)

	return panel

func build_analysis_panel() -> Control:
	var panel = PanelContainer.new()
	panel.name = "AnalysisPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_panel_style(panel)

	var margin = MarginContainer.new()
	panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 14)

	var hbox = HBoxContainer.new()
	margin.add_child(hbox)
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 12)

	hbox.add_child(build_text_panel("SELECTED TEST", "Selected Test"))

	var right_vbox = VBoxContainer.new()
	hbox.add_child(right_vbox)
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 12)

	right_vbox.add_child(build_text_panel("COMPARISON", "Comparison"))

	var tabs = TabContainer.new()
	tabs.name = "AnalysisTabs"
	right_vbox.add_child(tabs)
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL

	tabs.add_child(build_visual_chart_panel())
	tabs.add_child(build_correlation_chart_panel())
	tabs.add_child(build_sweep_test_panel())
	tabs.add_child(build_straight_line_test_panel())
	tabs.add_child(build_skidpad_test_panel())
	tabs.add_child(build_braking_test_panel())
	tabs.add_child(build_text_panel("TREND ANALYSIS", "Trend Bars"))

	return panel

func build_text_panel(title_text: String, node_name: String = "") -> Control:
	var panel = PanelContainer.new()
	if node_name != "":
		panel.name = node_name
	else:
		panel.name = title_text

	panel.custom_minimum_size = Vector2(430, 0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_inner_panel_style(panel)

	var margin = MarginContainer.new()
	panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)

	var title = Label.new()
	title.text = title_text
	vbox.add_child(title)
	make_label(title, FONT_SECTION_TITLE, true)

	var scroll = ScrollContainer.new()
	vbox.add_child(scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var label = Label.new()
	scroll.add_child(label)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	make_label(label, FONT_BODY, false)

	if title_text == "SELECTED TEST":
		selected_label = label
	elif title_text == "COMPARISON":
		comparison_label = label
	elif title_text == "TREND ANALYSIS":
		trends_label = label

	return panel

func build_visual_chart_panel() -> Control:
	chart_panel = PanelContainer.new()
	chart_panel.name = "Run Graph"
	chart_panel.custom_minimum_size = Vector2(430, 420)
	chart_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chart_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_inner_panel_style(chart_panel)

	var margin = MarginContainer.new()
	chart_panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)

	var top_row = HBoxContainer.new()
	vbox.add_child(top_row)
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_theme_constant_override("separation", 10)

	var title = Label.new()
	title.text = "RUN TREND GRAPH"
	top_row.add_child(title)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	make_label(title, FONT_SECTION_TITLE, true)

	metric_dropdown = OptionButton.new()
	top_row.add_child(metric_dropdown)
	metric_dropdown.custom_minimum_size = Vector2(250, 40)
	metric_dropdown.add_theme_font_size_override("font_size", FONT_BUTTON)
	add_metric_options()

	if not metric_dropdown.item_selected.is_connected(_on_metric_selected):
		metric_dropdown.item_selected.connect(_on_metric_selected)

	chart = LineChart.new()
	vbox.add_child(chart)
	chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chart.custom_minimum_size = Vector2(480, 270)

	insight_label = Label.new()
	vbox.add_child(insight_label)
	insight_label.text = "Select a metric to see engineering trends."
	make_label(insight_label, FONT_HINT, false)

	return chart_panel

func build_correlation_chart_panel() -> Control:
	correlation_panel = PanelContainer.new()
	correlation_panel.name = "Correlation"
	correlation_panel.custom_minimum_size = Vector2(430, 430)
	correlation_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	correlation_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_inner_panel_style(correlation_panel)

	var margin = MarginContainer.new()
	correlation_panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)

	var title = Label.new()
	title.text = "CORRELATION GRAPH"
	vbox.add_child(title)
	make_label(title, FONT_SECTION_TITLE, true)

	var dropdown_row = HBoxContainer.new()
	vbox.add_child(dropdown_row)
	dropdown_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dropdown_row.add_theme_constant_override("separation", 10)

	var x_label = Label.new()
	x_label.text = "X:"
	dropdown_row.add_child(x_label)
	x_label.custom_minimum_size = Vector2(26, 0)
	make_label(x_label, FONT_HINT, true)

	x_metric_dropdown = OptionButton.new()
	dropdown_row.add_child(x_metric_dropdown)
	x_metric_dropdown.custom_minimum_size = Vector2(210, 40)
	x_metric_dropdown.add_theme_font_size_override("font_size", FONT_BUTTON)

	var y_label = Label.new()
	y_label.text = "Y:"
	dropdown_row.add_child(y_label)
	y_label.custom_minimum_size = Vector2(26, 0)
	make_label(y_label, FONT_HINT, true)

	y_metric_dropdown = OptionButton.new()
	dropdown_row.add_child(y_metric_dropdown)
	y_metric_dropdown.custom_minimum_size = Vector2(210, 40)
	y_metric_dropdown.add_theme_font_size_override("font_size", FONT_BUTTON)

	add_correlation_metric_options()

	if not x_metric_dropdown.item_selected.is_connected(_on_correlation_metric_selected):
		x_metric_dropdown.item_selected.connect(_on_correlation_metric_selected)

	if not y_metric_dropdown.item_selected.is_connected(_on_correlation_metric_selected):
		y_metric_dropdown.item_selected.connect(_on_correlation_metric_selected)

	scatter_chart = ScatterChart.new()
	vbox.add_child(scatter_chart)
	scatter_chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scatter_chart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scatter_chart.custom_minimum_size = Vector2(480, 290)

	correlation_insight_label = Label.new()
	vbox.add_child(correlation_insight_label)
	correlation_insight_label.text = "Choose setup and performance metrics to inspect correlation."
	make_label(correlation_insight_label, FONT_HINT, false)

	return correlation_panel

func build_straight_line_test_panel() -> Control:
	var panel = PanelContainer.new()
	panel.name = "Straight-Line Test"
	panel.custom_minimum_size = Vector2(430, 430)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_inner_panel_style(panel)

	var margin = MarginContainer.new()
	panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)

	var title = Label.new()
	title.text = "STRAIGHT-LINE ACCELERATION TEST"
	vbox.add_child(title)
	make_label(title, FONT_SECTION_TITLE, true)

	var hint = Label.new()
	hint.text = "Simulates your selected car from rest using the current force-based acceleration model."
	vbox.add_child(hint)
	make_label(hint, FONT_HINT, false)

	var run_button = Button.new()
	run_button.text = "Run Straight-Line Test"
	vbox.add_child(run_button)
	run_button.custom_minimum_size = Vector2(260, 44)
	make_button(run_button)
	run_button.pressed.connect(run_straight_line_test)

	var scroll = ScrollContainer.new()
	vbox.add_child(scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	straight_line_result_label = Label.new()
	scroll.add_child(straight_line_result_label)
	straight_line_result_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	straight_line_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	make_label(straight_line_result_label, FONT_BODY, false)
	straight_line_result_label.text = "Straight-Line Test: Not run yet.\n\nUse this to measure 0-60, 0-100, 0-160, distance, max acceleration, and top speed reached."

	return panel


func build_skidpad_test_panel() -> Control:
	var panel = PanelContainer.new()
	panel.name = "Skidpad Test"
	panel.custom_minimum_size = Vector2(430, 430)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_inner_panel_style(panel)

	var margin = MarginContainer.new()
	panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)

	var title = Label.new()
	title.text = "SKIDPAD / CORNERING TEST"
	vbox.add_child(title)
	make_label(title, FONT_SECTION_TITLE, true)

	var hint = Label.new()
	hint.text = "Runs a controlled constant-radius cornering simulation to measure lateral grip, downforce, tire setup, mass penalty, and stability."
	vbox.add_child(hint)
	make_label(hint, FONT_HINT, false)

	var run_button = Button.new()
	run_button.text = "Run Skidpad Test"
	vbox.add_child(run_button)
	run_button.custom_minimum_size = Vector2(230, 44)
	make_button(run_button)
	run_button.pressed.connect(run_skidpad_test)

	var scroll = ScrollContainer.new()
	vbox.add_child(scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	skidpad_result_label = Label.new()
	scroll.add_child(skidpad_result_label)
	skidpad_result_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skidpad_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	make_label(skidpad_result_label, FONT_BODY, false)
	skidpad_result_label.text = "Skidpad Test: Not run yet.\n\nUse this to measure max cornering speed, lateral G, grip usage, downforce effect, handling balance, and cornering score."

	return panel


func build_braking_test_panel() -> Control:
	var panel = PanelContainer.new()
	panel.name = "Braking Test"
	panel.custom_minimum_size = Vector2(430, 430)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_inner_panel_style(panel)

	var margin = MarginContainer.new()
	panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 10)

	var title = Label.new()
	title.text = "BRAKING PERFORMANCE TEST"
	vbox.add_child(title)
	make_label(title, FONT_SECTION_TITLE, true)

	var hint = Label.new()
	hint.text = "Runs controlled 100-0 and 160-0 braking simulations to measure stopping distance, braking time, peak braking G, tire usage, aero drag, downforce, mass penalty, and stability."
	vbox.add_child(hint)
	make_label(hint, FONT_HINT, false)

	var run_button = Button.new()
	run_button.text = "Run Braking Test"
	vbox.add_child(run_button)
	run_button.custom_minimum_size = Vector2(230, 44)
	make_button(run_button)
	run_button.pressed.connect(run_braking_test)

	var scroll = ScrollContainer.new()
	vbox.add_child(scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	braking_result_label = Label.new()
	scroll.add_child(braking_result_label)
	braking_result_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	braking_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	make_label(braking_result_label, FONT_BODY, false)
	braking_result_label.text = "Braking Test: Not run yet.\n\nUse this to measure 100-0, 160-0, stopping distance, peak braking G, brake grip usage, stability, and brake score."

	return panel

func build_sweep_test_panel() -> Control:
	sweep_panel = PanelContainer.new()
	sweep_panel.name = "Sweep Test"
	sweep_panel.custom_minimum_size = Vector2(430, 430)
	sweep_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sweep_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	setup_inner_panel_style(sweep_panel)

	var margin = MarginContainer.new()
	sweep_panel.add_child(margin)
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	margin.add_child(vbox)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)

	var title = Label.new()
	title.text = "AUTOMATED SETUP SWEEP"
	vbox.add_child(title)
	make_label(title, FONT_SECTION_TITLE, true)

	var controls = HBoxContainer.new()
	vbox.add_child(controls)
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_theme_constant_override("separation", 8)

	sweep_parameter_dropdown = OptionButton.new()
	controls.add_child(sweep_parameter_dropdown)
	sweep_parameter_dropdown.custom_minimum_size = Vector2(205, 40)
	sweep_parameter_dropdown.add_theme_font_size_override("font_size", FONT_BUTTON)
	add_sweep_parameter_options()

	sweep_start_input = make_sweep_input("Start")
	controls.add_child(sweep_start_input)

	sweep_end_input = make_sweep_input("End")
	controls.add_child(sweep_end_input)

	sweep_step_input = make_sweep_input("Step")
	controls.add_child(sweep_step_input)

	var button_row = HBoxContainer.new()
	vbox.add_child(button_row)
	button_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button_row.add_theme_constant_override("separation", 10)

	var run_button = Button.new()
	run_button.text = "Run Sweep"
	button_row.add_child(run_button)
	run_button.custom_minimum_size = Vector2(140, 42)
	make_button(run_button)
	run_button.pressed.connect(_on_run_sweep_pressed)

	var apply_button = Button.new()
	apply_button.text = "Apply Best Setup"
	button_row.add_child(apply_button)
	apply_button.custom_minimum_size = Vector2(190, 42)
	make_button(apply_button)
	apply_button.pressed.connect(_on_apply_best_sweep_pressed)

	var quick_sim_button = Button.new()
	quick_sim_button.text = "Quick Sim Current"
	button_row.add_child(quick_sim_button)
	quick_sim_button.custom_minimum_size = Vector2(180, 42)
	make_button(quick_sim_button)
	quick_sim_button.pressed.connect(_on_quick_sim_pressed)

	var reset_button = Button.new()
	reset_button.text = "Reset Range"
	button_row.add_child(reset_button)
	reset_button.custom_minimum_size = Vector2(140, 42)
	make_button(reset_button)
	reset_button.pressed.connect(_on_reset_sweep_range_pressed)

	sweep_status_label = Label.new()
	sweep_status_label.text = "Run a sweep to estimate the best setup range."
	vbox.add_child(sweep_status_label)
	make_label(sweep_status_label, FONT_HINT, false)

	var scroll = ScrollContainer.new()
	vbox.add_child(scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	sweep_result_label = Label.new()
	scroll.add_child(sweep_result_label)
	sweep_result_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sweep_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	make_label(sweep_result_label, FONT_BODY, false)
	sweep_result_label.text = build_sweep_intro_text()

	if not sweep_parameter_dropdown.item_selected.is_connected(_on_sweep_parameter_selected):
		sweep_parameter_dropdown.item_selected.connect(_on_sweep_parameter_selected)

	set_sweep_defaults_from_selected_parameter()

	return sweep_panel

func make_sweep_input(placeholder: String) -> LineEdit:
	var input = LineEdit.new()
	input.placeholder_text = placeholder
	input.custom_minimum_size = Vector2(85, 40)
	input.add_theme_font_size_override("font_size", FONT_BUTTON)
	return input





func add_metric_options():
	if metric_dropdown == null:
		return

	metric_dropdown.clear()

	add_metric_option("Best Lap", "best_lap", "Best Lap Time vs Run", " s", true)
	add_metric_option("Max Speed", "max_speed_kmh", "Max Speed vs Run", " km/h", false)
	add_metric_option("CdA", "cda_m2", "Drag Area CdA vs Run", " m²", true)
	add_metric_option("ClA", "cla_m2", "Downforce Area ClA vs Run", " m²", false)
	add_metric_option("Race Grip", "race_grip", "Race Grip vs Run", "", false)
	add_metric_option("Total Mass", "total_mass_kg", "Total Mass vs Run", " kg", true)
	add_metric_option("Gear Ratio", "gear_ratio", "Gear Ratio vs Run", "", false)
	add_metric_option("Tire Width", "tire_width_mm", "Tire Width vs Run", " mm", false)
	add_metric_option("Rear Wing Angle", "rear_wing_angle", "Rear Wing Angle vs Run", "°", false)
	add_metric_option("100-0 Distance", "braking_distance_100_0_m", "100-0 Braking Distance vs Run", " m", true)
	add_metric_option("160-0 Distance", "braking_distance_160_0_m", "160-0 Braking Distance vs Run", " m", true)
	add_metric_option("Peak Braking G", "peak_braking_g", "Peak Braking G vs Run", " g", false)
	add_metric_option("Brake Score", "brake_score", "Brake Score vs Run", " / 100", false)
	add_metric_option("Avg Grip Usage", "average_grip_usage", "Average Grip Usage vs Run", "", false)
	add_metric_option("Max Grip Usage", "max_grip_usage", "Max Grip Usage vs Run", "", false)
	add_metric_option("Avg Slip Angle", "average_slip_angle_deg", "Average Slip Angle vs Run", "°", true)
	add_metric_option("Max Slip Angle", "max_slip_angle_deg", "Max Slip Angle vs Run", "°", true)
	add_metric_option("Peak Acceleration", "peak_acceleration_mps2", "Peak Acceleration vs Run", " m/s²", false)
	add_metric_option("Peak Race Braking", "peak_braking_mps2", "Peak Race Braking vs Run", " m/s²", false)
	add_metric_option("Avg Downforce", "average_downforce_n", "Average Downforce vs Run", " N", false)
	add_metric_option("Avg Drag Force", "average_drag_force_n", "Average Drag Force vs Run", " N", true)
	add_metric_option("Avg Throttle", "average_throttle_input", "Average Throttle Input vs Run", "", false)
	add_metric_option("Avg Brake Input", "average_brake_input", "Average Brake Input vs Run", "", false)

	add_metric_option("Sector 1 Time", "sector_1_time", "Sector 1 Time vs Run", " s", true)
	add_metric_option("Sector 2 Time", "sector_2_time", "Sector 2 Time vs Run", " s", true)
	add_metric_option("Sector 3 Time", "sector_3_time", "Sector 3 Time vs Run", " s", true)
	add_metric_option("Sector 4 Time", "sector_4_time", "Sector 4 Time vs Run", " s", true)
	add_metric_option("Sector 1 Avg Speed", "sector_1_avg_speed_kmh", "Sector 1 Average Speed vs Run", " km/h", false)
	add_metric_option("Sector 2 Avg Speed", "sector_2_avg_speed_kmh", "Sector 2 Average Speed vs Run", " km/h", false)
	add_metric_option("Sector 3 Avg Speed", "sector_3_avg_speed_kmh", "Sector 3 Average Speed vs Run", " km/h", false)
	add_metric_option("Sector 4 Avg Speed", "sector_4_avg_speed_kmh", "Sector 4 Average Speed vs Run", " km/h", false)
	add_metric_option("Sector 1 Grip", "sector_1_avg_grip_usage", "Sector 1 Average Grip Usage vs Run", "", false)
	add_metric_option("Sector 2 Grip", "sector_2_avg_grip_usage", "Sector 2 Average Grip Usage vs Run", "", false)
	add_metric_option("Sector 3 Grip", "sector_3_avg_grip_usage", "Sector 3 Average Grip Usage vs Run", "", false)
	add_metric_option("Sector 4 Grip", "sector_4_avg_grip_usage", "Sector 4 Average Grip Usage vs Run", "", false)

	metric_dropdown.select(0)

func add_metric_option(label: String, key: String, title: String, suffix: String, lower_is_better: bool):
	var index = metric_dropdown.item_count
	metric_dropdown.add_item(label)
	metric_dropdown.set_item_metadata(index, {
		"key": key,
		"title": title,
		"suffix": suffix,
		"lower_is_better": lower_is_better
	})

func add_correlation_metric_options():
	if x_metric_dropdown == null or y_metric_dropdown == null:
		return

	x_metric_dropdown.clear()
	y_metric_dropdown.clear()

	add_dropdown_metric(x_metric_dropdown, "CdA", "cda_m2", "CdA", " m²", true)
	add_dropdown_metric(x_metric_dropdown, "ClA", "cla_m2", "ClA", " m²", false)
	add_dropdown_metric(x_metric_dropdown, "Total Mass", "total_mass_kg", "Total Mass", " kg", true)
	add_dropdown_metric(x_metric_dropdown, "Gear Ratio", "gear_ratio", "Gear Ratio", "", false)
	add_dropdown_metric(x_metric_dropdown, "Tire Width", "tire_width_mm", "Tire Width", " mm", false)
	add_dropdown_metric(x_metric_dropdown, "Rear Wing Angle", "rear_wing_angle", "Rear Wing Angle", "°", false)
	add_dropdown_metric(x_metric_dropdown, "Ride Height", "ride_height_mm", "Ride Height", " mm", true)
	add_dropdown_metric(x_metric_dropdown, "Engine Power", "engine_power_hp", "Engine Power", " hp", false)
	add_dropdown_metric(x_metric_dropdown, "Avg Grip Usage", "average_grip_usage", "Avg Grip Usage", "", false)
	add_dropdown_metric(x_metric_dropdown, "Max Grip Usage", "max_grip_usage", "Max Grip Usage", "", false)
	add_dropdown_metric(x_metric_dropdown, "Avg Slip Angle", "average_slip_angle_deg", "Avg Slip Angle", "°", true)
	add_dropdown_metric(x_metric_dropdown, "Avg Downforce", "average_downforce_n", "Avg Downforce", " N", false)
	add_dropdown_metric(x_metric_dropdown, "Avg Drag Force", "average_drag_force_n", "Avg Drag Force", " N", true)
	add_dropdown_metric(x_metric_dropdown, "Sector 1 Avg Speed", "sector_1_avg_speed_kmh", "Sector 1 Avg Speed", " km/h", false)
	add_dropdown_metric(x_metric_dropdown, "Sector 2 Avg Grip", "sector_2_avg_grip_usage", "Sector 2 Avg Grip", "", false)
	add_dropdown_metric(x_metric_dropdown, "Sector 3 Avg Brake", "sector_3_avg_brake", "Sector 3 Avg Brake", "", true)
	add_dropdown_metric(x_metric_dropdown, "Sector 4 Avg Slip", "sector_4_avg_slip_angle_deg", "Sector 4 Avg Slip", "°", true)

	add_dropdown_metric(y_metric_dropdown, "Best Lap", "best_lap", "Best Lap", " s", true)
	add_dropdown_metric(y_metric_dropdown, "Max Speed", "max_speed_kmh", "Max Speed", " km/h", false)
	add_dropdown_metric(y_metric_dropdown, "Average Speed", "average_speed_kmh", "Average Speed", " km/h", false)
	add_dropdown_metric(y_metric_dropdown, "Race Grip", "race_grip", "Race Grip", "", false)
	add_dropdown_metric(y_metric_dropdown, "100-0 Distance", "braking_distance_100_0_m", "100-0 Distance", " m", true)
	add_dropdown_metric(y_metric_dropdown, "Peak Braking G", "peak_braking_g", "Peak Braking G", " g", false)
	add_dropdown_metric(y_metric_dropdown, "Brake Score", "brake_score", "Brake Score", " / 100", false)
	add_dropdown_metric(y_metric_dropdown, "Avg Grip Usage", "average_grip_usage", "Avg Grip Usage", "", false)
	add_dropdown_metric(y_metric_dropdown, "Max Grip Usage", "max_grip_usage", "Max Grip Usage", "", false)
	add_dropdown_metric(y_metric_dropdown, "Avg Slip Angle", "average_slip_angle_deg", "Avg Slip Angle", "°", true)
	add_dropdown_metric(y_metric_dropdown, "Max Slip Angle", "max_slip_angle_deg", "Max Slip Angle", "°", true)
	add_dropdown_metric(y_metric_dropdown, "Peak Acceleration", "peak_acceleration_mps2", "Peak Acceleration", " m/s²", false)
	add_dropdown_metric(y_metric_dropdown, "Peak Race Braking", "peak_braking_mps2", "Peak Race Braking", " m/s²", false)
	add_dropdown_metric(y_metric_dropdown, "Avg Downforce", "average_downforce_n", "Avg Downforce", " N", false)
	add_dropdown_metric(y_metric_dropdown, "Avg Drag Force", "average_drag_force_n", "Avg Drag Force", " N", true)
	add_dropdown_metric(y_metric_dropdown, "Sector 1 Time", "sector_1_time", "Sector 1 Time", " s", true)
	add_dropdown_metric(y_metric_dropdown, "Sector 2 Time", "sector_2_time", "Sector 2 Time", " s", true)
	add_dropdown_metric(y_metric_dropdown, "Sector 3 Time", "sector_3_time", "Sector 3 Time", " s", true)
	add_dropdown_metric(y_metric_dropdown, "Sector 4 Time", "sector_4_time", "Sector 4 Time", " s", true)

	x_metric_dropdown.select(0)
	y_metric_dropdown.select(0)

func add_dropdown_metric(dropdown: OptionButton, label: String, key: String, title: String, suffix: String, lower_is_better: bool):
	var index = dropdown.item_count
	dropdown.add_item(label)
	dropdown.set_item_metadata(index, {
		"key": key,
		"title": title,
		"suffix": suffix,
		"lower_is_better": lower_is_better
	})

func add_sweep_parameter_options():
	if sweep_parameter_dropdown == null:
		return

	sweep_parameter_dropdown.clear()

	add_sweep_parameter("Rear Wing Angle", "rear_wing_angle", "Rear Wing Angle", "°", 4.0, 18.0, 2.0, ["aero"], ["rear_wing_angle", "rear_angle", "rearWingAngle"])
	add_sweep_parameter("Front Wing Angle", "front_wing_angle", "Front Wing Angle", "°", 2.0, 16.0, 2.0, ["aero"], ["front_wing_angle", "front_angle", "frontWingAngle"])
	add_sweep_parameter("Gear Ratio", "gear_ratio", "Gear Ratio", "", 0.75, 1.35, 0.10, ["gearbox"], ["gear_ratio", "final_drive_ratio", "ratio"])
	add_sweep_parameter("Tire Width", "tire_width_mm", "Tire Width", " mm", 180.0, 320.0, 20.0, ["tires", "tire"], ["tire_width_mm", "width_mm", "tire_width"])
	add_sweep_parameter("Ride Height", "ride_height_mm", "Ride Height", " mm", 55.0, 115.0, 10.0, ["suspension"], ["ride_height_mm", "ride_height", "height_mm"])
	add_sweep_parameter("Body Mass", "body_mass_kg", "Body Mass", " kg", 450.0, 850.0, 50.0, ["body"], ["chassis_mass_kg", "body_mass_kg", "mass_kg", "mass"])
	add_sweep_parameter("Engine Power", "engine_power_hp", "Engine Power", " hp", 180.0, 520.0, 40.0, ["engine"], ["engine_power_hp", "power_hp", "horsepower", "hp"])

	sweep_parameter_dropdown.select(0)

func add_sweep_parameter(label: String, key: String, title: String, suffix: String, default_start: float, default_end: float, default_step: float, subsystem_names: Array, property_names: Array):
	var index = sweep_parameter_dropdown.item_count
	sweep_parameter_dropdown.add_item(label)
	sweep_parameter_dropdown.set_item_metadata(index, {
		"key": key,
		"title": title,
		"suffix": suffix,
		"default_start": default_start,
		"default_end": default_end,
		"default_step": default_step,
		"subsystem_names": subsystem_names,
		"property_names": property_names
	})





func load_history():
	
	
	
	
	history = []

	if GameState.has_method("get_race_test_history"):
		var loaded_history = GameState.get_race_test_history()

		if loaded_history is Array:
			history = loaded_history.duplicate(true)
		else:
			history = []
	else:
		history = []

	if status_label != null:
		status_label.text = "Loaded " + str(history.size()) + " saved test(s)."

	if history.size() > 0:
		print(history[0].keys())

func populate_test_list():
	if test_list_vbox == null:
		return

	for child in test_list_vbox.get_children():
		child.queue_free()

	if history.size() == 0:
		var no_tests_label = Label.new()
		no_tests_label.text = "No saved race tests yet.\n\nRun a race, finish it, and save the result first."
		test_list_vbox.add_child(no_tests_label)
		make_label(no_tests_label, FONT_BODY, false)
		return

	for i in range(history.size()):
		var test = history[i]
		var button = Button.new()

		button.text = build_history_button_text(test, i)

		button.custom_minimum_size = Vector2(0, 108)
		make_button(button)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT

		var index_copy = i
		button.pressed.connect(func(): select_test(index_copy))

		test_list_vbox.add_child(button)


func build_history_button_text(test: Dictionary, index: int) -> String:
	var test_number = get_int(test, "test_number", index + 1)
	var result_type = get_history_test_display_type(test)

	if is_straight_line_result(test):
		return (
			"Run #" + str(test_number) + "  [" + result_type + "]"
			+ "\n0-100 km/h: " + format_test_time(test.get("time_100_kmh", -1.0))
			+ "\n0-160 km/h: " + format_test_time(test.get("time_160_kmh", -1.0))
			+ "\nMax Speed: " + format_number(get_float(test, "max_speed_kmh", -1.0), 0.1, " km/h")
		)

	if is_skidpad_result(test):
		return (
			"Run #" + str(test_number) + "  [" + result_type + "]"
			+ "\nMax Corner Speed: " + format_number(get_float(test, "max_cornering_speed_kmh", -1.0), 0.1, " km/h")
			+ "\nLateral G: " + format_number(get_float(test, "max_lateral_g", -1.0), 0.01, " g")
			+ "\nCornering Score: " + format_number(get_float(test, "cornering_score", -1.0), 0.1, " / 100")
		)

	if is_braking_result(test):
		return (
			"Run #" + str(test_number) + "  [" + result_type + "]"
			+ "\n100-0 Distance: " + format_number(get_float(test, "braking_distance_100_0_m", -1.0), 0.1, " m")
			+ "\n160-0 Distance: " + format_number(get_float(test, "braking_distance_160_0_m", -1.0), 0.1, " m")
			+ "\nPeak Braking G: " + format_number(get_float(test, "peak_braking_g", -1.0), 0.01, " g")
		)

	var best_lap = get_float(test, "best_lap", -1.0)
	var max_speed = get_float(test, "max_speed_kmh", -1.0)
	var cda = get_float(test, "cda_m2", -1.0)
	var cla = get_float(test, "cla_m2", -1.0)

	var button_text = (
		"Run #" + str(test_number) + "  [" + result_type + "]"
		+ "\nBest Lap: " + format_time(best_lap)
		+ "\nMax Speed: " + format_number(max_speed, 0.1, " km/h")
		+ "\nCdA: " + format_number(cda, 0.001, " m²")
		+ " | ClA: " + format_number(cla, 0.001, " m²")
	)

	if has_race_telemetry(test):
		button_text += "\nGrip Use: " + telemetry_fraction_percent(test, "average_grip_usage", -1.0)
		button_text += " | Slip: " + format_number(get_float(test, "average_slip_angle_deg", -1.0), 0.1, "°")

	return button_text


func get_history_test_display_type(test: Dictionary) -> String:
	var explicit_type = get_string_value(test, "result_type", "")

	if explicit_type != "" and explicit_type.to_lower() != "real race":
		return explicit_type

	var test_type = str(test.get("test_type", "")).to_lower()
	var test_category = str(test.get("test_category", "")).to_lower()
	var track_name = str(test.get("track_name", "")).to_lower()
	var source_text = str(test.get("source", "")).to_lower()

	if test_type.find("straight") >= 0 or track_name.find("straight") >= 0:
		return "Straight-Line Test"

	if test.has("time_60_kmh") or test.has("time_100_kmh") or test.has("time_160_kmh"):
		return "Straight-Line Test"

	if test_type.find("skidpad") >= 0 or test_type.find("cornering") >= 0 or track_name.find("skidpad") >= 0:
		return "Skidpad Test"

	if test.has("max_lateral_g") or test.has("cornering_score"):
		return "Skidpad Test"

	if test_type.find("braking") >= 0 or test_type.find("brake") >= 0 or track_name.find("braking") >= 0 or track_name.find("brake") >= 0:
		return "Braking Test"

	if test.has("braking_distance_100_0_m") or test.has("braking_distance_160_0_m") or test.has("peak_braking_g"):
		return "Braking Test"

	if test_type.find("quick") >= 0 or source_text.find("quick") >= 0 or test_category.find("simulation") >= 0:
		return "Quick Sim"

	if test_type.find("sweep") >= 0 or source_text.find("sweep") >= 0:
		return "Setup Sweep"

	return "Real Race"


func is_straight_line_result(test: Dictionary) -> bool:
	var test_type = str(test.get("test_type", "")).to_lower()
	var track_name = str(test.get("track_name", "")).to_lower()

	if test_type.find("straight") >= 0:
		return true
	if track_name.find("straight") >= 0:
		return true
	if test.has("time_60_kmh") or test.has("time_100_kmh") or test.has("time_160_kmh"):
		return true

	return false


func is_skidpad_result(test: Dictionary) -> bool:
	var test_type = str(test.get("test_type", "")).to_lower()
	var track_name = str(test.get("track_name", "")).to_lower()

	if test_type.find("skidpad") >= 0:
		return true
	if test_type.find("cornering") >= 0:
		return true
	if track_name.find("skidpad") >= 0:
		return true
	if test.has("max_lateral_g") or test.has("cornering_score"):
		return true

	return false


func is_braking_result(test: Dictionary) -> bool:
	var test_type = str(test.get("test_type", "")).to_lower()
	var track_name = str(test.get("track_name", "")).to_lower()

	if test_type.find("braking") >= 0:
		return true
	if test_type.find("brake") >= 0:
		return true
	if track_name.find("braking") >= 0:
		return true
	if track_name.find("brake") >= 0:
		return true
	if test.has("braking_distance_100_0_m") or test.has("braking_distance_160_0_m") or test.has("peak_braking_g"):
		return true

	return false

func update_empty_state():
	if selected_label != null:
		selected_label.text = "No saved test selected."
	if comparison_label != null:
		comparison_label.text = "No comparison available."
	if trends_label != null:
		trends_label.text = "No trend data available."
	if insight_label != null:
		insight_label.text = "No saved race tests yet."
	if correlation_insight_label != null:
		correlation_insight_label.text = "No saved race tests yet."
	if sweep_result_label != null:
		sweep_result_label.text = build_sweep_intro_text()

	if apply_suggested_setup_button != null:
		apply_suggested_setup_button.disabled = true
		apply_suggested_setup_button.tooltip_text = "Select a real race with telemetry and diagnosis output."





func select_test(index: int):
	if index < 0 or index >= history.size():
		return

	selected_index = index
	var test = history[index]

	if selected_label != null:
		selected_label.text = build_selected_test_text(test, index)
	if comparison_label != null:
		comparison_label.text = build_comparison_text(index)
	if trends_label != null:
		trends_label.text = build_trends_text()

	update_visual_chart()
	update_correlation_chart()

	if sweep_rows.size() == 0 and sweep_result_label != null:
		sweep_result_label.text = build_sweep_intro_text()

	update_apply_suggested_setup_button_state(test)

	if status_label != null:
		status_label.text = "Selected Run #" + str(get_int(test, "test_number", index + 1))

func build_selected_test_text(test: Dictionary, index: int) -> String:
	if is_straight_line_result(test):
		return build_straight_line_selected_text(test, index)

	if is_skidpad_result(test):
		return build_skidpad_selected_text(test, index)

	if is_braking_result(test):
		return build_braking_selected_text(test, index)

	var text := ""

	text += "RUN INFO\n"
	text += "-------------------------\n"
	text += "Run #: " + str(get_int(test, "test_number", index + 1)) + "\n"
	text += "Result Type: " + get_string_value(test, "result_type", get_string_value(test, "source", "Real Race")) + "\n"
	text += "Total Time: " + format_time(get_float(test, "total_time", -1.0)) + "\n"
	text += "Best Lap: " + format_time(get_float(test, "best_lap", -1.0)) + "\n"
	text += "Max Speed: " + format_number(get_float(test, "max_speed_kmh", -1.0), 0.1, " km/h") + "\n"
	text += "Average Speed: " + format_number(get_float(test, "average_speed_kmh", -1.0), 0.1, " km/h") + "\n"
	text += "Race Grip: " + format_number(get_float(test, "race_grip", -1.0), 0.01, "") + "\n"
	text += "Total Mass: " + format_number(get_float(test, "total_mass_kg", -1.0), 0.1, " kg") + "\n\n"

	text += "AERODYNAMICS\n"
	text += "-------------------------\n"
	text += "Cd: " + format_number(get_float(test, "cd", -1.0), 0.001, "") + "\n"
	text += "C Downforce: " + format_number(get_float(test, "c_downforce", -1.0), 0.001, "") + "\n"
	text += "CdA: " + format_number(get_float(test, "cda_m2", -1.0), 0.001, " m²") + "\n"
	text += "ClA: " + format_number(get_float(test, "cla_m2", -1.0), 0.001, " m²") + "\n"
	text += "Front Aero Balance: " + format_number(get_float(test, "front_aero_balance_percent", -1.0), 0.1, "%") + "\n"
	text += "Aero Efficiency: " + format_number(get_float(test, "aero_efficiency", -1.0), 0.01, "") + "\n"
	text += "Front Wing Angle: " + format_number(get_float(test, "front_wing_angle", -999999.0), 0.1, "°") + "\n"
	text += "Rear Wing Angle: " + format_number(get_float(test, "rear_wing_angle", -999999.0), 0.1, "°") + "\n\n"

	text += "GEARBOX\n"
	text += "-------------------------\n"
	text += "Gear Ratio: " + format_number(get_float(test, "gear_ratio", -1.0), 0.01, "") + "\n"
	text += "Acceleration Bias: " + format_number(get_float(test, "acceleration_bias", -1.0), 0.05, "") + "\n"
	text += "Top Speed Bias: " + format_number(get_float(test, "top_speed_bias", -1.0), 0.05, "") + "\n"
	text += "Shift Efficiency: " + format_percent_from_fraction(get_float(test, "shift_efficiency", -999999.0)) + "\n\n"

	text += "TIRES\n"
	text += "-------------------------\n"
	text += "Tire Width: " + format_number(get_float(test, "tire_width_mm", -1.0), 1.0, " mm") + "\n"
	text += "Tire Pressure: " + format_number(get_float(test, "tire_pressure_psi", -1.0), 0.1, " psi") + "\n"
	text += "Tire Grip Multiplier: " + format_number(get_float(test, "tire_grip_multiplier", -1.0), 0.01, "") + "\n"
	text += "Rolling Resistance: " + format_number(get_float(test, "tire_rolling_resistance_multiplier", -1.0), 0.01, "") + "\n\n"

	text += "BODY / ENGINE / SUSPENSION\n"
	text += "-------------------------\n"
	text += "Ride Height: " + format_number(get_float(test, "ride_height_mm", -1.0), 1.0, " mm") + "\n"
	text += "Frontal Area: " + format_number(get_float(test, "frontal_area_m2", -1.0), 0.001, " m²") + "\n"
	text += "Body Mass: " + format_number(get_float(test, "body_mass_kg", -1.0), 0.1, " kg") + "\n"
	text += "Engine Power: " + format_number(get_float(test, "engine_power_hp", -1.0), 0.1, " hp") + "\n"
	text += "Engine Mass: " + format_number(get_float(test, "engine_mass_kg", -1.0), 0.1, " kg") + "\n"

	text += "\n"
	text += build_race_telemetry_output_text(test)
	text += "\n"
	text += build_sector_telemetry_output_text(test)

	return text


func build_straight_line_selected_text(test: Dictionary, index: int) -> String:
	var text := ""

	text += "STRAIGHT-LINE TEST RUN\n"
	text += "-------------------------\n"
	text += "Run #: " + str(get_int(test, "test_number", index + 1)) + "\n"
	text += "Result Type: " + get_history_test_display_type(test) + "\n"
	text += "Timestamp: " + get_string_value(test, "timestamp", "Unknown") + "\n\n"

	text += "RESULTS\n"
	text += "-------------------------\n"
	text += "0-60 km/h: " + format_test_time(test.get("time_60_kmh", -1.0)) + "\n"
	text += "0-100 km/h: " + format_test_time(test.get("time_100_kmh", -1.0)) + "\n"
	text += "0-160 km/h: " + format_test_time(test.get("time_160_kmh", -1.0)) + "\n"
	text += "Distance to 60 km/h: " + format_test_distance(test.get("distance_60_kmh_m", -1.0)) + "\n"
	text += "Distance to 100 km/h: " + format_test_distance(test.get("distance_100_kmh_m", -1.0)) + "\n"
	text += "Distance to 160 km/h: " + format_test_distance(test.get("distance_160_kmh_m", -1.0)) + "\n"
	text += "Max Speed: " + format_number(get_float(test, "max_speed_kmh", -1.0), 0.1, " km/h") + "\n"
	text += "Max Acceleration: " + format_number(get_float(test, "max_acceleration_mps2", -1.0), 0.01, " m/s²") + "\n\n"

	text += "ENGINEERING SNAPSHOT\n"
	text += "-------------------------\n"
	text += "Power: " + format_number(get_float(test, "effective_power_hp", get_float(test, "engine_power_hp", -1.0)), 0.1, " hp") + "\n"
	text += "Mass: " + format_number(get_float(test, "mass_kg", get_float(test, "total_mass_kg", -1.0)), 0.1, " kg") + "\n"
	text += "CdA: " + format_number(get_float(test, "cda_m2", -1.0), 0.001, " m²") + "\n"
	text += "ClA: " + format_number(get_float(test, "cla_m2", -1.0), 0.001, " m²") + "\n"
	text += "Tire Mu: " + format_number(get_float(test, "tire_mu", -1.0), 0.01, "") + "\n"
	text += "Drive Force Multiplier: " + format_number(get_float(test, "drive_force_multiplier", -1.0), 0.01, "") + "\n"
	text += "Rolling Resistance: " + format_number(get_float(test, "rolling_resistance", -1.0), 0.001, "") + "\n"

	return text


func build_skidpad_selected_text(test: Dictionary, index: int) -> String:
	var text := ""

	text += "SKIDPAD / CORNERING TEST RUN\n"
	text += "-------------------------\n"
	text += "Run #: " + str(get_int(test, "test_number", index + 1)) + "\n"
	text += "Result Type: " + get_history_test_display_type(test) + "\n"
	text += "Timestamp: " + get_string_value(test, "timestamp", "Unknown") + "\n\n"

	text += build_skidpad_result_text(test)

	return text




func build_braking_selected_text(test: Dictionary, index: int) -> String:
	var text := ""

	text += "BRAKING TEST RUN\n"
	text += "-------------------------\n"
	text += "Run #: " + str(get_int(test, "test_number", index + 1)) + "\n"
	text += "Result Type: " + get_history_test_display_type(test) + "\n"
	text += "Timestamp: " + get_string_value(test, "timestamp", "Unknown") + "\n\n"

	text += build_braking_result_text(test)

	return text


func has_race_telemetry(test: Dictionary) -> bool:
	if int(test.get("telemetry_sample_count", 0)) > 0:
		return true

	if test.has("average_grip_usage") or test.has("max_grip_usage"):
		return true

	if test.has("average_slip_angle_deg") or test.has("max_slip_angle_deg"):
		return true

	if test.has("average_downforce_n") or test.has("average_drag_force_n"):
		return true

	return false


func telemetry_fraction_percent(test: Dictionary, key: String, fallback: float = 0.0) -> String:
	var value = get_float(test, key, fallback)

	if value < 0.0:
		return "N/A"

	return format_number(value * 100.0, 0.1, "%")


func build_race_telemetry_output_text(test: Dictionary) -> String:
	if not has_race_telemetry(test):
		return (
			"RACE TELEMETRY\n"
			+ "-------------------------\n"
			+ "No telemetry saved for this race yet. Run a fresh race with the telemetry-enabled race_track.gd.\n"
		)

	var text := ""

	text += "RACE TELEMETRY\n"
	text += "-------------------------\n"
	text += "Samples: " + str(int(test.get("telemetry_sample_count", 0))) + "\n"
	text += "Avg Speed Telemetry: " + format_number(get_float(test, "average_speed_telemetry_kmh", -1.0), 0.1, " km/h") + "\n"
	text += "Max Speed Telemetry: " + format_number(get_float(test, "max_speed_telemetry_kmh", -1.0), 0.1, " km/h") + "\n"
	text += "Avg Grip Usage: " + telemetry_fraction_percent(test, "average_grip_usage", -1.0) + "\n"
	text += "Max Grip Usage: " + telemetry_fraction_percent(test, "max_grip_usage", -1.0) + "\n"
	text += "Avg Slip Angle: " + format_number(get_float(test, "average_slip_angle_deg", -1.0), 0.1, "°") + "\n"
	text += "Max Slip Angle: " + format_number(get_float(test, "max_slip_angle_deg", -1.0), 0.1, "°") + "\n"
	text += "Avg Acceleration: " + format_number(get_float(test, "average_acceleration_mps2", -1.0), 0.01, " m/s²") + "\n"
	text += "Peak Acceleration: " + format_number(get_float(test, "peak_acceleration_mps2", -1.0), 0.01, " m/s²") + "\n"
	text += "Avg Braking: " + format_number(get_float(test, "average_braking_mps2", -1.0), 0.01, " m/s²") + "\n"
	text += "Peak Braking: " + format_number(get_float(test, "peak_braking_mps2", -1.0), 0.01, " m/s²") + "\n"
	text += "Avg Downforce: " + format_number(get_float(test, "average_downforce_n", -1.0), 1.0, " N") + "\n"
	text += "Max Downforce: " + format_number(get_float(test, "max_downforce_n", -1.0), 1.0, " N") + "\n"
	text += "Avg Drag Force: " + format_number(get_float(test, "average_drag_force_n", -1.0), 1.0, " N") + "\n"
	text += "Max Drag Force: " + format_number(get_float(test, "max_drag_force_n", -1.0), 1.0, " N") + "\n"
	text += "Avg Throttle Input: " + telemetry_fraction_percent(test, "average_throttle_input", -1.0) + "\n"
	text += "Avg Brake Input: " + telemetry_fraction_percent(test, "average_brake_input", -1.0) + "\n\n"

	text += "TELEMETRY READ\n"
	text += "-------------------------\n"
	text += build_race_telemetry_insight_text(test) + "\n\n"

	text += build_engineering_diagnosis_text(test)

	return text


func build_race_telemetry_insight_text(test: Dictionary) -> String:
	var max_grip = get_float(test, "max_grip_usage", -1.0)
	var avg_grip = get_float(test, "average_grip_usage", -1.0)
	var max_slip = get_float(test, "max_slip_angle_deg", -1.0)
	var avg_slip = get_float(test, "average_slip_angle_deg", -1.0)
	var avg_drag = get_float(test, "average_drag_force_n", -1.0)
	var avg_downforce = get_float(test, "average_downforce_n", -1.0)
	var peak_brake = get_float(test, "peak_braking_mps2", -1.0)

	var text := ""

	if max_grip >= 0.98:
		text += "The car is reaching the tire limit during the race. "
	elif max_grip >= 0.82:
		text += "The car is using most of its available grip without fully saturating it. "
	elif max_grip >= 0.0:
		text += "The car is not using much of its available grip; setup or driving line may be conservative. "

	if max_slip >= 14.0:
		text += "Slip angle is high, suggesting sliding or aggressive corner entry. "
	elif avg_slip >= 7.0:
		text += "Average slip is elevated, so the setup may be near the limit for much of the lap. "
	elif avg_slip >= 0.0:
		text += "Slip angle is controlled. "

	if avg_downforce > 0.0 and avg_drag > 0.0:
		var aero_ratio = avg_downforce / maxf(avg_drag, 0.001)
		text += "Average downforce-to-drag ratio is " + str(snapped(aero_ratio, 0.01)) + ". "

	if peak_brake > 0.0:
		text += "Peak race braking reached " + format_number(peak_brake, 0.01, " m/s²") + ". "

	if text == "":
		text = "Telemetry is present, but no strong handling pattern was detected yet."

	return text


func build_engineering_diagnosis_text(test: Dictionary) -> String:
	var findings: Array = []
	var recommendations: Array = []

	var best_lap = get_float(test, "best_lap", -1.0)
	var max_speed = get_float(test, "max_speed_kmh", -1.0)
	var race_top_speed = get_float(test, "race_top_speed_kmh", -1.0)
	var cda = get_float(test, "cda_m2", -1.0)
	var cla = get_float(test, "cla_m2", -1.0)
	var total_mass = get_float(test, "total_mass_kg", -1.0)

	var avg_grip = get_float(test, "average_grip_usage", -1.0)
	var max_grip = get_float(test, "max_grip_usage", -1.0)
	var avg_slip = get_float(test, "average_slip_angle_deg", -1.0)
	var max_slip = get_float(test, "max_slip_angle_deg", -1.0)
	var avg_drag = get_float(test, "average_drag_force_n", -1.0)
	var max_drag = get_float(test, "max_drag_force_n", -1.0)
	var avg_downforce = get_float(test, "average_downforce_n", -1.0)
	var max_downforce = get_float(test, "max_downforce_n", -1.0)
	var peak_accel = get_float(test, "peak_acceleration_mps2", -1.0)
	var peak_brake = get_float(test, "peak_braking_mps2", -1.0)
	var avg_throttle = get_float(test, "average_throttle_input", -1.0)
	var avg_brake = get_float(test, "average_brake_input", -1.0)

	var rear_wing_angle = get_float(test, "rear_wing_angle", -999999.0)
	var front_wing_angle = get_float(test, "front_wing_angle", -999999.0)
	var gear_ratio = get_float(test, "gear_ratio", -1.0)
	var acceleration_bias = get_float(test, "acceleration_bias", -999999.0)
	var top_speed_bias = get_float(test, "top_speed_bias", -999999.0)
	var tire_width = get_float(test, "tire_width_mm", -1.0)
	var tire_pressure = get_float(test, "tire_pressure_psi", -1.0)
	var ride_height = get_float(test, "ride_height_mm", -1.0)
	var camber = get_float(test, "camber_deg", -999999.0)

	var drag_to_downforce_ratio := -1.0
	if avg_drag > 0.01 and avg_downforce > 0.01:
		drag_to_downforce_ratio = avg_drag / avg_downforce

	var speed_utilization := -1.0
	if max_speed > 0.01 and race_top_speed > 0.01:
		speed_utilization = max_speed / race_top_speed

	var primary_issue = "Balanced / no single dominant issue"

	if max_grip >= 0.97 and max_slip >= 12.0:
		primary_issue = "Corner-entry or lateral grip limit"
		findings.append("The car is reaching the tire limit and generating high slip angle, so the lap is likely cornering-limited.")
		add_unique_recommendation(recommendations, "Increase tire grip: use wider/softer tires, tune pressure closer to the optimum, or add more stable downforce.")
		add_unique_recommendation(recommendations, "Reduce sliding: use slightly more stable suspension, less aggressive camber, or smoother corner entry.")
	elif avg_grip >= 0.78 and max_grip >= 0.95:
		primary_issue = "Grip-limited race pace"
		findings.append("Grip usage is high through the lap, so the car is spending a lot of time close to the traction limit.")
		add_unique_recommendation(recommendations, "Prioritize tire width, tire compound, suspension grip, and usable downforce before adding more power.")
	elif avg_grip >= 0.0 and max_grip < 0.70 and avg_throttle >= 0.65:
		primary_issue = "Underusing available grip"
		findings.append("Throttle use is high but grip usage stays low, so the car may have more grip than the powertrain can exploit.")
		add_unique_recommendation(recommendations, "Add acceleration: shorter gearing, more acceleration bias, or more engine power.")
		add_unique_recommendation(recommendations, "Consider reducing excess wing angle if the car has more downforce than it can use.")
	elif avg_drag > 0.0 and avg_downforce > 0.0 and drag_to_downforce_ratio > 0.80:
		primary_issue = "Drag-limited aero setup"
		findings.append("Average drag is high relative to downforce, so straight-line speed may be getting punished by the aero setup.")
		add_unique_recommendation(recommendations, "Reduce rear/front wing angle or switch toward a lower-drag body/aero preset.")
		add_unique_recommendation(recommendations, "Use the wind tunnel and Quick Sim to confirm whether lower CdA improves lap time.")
	elif cda > 0.0 and cda >= 0.75 and max_speed > 0.0:
		primary_issue = "High-drag configuration"
		findings.append("CdA is high, which usually hurts acceleration at high speed and top-speed sections.")
		add_unique_recommendation(recommendations, "Reduce frontal area, base drag, or wing angle if the track has long straights.")
	elif peak_brake > 0.0 and peak_brake < 5.5:
		primary_issue = "Braking-limited"
		findings.append("Peak braking force is weak, so the car may lose time entering corners.")
		add_unique_recommendation(recommendations, "Improve braking through more tire grip, more downforce, lower mass, and better stability.")
	elif total_mass > 0.0 and total_mass >= 760.0:
		primary_issue = "Mass-limited response"
		findings.append("Total mass is high, which hurts acceleration, braking, and direction changes.")
		add_unique_recommendation(recommendations, "Reduce chassis mass or select a lighter body if the track has many braking/cornering zones.")
	elif peak_accel > 0.0 and peak_accel < 3.5:
		primary_issue = "Acceleration-limited"
		findings.append("Peak acceleration is low, so the car may struggle to launch or recover speed after corners.")
		add_unique_recommendation(recommendations, "Increase acceleration bias, shorten the gear ratio, or add engine power.")
	else:
		findings.append("Telemetry does not show one extreme limitation. The setup looks reasonably balanced for this run.")
		add_unique_recommendation(recommendations, "Use small parameter sweeps instead of large preset changes to find the next improvement.")

	if max_slip >= 16.0:
		findings.append("Maximum slip angle is very high, indicating visible sliding or unstable cornering.")
		add_unique_recommendation(recommendations, "Add stability or reduce aggressive setup choices that make the car rotate too quickly.")
	elif avg_slip >= 8.0:
		findings.append("Average slip angle is elevated, so the car may be scrubbing speed through corners.")
		add_unique_recommendation(recommendations, "Tune camber, ride height, and tire pressure to reduce speed scrub.")

	if avg_downforce > 0.0 and avg_drag > 0.0:
		var downforce_to_drag = avg_downforce / maxf(avg_drag, 0.001)
		if downforce_to_drag < 1.25:
			findings.append("Downforce-to-drag efficiency is weak.")
			add_unique_recommendation(recommendations, "Use the wind tunnel to search for more downforce per unit drag.")
		elif downforce_to_drag > 2.20 and max_grip < 0.75:
			findings.append("Aero efficiency is strong, but the car is not using all of the available grip.")
			add_unique_recommendation(recommendations, "Trade some downforce for lower drag or more acceleration if lap time is straight-line limited.")

	if speed_utilization >= 0.0 and speed_utilization < 0.65 and avg_throttle > 0.65:
		findings.append("The car is not reaching much of its theoretical top speed even with frequent throttle use.")
		add_unique_recommendation(recommendations, "Check drag, gear ratio, and acceleration bias. The setup may be too short-geared or too draggy.")

	if avg_brake >= 0.25 and peak_brake < 6.0:
		findings.append("Brake input is meaningful, but peak deceleration is not very strong.")
		add_unique_recommendation(recommendations, "Run the Braking Test and compare stopping distance against the current tire/downforce setup.")

	if rear_wing_angle > 14.0 and avg_drag > 0.0:
		add_unique_recommendation(recommendations, "Rear wing angle is high; test a smaller rear wing angle sweep for lower drag.")
	if front_wing_angle > 12.0 and avg_drag > 0.0:
		add_unique_recommendation(recommendations, "Front wing angle is high; test whether reducing it keeps enough grip while improving speed.")
	if gear_ratio > 1.25 and max_speed > 0.0:
		add_unique_recommendation(recommendations, "Gear ratio is short; try a slightly lower ratio if the car runs out of speed.")
	if gear_ratio > 0.0 and gear_ratio < 0.85 and peak_accel > 0.0 and peak_accel < 4.0:
		add_unique_recommendation(recommendations, "Gear ratio is tall; try a higher ratio if acceleration feels weak.")
	if acceleration_bias < -0.20 and peak_accel > 0.0 and peak_accel < 4.0:
		add_unique_recommendation(recommendations, "Acceleration bias is low; increase it for better exit speed.")
	if top_speed_bias > 0.60 and max_grip >= 0.95:
		add_unique_recommendation(recommendations, "Top-speed bias is high while grip is saturated; shift some setup toward grip or acceleration.")
	if tire_width > 0.0 and tire_width < 270.0 and max_grip >= 0.90:
		add_unique_recommendation(recommendations, "Tires are narrow for a high-grip-demand race; test wider tires.")
	if tire_pressure > 33.0 and max_grip >= 0.90:
		add_unique_recommendation(recommendations, "Tire pressure is high; lower pressure may improve contact patch grip.")
	if ride_height > 100.0 and avg_downforce > 0.0:
		add_unique_recommendation(recommendations, "Ride height is high; lowering it may improve aero and cornering stability.")
	if camber > -1.2 and max_grip >= 0.90:
		add_unique_recommendation(recommendations, "Camber is conservative; more negative camber may improve cornering grip.")

	var text := ""
	text += "ENGINEERING DIAGNOSIS\n"
	text += "-------------------------\n"
	text += "Primary Limitation: " + primary_issue + "\n"
	text += "Best Lap Context: " + format_time(best_lap) + "\n"
	text += "Setup Snapshot: CdA " + format_number(cda, 0.001, " m²") + ", ClA " + format_number(cla, 0.001, " m²") + ", Mass " + format_number(total_mass, 0.1, " kg") + "\n"
	text += "Telemetry Snapshot: Max Grip " + telemetry_fraction_percent(test, "max_grip_usage", -1.0) + ", Avg Slip " + format_number(avg_slip, 0.1, "°") + ", Avg Drag " + format_number(avg_drag, 1.0, " N") + ", Max Drag " + format_number(max_drag, 1.0, " N") + ", Max Downforce " + format_number(max_downforce, 1.0, " N") + "\n\n"

	text += "FINDINGS\n"
	text += "-------------------------\n"
	for finding in findings:
		text += "- " + str(finding) + "\n"

	text += "\nRECOMMENDED SETUP CHANGES\n"
	text += "-------------------------\n"
	for recommendation in recommendations:
		text += "- " + str(recommendation) + "\n"

	text += "\nRECOMMENDED SETUP TARGETS\n"
	text += "-------------------------\n"
	text += build_precise_setup_recommendation_text(test, primary_issue)

	return text


func add_unique_recommendation(recommendations: Array, recommendation: String):
	if not recommendations.has(recommendation):
		recommendations.append(recommendation)


func build_precise_setup_recommendation_text(test: Dictionary, primary_issue: String) -> String:
	var changes: Array = []
	var notes: Array = []

	var rear_wing_angle = get_float(test, "rear_wing_angle", -999999.0)
	var front_wing_angle = get_float(test, "front_wing_angle", -999999.0)
	var gear_ratio = get_float(test, "gear_ratio", -1.0)
	var acceleration_bias = get_float(test, "acceleration_bias", -999999.0)
	var top_speed_bias = get_float(test, "top_speed_bias", -999999.0)
	var tire_width = get_float(test, "tire_width_mm", -1.0)
	var tire_pressure = get_float(test, "tire_pressure_psi", -1.0)
	var ride_height = get_float(test, "ride_height_mm", -1.0)
	var camber = get_float(test, "camber_deg", -999999.0)
	var body_mass = get_float(test, "body_mass_kg", get_float(test, "total_mass_kg", -1.0))
	var engine_power = get_float(test, "engine_power_hp", -1.0)

	var cda = get_float(test, "cda_m2", -1.0)
	var cla = get_float(test, "cla_m2", -1.0)
	var avg_grip = get_float(test, "average_grip_usage", -1.0)
	var max_grip = get_float(test, "max_grip_usage", -1.0)
	var avg_slip = get_float(test, "average_slip_angle_deg", -1.0)
	var max_slip = get_float(test, "max_slip_angle_deg", -1.0)
	var avg_drag = get_float(test, "average_drag_force_n", -1.0)
	var avg_downforce = get_float(test, "average_downforce_n", -1.0)
	var peak_accel = get_float(test, "peak_acceleration_mps2", -1.0)
	var peak_brake = get_float(test, "peak_braking_mps2", -1.0)
	var max_speed = get_float(test, "max_speed_kmh", -1.0)
	var race_top_speed = get_float(test, "race_top_speed_kmh", -1.0)

	var issue_lower = primary_issue.to_lower()
	var target_goal := "Balanced fine-tuning"

	if issue_lower.find("drag") >= 0 or issue_lower.find("top speed") >= 0 or issue_lower.find("high-drag") >= 0:
		target_goal = "Reduce drag and improve straight-line speed"
		add_angle_target(changes, "Rear wing angle", rear_wing_angle, rear_wing_angle - 3.0, 0.0, 20.0, "less rear-wing drag")
		add_angle_target(changes, "Front wing angle", front_wing_angle, front_wing_angle - 1.5, 0.0, 18.0, "less front-wing drag")
		add_number_target(changes, "Gear ratio", gear_ratio, gear_ratio - 0.06, 0.65, 1.45, 0.01, "slightly taller gearing for speed")
		add_bias_target(changes, "Top speed bias", top_speed_bias, top_speed_bias + 0.12, "favor high-speed pull")
		add_bias_target(changes, "Acceleration bias", acceleration_bias, acceleration_bias - 0.05, "trade a little launch for speed")
		notes.append("Expected effect: higher max speed and lower drag force, with slightly less cornering/downforce margin.")

	elif issue_lower.find("underusing") >= 0:
		target_goal = "Use the available grip more aggressively"
		add_number_target(changes, "Gear ratio", gear_ratio, gear_ratio + 0.08, 0.65, 1.45, 0.01, "shorter gearing to load the tires harder")
		add_bias_target(changes, "Acceleration bias", acceleration_bias, acceleration_bias + 0.15, "stronger corner-exit acceleration")
		add_bias_target(changes, "Top speed bias", top_speed_bias, top_speed_bias - 0.08, "trade excess speed focus for exit drive")
		if avg_downforce > 0.0 and avg_drag > 0.0 and avg_grip >= 0.0 and avg_grip < 0.65:
			add_angle_target(changes, "Rear wing angle", rear_wing_angle, rear_wing_angle - 1.0, 0.0, 20.0, "remove unused downforce drag")
			add_angle_target(changes, "Front wing angle", front_wing_angle, front_wing_angle - 0.5, 0.0, 18.0, "remove unused downforce drag")
		add_power_target(changes, "Engine power", engine_power, engine_power + 35.0, "more power to exploit unused grip")
		notes.append("Expected effect: more acceleration and better tire utilization. Watch for max grip usage rising toward 85-95%.")

	elif issue_lower.find("grip") >= 0 or issue_lower.find("corner") >= 0 or issue_lower.find("lateral") >= 0:
		target_goal = "Increase usable cornering grip"
		add_width_target(changes, "Tire width", tire_width, tire_width + 20.0, "larger contact patch")
		add_pressure_target(changes, "Tire pressure", tire_pressure, tire_pressure - 1.0, "more tire compliance/contact patch")
		add_angle_target(changes, "Rear wing angle", rear_wing_angle, rear_wing_angle + 2.0, 0.0, 20.0, "more rear downforce")
		add_angle_target(changes, "Front wing angle", front_wing_angle, front_wing_angle + 1.0, 0.0, 18.0, "more front downforce")
		add_number_target(changes, "Ride height", ride_height, ride_height - 5.0, 55.0, 120.0, 1.0, "stronger aero platform")
		add_camber_target(changes, "Camber", camber, camber - 0.3, "more cornering bite")
		notes.append("Expected effect: higher skidpad/lateral grip and lower cornering losses, with some drag and mass penalty.")

	elif issue_lower.find("braking") >= 0 or issue_lower.find("brake") >= 0:
		target_goal = "Improve braking force and stability"
		add_width_target(changes, "Tire width", tire_width, tire_width + 20.0, "more braking grip")
		add_pressure_target(changes, "Tire pressure", tire_pressure, tire_pressure - 1.0, "more braking contact patch")
		add_angle_target(changes, "Rear wing angle", rear_wing_angle, rear_wing_angle + 1.0, 0.0, 20.0, "more high-speed braking load")
		add_angle_target(changes, "Front wing angle", front_wing_angle, front_wing_angle + 1.0, 0.0, 18.0, "more front braking stability")
		add_mass_target(changes, "Body mass", body_mass, body_mass - 35.0, "shorter stopping distance")
		notes.append("Expected effect: shorter 100-0 and 160-0 stopping distances. Confirm with the Braking Test.")

	elif issue_lower.find("mass") >= 0:
		target_goal = "Reduce inertia and improve response"
		add_mass_target(changes, "Body mass", body_mass, body_mass - 60.0, "better acceleration/braking/rotation")
		add_width_target(changes, "Tire width", tire_width, tire_width - 10.0, "reduce tire mass if grip margin allows")
		add_angle_target(changes, "Rear wing angle", rear_wing_angle, rear_wing_angle - 1.0, 0.0, 20.0, "small drag reduction")
		add_number_target(changes, "Gear ratio", gear_ratio, gear_ratio + 0.04, 0.65, 1.45, 0.01, "recover acceleration after mass reduction")
		notes.append("Expected effect: sharper acceleration, braking, and direction changes. Re-check grip usage after reducing mass.")

	elif issue_lower.find("acceleration") >= 0:
		target_goal = "Improve launch and corner-exit acceleration"
		add_number_target(changes, "Gear ratio", gear_ratio, gear_ratio + 0.10, 0.65, 1.45, 0.01, "shorter gearing")
		add_bias_target(changes, "Acceleration bias", acceleration_bias, acceleration_bias + 0.18, "stronger low/mid-speed pull")
		add_bias_target(changes, "Top speed bias", top_speed_bias, top_speed_bias - 0.10, "trade top-end focus for acceleration")
		add_angle_target(changes, "Rear wing angle", rear_wing_angle, rear_wing_angle - 1.0, 0.0, 20.0, "reduce acceleration-killing drag")
		add_power_target(changes, "Engine power", engine_power, engine_power + 45.0, "more available drive force")
		notes.append("Expected effect: stronger exit speed and better straight-line recovery. Watch for wheelspin/grip saturation.")

	else:
		target_goal = "Balanced optimization sweep"
		if avg_drag > 0.0 and avg_downforce > 0.0 and cda > 0.0 and cla > 0.0:
			add_angle_target(changes, "Rear wing angle", rear_wing_angle, rear_wing_angle - 1.0, 0.0, 20.0, "small drag check")
			add_angle_target(changes, "Front wing angle", front_wing_angle, front_wing_angle - 0.5, 0.0, 18.0, "small drag check")
		add_number_target(changes, "Gear ratio", gear_ratio, gear_ratio + 0.03, 0.65, 1.45, 0.01, "small acceleration check")
		add_width_target(changes, "Tire width", tire_width, tire_width + 10.0, "small grip check")
		notes.append("Expected effect: low-risk A/B test. Use Quick Sim or a short race to compare against the current setup.")

	if max_slip >= 14.0:
		add_camber_target(changes, "Camber", camber, camber + 0.2, "reduce excessive sliding/scrub")
		add_number_target(changes, "Ride height", ride_height, ride_height + 3.0, 55.0, 120.0, 1.0, "calm the aero platform")
		notes.append("High slip override: prioritize stability before adding more power.")
	elif max_grip >= 0.95 and avg_slip < 6.0:
		add_camber_target(changes, "Camber", camber, camber - 0.2, "use more of the outside tire in cornering")

	if race_top_speed > 0.01 and max_speed > 0.01:
		var speed_utilization = max_speed / race_top_speed
		if speed_utilization < 0.62:
			add_number_target(changes, "Gear ratio", gear_ratio, gear_ratio + 0.05, 0.65, 1.45, 0.01, "track may not need such tall gearing")
		elif speed_utilization > 0.92:
			add_number_target(changes, "Gear ratio", gear_ratio, gear_ratio - 0.04, 0.65, 1.45, 0.01, "avoid running out of gear")

	if peak_brake > 0.0 and peak_brake < 5.5:
		add_width_target(changes, "Tire width", tire_width, tire_width + 10.0, "extra braking grip")

	var text := ""
	text += "Primary Goal: " + target_goal + "\n\n"

	if changes.size() == 0:
		text += "- No exact setup delta could be calculated because the saved run is missing setup values. Run a new real race after saving the full setup.\n"
	else:
		for change in changes:
			text += "- " + str(change) + "\n"

	if notes.size() > 0:
		text += "\nEXPECTED EFFECT / VALIDATION\n"
		text += "-------------------------\n"
		for note in notes:
			text += "- " + str(note) + "\n"

	text += "\nApply Setup: click Apply Setup to save these target values into GameState, then run Wind Tunnel again if aero angles changed before racing.\n"

	return text


func add_angle_target(changes: Array, label: String, current_value: float, target_value: float, min_value: float, max_value: float, reason: String):
	add_number_target(changes, label, current_value, target_value, min_value, max_value, 0.1, reason, "°")


func add_width_target(changes: Array, label: String, current_value: float, target_value: float, reason: String):
	add_number_target(changes, label, current_value, target_value, 180.0, 355.0, 1.0, reason, " mm")


func add_pressure_target(changes: Array, label: String, current_value: float, target_value: float, reason: String):
	add_number_target(changes, label, current_value, target_value, 24.0, 38.0, 0.1, reason, " psi")


func add_camber_target(changes: Array, label: String, current_value: float, target_value: float, reason: String):
	add_number_target(changes, label, current_value, target_value, -4.0, -0.2, 0.1, reason, "°")


func add_bias_target(changes: Array, label: String, current_value: float, target_value: float, reason: String):
	add_number_target(changes, label, current_value, target_value, -1.0, 1.0, 0.01, reason, "")


func add_power_target(changes: Array, label: String, current_value: float, target_value: float, reason: String):
	add_number_target(changes, label, current_value, target_value, 120.0, 900.0, 1.0, reason, " hp")


func add_mass_target(changes: Array, label: String, current_value: float, target_value: float, reason: String):
	add_number_target(changes, label, current_value, target_value, 420.0, 950.0, 1.0, reason, " kg")


func add_number_target(changes: Array, label: String, current_value: float, target_value: float, min_value: float, max_value: float, snap_step: float, reason: String, suffix: String = ""):
	if not is_valid_setup_value(current_value):
		return

	if current_value < min_value - 0.001 or current_value > max_value + 0.001:
		return

	var clamped_target = clamp(target_value, min_value, max_value)
	var snapped_current = snapped(current_value, snap_step)
	var snapped_target = snapped(clamped_target, snap_step)

	if abs(snapped_target - snapped_current) < snap_step * 0.5:
		return

	var direction = get_change_direction(snapped_target - snapped_current)
	var line = label + ": " + str(snapped_current) + suffix + " → " + str(snapped_target) + suffix + "  [" + direction + ", " + reason + "]"

	add_unique_change_line(changes, line)


func is_valid_setup_value(value: float) -> bool:
	if value <= -999998.0:
		return false
	if value < -99999.0:
		return false
	return true


func get_change_direction(delta: float) -> String:
	if delta > 0.0:
		return "+" + str(snapped(delta, 0.01))
	if delta < 0.0:
		return str(snapped(delta, 0.01))
	return "no change"


func add_unique_change_line(changes: Array, line: String):
	if not changes.has(line):
		changes.append(line)


func build_race_telemetry_comparison_text(current_test: Dictionary, previous_test: Dictionary) -> String:
	if not has_race_telemetry(current_test) and not has_race_telemetry(previous_test):
		return ""

	var text := ""
	text += "\nRACE TELEMETRY CHANGES\n"
	text += "-------------------------\n"
	text += compare_higher_is_better(current_test, previous_test, "Avg Grip Usage", "average_grip_usage", 0.01, "")
	text += compare_higher_is_better(current_test, previous_test, "Max Grip Usage", "max_grip_usage", 0.01, "")
	text += compare_lower_is_better(current_test, previous_test, "Avg Slip Angle", "average_slip_angle_deg", 0.1, "°")
	text += compare_lower_is_better(current_test, previous_test, "Max Slip Angle", "max_slip_angle_deg", 0.1, "°")
	text += compare_higher_is_better(current_test, previous_test, "Peak Acceleration", "peak_acceleration_mps2", 0.01, " m/s²")
	text += compare_higher_is_better(current_test, previous_test, "Peak Braking", "peak_braking_mps2", 0.01, " m/s²")
	text += compare_higher_is_better(current_test, previous_test, "Avg Downforce", "average_downforce_n", 1.0, " N")
	text += compare_lower_is_better(current_test, previous_test, "Avg Drag Force", "average_drag_force_n", 1.0, " N")
	text += compare_higher_is_better(current_test, previous_test, "Avg Throttle", "average_throttle_input", 0.01, "")
	text += compare_lower_is_better(current_test, previous_test, "Avg Brake Input", "average_brake_input", 0.01, "")

	return text


func has_sector_timing(test: Dictionary) -> bool:
	for sector_number in range(1, 5):
		if test.has("sector_" + str(sector_number) + "_time"):
			return true

	return false


func has_sector_telemetry(test: Dictionary) -> bool:
	for sector_number in range(1, 5):
		var prefix = "sector_" + str(sector_number) + "_"
		if int(test.get(prefix + "sample_count", 0)) > 0:
			return true
		if test.has(prefix + "avg_speed_kmh") or test.has(prefix + "avg_grip_usage"):
			return true

	return false


func build_sector_telemetry_output_text(test: Dictionary) -> String:
	if not has_sector_timing(test) and not has_sector_telemetry(test):
		return (
			"PER-SECTOR TELEMETRY\n"
			+ "-------------------------\n"
			+ "No per-sector telemetry saved yet. Run a fresh race with the per-sector telemetry race_track.gd.\n"
		)

	var sector_count = int(test.get("sector_count", 4))
	sector_count = clamp(sector_count, 1, 8)

	var text := ""
	text += "PER-SECTOR TELEMETRY\n"
	text += "-------------------------\n"

	for sector_number in range(1, sector_count + 1):
		text += build_single_sector_telemetry_text(test, sector_number)
		if sector_number < sector_count:
			text += "\n"

	text += "\nSECTOR ENGINEERING READ\n"
	text += "-------------------------\n"
	for sector_number in range(1, sector_count + 1):
		text += "Sector " + str(sector_number) + ": " + build_sector_telemetry_diagnosis(test, sector_number) + "\n"

	return text


func build_single_sector_telemetry_text(test: Dictionary, sector_number: int) -> String:
	var prefix = "sector_" + str(sector_number) + "_"
	var text := ""

	text += "Sector " + str(sector_number) + "\n"
	text += "  Time: " + format_sector_time_value(get_float(test, prefix + "time", -1.0))
	text += " | Best: " + format_sector_time_value(get_float(test, prefix + "best_time", -1.0)) + "\n"
	text += "  Avg Speed: " + format_number(get_float(test, prefix + "avg_speed_kmh", -1.0), 0.1, " km/h")
	text += " | Max Speed: " + format_number(get_float(test, prefix + "max_speed_kmh", -1.0), 0.1, " km/h") + "\n"
	text += "  Avg Grip: " + format_percent_value(get_float(test, prefix + "avg_grip_usage", -1.0))
	text += " | Max Grip: " + format_percent_value(get_float(test, prefix + "max_grip_usage", -1.0)) + "\n"
	text += "  Avg Slip: " + format_number(get_float(test, prefix + "avg_slip_angle_deg", -1.0), 0.1, "°")
	text += " | Max Slip: " + format_number(get_float(test, prefix + "max_slip_angle_deg", -1.0), 0.1, "°") + "\n"
	text += "  Avg Throttle: " + format_percent_value(get_float(test, prefix + "avg_throttle", -1.0))
	text += " | Avg Brake: " + format_percent_value(get_float(test, prefix + "avg_brake", -1.0)) + "\n"
	text += "  Avg Drag: " + format_number(get_float(test, prefix + "avg_drag_force_n", -1.0), 1.0, " N")
	text += " | Avg Downforce: " + format_number(get_float(test, prefix + "avg_downforce_n", -1.0), 1.0, " N") + "\n"

	return text


func build_sector_telemetry_diagnosis(test: Dictionary, sector_number: int) -> String:
	var prefix = "sector_" + str(sector_number) + "_"

	var avg_speed = get_float(test, prefix + "avg_speed_kmh", -1.0)
	var avg_throttle = get_float(test, prefix + "avg_throttle", -1.0)
	var avg_brake = get_float(test, prefix + "avg_brake", -1.0)
	var avg_grip = get_float(test, prefix + "avg_grip_usage", -1.0)
	var max_grip = get_float(test, prefix + "max_grip_usage", -1.0)
	var avg_slip = get_float(test, prefix + "avg_slip_angle_deg", -1.0)
	var max_slip = get_float(test, prefix + "max_slip_angle_deg", -1.0)
	var avg_drag = get_float(test, prefix + "avg_drag_force_n", -1.0)
	var avg_downforce = get_float(test, prefix + "avg_downforce_n", -1.0)
	var peak_brake = get_float(test, prefix + "peak_braking_mps2", -1.0)
	var peak_accel = get_float(test, prefix + "peak_acceleration_mps2", -1.0)

	if avg_speed < 0.0 and avg_grip < 0.0:
		return "No sector telemetry samples were saved for this sector yet."

	if avg_brake >= 0.22 and peak_brake >= 2.0:
		if max_slip >= 9.0 or max_grip >= 0.95:
			return "Braking/corner-entry limited. Brake demand is high and the tire is close to the limit, so setup or driving is stressing entry stability."
		return "Braking-heavy sector. Time here depends mostly on braking force, stability, and how early the car can rotate after braking."

	if avg_throttle >= 0.68 and avg_brake <= 0.12 and avg_speed >= 80.0:
		if avg_drag > 0.0 and avg_downforce > 0.0 and avg_drag / maxf(avg_downforce, 1.0) >= 0.65:
			return "Straight-line drag/gearing limited. Throttle is high, brake use is low, and drag is significant for this sector."
		if peak_accel > 0.0 and peak_accel < 2.0:
			return "Straight-line acceleration limited. Throttle is high but acceleration is weak, so gearing, mass, or power may be limiting exit speed."
		return "Straight/acceleration sector. Gains should come from cleaner exits, lower drag, or better gearing."

	if max_grip >= 0.96 and max_slip >= 10.0:
		return "Cornering grip limited. Grip usage and slip are both high, so this sector is asking more lateral performance from tires/suspension/aero."

	if avg_throttle >= 0.45 and max_slip >= 9.0:
		return "Corner-exit traction limited. Throttle is being used while slip rises, so the car may be over-rotating or traction-limited on exit."

	if avg_grip >= 0.0 and max_grip < 0.65 and avg_throttle >= 0.55:
		return "Grip underused. The car is not using much tire capacity here, so this sector may benefit more from power/gearing or lower drag than more grip."

	if avg_slip >= 0.0 and avg_slip <= 3.0 and avg_grip >= 0.45 and avg_grip <= 0.85:
		return "Balanced sector. Grip use and slip look controlled, so compare time deltas before making major setup changes."

	return "Mixed sector. No single limit dominates; compare this sector against previous runs to see which setup direction helped."


func format_sector_time_value(value: float) -> String:
	if value <= 0.0 or value >= 999998.0:
		return "N/A"

	return format_time(value)


func format_percent_value(value: float) -> String:
	if value < 0.0:
		return "N/A"

	return format_number(value * 100.0, 0.1, "%")


func build_sector_telemetry_comparison_text(current_test: Dictionary, previous_test: Dictionary) -> String:
	if not has_sector_timing(current_test) and not has_sector_timing(previous_test):
		return ""

	var sector_count = int(current_test.get("sector_count", previous_test.get("sector_count", 4)))
	sector_count = clamp(sector_count, 1, 8)

	var text := ""
	text += "\nSECTOR TELEMETRY CHANGES\n"
	text += "-------------------------\n"

	for sector_number in range(1, sector_count + 1):
		var prefix = "sector_" + str(sector_number) + "_"
		text += "Sector " + str(sector_number) + "\n"
		text += compare_lower_is_better(current_test, previous_test, "  Time", prefix + "time", 0.01, " s")
		text += compare_higher_is_better(current_test, previous_test, "  Avg Speed", prefix + "avg_speed_kmh", 0.1, " km/h")
		text += compare_higher_is_better(current_test, previous_test, "  Avg Grip", prefix + "avg_grip_usage", 0.01, "")
		text += compare_lower_is_better(current_test, previous_test, "  Max Slip", prefix + "max_slip_angle_deg", 0.1, "°")
		text += compare_lower_is_better(current_test, previous_test, "  Avg Drag", prefix + "avg_drag_force_n", 1.0, " N")

	return text






func build_comparison_text(index: int) -> String:
	if history.size() == 0:
		return "No saved tests."

	if index < 0 or index >= history.size():
		return "No comparison available."

	var current_test: Dictionary = history[index]
	var previous_index = find_previous_matching_test_index(index, current_test)

	if previous_index < 0:
		return build_no_previous_matching_test_text(current_test)

	var previous_test: Dictionary = history[previous_index]

	if is_straight_line_result(current_test):
		return build_straight_line_comparison_text(current_test, previous_test)

	if is_skidpad_result(current_test):
		return build_skidpad_comparison_text(current_test, previous_test)

	if is_braking_result(current_test):
		return build_braking_comparison_text(current_test, previous_test)

	var text := ""
	text += "COMPARISON VS PREVIOUS MATCHING TEST\n"
	text += "-------------------------\n"
	text += compare_lower_is_better(current_test, previous_test, "Total Time", "total_time", 0.01, " s")
	text += compare_lower_is_better(current_test, previous_test, "Best Lap", "best_lap", 0.01, " s")
	text += compare_higher_is_better(current_test, previous_test, "Max Speed", "max_speed_kmh", 0.1, " km/h")
	text += compare_higher_is_better(current_test, previous_test, "Average Speed", "average_speed_kmh", 0.1, " km/h")
	text += compare_higher_is_better(current_test, previous_test, "Race Grip", "race_grip", 0.01, "")

	text += "\nAERO TRADEOFFS\n"
	text += "-------------------------\n"
	text += compare_lower_is_better(current_test, previous_test, "CdA", "cda_m2", 0.001, " m²")
	text += compare_higher_is_better(current_test, previous_test, "ClA", "cla_m2", 0.001, " m²")
	text += compare_higher_is_better(current_test, previous_test, "Aero Efficiency", "aero_efficiency", 0.01, "")

	text += "\nSETUP CHANGES\n"
	text += "-------------------------\n"
	text += compare_raw_change(current_test, previous_test, "Front Wing Angle", "front_wing_angle", 0.1, "°")
	text += compare_raw_change(current_test, previous_test, "Rear Wing Angle", "rear_wing_angle", 0.1, "°")
	text += compare_raw_change(current_test, previous_test, "Gear Ratio", "gear_ratio", 0.01, "")
	text += compare_raw_change(current_test, previous_test, "Tire Width", "tire_width_mm", 1.0, " mm")
	text += compare_raw_change(current_test, previous_test, "Ride Height", "ride_height_mm", 1.0, " mm")
	text += compare_raw_change(current_test, previous_test, "Total Mass", "total_mass_kg", 0.1, " kg")

	text += build_race_telemetry_comparison_text(current_test, previous_test)
	text += build_sector_telemetry_comparison_text(current_test, previous_test)

	text += "\nENGINEERING READ\n"
	text += "-------------------------\n"
	text += build_engineering_read(current_test, previous_test)
	text += "\n\n"
	text += build_best_run_summary()

	return text


func find_previous_matching_test_index(current_index: int, current_test: Dictionary) -> int:
	var current_group = get_comparison_group(current_test)

	if current_group == "":
		return -1

	for i in range(current_index - 1, -1, -1):
		if i < 0 or i >= history.size():
			continue

		var candidate = history[i]

		if not (candidate is Dictionary):
			continue

		if get_comparison_group(candidate) == current_group:
			return i

	return -1


func get_comparison_group(test: Dictionary) -> String:
	if is_straight_line_result(test):
		return "straight_line"

	if is_skidpad_result(test):
		return "skidpad"

	if is_braking_result(test):
		return "braking"

	if is_real_race_result(test):
		return "real_race"

	var test_type = str(test.get("test_type", "")).strip_edges().to_lower()
	var test_category = str(test.get("test_category", "")).strip_edges().to_lower()
	var result_type = str(test.get("result_type", "")).strip_edges().to_lower()

	if test_type != "":
		return "type:" + test_type

	if test_category != "":
		return "category:" + test_category

	if result_type != "":
		return "result:" + result_type

	return ""


func build_no_previous_matching_test_text(current_test: Dictionary) -> String:
	var label := "matching test"

	if is_straight_line_result(current_test):
		label = "Straight-Line test"
	elif is_skidpad_result(current_test):
		label = "Skidpad test"
	elif is_braking_result(current_test):
		label = "Braking test"
	elif is_real_race_result(current_test):
		label = "real race"

	return (
		"COMPARISON VS PREVIOUS SAME-TYPE TEST\n"
		+ "-------------------------\n"
		+ "No earlier " + label + " is available for comparison.\n\n"
		+ build_best_run_summary()
	)


func build_straight_line_comparison_text(current_test: Dictionary, previous_test: Dictionary) -> String:
	var text := ""
	text += "STRAIGHT-LINE COMPARISON VS PREVIOUS STRAIGHT-LINE TEST\n"
	text += "-------------------------\n"
	text += compare_lower_is_better(current_test, previous_test, "0-60 km/h", "time_60_kmh", 0.01, " s")
	text += compare_lower_is_better(current_test, previous_test, "0-100 km/h", "time_100_kmh", 0.01, " s")
	text += compare_lower_is_better(current_test, previous_test, "0-160 km/h", "time_160_kmh", 0.01, " s")
	text += compare_higher_is_better(current_test, previous_test, "Max Speed", "max_speed_kmh", 0.1, " km/h")
	text += compare_higher_is_better(current_test, previous_test, "Max Acceleration", "max_acceleration_mps2", 0.01, " m/s²")

	text += "\nSETUP / INPUT CHANGES\n"
	text += "-------------------------\n"
	text += compare_raw_change(current_test, previous_test, "Power", "effective_power_hp", 0.1, " hp")
	text += compare_raw_change(current_test, previous_test, "Mass", "mass_kg", 0.1, " kg")
	text += compare_raw_change(current_test, previous_test, "Gear Ratio", "gear_ratio", 0.01, "")
	text += compare_raw_change(current_test, previous_test, "Acceleration Bias", "acceleration_bias", 0.05, "")
	text += compare_raw_change(current_test, previous_test, "CdA", "cda_m2", 0.001, " m²")
	text += compare_raw_change(current_test, previous_test, "Tire Mu", "tire_mu", 0.01, "")

	return text


func build_skidpad_comparison_text(current_test: Dictionary, previous_test: Dictionary) -> String:
	var text := ""
	text += "SKIDPAD COMPARISON VS PREVIOUS SKIDPAD TEST\n"
	text += "-------------------------\n"
	text += compare_higher_is_better(current_test, previous_test, "Max Cornering Speed", "max_cornering_speed_kmh", 0.1, " km/h")
	text += compare_higher_is_better(current_test, previous_test, "Max Lateral G", "max_lateral_g", 0.01, " g")
	text += compare_higher_is_better(current_test, previous_test, "Cornering Score", "cornering_score", 0.1, " / 100")
	text += compare_lower_is_better(current_test, previous_test, "Skidpad Lap Time", "skidpad_lap_time_seconds", 0.01, " s")

	text += "\nSETUP / INPUT CHANGES\n"
	text += "-------------------------\n"
	text += compare_raw_change(current_test, previous_test, "Mass", "mass_kg", 0.1, " kg")
	text += compare_raw_change(current_test, previous_test, "Tire Width", "tire_width_mm", 1.0, " mm")
	text += compare_raw_change(current_test, previous_test, "Tire Pressure", "tire_pressure_psi", 0.1, " psi")
	text += compare_raw_change(current_test, previous_test, "Ride Height", "ride_height_mm", 0.1, " mm")
	text += compare_raw_change(current_test, previous_test, "Camber", "camber_deg", 0.1, "°")
	text += compare_raw_change(current_test, previous_test, "ClA", "cla_m2", 0.001, " m²")
	text += compare_raw_change(current_test, previous_test, "Stability Score", "stability_score", 0.01, "")

	return text



func build_braking_comparison_text(current_test: Dictionary, previous_test: Dictionary) -> String:
	var text := ""
	text += "BRAKING COMPARISON VS PREVIOUS BRAKING TEST\n"
	text += "-------------------------\n"
	text += compare_lower_is_better(current_test, previous_test, "100-0 Braking Distance", "braking_distance_100_0_m", 0.1, " m")
	text += compare_lower_is_better(current_test, previous_test, "100-0 Braking Time", "braking_time_100_0_s", 0.01, " s")
	text += compare_lower_is_better(current_test, previous_test, "160-0 Braking Distance", "braking_distance_160_0_m", 0.1, " m")
	text += compare_lower_is_better(current_test, previous_test, "160-0 Braking Time", "braking_time_160_0_s", 0.01, " s")
	text += compare_higher_is_better(current_test, previous_test, "Peak Braking G", "peak_braking_g", 0.01, " g")
	text += compare_higher_is_better(current_test, previous_test, "Brake Score", "brake_score", 0.1, " / 100")

	text += "\nSETUP / INPUT CHANGES\n"
	text += "-------------------------\n"
	text += compare_raw_change(current_test, previous_test, "Mass", "mass_kg", 0.1, " kg")
	text += compare_raw_change(current_test, previous_test, "Tire Width", "tire_width_mm", 1.0, " mm")
	text += compare_raw_change(current_test, previous_test, "Tire Pressure", "tire_pressure_psi", 0.1, " psi")
	text += compare_raw_change(current_test, previous_test, "CdA", "cda_m2", 0.001, " m²")
	text += compare_raw_change(current_test, previous_test, "ClA", "cla_m2", 0.001, " m²")
	text += compare_raw_change(current_test, previous_test, "Brake Stability", "brake_stability_score", 0.01, "")

	return text


func build_engineering_read(current_test: Dictionary, previous_test: Dictionary) -> String:
	var lap_delta = get_float(current_test, "best_lap", -1.0) - get_float(previous_test, "best_lap", -1.0)
	var speed_delta = get_float(current_test, "max_speed_kmh", -1.0) - get_float(previous_test, "max_speed_kmh", -1.0)
	var cda_delta = get_float(current_test, "cda_m2", -1.0) - get_float(previous_test, "cda_m2", -1.0)
	var cla_delta = get_float(current_test, "cla_m2", -1.0) - get_float(previous_test, "cla_m2", -1.0)
	var grip_delta = get_float(current_test, "race_grip", -1.0) - get_float(previous_test, "race_grip", -1.0)

	var text := ""

	if lap_delta < -0.01:
		text += "Lap time improved. "
	elif lap_delta > 0.01:
		text += "Lap time got worse. "
	else:
		text += "Lap time stayed nearly the same. "

	if cda_delta > 0.001 and cla_delta > 0.001:
		text += "Aero added drag and downforce. "
	elif cda_delta < -0.001 and cla_delta < -0.001:
		text += "Aero reduced drag and downforce. "
	elif cda_delta < -0.001:
		text += "Drag reduced. "
	elif cla_delta > 0.001:
		text += "Downforce increased. "

	if speed_delta < -0.1:
		text += "Top speed dropped, likely from higher drag or gearing. "
	elif speed_delta > 0.1:
		text += "Top speed improved, likely from lower drag, gearing, or power. "

	if grip_delta > 0.01:
		text += "Race grip improved. "
	elif grip_delta < -0.01:
		text += "Race grip decreased. "

	if text == "":
		text = "No strong engineering trend detected."

	return text

func build_best_run_summary() -> String:
	var best_index = get_best_lap_index()

	if best_index < 0:
		return "BEST RUN\n-------------------------\nNo valid best lap found.\n"

	var best_test: Dictionary = history[best_index]

	return (
		"BEST RUN\n"
		+ "-------------------------\n"
		+ "Fastest saved run is Run #"
		+ str(get_int(best_test, "test_number", best_index + 1))
		+ " with a best lap of "
		+ format_time(get_float(best_test, "best_lap", -1.0))
		+ "."
	)





func _on_metric_selected(_index: int):
	update_visual_chart()

func update_visual_chart():
	if chart == null or metric_dropdown == null:
		return

	if history.size() == 0:
		chart.set_chart_data("No Data", [], [], "", false, -1)
		if insight_label != null:
			insight_label.text = "No saved race tests yet."
		return

	var selected_metric_index = metric_dropdown.selected
	if selected_metric_index < 0:
		selected_metric_index = 0

	var metadata = metric_dropdown.get_item_metadata(selected_metric_index)
	if typeof(metadata) != TYPE_DICTIONARY:
		return

	var key = str(metadata["key"])
	var title = str(metadata["title"])
	var suffix = str(metadata["suffix"])
	var lower_is_better = bool(metadata["lower_is_better"])

	var values: Array = []
	var graph_labels: Array = []
	var real_selected_index := -1

	for i in range(history.size()):
		var test: Dictionary = history[i]
		var value = get_float(test, key, -999999.0)

		if not is_valid_metric_value(key, value):
			continue

		if i == selected_index:
			real_selected_index = values.size()

		values.append(value)
		graph_labels.append("R" + str(get_int(test, "test_number", i + 1)))

	chart.set_chart_data(title, values, graph_labels, suffix, lower_is_better, real_selected_index)

	if insight_label != null:
		insight_label.text = build_chart_insight(key, title, values, lower_is_better, suffix)

func build_chart_insight(key: String, title: String, values: Array, lower_is_better: bool, suffix: String) -> String:
	if values.size() < 2:
		return "Need at least two saved tests to detect a trend."

	var first_value = values[0]
	var last_value = values[values.size() - 1]
	var delta = last_value - first_value

	var direction_text := ""

	if abs(delta) < 0.0001:
		direction_text = "has stayed almost unchanged"
	elif delta > 0.0:
		direction_text = "has increased by " + str(snapped(delta, 0.001)) + suffix
	else:
		direction_text = "has decreased by " + str(snapped(abs(delta), 0.001)) + suffix

	var text := title + " " + direction_text + " across saved runs. "

	match key:
		"best_lap":
			text += "Lower lap time means the total setup is improving."
		"max_speed_kmh":
			text += "Higher top speed usually means lower drag, better gearing, or more power."
		"cda_m2":
			text += "Lower CdA means less aerodynamic drag and better straight-line efficiency."
		"cla_m2":
			text += "Higher ClA means more downforce potential, usually improving cornering at the cost of drag."
		"race_grip":
			text += "Higher race grip usually improves cornering, but may come with tire or aero tradeoffs."
		"total_mass_kg":
			text += "Lower mass usually improves acceleration, braking, and handling."
		"gear_ratio":
			text += "Gear ratio changes shift the acceleration versus top-speed tradeoff."
		"tire_width_mm":
			text += "Wider tires can improve grip but may increase mass and rolling resistance."
		"rear_wing_angle":
			text += "Higher rear wing angle usually increases downforce and drag."
		"average_grip_usage":
			text += "Higher average grip usage means the car is spending more of the lap near the tire limit."
		"max_grip_usage":
			text += "Max grip usage shows whether the car is reaching or exceeding its traction limit."
		"average_slip_angle_deg":
			text += "Lower average slip angle usually means cleaner, more controlled cornering."
		"max_slip_angle_deg":
			text += "High max slip angle flags moments of sliding, oversteer, or aggressive corner entry."
		"peak_acceleration_mps2":
			text += "Peak acceleration reflects power delivery, traction, mass, and gearing."
		"peak_braking_mps2":
			text += "Peak race braking reflects brake force, tire grip, and downforce under deceleration."
		"average_downforce_n":
			text += "Average downforce helps explain corner speed and tire load during the race."
		"average_drag_force_n":
			text += "Average drag force shows the straight-line cost of the aero setup."
		_:
			text += "Compare this trend against lap time to judge whether the tradeoff is worth it."

	return text





func _on_correlation_metric_selected(_index: int):
	update_correlation_chart()

func update_correlation_chart():
	if scatter_chart == null or x_metric_dropdown == null or y_metric_dropdown == null:
		return

	if history.size() == 0:
		scatter_chart.set_scatter_data("No Data", [], "X", "Y", "", "", false, -1)
		if correlation_insight_label != null:
			correlation_insight_label.text = "No saved race tests yet."
		return

	var x_data = get_selected_dropdown_metric(x_metric_dropdown)
	var y_data = get_selected_dropdown_metric(y_metric_dropdown)

	if x_data.is_empty() or y_data.is_empty():
		return

	var x_key = str(x_data["key"])
	var y_key = str(y_data["key"])
	var x_title = str(x_data["title"])
	var y_title = str(y_data["title"])
	var x_suffix = str(x_data["suffix"])
	var y_suffix = str(y_data["suffix"])
	var y_lower_is_better = bool(y_data["lower_is_better"])

	var pairs: Array = []
	var real_selected_pair_index := -1

	for i in range(history.size()):
		var test: Dictionary = history[i]
		var x_value = get_float(test, x_key, -999999.0)
		var y_value = get_float(test, y_key, -999999.0)

		if not is_valid_metric_value(x_key, x_value):
			continue
		if not is_valid_metric_value(y_key, y_value):
			continue

		if i == selected_index:
			real_selected_pair_index = pairs.size()

		pairs.append({
			"x": x_value,
			"y": y_value,
			"label": "R" + str(get_int(test, "test_number", i + 1)),
			"history_index": i
		})

	var chart_title = y_title + " vs " + x_title

	scatter_chart.set_scatter_data(chart_title, pairs, x_title, y_title, x_suffix, y_suffix, y_lower_is_better, real_selected_pair_index)

	if correlation_insight_label != null:
		if pairs.size() == 0:
			correlation_insight_label.text = "No valid data pairs found for " + y_title + " vs " + x_title + ". Try another variable pair or save fresh race tests."
		else:
			correlation_insight_label.text = build_correlation_insight(x_key, y_key, x_title, y_title, pairs, y_lower_is_better, x_suffix, y_suffix)

func get_selected_dropdown_metric(dropdown: OptionButton) -> Dictionary:
	if dropdown == null:
		return {}

	var index = dropdown.selected
	if index < 0:
		index = 0

	var metadata = dropdown.get_item_metadata(index)
	if typeof(metadata) != TYPE_DICTIONARY:
		return {}

	return metadata

func build_correlation_insight(x_key: String, y_key: String, x_title: String, y_title: String, pairs: Array, y_lower_is_better: bool, x_suffix: String, y_suffix: String) -> String:
	if pairs.size() < 2:
		return "Need at least two valid saved tests to calculate correlation."

	if not has_metric_variation(pairs, "x") or not has_metric_variation(pairs, "y"):
		return "Correlation needs variation in both metrics. Try changing more setup values across saved tests."

	var r = calculate_pearson_correlation(pairs)
	var abs_r = abs(r)

	var strength := "very weak"
	if abs_r >= 0.85:
		strength = "very strong"
	elif abs_r >= 0.65:
		strength = "strong"
	elif abs_r >= 0.40:
		strength = "moderate"
	elif abs_r >= 0.20:
		strength = "weak"

	var direction := "positive"
	if r < 0.0:
		direction = "negative"

	var text := ""
	text += "Pearson r = " + str(snapped(r, 0.001)) + ". "
	text += "This is a " + strength + " " + direction + " relationship across " + str(pairs.size()) + " saved tests. "

	if r > 0.0:
		text += "As " + x_title + " increases, " + y_title + " tends to increase. "
	elif r < 0.0:
		text += "As " + x_title + " increases, " + y_title + " tends to decrease. "
	else:
		text += "There is no clear linear relationship. "

	if y_lower_is_better:
		if r > 0.0:
			text += "Because lower " + y_title + " is better, higher " + x_title + " appears to hurt performance here. "
		elif r < 0.0:
			text += "Because lower " + y_title + " is better, higher " + x_title + " appears to help performance here. "
	else:
		if r > 0.0:
			text += "Because higher " + y_title + " is better, higher " + x_title + " appears to help performance here. "
		elif r < 0.0:
			text += "Because higher " + y_title + " is better, higher " + x_title + " appears to hurt performance here. "

	text += build_domain_correlation_note(x_key, y_key)
	return text

func build_domain_correlation_note(x_key: String, y_key: String) -> String:
	if x_key == "cda_m2" and y_key == "max_speed_kmh":
		return " This is a key aero check: higher drag area should usually reduce top speed."
	if x_key == "cla_m2" and y_key == "best_lap":
		return " This checks the downforce tradeoff: more downforce may improve lap time until drag starts costing too much."
	if x_key == "cda_m2" and y_key == "best_lap":
		return " This checks whether added drag is worth it for the lap-time gain."
	if x_key == "total_mass_kg" and y_key == "best_lap":
		return " This checks mass sensitivity: heavier setups usually hurt acceleration and handling."
	if x_key == "tire_width_mm" and y_key == "race_grip":
		return " This checks tire sensitivity: wider tires should generally improve grip but may add mass or rolling resistance."
	if x_key == "rear_wing_angle" and y_key == "best_lap":
		return " This checks rear wing tradeoff: more angle usually adds downforce and drag."
	if x_key == "engine_power_hp" and y_key == "max_speed_kmh":
		return " This checks power sensitivity: higher power should generally improve straight-line performance."
	if x_key == "cla_m2" and y_key == "average_downforce_n":
		return " This checks whether saved downforce area is actually producing more downforce during races."
	if x_key == "cda_m2" and y_key == "average_drag_force_n":
		return " This checks whether drag area is producing the expected drag penalty during races."
	if x_key == "race_grip" and y_key == "average_grip_usage":
		return " This checks whether added grip is being used on track or left unused."
	if x_key == "average_slip_angle_deg" and y_key == "best_lap":
		return " This checks whether sliding is costing lap time."
	return " Use this graph to decide whether the setup change is actually worth the performance tradeoff."

func calculate_pearson_correlation(pairs: Array) -> float:
	if pairs.size() < 2:
		return 0.0

	var mean_x := 0.0
	var mean_y := 0.0

	for pair in pairs:
		mean_x += float(pair["x"])
		mean_y += float(pair["y"])

	mean_x /= float(pairs.size())
	mean_y /= float(pairs.size())

	var numerator := 0.0
	var denom_x := 0.0
	var denom_y := 0.0

	for pair in pairs:
		var dx = float(pair["x"]) - mean_x
		var dy = float(pair["y"]) - mean_y
		numerator += dx * dy
		denom_x += dx * dx
		denom_y += dy * dy

	var denominator = sqrt(denom_x * denom_y)
	if denominator <= 0.000001:
		return 0.0

	return numerator / denominator

func has_metric_variation(pairs: Array, axis_key: String) -> bool:
	if pairs.size() < 2:
		return false

	var first_value = float(pairs[0][axis_key])
	for pair in pairs:
		if abs(float(pair[axis_key]) - first_value) > 0.0001:
			return true

	return false





func _on_sweep_parameter_selected(_index: int):
	set_sweep_defaults_from_selected_parameter()

func _on_reset_sweep_range_pressed():
	set_sweep_defaults_from_selected_parameter()
	if sweep_status_label != null:
		sweep_status_label.text = "Sweep range reset."

func set_sweep_defaults_from_selected_parameter():
	if sweep_parameter_dropdown == null:
		return

	var data = get_selected_dropdown_metric(sweep_parameter_dropdown)
	if data.is_empty():
		return

	if sweep_start_input != null:
		sweep_start_input.text = str(data["default_start"])
	if sweep_end_input != null:
		sweep_end_input.text = str(data["default_end"])
	if sweep_step_input != null:
		sweep_step_input.text = str(data["default_step"])

func build_sweep_intro_text() -> String:
	return (
		"SWEEP TEST\n"
		+ "-------------------------\n"
		+ "Choose a setup parameter and test a range of values.\n\n"
		+ "This is an instant engineering estimate using your latest saved race/wind-tunnel baseline. "
		+ "It does not drive the car around the track yet.\n\n"
		+ "Good first sweeps:\n"
		+ "• Rear Wing Angle: 4 to 18 step 2\n"
		+ "• Gear Ratio: 0.75 to 1.35 step 0.10\n"
		+ "• Tire Width: 180 to 320 step 20\n"
	)

func _on_run_sweep_pressed():
	if history.size() == 0:
		if sweep_status_label != null:
			sweep_status_label.text = "No saved race data. Run and save at least one race first."
		return

	var data = get_selected_dropdown_metric(sweep_parameter_dropdown)
	if data.is_empty():
		return

	var start_value = parse_float_or_default(sweep_start_input.text, float(data["default_start"]))
	var end_value = parse_float_or_default(sweep_end_input.text, float(data["default_end"]))
	var step_value = parse_float_or_default(sweep_step_input.text, float(data["default_step"]))

	if abs(step_value) <= 0.0001:
		if sweep_status_label != null:
			sweep_status_label.text = "Step size cannot be zero."
		return

	if start_value > end_value and step_value > 0.0:
		step_value = -step_value
	elif start_value < end_value and step_value < 0.0:
		step_value = -step_value

	sweep_rows.clear()
	best_sweep_row.clear()

	var baseline = get_sweep_baseline()
	var key = str(data["key"])
	var title = str(data["title"])
	var suffix = str(data["suffix"])

	var value = start_value
	var safety_count := 0

	while true:
		if step_value > 0.0 and value > end_value + 0.0001:
			break
		if step_value < 0.0 and value < end_value - 0.0001:
			break

		var row = evaluate_sweep_value(key, title, suffix, value, baseline)
		sweep_rows.append(row)

		value += step_value
		safety_count += 1
		if safety_count > 80:
			break

	best_sweep_row = get_best_sweep_row(sweep_rows)

	if sweep_result_label != null:
		sweep_result_label.text = build_sweep_result_text(title, suffix, sweep_rows, best_sweep_row)

	if sweep_status_label != null:
		if best_sweep_row.is_empty():
			sweep_status_label.text = "Sweep complete, but no best row found."
		else:
			sweep_status_label.text = "Best predicted setup: " + title + " = " + format_number(float(best_sweep_row["value"]), 0.001, suffix)


func get_sweep_baseline() -> Dictionary:
	
	
	
	var test: Dictionary = get_baseline_race_for_prediction()

	
	
	return {
		"best_lap": get_float_with_default(test, "best_lap", 8.5),
		"max_speed_kmh": get_float_with_default(test, "max_speed_kmh", 160.0),
		"average_speed_kmh": get_float_with_default(test, "average_speed_kmh", 95.0),
		"race_grip": get_float_with_default(test, "race_grip", 1.0),
		"total_mass_kg": get_float_with_default(test, "total_mass_kg", 700.0),
		"cda_m2": get_float_with_default(test, "cda_m2", 0.60),
		"cla_m2": get_float_with_default(test, "cla_m2", 0.45),
		"rear_wing_angle": get_float_with_default(test, "rear_wing_angle", 10.0),
		"front_wing_angle": get_float_with_default(test, "front_wing_angle", 8.0),
		"gear_ratio": get_float_with_default(test, "gear_ratio", 1.0),
		"tire_width_mm": get_float_with_default(test, "tire_width_mm", 240.0),
		"ride_height_mm": get_float_with_default(test, "ride_height_mm", 80.0),
		"body_mass_kg": get_float_with_default(test, "body_mass_kg", 620.0),
		"engine_power_hp": get_float_with_default(test, "engine_power_hp", 300.0),
		"baseline_is_real": not test.is_empty()
	}


func get_baseline_race_for_prediction() -> Dictionary:
	
	
	
	if selected_index >= 0 and selected_index < history.size():
		var selected_test = history[selected_index]
		if selected_test is Dictionary and is_real_race_result(selected_test):
			return selected_test

	
	for i in range(history.size() - 1, -1, -1):
		var test = history[i]
		if test is Dictionary and is_real_race_result(test):
			return test

	return {}


func get_real_lap_race_history() -> Array:
	var real_races: Array = []

	for item in history:
		if item is Dictionary and is_real_race_result(item):
			real_races.append(item)

	return real_races


func is_real_race_result(test: Dictionary) -> bool:
	if test.is_empty():
		return false

	
	if test.has("calibration_eligible") and not bool(test["calibration_eligible"]):
		return false

	if test.has("quick_sim_eligible") and not bool(test["quick_sim_eligible"]):
		return false

	if test.has("test_category"):
		var category = str(test["test_category"]).to_lower()
		if category != "race" and category != "circuit" and category != "circuit race":
			return false

	
	var result_type = str(test.get("result_type", "")).to_lower()
	var test_type = str(test.get("test_type", "")).to_lower()
	var source_text = str(test.get("source", "")).to_lower()
	var track_name = str(test.get("track_name", "")).to_lower()
	var combined = result_type + " " + test_type + " " + source_text + " " + track_name

	var banned_words = [
		"quick",
		"sim",
		"simulation",
		"straight-line",
		"straight line",
		"acceleration test",
		"engineering straight-line",
		"physics calibration",
		"sweep",
		"skidpad",
		"cornering",
		"braking",
		"brake test"
	]

	for word in banned_words:
		if combined.find(word) >= 0:
			return false

	
	var straight_line_keys = [
		"time_60_kmh",
		"time_100_kmh",
		"time_160_kmh",
		"distance_60_kmh_m",
		"distance_100_kmh_m",
		"distance_160_kmh_m",
		"max_acceleration_mps2",
		"final_longitudinal_usage"
	]

	for key in straight_line_keys:
		if test.has(key):
			return false

	if test.has("is_quick_sim") and bool(test["is_quick_sim"]):
		return false

	var lap = get_quick_sim_baseline_lap_time(test)
	if lap <= 5.0:
		return false

	return true


func is_lap_based_result_for_display(test: Dictionary) -> bool:
	if test.is_empty():
		return false

	
	if is_real_race_result(test):
		return true

	if test.has("is_quick_sim") and bool(test["is_quick_sim"]):
		return true

	var result_type = str(test.get("result_type", "")).to_lower()
	var test_type = str(test.get("test_type", "")).to_lower()
	var combined = result_type + " " + test_type

	if combined.find("quick") >= 0 and combined.find("sim") >= 0:
		return true

	return false


func get_quick_sim_baseline_lap_time(test: Dictionary) -> float:
	if test.has("best_lap"):
		return float(test["best_lap"])

	if test.has("best_lap_time"):
		return float(test["best_lap_time"])

	if test.has("lap_time"):
		return float(test["lap_time"])

	return -1.0


func calculate_stable_lap_prediction(
	base_lap: float,
	base_speed: float,
	base_avg_speed: float,
	base_grip: float,
	base_mass: float,
	base_cda: float,
	base_cla: float,
	predicted_speed: float,
	predicted_avg_speed: float,
	predicted_grip: float,
	predicted_mass: float,
	predicted_cda: float,
	predicted_cla: float
) -> float:
	
	
	base_lap = max(base_lap, 1.0)
	base_speed = max(base_speed, 1.0)
	base_avg_speed = max(base_avg_speed, 1.0)
	base_grip = max(base_grip, 0.05)
	base_mass = max(base_mass, 1.0)
	base_cda = max(base_cda, 0.05)
	base_cla = max(base_cla, 0.05)

	var drag_ratio = predicted_cda / base_cda
	var downforce_ratio = predicted_cla / base_cla
	var speed_ratio = predicted_speed / base_speed
	var avg_speed_ratio = predicted_avg_speed / base_avg_speed
	var grip_ratio = predicted_grip / base_grip
	var mass_ratio = predicted_mass / base_mass

	var drag_penalty = (drag_ratio - 1.0) * base_lap * 0.10
	var downforce_gain = (downforce_ratio - 1.0) * base_lap * 0.045
	var speed_gain = (speed_ratio - 1.0) * base_lap * 0.12
	var avg_speed_gain = (avg_speed_ratio - 1.0) * base_lap * 0.08
	var grip_gain = (grip_ratio - 1.0) * base_lap * 0.18
	var mass_penalty = (mass_ratio - 1.0) * base_lap * 0.14

	var lap_delta = drag_penalty - downforce_gain - speed_gain - avg_speed_gain - grip_gain + mass_penalty
	var raw_lap = base_lap + lap_delta

	
	
	var lower_limit = max(base_lap * 0.72, 1.0)
	var upper_limit = base_lap * 1.38

	return clamp(raw_lap, lower_limit, upper_limit)


func evaluate_sweep_value(key: String, title: String, suffix: String, value: float, baseline: Dictionary) -> Dictionary:
	var base_lap = float(baseline["best_lap"])
	var base_speed = float(baseline["max_speed_kmh"])
	var base_avg_speed = float(baseline["average_speed_kmh"])
	var base_grip = float(baseline["race_grip"])
	var base_mass = float(baseline["total_mass_kg"])
	var base_cda = float(baseline["cda_m2"])
	var base_cla = float(baseline["cla_m2"])
	var base_value = float(baseline.get(key, value))

	var predicted_cda = base_cda
	var predicted_cla = base_cla
	var predicted_speed = base_speed
	var predicted_avg_speed = base_avg_speed
	var predicted_grip = base_grip
	var predicted_mass = base_mass

	var delta = value - base_value

	match key:
		"rear_wing_angle":
			predicted_cda += delta * 0.0040
			predicted_cla += delta * 0.0120
			predicted_speed -= delta * 0.35
			predicted_grip += delta * 0.0040
		"front_wing_angle":
			predicted_cda += delta * 0.0032
			predicted_cla += delta * 0.0090
			predicted_speed -= delta * 0.28
			predicted_grip += delta * 0.0030
		"gear_ratio":
			var ratio_delta = value - base_value
			predicted_speed -= ratio_delta * 8.0
			predicted_avg_speed += ratio_delta * 2.2
		"tire_width_mm":
			predicted_grip += delta * 0.00075
			predicted_mass += delta * 0.030
			predicted_speed -= delta * 0.010
		"ride_height_mm":
			var optimum_height := 75.0
			var old_error = abs(base_value - optimum_height)
			var new_error = abs(value - optimum_height)
			var improvement = old_error - new_error
			predicted_grip += improvement * 0.0009
			predicted_cda -= improvement * 0.00055
			predicted_speed += improvement * 0.025
		"body_mass_kg":
			predicted_mass += delta
			predicted_speed -= delta * 0.006
			predicted_avg_speed -= delta * 0.004
		"engine_power_hp":
			predicted_speed += delta * 0.030
			predicted_avg_speed += delta * 0.016
		_:
			pass

	predicted_cda = max(predicted_cda, 0.15)
	predicted_cla = max(predicted_cla, 0.0)
	predicted_speed = clamp(predicted_speed, base_speed * 0.70, base_speed * 1.30)
	predicted_avg_speed = clamp(predicted_avg_speed, base_avg_speed * 0.70, base_avg_speed * 1.30)
	predicted_grip = clamp(predicted_grip, base_grip * 0.70, base_grip * 1.35)
	predicted_mass = max(predicted_mass, 100.0)

	var predicted_lap = calculate_stable_lap_prediction(
		base_lap,
		base_speed,
		base_avg_speed,
		base_grip,
		base_mass,
		base_cda,
		base_cla,
		predicted_speed,
		predicted_avg_speed,
		predicted_grip,
		predicted_mass,
		predicted_cda,
		predicted_cla
	)

	var score = predicted_lap

	return {
		"parameter": title,
		"key": key,
		"value": value,
		"suffix": suffix,
		"predicted_lap": predicted_lap,
		"predicted_cda": predicted_cda,
		"predicted_cla": predicted_cla,
		"predicted_speed": predicted_speed,
		"predicted_avg_speed": predicted_avg_speed,
		"predicted_grip": predicted_grip,
		"predicted_mass": predicted_mass,
		"score": score
	}

func get_best_sweep_row(rows: Array) -> Dictionary:
	if rows.size() == 0:
		return {}

	var best_row: Dictionary = rows[0]
	var best_score = float(best_row["score"])

	for row in rows:
		var score = float(row["score"])
		if score < best_score:
			best_score = score
			best_row = row

	return best_row

func build_sweep_result_text(title: String, suffix: String, rows: Array, best_row: Dictionary) -> String:
	if rows.size() == 0:
		return build_sweep_intro_text()

	var text := ""
	text += "SWEEP RESULT: " + title + "\n"
	text += "-------------------------\n"

	if not best_row.is_empty():
		text += "Best predicted value: " + format_number(float(best_row["value"]), 0.001, suffix) + "\n"
		text += "Predicted best lap: " + format_time(float(best_row["predicted_lap"])) + "\n\n"

	text += "Value | Lap | Top Speed | Grip | CdA | ClA | Mass\n"
	text += "-------------------------\n"

	for row in rows:
		var marker = "  "
		if not best_row.is_empty() and abs(float(row["value"]) - float(best_row["value"])) < 0.0001:
			marker = "★ "

		text += (
			marker
			+ format_number(float(row["value"]), 0.001, suffix)
			+ " | " + format_time(float(row["predicted_lap"]))
			+ " | " + format_number(float(row["predicted_speed"]), 0.1, " km/h")
			+ " | " + format_number(float(row["predicted_grip"]), 0.01, "")
			+ " | " + format_number(float(row["predicted_cda"]), 0.001, " m²")
			+ " | " + format_number(float(row["predicted_cla"]), 0.001, " m²")
			+ " | " + format_number(float(row["predicted_mass"]), 0.1, " kg")
			+ "\n"
		)

	text += "\nENGINEERING NOTE\n"
	text += "-------------------------\n"
	text += "This is a prediction sweep, not a driven lap simulation. Use it to choose promising setups, then validate the best setup with a real race run."

	return text

func _on_apply_best_sweep_pressed():
	if best_sweep_row.is_empty():
		if sweep_status_label != null:
			sweep_status_label.text = "Run a sweep first."
		return

	var key = str(best_sweep_row["key"])
	var value = float(best_sweep_row["value"])
	var success = apply_sweep_value_to_selected_car(key, value)

	if sweep_status_label != null:
		if success:
			sweep_status_label.text = "Applied best predicted " + str(best_sweep_row["parameter"]) + " = " + format_number(value, 0.001, str(best_sweep_row["suffix"])) + ". Validate it with a race."
		else:
			sweep_status_label.text = "Could not apply automatically. The prediction is still valid, but this parameter name may differ in your car scripts."

func apply_sweep_value_to_selected_car(key: String, value: float) -> bool:
	var car = null
	if GameState.has_method("get_selected_car"):
		car = GameState.get_selected_car()

	if car == null:
		return false

	var data = get_selected_dropdown_metric(sweep_parameter_dropdown)
	if data.is_empty():
		return false

	var subsystem_names: Array = data["subsystem_names"]
	var property_names: Array = data["property_names"]

	var applied := false

	for subsystem_name in subsystem_names:
		var subsystem = get_object_property_value(car, str(subsystem_name))
		if subsystem == null:
			continue

		for property_name in property_names:
			if set_object_property_if_exists(subsystem, str(property_name), value):
				applied = true
				break

		if applied:
			break

	if not applied:
		for property_name in property_names:
			if set_object_property_if_exists(car, str(property_name), value):
				applied = true
				break

	if applied:
		if car.has_method("calculate_stats"):
			car.calculate_stats()
		if car.has_method("recalculate"):
			car.recalculate()
		if GameState.has_method("recalculate_selected_car"):
			GameState.recalculate_selected_car()

	return applied

func get_object_property_value(obj, property_name: String):
	if obj == null:
		return null

	if object_has_property(obj, property_name):
		return obj.get(property_name)

	return null

func set_object_property_if_exists(obj, property_name: String, value) -> bool:
	if obj == null:
		return false

	if object_has_property(obj, property_name):
		obj.set(property_name, value)
		return true

	return false

func object_has_property(obj, property_name: String) -> bool:
	if obj == null:
		return false

	for info in obj.get_property_list():
		if info.has("name") and str(info["name"]) == property_name:
			return true

	return false





func build_trends_text() -> String:
	if history.size() == 0:
		return "No trend data available."

	var text := ""
	text += "QUICK TREND BARS\n"
	text += "-------------------------\n"
	text += "Bar length means better result for that metric.\n\n"

	text += build_metric_bar_section("Best Lap", "best_lap", 0.01, " s", false)
	text += "\n"
	text += build_metric_bar_section("Max Speed", "max_speed_kmh", 0.1, " km/h", true)
	text += "\n"
	text += build_metric_bar_section("CdA", "cda_m2", 0.001, " m²", false)
	text += "\n"
	text += build_metric_bar_section("ClA", "cla_m2", 0.001, " m²", true)
	text += "\n"
	text += build_metric_bar_section("Race Grip", "race_grip", 0.01, "", true)
	text += "\n"
	text += build_metric_bar_section("Total Mass", "total_mass_kg", 0.1, " kg", false)

	return text

func build_metric_bar_section(label: String, key: String, snap_step: float, suffix: String, higher_is_better: bool) -> String:
	var values: Array = []

	for test in history:
		var value = get_float(test, key, -999999.0)
		if is_valid_metric_value(key, value):
			values.append(value)

	if values.size() == 0:
		return label + "\nNo data.\n"

	var min_value = values[0]
	var max_value = values[0]

	for value in values:
		min_value = min(min_value, value)
		max_value = max(max_value, value)

	var text := ""
	text += label + "\n"

	var max_rows = min(history.size(), 8)
	var start_index = max(0, history.size() - max_rows)

	for i in range(start_index, history.size()):
		var test: Dictionary = history[i]
		var value = get_float(test, key, -999999.0)

		if not is_valid_metric_value(key, value):
			continue

		var normalized := 1.0
		if abs(max_value - min_value) > 0.0001:
			normalized = (value - min_value) / (max_value - min_value)
		if not higher_is_better:
			normalized = 1.0 - normalized

		var bar_length = int(round(clamp(normalized, 0.0, 1.0) * 18.0))
		var bar = make_bar(bar_length, 18)

		text += (
			"Run #"
			+ str(get_int(test, "test_number", i + 1))
			+ " | "
			+ bar
			+ " "
			+ format_number(value, snap_step, suffix)
			+ "\n"
		)

	return text

func make_bar(filled: int, total: int) -> String:
	var text := ""
	for i in range(total):
		if i < filled:
			text += "█"
		else:
			text += "░"
	return text






func _on_quick_sim_pressed():
	var result = build_quick_sim_result()

	if result.is_empty():
		if status_label != null:
			status_label.text = "Quick Sim needs one real saved race first. Run/save a real race, then simulate from that baseline."
		if sweep_status_label != null:
			sweep_status_label.text = "Quick Sim needs a real race baseline first."
		return

	var saved = save_quick_sim_result(result)

	if not saved:
		if status_label != null:
			status_label.text = "Quick Sim generated, but could not save to GameState history."
		return

	load_history()
	populate_test_list()

	if history.size() > 0:
		select_test(history.size() - 1)

	if status_label != null:
		status_label.text = "Quick Sim saved as Run #" + str(get_int(result, "test_number", history.size())) + "."

	if sweep_status_label != null:
		sweep_status_label.text = "Quick Sim saved. Use Run Graph/Correlation to compare it against real races."


func build_quick_sim_result() -> Dictionary:
	
	
	var real_baseline_test = get_baseline_race_for_prediction()
	if real_baseline_test.is_empty():
		return {}

	var baseline = get_sweep_baseline()
	var specs = get_current_car_specs(baseline)

	if specs.is_empty():
		return {}

	var base_lap = float(baseline["best_lap"])
	var base_speed = float(baseline["max_speed_kmh"])
	var base_avg_speed = float(baseline["average_speed_kmh"])
	var base_grip = float(baseline["race_grip"])
	var base_mass = float(baseline["total_mass_kg"])
	var base_cda = float(baseline["cda_m2"])
	var base_cla = float(baseline["cla_m2"])

	var rear_angle = float(specs["rear_wing_angle"])
	var front_angle = float(specs["front_wing_angle"])
	var gear_ratio = float(specs["gear_ratio"])
	var tire_width = float(specs["tire_width_mm"])
	var ride_height = float(specs["ride_height_mm"])
	var body_mass = float(specs["body_mass_kg"])
	var engine_power = float(specs["engine_power_hp"])

	var rear_delta = rear_angle - float(baseline["rear_wing_angle"])
	var front_delta = front_angle - float(baseline["front_wing_angle"])
	var gear_delta = gear_ratio - float(baseline["gear_ratio"])
	var tire_delta = tire_width - float(baseline["tire_width_mm"])
	var mass_delta = body_mass - float(baseline["body_mass_kg"])
	var power_delta = engine_power - float(baseline["engine_power_hp"])

	var predicted_cda = base_cda
	var predicted_cla = base_cla
	var predicted_speed = base_speed
	var predicted_avg_speed = base_avg_speed
	var predicted_grip = base_grip
	var predicted_mass = base_mass

	
	predicted_cda += rear_delta * 0.0040
	predicted_cda += front_delta * 0.0032
	predicted_cla += rear_delta * 0.0120
	predicted_cla += front_delta * 0.0090
	predicted_speed -= rear_delta * 0.35
	predicted_speed -= front_delta * 0.28
	predicted_grip += rear_delta * 0.0040
	predicted_grip += front_delta * 0.0030

	predicted_speed -= gear_delta * 8.0
	predicted_avg_speed += gear_delta * 2.2

	predicted_grip += tire_delta * 0.00075
	predicted_mass += tire_delta * 0.030
	predicted_speed -= tire_delta * 0.010

	var optimum_height := 75.0
	var old_height_error = abs(float(baseline["ride_height_mm"]) - optimum_height)
	var new_height_error = abs(ride_height - optimum_height)
	var height_improvement = old_height_error - new_height_error
	predicted_grip += height_improvement * 0.0009
	predicted_cda -= height_improvement * 0.00055
	predicted_speed += height_improvement * 0.025

	predicted_mass += mass_delta
	predicted_speed -= mass_delta * 0.006
	predicted_avg_speed -= mass_delta * 0.004
	predicted_speed += power_delta * 0.030
	predicted_avg_speed += power_delta * 0.016

	predicted_cda = max(predicted_cda, 0.15)
	predicted_cla = max(predicted_cla, 0.0)
	predicted_speed = clamp(predicted_speed, base_speed * 0.70, base_speed * 1.30)
	predicted_avg_speed = clamp(predicted_avg_speed, base_avg_speed * 0.70, base_avg_speed * 1.30)
	predicted_grip = clamp(predicted_grip, base_grip * 0.70, base_grip * 1.35)
	predicted_mass = max(predicted_mass, 100.0)

	var predicted_best_lap = calculate_stable_lap_prediction(
		base_lap,
		base_speed,
		base_avg_speed,
		base_grip,
		base_mass,
		base_cda,
		base_cla,
		predicted_speed,
		predicted_avg_speed,
		predicted_grip,
		predicted_mass,
		predicted_cda,
		predicted_cla
	)

	var predicted_total_time = predicted_best_lap * 3.0

	var result: Dictionary = {}
	result["test_number"] = get_next_test_number()
	result["result_type"] = "Quick Sim"
	result["source"] = "Quick Sim"
	result["test_type"] = "Quick Sim Lap Prediction"
	result["test_category"] = "simulation"
	result["is_quick_sim"] = true
	result["quick_sim_eligible"] = false
	result["lap_sim_eligible"] = true
	result["calibration_eligible"] = false
	result["simulation_note"] = "Predicted from selected car specs using the latest real race as calibration baseline. Validate with a real race."
	result["baseline_test_number"] = get_int(real_baseline_test, "test_number", -1)
	result["baseline_best_lap"] = base_lap

	result["total_time"] = predicted_total_time
	result["best_lap"] = predicted_best_lap
	result["max_speed_kmh"] = predicted_speed
	result["average_speed_kmh"] = predicted_avg_speed
	result["race_top_speed_kmh"] = predicted_speed
	result["race_grip"] = predicted_grip
	result["total_mass_kg"] = predicted_mass

	result["cd"] = predicted_cda / max(float(specs["frontal_area_m2"]), 0.1)
	result["c_downforce"] = predicted_cla / max(float(specs["frontal_area_m2"]), 0.1)
	result["cda_m2"] = predicted_cda
	result["cla_m2"] = predicted_cla
	result["front_aero_balance_percent"] = clamp(48.0 + front_delta * 0.9 - rear_delta * 0.55, 35.0, 65.0)
	result["aero_efficiency"] = predicted_cla / max(predicted_cda, 0.001)
	result["front_wing_angle"] = front_angle
	result["rear_wing_angle"] = rear_angle
	result["wind_speed"] = float(specs["wind_speed"])

	result["gear_ratio"] = gear_ratio
	result["acceleration_bias"] = clamp(gear_ratio, 0.5, 1.8)
	result["top_speed_bias"] = clamp(2.0 - gear_ratio, 0.4, 1.6)
	result["shift_efficiency"] = float(specs["shift_efficiency"])

	result["tire_width_mm"] = tire_width
	result["tire_pressure_psi"] = float(specs["tire_pressure_psi"])
	result["tire_grip_multiplier"] = predicted_grip
	result["tire_rolling_resistance_multiplier"] = float(specs["tire_rolling_resistance_multiplier"])

	result["ride_height_mm"] = ride_height
	result["frontal_area_m2"] = float(specs["frontal_area_m2"])
	result["body_mass_kg"] = body_mass
	result["engine_power_hp"] = engine_power
	result["engine_mass_kg"] = float(specs["engine_mass_kg"])

	return result

func get_current_car_specs(baseline: Dictionary) -> Dictionary:
	var car = null
	if GameState.has_method("get_selected_car"):
		car = GameState.get_selected_car()

	if car != null:
		if car.has_method("calculate_stats"):
			car.calculate_stats()
		elif car.has_method("recalculate"):
			car.recalculate()

	var specs: Dictionary = {}

	specs["rear_wing_angle"] = read_car_number(car, ["aero", "car_aero"], ["rear_wing_angle", "rear_angle", "rearWingAngle"], float(baseline["rear_wing_angle"]))
	specs["front_wing_angle"] = read_car_number(car, ["aero", "car_aero"], ["front_wing_angle", "front_angle", "frontWingAngle"], float(baseline["front_wing_angle"]))
	specs["gear_ratio"] = read_car_number(car, ["gearbox", "gear"], ["gear_ratio", "final_drive_ratio", "ratio"], float(baseline["gear_ratio"]))
	specs["tire_width_mm"] = read_car_number(car, ["tires", "tire"], ["tire_width_mm", "width_mm", "tire_width"], float(baseline["tire_width_mm"]))
	specs["ride_height_mm"] = read_car_number(car, ["suspension"], ["ride_height_mm", "ride_height", "height_mm"], float(baseline["ride_height_mm"]))
	specs["body_mass_kg"] = read_car_number(car, ["body"], ["chassis_mass_kg", "body_mass_kg", "mass_kg", "mass"], float(baseline["body_mass_kg"]))
	specs["engine_power_hp"] = read_car_number(car, ["engine"], ["engine_power_hp", "power_hp", "horsepower", "hp"], float(baseline["engine_power_hp"]))

	specs["frontal_area_m2"] = read_car_number(car, ["body", "aero"], ["frontal_area_m2", "frontal_area", "area_m2"], 1.6)
	specs["engine_mass_kg"] = read_car_number(car, ["engine"], ["engine_mass_kg", "mass_kg", "mass"], 120.0)
	specs["tire_pressure_psi"] = read_car_number(car, ["tires", "tire"], ["tire_pressure_psi", "pressure_psi", "pressure"], 28.0)
	specs["tire_rolling_resistance_multiplier"] = read_car_number(car, ["tires", "tire"], ["rolling_resistance_multiplier", "tire_rolling_resistance_multiplier", "rolling_resistance"], 1.0)
	specs["shift_efficiency"] = read_car_number(car, ["gearbox", "gear"], ["shift_efficiency", "efficiency"], 0.92)
	specs["wind_speed"] = read_game_state_number(["saved_wind_speed", "wind_speed", "last_wind_speed"], 45.0)

	return specs


func read_car_number(car, subsystem_names: Array, property_names: Array, fallback: float) -> float:
	if car == null:
		return fallback

	for property_name in property_names:
		if object_has_property(car, str(property_name)):
			return float(car.get(str(property_name)))

	for subsystem_name in subsystem_names:
		var subsystem = get_object_property_value(car, str(subsystem_name))
		if subsystem == null:
			continue

		for property_name in property_names:
			if object_has_property(subsystem, str(property_name)):
				return float(subsystem.get(str(property_name)))

	return fallback


func read_game_state_number(property_names: Array, fallback: float) -> float:
	for property_name in property_names:
		if object_has_property(GameState, str(property_name)):
			return float(GameState.get(str(property_name)))

	return fallback


func save_quick_sim_result(result: Dictionary) -> bool:
	if result == null or result.is_empty():
		return false

	var before_size := 0

	if GameState.has_method("get_race_test_history"):
		var before_history = GameState.get_race_test_history()

		if before_history is Array:
			before_size = before_history.size()


	if GameState.has_method("save_quick_sim_test_result"):
		GameState.save_quick_sim_test_result(result)
	elif GameState.has_method("save_race_test_result"):
		GameState.save_race_test_result(result)
	else:
		return false

	var after_size := 0

	if GameState.has_method("get_race_test_history"):
		var after_history = GameState.get_race_test_history()

		if after_history is Array:
			after_size = after_history.size()


	return after_size > before_size


func get_next_test_number() -> int:
	var max_number := 0

	for test in history:
		if test is Dictionary:
			max_number = max(max_number, get_int(test, "test_number", 0))

	return max_number + 1






func _on_export_csv_pressed():
	if history.size() == 0:
		status_label.text = "No race history to export."
		return

	var path = "user://aeroracer_race_history.csv"
	var file = FileAccess.open(path, FileAccess.WRITE)

	if file == null:
		status_label.text = "CSV export failed."
		return

	var keys = get_csv_keys()
	file.store_line(join_csv(keys))

	for test in history:
		var row: Array = []
		for key in keys:
			if test.has(key):
				row.append(str(test[key]))
			else:
				row.append("")
		file.store_line(join_csv(row))

	file.close()
	status_label.text = "Exported CSV. Check Output for path."
	print("Exported Aeroracer CSV to: ", ProjectSettings.globalize_path(path))

func get_csv_keys() -> Array:
	return [
		"test_number",
		"result_type",
		"source",
		"is_quick_sim",
		"simulation_note",
		"total_time",
		"best_lap",
		"max_speed_kmh",
		"average_speed_kmh",
		"time_60_kmh",
		"time_100_kmh",
		"time_160_kmh",
		"distance_60_kmh_m",
		"distance_100_kmh_m",
		"distance_160_kmh_m",
		"max_acceleration_mps2",
		"max_cornering_speed_kmh",
		"max_lateral_g",
		"max_lateral_acceleration_mps2",
		"cornering_score",
		"grip_usage",
		"skidpad_lap_time_seconds",
		"skidpad_radius_m",
		"handling_balance",
		"stability_score",
		"downforce_balance",
		"braking_distance_100_0_m",
		"braking_time_100_0_s",
		"braking_distance_160_0_m",
		"braking_time_160_0_s",
		"peak_braking_g",
		"brake_score",
		"brake_grip_usage",
		"brake_stability_score",
		"brake_fade_warning",
		"telemetry_sample_count",
		"average_speed_telemetry_kmh",
		"max_speed_telemetry_kmh",
		"average_acceleration_mps2",
		"peak_acceleration_mps2",
		"average_braking_mps2",
		"peak_braking_mps2",
		"average_grip_usage",
		"max_grip_usage",
		"average_slip_angle_deg",
		"max_slip_angle_deg",
		"average_downforce_n",
		"max_downforce_n",
		"average_drag_force_n",
		"max_drag_force_n",
		"average_throttle_input",
		"average_brake_input",
		"sector_count",
		"sector_1_time",
		"sector_1_best_time",
		"sector_1_sample_count",
		"sector_1_avg_speed_kmh",
		"sector_1_max_speed_kmh",
		"sector_1_avg_acceleration_mps2",
		"sector_1_peak_acceleration_mps2",
		"sector_1_avg_braking_mps2",
		"sector_1_peak_braking_mps2",
		"sector_1_avg_grip_usage",
		"sector_1_max_grip_usage",
		"sector_1_avg_slip_angle_deg",
		"sector_1_max_slip_angle_deg",
		"sector_1_avg_downforce_n",
		"sector_1_max_downforce_n",
		"sector_1_avg_drag_force_n",
		"sector_1_max_drag_force_n",
		"sector_1_avg_throttle",
		"sector_1_avg_brake",
		"sector_2_time",
		"sector_2_best_time",
		"sector_2_sample_count",
		"sector_2_avg_speed_kmh",
		"sector_2_max_speed_kmh",
		"sector_2_avg_acceleration_mps2",
		"sector_2_peak_acceleration_mps2",
		"sector_2_avg_braking_mps2",
		"sector_2_peak_braking_mps2",
		"sector_2_avg_grip_usage",
		"sector_2_max_grip_usage",
		"sector_2_avg_slip_angle_deg",
		"sector_2_max_slip_angle_deg",
		"sector_2_avg_downforce_n",
		"sector_2_max_downforce_n",
		"sector_2_avg_drag_force_n",
		"sector_2_max_drag_force_n",
		"sector_2_avg_throttle",
		"sector_2_avg_brake",
		"sector_3_time",
		"sector_3_best_time",
		"sector_3_sample_count",
		"sector_3_avg_speed_kmh",
		"sector_3_max_speed_kmh",
		"sector_3_avg_acceleration_mps2",
		"sector_3_peak_acceleration_mps2",
		"sector_3_avg_braking_mps2",
		"sector_3_peak_braking_mps2",
		"sector_3_avg_grip_usage",
		"sector_3_max_grip_usage",
		"sector_3_avg_slip_angle_deg",
		"sector_3_max_slip_angle_deg",
		"sector_3_avg_downforce_n",
		"sector_3_max_downforce_n",
		"sector_3_avg_drag_force_n",
		"sector_3_max_drag_force_n",
		"sector_3_avg_throttle",
		"sector_3_avg_brake",
		"sector_4_time",
		"sector_4_best_time",
		"sector_4_sample_count",
		"sector_4_avg_speed_kmh",
		"sector_4_max_speed_kmh",
		"sector_4_avg_acceleration_mps2",
		"sector_4_peak_acceleration_mps2",
		"sector_4_avg_braking_mps2",
		"sector_4_peak_braking_mps2",
		"sector_4_avg_grip_usage",
		"sector_4_max_grip_usage",
		"sector_4_avg_slip_angle_deg",
		"sector_4_max_slip_angle_deg",
		"sector_4_avg_downforce_n",
		"sector_4_max_downforce_n",
		"sector_4_avg_drag_force_n",
		"sector_4_max_drag_force_n",
		"sector_4_avg_throttle",
		"sector_4_avg_brake",
		"final_speed_kmh",
		"final_drag_force_n",
		"final_drive_force_n",
		"race_top_speed_kmh",
		"race_grip",
		"total_mass_kg",
		"cd",
		"c_downforce",
		"cda_m2",
		"cla_m2",
		"front_aero_balance_percent",
		"aero_efficiency",
		"front_wing_angle",
		"rear_wing_angle",
		"wind_speed",
		"gear_ratio",
		"acceleration_bias",
		"top_speed_bias",
		"shift_efficiency",
		"tire_width_mm",
		"tire_pressure_psi",
		"tire_grip_multiplier",
		"tire_rolling_resistance_multiplier",
		"ride_height_mm",
		"frontal_area_m2",
		"body_mass_kg",
		"engine_power_hp",
		"engine_mass_kg"
	]

func join_csv(values: Array) -> String:
	var output := ""
	for i in range(values.size()):
		if i > 0:
			output += ","
		output += csv_escape(str(values[i]))
	return output

func csv_escape(text: String) -> String:
	return "\"" + text.replace("\"", "\"\"") + "\""






func update_apply_suggested_setup_button_state(test: Dictionary):
	if apply_suggested_setup_button == null:
		return

	if can_apply_suggested_setup(test):
		apply_suggested_setup_button.disabled = false
		apply_suggested_setup_button.tooltip_text = "Apply the recommended setup targets from the selected real race."
	else:
		apply_suggested_setup_button.disabled = true
		apply_suggested_setup_button.tooltip_text = "Only real races with telemetry and setup recommendations can be applied."


func can_apply_suggested_setup(test: Dictionary) -> bool:
	if test.is_empty():
		return false

	if is_straight_line_result(test) or is_skidpad_result(test) or is_braking_result(test):
		return false

	if not has_race_telemetry(test):
		return false

	var targets = build_suggested_setup_application_targets(test)
	return targets.size() > 0


func _on_apply_suggested_setup_pressed():
	if selected_index < 0 or selected_index >= history.size():
		if status_label != null:
			status_label.text = "Select a real race first."
		return

	var test: Dictionary = history[selected_index]
	var apply_result = apply_suggested_setup_from_test(test)

	if selected_label != null:
		selected_label.text = build_selected_test_text(test, selected_index)

	if comparison_label != null:
		comparison_label.text = build_comparison_text(selected_index)

	if status_label != null:
		status_label.text = str(apply_result.get("status", "Suggested setup applied."))


func apply_suggested_setup_from_test(test: Dictionary) -> Dictionary:
	var targets = build_suggested_setup_application_targets(test)
	var actions: Array = []
	var warnings: Array = []

	if targets.size() == 0:
		return {
			"ok": false,
			"status": "No applicable setup targets found for this race."
		}

	var aero_changed := false

	if targets.has("front_wing_angle") or targets.has("rear_wing_angle"):
		if GameState.has_method("save_aero_geometry"):
			var front_width = get_apply_value(test, "front_wing_width", "saved_front_wing_width", 2.10)
			var front_chord = get_apply_value(test, "front_wing_chord", "saved_front_wing_chord", 0.36)
			var front_angle = get_apply_value(test, "front_wing_angle", "saved_front_wing_angle", 6.0)
			var rear_width = get_apply_value(test, "rear_wing_width", "saved_rear_wing_width", 1.85)
			var rear_chord = get_apply_value(test, "rear_wing_chord", "saved_rear_wing_chord", 0.34)
			var rear_angle = get_apply_value(test, "rear_wing_angle", "saved_rear_wing_angle", 8.0)
			var wind_speed = get_apply_value(test, "wind_speed", "saved_wind_speed", 40.0)

			if targets.has("front_wing_angle"):
				front_angle = float(targets["front_wing_angle"]["target"])
			if targets.has("rear_wing_angle"):
				rear_angle = float(targets["rear_wing_angle"]["target"])

			GameState.save_aero_geometry(front_width, front_chord, front_angle, rear_width, rear_chord, rear_angle, wind_speed)
			aero_changed = true
			actions.append("Aero geometry saved")
		else:
			warnings.append("GameState.save_aero_geometry() missing; aero target not applied")

	if targets.has("gear_ratio") or targets.has("acceleration_bias") or targets.has("top_speed_bias"):
		if GameState.has_method("save_gearbox_setup"):
			var gear_ratio = get_apply_value(test, "gear_ratio", "saved_gear_ratio", 1.0)
			var acceleration_bias = get_apply_value(test, "acceleration_bias", "saved_acceleration_bias", 0.0)
			var top_speed_bias = get_apply_value(test, "top_speed_bias", "saved_top_speed_bias", 0.0)
			var shift_efficiency = get_apply_value(test, "shift_efficiency", "saved_shift_efficiency", 0.93)

			if targets.has("gear_ratio"):
				gear_ratio = float(targets["gear_ratio"]["target"])
			if targets.has("acceleration_bias"):
				acceleration_bias = float(targets["acceleration_bias"]["target"])
			if targets.has("top_speed_bias"):
				top_speed_bias = float(targets["top_speed_bias"]["target"])

			GameState.save_gearbox_setup(gear_ratio, acceleration_bias, top_speed_bias, shift_efficiency)
			actions.append("Gearbox setup saved")
		else:
			warnings.append("GameState.save_gearbox_setup() missing; gearbox target not applied")

	if targets.has("tire_width_mm") or targets.has("tire_pressure_psi"):
		if GameState.has_method("save_tire_setup"):
			var tire_width = get_apply_value(test, "tire_width_mm", "saved_tire_width_mm", 285.0)
			var tire_compound = int(get_apply_value(test, "tire_compound_index", "saved_tire_compound_index", 1.0))
			var tire_pressure = get_apply_value(test, "tire_pressure_psi", "saved_tire_pressure_psi", 31.0)
			var rolling_bias = get_apply_value(test, "tire_rolling_resistance_bias", "saved_tire_rolling_resistance_bias", 0.0)

			if targets.has("tire_width_mm"):
				tire_width = float(targets["tire_width_mm"]["target"])
			if targets.has("tire_pressure_psi"):
				tire_pressure = float(targets["tire_pressure_psi"]["target"])

			GameState.save_tire_setup(tire_width, tire_compound, tire_pressure, rolling_bias)
			actions.append("Tire setup saved")
		else:
			warnings.append("GameState.save_tire_setup() missing; tire target not applied")

	if targets.has("ride_height_mm") or targets.has("camber_deg"):
		if GameState.has_method("save_suspension_setup"):
			var ride_height = get_apply_value(test, "ride_height_mm", "saved_ride_height_mm", 90.0)
			var spring_stiffness = get_apply_value(test, "spring_stiffness", "saved_spring_stiffness", 1.10)
			var damping = get_apply_value(test, "damping", "saved_damping", 1.05)
			var camber = get_apply_value(test, "camber_deg", "saved_camber_deg", -1.8)
			var stability_bias = get_apply_value(test, "stability_bias", "saved_stability_bias", 0.15)

			if targets.has("ride_height_mm"):
				ride_height = float(targets["ride_height_mm"]["target"])
			if targets.has("camber_deg"):
				camber = float(targets["camber_deg"]["target"])

			GameState.save_suspension_setup(ride_height, spring_stiffness, damping, camber, stability_bias)
			actions.append("Suspension setup saved")
		else:
			warnings.append("GameState.save_suspension_setup() missing; suspension target not applied")

	if targets.has("body_mass_kg"):
		if GameState.has_method("save_body_setup"):
			var body_preset_index = int(get_apply_value(test, "body_preset_index", "saved_body_preset_index", 1.0))
			var chassis_mass = float(targets["body_mass_kg"]["target"])
			var frontal_area = get_apply_value(test, "frontal_area_m2", "saved_frontal_area_m2", 1.75)
			var base_drag = get_apply_value(test, "base_drag_coefficient", "saved_base_drag_coefficient", 0.31)
			var body_stability = get_apply_value(test, "body_stability_bias", "saved_body_stability_bias", 0.20)
			var weight_distribution = get_apply_value(test, "weight_distribution_front_percent", "saved_weight_distribution_front_percent", 48.5)
			var chassis_stiffness = get_apply_value(test, "chassis_stiffness", "saved_chassis_stiffness", 1.10)

			GameState.save_body_setup(body_preset_index, chassis_mass, frontal_area, base_drag, body_stability, weight_distribution, chassis_stiffness)
			actions.append("Body/chassis setup saved")
		else:
			warnings.append("GameState.save_body_setup() missing; body target not applied")

	if aero_changed:
		if GameState.has_method("clear_wind_tunnel_result"):
			GameState.clear_wind_tunnel_result()
		warnings.append("Aero angles changed, so the old wind-tunnel result was cleared. Run Wind Tunnel again before final race validation.")

	if GameState.has_method("recalculate_selected_car"):
		GameState.recalculate_selected_car()
	else:
		var selected_car = GameState.get_selected_car()
		if selected_car != null and selected_car.has_method("calculate_stats"):
			selected_car.calculate_stats()

	var status_text = "Suggested setup applied: " + str(actions.size()) + " subsystem(s)."
	if warnings.size() > 0:
		status_text += " " + str(warnings[0])

	return {
		"ok": true,
		"status": status_text,
		"actions": actions,
		"warnings": warnings,
		"targets": targets
	}


func get_apply_value(test: Dictionary, test_key: String, game_state_key: String, fallback: float) -> float:
	if test.has(test_key):
		var test_value = float(test[test_key])
		if is_valid_setup_value(test_value):
			return test_value

	var saved_value = GameState.get(game_state_key)
	if saved_value != null:
		var saved_float = float(saved_value)
		if is_valid_setup_value(saved_float):
			return saved_float

	return fallback


func build_suggested_setup_application_targets(test: Dictionary) -> Dictionary:
	var targets := {}
	var primary_issue = get_primary_issue_for_application(test)

	var rear_wing_angle = get_float(test, "rear_wing_angle", -999999.0)
	var front_wing_angle = get_float(test, "front_wing_angle", -999999.0)
	var gear_ratio = get_float(test, "gear_ratio", -1.0)
	var acceleration_bias = get_float(test, "acceleration_bias", -999999.0)
	var top_speed_bias = get_float(test, "top_speed_bias", -999999.0)
	var tire_width = get_float(test, "tire_width_mm", -1.0)
	var tire_pressure = get_float(test, "tire_pressure_psi", -1.0)
	var ride_height = get_float(test, "ride_height_mm", -1.0)
	var camber = get_float(test, "camber_deg", -999999.0)
	var body_mass = get_float(test, "body_mass_kg", get_float(test, "total_mass_kg", -1.0))

	var cda = get_float(test, "cda_m2", -1.0)
	var cla = get_float(test, "cla_m2", -1.0)
	var avg_grip = get_float(test, "average_grip_usage", -1.0)
	var max_grip = get_float(test, "max_grip_usage", -1.0)
	var avg_slip = get_float(test, "average_slip_angle_deg", -1.0)
	var max_slip = get_float(test, "max_slip_angle_deg", -1.0)
	var avg_drag = get_float(test, "average_drag_force_n", -1.0)
	var avg_downforce = get_float(test, "average_downforce_n", -1.0)
	var peak_brake = get_float(test, "peak_braking_mps2", -1.0)
	var max_speed = get_float(test, "max_speed_kmh", -1.0)
	var race_top_speed = get_float(test, "race_top_speed_kmh", -1.0)

	var issue_lower = primary_issue.to_lower()

	if issue_lower.find("drag") >= 0 or issue_lower.find("top speed") >= 0 or issue_lower.find("high-drag") >= 0:
		add_apply_target(targets, "rear_wing_angle", "Rear wing angle", rear_wing_angle, rear_wing_angle - 3.0, 0.0, 20.0, 0.1, "°", "less rear-wing drag")
		add_apply_target(targets, "front_wing_angle", "Front wing angle", front_wing_angle, front_wing_angle - 1.5, 0.0, 18.0, 0.1, "°", "less front-wing drag")
		add_apply_target(targets, "gear_ratio", "Gear ratio", gear_ratio, gear_ratio - 0.06, 0.65, 1.45, 0.01, "", "slightly taller gearing")
		add_apply_target(targets, "top_speed_bias", "Top speed bias", top_speed_bias, top_speed_bias + 0.12, -1.0, 1.0, 0.01, "", "favor high-speed pull")
		add_apply_target(targets, "acceleration_bias", "Acceleration bias", acceleration_bias, acceleration_bias - 0.05, -1.0, 1.0, 0.01, "", "trade launch for speed")

	elif issue_lower.find("underusing") >= 0:
		add_apply_target(targets, "gear_ratio", "Gear ratio", gear_ratio, gear_ratio + 0.08, 0.65, 1.45, 0.01, "", "shorter gearing")
		add_apply_target(targets, "acceleration_bias", "Acceleration bias", acceleration_bias, acceleration_bias + 0.15, -1.0, 1.0, 0.01, "", "stronger corner-exit acceleration")
		add_apply_target(targets, "top_speed_bias", "Top speed bias", top_speed_bias, top_speed_bias - 0.08, -1.0, 1.0, 0.01, "", "less excess speed focus")
		if avg_downforce > 0.0 and avg_drag > 0.0 and avg_grip >= 0.0 and avg_grip < 0.65:
			add_apply_target(targets, "rear_wing_angle", "Rear wing angle", rear_wing_angle, rear_wing_angle - 1.0, 0.0, 20.0, 0.1, "°", "remove unused downforce drag")
			add_apply_target(targets, "front_wing_angle", "Front wing angle", front_wing_angle, front_wing_angle - 0.5, 0.0, 18.0, 0.1, "°", "remove unused downforce drag")

	elif issue_lower.find("grip") >= 0 or issue_lower.find("corner") >= 0 or issue_lower.find("lateral") >= 0:
		add_apply_target(targets, "tire_width_mm", "Tire width", tire_width, tire_width + 20.0, 180.0, 355.0, 1.0, " mm", "larger contact patch")
		add_apply_target(targets, "tire_pressure_psi", "Tire pressure", tire_pressure, tire_pressure - 1.0, 24.0, 38.0, 0.1, " psi", "more tire compliance")
		add_apply_target(targets, "rear_wing_angle", "Rear wing angle", rear_wing_angle, rear_wing_angle + 2.0, 0.0, 20.0, 0.1, "°", "more rear downforce")
		add_apply_target(targets, "front_wing_angle", "Front wing angle", front_wing_angle, front_wing_angle + 1.0, 0.0, 18.0, 0.1, "°", "more front downforce")
		add_apply_target(targets, "ride_height_mm", "Ride height", ride_height, ride_height - 5.0, 55.0, 120.0, 1.0, " mm", "stronger aero platform")
		add_apply_target(targets, "camber_deg", "Camber", camber, camber - 0.3, -4.0, -0.2, 0.1, "°", "more cornering bite")

	elif issue_lower.find("braking") >= 0 or issue_lower.find("brake") >= 0:
		add_apply_target(targets, "tire_width_mm", "Tire width", tire_width, tire_width + 20.0, 180.0, 355.0, 1.0, " mm", "more braking grip")
		add_apply_target(targets, "tire_pressure_psi", "Tire pressure", tire_pressure, tire_pressure - 1.0, 24.0, 38.0, 0.1, " psi", "more braking contact patch")
		add_apply_target(targets, "rear_wing_angle", "Rear wing angle", rear_wing_angle, rear_wing_angle + 1.0, 0.0, 20.0, 0.1, "°", "more high-speed braking load")
		add_apply_target(targets, "front_wing_angle", "Front wing angle", front_wing_angle, front_wing_angle + 1.0, 0.0, 18.0, 0.1, "°", "more front braking stability")
		add_apply_target(targets, "body_mass_kg", "Body mass", body_mass, body_mass - 35.0, 420.0, 950.0, 1.0, " kg", "shorter stopping distance")

	elif issue_lower.find("mass") >= 0:
		add_apply_target(targets, "body_mass_kg", "Body mass", body_mass, body_mass - 60.0, 420.0, 950.0, 1.0, " kg", "better acceleration/braking/rotation")
		add_apply_target(targets, "tire_width_mm", "Tire width", tire_width, tire_width - 10.0, 180.0, 355.0, 1.0, " mm", "reduce tire mass if grip allows")
		add_apply_target(targets, "rear_wing_angle", "Rear wing angle", rear_wing_angle, rear_wing_angle - 1.0, 0.0, 20.0, 0.1, "°", "small drag reduction")
		add_apply_target(targets, "gear_ratio", "Gear ratio", gear_ratio, gear_ratio + 0.04, 0.65, 1.45, 0.01, "", "recover acceleration")

	elif issue_lower.find("acceleration") >= 0:
		add_apply_target(targets, "gear_ratio", "Gear ratio", gear_ratio, gear_ratio + 0.10, 0.65, 1.45, 0.01, "", "shorter gearing")
		add_apply_target(targets, "acceleration_bias", "Acceleration bias", acceleration_bias, acceleration_bias + 0.18, -1.0, 1.0, 0.01, "", "stronger low/mid-speed pull")
		add_apply_target(targets, "top_speed_bias", "Top speed bias", top_speed_bias, top_speed_bias - 0.10, -1.0, 1.0, 0.01, "", "trade top end for acceleration")
		add_apply_target(targets, "rear_wing_angle", "Rear wing angle", rear_wing_angle, rear_wing_angle - 1.0, 0.0, 20.0, 0.1, "°", "reduce acceleration-killing drag")

	else:
		if avg_drag > 0.0 and avg_downforce > 0.0 and cda > 0.0 and cla > 0.0:
			add_apply_target(targets, "rear_wing_angle", "Rear wing angle", rear_wing_angle, rear_wing_angle - 1.0, 0.0, 20.0, 0.1, "°", "small drag check")
			add_apply_target(targets, "front_wing_angle", "Front wing angle", front_wing_angle, front_wing_angle - 0.5, 0.0, 18.0, 0.1, "°", "small drag check")
		add_apply_target(targets, "gear_ratio", "Gear ratio", gear_ratio, gear_ratio + 0.03, 0.65, 1.45, 0.01, "", "small acceleration check")
		add_apply_target(targets, "tire_width_mm", "Tire width", tire_width, tire_width + 10.0, 180.0, 355.0, 1.0, " mm", "small grip check")

	if max_slip >= 14.0:
		add_apply_target(targets, "camber_deg", "Camber", camber, camber + 0.2, -4.0, -0.2, 0.1, "°", "reduce excessive sliding/scrub")
		add_apply_target(targets, "ride_height_mm", "Ride height", ride_height, ride_height + 3.0, 55.0, 120.0, 1.0, " mm", "calm the aero platform")
	elif max_grip >= 0.95 and avg_slip < 6.0:
		add_apply_target(targets, "camber_deg", "Camber", camber, camber - 0.2, -4.0, -0.2, 0.1, "°", "use more outside tire")

	if race_top_speed > 0.01 and max_speed > 0.01:
		var speed_utilization = max_speed / race_top_speed
		if speed_utilization < 0.62:
			add_apply_target(targets, "gear_ratio", "Gear ratio", gear_ratio, gear_ratio + 0.05, 0.65, 1.45, 0.01, "", "track may not need tall gearing")
		elif speed_utilization > 0.92:
			add_apply_target(targets, "gear_ratio", "Gear ratio", gear_ratio, gear_ratio - 0.04, 0.65, 1.45, 0.01, "", "avoid running out of gear")

	if peak_brake > 0.0 and peak_brake < 5.5:
		add_apply_target(targets, "tire_width_mm", "Tire width", tire_width, tire_width + 10.0, 180.0, 355.0, 1.0, " mm", "extra braking grip")

	return targets


func get_primary_issue_for_application(test: Dictionary) -> String:
	var max_speed = get_float(test, "max_speed_kmh", -1.0)
	var race_top_speed = get_float(test, "race_top_speed_kmh", -1.0)
	var cda = get_float(test, "cda_m2", -1.0)
	var total_mass = get_float(test, "total_mass_kg", -1.0)

	var avg_grip = get_float(test, "average_grip_usage", -1.0)
	var max_grip = get_float(test, "max_grip_usage", -1.0)
	var max_slip = get_float(test, "max_slip_angle_deg", -1.0)
	var avg_drag = get_float(test, "average_drag_force_n", -1.0)
	var avg_downforce = get_float(test, "average_downforce_n", -1.0)
	var peak_accel = get_float(test, "peak_acceleration_mps2", -1.0)
	var peak_brake = get_float(test, "peak_braking_mps2", -1.0)
	var avg_throttle = get_float(test, "average_throttle_input", -1.0)

	var drag_to_downforce_ratio := -1.0
	if avg_drag > 0.01 and avg_downforce > 0.01:
		drag_to_downforce_ratio = avg_drag / avg_downforce

	if max_grip >= 0.97 and max_slip >= 12.0:
		return "Corner-entry or lateral grip limit"
	if avg_grip >= 0.78 and max_grip >= 0.95:
		return "Grip-limited race pace"
	if avg_grip >= 0.0 and max_grip < 0.70 and avg_throttle >= 0.65:
		return "Underusing available grip"
	if avg_drag > 0.0 and avg_downforce > 0.0 and drag_to_downforce_ratio > 0.80:
		return "Drag-limited aero setup"
	if cda > 0.0 and cda >= 0.75 and max_speed > 0.0:
		return "High-drag configuration"
	if peak_brake > 0.0 and peak_brake < 5.5:
		return "Braking-limited"
	if total_mass > 0.0 and total_mass >= 760.0:
		return "Mass-limited response"
	if peak_accel > 0.0 and peak_accel < 3.5:
		return "Acceleration-limited"

	return "Balanced / no single dominant issue"


func add_apply_target(targets: Dictionary, key: String, label: String, current_value: float, target_value: float, min_value: float, max_value: float, snap_step: float, suffix: String, reason: String):
	if not is_valid_setup_value(current_value):
		return

	if current_value < min_value - 0.001 or current_value > max_value + 0.001:
		return

	var clamped_target = clamp(target_value, min_value, max_value)
	var snapped_current = snapped(current_value, snap_step)
	var snapped_target = snapped(clamped_target, snap_step)

	if abs(snapped_target - snapped_current) < snap_step * 0.5:
		return

	targets[key] = {
		"label": label,
		"current": snapped_current,
		"target": snapped_target,
		"suffix": suffix,
		"reason": reason
	}





func _on_refresh_pressed():
	load_history()
	populate_test_list()

	if history.size() > 0:
		select_test(history.size() - 1)
	else:
		update_empty_state()
		update_visual_chart()
		update_correlation_chart()

func _on_back_pressed():
	var return_path = "res://scenes/garage/garage.tscn"

	if GameState.has_method("get_engineering_lab_return_scene"):
		return_path = GameState.get_engineering_lab_return_scene()

	if ResourceLoader.exists(return_path):
		get_tree().change_scene_to_file(return_path)
		return
	
	get_tree().change_scene_to_file("res://scenes/garage/garage.tscn")

	status_label.text = "Could not find return scene."


func get_best_lap_index() -> int:
	var best_index := -1
	var best_lap := 999999.0

	for i in range(history.size()):
		var item = history[i]
		if not (item is Dictionary):
			continue

		var test: Dictionary = item
		if not is_lap_based_result_for_display(test):
			continue

		var lap = get_float(test, "best_lap", -1.0)

		if lap > 0.0 and lap < best_lap:
			best_lap = lap
			best_index = i

	return best_index

func get_string_value(test: Dictionary, key: String, fallback: String) -> String:
	if not test.has(key):
		return fallback

	var value = test[key]
	if value == null:
		return fallback

	return str(value)

func get_float(test: Dictionary, key: String, fallback: float) -> float:
	if not test.has(key):
		return fallback

	var value = test[key]
	if value == null:
		return fallback

	return float(value)

func get_float_with_default(test: Dictionary, key: String, default_value: float) -> float:
	var value = get_float(test, key, -999999.0)
	if is_valid_metric_value(key, value):
		return value
	return default_value

func get_int(test: Dictionary, key: String, fallback: int) -> int:
	if not test.has(key):
		return fallback

	var value = test[key]
	if value == null:
		return fallback

	return int(value)

func is_valid_metric_value(key: String, value: float) -> bool:
	if value <= -999998.0:
		return false
	if key == "rear_wing_angle" or key == "front_wing_angle":
		return true
	if value < 0.0:
		return false
	return true

func parse_float_or_default(text: String, default_value: float) -> float:
	var cleaned = text.strip_edges()
	if cleaned == "":
		return default_value
	if not cleaned.is_valid_float():
		return default_value
	return float(cleaned)

func format_time(seconds: float) -> String:
	if seconds <= 0.0:
		return "N/A"

	var minutes = floori(seconds / 60.0)
	var remaining = seconds - float(minutes * 60)

	if minutes > 0:
		return str(minutes) + ":" + ("%05.2f" % remaining)

	return ("%0.2f" % seconds) + " s"

func format_number(value: float, snap_step: float, suffix: String) -> String:
	if value <= -999998.0:
		return "N/A"
	if value < 0.0 and suffix != "°":
		return "N/A"
	return str(snapped(value, snap_step)) + suffix

func format_percent_from_fraction(value: float) -> String:
	if value <= -999998.0:
		return "N/A"
	return str(snapped(value * 100.0, 0.1)) + "%"

func compare_lower_is_better(current_test: Dictionary, previous_test: Dictionary, label: String, key: String, snap_step: float, suffix: String) -> String:
	var current_value = get_float(current_test, key, -999999.0)
	var previous_value = get_float(previous_test, key, -999999.0)

	if current_value <= -999998.0 or previous_value <= -999998.0:
		return label + ": No comparison available.\n"

	var delta = current_value - previous_value
	if abs(delta) < 0.0001:
		return label + ": No change.\n"
	if delta < 0.0:
		return label + ": Improved by " + str(snapped(abs(delta), snap_step)) + suffix + "\n"
	return label + ": Worse by " + str(snapped(abs(delta), snap_step)) + suffix + "\n"

func compare_higher_is_better(current_test: Dictionary, previous_test: Dictionary, label: String, key: String, snap_step: float, suffix: String) -> String:
	var current_value = get_float(current_test, key, -999999.0)
	var previous_value = get_float(previous_test, key, -999999.0)

	if current_value <= -999998.0 or previous_value <= -999998.0:
		return label + ": No comparison available.\n"

	var delta = current_value - previous_value
	if abs(delta) < 0.0001:
		return label + ": No change.\n"
	if delta > 0.0:
		return label + ": Improved by " + str(snapped(abs(delta), snap_step)) + suffix + "\n"
	return label + ": Worse by " + str(snapped(abs(delta), snap_step)) + suffix + "\n"

func compare_raw_change(current_test: Dictionary, previous_test: Dictionary, label: String, key: String, snap_step: float, suffix: String) -> String:
	var current_value = get_float(current_test, key, -999999.0)
	var previous_value = get_float(previous_test, key, -999999.0)

	if current_value <= -999998.0 or previous_value <= -999998.0:
		return label + ": No comparison available.\n"

	var delta = current_value - previous_value
	if abs(delta) < 0.0001:
		return label + ": No change.\n"
	if delta > 0.0:
		return label + ": +" + str(snapped(delta, snap_step)) + suffix + "\n"
	return label + ": " + str(snapped(delta, snap_step)) + suffix + "\n"

func setup_panel_style(panel: PanelContainer):
	if panel == null:
		return

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.045, 0.055, 0.96)
	style.border_color = Color(0.42, 0.42, 0.48, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)

func setup_inner_panel_style(panel: PanelContainer):
	if panel == null:
		return

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.025, 0.035, 0.96)
	style.border_color = Color(0.22, 0.22, 0.28, 1.0)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)

func make_label(label: Label, font_size: int, is_header: bool):
	if label == null:
		return

	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_constant_override("line_spacing", 4)

	if is_header:
		label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	else:
		label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.92, 1.0))

func make_button(button: Button):
	if button == null:
		return

	button.add_theme_font_size_override("font_size", FONT_BUTTON)
	button.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95, 1.0))
	button.custom_minimum_size.y = max(button.custom_minimum_size.y, 42)



func get_test_front_weight_fraction(car: CarDesign, fallback: float = 0.50) -> float:
	if car != null and car.body != null:
		return clamp(
			car.body.weight_distribution_front_percent / 100.0,
			0.35,
			0.65
		)

	return clamp(fallback, 0.35, 0.65)


func get_test_cg_height_m(car: CarDesign, fallback: float = 0.46) -> float:
	if car != null and car.suspension != null:
		return clamp(
			0.46 + (car.suspension.ride_height_mm - 80.0) * 0.0015,
			0.42,
			0.52
		)

	return clamp(fallback, 0.42, 0.52)


func get_test_front_aero_fraction(car: CarDesign, fallback: float = 0.50) -> float:
	if (
		car != null
		and car.aero_test_valid
		and car.latest_wind_tunnel_result != null
	):
		return clamp(
			car.latest_wind_tunnel_result.front_aero_balance_percent / 100.0,
			0.0,
			1.0
		)

	return clamp(fallback, 0.0, 1.0)



func run_straight_line_test():
	var car = GameState.get_selected_car()

	if car == null:
		set_straight_line_result_text("No selected car found.")
		if status_label != null:
			status_label.text = "Straight-Line Test failed: no selected car."
		return

	car.calculate_stats()

	var result = simulate_straight_line_acceleration(car)

	display_straight_line_result(result)
	save_straight_line_result_to_history(result)

	load_history()
	populate_test_list()

	if history.size() > 0:
		select_test(history.size() - 1)

	if status_label != null:
		status_label.text = "Straight-Line Test saved."

	if sweep_status_label != null:
		sweep_status_label.text = "Straight-Line Test saved. Use Run Graph/Correlation to compare it."



func build_straight_line_inputs_from_gamestate(_car: CarDesign) -> Dictionary:
	var body_mass := 650.0
	var frontal_area := 1.85
	var drag_coefficient := 0.32
	var _body_stability := 0.0

	if GameState.has_saved_body_setup:
		body_mass = GameState.saved_chassis_mass_kg
		frontal_area = GameState.saved_frontal_area_m2
		drag_coefficient = GameState.saved_base_drag_coefficient
		_body_stability = GameState.saved_body_stability_bias

	var displacement := 2.0
	var cylinders := 4
	var aspiration := 0
	var compression := 10.5
	var redline := 7000.0
	var reliability := 0.0

	if GameState.has_saved_engine_setup:
		displacement = GameState.saved_engine_displacement_l
		cylinders = GameState.saved_engine_cylinder_count
		aspiration = GameState.saved_engine_aspiration_index
		compression = GameState.saved_engine_compression_ratio
		redline = GameState.saved_engine_redline_rpm
		reliability = GameState.saved_engine_reliability_bias

	var gear_ratio := 1.0
	var acceleration_bias := 0.0
	var top_speed_bias := 0.0
	var shift_efficiency := 0.92

	if GameState.has_saved_gearbox_setup:
		gear_ratio = GameState.saved_gear_ratio
		acceleration_bias = GameState.saved_acceleration_bias
		top_speed_bias = GameState.saved_top_speed_bias
		shift_efficiency = GameState.saved_shift_efficiency

	var tire_width := 245.0
	var tire_compound := 1
	var tire_pressure := 32.0
	var rolling_bias := 0.0

	if GameState.has_saved_tire_setup:
		tire_width = GameState.saved_tire_width_mm
		tire_compound = GameState.saved_tire_compound_index
		tire_pressure = GameState.saved_tire_pressure_psi
		rolling_bias = GameState.saved_tire_rolling_resistance_bias

	var aero_front_width := 2.15
	var aero_front_chord := 0.38
	var aero_front_angle := 6.0
	var aero_rear_width := 1.85
	var aero_rear_chord := 0.34
	var aero_rear_angle := 8.0

	if GameState.has_saved_aero_geometry:
		aero_front_width = GameState.saved_front_wing_width
		aero_front_chord = GameState.saved_front_wing_chord
		aero_front_angle = GameState.saved_front_wing_angle
		aero_rear_width = GameState.saved_rear_wing_width
		aero_rear_chord = GameState.saved_rear_wing_chord
		aero_rear_angle = GameState.saved_rear_wing_angle

	
	
	var engine_mass = 95.0 + displacement * 22.0 + float(cylinders) * 4.0
	var tire_mass = maxf(0.0, ((tire_width - 245.0) / 10.0) * 1.8)

	
	
	var total_mass = body_mass + engine_mass + tire_mass

	if _car != null:
		_car.calculate_stats()
		total_mass = _car.get_mass_kg()

		if _car.engine != null:
			engine_mass = _car.engine.weight_kg

	var aspiration_multiplier := 1.0
	if aspiration == 1:
		aspiration_multiplier = 1.22

	var power_hp = 120.0
	power_hp += displacement * 58.0
	power_hp += float(cylinders) * 7.0
	power_hp *= aspiration_multiplier
	power_hp *= clamp(compression / 10.5, 0.88, 1.18)
	power_hp *= clamp(redline / 7200.0, 0.85, 1.22)
	power_hp *= clamp(1.0 + reliability * 0.08, 0.92, 1.05)

	var tire_mu := 1.05
	if tire_compound == 0:
		tire_mu = 0.95
	elif tire_compound == 1:
		tire_mu = 1.08
	elif tire_compound == 2:
		tire_mu = 1.22

	tire_mu += (tire_width - 245.0) / 500.0
	tire_mu -= abs(tire_pressure - 30.0) * 0.01
	tire_mu = clamp(tire_mu, 0.75, 1.45)

	var cda = frontal_area * drag_coefficient
	cda += aero_front_width * aero_front_chord * abs(aero_front_angle) * 0.004
	cda += aero_rear_width * aero_rear_chord * abs(aero_rear_angle) * 0.004
	cda = maxf(cda, 0.15)

	var cla = 0.35
	cla += aero_front_width * aero_front_chord * aero_front_angle * 0.018
	cla += aero_rear_width * aero_rear_chord * aero_rear_angle * 0.022
	cla = maxf(cla, 0.05)

	var drive_force_multiplier = 1.0
	drive_force_multiplier += (gear_ratio - 1.0) * 0.85
	drive_force_multiplier += acceleration_bias * 0.95
	drive_force_multiplier -= top_speed_bias * 0.35
	drive_force_multiplier *= shift_efficiency
	drive_force_multiplier = clamp(drive_force_multiplier, 0.35, 2.40)

	var rolling_resistance = 0.015
	rolling_resistance += (tire_width - 245.0) / 12000.0
	rolling_resistance += rolling_bias * 0.018
	rolling_resistance += (31.0 - tire_pressure) * 0.001
	rolling_resistance = clamp(rolling_resistance, 0.006, 0.045)

	var gear_speed_limit_kmh = 235.0
	gear_speed_limit_kmh += top_speed_bias * 80.0
	gear_speed_limit_kmh -= acceleration_bias * 35.0
	gear_speed_limit_kmh += (1.0 - gear_ratio) * 60.0
	gear_speed_limit_kmh += (power_hp - 260.0) * 0.10
	gear_speed_limit_kmh -= cda * 18.0
	gear_speed_limit_kmh = clamp(gear_speed_limit_kmh, 120.0, 360.0)


	return {
		"mass_kg": total_mass,
		"power_hp": power_hp,
		"cda_m2": cda,
		"cla_m2": cla,
		"tire_mu": tire_mu,
		"drive_force_multiplier": drive_force_multiplier,
		"rolling_resistance": rolling_resistance,
		"gear_speed_limit_mps": gear_speed_limit_kmh / 3.6,
		"gear_speed_limit_kmh": gear_speed_limit_kmh,
		"gear_ratio": gear_ratio,
		"acceleration_bias": acceleration_bias,
		"top_speed_bias": top_speed_bias,
		"shift_efficiency": shift_efficiency,
		"tire_width_mm": tire_width,
		"tire_pressure_psi": tire_pressure,
		"frontal_area_m2": frontal_area,
		"body_mass_kg": body_mass,
		"engine_mass_kg": engine_mass,
		"front_weight_fraction": get_test_front_weight_fraction(_car, 0.50),
		"front_aero_fraction": get_test_front_aero_fraction(_car, 0.50),
		"cg_height_m": get_test_cg_height_m(_car, 0.46)
	}

func simulate_straight_line_acceleration(car: CarDesign) -> Dictionary:
	var delta := 0.02
	var max_test_time := 35.0

	var time := 0.0
	var speed_mps := 0.0
	var distance_m := 0.0

	var time_60 := -1.0
	var time_100 := -1.0
	var time_160 := -1.0

	var distance_60 := -1.0
	var distance_100 := -1.0
	var distance_160 := -1.0

	var max_speed_mps := 0.0
	var max_acceleration_mps2 := 0.0

	var last_acceleration_mps2 := 0.0
	var last_drag_force_n := 0.0
	var last_drive_force_n := 0.0
	var last_rolling_force_n := 0.0
	var last_downforce_n := 0.0
	var last_longitudinal_usage := 0.0
	var previous_longitudinal_accel_mps2 := 0.0

	var test_inputs = build_straight_line_inputs_from_gamestate(car)

	while time < max_test_time:
		var downforce_for_transfer_n = VehicleDynamics.calculate_downforce_from_cla(
			speed_mps,
			float(test_inputs["cla_m2"])
		)

		var weight_transfer_state = VehicleDynamics.calculate_weight_transfer_state(
			float(test_inputs["mass_kg"]),
			previous_longitudinal_accel_mps2,
			0.0,
			float(test_inputs["front_weight_fraction"]),
			downforce_for_transfer_n,
			float(test_inputs["front_aero_fraction"]),
			float(test_inputs["tire_mu"]),
			float(test_inputs["cg_height_m"])
		)

		var force_state = VehicleDynamics.calculate_longitudinal_force_state(
			float(test_inputs["power_hp"]),
			float(test_inputs["mass_kg"]),
			speed_mps,
			1.0,
			0.0,
			float(test_inputs["cda_m2"]),
			float(test_inputs["cla_m2"]),
			float(test_inputs["tire_mu"]),
			float(test_inputs["rolling_resistance"]),
			9000.0,
			float(test_inputs["drive_force_multiplier"]),
			float(test_inputs["gear_speed_limit_mps"]),
			float(weight_transfer_state["drive_traction_limit_n"]),
			float(weight_transfer_state["braking_traction_limit_n"])
		)

		var acceleration_mps2 = float(force_state["acceleration_mps2"])
		previous_longitudinal_accel_mps2 = acceleration_mps2

		last_acceleration_mps2 = acceleration_mps2
		last_drag_force_n = float(force_state.get("drag_force_n", 0.0))
		last_drive_force_n = float(force_state.get("drive_force_n", 0.0))
		last_rolling_force_n = float(force_state.get("rolling_force_n", 0.0))
		last_downforce_n = float(force_state.get("downforce_n", 0.0))
		last_longitudinal_usage = float(force_state.get("longitudinal_usage", 0.0))

		speed_mps += acceleration_mps2 * delta
		speed_mps = maxf(speed_mps, 0.0)

		distance_m += speed_mps * delta
		time += delta

		var speed_kmh = speed_mps * 3.6

		if speed_mps > max_speed_mps:
			max_speed_mps = speed_mps

		if acceleration_mps2 > max_acceleration_mps2:
			max_acceleration_mps2 = acceleration_mps2

		if time_60 < 0.0 and speed_kmh >= 60.0:
			time_60 = time
			distance_60 = distance_m

		if time_100 < 0.0 and speed_kmh >= 100.0:
			time_100 = time
			distance_100 = distance_m

		if time_160 < 0.0 and speed_kmh >= 160.0:
			time_160 = time
			distance_160 = distance_m

		if time > 12.0 and abs(acceleration_mps2) < 0.025:
			break

	return {
		"test_type": "Straight-Line Acceleration",
		"time_seconds": time,
		"distance_m": distance_m,

		"time_60_kmh": time_60,
		"time_100_kmh": time_100,
		"time_160_kmh": time_160,

		"distance_60_kmh_m": distance_60,
		"distance_100_kmh_m": distance_100,
		"distance_160_kmh_m": distance_160,

		"max_speed_kmh": max_speed_mps * 3.6,
		"max_acceleration_mps2": max_acceleration_mps2,

		"final_speed_kmh": speed_mps * 3.6,
		"final_acceleration_mps2": last_acceleration_mps2,
		"final_drag_force_n": last_drag_force_n,
		"final_drive_force_n": last_drive_force_n,
		"final_rolling_force_n": last_rolling_force_n,
		"final_downforce_n": last_downforce_n,
		"final_longitudinal_usage": last_longitudinal_usage,

		"car_top_speed_kmh": float(test_inputs["gear_speed_limit_kmh"]),
		"gear_speed_limit_kmh": float(test_inputs["gear_speed_limit_kmh"]),
		"effective_power_hp": float(test_inputs["power_hp"]),
		"mass_kg": float(test_inputs["mass_kg"]),
		"cda_m2": float(test_inputs["cda_m2"]),
		"cla_m2": float(test_inputs["cla_m2"]),
		"tire_mu": float(test_inputs["tire_mu"]),
		"race_grip": float(test_inputs["tire_mu"]),
		"race_top_speed_kmh": float(test_inputs["gear_speed_limit_kmh"]),
		"total_mass_kg": float(test_inputs["mass_kg"]),
		"engine_power_hp": float(test_inputs["power_hp"]),
		"drive_force_multiplier": float(test_inputs["drive_force_multiplier"]),
		"rolling_resistance": float(test_inputs["rolling_resistance"]),

		"gear_ratio": float(test_inputs["gear_ratio"]),
		"acceleration_bias": float(test_inputs["acceleration_bias"]),
		"top_speed_bias": float(test_inputs["top_speed_bias"]),
		"shift_efficiency": float(test_inputs["shift_efficiency"]),
		"tire_width_mm": float(test_inputs["tire_width_mm"]),
		"tire_pressure_psi": float(test_inputs["tire_pressure_psi"]),
		"frontal_area_m2": float(test_inputs["frontal_area_m2"]),
		"body_mass_kg": float(test_inputs["body_mass_kg"]),
		"engine_mass_kg": float(test_inputs["engine_mass_kg"])
	}


func display_straight_line_result(result: Dictionary):
	var text := ""

	text += "STRAIGHT-LINE ACCELERATION TEST\n"
	text += "--------------------------------\n"

	text += "0-60 km/h: " + format_test_time(result["time_60_kmh"]) + "\n"
	text += "0-100 km/h: " + format_test_time(result["time_100_kmh"]) + "\n"
	text += "0-160 km/h: " + format_test_time(result["time_160_kmh"]) + "\n\n"

	text += "Distance to 60 km/h: " + format_test_distance(result["distance_60_kmh_m"]) + "\n"
	text += "Distance to 100 km/h: " + format_test_distance(result["distance_100_kmh_m"]) + "\n"
	text += "Distance to 160 km/h: " + format_test_distance(result["distance_160_kmh_m"]) + "\n\n"

	text += "Max Speed Reached: " + str(snapped(float(result["max_speed_kmh"]), 0.1)) + " km/h\n"
	text += "Max Acceleration: " + str(snapped(float(result["max_acceleration_mps2"]), 0.01)) + " m/s²\n"
	text += "Test Duration: " + str(snapped(float(result["time_seconds"]), 0.01)) + " s\n"
	text += "Distance Covered: " + str(snapped(float(result["distance_m"]), 0.1)) + " m\n\n"

	text += "ENGINEERING INPUTS\n"
	text += "Power: " + str(snapped(float(result["effective_power_hp"]), 1.0)) + " hp\n"
	text += "Mass: " + str(snapped(float(result["mass_kg"]), 1.0)) + " kg\n"
	text += "CdA: " + str(snapped(float(result["cda_m2"]), 0.001)) + "\n"
	text += "ClA: " + str(snapped(float(result["cla_m2"]), 0.001)) + "\n"
	text += "Tire Mu: " + str(snapped(float(result["tire_mu"]), 0.01)) + "\n"
	text += "Drive Force Multiplier: " + str(snapped(float(result["drive_force_multiplier"]), 0.01)) + "\n"
	text += "Rolling Resistance: " + str(snapped(float(result["rolling_resistance"]), 0.001)) + "\n"

	set_straight_line_result_text(text)


func set_straight_line_result_text(text: String):
	if straight_line_result_label != null:
		straight_line_result_label.text = text
	else:
		print(text)


func format_test_time(value) -> String:
	var number = float(value)

	if number < 0.0:
		return "Not reached"

	return str(snapped(number, 0.01)) + " s"


func format_test_distance(value) -> String:
	var number = float(value)

	if number < 0.0:
		return "Not reached"

	return str(snapped(number, 0.1)) + " m"


func save_straight_line_result_to_history(result: Dictionary):
	if GameState == null:
		return

	if not GameState.has_method("save_race_test_result"):
		return

	var saved_result = {
		"test_number": get_next_test_number(),
		"result_type": "Straight-Line Test",
		"source": "Physics Calibration",
		"test_type": "Straight-Line Acceleration",
		"test_category": "engineering",
		"track_name": "Engineering Straight-Line Test",
		"timestamp": Time.get_datetime_string_from_system(),

		
		"quick_sim_eligible": false,
		"lap_sim_eligible": false,
		"calibration_eligible": false,

		
		
		"total_time": float(result["time_seconds"]),
		"best_lap": -1.0,
		"max_speed_kmh": float(result["max_speed_kmh"]),
		"average_speed_kmh": float(result["distance_m"]) / max(float(result["time_seconds"]), 0.001) * 3.6,
		"race_top_speed_kmh": float(result["race_top_speed_kmh"]),
		"race_grip": float(result["race_grip"]),
		"total_mass_kg": float(result["total_mass_kg"]),

		
		"time_60_kmh": float(result["time_60_kmh"]),
		"time_100_kmh": float(result["time_100_kmh"]),
		"time_160_kmh": float(result["time_160_kmh"]),
		"distance_60_kmh_m": float(result["distance_60_kmh_m"]),
		"distance_100_kmh_m": float(result["distance_100_kmh_m"]),
		"distance_160_kmh_m": float(result["distance_160_kmh_m"]),
		"max_acceleration_mps2": float(result["max_acceleration_mps2"]),
		"final_speed_kmh": float(result["final_speed_kmh"]),
		"final_acceleration_mps2": float(result["final_acceleration_mps2"]),
		"final_drag_force_n": float(result["final_drag_force_n"]),
		"final_drive_force_n": float(result["final_drive_force_n"]),
		"final_rolling_force_n": float(result["final_rolling_force_n"]),
		"final_downforce_n": float(result["final_downforce_n"]),
		"final_longitudinal_usage": float(result["final_longitudinal_usage"]),

		
		"engine_power_hp": float(result["engine_power_hp"]),
		"effective_power_hp": float(result["effective_power_hp"]),
		"mass_kg": float(result["mass_kg"]),
		"cda_m2": float(result["cda_m2"]),
		"cla_m2": float(result["cla_m2"]),
		"tire_mu": float(result["tire_mu"]),
		"drive_force_multiplier": float(result["drive_force_multiplier"]),
		"rolling_resistance": float(result["rolling_resistance"]),

		
		"cd": -1.0,
		"c_downforce": -1.0,
		"front_aero_balance_percent": -1.0,
		"aero_efficiency": -1.0,
		"front_wing_angle": -999999.0,
		"rear_wing_angle": -999999.0,
		"wind_speed": -1.0,
		"gear_ratio": float(result.get("gear_ratio", -1.0)),
		"acceleration_bias": float(result.get("acceleration_bias", -1.0)),
		"top_speed_bias": float(result.get("top_speed_bias", -1.0)),
		"shift_efficiency": float(result.get("shift_efficiency", -999999.0)),
		"tire_width_mm": float(result.get("tire_width_mm", -1.0)),
		"tire_pressure_psi": float(result.get("tire_pressure_psi", -1.0)),
		"tire_grip_multiplier": -1.0,
		"tire_rolling_resistance_multiplier": -1.0,
		"ride_height_mm": -1.0,
		"frontal_area_m2": float(result.get("frontal_area_m2", -1.0)),
		"body_mass_kg": float(result.get("body_mass_kg", -1.0)),
		"engine_mass_kg": float(result.get("engine_mass_kg", -1.0))
	}

	GameState.save_race_test_result(saved_result)






func run_skidpad_test():
	var car = GameState.get_selected_car()

	if car == null:
		set_skidpad_result_text("Skidpad test failed: no selected car found.")
		return

	car.calculate_stats()

	var result = simulate_skidpad_test(car)

	display_skidpad_result(result)
	save_skidpad_result_to_history(result)

	load_history()
	populate_test_list()

	if history.size() > 0:
		select_test(history.size() - 1)

	if status_label != null:
		status_label.text = "Skidpad test complete."


func simulate_skidpad_test(car: CarDesign) -> Dictionary:
	var inputs = build_skidpad_inputs_from_gamestate(car)

	var mass_kg = float(inputs["mass_kg"])
	var cda_m2 = float(inputs["cda_m2"])
	var cla_m2 = float(inputs["cla_m2"])
	var tire_mu = float(inputs["tire_mu"])
	var stability_score = float(inputs["stability_score"])
	var downforce_balance = float(inputs["downforce_balance"])
	var tire_width_mm = float(inputs["tire_width_mm"])
	var tire_pressure_psi = float(inputs["tire_pressure_psi"])
	var ride_height_mm = float(inputs["ride_height_mm"])
	var spring_stiffness = float(inputs["spring_stiffness"])
	var damping = float(inputs["damping"])
	var camber_deg = float(inputs["camber_deg"])
	var front_weight_fraction = float(inputs["front_weight_fraction"])
	var front_aero_fraction = float(inputs["front_aero_fraction"])
	var cg_height_m = float(inputs["cg_height_m"])

	var gravity := 9.81
	var air_density := 1.225

	var skidpad_radius_m := 45.0
	var speed_mps := 3.0
	var speed_step_mps := 0.15

	var best_speed_mps := 0.0
	var best_lateral_g := 0.0
	var best_lateral_accel := 0.0
	var best_downforce_n := 0.0
	var best_drag_force_n := 0.0
	var best_normal_force_n := 0.0
	var best_required_lateral_force_n := 0.0
	var best_available_lateral_force_n := 0.0
	var best_grip_usage := 0.0

	var failure_speed_mps := -1.0

	while speed_mps <= 90.0:
		var downforce_n = 0.5 * air_density * cla_m2 * speed_mps * speed_mps
		var drag_force_n = 0.5 * air_density * cda_m2 * speed_mps * speed_mps
		var normal_force_n = mass_kg * gravity + downforce_n

		var lateral_accel_mps2 = (speed_mps * speed_mps) / skidpad_radius_m
		var required_lateral_force_n = mass_kg * lateral_accel_mps2

		var weight_transfer_state = VehicleDynamics.calculate_weight_transfer_state(
			mass_kg,
			0.0,
			lateral_accel_mps2,
			front_weight_fraction,
			downforce_n,
			front_aero_fraction,
			tire_mu,
			cg_height_m
		)

		var load_sensitivity = calculate_skidpad_load_sensitivity(mass_kg, normal_force_n)
		var suspension_efficiency = calculate_skidpad_suspension_efficiency(
			ride_height_mm,
			spring_stiffness,
			damping,
			camber_deg
		)
		var aero_balance_efficiency = calculate_skidpad_aero_balance_efficiency(downforce_balance)

		var effective_mu = tire_mu
		effective_mu *= float(weight_transfer_state["lateral_grip_multiplier"])
		effective_mu *= load_sensitivity
		effective_mu *= suspension_efficiency
		effective_mu *= aero_balance_efficiency
		effective_mu *= stability_score

		var available_lateral_force_n = effective_mu * normal_force_n
		var grip_usage := 0.0

		if available_lateral_force_n > 0.01:
			grip_usage = required_lateral_force_n / available_lateral_force_n

		if grip_usage <= 1.0:
			best_speed_mps = speed_mps
			best_lateral_accel = lateral_accel_mps2
			best_lateral_g = lateral_accel_mps2 / gravity
			best_downforce_n = downforce_n
			best_drag_force_n = drag_force_n
			best_normal_force_n = normal_force_n
			best_required_lateral_force_n = required_lateral_force_n
			best_available_lateral_force_n = available_lateral_force_n
			best_grip_usage = grip_usage
		else:
			failure_speed_mps = speed_mps
			break

		speed_mps += speed_step_mps

	var circumference_m = TAU * skidpad_radius_m
	var lap_time_seconds := -1.0

	if best_speed_mps > 0.01:
		lap_time_seconds = circumference_m / best_speed_mps

	var handling_balance = calculate_skidpad_handling_balance(downforce_balance, stability_score, camber_deg)
	var cornering_score = calculate_skidpad_cornering_score(best_lateral_g, stability_score, mass_kg, cda_m2)


	return {
		"test_type": "Skidpad Cornering",
		"test_category": "engineering",
		"track_name": "Engineering Skidpad Test",
		"timestamp": Time.get_datetime_string_from_system(),

		"quick_sim_eligible": false,
		"lap_sim_eligible": false,
		"calibration_eligible": false,

		"best_lap": -1.0,
		"best_lap_time": -1.0,
		"lap_time": -1.0,
		"previous_lap": -1.0,

		"skidpad_radius_m": skidpad_radius_m,
		"skidpad_circumference_m": circumference_m,
		"skidpad_lap_time_seconds": lap_time_seconds,

		"max_cornering_speed_kmh": best_speed_mps * 3.6,
		"failure_speed_kmh": failure_speed_mps * 3.6,
		"max_lateral_g": best_lateral_g,
		"max_lateral_acceleration_mps2": best_lateral_accel,

		"grip_usage": best_grip_usage,
		"required_lateral_force_n": best_required_lateral_force_n,
		"available_lateral_force_n": best_available_lateral_force_n,
		"normal_force_n": best_normal_force_n,
		"downforce_n": best_downforce_n,
		"drag_force_n": best_drag_force_n,

		"handling_balance": handling_balance,
		"cornering_score": cornering_score,

		"mass_kg": mass_kg,
		"total_mass_kg": mass_kg,
		"cda_m2": cda_m2,
		"cla_m2": cla_m2,
		"tire_mu": tire_mu,
		"race_grip": tire_mu,
		"stability_score": stability_score,
		"downforce_balance": downforce_balance,

		"tire_width_mm": tire_width_mm,
		"tire_pressure_psi": tire_pressure_psi,
		"ride_height_mm": ride_height_mm,
		"spring_stiffness": spring_stiffness,
		"damping": damping,
		"camber_deg": camber_deg,

		"frontal_area_m2": float(inputs["frontal_area_m2"]),
		"body_mass_kg": float(inputs["body_mass_kg"]),
		"engine_mass_kg": float(inputs["engine_mass_kg"]),
		"chassis_stiffness": float(inputs["chassis_stiffness"]),
		"weight_distribution_front_percent": float(inputs["weight_distribution_front_percent"])
	}


func build_skidpad_inputs_from_gamestate(_car: CarDesign) -> Dictionary:
	var body_mass := 650.0
	var frontal_area := 1.85
	var drag_coefficient := 0.32
	var body_stability := 0.0
	var weight_distribution_front := 50.0
	var chassis_stiffness := 1.0

	if GameState.has_saved_body_setup:
		body_mass = GameState.saved_chassis_mass_kg
		frontal_area = GameState.saved_frontal_area_m2
		drag_coefficient = GameState.saved_base_drag_coefficient
		body_stability = GameState.saved_body_stability_bias
		weight_distribution_front = GameState.saved_weight_distribution_front_percent
		chassis_stiffness = GameState.saved_chassis_stiffness

	var tire_width := 245.0
	var tire_compound := 1
	var tire_pressure := 32.0
	var rolling_bias := 0.0

	if GameState.has_saved_tire_setup:
		tire_width = GameState.saved_tire_width_mm
		tire_compound = GameState.saved_tire_compound_index
		tire_pressure = GameState.saved_tire_pressure_psi
		rolling_bias = GameState.saved_tire_rolling_resistance_bias

	var ride_height := 95.0
	var spring_stiffness := 1.0
	var damping := 1.0
	var camber := -1.5
	var suspension_stability := 0.0

	if GameState.has_saved_suspension_setup:
		ride_height = GameState.saved_ride_height_mm
		spring_stiffness = GameState.saved_spring_stiffness
		damping = GameState.saved_damping
		camber = GameState.saved_camber_deg

		
		var saved_suspension_stability_value = GameState.get("saved_suspension_stability_bias")

		if saved_suspension_stability_value == null:
			saved_suspension_stability_value = GameState.get("saved_suspension_stability")

		if saved_suspension_stability_value == null:
			saved_suspension_stability_value = GameState.get("saved_stability_bias")

		if saved_suspension_stability_value == null:
			saved_suspension_stability_value = GameState.get("saved_stability")

		if saved_suspension_stability_value != null:
			suspension_stability = float(saved_suspension_stability_value)
		else:
			suspension_stability = 0.0

	var front_width := 2.10
	var front_chord := 0.36
	var front_angle := 6.0
	var rear_width := 1.85
	var rear_chord := 0.34
	var rear_angle := 8.0

	if GameState.has_saved_aero_geometry:
		front_width = GameState.saved_front_wing_width
		front_chord = GameState.saved_front_wing_chord
		front_angle = GameState.saved_front_wing_angle
		rear_width = GameState.saved_rear_wing_width
		rear_chord = GameState.saved_rear_wing_chord
		rear_angle = GameState.saved_rear_wing_angle

	
	
	
	
	var engine_displacement := 2.0
	var engine_cylinders := 4

	if GameState.has_saved_engine_setup:
		engine_displacement = GameState.saved_engine_displacement_l
		engine_cylinders = GameState.saved_engine_cylinder_count

	var engine_mass = 95.0 + engine_displacement * 22.0 + float(engine_cylinders) * 4.0
	var tire_mass = maxf(0.0, ((tire_width - 245.0) / 10.0) * 1.8)

	
	
	var total_mass = body_mass + engine_mass + tire_mass

	if _car != null:
		_car.calculate_stats()
		total_mass = _car.get_mass_kg()

		if _car.engine != null:
			engine_mass = _car.engine.weight_kg

	var tire_mu := 1.05

	if tire_compound == 0:
		tire_mu = 0.95
	elif tire_compound == 1:
		tire_mu = 1.08
	elif tire_compound == 2:
		tire_mu = 1.24

	tire_mu += (tire_width - 245.0) / 430.0
	tire_mu -= abs(tire_pressure - 29.0) * 0.009
	tire_mu -= rolling_bias * 0.05
	tire_mu = clamp(tire_mu, 0.75, 1.55)

	var cda = frontal_area * drag_coefficient
	cda += front_width * front_chord * abs(front_angle) * 0.004
	cda += rear_width * rear_chord * abs(rear_angle) * 0.004
	cda = maxf(cda, 0.15)

	var front_downforce_area = front_width * front_chord * front_angle
	var rear_downforce_area = rear_width * rear_chord * rear_angle

	var cla = 0.30
	cla += front_downforce_area * 0.020
	cla += rear_downforce_area * 0.025
	cla = maxf(cla, 0.05)

	var total_downforce_area = abs(front_downforce_area) + abs(rear_downforce_area)
	var front_aero_percent := 50.0

	if total_downforce_area > 0.01:
		front_aero_percent = (abs(front_downforce_area) / total_downforce_area) * 100.0

	var downforce_balance = front_aero_percent - weight_distribution_front

	var stability_score = 1.0
	stability_score += body_stability * 0.18
	stability_score += suspension_stability * 0.24
	stability_score += (chassis_stiffness - 1.0) * 0.12

	if abs(weight_distribution_front - 50.0) > 6.0:
		stability_score -= 0.04

	stability_score = clamp(stability_score, 0.78, 1.28)


	return {
		"mass_kg": total_mass,
		"cda_m2": cda,
		"cla_m2": cla,
		"tire_mu": tire_mu,
		"stability_score": stability_score,
		"downforce_balance": downforce_balance,

		"tire_width_mm": tire_width,
		"tire_compound_index": tire_compound,
		"tire_pressure_psi": tire_pressure,
		"ride_height_mm": ride_height,
		"spring_stiffness": spring_stiffness,
		"damping": damping,
		"camber_deg": camber,
		"suspension_stability": suspension_stability,

		"body_mass_kg": body_mass,
		"engine_mass_kg": engine_mass,
		"frontal_area_m2": frontal_area,
		"drag_coefficient": drag_coefficient,
		"weight_distribution_front_percent": weight_distribution_front,
		"chassis_stiffness": chassis_stiffness,
		"front_weight_fraction": get_test_front_weight_fraction(_car, weight_distribution_front / 100.0),
		"front_aero_fraction": get_test_front_aero_fraction(_car, front_aero_percent / 100.0),
		"cg_height_m": get_test_cg_height_m(_car, 0.46)
	}

func calculate_skidpad_load_sensitivity(mass_kg: float, normal_force_n: float) -> float:
	var static_normal_force = mass_kg * 9.81

	if static_normal_force <= 0.01:
		return 1.0

	var load_ratio = normal_force_n / static_normal_force
	var load_sensitivity = 1.0 - ((load_ratio - 1.0) * 0.08)

	return clamp(load_sensitivity, 0.86, 1.04)


func calculate_skidpad_suspension_efficiency(
	ride_height_mm: float,
	spring_stiffness: float,
	damping: float,
	camber_deg: float
) -> float:
	var efficiency := 1.0

	var ride_height_penalty = abs(ride_height_mm - 82.0) * 0.0025
	efficiency -= ride_height_penalty

	var spring_bonus = 1.0 - abs(spring_stiffness - 1.25) * 0.12
	var damping_bonus = 1.0 - abs(damping - 1.18) * 0.10

	efficiency *= clamp(spring_bonus, 0.88, 1.06)
	efficiency *= clamp(damping_bonus, 0.90, 1.05)

	var camber_bonus = 1.0 - abs(camber_deg - -2.6) * 0.055
	efficiency *= clamp(camber_bonus, 0.84, 1.08)

	return clamp(efficiency, 0.72, 1.18)


func calculate_skidpad_aero_balance_efficiency(downforce_balance: float) -> float:
	var balance_error = abs(downforce_balance)
	var efficiency = 1.0 - balance_error * 0.006

	return clamp(efficiency, 0.82, 1.06)


func calculate_skidpad_handling_balance(downforce_balance: float, stability_score: float, camber_deg: float) -> String:
	if stability_score < 0.88:
		return "Unstable"

	if downforce_balance > 8.0:
		return "Front-Limited / Possible Oversteer"

	if downforce_balance < -8.0:
		return "Rear-Limited / Possible Understeer"

	if camber_deg > -1.0:
		return "Conservative / Understeer"

	if camber_deg < -3.4:
		return "Aggressive / Nervous"

	return "Neutral"


func calculate_skidpad_cornering_score(lateral_g: float, stability_score: float, mass_kg: float, cda_m2: float) -> float:
	var score = lateral_g * 55.0
	score *= stability_score
	score -= maxf(0.0, mass_kg - 620.0) * 0.012
	score -= cda_m2 * 2.0

	return clamp(score, 0.0, 100.0)


func build_skidpad_result_text(result: Dictionary) -> String:
	var text := ""

	text += "SKIDPAD / CORNERING TEST\n"
	text += "========================\n\n"

	text += "RESULTS\n"
	text += "Max Cornering Speed: " + format_number(get_float(result, "max_cornering_speed_kmh", -1.0), 0.1, " km/h") + "\n"
	text += "Max Lateral G: " + format_number(get_float(result, "max_lateral_g", -1.0), 0.01, " g") + "\n"
	text += "Skidpad Lap Time: " + format_test_time(result.get("skidpad_lap_time_seconds", -1.0)) + "\n"
	text += "Cornering Score: " + format_number(get_float(result, "cornering_score", -1.0), 0.1, " / 100") + "\n"
	text += "Handling Balance: " + str(result.get("handling_balance", "Unknown")) + "\n\n"

	text += "FORCES\n"
	text += "Grip Usage: " + format_number(get_float(result, "grip_usage", -1.0) * 100.0, 0.1, "%") + "\n"
	text += "Required Lateral Force: " + format_number(get_float(result, "required_lateral_force_n", -1.0), 1.0, " N") + "\n"
	text += "Available Lateral Force: " + format_number(get_float(result, "available_lateral_force_n", -1.0), 1.0, " N") + "\n"
	text += "Normal Force: " + format_number(get_float(result, "normal_force_n", -1.0), 1.0, " N") + "\n"
	text += "Downforce: " + format_number(get_float(result, "downforce_n", -1.0), 1.0, " N") + "\n"
	text += "Drag Force: " + format_number(get_float(result, "drag_force_n", -1.0), 1.0, " N") + "\n\n"

	text += "ENGINEERING INPUTS\n"
	text += "Mass: " + format_number(get_float(result, "mass_kg", -1.0), 0.1, " kg") + "\n"
	text += "CdA: " + format_number(get_float(result, "cda_m2", -1.0), 0.001, " m²") + "\n"
	text += "ClA: " + format_number(get_float(result, "cla_m2", -1.0), 0.001, " m²") + "\n"
	text += "Tire Mu: " + format_number(get_float(result, "tire_mu", -1.0), 0.01, "") + "\n"
	text += "Stability Score: " + format_number(get_float(result, "stability_score", -1.0), 0.01, "") + "\n"
	text += "Downforce Balance: " + str(snapped(get_float(result, "downforce_balance", 0.0), 0.1)) + "\n\n"

	text += "SETUP SNAPSHOT\n"
	text += "Tire Width: " + format_number(get_float(result, "tire_width_mm", -1.0), 1.0, " mm") + "\n"
	text += "Tire Pressure: " + format_number(get_float(result, "tire_pressure_psi", -1.0), 0.1, " psi") + "\n"
	text += "Ride Height: " + format_number(get_float(result, "ride_height_mm", -1.0), 0.1, " mm") + "\n"
	text += "Spring Stiffness: " + format_number(get_float(result, "spring_stiffness", -1.0), 0.01, "") + "\n"
	text += "Damping: " + format_number(get_float(result, "damping", -1.0), 0.01, "") + "\n"
	text += "Camber: " + format_number(get_float(result, "camber_deg", -999999.0), 0.1, "°") + "\n"

	return text


func display_skidpad_result(result: Dictionary):
	set_skidpad_result_text(build_skidpad_result_text(result))


func set_skidpad_result_text(text: String):
	if skidpad_result_label != null:
		skidpad_result_label.text = text
	else:
		print(text)


func save_skidpad_result_to_history(result: Dictionary):
	if GameState == null:
		return

	if not GameState.has_method("save_race_test_result"):
		return

	var saved_result: Dictionary = result.duplicate(true)

	saved_result["test_number"] = get_next_test_number()
	saved_result["result_type"] = "Skidpad Test"
	saved_result["source"] = "Physics Calibration"
	saved_result["test_type"] = "Skidpad Cornering"
	saved_result["test_category"] = "engineering"
	saved_result["track_name"] = "Engineering Skidpad Test"
	saved_result["timestamp"] = Time.get_datetime_string_from_system()

	saved_result["quick_sim_eligible"] = false
	saved_result["lap_sim_eligible"] = false
	saved_result["calibration_eligible"] = false

	saved_result["best_lap"] = -1.0
	saved_result["best_lap_time"] = -1.0
	saved_result["lap_time"] = -1.0
	saved_result["previous_lap"] = -1.0

	saved_result["total_time"] = float(saved_result.get("skidpad_lap_time_seconds", -1.0))
	saved_result["average_speed_kmh"] = float(saved_result.get("max_cornering_speed_kmh", -1.0))
	saved_result["max_speed_kmh"] = float(saved_result.get("max_cornering_speed_kmh", -1.0))
	saved_result["max_speed"] = float(saved_result.get("max_cornering_speed_kmh", -1.0))

	saved_result["race_grip"] = float(saved_result.get("race_grip", saved_result.get("tire_mu", 0.0)))
	saved_result["total_mass_kg"] = float(saved_result.get("total_mass_kg", saved_result.get("mass_kg", 0.0)))

	saved_result["cd"] = -1.0
	saved_result["c_downforce"] = -1.0
	saved_result["front_aero_balance_percent"] = -1.0
	saved_result["aero_efficiency"] = -1.0
	saved_result["front_wing_angle"] = -999999.0
	saved_result["rear_wing_angle"] = -999999.0
	saved_result["wind_speed"] = -1.0

	GameState.save_race_test_result(saved_result)






func run_braking_test():
	var car = GameState.get_selected_car()

	if car == null:
		set_braking_result_text("Braking test failed: no selected car found.")
		return

	car.calculate_stats()

	var result = simulate_braking_test(car)

	display_braking_result(result)
	save_braking_result_to_history(result)

	load_history()
	populate_test_list()

	if history.size() > 0:
		select_test(history.size() - 1)

	if status_label != null:
		status_label.text = "Braking test complete."


func simulate_braking_test(car: CarDesign) -> Dictionary:
	var inputs = build_braking_inputs_from_gamestate(car)

	var result_100 = simulate_single_brake_stop(100.0, inputs)
	var result_160 = simulate_single_brake_stop(160.0, inputs)

	var peak_braking_g = maxf(float(result_100["peak_braking_g"]), float(result_160["peak_braking_g"]))
	var average_brake_grip_usage = (float(result_100["average_brake_grip_usage"]) + float(result_160["average_brake_grip_usage"])) * 0.5
	var brake_score = calculate_brake_score(
		float(result_100["stopping_distance_m"]),
		float(result_160["stopping_distance_m"]),
		peak_braking_g,
		float(inputs["brake_stability_score"]),
		average_brake_grip_usage
	)

	var fade_warning = calculate_brake_fade_warning(
		float(result_160["stopping_distance_m"]),
		peak_braking_g,
		float(inputs["mass_kg"]),
		float(inputs["tire_mu"])
	)


	return {
		"test_type": "Braking Performance",
		"test_category": "engineering",
		"track_name": "Engineering Braking Test",
		"timestamp": Time.get_datetime_string_from_system(),

		"quick_sim_eligible": false,
		"lap_sim_eligible": false,
		"calibration_eligible": false,

		"best_lap": -1.0,
		"best_lap_time": -1.0,
		"lap_time": -1.0,
		"previous_lap": -1.0,

		"braking_initial_speed_100_kmh": 100.0,
		"braking_initial_speed_160_kmh": 160.0,

		"braking_distance_100_0_m": float(result_100["stopping_distance_m"]),
		"braking_time_100_0_s": float(result_100["stopping_time_s"]),
		"average_deceleration_100_0_mps2": float(result_100["average_deceleration_mps2"]),
		"peak_braking_g_100_0": float(result_100["peak_braking_g"]),
		"brake_grip_usage_100_0": float(result_100["average_brake_grip_usage"]),

		"braking_distance_160_0_m": float(result_160["stopping_distance_m"]),
		"braking_time_160_0_s": float(result_160["stopping_time_s"]),
		"average_deceleration_160_0_mps2": float(result_160["average_deceleration_mps2"]),
		"peak_braking_g_160_0": float(result_160["peak_braking_g"]),
		"brake_grip_usage_160_0": float(result_160["average_brake_grip_usage"]),

		"peak_braking_g": peak_braking_g,
		"brake_grip_usage": average_brake_grip_usage,
		"brake_score": brake_score,
		"brake_stability_score": float(inputs["brake_stability_score"]),
		"brake_fade_warning": fade_warning,

		"mass_kg": float(inputs["mass_kg"]),
		"total_mass_kg": float(inputs["mass_kg"]),
		"cda_m2": float(inputs["cda_m2"]),
		"cla_m2": float(inputs["cla_m2"]),
		"tire_mu": float(inputs["tire_mu"]),
		"race_grip": float(inputs["tire_mu"]),
		"rolling_resistance": float(inputs["rolling_resistance"]),

		"tire_width_mm": float(inputs["tire_width_mm"]),
		"tire_compound_index": int(inputs["tire_compound_index"]),
		"tire_pressure_psi": float(inputs["tire_pressure_psi"]),
		"ride_height_mm": float(inputs["ride_height_mm"]),
		"spring_stiffness": float(inputs["spring_stiffness"]),
		"damping": float(inputs["damping"]),
		"camber_deg": float(inputs["camber_deg"]),
		"body_mass_kg": float(inputs["body_mass_kg"]),
		"engine_mass_kg": float(inputs["engine_mass_kg"]),
		"frontal_area_m2": float(inputs["frontal_area_m2"]),
		"drag_coefficient": float(inputs["drag_coefficient"]),
		"weight_distribution_front_percent": float(inputs["weight_distribution_front_percent"]),
		"chassis_stiffness": float(inputs["chassis_stiffness"])
	}


func build_braking_inputs_from_gamestate(_car: CarDesign) -> Dictionary:
	var body_mass := 650.0
	var frontal_area := 1.85
	var drag_coefficient := 0.32
	var body_stability := 0.0
	var weight_distribution_front := 50.0
	var chassis_stiffness := 1.0

	if GameState.has_saved_body_setup:
		body_mass = GameState.saved_chassis_mass_kg
		frontal_area = GameState.saved_frontal_area_m2
		drag_coefficient = GameState.saved_base_drag_coefficient
		body_stability = GameState.saved_body_stability_bias
		weight_distribution_front = GameState.saved_weight_distribution_front_percent
		chassis_stiffness = GameState.saved_chassis_stiffness

	var tire_width := 245.0
	var tire_compound := 1
	var tire_pressure := 32.0
	var rolling_bias := 0.0

	if GameState.has_saved_tire_setup:
		tire_width = GameState.saved_tire_width_mm
		tire_compound = GameState.saved_tire_compound_index
		tire_pressure = GameState.saved_tire_pressure_psi
		rolling_bias = GameState.saved_tire_rolling_resistance_bias

	var ride_height := 95.0
	var spring_stiffness := 1.0
	var damping := 1.0
	var camber := -1.5
	var suspension_stability := 0.0

	if GameState.has_saved_suspension_setup:
		ride_height = GameState.saved_ride_height_mm
		spring_stiffness = GameState.saved_spring_stiffness
		damping = GameState.saved_damping
		camber = GameState.saved_camber_deg

		var saved_suspension_stability_value = GameState.get("saved_suspension_stability_bias")

		if saved_suspension_stability_value == null:
			saved_suspension_stability_value = GameState.get("saved_suspension_stability")

		if saved_suspension_stability_value == null:
			saved_suspension_stability_value = GameState.get("saved_stability_bias")

		if saved_suspension_stability_value == null:
			saved_suspension_stability_value = GameState.get("saved_stability")

		if saved_suspension_stability_value != null:
			suspension_stability = float(saved_suspension_stability_value)
		else:
			suspension_stability = 0.0

	var front_width := 2.10
	var front_chord := 0.36
	var front_angle := 6.0
	var rear_width := 1.85
	var rear_chord := 0.34
	var rear_angle := 8.0

	if GameState.has_saved_aero_geometry:
		front_width = GameState.saved_front_wing_width
		front_chord = GameState.saved_front_wing_chord
		front_angle = GameState.saved_front_wing_angle
		rear_width = GameState.saved_rear_wing_width
		rear_chord = GameState.saved_rear_wing_chord
		rear_angle = GameState.saved_rear_wing_angle

	
	
	
	
	var engine_displacement := 2.0
	var engine_cylinders := 4

	if GameState.has_saved_engine_setup:
		engine_displacement = GameState.saved_engine_displacement_l
		engine_cylinders = GameState.saved_engine_cylinder_count

	var engine_mass = 95.0 + engine_displacement * 22.0 + float(engine_cylinders) * 4.0
	var tire_mass = maxf(0.0, ((tire_width - 245.0) / 10.0) * 1.8)

	
	
	var total_mass = body_mass + engine_mass + tire_mass

	if _car != null:
		_car.calculate_stats()
		total_mass = _car.get_mass_kg()

		if _car.engine != null:
			engine_mass = _car.engine.weight_kg

	var tire_mu := 1.05

	if tire_compound == 0:
		tire_mu = 0.95
	elif tire_compound == 1:
		tire_mu = 1.08
	elif tire_compound == 2:
		tire_mu = 1.24

	tire_mu += (tire_width - 245.0) / 460.0
	tire_mu -= abs(tire_pressure - 30.0) * 0.008
	tire_mu -= rolling_bias * 0.04
	tire_mu = clamp(tire_mu, 0.74, 1.50)

	var cda = frontal_area * drag_coefficient
	cda += front_width * front_chord * abs(front_angle) * 0.004
	cda += rear_width * rear_chord * abs(rear_angle) * 0.004
	cda = maxf(cda, 0.15)

	var front_downforce_area = front_width * front_chord * front_angle
	var rear_downforce_area = rear_width * rear_chord * rear_angle

	var cla = 0.30
	cla += front_downforce_area * 0.020
	cla += rear_downforce_area * 0.025
	cla = maxf(cla, 0.05)

	var brake_stability_score := 1.0
	brake_stability_score += body_stability * 0.14
	brake_stability_score += suspension_stability * 0.20
	brake_stability_score += (chassis_stiffness - 1.0) * 0.10

	var front_weight_error = abs(weight_distribution_front - 54.0)
	brake_stability_score -= front_weight_error * 0.006

	brake_stability_score *= calculate_braking_suspension_efficiency(
		ride_height,
		spring_stiffness,
		damping,
		camber
	)

	brake_stability_score = clamp(brake_stability_score, 0.75, 1.25)

	var rolling_resistance = 0.015
	rolling_resistance += (tire_width - 245.0) / 13000.0
	rolling_resistance += rolling_bias * 0.018
	rolling_resistance += (31.0 - tire_pressure) * 0.001
	rolling_resistance = clamp(rolling_resistance, 0.006, 0.045)


	return {
		"mass_kg": total_mass,
		"cda_m2": cda,
		"cla_m2": cla,
		"tire_mu": tire_mu,
		"rolling_resistance": rolling_resistance,
		"brake_stability_score": brake_stability_score,

		"tire_width_mm": tire_width,
		"tire_compound_index": tire_compound,
		"tire_pressure_psi": tire_pressure,
		"ride_height_mm": ride_height,
		"spring_stiffness": spring_stiffness,
		"damping": damping,
		"camber_deg": camber,

		"body_mass_kg": body_mass,
		"engine_mass_kg": engine_mass,
		"frontal_area_m2": frontal_area,
		"drag_coefficient": drag_coefficient,
		"weight_distribution_front_percent": weight_distribution_front,
		"chassis_stiffness": chassis_stiffness,
		"front_weight_fraction": get_test_front_weight_fraction(_car, weight_distribution_front / 100.0),
		"front_aero_fraction": get_test_front_aero_fraction(_car, 0.50),
		"cg_height_m": get_test_cg_height_m(_car, 0.46)
	}


func simulate_single_brake_stop(initial_speed_kmh: float, inputs: Dictionary) -> Dictionary:
	var delta := 0.01
	var max_test_time := 12.0

	var gravity := 9.81
	var air_density := 1.225

	var mass_kg = float(inputs["mass_kg"])
	var cda_m2 = float(inputs["cda_m2"])
	var cla_m2 = float(inputs["cla_m2"])
	var tire_mu = float(inputs["tire_mu"])
	var rolling_resistance = float(inputs["rolling_resistance"])
	var brake_stability_score = float(inputs["brake_stability_score"])
	var front_weight_fraction = float(inputs["front_weight_fraction"])
	var front_aero_fraction = float(inputs["front_aero_fraction"])
	var cg_height_m = float(inputs["cg_height_m"])

	var speed_mps = initial_speed_kmh / 3.6
	var initial_speed_mps = speed_mps
	var time := 0.0
	var distance_m := 0.0

	var peak_deceleration_mps2 := 0.0
	var peak_braking_g := 0.0
	var grip_usage_sum := 0.0
	var sample_count := 0
	var final_drag_force_n := 0.0
	var final_downforce_n := 0.0
	var final_brake_force_n := 0.0
	var final_normal_force_n := 0.0
	var previous_longitudinal_accel_mps2 := 0.0

	while time < max_test_time and speed_mps > 0.05:
		var downforce_n = 0.5 * air_density * cla_m2 * speed_mps * speed_mps
		var drag_force_n = 0.5 * air_density * cda_m2 * speed_mps * speed_mps
		var normal_force_n = mass_kg * gravity + downforce_n

		var load_sensitivity = calculate_braking_load_sensitivity(mass_kg, normal_force_n)
		var effective_mu = tire_mu * load_sensitivity * brake_stability_score

		var weight_transfer_state = VehicleDynamics.calculate_weight_transfer_state(
			mass_kg,
			previous_longitudinal_accel_mps2,
			0.0,
			front_weight_fraction,
			downforce_n,
			front_aero_fraction,
			effective_mu,
			cg_height_m
		)

		var available_brake_force_n = minf(
			maxf(effective_mu * normal_force_n, 0.0),
			float(weight_transfer_state["braking_traction_limit_n"])
		)
		var brake_system_force_n = mass_kg * gravity * 1.85

		var brake_force_n = minf(available_brake_force_n, brake_system_force_n)
		var rolling_force_n = rolling_resistance * normal_force_n

		var deceleration_mps2 = (brake_force_n + drag_force_n + rolling_force_n) / mass_kg
		deceleration_mps2 = clamp(deceleration_mps2, 0.0, 25.0)
		previous_longitudinal_accel_mps2 = -deceleration_mps2

		var grip_usage := 0.0
		if available_brake_force_n > 0.01:
			grip_usage = brake_force_n / available_brake_force_n

		grip_usage_sum += grip_usage
		sample_count += 1

		if deceleration_mps2 > peak_deceleration_mps2:
			peak_deceleration_mps2 = deceleration_mps2
			peak_braking_g = deceleration_mps2 / gravity

		distance_m += speed_mps * delta
		speed_mps -= deceleration_mps2 * delta
		speed_mps = maxf(speed_mps, 0.0)
		time += delta

		final_drag_force_n = drag_force_n
		final_downforce_n = downforce_n
		final_brake_force_n = brake_force_n
		final_normal_force_n = normal_force_n

	var average_deceleration := 0.0
	if time > 0.001:
		average_deceleration = initial_speed_mps / time

	var average_grip_usage := 0.0
	if sample_count > 0:
		average_grip_usage = grip_usage_sum / float(sample_count)

	return {
		"initial_speed_kmh": initial_speed_kmh,
		"stopping_distance_m": distance_m,
		"stopping_time_s": time,
		"average_deceleration_mps2": average_deceleration,
		"peak_deceleration_mps2": peak_deceleration_mps2,
		"peak_braking_g": peak_braking_g,
		"average_brake_grip_usage": average_grip_usage,
		"final_drag_force_n": final_drag_force_n,
		"final_downforce_n": final_downforce_n,
		"final_brake_force_n": final_brake_force_n,
		"final_normal_force_n": final_normal_force_n
	}


func calculate_braking_load_sensitivity(mass_kg: float, normal_force_n: float) -> float:
	var static_normal_force = mass_kg * 9.81

	if static_normal_force <= 0.01:
		return 1.0

	var load_ratio = normal_force_n / static_normal_force
	var load_sensitivity = 1.0 - ((load_ratio - 1.0) * 0.07)

	return clamp(load_sensitivity, 0.84, 1.04)


func calculate_braking_suspension_efficiency(
	ride_height_mm: float,
	spring_stiffness: float,
	damping: float,
	camber_deg: float
) -> float:
	var efficiency := 1.0

	var ride_height_penalty = abs(ride_height_mm - 86.0) * 0.002
	efficiency -= ride_height_penalty

	var spring_bonus = 1.0 - abs(spring_stiffness - 1.18) * 0.10
	var damping_bonus = 1.0 - abs(damping - 1.15) * 0.12
	var camber_bonus = 1.0 - abs(camber_deg - -2.0) * 0.035

	efficiency *= clamp(spring_bonus, 0.90, 1.06)
	efficiency *= clamp(damping_bonus, 0.88, 1.06)
	efficiency *= clamp(camber_bonus, 0.88, 1.04)

	return clamp(efficiency, 0.74, 1.16)


func calculate_brake_score(
	distance_100_m: float,
	distance_160_m: float,
	peak_braking_g: float,
	stability_score: float,
	average_grip_usage: float
) -> float:
	var score := 100.0

	score -= maxf(0.0, distance_100_m - 32.0) * 0.65
	score -= maxf(0.0, distance_160_m - 88.0) * 0.24
	score += maxf(0.0, peak_braking_g - 1.0) * 18.0
	score *= stability_score

	if average_grip_usage > 0.98:
		score -= 4.0

	if average_grip_usage < 0.70:
		score -= 7.0

	return clamp(score, 0.0, 100.0)


func calculate_brake_fade_warning(distance_160_m: float, peak_braking_g: float, mass_kg: float, tire_mu: float) -> String:
	if distance_160_m > 135.0:
		return "High braking distance: check tire grip, mass, and aero balance."

	if peak_braking_g < 0.85:
		return "Low peak braking G: limited by tire grip or stability."

	if mass_kg > 780.0 and tire_mu < 1.10:
		return "Heavy car with modest tire grip: likely brake overload risk."

	return "Normal"


func build_braking_result_text(result: Dictionary) -> String:
	var text := ""

	text += "BRAKING PERFORMANCE TEST\n"
	text += "========================\n\n"

	text += "RESULTS\n"
	text += "100-0 Distance: " + format_number(get_float(result, "braking_distance_100_0_m", -1.0), 0.1, " m") + "\n"
	text += "100-0 Time: " + format_test_time(result.get("braking_time_100_0_s", -1.0)) + "\n"
	text += "160-0 Distance: " + format_number(get_float(result, "braking_distance_160_0_m", -1.0), 0.1, " m") + "\n"
	text += "160-0 Time: " + format_test_time(result.get("braking_time_160_0_s", -1.0)) + "\n"
	text += "Peak Braking G: " + format_number(get_float(result, "peak_braking_g", -1.0), 0.01, " g") + "\n"
	text += "Brake Score: " + format_number(get_float(result, "brake_score", -1.0), 0.1, " / 100") + "\n"
	text += "Brake Fade / Overload: " + str(result.get("brake_fade_warning", "Unknown")) + "\n\n"

	text += "FORCES / USAGE\n"
	text += "Average Brake Grip Usage: " + format_number(get_float(result, "brake_grip_usage", -1.0) * 100.0, 0.1, "%") + "\n"
	text += "100-0 Average Decel: " + format_number(get_float(result, "average_deceleration_100_0_mps2", -1.0), 0.01, " m/s²") + "\n"
	text += "160-0 Average Decel: " + format_number(get_float(result, "average_deceleration_160_0_mps2", -1.0), 0.01, " m/s²") + "\n"
	text += "Brake Stability Score: " + format_number(get_float(result, "brake_stability_score", -1.0), 0.01, "") + "\n\n"

	text += "ENGINEERING INPUTS\n"
	text += "Mass: " + format_number(get_float(result, "mass_kg", -1.0), 0.1, " kg") + "\n"
	text += "CdA: " + format_number(get_float(result, "cda_m2", -1.0), 0.001, " m²") + "\n"
	text += "ClA: " + format_number(get_float(result, "cla_m2", -1.0), 0.001, " m²") + "\n"
	text += "Tire Mu: " + format_number(get_float(result, "tire_mu", -1.0), 0.01, "") + "\n"
	text += "Rolling Resistance: " + format_number(get_float(result, "rolling_resistance", -1.0), 0.001, "") + "\n\n"

	text += "SETUP SNAPSHOT\n"
	text += "Tire Width: " + format_number(get_float(result, "tire_width_mm", -1.0), 1.0, " mm") + "\n"
	text += "Tire Pressure: " + format_number(get_float(result, "tire_pressure_psi", -1.0), 0.1, " psi") + "\n"
	text += "Ride Height: " + format_number(get_float(result, "ride_height_mm", -1.0), 0.1, " mm") + "\n"
	text += "Spring Stiffness: " + format_number(get_float(result, "spring_stiffness", -1.0), 0.01, "") + "\n"
	text += "Damping: " + format_number(get_float(result, "damping", -1.0), 0.01, "") + "\n"
	text += "Camber: " + format_number(get_float(result, "camber_deg", -999999.0), 0.1, "°") + "\n"

	return text


func display_braking_result(result: Dictionary):
	set_braking_result_text(build_braking_result_text(result))


func set_braking_result_text(text: String):
	if braking_result_label != null:
		braking_result_label.text = text
	else:
		print(text)


func save_braking_result_to_history(result: Dictionary):
	if GameState == null:
		return

	if not GameState.has_method("save_race_test_result"):
		return

	var saved_result: Dictionary = result.duplicate(true)

	saved_result["test_number"] = get_next_test_number()
	saved_result["result_type"] = "Braking Test"
	saved_result["source"] = "Physics Calibration"
	saved_result["test_type"] = "Braking Performance"
	saved_result["test_category"] = "engineering"
	saved_result["track_name"] = "Engineering Braking Test"
	saved_result["timestamp"] = Time.get_datetime_string_from_system()

	saved_result["quick_sim_eligible"] = false
	saved_result["lap_sim_eligible"] = false
	saved_result["calibration_eligible"] = false

	saved_result["best_lap"] = -1.0
	saved_result["best_lap_time"] = -1.0
	saved_result["lap_time"] = -1.0
	saved_result["previous_lap"] = -1.0

	saved_result["total_time"] = float(saved_result.get("braking_time_100_0_s", -1.0))
	saved_result["average_speed_kmh"] = -1.0
	saved_result["max_speed_kmh"] = 160.0
	saved_result["max_speed"] = 160.0

	saved_result["race_grip"] = float(saved_result.get("race_grip", saved_result.get("tire_mu", 0.0)))
	saved_result["total_mass_kg"] = float(saved_result.get("total_mass_kg", saved_result.get("mass_kg", 0.0)))

	saved_result["cd"] = -1.0
	saved_result["c_downforce"] = -1.0
	saved_result["front_aero_balance_percent"] = -1.0
	saved_result["aero_efficiency"] = -1.0
	saved_result["front_wing_angle"] = -999999.0
	saved_result["rear_wing_angle"] = -999999.0
	saved_result["wind_speed"] = -1.0

	GameState.save_race_test_result(saved_result)
