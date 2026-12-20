extends Timer
class_name FotomatonTimer

@export var label: Label


func _process(_delta: float) -> void:
	if is_stopped(): return
	
	label.text = format_time(time_left)
	if time_left <= 5.0:
		var t := (sin(Time.get_ticks_msec() / 1000.0 * TAU * 2) + 1.0) / 2.0
		label.modulate = Color.RED.lerp(Color(1.0, 0.6, 0.6), t)


func get_progress() -> float:
	if is_stopped():
		return 0.0
	return 1.0 - time_left / wait_time


func format_time(time: float) -> String:
	var minutes := int(time/60) % 60
	var seconds := int(time) % 60
	var miliseconds := int((time - int(time)) * 100.0)
	return "%02d:%02d:%02d" % [minutes, seconds, miliseconds]
