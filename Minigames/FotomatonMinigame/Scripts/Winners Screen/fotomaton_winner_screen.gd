extends Control
class_name FotomatonWinnerScreen

@export var grid: GridContainer
@export var cards: Array[FotomatonWinnerCard]

const WINNER_CARD := preload("res://Minigames/FotomatonMinigame/Scenes/Winners Screen/winner_card.tscn")


func _ready() -> void:
	_clear_grid()
	_init_grid()


func set_winners(winners: Array[int]) -> void:
	for i in range(4):
		var card: FotomatonWinnerCard = grid.get_child(i)
		if winners.has(i):
			card.set_as_winner(i)
		else:
			card.set_as_loser()


func _clear_grid() -> void:
	for child in grid.get_children():
		child.queue_free()


func _init_grid() -> void:
	for i in range(4):
		var card: FotomatonWinnerCard = WINNER_CARD.instantiate()
		grid.add_child(card)
		card.set_player(i)
