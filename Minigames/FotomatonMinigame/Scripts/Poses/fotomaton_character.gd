extends Node
class_name FotomatonCharacter

@export var character_name: StringName
@export var anim: AnimationPlayer
@export var face_mesh: MeshInstance3D

const _face_texture_index: Dictionary[StringName, int] = {
	&"idle": 0,
	&"angry": 4,
	&"happy": 12,
	&"sleepy": 2,
	&"surprise": 8
}


func _ready() -> void:
	_set_pose_by_name(&"idle")


func set_pose(pose: PoseInfo) -> void:
	_set_pose_by_name(pose.name)


func _set_pose_by_name(pose: StringName) -> void:
	var expression: int = _face_texture_index.get(pose)
	face_mesh.set_instance_shader_parameter("expression", expression)
	anim.play(_get_animation_name(pose))



func _get_animation_name(pose: StringName) -> StringName:
	return character_name + "_" + pose
