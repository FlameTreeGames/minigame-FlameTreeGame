extends Node
class_name FotomatonWinnersPresenter

@export var main_camera: FotomatonMainCamera
@export var winner_screen: FotomatonWinnerScreen
@export var audio_manager: FotomatonAudioManager
@export var screen_effect: ColorRect
@export var display_time := 3.0


func _ready() -> void:
	screen_effect.material.set_shader_parameter("interference", 1.0)


func show_winners(winners: Array[int]) -> void:
	await main_camera.move_to(FotomatonMainCamera.View.SCREEN)
	winner_screen.set_winners(winners)
	_reveal_screen()
	if len(winners) > 0:
		audio_manager.play_music_by_id(&"winners")
	else:
		audio_manager.play_music_by_id(&"losers")
	await get_tree().create_timer(display_time).timeout


func _reveal_screen():
	var tween := create_tween()
	tween.tween_property(screen_effect.material, "shader_parameter/interference", 0.0, 0.5) \
		.from(1.0)
