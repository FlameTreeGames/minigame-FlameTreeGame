class_name FotomatonUtils

static func get_player_color(player_id: int) -> Color:
	if player_id == 0:
		return Color("#56B4E9")
	if player_id == 1:
		return Color("#009E73")
	if player_id == 2:
		return Color("#F0E442")
	if player_id == 3:
		return Color("#CC79A7")
	return Color(1,1,1)


static func get_player_complementary_color(player_id: int) -> Color:
	if player_id == 0:
		return Color("#79CC9E")
	if player_id == 1:
		return Color("#E98B56")
	if player_id == 2:
		return Color("#9E002B")
	if player_id == 3:
		return Color("#424EF0")
	return Color(0,0,0)
