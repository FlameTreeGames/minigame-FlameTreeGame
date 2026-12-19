class_name PlayerView
extends Node2D

@onready var MainCat: Sprite2D = $Control/MainCat
@onready var SmallCat1: Sprite2D = $"Control/Small Cat 1"
@onready var SmallCat2: Sprite2D = $"Control/Small Cat 2"
@onready var SmallCatDummy: Sprite2D = $"Control/Small Cat (Dummy)"

@onready var mainCatPosition: Vector2 = MainCat.position
@export var mainCatOutOfBoundsPosition: Vector2
@onready var smallCat1Position: Vector2 = SmallCat1.position
@onready var smallCat2Position: Vector2 = SmallCat2.position
@onready var smallCatDummyPosition: Vector2 = SmallCatDummy.position

@onready var mainCatScale: Vector2 = MainCat.scale
@onready var smallCat1Scale: Vector2 = SmallCat1.scale

@export var move_cats_duration: float
@export var wobble_degrees: float = 6.0
@export var wobble_count: int = 4


var playerSequencePosition: PlayerSequencePosition 
@onready var sequenceHolder: SequenceHolder = $"Control/Sequence holder"

func _ready() -> void:
    var sequence:Array[CatSequence.PressType] = [CatSequence.PressType.LONG, CatSequence.PressType.SHORT, CatSequence.PressType.LONG]
    sequenceHolder.display_sequence(sequence)

func move_cats():
    var tween = create_tween()
    
    tween.set_trans(Tween.TRANS_SINE)
    tween.set_ease(Tween.EASE_IN_OUT)
    
    tween.set_parallel(true)
    
    tween.tween_property(MainCat, "position", mainCatOutOfBoundsPosition, move_cats_duration)
    
    tween.tween_property(SmallCat1, "position", mainCatPosition, move_cats_duration)
    tween.tween_property(SmallCat1, "scale", mainCatScale, move_cats_duration)
    
    tween.tween_property(SmallCat2, "position", smallCat1Position, move_cats_duration)
    
    tween.tween_property(SmallCatDummy, "position", smallCat2Position, move_cats_duration)
    
    tween.tween_method(_wobble_cats, 0.0, 1.0, move_cats_duration).set_trans(Tween.TRANS_LINEAR)
    
    await tween.finished

    MainCat.position = mainCatPosition
    MainCat.scale = mainCatScale
    MainCat.rotation = 0.0
    
    SmallCat1.position = smallCat1Position
    SmallCat1.scale = smallCat1Scale
    SmallCat1.rotation = 0.0
    
    SmallCat2.position = smallCat2Position
    SmallCat2.rotation = 0.0
    
    SmallCatDummy.position = smallCatDummyPosition
    SmallCatDummy.rotation = 0.0
    
func _wobble_cats(progress: float) -> void:
    var envelope := sin(progress * PI)

    var cats: Array[Sprite2D] = [MainCat, SmallCat1, SmallCat2, SmallCatDummy]
    for i in cats.size():
        var phase := i * 0.8  # desfase para que no se muevan todos a la vez
        var wobble := sin(progress * PI * wobble_count + phase)
        cats[i].rotation = deg_to_rad(wobble_degrees) * envelope * wobble
    
