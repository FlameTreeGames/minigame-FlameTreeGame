class_name PlayerSequencePosition

signal player_won(player:int)
signal cat_finished()
signal start_sequence(sequence:CatSequence)
signal complete_press(press_position:int)
signal complete_sequence()

var player: int
var cat_position: int = 0
var sequence_position: int = 0
var press_position: int = 0

func _init(_player:int):
    player = _player

func reset_position():
    press_position = 0
    
func next_position(cat_queue: CatQueue):
    
    var has_sequence_completed = false
    
    complete_press.emit(press_position)
    
    press_position += 1
    
    if press_position == cat_queue.queue[cat_position].sequences[sequence_position].press_sequence.size():
        print("  Secuencia %d del gato %d completada" % [sequence_position + 1, cat_position + 1])
        sequence_position += 1
        press_position = 0
        has_sequence_completed = true

    if sequence_position == cat_queue.queue[cat_position].sequences.size():
        print("  Gato %d completado" % (cat_position + 1))
        cat_finished.emit()
        cat_position += 1
        sequence_position = 0
    
    if cat_position == cat_queue.queue.size():
        print("Se hiso la ganasión")
        player_won.emit(player)
    elif has_sequence_completed:
        complete_sequence.emit()
        start_sequence.emit(cat_queue.queue[cat_position].sequences[sequence_position].press_sequence)
        
