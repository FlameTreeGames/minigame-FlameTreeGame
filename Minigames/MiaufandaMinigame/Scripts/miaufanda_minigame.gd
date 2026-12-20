extends MinigameBase

var has_game_started: bool = false
var started_pressing_time: Dictionary = {}
var press_threshold = 200
var players_to_positions: Dictionary[int, PlayerSequencePosition] = {}

var PlayerViewPrefab = preload("res://Minigames/MiaufandaMinigame/player_view.tscn")
var player_to_color: Array[String] = ["blue", "green", "yellow", "pink"]

# Demo
var cat_sequence: CatQueue = CatQueue.new([
    # Gato 1: dos secuencias
    Cat.new([
        CatSequence.new([CatSequence.PressType.LONG, CatSequence.PressType.LONG, CatSequence.PressType.LONG, CatSequence.PressType.LONG]),
        CatSequence.new([CatSequence.PressType.SHORT, CatSequence.PressType.SHORT, CatSequence.PressType.SHORT]),
        CatSequence.new([CatSequence.PressType.LONG, CatSequence.PressType.SHORT, CatSequence.PressType.LONG, CatSequence.PressType.LONG]),
    ]),
      Cat.new([
        CatSequence.new([CatSequence.PressType.SHORT, CatSequence.PressType.SHORT]),
    ]),

    # Gato 2: una secuencia
    Cat.new([
        CatSequence.new([CatSequence.PressType.LONG, CatSequence.PressType.SHORT, CatSequence.PressType.LONG, CatSequence.PressType.SHORT]),
    ]),
    # Gato 3: tres secuencias
    Cat.new([
        CatSequence.new([CatSequence.PressType.SHORT]),
        CatSequence.new([CatSequence.PressType.LONG, CatSequence.PressType.LONG]),
        CatSequence.new([CatSequence.PressType.SHORT, CatSequence.PressType.LONG, CatSequence.PressType.SHORT]),
    ]),
])


func _playerButtonIsPressed(player_id: int) -> void:
    if !has_game_started:
        return

    if player_id not in PlayersController.GetCurrentPlayersIds():
        return

    if players_to_positions[player_id].waiting_for_view:
        return

    started_pressing_time[player_id] = Time.get_ticks_msec()


func _playerButtonIsReleased(player_id: int) -> void:
    if !has_game_started:
        return

    if player_id not in PlayersController.GetCurrentPlayersIds():
        return

    if started_pressing_time[player_id] == 0:
        return

    if players_to_positions[player_id].waiting_for_view:
        return

    var time_pressed = Time.get_ticks_msec() - started_pressing_time[player_id]
    started_pressing_time[player_id] = 0

    var player_press_type: CatSequence.PressType = CatSequence.PressType.LONG if time_pressed > press_threshold else CatSequence.PressType.SHORT

    var expected_press_type: CatSequence.PressType = cat_sequence.get_current_press_type(players_to_positions[player_id])

    if player_press_type == expected_press_type:
        print("J%d OK: %s" % [player_id, CatSequence.PressType.keys()[player_press_type]])
        players_to_positions[player_id].next_position(cat_sequence)
    else:
        print("J%d FALLO: %s, se esperaba %s" % [player_id, CatSequence.PressType.keys()[player_press_type], CatSequence.PressType.keys()[expected_press_type]])
        players_to_positions[player_id].reset_position()


func OnMinigameStarted() -> void:
    has_game_started = true
    InputController.playerButtonPressed.connect(_playerButtonIsPressed)
    InputController.playerButtonReleased.connect(_playerButtonIsReleased)

    for player in PlayersController.GetCurrentPlayersIds():
        started_pressing_time[player] = 0
        players_to_positions[player] = PlayerSequencePosition.new(player)
        players_to_positions[player].player_won.connect(end_game)

        var x_base_position: int = 480
        var y_base_position: int = 275

        if player % 2 == 1:
            x_base_position += 960

        if player > 1:
            y_base_position += 540

        var view: PlayerView = PlayerViewPrefab.instantiate()
        view.position = Vector2(x_base_position, y_base_position)
        add_child(view)

        var color: String = player_to_color[player]
        view.sequenceHolder.dot_sprite = load("res://Minigames/MiaufandaMinigame/Sprites/Presses/Dots/dot_idle_%s.png" % color)
        view.sequenceHolder.dash_sprite = load("res://Minigames/MiaufandaMinigame/Sprites/Presses/Dashes/dash_idle_%s.png" % color)

        players_to_positions[player].cat_finished.connect(view.move_cats)
        players_to_positions[player].start_sequence.connect(view.sequenceHolder.display_sequence)
        players_to_positions[player].complete_press.connect(view.sequenceHolder.complete_press)
        players_to_positions[player].complete_sequence.connect(view.add_sticker)
        view.sequenceHolder.new_sequence_animation_complete.connect(players_to_positions[player].stop_waiting_for_view)
        players_to_positions[player].failed.connect(view.sequenceHolder.reset_pressed)
        players_to_positions[player].failed.connect(view.failed)

        players_to_positions[player].start_sequence.emit(cat_sequence.queue[0].sequences[0].press_sequence)

func end_game(winner_id) -> void:
    has_game_started = false
    ScoreManager.AddVictoryToPlayer(winner_id)
    await get_tree().create_timer(1.0).timeout
    TransitionToNextMinigame()
