class_name CatQueueGenerator

@export var cats_amount: int = 5
@export var max_difficulty: int = 3

func generate_cat_queue():
    var short: CatSequence.PressType = CatSequence.PressType.SHORT
    var long: CatSequence.PressType = CatSequence.PressType.LONG 
    
    var cat_queue: Array[Cat] = []
    
    for cat_i in range(cats_amount):
        cat_i +=1
        var cat: Array[CatSequence] = []
        var extra_difficulty: int = randi_range(0,1) 
        for cat_sequence_i in range(mini(cat_i + extra_difficulty, max_difficulty)):
            extra_difficulty = randi_range(0,1)
            var sequence_size: int = mini(cat_i + extra_difficulty, max_difficulty+1)
            var sequence: Array[CatSequence.PressType] = []
            for sequence_i in range(sequence_size):
                sequence.append(short if randi_range(0,1) == 0 else long)
            cat.append(CatSequence.new(sequence))
        cat_queue.append(Cat.new(cat))
                
    return CatQueue.new(cat_queue)
