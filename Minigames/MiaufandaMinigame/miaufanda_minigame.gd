extends MinigameBase

var has_game_started: bool = false
var started_pressing_time: Dictionary = {}
var press_threshold = 200
enum PressType {SHORT, LONG}
var players_to_positions: Dictionary[int, PlayerSequencePosition] = {}

# Demo
var cat_sequence: CatQueue = CatQueue.new([
    # Gato 1: dos secuencias
    Cat.new([
        CatSequence.new([PressType.SHORT, PressType.LONG, PressType.LONG]),
        CatSequence.new([PressType.SHORT, PressType.SHORT]),
    ]),
    # Gato 2: una secuencia
    Cat.new([
        CatSequence.new([PressType.LONG, PressType.SHORT, PressType.LONG, PressType.SHORT]),
    ]),
    # Gato 3: tres secuencias
    Cat.new([
        CatSequence.new([PressType.SHORT]),
        CatSequence.new([PressType.LONG, PressType.LONG]),
        CatSequence.new([PressType.SHORT, PressType.LONG, PressType.SHORT]),
    ]),
])

class PlayerSequencePosition:
    signal player_won(player:int)
    var player: int
    var cat_position: int = 0
    var sequence_position: int = 0
    var press_position: int = 0
    
    func _init(_player:int):
        player = _player
    
    func reset_position():
        press_position = 0
        
    func next_position(cat_queue: CatQueue):
        press_position += 1
        
        if press_position == cat_queue.queue[cat_position].sequences[sequence_position].press_sequence.size():
            print("  Secuencia %d del gato %d completada" % [sequence_position + 1, cat_position + 1])
            sequence_position += 1
            press_position = 0

        if sequence_position == cat_queue.queue[cat_position].sequences.size():
            print("  Gato %d completado" % (cat_position + 1))
            cat_position += 1
            sequence_position = 0
            
        if cat_position == cat_queue.queue.size():
            print("Se hiso la ganasión")
            player_won.emit(player)
            pass



class CatQueue:
    var queue: Array[Cat]
    
    func _init(_queue: Array[Cat]):
        queue = _queue
    
    func get_current_press_type(player_position: PlayerSequencePosition) -> PressType:
        return queue[player_position.cat_position] \
            .sequences[player_position.sequence_position] \
            .press_sequence[player_position.press_position]

class Cat:
    var sequences: Array[CatSequence]
    
    func _init(_sequences: Array[CatSequence]):
        sequences = _sequences

class CatSequence:
    var press_sequence: Array[PressType]
    
    func _init(_press_sequence: Array[PressType]):
        press_sequence = _press_sequence
          
func _playerButtonIsPressed(player_id: int) -> void:
    if !has_game_started:
        return
        
    started_pressing_time[player_id] = Time.get_ticks_msec()


func _playerButtonIsReleased(player_id: int) -> void:
    if !has_game_started:
        return
        
    if started_pressing_time[player_id] == 0:
        return
    
    var time_pressed = Time.get_ticks_msec() - started_pressing_time[player_id]
    var player_press_type: PressType = PressType.LONG if time_pressed > press_threshold else PressType.SHORT
    
    var expected_press_type : PressType = cat_sequence.get_current_press_type(players_to_positions[player_id])

    if player_press_type == expected_press_type:
        print("J%d OK: %s" % [player_id, PressType.keys()[player_press_type]])
        players_to_positions[player_id].next_position(cat_sequence)
    else:
        print("J%d FALLO: %s, se esperaba %s" % [player_id, PressType.keys()[player_press_type], PressType.keys()[expected_press_type]])
        players_to_positions[player_id].reset_position()

func _process(delta: float) -> void:
    if !has_game_started:
        return

func OnMinigameStarted() -> void:
    has_game_started = true
    InputController.playerButtonPressed.connect(_playerButtonIsPressed)
    InputController.playerButtonReleased.connect(_playerButtonIsReleased)
    
    for player in PlayersController.GetCurrentPlayersIds():
        started_pressing_time[player] = 0
        players_to_positions[player] = PlayerSequencePosition.new(player)
        players_to_positions[player].player_won.connect(end_game)
    
func end_game(winner_id) -> void:
    ScoreManager.AddVictoryToPlayer(winner_id)
    await get_tree().create_timer(1.0).timeout
    TransitionToNextMinigame()
