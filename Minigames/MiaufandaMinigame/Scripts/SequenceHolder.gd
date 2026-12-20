class_name SequenceHolder
extends Node2D

@export var dot_sprite: Texture2D
@export var dash_sprite: Texture2D
@export var dot_sprite_pressed: Texture2D
@export var dash_sprite_pressed: Texture2D
@export var spacing: float = 30.0

@onready var sequenceNode: Node2D = $Sequence
var press_tween: Tween

func display_sequence(sequence:Array[CatSequence.PressType], is_first_sequence:bool=false): 
    if press_tween and press_tween.is_running():
        await press_tween.finished
    
    for child in sequenceNode.get_children():
        child.queue_free()
    
    for i in range(sequence.size()):
        var press = sequence[i]
        var sprite:Sprite2D = Sprite2D.new()
        
        sprite.scale = Vector2(0.5, 0.5) if press == CatSequence.PressType.SHORT else Vector2(1, 0.5)
        sprite.texture = dot_sprite if press == CatSequence.PressType.SHORT else dash_sprite
        sprite.position.x = (i - (sequence.size() - 1) / 2.0) * spacing
        sprite.position.y = 0
        
        sequenceNode.add_child(sprite)
        
func complete_press(press_position:int):
    var nodeSprite = sequenceNode.get_child(press_position)
    var newTexture = dot_sprite_pressed if nodeSprite.texture == dot_sprite else dash_sprite_pressed
    
    var base_scale:Vector2 = nodeSprite.scale
    
    press_tween = create_tween()
    press_tween.tween_property(nodeSprite, "scale", Vector2.ZERO, 0.1)
    press_tween.tween_callback(func(): nodeSprite.texture = newTexture)
    press_tween.tween_property(nodeSprite, "scale", base_scale, 0.15) \
        .set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    
