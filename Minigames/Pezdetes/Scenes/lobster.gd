class_name Lobster
extends Control

signal lobster_looks
signal lobster_stops_looking

@onready var animation_player_emoji: AnimationPlayer = $AnimationPlayerEmoji
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer_looking_front: Timer = $TimerLookingFront
@onready var not_looking_timer: Timer = $NotLookingTimer
var timer_random_range := Vector2(2, 8)
var is_angry: bool = false

@export_range(0.5, 5.0) var time_looking_front: float = 2.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animated_sprite.play("back")

func look_back() -> void:
	animated_sprite.play("front2back")
	is_angry = false
	not_looking_timer.start(randf_range(timer_random_range.x, timer_random_range.y))
	lobster_stops_looking.emit()

func look_front() -> void:
	animated_sprite.play("back2front")
	timer_looking_front.start(time_looking_front)
	lobster_looks.emit()

func _on_game_starts(activePlayerIds: Array[int]) -> void:
	animated_sprite.play("back")
	not_looking_timer.start(randf_range(timer_random_range.x, timer_random_range.y))
	lobster_stops_looking.emit()

func _on_not_looking_timer_timeout() -> void:
	look_front()

func _on_timer_looking_front_timeout() -> void:
	look_back()

func _on_game_duration(duration: float) -> void:
	timer_random_range.x = duration / 5
	timer_random_range.y = duration / 2

func _on_animated_sprite_2d_animation_finished() -> void:
	match animated_sprite.animation:
		"back2front":
			animated_sprite.play("front")
		"front2back":
			animated_sprite.play("back")
		_:
			pass

func _on_player_got_stunned():
	animated_sprite.play("mad")
	animation_player_emoji.play("angry_emoji")
	if !is_angry:
		is_angry = true
		audio_stream_player.play()

func _on_players_manager_new_player_mult(multiplier: float, playerId: int) -> void:
	if multiplier == 0.0:
		_on_player_got_stunned()
