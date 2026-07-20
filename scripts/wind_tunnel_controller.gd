extends Node3D





var orbit_camera: Camera3D = null
var camera_mouse_active := false

var camera_yaw := deg_to_rad(135.0)
var camera_pitch := deg_to_rad(-18.0)
var camera_distance := 6.5

@export var mouse_sensitivity := 0.004
@export var zoom_sensitivity := 0.45
@export var min_camera_distance := 2.6
@export var max_camera_distance := 11.0
@export var camera_focus_height_offset := 0.45






var car_design: CarDesign = null
var car_builder: Node3D = null
var generated_car: Node3D = null






var canvas_layer: CanvasLayer = null
var result_label: Label = null
var status_label: Label = null
var wind_speed_slider: HSlider = null
var wind_speed_label: Label = null
var run_button: Button = null
var save_button: Button = null
var back_button: Button = null






var current_result: WindTunnelResult = null
var has_run_test := false






var smoke_root: Node3D = null
var streamlines: Array = []

@export var car_hover_height := 0.85

@export var stream_rows := 7
@export var stream_columns := 9
@export var points_per_stream := 52
@export var stream_point_spacing := 0.16

@export var upstream_distance := 2.2
@export var downstream_distance := 5.0

@export var lateral_margin := 1.25
@export var vertical_margin_above := 0.35
@export var vertical_margin_below := 0.25

@export var bounds_padding := Vector3(0.20, 0.14, 0.28)

@export var tunnel_min_x := -3.75
@export var tunnel_max_x := 3.75
@export var tunnel_min_y := 0.12
@export var tunnel_max_y := 3.15
@export var tunnel_min_z := -6.25
@export var tunnel_max_z := 6.25

var car_bounds_local: AABB = AABB(Vector3(-1.0, 0.0, -2.0), Vector3(2.0, 1.0, 4.0))






func _ready():
	randomize()

	car_design = GameState.get_selected_car()
	car_builder = get_node_or_null("Car")

	if car_builder != null:
		generated_car = car_builder.get_node_or_null("GeneratedCar")

		if generated_car == null:
			generated_car = Node3D.new()
			generated_car.name = "GeneratedCar"
			car_builder.add_child(generated_car)

	build_world()
	setup_car_visual()
	recalculate_car_bounds()
	reset_orbit_camera_to_car()
	build_smoke_streamlines()
	build_ui()

	update_wind_speed_label()
	update_result_display(null)

	status_label.text = (
		"Ready.\n"
		+ "Right-click + drag to orbit around the car.\n"
		+ "Mouse wheel zooms. Press R to reset camera."
	)


func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			camera_mouse_active = event.pressed

			if camera_mouse_active:
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			else:
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			camera_distance -= zoom_sensitivity
			camera_distance = clamp(camera_distance, min_camera_distance, max_camera_distance)
			update_orbit_camera()

		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			camera_distance += zoom_sensitivity
			camera_distance = clamp(camera_distance, min_camera_distance, max_camera_distance)
			update_orbit_camera()

	if event is InputEventMouseMotion and camera_mouse_active:
		camera_yaw -= event.relative.x * mouse_sensitivity
		camera_pitch -= event.relative.y * mouse_sensitivity
		camera_pitch = clamp(camera_pitch, deg_to_rad(-70.0), deg_to_rad(20.0))

		update_orbit_camera()

	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			camera_mouse_active = false
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

		if event.keycode == KEY_R:
			reset_orbit_camera_to_car()


func _process(delta):
	update_orbit_camera()
	update_smoke_streamlines(delta)






func build_world():
	build_lighting()
	build_orbit_camera()
	build_tunnel_chamber()

	smoke_root = get_node_or_null("SmokeRoot")

	if smoke_root == null:
		smoke_root = Node3D.new()
		smoke_root.name = "SmokeRoot"
		add_child(smoke_root)


func build_lighting():
	var existing_light = get_node_or_null("WindTunnelLight")

	if existing_light == null:
		var sun = DirectionalLight3D.new()
		sun.name = "WindTunnelLight"
		add_child(sun)
		sun.rotation_degrees = Vector3(-55, 35, 0)
		sun.light_energy = 1.4

	var existing_fill = get_node_or_null("WindTunnelFillLight")

	if existing_fill == null:
		var fill = OmniLight3D.new()
		fill.name = "WindTunnelFillLight"
		add_child(fill)
		fill.position = Vector3(0, 4, -3)
		fill.light_energy = 2.2
		fill.omni_range = 12.0


func build_orbit_camera():
	orbit_camera = get_node_or_null("OrbitCamera")

	if orbit_camera == null:
		orbit_camera = Camera3D.new()
		orbit_camera.name = "OrbitCamera"
		add_child(orbit_camera)

	orbit_camera.fov = 58.0
	orbit_camera.current = true

	update_orbit_camera()


func build_tunnel_chamber():
	var old_chamber = get_node_or_null("TunnelChamber")

	if old_chamber != null:
		old_chamber.queue_free()

	var tunnel_root = Node3D.new()
	tunnel_root.name = "TunnelChamber"
	add_child(tunnel_root)

	create_box(
		tunnel_root,
		"Floor",
		Vector3(8.0, 0.10, 13.5),
		Vector3(0, -0.08, 0),
		Color(0.105, 0.105, 0.115, 1.0)
	)

	create_box(
		tunnel_root,
		"Ceiling",
		Vector3(8.0, 0.08, 13.5),
		Vector3(0, 3.4, 0),
		Color(0.075, 0.075, 0.085, 0.55)
	)

	create_box(
		tunnel_root,
		"LeftWall",
		Vector3(0.08, 3.4, 13.5),
		Vector3(-4.0, 1.65, 0),
		Color(0.05, 0.07, 0.09, 0.38)
	)

	create_box(
		tunnel_root,
		"RightWall",
		Vector3(0.08, 3.4, 13.5),
		Vector3(4.0, 1.65, 0),
		Color(0.05, 0.07, 0.09, 0.38)
	)

	create_box(
		tunnel_root,
		"InletFrame",
		Vector3(6.5, 2.7, 0.12),
		Vector3(0, 1.45, -6.5),
		Color(0.025, 0.025, 0.035, 1.0)
	)

	create_box(
		tunnel_root,
		"OutletFrame",
		Vector3(6.5, 2.7, 0.12),
		Vector3(0, 1.45, 6.5),
		Color(0.025, 0.025, 0.035, 1.0)
	)

	for i in range(7):
		var x = -3.0 + float(i)

		create_box(
			tunnel_root,
			"FloorGridX_" + str(i),
			Vector3(0.018, 0.018, 12.0),
			Vector3(x, 0.01, 0),
			Color(0.18, 0.18, 0.20, 0.55)
		)

	for i in range(11):
		var z = -5.0 + float(i)

		create_box(
			tunnel_root,
			"FloorGridZ_" + str(i),
			Vector3(6.0, 0.018, 0.018),
			Vector3(0, 0.015, z),
			Color(0.18, 0.18, 0.20, 0.55)
		)


func setup_car_visual():
	if car_builder == null:
		build_fallback_car()
		return

	car_builder.position = Vector3(0, car_hover_height, 0.45)
	car_builder.rotation_degrees = Vector3(0, 180, 0)
	car_builder.scale = Vector3(0.72, 0.72, 0.72)

	if GameState.has_saved_aero_geometry:
		if car_builder.has_method("update_aero_wings"):
			car_builder.update_aero_wings(
				GameState.saved_front_wing_width,
				GameState.saved_front_wing_chord,
				GameState.saved_front_wing_angle,
				GameState.saved_rear_wing_width,
				GameState.saved_rear_wing_chord,
				GameState.saved_rear_wing_angle
			)

	if GameState.has_saved_tire_setup:
		if car_builder.has_method("update_tire_width_from_mm"):
			car_builder.update_tire_width_from_mm(GameState.saved_tire_width_mm)

	if GameState.has_saved_suspension_setup:
		if car_builder.has_method("update_ride_height_from_mm"):
			car_builder.update_ride_height_from_mm(GameState.saved_ride_height_mm)


func build_fallback_car():
	var car_root = Node3D.new()
	car_root.name = "FallbackCar"
	add_child(car_root)
	car_root.position = Vector3(0, car_hover_height, 0.45)

	car_builder = car_root
	generated_car = car_root

	create_box(
		car_root,
		"FallbackBody",
		Vector3(1.25, 0.35, 2.4),
		Vector3(0, 0.45, 0.2),
		Color(0.8, 0.08, 0.08, 1.0)
	)

	create_box(
		car_root,
		"FallbackFrontWing",
		Vector3(2.1, 0.08, 0.35),
		Vector3(0, 0.23, -1.25),
		Color(0.05, 0.05, 0.06, 1.0)
	)

	create_box(
		car_root,
		"FallbackRearWing",
		Vector3(1.8, 0.08, 0.35),
		Vector3(0, 1.15, 1.6),
		Color(0.05, 0.05, 0.06, 1.0)
	)






func reset_orbit_camera_to_car():
	camera_yaw = deg_to_rad(135.0)
	camera_pitch = deg_to_rad(-18.0)
	camera_distance = 6.5

	update_orbit_camera()


func update_orbit_camera():
	if orbit_camera == null:
		return

	var focus_point = get_camera_focus_point()

	var horizontal_distance = camera_distance * cos(camera_pitch)
	var vertical_distance = camera_distance * sin(camera_pitch)

	var camera_x = focus_point.x + horizontal_distance * sin(camera_yaw)
	var camera_z = focus_point.z + horizontal_distance * cos(camera_yaw)
	var camera_y = focus_point.y - vertical_distance

	orbit_camera.global_position = Vector3(camera_x, camera_y, camera_z)
	orbit_camera.look_at(focus_point, Vector3.UP)


func get_camera_focus_point() -> Vector3:
	if car_builder == null:
		return Vector3(0, car_hover_height + camera_focus_height_offset, 0)

	var local_center = get_bounds_center()
	var global_center = car_builder.to_global(local_center)

	global_center.y += camera_focus_height_offset

	return global_center






func build_smoke_streamlines():
	if smoke_root == null:
		return

	if car_builder == null:
		return

	for child in smoke_root.get_children():
		child.queue_free()

	streamlines.clear()

	recalculate_car_bounds()

	var center = get_bounds_center()
	var bmin = get_padded_bounds_min()
	var bmax = get_padded_bounds_max()

	var start_z = bmin.z - upstream_distance

	var min_x = center.x - car_bounds_local.size.x * 0.5 - lateral_margin
	var max_x = center.x + car_bounds_local.size.x * 0.5 + lateral_margin

	var min_y = bmin.y - vertical_margin_below
	var max_y = bmax.y + vertical_margin_above

	var local_tunnel_left = car_builder.to_local(Vector3(tunnel_min_x, 0.0, 0.0)).x
	var local_tunnel_right = car_builder.to_local(Vector3(tunnel_max_x, 0.0, 0.0)).x
	var local_tunnel_floor = car_builder.to_local(Vector3(0.0, tunnel_min_y, 0.0)).y
	var local_tunnel_ceiling = car_builder.to_local(Vector3(0.0, tunnel_max_y, 0.0)).y

	var local_min_x = min(local_tunnel_left, local_tunnel_right)
	var local_max_x = max(local_tunnel_left, local_tunnel_right)

	min_x = clamp(min_x, local_min_x + 0.20, local_max_x - 0.20)
	max_x = clamp(max_x, local_min_x + 0.20, local_max_x - 0.20)

	min_y = clamp(min_y, local_tunnel_floor + 0.20, local_tunnel_ceiling - 0.20)
	max_y = clamp(max_y, local_tunnel_floor + 0.20, local_tunnel_ceiling - 0.20)

	var column_denominator = max(stream_columns - 1, 1)
	var row_denominator = max(stream_rows - 1, 1)

	for row in range(stream_rows):
		for col in range(stream_columns):
			var tx = float(col) / float(column_denominator)
			var ty = float(row) / float(row_denominator)

			var start_x = lerp(min_x, max_x, tx)
			var start_y = lerp(min_y, max_y, ty)
			var start_local = Vector3(start_x, start_y, start_z)

			var side_sign = 1.0

			if start_x < center.x:
				side_sign = -1.0

			var points = PackedVector3Array()

			for i in range(points_per_stream):
				var local_point = start_local - Vector3(0.0, 0.0, stream_point_spacing * float(i))
				var world_point = car_builder.to_global(local_point)
				world_point = clamp_point_to_tunnel(world_point)
				points.append(world_point)

			var line_mesh = ImmediateMesh.new()

			var line = MeshInstance3D.new()
			line.name = "SmokeTrail"
			line.mesh = line_mesh
			line.material_override = create_stream_material()
			smoke_root.add_child(line)

			var stream = {
				"mesh": line_mesh,
				"mesh_instance": line,
				"points": points,
				"start_local": start_local,
				"side_sign": side_sign
			}

			streamlines.append(stream)
			redraw_streamline(stream)


func update_smoke_streamlines(delta):
	if car_builder == null:
		return

	if wind_speed_slider == null:
		return

	if streamlines.is_empty():
		return

	recalculate_car_bounds()

	for i in range(streamlines.size()):
		var stream: Dictionary = streamlines[i]
		var points: PackedVector3Array = stream["points"]

		if points.size() == 0:
			continue

		var head_world = points[0]
		var side_sign = float(stream["side_sign"])

		var velocity = sample_flow_velocity(head_world, side_sign)
		var new_head_world = head_world + velocity * delta

		new_head_world = clamp_point_to_tunnel(new_head_world)

		var new_head_local = car_builder.to_local(new_head_world)
		var bmin = get_padded_bounds_min()
		var bmax = get_padded_bounds_max()
		var center = get_bounds_center()

		if point_in_box(new_head_local, bmin, bmax):
			new_head_local = push_point_out_of_car(new_head_local, side_sign)
			new_head_world = car_builder.to_global(new_head_local)
			new_head_world = clamp_point_to_tunnel(new_head_world)

		if should_reset_stream(new_head_local, center, bmin, bmax):
			reset_streamline(stream)
			streamlines[i] = stream
			continue

		for p in range(points.size() - 1, 0, -1):
			points[p] = points[p - 1]

		points[0] = new_head_world

		stream["points"] = points
		redraw_streamline(stream)
		streamlines[i] = stream


func sample_flow_velocity(world_position: Vector3, side_sign: float) -> Vector3:
	var local_point = car_builder.to_local(world_position)

	var bmin = get_padded_bounds_min()
	var bmax = get_padded_bounds_max()
	var center = get_bounds_center()

	var local_flow = Vector3(0.0, 0.0, 1.0)

	var front_interaction_zone = (
		local_point.z > bmin.z - 0.15
		and local_point.z < bmin.z + 0.45
	)

	var body_interaction_zone = (
		local_point.z >= bmin.z
		and local_point.z <= bmax.z + 0.65
	)

	var in_car_width = (
		local_point.x > bmin.x - 0.18
		and local_point.x < bmax.x + 0.18
	)

	var in_car_height = (
		local_point.y > bmin.y - 0.18
		and local_point.y < bmax.y + 0.18
	)

	if front_interaction_zone and in_car_width and in_car_height:
		var x_offset = local_point.x - center.x
		var y_offset = local_point.y - center.y

		if abs(x_offset) < car_bounds_local.size.x * 0.38:
			local_flow.x += side_sign * 0.95
		if y_offset > car_bounds_local.size.y * 0.24:
			local_flow.y += 0.28
		elif y_offset < -car_bounds_local.size.y * 0.22:
			local_flow.y -= 0.22
		else:
			local_flow.y += 0.04

	if body_interaction_zone:
		if local_point.x < bmin.x:
			local_flow.x -= 0.10

		if local_point.x > bmax.x:
			local_flow.x += 0.10

		if local_point.y > bmax.y:
			local_flow.y += 0.04

		if local_point.y < bmin.y:
			local_flow.y -= 0.035

	if point_in_box(local_point, bmin, bmax):
		var x_offset_inside = local_point.x - center.x
		var inside_side = side_sign

		if x_offset_inside > 0.08:
			inside_side = 1.0
		elif x_offset_inside < -0.08:
			inside_side = -1.0

		local_flow.x += inside_side * 1.45
		local_flow.y += 0.04

	if local_point.z > bmax.z and local_point.z < bmax.z + 2.0:
		var t = Time.get_ticks_msec() * 0.001
		local_flow.x += sin(t * 2.2 + local_point.y * 2.8 + local_point.z) * 0.16
		local_flow.y += cos(t * 2.0 + local_point.x * 2.8 + local_point.z) * 0.07

	local_flow.x = clamp(local_flow.x, -0.95, 0.95)
	local_flow.y = clamp(local_flow.y, -0.26, 0.30)

	var visual_speed = wind_speed_slider.value / 4.7

	var world_flow = car_builder.global_transform.basis * local_flow.normalized()
	world_flow = apply_tunnel_boundary_steering(world_position, world_flow)

	return world_flow.normalized() * visual_speed


func push_point_out_of_car(local_point: Vector3, side_sign: float) -> Vector3:
	var bmin = get_padded_bounds_min()
	var bmax = get_padded_bounds_max()

	var center = get_bounds_center()
	var pushed = local_point

	var x_offset = local_point.x - center.x
	var side = side_sign

	if x_offset > 0.08:
		side = 1.0
	elif x_offset < -0.08:
		side = -1.0

	pushed.x += side * 0.16
	pushed.y += 0.02

	if point_in_box(pushed, bmin, bmax):
		if side > 0.0:
			pushed.x = bmax.x + 0.05
		else:
			pushed.x = bmin.x - 0.05

	return pushed


func should_reset_stream(local_point: Vector3, center: Vector3, bmin: Vector3, bmax: Vector3) -> bool:
	if local_point.z > bmax.z + downstream_distance:
		return true

	if local_point.z < bmin.z - upstream_distance - 1.0:
		return true

	if abs(local_point.x - center.x) > 8.0:
		return true

	if local_point.y > bmax.y + 5.0:
		return true

	if local_point.y < bmin.y - 5.0:
		return true

	return false


func reset_streamline(stream: Dictionary):
	var start_local: Vector3 = stream["start_local"]
	var points = PackedVector3Array()

	for i in range(points_per_stream):
		var local_point = start_local - Vector3(0.0, 0.0, stream_point_spacing * float(i))
		var world_point = car_builder.to_global(local_point)
		world_point = clamp_point_to_tunnel(world_point)
		points.append(world_point)

	stream["points"] = points
	redraw_streamline(stream)


func redraw_streamline(stream: Dictionary):
	var line_mesh: ImmediateMesh = stream["mesh"]
	var points: PackedVector3Array = stream["points"]

	line_mesh.clear_surfaces()
	line_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)

	for point_world in points:
		var local_to_car = car_builder.to_local(point_world)
		var color = get_flow_color(local_to_car)

		line_mesh.surface_set_color(color)
		line_mesh.surface_add_vertex(smoke_root.to_local(point_world))

	line_mesh.surface_end()


func get_flow_color(local_point: Vector3) -> Color:
	var bmin = get_padded_bounds_min()
	var bmax = get_padded_bounds_max()
	var center = get_bounds_center()

	var car_height = max(car_bounds_local.size.y, 0.1)

	
	
	if local_point.z < bmin.z - 0.05:
		return Color(0.15, 0.55, 1.0, 0.95)

	
	if point_in_box(local_point, bmin, bmax):
		return Color(1.0, 0.45, 0.08, 0.96)

	
	if local_point.z > bmax.z + 0.25:
		return Color(0.75, 0.35, 1.0, 0.92)

	
	
	

	var vertical_offset = local_point.y - center.y

	
	if vertical_offset > car_height * 0.28:
		return Color(0.20, 1.0, 0.38, 0.92)

	
	if vertical_offset < -car_height * 0.24:
		return Color(1.0, 0.16, 0.12, 0.92)

	
	if local_point.x < bmin.x or local_point.x > bmax.x:
		return Color(1.0, 0.88, 0.18, 0.88)

	
	return Color(0.82, 0.90, 1.0, 0.82)

func create_stream_material() -> StandardMaterial3D:
	var material = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true
	material.emission_energy_multiplier = 0.8
	return material






func build_ui():
	canvas_layer = CanvasLayer.new()
	canvas_layer.name = "WindTunnelCanvas"
	add_child(canvas_layer)

	var panel = PanelContainer.new()
	panel.name = "WindTunnelPanel"
	canvas_layer.add_child(panel)

	panel.anchor_left = 1.0
	panel.anchor_top = 0.0
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -470
	panel.offset_top = 20
	panel.offset_right = -20
	panel.offset_bottom = -20
	panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.025, 0.035, 0.94)
	style.border_color = Color(0.85, 0.90, 1.0, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_top = 16
	style.content_margin_right = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)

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
	title.text = "SIMULATED WIND TUNNEL"
	vbox.add_child(title)
	make_label(title, 24, true)

	status_label = Label.new()
	status_label.text = "Ready."
	vbox.add_child(status_label)
	make_label(status_label, 15, false)

	var controls_label = Label.new()
	controls_label.text = (
		"Camera: Right-click + drag to orbit | Mouse wheel zoom | R reset | Esc release mouse"
	)
	vbox.add_child(controls_label)
	make_label(controls_label, 14, false)

	wind_speed_label = Label.new()
	vbox.add_child(wind_speed_label)
	make_label(wind_speed_label, 18, false)

	wind_speed_slider = HSlider.new()
	vbox.add_child(wind_speed_slider)
	wind_speed_slider.min_value = 15.0
	wind_speed_slider.max_value = 90.0
	wind_speed_slider.step = 1.0
	wind_speed_slider.value = GameState.saved_wind_speed
	wind_speed_slider.custom_minimum_size = Vector2(390, 28)
	wind_speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wind_speed_slider.value_changed.connect(_on_wind_speed_changed)

	var button_row = HBoxContainer.new()
	vbox.add_child(button_row)
	button_row.add_theme_constant_override("separation", 10)

	run_button = Button.new()
	run_button.text = "Run Test"
	button_row.add_child(run_button)
	run_button.custom_minimum_size = Vector2(115, 40)
	run_button.pressed.connect(_on_run_test_pressed)

	save_button = Button.new()
	save_button.text = "Save Result"
	button_row.add_child(save_button)
	save_button.custom_minimum_size = Vector2(120, 40)
	save_button.disabled = true
	save_button.pressed.connect(_on_save_result_pressed)

	back_button = Button.new()
	back_button.text = "Back to Garage"
	button_row.add_child(back_button)
	back_button.custom_minimum_size = Vector2(140, 40)
	back_button.pressed.connect(_on_back_pressed)

	var color_key = Label.new()
	color_key.text = (
		"Flow colors:\n"
		+ "Blue = clean inlet | Green = over-car | Red = under-car | Yellow = side flow\n"
		+ "Orange = blocked/through body | Purple = wake"
	)
	vbox.add_child(color_key)
	make_label(color_key, 14, false)

	var separator = HSeparator.new()
	vbox.add_child(separator)

	var scroll = ScrollContainer.new()
	vbox.add_child(scroll)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO

	result_label = Label.new()
	scroll.add_child(result_label)
	result_label.custom_minimum_size = Vector2(390, 0)
	result_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	make_label(result_label, 17, false)


func _on_wind_speed_changed(_value):
	update_wind_speed_label()

	if has_run_test:
		current_result = calculate_wind_tunnel_result()
		update_result_display(current_result)


func _on_run_test_pressed():
	current_result = calculate_wind_tunnel_result()
	has_run_test = true
	save_button.disabled = false

	update_result_display(current_result)
	status_label.text = "Test complete. Review coefficients, then save result."


func _on_save_result_pressed():
	if current_result == null:
		status_label.text = "Run a test before saving."
		return

	if GameState.has_method("save_aero_geometry"):
		GameState.save_aero_geometry(
			GameState.saved_front_wing_width,
			GameState.saved_front_wing_chord,
			GameState.saved_front_wing_angle,
			GameState.saved_rear_wing_width,
			GameState.saved_rear_wing_chord,
			GameState.saved_rear_wing_angle,
			wind_speed_slider.value
		)

	GameState.save_wind_tunnel_result(current_result)

	if car_design != null:
		car_design.apply_wind_tunnel_result(current_result)

	status_label.text = "Wind tunnel result saved. Race physics will use this aero result."


func _on_back_pressed():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://scenes/garage/garage.tscn")



	if status_label != null:
		status_label.text = "Could not find return scene path."





func calculate_wind_tunnel_result() -> WindTunnelResult:
	var result = WindTunnelResult.new()

	var frontal_area := 1.85
	var cd := 0.32
	var c_downforce := 0.85
	var suspension_aero_multiplier := 1.0

	if car_design == null:
		car_design = GameState.get_selected_car()

	if car_design != null:
		if car_design.body != null:
			if car_design.body.has_method("get_frontal_area"):
				frontal_area = car_design.body.get_frontal_area()

			if car_design.body.has_method("get_drag_coefficient"):
				cd = car_design.body.get_drag_coefficient()

		if car_design.aero != null:
			if car_design.aero.has_method("get_extra_drag_coefficient"):
				cd += car_design.aero.get_extra_drag_coefficient()
			else:
				cd += calculate_wing_drag_estimate()

			if car_design.aero.has_method("get_downforce_coefficient"):
				c_downforce = car_design.aero.get_downforce_coefficient()
			else:
				c_downforce = calculate_wing_downforce_estimate()

		if car_design.suspension != null:
			if car_design.suspension.has_method("get_aero_efficiency_multiplier"):
				suspension_aero_multiplier = car_design.suspension.get_aero_efficiency_multiplier()

	c_downforce *= suspension_aero_multiplier

	var cda_m2 = cd * frontal_area
	var cla_m2 = c_downforce * frontal_area

	var front_balance = calculate_front_aero_balance()
	var aero_efficiency = cla_m2 / max(cda_m2, 0.001)

	result.cd = cd
	result.c_downforce = c_downforce
	result.cda_m2 = cda_m2
	result.cla_m2 = cla_m2
	result.front_aero_balance_percent = front_balance
	result.aero_efficiency = aero_efficiency

	return result


func calculate_wing_drag_estimate() -> float:
	var front_drag = GameState.saved_front_wing_width * GameState.saved_front_wing_chord * abs(GameState.saved_front_wing_angle) * 0.003
	var rear_drag = GameState.saved_rear_wing_width * GameState.saved_rear_wing_chord * abs(GameState.saved_rear_wing_angle) * 0.003

	return clamp(front_drag + rear_drag, 0.02, 0.35)


func calculate_wing_downforce_estimate() -> float:
	var front_downforce = GameState.saved_front_wing_width * GameState.saved_front_wing_chord * max(GameState.saved_front_wing_angle, 0.0) * 0.045
	var rear_downforce = GameState.saved_rear_wing_width * GameState.saved_rear_wing_chord * max(GameState.saved_rear_wing_angle, 0.0) * 0.045

	return clamp(front_downforce + rear_downforce, 0.15, 3.5)


func calculate_front_aero_balance() -> float:
	var front_score = (
		GameState.saved_front_wing_width
		* GameState.saved_front_wing_chord
		* max(0.1, 1.0 + GameState.saved_front_wing_angle / 18.0)
	)

	var rear_score = (
		GameState.saved_rear_wing_width
		* GameState.saved_rear_wing_chord
		* max(0.1, 1.0 + GameState.saved_rear_wing_angle / 18.0)
	)

	var total = front_score + rear_score

	if total <= 0.0:
		return 50.0

	return clamp((front_score / total) * 100.0, 25.0, 75.0)


func update_result_display(result):
	if result_label == null:
		return

	if result == null:
		result_label.text = (
			"WIND TUNNEL RESULT\n"
			+ "-------------------------\n"
			+ "No test run yet.\n\n"
			+ "This scene calculates:\n"
			+ "- Drag coefficient\n"
			+ "- Downforce coefficient\n"
			+ "- CdA\n"
			+ "- ClA\n"
			+ "- Front aero balance\n"
			+ "- Aero efficiency\n"
			+ "- Drag force\n"
			+ "- Downforce force\n\n"
			+ "The smoke trails are CFD-inspired visualization, not full CFD."
		)
		return

	var wind_speed = wind_speed_slider.value
	var air_density = 1.225

	var drag_force = 0.5 * air_density * wind_speed * wind_speed * result.cda_m2
	var downforce_force = 0.5 * air_density * wind_speed * wind_speed * result.cla_m2

	result_label.text = (
		"WIND TUNNEL RESULT\n"
		+ "-------------------------\n"
		+ "Wind Speed: " + str(snapped(wind_speed, 0.1)) + " m/s\n\n"

		+ "COEFFICIENTS\n"
		+ "-------------------------\n"
		+ "Cd: " + str(snapped(result.cd, 0.001)) + "\n"
		+ "C_downforce: " + str(snapped(result.c_downforce, 0.001)) + "\n"
		+ "CdA: " + str(snapped(result.cda_m2, 0.001)) + " m²\n"
		+ "ClA: " + str(snapped(result.cla_m2, 0.001)) + " m²\n"
		+ "Front Aero Balance: " + str(snapped(result.front_aero_balance_percent, 0.1)) + "%\n"
		+ "Aero Efficiency: " + str(snapped(result.aero_efficiency, 0.01)) + "\n\n"

		+ "FORCES AT CURRENT WIND SPEED\n"
		+ "-------------------------\n"
		+ "Drag Force: " + str(snapped(drag_force, 1.0)) + " N\n"
		+ "Downforce: " + str(snapped(downforce_force, 1.0)) + " N\n\n"

		+ "FLOW VISUALIZATION\n"
		+ "-------------------------\n"
		+ "Blue: clean inlet flow\n"
		+ "Green: over-body flow\n"
		+ "Red: underbody flow\n"
		+ "Yellow: side flow\n"
		+ "Orange: blocked/through-body flow\n"
		+ "Purple: wake flow"
	)


func update_wind_speed_label():
	if wind_speed_label == null or wind_speed_slider == null:
		return

	wind_speed_label.text = "Wind Speed: " + str(snapped(wind_speed_slider.value, 0.1)) + " m/s"






func recalculate_car_bounds():
	if car_builder == null:
		car_bounds_local = AABB(Vector3(-1.0, 0.0, -2.0), Vector3(2.0, 1.0, 4.0))
		return

	var source_node = generated_car

	if source_node == null:
		source_node = car_builder

	var mesh_nodes: Array = []
	collect_mesh_instances(source_node, mesh_nodes)

	if mesh_nodes.is_empty():
		car_bounds_local = AABB(Vector3(-1.0, 0.0, -2.0), Vector3(2.0, 1.0, 4.0))
		return

	var min_v = Vector3(999999.0, 999999.0, 999999.0)
	var max_v = Vector3(-999999.0, -999999.0, -999999.0)

	for mesh_instance in mesh_nodes:
		var aabb: AABB = mesh_instance.get_aabb()
		var corners = get_aabb_corners(aabb)

		for corner in corners:
			var global_corner = mesh_instance.to_global(corner)
			var local_to_car = car_builder.to_local(global_corner)

			min_v.x = min(min_v.x, local_to_car.x)
			min_v.y = min(min_v.y, local_to_car.y)
			min_v.z = min(min_v.z, local_to_car.z)

			max_v.x = max(max_v.x, local_to_car.x)
			max_v.y = max(max_v.y, local_to_car.y)
			max_v.z = max(max_v.z, local_to_car.z)

	car_bounds_local = AABB(min_v, max_v - min_v)


func collect_mesh_instances(node: Node, out: Array):
	if node == null:
		return

	for child in node.get_children():
		if child is MeshInstance3D and child.mesh != null:
			out.append(child)

		collect_mesh_instances(child, out)


func get_aabb_corners(aabb: AABB) -> Array:
	var p = aabb.position
	var s = aabb.size

	return [
		p,
		p + Vector3(s.x, 0.0, 0.0),
		p + Vector3(0.0, s.y, 0.0),
		p + Vector3(0.0, 0.0, s.z),
		p + Vector3(s.x, s.y, 0.0),
		p + Vector3(s.x, 0.0, s.z),
		p + Vector3(0.0, s.y, s.z),
		p + s
	]


func get_bounds_center() -> Vector3:
	return car_bounds_local.position + car_bounds_local.size * 0.5


func get_padded_bounds_min() -> Vector3:
	return car_bounds_local.position - bounds_padding


func get_padded_bounds_max() -> Vector3:
	return car_bounds_local.position + car_bounds_local.size + bounds_padding


func point_in_box(point: Vector3, bmin: Vector3, bmax: Vector3) -> bool:
	return (
		point.x >= bmin.x and point.x <= bmax.x
		and point.y >= bmin.y and point.y <= bmax.y
		and point.z >= bmin.z and point.z <= bmax.z
	)


func clamp_point_to_tunnel(point: Vector3) -> Vector3:
	point.x = clamp(point.x, tunnel_min_x, tunnel_max_x)
	point.y = clamp(point.y, tunnel_min_y, tunnel_max_y)
	point.z = clamp(point.z, tunnel_min_z, tunnel_max_z)

	return point


func apply_tunnel_boundary_steering(world_position: Vector3, world_flow: Vector3) -> Vector3:
	var margin = 0.28

	if world_position.y > tunnel_max_y - margin and world_flow.y > 0.0:
		world_flow.y = 0.0

	if world_position.y < tunnel_min_y + margin and world_flow.y < 0.0:
		world_flow.y = 0.0

	if world_position.x < tunnel_min_x + margin and world_flow.x < 0.0:
		world_flow.x = 0.0

	if world_position.x > tunnel_max_x - margin and world_flow.x > 0.0:
		world_flow.x = 0.0

	if world_flow.length() < 0.01:
		if car_builder != null:
			return (car_builder.global_transform.basis * Vector3(0.0, 0.0, 1.0)).normalized()

		return Vector3(0.0, 0.0, 1.0)

	return world_flow.normalized()






func create_box(parent: Node, part_name: String, box_size: Vector3, box_position: Vector3, color: Color) -> MeshInstance3D:
	var part = MeshInstance3D.new()
	part.name = part_name

	var mesh = BoxMesh.new()
	mesh.size = box_size
	part.mesh = mesh

	part.position = box_position

	var mat = StandardMaterial3D.new()
	mat.albedo_color = color

	if color.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	part.material_override = mat

	parent.add_child(part)
	return part


func make_label(label: Label, font_size: int, is_header: bool):
	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	if is_header:
		label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	else:
		label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 1.0))
