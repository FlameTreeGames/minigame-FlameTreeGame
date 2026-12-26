extends Marker2D

@onready var pivot: Marker2D = self
@onready var item: Node2D = $Movable

@export var limits: Vector2 = Vector2(-5, 5)
@export var speed: float = 0.5
@export var points: PackedVector3Array = [
	Vector3(-63.1, -21.0, 0.38),
	Vector3(-118.78, -42, 0.65),
	Vector3(-132.51, -52, 0.83),
	# Vector3(-162.51, -63.76, 1.0),
	Vector3(-235.13, -100.65, 1.5),
	Vector3(-303, -134, 2.0)
	]

signal ballon_state_changed(state: BallonState.State)

var shape_tween: Tween
var pivot_tween: Tween

# Tween management
func _create_tween(previous: Tween, loops: bool = false) -> Tween:
	if previous and previous.is_running():
		previous.kill()

	var new_tween := create_tween()

	if loops:
		new_tween.set_loops()

	return new_tween

func _append_property(
	target_tween: Tween,
	target: Object,
	property: NodePath,
	value: Variant,
	duration: float = -1.0
) -> void:
	target_tween.tween_property(
		target,
		property,
		value,
		speed if duration < 0.0 else duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

# Shape animation
func _append_point(target_tween: Tween, index: int) -> void:
	var point: Vector3 = points[index]

	_append_property(
		target_tween,
		item,
		"position",
		Vector2(point.x, point.y)
	)

	target_tween.parallel()
	_append_property(target_tween, item, "scale", Vector2.ONE * point.z)

func _animate_points(indices: Array[int], loops: bool = false) -> void:
	if indices.is_empty():
		return

	shape_tween = _create_tween(shape_tween, loops)

	for index in indices:
		_append_point(shape_tween, index)

func animate_inflate() -> void:
	if points.size() < 2:
		return
	_animate_points(range(1, points.size()))

func animate_deflate() -> void:
	if points.size() < 2:
		return
	_animate_points(range(points.size() - 2, -1, -1))

func on_inflation_changed(level: int) -> void:
	_animate_points([level])
	if level >= 3:
		animate_balloon_loop()
	elif pivot_tween != null and pivot_tween.is_running():
		pivot_tween.kill()

func test_animate_size() -> void:
	if points.size() < 2:
		return

	var indices: Array[int] = []

	indices.append_array(range(1, points.size()))
	indices.append_array(range(points.size() - 2, -1, -1))

	_animate_points(indices, true)

func _append_rotation(target_tween: Tween, angle: float) -> void:
	_append_property(
		target_tween,
		pivot,
		"rotation_degrees",
		angle
	)


func animate_balloon_loop() -> void:
	pivot_tween = _create_tween(pivot_tween, true)

	_append_rotation(pivot_tween, limits.x)
	_append_rotation(pivot_tween, limits.y)


func test_animate_balloon_oneshot(angle: float) -> void:
	pivot_tween = _create_tween(pivot_tween)

	_append_rotation(pivot_tween, angle)


# State
func _animate_callback(state: BallonState.State) -> void:
	ballon_state_changed.emit(state)
