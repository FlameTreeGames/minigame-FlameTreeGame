extends Camera3D
class_name FotomatonMainCamera

enum View { CHARACTERS, SCREEN }

@export_category("Markers")
@export var characters_marker: Marker3D
@export var screen_marker: Marker3D

@export_category("Fade")
@export var fade_rect: CanvasItem
@export var fade_duration := 0.1

@export_category("Screen Effects")
@export var screen_effects: FotomatonScreenEffects

var _fade_tween: Tween


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and !event.is_echo():
		match event.keycode:
			KEY_1: move_to(View.CHARACTERS)
			KEY_2: move_to(View.SCREEN)


func move_to(view: View) -> void:
	await fade_in(fade_duration).finished
	global_transform = _get_marker(view).global_transform
	_set_visual_effects(view)
	await fade_out(fade_duration).finished


func fade_in(duration := 0.1) -> Tween:
	return _tween_fade(1.0, duration)


func fade_out(duration := 0.1) -> Tween:
	return _tween_fade(0.0, duration)


func _get_marker(view: View) -> Marker3D:
	match view:
		View.CHARACTERS: return characters_marker
		View.SCREEN: return screen_marker
	return null


func _tween_fade(target: float, duration: float) -> Tween:
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	
	_fade_tween = create_tween()
	_fade_tween.tween_property(fade_rect.material, "shader_parameter/reveal_progress", target, duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	return _fade_tween


func _set_visual_effects(view: View) -> void:
	match view:
		View.CHARACTERS:
			screen_effects.enable_effect(&"fish_eye")
		View.SCREEN:
			screen_effects.disable_effect(&"fish_eye")
