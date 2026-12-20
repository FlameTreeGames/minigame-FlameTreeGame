extends AnimatedSprite2D

@onready var penguins_minigame_manager: Node = $"../.."
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

var step_right: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play("default")
	penguins_minigame_manager.player_stepped.connect(_play_step_animation)

func _play_step_animation(player_id, success) -> void:
	speed_scale = 1.0 / penguins_minigame_manager.time_between_steps
	if player_id != 3:
		return
	if success:
		if step_right:
			play("step_right")
		else:
			play("step_left")
	else:
		play("bonk")
		audio_stream_player.play()
	step_right = !step_right
