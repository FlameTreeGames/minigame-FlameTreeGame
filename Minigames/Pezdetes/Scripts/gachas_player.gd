@tool
extends Control
class_name PezdetesPlayer

############# Set players por colores:
enum AVAILABLE_PLAYER_COLORS {
	BLUE = 0, GREEN = 1, PINK = 2, YELLOW = 3
}
const color_name: Array = ["blue", "green", "pink", "yellow"]
const hex_color: Array = ["56b4e9", "009e73", "cc79a7", "f0e442"]
var initial_color: Color

@export var player_color: AVAILABLE_PLAYER_COLORS:
	set(new_player_color):
		player_color = new_player_color
		color = Color.html(hex_color[new_player_color])
		if Engine.is_editor_hint() && animated_sprite: 
			animated_sprite.animation = str(color_name[player_color], "_", "eating")

var color: Color:
	set(new_color):
		initial_color = new_color
		color = new_color
		if sprite: sprite.modulate = color
##############################################3

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var gpu_particles: GPUParticles2D = $GPUParticles2D
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var pezdo_sound_player: AudioStreamPlayer = $PezdoPlayer
@onready var pezdo_burbujas_player: AudioStreamPlayer = $PezdoBurbujasPlayer
@onready var label_multiplier: Label = $LabelMultiplier
@onready var label_multiplier_text_size: int = label_multiplier.get_theme_font_size("font_size")
@onready var sprite: Sprite2D = $Sprite
@onready var label: Label = $Label
@onready var timer_farting: Timer = $TimerFarting
const WAIT_TIME: float = 200.0
var time_farting: float = 0.0

var is_active: bool


var stunned: bool = false
var trying_to_fart: bool = false

# SCORE:
signal has_new_score(score: float)
var acumulated_score: float = 0.0
var score_gain: float = 6.0
var score: int = 0:
	set(new_score):
		has_new_score.emit(new_score)
		score = new_score
		if label: label.text = str(new_score)

# Farting levels
signal new_score_multiplier(multiplier: float)
const SCORE_MULTIPLIERS: Array = [1.0, 1.5, 2.0, 3.0]
const MULTIPLIERS_JUMP_SECONDS: Array = [1.0, 2.0, 3.0, 999.9]
var multiplayer_index: int = 0:
	set(new_index):
		multiplayer_index = new_index
		if label_multiplier && !stunned:
			new_score_multiplier.emit(SCORE_MULTIPLIERS[multiplayer_index])
			label_multiplier.text = "x" + str(SCORE_MULTIPLIERS[multiplayer_index])
			label_multiplier.add_theme_font_size_override("font_size", label_multiplier_text_size + SCORE_MULTIPLIERS[multiplayer_index])

func _ready() -> void:
	player_color = player_color
	score = 0
	animation_player.play("hide_emote")

func initialize(is_player_active: bool) -> void:
	is_active = is_player_active
	self.visible = is_player_active
	sprite.modulate = color
	label.text = "0"
	
	var animation_name = str(color_name[player_color], "_", "eating")
	var frames: int = animated_sprite.sprite_frames.get_frame_count(animation_name)
	animated_sprite.frame = randi_range(0, frames - 1)
	animated_sprite.play(animation_name)
	animated_sprite.pause()
	await get_tree().create_timer(randf_range(0.0, 0.2)).timeout
	animated_sprite.play(animation_name)

func set_animation(action: String) -> void:
	animated_sprite.play(str(color_name[player_color], "_", action))

func start_farting() -> void:
	if stunned: return
	timer_farting.start(WAIT_TIME)
	set_animation("farting")
	gpu_particles.emitting = true
	var rand: float = randf_range(0.5, 1.5)
	pezdo_sound_player.pitch_scale = rand
	pezdo_burbujas_player.pitch_scale = rand
	pezdo_sound_player.play()
	pezdo_burbujas_player.play()
	sprite.modulate = Color(
						initial_color.r / 2,
						initial_color.g / 2,
						initial_color.b / 2)

func farting(delta: float, is_lobster_looking: bool) -> void:
	trying_to_fart = true
	if stunned: return
	if is_lobster_looking:
		acumulated_score = 0.0
		no_more_farting()
		TweenAnimator.ShakeNode2D(self.sprite)
		self.stun()
		return
	acumulated_score += delta * score_gain
	if _time_farting() > MULTIPLIERS_JUMP_SECONDS[multiplayer_index]:
		multiplayer_index += 1

func no_more_farting() -> void:
	trying_to_fart = false
	if !stunned && animated_sprite.animation != str(color_name[player_color], "_", "eating"):
		print("transition_to_eating")
		set_animation("transition_to_eating")
	gpu_particles.emitting = false
	score += int(acumulated_score * SCORE_MULTIPLIERS[multiplayer_index])
	acumulated_score = 0.0
	multiplayer_index = 0
	pezdo_sound_player.stop()
	pezdo_burbujas_player.stop()
	sprite.modulate = initial_color
	#print("Te has peio %s segundos" % _time_farting())
	timer_farting.stop()

func _time_farting() -> float:
	return 0.0 if timer_farting.time_left == 0 else WAIT_TIME - timer_farting.time_left

func stun() -> void:
	self.stunned = true
	animation_player.play("surprise_emote")
	set_animation("surprise")
	label_multiplier.text = "x0.0"
	new_score_multiplier.emit(0.0)
	
	label_multiplier.add_theme_color_override("font_color", Color.RED)

func no_longer_stunned() -> void:
	self.stunned = false
	label_multiplier.text = "x1.0"
	set_animation("eating")
	animation_player.play("hide_emote")
	new_score_multiplier.emit(1.0)
	label_multiplier.add_theme_color_override("font_color", Color.WHITE)
	if trying_to_fart:
		start_farting()

func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == str(color_name[player_color], "_", "transition_to_eating"):
		set_animation("eating")
