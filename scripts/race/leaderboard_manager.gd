extends Node

var racers: Array[RacerData] = []
var progress_path: Node = null
var track_length: float = 0.0

func setup(new_racers: Array[RacerData], new_progress_path: Node):
	racers = new_racers
	progress_path = new_progress_path
	track_length = progress_path.get_track_length()


func update_racer_progress():
	for racer in racers:
		racer.lap_progress = progress_path.get_progress(racer.node.global_position, racer.lap_progress)
		racer.total_progress = racer.completed_laps * track_length + racer.lap_progress


func get_sorted_racers() -> Array[RacerData]:
	var sorted_racers: Array[RacerData] = racers.duplicate()

	sorted_racers.sort_custom(func(a: RacerData, b: RacerData):
		return a.total_progress > b.total_progress
	)

	return sorted_racers


func get_player_position() -> int:
	var sorted_racers = get_sorted_racers()

	for i in range(sorted_racers.size()):
		if sorted_racers[i].racer_name == "Player":
			return i + 1

	return racers.size()


func get_racer_by_node(body) -> RacerData:
	for racer in racers:
		if racer.node == body:
			return racer

	return null
