class_name SequenceHolder
extends Node2D

@export var dot_sprite: Texture2D
@export var dash_sprite: Texture2D
@export var spacing: float = 30.0

func display_sequence(sequence:Array[CatSequence.PressType]):
    print("Display sequence " + str(sequence))
    
    for child in get_children():
        child.queue_free()
    
    for i in range(sequence.size()):
        var press = sequence[i]
        var sprite:Sprite2D = Sprite2D.new()
        
        sprite.scale = Vector2(0.5, 0.5) if press == CatSequence.PressType.SHORT else Vector2(1, 0.5)
        sprite.texture = dot_sprite if press == CatSequence.PressType.SHORT else dash_sprite
        sprite.position.x = (i - (sequence.size() - 1) / 2.0) * spacing
        sprite.position.y = 0
        
        add_child(sprite)
