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


var playerSequencePosition: PlayerSequencePosition 


func move_cats(_player:int):
    var tween = create_tween()
    
    tween.set_trans(Tween.TRANS_SINE)
    tween.set_ease(Tween.EASE_IN_OUT)
    
    tween.set_parallel(true)
    
    tween.tween_property(MainCat, "position", mainCatOutOfBoundsPosition, move_cats_duration)
    
    tween.tween_property(SmallCat1, "position", mainCatPosition, move_cats_duration)
    tween.tween_property(SmallCat1, "scale", mainCatScale, move_cats_duration)
    
    tween.tween_property(SmallCat2, "position", smallCat1Position, move_cats_duration)
    
    tween.tween_property(SmallCatDummy, "position", smallCat2Position, move_cats_duration)
    
    await tween.finished

    MainCat.position = mainCatPosition
    MainCat.scale = mainCatScale
    
    SmallCat1.position = smallCat1Position
    SmallCat1.scale = smallCat1Scale
    
    SmallCat2.position = smallCat2Position
    
    SmallCatDummy.position = smallCatDummyPosition
