extends Control

@onready var _multiplier_labels: Control = $MultiplierLabels
@onready var multiplier_labels: Array[Node] = _multiplier_labels.get_children()

@onready var _score_labels: Control = $ScoreLabels
@onready var score_labels: Array[Node] = _score_labels.get_children()


func _on_players_manager_new_player_mult(multiplier: float, playerId: int) -> void:
	var frame: int
	match multiplier:
		1.0:
			frame = 1
		1.5:
			frame = 2
		2.0:
			frame = 3
		3.0:
			frame = 4
		_:
			frame = 0
	multiplier_labels[playerId].frame = frame

func _on_pezdetes_minigame_game_starts(activePlayerIds: Array[int]) -> void:
	for id in activePlayerIds:
		multiplier_labels[id].visible = true
		score_labels[id].visible = true

func _on_players_manager_new_player_score(score: float, playerId: int) -> void:
	score_labels[playerId].text = str(int(score))
