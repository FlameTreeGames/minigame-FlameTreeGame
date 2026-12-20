extends MinigameBase

@export var minigame_timer: Timer
@export var fotomaton_camera: FotomatonCamera
@export var winners_presenter: FotomatonWinnersPresenter
@export var poses_manager: PosesManager
@export var audio_manager: FotomatonAudioManager
@export var ui_canvas: Array[CanvasLayer]

signal started(tweens: Array[Tween])

var _player_points := FotoMatonPoints.new()
var _process_player_input: bool


func _ready() -> void:
	_set_ui_visible(false)
	_process_player_input = false
	minigame_timer.timeout.connect(func(): game_ended())


func OnMinigameStarted() -> void:
	_set_ui_visible(true)
	var tweens: Array[Tween] = []
	started.emit(tweens)
	await _wait_tweens(tweens)
	
	audio_manager.play_music_by_id(&"minigame")
	_process_player_input = true
	poses_manager.start()
	minigame_timer.start()


func OnPlayerPressed(playerId: int) -> void:
	if !_process_player_input: return
	
	if fotomaton_camera.is_charged():
		fotomaton_camera.take_photo()
		if poses_manager.is_desired_pose():
			_score_point(playerId)
	else:
		audio_manager.play_sfx_by_id(&"camera_locked")


func game_ended() -> void:
	var winners := _player_points.get_winners_id()
	for id in winners:
		ScoreManager.AddVictoryToPlayer(id)
	
	_set_ui_visible(false)
	# TODO: poses_manager.stop()
	StopMinigame()
	
	audio_manager.stop_music(0.5)
	await get_tree().create_timer(0.5).timeout
	await audio_manager.play_sfx_by_id(&"finish_minigame")
	await get_tree().create_timer(0.5).timeout
	await audio_manager.play_sfx_by_id(&"finish_minigame")
	
	await winners_presenter.show_winners(winners)
	TransitionToNextMinigame()
	
	print("[fotomaton] points: " + ", ".join(_player_points.points))


func _score_point(player_id: int) -> void:
	await fotomaton_camera.print_photo(player_id)
	_player_points.add_point(player_id)
	poses_manager.select_next_target_pose()


func _set_ui_visible(value: bool) -> void:
	for canvas in ui_canvas:
		canvas.visible = value


func _wait_tweens(tweens: Array[Tween]) -> void:
	for t in tweens:
		if t and t.is_running():
			await t.finished
