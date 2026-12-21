extends MinigameBase
class_name minigameLloreria
@onready var coordinador: coordinadorLloreria = $CoordinadorLloreria

#Sonidos sacados de freesound.org: Puff of Smoke de qubodup, Breaking Glass 3 de Bricklover.
# Witch Cackle de AntumDeluge y Goutte 1a de beskhu.
#Y el musicote es Halloween Time 97 bpm (loop ver.3) de AudioCoffee
# gracias al señor Guizz por el tutorial de proyectiles

func _ready() -> void:
	coordinador.current_players = PlayersController.GetCurrentPlayersIds()
	coordinador.crear_animalitos()
	coordinador.sacar_matraces()
	
func OnMinigameStarted() -> void:
	coordinador.Initialize(self)
 
func GameEnded(winner)-> void:
	if winner:
		ScoreManager.AddVictoryToPlayer(winner)
	StopMinigame()
	await get_tree().create_timer(1).timeout
	TransitionToNextMinigame()

func OnPlayerPressed(playerId: int) -> void:
	coordinador.PlayerPressedButton(playerId)
		
