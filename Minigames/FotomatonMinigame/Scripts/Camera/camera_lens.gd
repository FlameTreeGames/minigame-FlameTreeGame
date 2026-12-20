extends Control
class_name CameraLens

@export var flash: FotomatonFlash

@export_category("Audio")
@export var audio_manager: FotomatonAudioManager

@export_category("HUD")
@export var camera_guides: Array[Control]
@export var camera_elements: Array[CanvasItem]

@export_category("Tweening")
@export var shoot_scale: float = 0.85
@export var shoot_duration: float = 0.15
@export var element_delay: float = 0.12
@export var element_duration: float = 0.25

@export_category("Shine")
@export var shine: ColorRect
@export var shine_duration := 0.6

@export_category("Colors")
@export var turn_on_color: Color
@export var turn_off_color: Color

var _tween: Tween

const TAKE_PHOTO_SFX := &"take_photo"
const CORNER_POP_SFX := &"ui_pop"


func _ready() -> void:
	for element in camera_guides:
		element.scale = Vector2.ZERO
	for element in camera_elements:
		element.scale = Vector2.ZERO


func take_photo() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	
	flash.flash()
	audio_manager.play_sfx_by_id(TAKE_PHOTO_SFX, 0.0, 0.05)
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2.ONE * shoot_scale, shoot_duration) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "scale", Vector2.ONE, shoot_duration)
	_tween.tween_callback(turn_off)


func turn_on() -> void: _set_color(turn_on_color)


func turn_off() -> void: _set_color(turn_off_color)


func _set_color(color: Color) -> void:
	for element in camera_guides:
		element.modulate = color

# FotomatonMinigame.started signal
func _on_fotomaton_minigame_started(tweens: Array[Tween]) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	
	_tween = create_tween().set_parallel()
	for i in camera_guides.size():
		_tween.tween_callback(func(): audio_manager.play_sfx_by_id(CORNER_POP_SFX)) \
			.set_delay(i * element_delay)
		_tween.tween_property(camera_guides[i], "scale", Vector2.ONE, element_duration) \
			.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT) \
			.set_delay(i * element_delay)
	
	for i in camera_elements.size():
		_tween.tween_property(camera_elements[i], "scale", Vector2.ONE, element_duration) \
			.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT) \
			.set_delay(i * element_delay)
	
	_tween.chain().tween_property(shine, "material:shader_parameter/progress", 1.0, shine_duration) \
		.from(0.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	tweens.append(_tween)
