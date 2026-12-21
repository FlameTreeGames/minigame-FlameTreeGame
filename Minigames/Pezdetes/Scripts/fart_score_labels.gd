class_name PezdetesPlayersManager
extends Control

@onready var players: Array[Node] = self.get_children()

var is_lobster_looking: bool = false

signal and_the_winner_is(winerId: int)
signal new_player_mult(multiplier: float, playerId: int)
signal new_player_score(score: float, playerId: int)

## INICIALIZAR:
func _on_pezdetes_minigame_game_starts(activePlayerIds: Array[int]) -> void:
	for id in range(players.size()):
		var is_player_active: bool = activePlayerIds.has(id)
		players[id].initialize(is_player_active)
		if is_player_active:
			players[id].new_score_multiplier.connect(_on_player_new_score_multiplier.bind(id))
			players[id].has_new_score.connect(_on_player_new_score.bind(id))

func _on_player_new_score_multiplier(new_multiplier: float, playerId: int):
	#prints("Player: ", playerId, " new mult: ", new_multiplier)
	new_player_mult.emit(new_multiplier, playerId)

func _on_player_new_score(new_score: float, playerId: int):
	new_player_score.emit(new_score, playerId)

## LLega un input de algun jugador presionando
func _on_player_input(delta: float, input: Array[bool]) -> void:
	for i in range(input.size()):
		if input[i]: players[i].farting(delta, is_lobster_looking)

func _valid_id(playerId) -> bool:
	if playerId >= players.size(): return false
	return playerId >= 0

func player_start_farting(playerId: int):
	if !_valid_id: return
	players[playerId].start_farting()

func player_stop_farting(playerId: int):
	if !_valid_id: return
	players[playerId].no_more_farting()

func _on_lobster_looks() -> void:
	is_lobster_looking = true

func _on_lobster_stops_looking() -> void:
	is_lobster_looking = false
	for player in players:
		player.no_longer_stunned()

func decide_winer_id() -> int:
	var maxId: int = 0
	var maxs: int = -1
	var randomized_range: Array = range(players.size())
	randomized_range.shuffle()
	for i in randomized_range:
		if players[i].is_active && players[i].score > maxs:
			maxs = players[i].score
			maxId = i
	return maxId

func _on_pezdetes_minigame_game_ends() -> void:
	for player in players:
		player.no_more_farting()
	print("Decide winer")
	and_the_winner_is.emit(decide_winer_id())
