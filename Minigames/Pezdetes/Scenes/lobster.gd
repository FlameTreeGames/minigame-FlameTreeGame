class_name Lobster
extends Control

signal lobster_looks
signal lobster_stops_looking

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer_looking_front: Timer = $TimerLookingFront
@onready var not_looking_timer: Timer = $NotLookingTimer
var timer_random_range := Vector2(2, 8)

const FRONT: int = 0
const BACK: int = 1
@export_range(0.5, 5.0) var time_looking_front: float = 2.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animated_sprite.frame = BACK

func look_back() -> void:
	not_looking_timer.start(randf_range(timer_random_range.x, timer_random_range.y))
	animated_sprite.frame = BACK
	lobster_stops_looking.emit()

func look_front() -> void:
	animated_sprite.frame = FRONT
	timer_looking_front.start(time_looking_front)
	lobster_looks.emit()

func _on_game_starts() -> void:
	look_back()

func _on_not_looking_timer_timeout() -> void:
	look_front()

func _on_timer_looking_front_timeout() -> void:
	look_back()

func _on_game_duration(duration: float) -> void:
	timer_random_range.x = duration / 5
	timer_random_range.y = duration / 2
