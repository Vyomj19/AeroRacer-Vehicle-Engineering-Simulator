extends Path2D

func get_track_length() -> float:
	return curve.get_baked_length()


func get_progress(car_global_position: Vector2, previous_progress: float = 0.0) -> float:
	var points = curve.get_baked_points()

	if points.size() < 2:
		return 0.0

	var car_position = to_local(car_global_position)

	var closest_distance = INF
	var best_progress = previous_progress
	var accumulated_distance = 0.0
	var track_length = get_track_length()

	for i in range(points.size() - 1):
		var a = points[i]
		var b = points[i + 1]

		var ab = b - a
		var ap = car_position - a

		if ab.length_squared() == 0:
			continue

		var t = clamp(ap.dot(ab) / ab.length_squared(), 0.0, 1.0)
		var closest_point = a + ab * t
		var distance_to_segment = car_position.distance_to(closest_point)
		var candidate_progress = accumulated_distance + ab.length() * t

		var progress_difference = abs(candidate_progress - previous_progress)
		var wrapped_difference = track_length - progress_difference
		var shortest_progress_difference = min(progress_difference, wrapped_difference)

		var weighted_distance = distance_to_segment + shortest_progress_difference * 0.15

		if weighted_distance < closest_distance:
			closest_distance = weighted_distance
			best_progress = candidate_progress

		accumulated_distance += ab.length()

	return best_progress
