extends MinigameBase
class_name minigameLloreria
@onready var coordinador: coordinadorLloreria = $CoordinadorLloreria

func _ready() -> void:
	coordinador.current_players = PlayersController.GetCurrentPlayersIds()
	coordinador.crear_animalitos()
	coordinador.sacar_matraces()
	
func OnMinigameStarted() -> void:
	coordinador.Initialize(self)
 
func GameEnded(winner:int)-> void:
	ScoreManager.AddVictoryToPlayer(winner)
	#Hace que no pueda recibir más input el minijuego
	StopMinigame()
	await get_tree().create_timer(1).timeout
	TransitionToNextMinigame()

func OnPlayerPressed(playerId: int) -> void:
	coordinador.PlayerPressedButton(playerId)
		
