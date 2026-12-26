extends Node

@export var scoreText : Array[Label]
@export var playerNames : Array[Label]
@export var playerScoreColorRects: Array[ColorRect]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Escena Score start")
	SetRankingTexts()

func SetRankingTexts() -> void:
	ResetRankingInfo()
	
	var rankings : Dictionary[int, int] = ScoreManager.GetPlayersScoresInRanking()

	for positions in rankings.size():
		var playerId = rankings.keys()[positions]
		playerScoreColorRects[positions].show()
		playerNames[positions].text = PlayersController.GetPlayerNickName(playerId)
		scoreText[positions].text = str(rankings[playerId])

func ResetRankingInfo() -> void:
	for i in 4:
		scoreText[i].text = ""
		playerScoreColorRects[i].hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
