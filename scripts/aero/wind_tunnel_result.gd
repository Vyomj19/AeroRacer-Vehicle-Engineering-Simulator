class_name WindTunnelResult
extends Resource

var test_speed_mps: float = 0.0
var air_density_kg_m3: float = 1.225
var dynamic_pressure_pa: float = 0.0

var drag_force_n: float = 0.0
var downforce_n: float = 0.0
var front_downforce_n: float = 0.0
var rear_downforce_n: float = 0.0

var cd: float = 0.0
var c_downforce: float = 0.0
var cda_m2: float = 0.0
var cla_m2: float = 0.0

var aero_efficiency: float = 0.0
var front_aero_balance_percent: float = 0.0
var center_of_pressure_z_m: float = 0.0

var reynolds_number: float = 0.0
var mach_number: float = 0.0


func get_display_text() -> String:
	return (
		"WIND TUNNEL RESULT\n"
		+ "-------------------------\n"
		+ "Speed: " + str(snapped(test_speed_mps, 0.1)) + " m/s\n"
		+ "Dynamic Pressure: " + str(snapped(dynamic_pressure_pa, 1.0)) + " Pa\n\n"

		+ "Forces\n"
		+ "-------------------------\n"
		+ "Drag: " + str(snapped(drag_force_n, 1.0)) + " N\n"
		+ "Downforce: " + str(snapped(downforce_n, 1.0)) + " N\n"
		+ "Front Downforce: " + str(snapped(front_downforce_n, 1.0)) + " N\n"
		+ "Rear Downforce: " + str(snapped(rear_downforce_n, 1.0)) + " N\n\n"

		+ "Coefficients\n"
		+ "-------------------------\n"
		+ "Cd: " + str(snapped(cd, 0.001)) + "\n"
		+ "C_downforce: " + str(snapped(c_downforce, 0.001)) + "\n"
		+ "CdA: " + str(snapped(cda_m2, 0.001)) + " m²\n"
		+ "ClA: " + str(snapped(cla_m2, 0.001)) + " m²\n\n"

		+ "Balance\n"
		+ "-------------------------\n"
		+ "Aero Efficiency: " + str(snapped(aero_efficiency, 0.01)) + "\n"
		+ "Front Aero Balance: " + str(snapped(front_aero_balance_percent, 0.1)) + "%\n"
		+ "Center of Pressure Z: " + str(snapped(center_of_pressure_z_m, 0.01)) + " m\n\n"

		+ "Similarity\n"
		+ "-------------------------\n"
		+ "Reynolds Number: " + str(snapped(reynolds_number, 1.0)) + "\n"
		+ "Mach Number: " + str(snapped(mach_number, 0.001))
	)
