class_name SequenceHolder
extends Node2D

@export var dot_sprite: Texture2D
@export var dash_sprite: Texture2D
@export var dot_sprite_pressed: Texture2D
@export var dash_sprite_pressed: Texture2D
@export var spacing: float = 30.0

signal new_sequence_animation_complete()

@export var dot_scale_vector:Vector2 = Vector2(0.7, 0.7)
@export var dash_scale_vector:Vector2 = Vector2(1, 1)

@onready var sequenceNode: Node2D = $Sequence
var press_tween: Tween

@export var shake_strength: float = 12.0
@export var shake_steps: int = 5   
@export var shake_step_time: float = 0.05

var shake_tween: Tween
var original_position: Vector2

var new_sequence_tween: Tween

@onready var sound_correct_press:AudioStreamPlayer = $"../../Sound/CorrectPressSound"

func _ready():
    original_position = self.position

func display_sequence(sequence:Array[CatSequence.PressType]):
    if press_tween and press_tween.is_running():
        await press_tween.finished
    
    for child in sequenceNode.get_children():
        sequenceNode.remove_child(child)
        child.queue_free()
    
    for i in range(sequence.size()):
        var press = sequence[i]
        var sprite:Sprite2D = Sprite2D.new()
        
        var target_scale := dot_scale_vector if press == CatSequence.PressType.SHORT else dash_scale_vector
        sprite.scale = Vector2.ZERO
        sprite.texture = dot_sprite if press == CatSequence.PressType.SHORT else dash_sprite
        sprite.position.x = (i - (sequence.size() - 1) / 2.0) * spacing
        sprite.position.y = 0
        
        sequenceNode.add_child(sprite)
        
        new_sequence_tween = create_tween()
        new_sequence_tween.tween_property(sprite, "scale", target_scale, 0.15) \
            .set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
            
        await new_sequence_tween.finished
        
        
    new_sequence_animation_complete.emit()
    
        
func complete_press(press_position:int):

    sound_correct_press.play()
    
    var nodeSprite = sequenceNode.get_child(press_position)
    var newTexture = dot_sprite_pressed if nodeSprite.texture == dot_sprite else dash_sprite_pressed
    
    var base_scale:Vector2 = nodeSprite.scale
    
    press_tween = create_tween()
    press_tween.tween_property(nodeSprite, "scale", Vector2.ZERO, 0.1)
    press_tween.tween_callback(func(): nodeSprite.texture = newTexture)
    press_tween.tween_property(nodeSprite, "scale", base_scale, 0.15) \
        .set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func reset_pressed():
    fail_animation()
    if press_tween: press_tween.kill()
    
    for node in sequenceNode.get_children():
        if node.texture == dot_sprite_pressed:
            node.texture = dot_sprite
        elif node.texture == dash_sprite_pressed:
            node.texture = dash_sprite
        if node.texture == dot_sprite:
            node.scale = dot_scale_vector
        elif node.texture == dash_sprite:
            node.scale = dash_scale_vector
        
func fail_animation():
    if shake_tween: shake_tween.kill()
    self.position = original_position

    shake_tween = create_tween()
    for i in shake_steps:
        var direction := 1.0 if i % 2 == 0 else -1.0
        var strength := shake_strength * (1.0 - float(i) / shake_steps)
        shake_tween.tween_property(self, "position:x", original_position.x + direction * strength, shake_step_time)
    shake_tween.tween_property(self, "position:x", original_position.x, shake_step_time)
    
        
    
