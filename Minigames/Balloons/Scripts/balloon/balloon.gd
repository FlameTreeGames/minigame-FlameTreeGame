extends BalloonBase

@onready var balloonView  = $Pivot

## TODO: MAKE THESE POINTS MAKE SENSE
const INFLATION_THRESHOLDS := [10, 20, 30, 40]
const MAX_SECONDS : float = 7
const POINTS_BY_SECONDS : int = 14
const MAX_POINTS_BY_BLOW : int = 25
const MAX_VALUE : int = 50
const DEFLATING_POINTS_BY_SECONDS : int = 2
const DEFLATING_INITIAL_TIMEOUT : float = 0.5
const DEFLATING_TIMEOUT : float = 0.2

var startDeflateTimer: Timer
var deflateTimer: Timer
var ballonState : BallonState.State = BallonState.State.INITAL
var blowing: bool = false
var registeredPoints : int = 0;
var currentBlowTime : float = 0;
var currentPoints : int = 0;
var current_step: int = -1

func on_ballon_state_changed(state : BallonState.State):
	pass

signal inflation_stage_changed(stage: int)

func _ready():
	startDeflateTimer = Timer.new()
	startDeflateTimer.one_shot = true
	startDeflateTimer.timeout.connect(createDeflateTimer)

	deflateTimer = Timer.new()
	deflateTimer.one_shot = false
	deflateTimer.wait_time = DEFLATING_POINTS_BY_SECONDS
	deflateTimer.timeout.connect(deflate)
	inflation_stage_changed.connect(balloonView.on_inflation_changed)

	add_child(startDeflateTimer)
	add_child(deflateTimer)
	pass # Replace with function body.

func createDeflateTimer():
	deflateTimer.start(DEFLATING_TIMEOUT)
	
func stopInflate() -> void:
	print("current points: "+ str(currentPoints))
	registeredPoints += currentPoints
	blowing = false
	currentPoints = 0
	currentBlowTime = 0
	## DISABLE FOR DEACTIVATE DEINFLATE MECHANIC
	startDeflateTimer.start(DEFLATING_INITIAL_TIMEOUT)

func inflate() -> void:
	deflateTimer.stop()
	blowing = true

func deflate() -> void:
	if not registeredPoints > 0:
		deflateTimer.stop()
		return
	
	registeredPoints -= DEFLATING_POINTS_BY_SECONDS
	evaluate()	

func evaluate() -> void:
	var total_points := registeredPoints + currentPoints
	var new_step := 0

	for threshold in INFLATION_THRESHOLDS:
		if total_points > threshold:
			new_step += 1
		else:
			break

	if current_step != new_step:
		current_step = new_step
		inflation_stage_changed.emit(current_step)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if ! blowing or isExploded:
		return

	currentBlowTime = minf(currentBlowTime + delta, MAX_SECONDS)
	currentPoints = roundi(POINTS_BY_SECONDS * currentBlowTime)

	evaluate()
	
	if (registeredPoints + currentPoints) >= MAX_VALUE:
		print("Explode!")
		explode()

func explode() -> void:
	startDeflateTimer.stop()
	deflateTimer.stop()
	balloonView.queue_free()
	super.explode()

func get_points() -> int:
	return (registeredPoints + currentPoints)

### TEST THINGIES
func test_pivot_rotation() -> void:
	balloonView.animate_balloon_loop()

func test_rotation() -> void:
	balloonView.test_rotation()

func test_inflate() -> void:
	balloonView.test_animate_size()
