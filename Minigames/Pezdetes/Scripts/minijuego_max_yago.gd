extends MinigameBase
class_name MinigamePezdetes

var input: Array[bool]
var is_game_active: bool = false
signal game_starts(activePlayerIds: Array[int])

@onready var music_stream_player: AudioStreamPlayer = $MusicStreamPlayer
@onready var players_manager: PezdetesPlayersManager = $CanvasLayer/PlayersManager
@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var game_timer: Timer = $GameTimer
@onready var offset_timer: Timer = $OffsetTimer
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export_range(7.0, 14.0, 0.5) var mini_game_duration: float = 14.0
signal game_duration(duration: float)
signal game_ends
var winnerId: int = 0

func _ready() -> void:
	canvas_layer.visible = false

func OnMinigameStarted() -> void:
	animation_player.play("RESET")
	music_stream_player.play()
	canvas_layer.visible = true
	game_timer.start(mini_game_duration)
	game_duration.emit(mini_game_duration)
	is_game_active = true
	InputController.playerButtonReleased.connect(OnPlayerReleased)
	print("PLAYERS_IDs: " + str(self.activePlayerIds))
	game_starts.emit(self.activePlayerIds)

func OnPlayerPressed(playerId: int) -> void:
	if is_game_active:
		players_manager.player_start_farting(playerId)

func OnPlayerReleased(playerId: int) -> void:
	if is_game_active:
		players_manager.player_stop_farting(playerId)

func check_someone_pressed(input: Array[bool]) -> bool:
	return input[0] || input[1] || input[2] || input[3]

func _process(delta: float) -> void:
	if !is_game_active: return
	input = InputController.playerButtonIsBeingPressed
	if check_someone_pressed(input):
		players_manager._on_player_input(delta, input)

func _on_game_timer_timeout() -> void:
	is_game_active = false
	StopMinigame()
	game_ends.emit()
	offset_timer.start(1.0)

## Para añadir un segundito para ver los puntos 
## como han quedado antes de acabar
func _on_offset_timer_timeout() -> void:
	canvas_layer.visible = false
	ScoreManager.AddVictoryToPlayer(self.winnerId)
	animation_player.play("music_fade_out")
	TransitionToNextMinigame()

func _on_and_the_winner_is(winnerId: Variant) -> void:
	self.winnerId = winnerId

func _on_lobster_lobster_looks() -> void:
	music_stream_player.volume_db = -10.0

func _on_lobster_lobster_stops_looking() -> void:
	music_stream_player.volume_db = 0.0
