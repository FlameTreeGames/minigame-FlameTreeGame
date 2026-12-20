extends TextureRect
class_name TargetPose

@export_category("Interference animation")
@export var fade_in := 0.15
@export var fade_out := 0.25
@export var wait_time := 0.1

var _tween: Tween


func _ready() -> void:
	material.set_shader_parameter(&"interference", 1.0)


func change(pose_tex: Texture) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	
	_tween = create_tween()
	_tween.tween_property(material, "shader_parameter/interference", 1.0, fade_in)
	_tween.tween_callback(func(): texture = pose_tex)
	_tween.tween_interval(wait_time)
	_tween.tween_property(material, "shader_parameter/interference", 0.0, fade_out)
