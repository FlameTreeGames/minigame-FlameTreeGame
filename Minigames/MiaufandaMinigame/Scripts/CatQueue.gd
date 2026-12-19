class_name CatQueue
var queue: Array[Cat]

func _init(_queue: Array[Cat]):
    queue = _queue

func get_current_press_type(player_position: PlayerSequencePosition) -> CatSequence.PressType:
    return queue[player_position.cat_position] \
        .sequences[player_position.sequence_position] \
        .press_sequence[player_position.press_position]
