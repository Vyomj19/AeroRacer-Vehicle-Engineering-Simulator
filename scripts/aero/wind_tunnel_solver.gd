class_name WindTunnelSolver
extends RefCounted

const G := 9.81
const DEFAULT_AIR_DENSITY := 1.225
const DEFAULT_AIR_VISCOSITY := 0.0000181
const DEFAULT_SPEED_OF_SOUND := 343.0

const WING_LIFT_SLOPE_2D := TAU
const DEFAULT_OSWALD_EFFICIENCY := 0.82


static func run_test(params: Dictionary) -> WindTunnelResult:
	var result := WindTunnelResult.new()

	var wind_speed: float = params.get("wind_speed_mps", 40.0)
	var rho: float = params.get("air_density_kg_m3", DEFAULT_AIR_DENSITY)
	var mu: float = params.get("air_viscosity_pa_s", DEFAULT_AIR_VISCOSITY)
	var speed_of_sound: float = params.get("speed_of_sound_mps", DEFAULT_SPEED_OF_SOUND)

	var reference_area: float = params.get("reference_area_m2", 1.35)
	var car_length: float = params.get("car_length_m", 4.8)

	var body_cd: float = params.get("body_cd", 0.62)
	var floor_downforce_coefficient: float = params.get("floor_downforce_coefficient", 0.85)

	var front_wing_width: float = params.get("front_wing_width_m", 2.15)
	var front_wing_chord: float = params.get("front_wing_chord_m", 0.38)
	var front_wing_angle_deg: float = params.get("front_wing_angle_deg", 6.0)

	var rear_wing_width: float = params.get("rear_wing_width_m", 1.85)
	var rear_wing_chord: float = params.get("rear_wing_chord_m", 0.34)
	var rear_wing_angle_deg: float = params.get("rear_wing_angle_deg", 8.0)

	var q := 0.5 * rho * wind_speed * wind_speed

	var front_wing := calculate_wing_aero(
		front_wing_width,
		front_wing_chord,
		front_wing_angle_deg
	)

	var rear_wing := calculate_wing_aero(
		rear_wing_width,
		rear_wing_chord,
		rear_wing_angle_deg
	)

	var front_wing_area: float = front_wing_width * front_wing_chord
	var rear_wing_area: float = rear_wing_width * rear_wing_chord

	var body_drag: float = q * body_cd * reference_area

	var front_wing_downforce: float = q * front_wing["cl"] * front_wing_area
	var rear_wing_downforce: float = q * rear_wing["cl"] * rear_wing_area

	var front_wing_drag: float = q * front_wing["cd"] * front_wing_area
	var rear_wing_drag: float = q * rear_wing["cd"] * rear_wing_area

	var floor_downforce: float = q * floor_downforce_coefficient * reference_area

	var floor_front_share := 0.45
	var floor_rear_share := 0.55

	var front_downforce: float = front_wing_downforce + floor_downforce * floor_front_share
	var rear_downforce: float = rear_wing_downforce + floor_downforce * floor_rear_share

	var total_downforce: float = front_downforce + rear_downforce
	var total_drag: float = body_drag + front_wing_drag + rear_wing_drag

	var cd: float = safe_divide(total_drag, q * reference_area)
	var c_downforce: float = safe_divide(total_downforce, q * reference_area)

	var cda: float = safe_divide(total_drag, q)
	var cla: float = safe_divide(total_downforce, q)

	var aero_efficiency: float = safe_divide(total_downforce, total_drag)
	var front_balance_percent: float = safe_divide(front_downforce, total_downforce) * 100.0

	var front_cp_z := -1.65
	var floor_cp_z := 0.10
	var rear_cp_z := 2.05

	var center_of_pressure_z: float = safe_divide(
		(front_wing_downforce * front_cp_z)
		+ (floor_downforce * floor_cp_z)
		+ (rear_wing_downforce * rear_cp_z),
		total_downforce
	)

	result.test_speed_mps = wind_speed
	result.air_density_kg_m3 = rho
	result.dynamic_pressure_pa = q

	result.drag_force_n = total_drag
	result.downforce_n = total_downforce
	result.front_downforce_n = front_downforce
	result.rear_downforce_n = rear_downforce

	result.cd = cd
	result.c_downforce = c_downforce
	result.cda_m2 = cda
	result.cla_m2 = cla

	result.aero_efficiency = aero_efficiency
	result.front_aero_balance_percent = front_balance_percent
	result.center_of_pressure_z_m = center_of_pressure_z

	result.reynolds_number = safe_divide(rho * wind_speed * car_length, mu)
	result.mach_number = safe_divide(wind_speed, speed_of_sound)

	return result


static func calculate_wing_aero(width: float, chord: float, angle_deg: float) -> Dictionary:
	var area := width * chord
	var aspect_ratio := safe_divide(width * width, area)

	var efficiency := DEFAULT_OSWALD_EFFICIENCY
	var lift_slope := WING_LIFT_SLOPE_2D / (
		1.0 + WING_LIFT_SLOPE_2D / (PI * efficiency * aspect_ratio)
	)

	var angle_rad := deg_to_rad(angle_deg)

	var stall_angle_rad: float = deg_to_rad(16.0)
	var min_angle_rad: float = deg_to_rad(-4.0)
	var effective_angle: float = clampf(angle_rad, min_angle_rad, stall_angle_rad)

	var cl0: float = 0.15
	var cl: float = maxf(0.0, cl0 + lift_slope * effective_angle)

	var cd0 := 0.025
	var induced_cd := safe_divide(cl * cl, PI * aspect_ratio * efficiency)
	var cd: float = cd0 + induced_cd
	
	return {
		"area": area,
		"aspect_ratio": aspect_ratio,
		"cl": cl,
		"cd": cd,
		"induced_cd": induced_cd,
		"lift_slope": lift_slope
	}


static func safe_divide(a: float, b: float) -> float:
	if abs(b) < 0.000001:
		return 0.0
	return a / b
