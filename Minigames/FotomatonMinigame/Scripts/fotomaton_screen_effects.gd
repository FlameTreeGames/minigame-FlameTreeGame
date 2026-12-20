extends CanvasLayer
class_name FotomatonScreenEffects

@export var effects: Dictionary[StringName, CanvasItem]


func enable_effect(effect: StringName) -> void:
	if effects.has(effect):
		effects.get(effect).visible = true


func disable_effect(effect: StringName) -> void:
	if effects.has(effect):
		effects.get(effect).visible = false
