extends Node

@export var finalCrossScale : float = 15.0
@export var defaultDelay : float = 0.5

func _ready():
	self.modulate.a = 0.0

func play_animation():
	play_animation_custom_delay(defaultDelay)

func play_animation_custom_delay(delay: float) -> void:
	await get_tree().create_timer(delay).timeout
	var new_tween := create_tween()
	new_tween.set_parallel(true)
	new_tween.set_trans(Tween.TRANS_BACK)
	new_tween.set_ease(Tween.EASE_OUT)

	new_tween.tween_property(
		self,
		"modulate:a",
		1.0,
		0.4
	)

	new_tween.tween_property(
		self,
		"scale",
		Vector2(finalCrossScale,finalCrossScale),
		0.6)
	
func set_mirrored(mirrored: bool)->void:
	get_child(0).scale.x *= -1 if mirrored else 1;
	pass