class_name FotoMatonPoints

var points := [0,0,0,0]


func _ready() -> void:
	
	for id in PlayersController.GetCurrentPlayersIds():
		print("Player id: " + str(id))


func add_point(player_id: int) -> void:
	points[player_id] += 1


func get_winners_id() -> Array[int]:
	var winners: Array[int]
	var max_value: int = points.max()
	
	for id in points.size():
		if points[id] >= max_value and points[id] > 0:
			winners.append(id)
	
	return winners
