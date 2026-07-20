extends Node3D

@onready var generated_car = $GeneratedCar

var wheelbase := 4.6
var front_axle_offset := 0.5
var front_track := 2.1
var rear_track := 2.0

var ride_height := 0.18
var ride_height_mm := 120.0

var tire_radius := 0.36
var tire_width := 0.28

var body_width := 1.05
var body_height := 0.38
var body_length := 2.0

var nose_length := 1.65
var nose_rear_width := 0.65
var nose_tip_width := 0.22
var nose_height := 0.28

var cockpit_width := 0.55
var cockpit_length := 0.85
var cockpit_height := 0.38

var sidepod_width := 0.38
var sidepod_length := 1.25
var sidepod_height := 0.34

var engine_cover_width := 0.85
var engine_cover_length := 1.25
var engine_cover_height := 0.45

var front_wing_width := 2.15
var front_wing_chord := 0.38
var front_wing_height := 0.06
var front_wing_angle_deg := 6.0

var rear_wing_width := 1.85
var rear_wing_chord := 0.34
var rear_wing_height := 0.07
var rear_wing_angle_deg := 8.0

var front_axle_z: float
var rear_axle_z: float
var body_center_z: float
var body_front_z: float
var body_rear_z: float
var nose_rear_z: float
var nose_tip_z: float
var cockpit_center_z: float
var engine_cover_center_z: float
var front_wing_z: float
var rear_wing_z: float

var exploded := false
var original_part_positions := {}


func _ready():
	if GameState.has_saved_tire_setup:
		tire_width = get_visual_tire_width_from_mm(GameState.saved_tire_width_mm)

	if GameState.has_saved_suspension_setup:
		ride_height_mm = GameState.saved_ride_height_mm
		ride_height = get_visual_ride_height_from_mm(GameState.saved_ride_height_mm)

	build_car()


func build_car():
	clear_generated_car()
	update_reference_points()

	build_body_shell()
	build_nose()
	build_wheels()
	build_cockpit()
	build_sidepods()
	build_engine_cover()
	build_front_wing()
	build_rear_wing()
	build_suspension_arms()

	store_original_part_positions()


func update_front_wing(width: float, chord: float, angle_deg: float):
	front_wing_width = width
	front_wing_chord = chord
	front_wing_angle_deg = angle_deg
	build_car()


func update_rear_wing(width: float, chord: float, angle_deg: float):
	rear_wing_width = width
	rear_wing_chord = chord
	rear_wing_angle_deg = angle_deg
	build_car()


func update_aero_wings(
	front_width: float,
	front_chord: float,
	front_angle_deg: float,
	rear_width: float,
	rear_chord: float,
	rear_angle_deg: float
):
	front_wing_width = front_width
	front_wing_chord = front_chord
	front_wing_angle_deg = front_angle_deg

	rear_wing_width = rear_width
	rear_wing_chord = rear_chord
	rear_wing_angle_deg = rear_angle_deg

	build_car()


func update_tire_width_from_mm(width_mm: float):
	tire_width = get_visual_tire_width_from_mm(width_mm)
	build_car()


func update_tire_width(width_mm: float):
	update_tire_width_from_mm(width_mm)


func update_tires_visual(width_mm: float):
	update_tire_width_from_mm(width_mm)


func get_visual_tire_width_from_mm(width_mm: float) -> float:
	var clamped_width = clamp(width_mm, 205.0, 335.0)
	var normalized = inverse_lerp(205.0, 335.0, clamped_width)


	return lerp(0.22, 0.42, normalized)


func update_ride_height_from_mm(new_ride_height_mm: float):
	ride_height_mm = clamp(new_ride_height_mm, 80.0, 160.0)
	ride_height = get_visual_ride_height_from_mm(ride_height_mm)
	build_car()


func update_suspension_visuals(new_ride_height_mm: float):
	update_ride_height_from_mm(new_ride_height_mm)


func get_visual_ride_height_from_mm(new_ride_height_mm: float) -> float:
	var clamped_height = clamp(new_ride_height_mm, 80.0, 160.0)
	var normalized = inverse_lerp(80.0, 160.0, clamped_height)


	return lerp(0.08, 0.28, normalized)


func update_reference_points():
	front_axle_z = -wheelbase / 2.0 + front_axle_offset
	rear_axle_z = wheelbase / 2.0

	body_center_z = 0.35
	body_front_z = body_center_z - body_length / 2.0
	body_rear_z = body_center_z + body_length / 2.0

	nose_rear_z = body_front_z
	nose_tip_z = nose_rear_z - nose_length

	cockpit_center_z = -0.15
	engine_cover_center_z = body_rear_z + engine_cover_length / 2.0 - 0.15

	front_wing_z = nose_tip_z - 0.35
	rear_wing_z = rear_axle_z + 0.55


func clear_generated_car():
	for child in generated_car.get_children():
		child.queue_free()


func build_body_shell():
	create_box_part(
		"BodyShell",
		Vector3(body_width, body_height, body_length),
		Vector3(0, ride_height + 0.32, body_center_z)
	)

	create_box_part(
		"RearBodyConnector",
		Vector3(0.72, 0.26, 0.55),
		Vector3(0, ride_height + 0.36, body_rear_z + 0.25)
	)


func build_nose():
	var nose = MeshInstance3D.new()
	nose.name = "Nose"
	nose.mesh = create_tapered_box_mesh(
		nose_rear_width,
		nose_tip_width,
		nose_height,
		nose_length
	)
	nose.position = Vector3(
		0,
		ride_height + 0.27,
		(nose_rear_z + nose_tip_z) / 2.0
	)
	generated_car.add_child(nose)


func build_wheels():
	create_wheel("FLWheel", Vector3(-front_track / 2.0, tire_radius, front_axle_z))
	create_wheel("FRWheel", Vector3(front_track / 2.0, tire_radius, front_axle_z))
	create_wheel("RLWheel", Vector3(-rear_track / 2.0, tire_radius, rear_axle_z))
	create_wheel("RRWheel", Vector3(rear_track / 2.0, tire_radius, rear_axle_z))


func build_cockpit():
	create_box_part(
		"CockpitOpening",
		Vector3(cockpit_width, cockpit_height, cockpit_length),
		Vector3(0, ride_height + 0.55, cockpit_center_z)
	)


func build_sidepods():
	create_box_part(
		"LeftSidepod",
		Vector3(sidepod_width, sidepod_height, sidepod_length),
		Vector3(-0.72, ride_height + 0.33, 0.15)
	)

	create_box_part(
		"RightSidepod",
		Vector3(sidepod_width, sidepod_height, sidepod_length),
		Vector3(0.72, ride_height + 0.33, 0.15)
	)


func build_engine_cover():
	var cover = MeshInstance3D.new()
	cover.name = "EngineCover"
	cover.mesh = create_tapered_box_mesh(
		engine_cover_width,
		0.55,
		engine_cover_height,
		engine_cover_length
	)
	cover.position = Vector3(0, ride_height + 0.55, engine_cover_center_z)
	generated_car.add_child(cover)


func build_front_wing():
	var front_main = create_box_part(
		"FrontWingMain",
		Vector3(front_wing_width, front_wing_height, front_wing_chord),
		Vector3(0, ride_height + 0.08, front_wing_z)
	)
	front_main.rotation_degrees.x = front_wing_angle_deg

	var front_upper = create_box_part(
		"FrontWingUpper",
		Vector3(front_wing_width * 0.78, front_wing_height * 0.75, front_wing_chord * 0.55),
		Vector3(0, ride_height + 0.22, front_wing_z + 0.07)
	)
	front_upper.rotation_degrees.x = front_wing_angle_deg

	var left_endplate = create_box_part(
		"FrontWingLeftEndplate",
		Vector3(0.08, 0.42, front_wing_chord * 1.15),
		Vector3(-front_wing_width / 2.0, ride_height + 0.20, front_wing_z)
	)
	left_endplate.rotation_degrees.x = front_wing_angle_deg * 0.35

	var right_endplate = create_box_part(
		"FrontWingRightEndplate",
		Vector3(0.08, 0.42, front_wing_chord * 1.15),
		Vector3(front_wing_width / 2.0, ride_height + 0.20, front_wing_z)
	)
	right_endplate.rotation_degrees.x = front_wing_angle_deg * 0.35

	create_box_part(
		"NoseToFrontWingConnector",
		Vector3(0.20, 0.12, abs(nose_tip_z - front_wing_z)),
		Vector3(0, ride_height + 0.15, (nose_tip_z + front_wing_z) / 2.0)
	)

	create_box_part(
		"FrontWingLeftSupport",
		Vector3(0.06, 0.08, abs(nose_tip_z - front_wing_z) * 0.85),
		Vector3(-0.22, ride_height + 0.16, (nose_tip_z + front_wing_z) / 2.0)
	)

	create_box_part(
		"FrontWingRightSupport",
		Vector3(0.06, 0.08, abs(nose_tip_z - front_wing_z) * 0.85),
		Vector3(0.22, ride_height + 0.16, (nose_tip_z + front_wing_z) / 2.0)
	)

	create_box_part(
		"FrontWingSupportCrossbar",
		Vector3(0.52, 0.06, 0.08),
		Vector3(0, ride_height + 0.16, nose_tip_z)
	)


func build_rear_wing():
	var connector_center_z = (body_rear_z + rear_wing_z) / 2.0
	var connector_length = abs(rear_wing_z - body_rear_z)

	var rear_main = create_box_part(
		"RearWingMain",
		Vector3(rear_wing_width, rear_wing_height, rear_wing_chord),
		Vector3(0, ride_height + 1.05, rear_wing_z)
	)
	rear_main.rotation_degrees.x = rear_wing_angle_deg

	var rear_upper = create_box_part(
		"RearWingUpper",
		Vector3(rear_wing_width * 0.82, rear_wing_height * 0.8, rear_wing_chord * 0.6),
		Vector3(0, ride_height + 1.25, rear_wing_z - 0.07)
	)
	rear_upper.rotation_degrees.x = rear_wing_angle_deg

	create_box_part(
		"RearWingLeftEndplate",
		Vector3(0.08, 0.58, rear_wing_chord * 1.25),
		Vector3(-rear_wing_width / 2.0, ride_height + 1.15, rear_wing_z)
	)

	create_box_part(
		"RearWingRightEndplate",
		Vector3(0.08, 0.58, rear_wing_chord * 1.25),
		Vector3(rear_wing_width / 2.0, ride_height + 1.15, rear_wing_z)
	)

	create_box_part(
		"RearWingMountBeam",
		Vector3(0.18, 0.18, connector_length),
		Vector3(0, ride_height + 0.48, connector_center_z)
	)

	create_box_part(
		"RearWingLeftSupport",
		Vector3(0.06, 0.95, 0.06),
		Vector3(-0.38, ride_height + 0.62, rear_wing_z - 0.08)
	)

	create_box_part(
		"RearWingRightSupport",
		Vector3(0.06, 0.95, 0.06),
		Vector3(0.38, ride_height + 0.62, rear_wing_z - 0.08)
	)


func build_suspension_arms():
	create_box_part("FLUpperArm", Vector3(0.9, 0.04, 0.05), Vector3(-front_track * 0.28, tire_radius + 0.14, front_axle_z))
	create_box_part("FLLowerArm", Vector3(0.9, 0.04, 0.05), Vector3(-front_track * 0.28, tire_radius - 0.08, front_axle_z + 0.12))

	create_box_part("FRUpperArm", Vector3(0.9, 0.04, 0.05), Vector3(front_track * 0.28, tire_radius + 0.14, front_axle_z))
	create_box_part("FRLowerArm", Vector3(0.9, 0.04, 0.05), Vector3(front_track * 0.28, tire_radius - 0.08, front_axle_z + 0.12))

	create_box_part("RLUpperArm", Vector3(0.85, 0.04, 0.05), Vector3(-rear_track * 0.28, tire_radius + 0.14, rear_axle_z))
	create_box_part("RLLowerArm", Vector3(0.85, 0.04, 0.05), Vector3(-rear_track * 0.28, tire_radius - 0.08, rear_axle_z - 0.12))

	create_box_part("RRUpperArm", Vector3(0.85, 0.04, 0.05), Vector3(rear_track * 0.28, tire_radius + 0.14, rear_axle_z))
	create_box_part("RRLowerArm", Vector3(0.85, 0.04, 0.05), Vector3(rear_track * 0.28, tire_radius - 0.08, rear_axle_z - 0.12))


func create_wheel(wheel_name: String, wheel_position: Vector3):
	var wheel = MeshInstance3D.new()
	wheel.name = wheel_name

	var mesh = CylinderMesh.new()
	mesh.top_radius = tire_radius
	mesh.bottom_radius = tire_radius
	mesh.height = tire_width
	mesh.radial_segments = 32

	wheel.mesh = mesh
	wheel.position = wheel_position
	wheel.rotation_degrees.z = 90

	generated_car.add_child(wheel)


func create_box_part(part_name: String, size: Vector3, part_position: Vector3) -> MeshInstance3D:
	var part = MeshInstance3D.new()
	part.name = part_name
	part.mesh = create_box_mesh(size)
	part.position = part_position
	generated_car.add_child(part)
	return part


func create_box_mesh(size: Vector3) -> BoxMesh:
	var mesh = BoxMesh.new()
	mesh.size = size
	return mesh


func create_tapered_box_mesh(rear_width: float, front_width: float, height: float, length: float) -> ArrayMesh:
	var half_rear = rear_width / 2.0
	var half_front = front_width / 2.0
	var half_h = height / 2.0
	var half_l = length / 2.0

	var vertices = PackedVector3Array([
		Vector3(-half_front, -half_h, -half_l),
		Vector3(half_front, -half_h, -half_l),
		Vector3(half_front, half_h, -half_l),
		Vector3(-half_front, half_h, -half_l),

		Vector3(-half_rear, -half_h, half_l),
		Vector3(half_rear, -half_h, half_l),
		Vector3(half_rear, half_h, half_l),
		Vector3(-half_rear, half_h, half_l)
	])

	var indices = PackedInt32Array([
		0, 1, 2, 0, 2, 3,
		4, 6, 5, 4, 7, 6,
		0, 4, 5, 0, 5, 1,
		3, 2, 6, 3, 6, 7,
		1, 5, 6, 1, 6, 2,
		0, 3, 7, 0, 7, 4
	])

	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices

	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func update_track_widths(front_width: float, rear_width: float):
	front_track = front_width
	rear_track = rear_width
	build_car()


func store_original_part_positions():
	original_part_positions.clear()

	for child in generated_car.get_children():
		if child is Node3D:
			original_part_positions[child.name] = child.position


func toggle_exploded_view():
	exploded = not exploded

	if exploded:
		explode_car()
	else:
		assemble_car()


func toggle_explode():
	toggle_exploded_view()


func explode_car():
	for child in generated_car.get_children():
		if not child is Node3D:
			continue

		var direction = child.position

		if direction.length() < 0.1:
			direction = Vector3(0, 1, 0)

		direction = direction.normalized()

		var explode_distance = 0.85

		if child.name.contains("Wheel"):
			explode_distance = 1.15
		elif child.name.contains("Wing"):
			explode_distance = 1.0
		elif child.name.contains("Sidepod"):
			explode_distance = 0.95
		elif child.name.contains("Suspension") or child.name.contains("Arm"):
			explode_distance = 1.05

		var target_position = original_part_positions.get(child.name, child.position) + direction * explode_distance

		var tween = create_tween()
		tween.tween_property(child, "position", target_position, 0.45)


func assemble_car():
	for child in generated_car.get_children():
		if not child is Node3D:
			continue

		if not original_part_positions.has(child.name):
			continue

		var tween = create_tween()
		tween.tween_property(child, "position", original_part_positions[child.name], 0.45)
