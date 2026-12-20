extends Label

var timer : BB_GameTimer;

signal timeout

func _ready():
	timer = BB_GameTimer.new()
	add_child(timer)

func start(time: float):
	set_time(time)
	await get_tree().create_timer(1).timeout
	timer.time_updated.connect(_timer_update)
	timer.timeout.connect(timeout.emit)
	timer.start(time)

func stop():
	timer.stop()

func set_time(time: float):
	text = _get_format(time)

func _timer_update(remaining_time: float):
	set_time(remaining_time)

func _get_format(time: float)-> String:
	return "%02d" % int(ceil(time))
