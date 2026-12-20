extends Node
class_name PosesManager

@export var current_pose_timer: Timer
@export var minigame_timer: FotomatonTimer
@export var target_pose_item: TargetPose
## weight / (weight + N - 1)
@export_range(1.0, 20.0, 0.1) var target_pose_weight := 3.0
@export var poses_array: Array[PoseInfo]

@export_category("Characters")
@export var marmor_character: FotomatonCharacter
@export var runa_character: FotomatonCharacter
@export var start_interval := 1.5
@export var end_interval := 0.4
@export var speed_curve: Curve

@export_category("UI")
@export var target_pose_image: TextureRect

var _target_pose: PoseInfo
var _current_pose: PoseInfo

var _rng = RandomNumberGenerator.new()


func start() -> void:
	current_pose_timer.one_shot = true
	current_pose_timer.timeout.connect(_on_pose_timer_timeout)
	
	select_next_target_pose()
	_change_current_pose()
	_schedule_next_pose()


func is_desired_pose() -> bool:
	if !_current_pose or !_target_pose:
		return false
	return _current_pose.name == _target_pose.name


func select_next_target_pose() -> void:
	var candidates := poses_array.filter(func(p: PoseInfo): return p != _target_pose)
	if candidates.is_empty():
		candidates = poses_array
	_target_pose = candidates[_rng.randi_range(0, candidates.size() - 1)]
	target_pose_item.change(_target_pose.sketch)


func _on_pose_timer_timeout() -> void:
	_change_current_pose()
	_schedule_next_pose()


func _change_current_pose() -> void:
	var weights := PackedFloat32Array()
	for pose in poses_array:
		weights.append(target_pose_weight if pose == _target_pose else 1.0)
	_current_pose = poses_array[_rng.rand_weighted(weights)]
	marmor_character.set_pose(_current_pose)
	runa_character.set_pose(_current_pose)


func _schedule_next_pose() -> void:
	var t := minigame_timer.get_progress()
	if speed_curve:
		t = speed_curve.sample(t)
	current_pose_timer.start(lerpf(start_interval, end_interval, t))
