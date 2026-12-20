extends Control
class_name Battery

@export var cooldown_timer: Timer
@export var empty_color := Color(0.35, 0.35, 0.35)
@export var jump_height := 20.0
@export var jump_up_time := 0.1

@export_category("Audio")
@export var audio_manager: FotomatonAudioManager

@export_category("Cells")
@export var cells: Array[CanvasItem]

signal charged

const BATTERY_SFX := &"battery"


func _ready() -> void:
	set_process(false)
	cooldown_timer.timeout.connect(_on_cooldown_finished)
	

func _process(_delta: float) -> void:
	var progress := 1.0 - cooldown_timer.time_left / cooldown_timer.wait_time
	var filled := progress * cells.size()
	for i in cells.size():
		var alpha := clampf(filled - i, 0.0, 1.0)
		cells[i].modulate.a = alpha


func recharge() -> void:
	set_process(true)
	cooldown_timer.start()


func is_charged() -> bool: return cooldown_timer.is_stopped()


func _on_cooldown_finished() -> void:
	set_process(true)
	for sprite in cells:
		sprite.modulate = Color.WHITE
	audio_manager.play_sfx_by_id(BATTERY_SFX)
	charged.emit()
