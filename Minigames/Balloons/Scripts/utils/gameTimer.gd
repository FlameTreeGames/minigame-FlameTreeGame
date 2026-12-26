class_name BB_GameTimer
extends Node

signal time_updated(remaining_time: float)
signal timeout

var duration: float = 0.0
var remaining_time: float = 0.0

var _timer: Timer
var _running: bool = false

func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = false
	_timer.wait_time = 0.1
	_timer.timeout.connect(_on_timer_tick)

	add_child(_timer)


func start(time: float) -> void:
	duration = time
	remaining_time = time
	_running = true

	time_updated.emit(remaining_time)
	_timer.start()


func stop() -> void:
	_running = false
	_timer.stop()


func _on_timer_tick() -> void:
	if not _running:
		return

	remaining_time -= _timer.wait_time

	if remaining_time <= 0.0:
		remaining_time = 0.0
		stop()

		time_updated.emit(remaining_time)
		timeout.emit()
		return

	time_updated.emit(remaining_time)
