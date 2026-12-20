extends Node2D


@onready var armRoot: Node2D = $Body/RootArm
@onready var itemSocket: Node2D = $Body/RootArm/Arm/Hand/BalloonSocket

@export var finalRotation: float = 142.0
@export var speedRotation: float = 1.0

var arm_threshot_rotation: Vector2 = Vector2.ZERO

var tween: Tween = null;

signal arm_animation_finished(ready: ArmState.State)

func enable_arm():
	_set_animation_arm(arm_threshot_rotation.y)

func disable_arm():
	_set_animation_arm(arm_threshot_rotation.x)

func _set_animation_arm(targetRotation: float):
	if tween and tween.is_running():
		tween.kill()

	tween = create_tween();
	tween.tween_property(armRoot,"rotation_degrees", targetRotation,speedRotation)\
	.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_on_finished_movement.bind(targetRotation))

	await tween.finished

func _on_finished_movement(targetRotation: float):
	var state: ArmState.State = (
		ArmState.State.ENABLED
		if is_equal_approx(targetRotation, arm_threshot_rotation.y)
		else ArmState.State.DISABLED
	)

	arm_animation_finished.emit(state)

func set_hold_object(item: Node2D):
	item.reparent(itemSocket, false)
	item.transform = Transform2D.IDENTITY

# Called when the node enters the scene tree for the first time.
func _ready():
	arm_threshot_rotation = Vector2(armRoot.rotation_degrees, finalRotation)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
