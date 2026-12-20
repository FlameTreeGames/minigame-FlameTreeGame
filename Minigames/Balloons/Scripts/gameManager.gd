extends Node2D

# CONSTs CONTROLLED BY BalloonsEntrypoint
var GAME_DURATION : float
var MAX_PLAYERS_ALIVE
var MAX_PLAYERS :int;
var PLAYERS_COLORS : PackedColorArray
# END OF CONSTs CONTROLLED BY BalloonsEntrypoint

@onready var camera : Camera2D = $Camera2D
@onready var timer : Label = $Control/CountdownLabel

@onready var sides: Array[Side] = [
	$Sides/LeftSide,
	$Sides/RightSide
]

@export var player_scene: PackedScene
@export var character_scenes:Array[PackedScene]
@export var balloon_scenes:Array[PackedScene]
var results : Dictionary[int, PointsReport] = {}
var player_states: Array[bool] = []

signal startsNow
signal requestReportPoints
signal sendPlayerWinner(playerid: Array[int])
signal sendResult(result: Dictionary[int, PointsReport])

func _ready():
	timer.set_time(GAME_DURATION)
	startsNow.connect(func():timer.start(GAME_DURATION))
	timer.timeout.connect(requestReportPoints.emit)
	requestReportPoints.connect(timer.stop)

func set_camera_zoom_v(zoom: Vector2):
	$Camera2D.zoom = zoom

func set_camera_zoom_f(zoom: float):
	set_camera_zoom_v(Vector2(zoom,zoom))

func initialize(activePlayerIds: Array[int], playersNicknames: Array[String], inputRouter: PlayerInputRouter) -> void:

	player_states.resize(MAX_PLAYERS)
	player_states.fill(false)
	for player_state in activePlayerIds:
		player_states[player_state] = true
	
	var sideMode = SideEnum.Mode.DUO\
	 if len(activePlayerIds) > 2 else SideEnum.Mode.SINGLE; 

	for side in sides:
		side.set_layout_mode(sideMode)

	_initialize_players(activePlayerIds, playersNicknames, inputRouter)

	camera.enabled = true
	camera.make_current();
	startsNow.connect($Foreground.start_spawning)
	startsNow.emit()

func _initialize_players(activePlayerIds : Array[int], playersNicknames: Array[String], inputRouter: PlayerInputRouter) -> void:
	for player_id in activePlayerIds:
		var player : Player = player_scene.instantiate()
		player.character_scene = character_scenes[player_id]
		player.balloon_scene = balloon_scenes[player_id]
		if not _assign_player(player):
			push_warning(
				"No available side for player %s" % player_id
			)
			player.queue_free()
			break
		
		player.set_player_id(player_id)
		if ! playersNicknames[player_id].is_empty():
			player.set_player_name(playersNicknames[player_id])
		player.set_player_color(PLAYERS_COLORS[player_id])

		inputRouter.register_player(player_id, player)

		player.exploded.connect(_on_player_exploded)
		player.playerReport.connect(_on_player_report)
		startsNow.connect(player.on_countdown_now)

		requestReportPoints.connect(
			player.on_player_request_report
		)
		sendPlayerWinner.connect(
			player.on_player_send_winner
		)

		player_states[player_id] = true

func _assign_player(player: Node2D) -> bool:
	for side in sides:
		if side.get_player_avalibity() > 0:
			side.add_player(player)
			player.set_mirrored_character(side.scale.x == -1)
			return true

	return false
	
func _on_player_report(pointsReport : PointsReport):
	results[pointsReport.player_id] = pointsReport
	player_states[pointsReport.player_id] = false

	if len(player_states.filter(func(e): return e==true)) == 0:
		_gameover()

func _evaluate_winner() -> Dictionary[int,PointsReport]:
	var ranking :Dictionary[int,PointsReport]= results.duplicate()

	var player_ids: Array = ranking.keys()

	player_ids.sort_custom(func(a, b):
		var player_a := ranking[a]
		var player_b := ranking[b]

		var a_survived := player_a.timespan == -1
		var b_survived := player_b.timespan == -1

		# Non-eliminated players rank first.
		if a_survived != b_survived:
			return a_survived

		# Compare survival / elimination times.
		if player_a.timespan != player_b.timespan:
			if a_survived:
				return false
			return player_a.timespan > player_b.timespan

		# Points break ties.
		return player_a.points > player_b.points
	)

	var ordered_results : Dictionary[int,PointsReport] = {}

	for player_id in player_ids:
		ordered_results[player_id] = ranking[player_id]

	return ordered_results

func _on_player_exploded(playerId:int):
	player_states[playerId] = false
	## GameOver
	if len(player_states.filter(func(e): return e==true)) <= \
		MAX_PLAYERS_ALIVE:
			requestReportPoints.emit();
	
func _gameover():
	var ranking := _evaluate_winner()

	var winner : Array[int] = ranking.keys().slice(0,MAX_PLAYERS_ALIVE)
	sendPlayerWinner.emit(winner)
	print("Winner: ", winner)
	await get_tree().create_timer(2).timeout
	camera.enabled = false
	sendResult.emit(ranking)
