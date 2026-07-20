class_name RacerData

var racer_name: String
var node: Node2D

var completed_laps: int = 0
var current_lap: int = 1
var lap_progress: float = 0.0
var total_progress: float = 0.0

var has_started_race: bool = false

func _init(new_name: String, new_node: Node2D):
	racer_name = new_name
	node = new_node
	completed_laps = 0
	current_lap = 1
	lap_progress = 0.0
	total_progress = 0.0
	has_started_race = false
