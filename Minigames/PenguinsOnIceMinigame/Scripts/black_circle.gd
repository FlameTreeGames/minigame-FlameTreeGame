extends Node2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer

func start_anim_player() -> void:
	anim_player.play("start")
