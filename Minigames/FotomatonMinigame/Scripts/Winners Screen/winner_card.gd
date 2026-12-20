extends ColorRect
class_name FotomatonWinnerCard

@export var label: Label


func set_player(id: int) -> void:
	label.text = "PLAYER " + str(id + 1)


func set_as_winner(player_id: int) -> void:
	color = FotomatonUtils.get_player_color(player_id)


func set_as_loser() -> void:
	color = Color.WEB_GRAY
