extends Node3D

@export var rotation_speed := 0.01
@export var zoom_speed := 0.6
@export var min_zoom := 4.5
@export var max_zoom := 12.0

@onready var camera = $Camera3D

var rotating := false
var focused_mode := false

var orbit_target := Vector3.ZERO
var orbit_distance := 7.0
var orbit_yaw := deg_to_rad(45)
var orbit_pitch := deg_to_rad(35)

var default_target := Vector3.ZERO
var default_distance := 7.0
var default_yaw := deg_to_rad(45)
var default_pitch := deg_to_rad(35)


func _ready():
	default_target = global_position
	default_distance = camera.global_position.distance_to(default_target)

	var offset = camera.global_position - default_target
	default_yaw = atan2(offset.x, offset.z)
	default_pitch = asin(offset.normalized().y)

	orbit_target = default_target
	orbit_distance = default_distance
	orbit_yaw = default_yaw
	orbit_pitch = clampf(default_pitch, deg_to_rad(18), deg_to_rad(65))

	update_orbit_camera()


func _unhandled_input(event):
	if is_mouse_over_ui():
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			rotating = false
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			rotating = event.pressed

		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			orbit_distance = maxf(orbit_distance - zoom_speed, min_zoom)
			update_orbit_camera()

		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			orbit_distance = minf(orbit_distance + zoom_speed, max_zoom)
			update_orbit_camera()

	if event is InputEventMouseMotion and rotating:
		orbit_yaw -= event.relative.x * rotation_speed
		orbit_pitch -= event.relative.y * rotation_speed
		orbit_pitch = clampf(orbit_pitch, deg_to_rad(18), deg_to_rad(65))
		update_orbit_camera()


func is_mouse_over_ui() -> bool:
	return get_viewport().gui_get_hovered_control() != null


func focus_on_position(target_position: Vector3, view_offset: Vector3):
	focused_mode = true
	orbit_target = target_position
	orbit_distance = view_offset.length() * 1.15

	var flat_offset = Vector3(view_offset.x, 0, view_offset.z)

	if flat_offset.length() > 0.01:
		orbit_yaw = atan2(flat_offset.x, flat_offset.z)

	orbit_pitch = asin(view_offset.normalized().y)
	orbit_pitch = clampf(orbit_pitch, deg_to_rad(18), deg_to_rad(65))

	var target_camera_position = get_orbit_camera_position()

	var tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(camera, "global_position", target_camera_position, 0.8)
	tween.tween_method(
		func(_value):
			camera.look_at(orbit_target, Vector3.UP)
			camera.rotation.z = 0.0,
		0.0,
		1.0,
		0.8
	)


func get_orbit_camera_position() -> Vector3:
	var offset = Vector3(
		cos(orbit_pitch) * sin(orbit_yaw),
		sin(orbit_pitch),
		cos(orbit_pitch) * cos(orbit_yaw)
	) * orbit_distance

	return orbit_target + offset


func update_orbit_camera():
	camera.global_position = get_orbit_camera_position()
	camera.look_at(orbit_target, Vector3.UP)
	camera.rotation.z = 0.0


func reset_camera():
	focused_mode = false

	orbit_target = default_target
	orbit_distance = default_distance
	orbit_yaw = default_yaw
	orbit_pitch = clampf(default_pitch, deg_to_rad(18), deg_to_rad(65))

	var tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(camera, "global_position", get_orbit_camera_position(), 0.7)
	tween.tween_method(
		func(_value):
			camera.look_at(orbit_target, Vector3.UP)
			camera.rotation.z = 0.0,
		0.0,
		1.0,
		0.7
	)


func is_focused() -> bool:
	return focused_mode
