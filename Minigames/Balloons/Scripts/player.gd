extends Node2D
class_name Player

@onready var characterSlot: Node2D = $RootNode/CharacterSlot
@onready var customSlot: Node2D = $RootNode/CustomSlot
@onready var playerLabel: Label = $Control/VBoxContainer/Label

@export var character_scene: PackedScene
@export var balloon_scene: PackedScene
@export var gameover_scene: PackedScene
@export var winner_scene: PackedScene
@export var maxBlow : float = 0.5

var character: Node2D
var balloon: BalloonBase = null
var playerId : int = -1
var readyToBlow : bool = false
var eliminatedTime : float = -1;
var mirroredCharacter: bool = false

signal exploded(playerId: int)
signal playerReport(pointsResport : PointsReport)

# Called when the node enters the scene tree for the first time.
func _ready():
	character = character_scene.instantiate()
	characterSlot.add_child(character)
	character.arm_animation_finished.connect(_on_character_arm_animation_finished)

	balloon = balloon_scene.instantiate() as BalloonBase

	assert(balloon != null, "Balloon scene must inherit BalloonBase")

	add_child(balloon)
	playerLabel.label_settings = playerLabel.label_settings.duplicate()
	balloon.exploded.connect(on_exploded)
	character.set_hold_object(balloon)

func set_mirrored_character(mirrored: bool):
	mirroredCharacter = mirrored
	$Control.scale.x = -1 if mirrored else 1;
	pass

func on_exploded():
	readyToBlow = false
	play_dropdown_effect(gameover_scene)
	eliminatedTime = Time.get_ticks_usec()
	exploded.emit(playerId)

func play_dropdown_effect(scene :PackedScene) -> void:
	var playEffect = scene.instantiate()
	customSlot.add_child(playEffect)
	playEffect.set_mirrored(mirroredCharacter)
	playEffect.play_animation()

func set_player_id(id :int):
	playerId = id
	set_player_name("Player " + str(id+1))

func set_player_name(p_name : String):
	playerLabel.text = p_name

func set_player_color(color :Color):
	playerLabel.label_settings.font_color = color

func on_countdown_now():
	character.enable_arm()

func on_countdown(timeout: float):
	await get_tree().create_timer(timeout).timeout
	character.enable_arm()

func on_input_pressed():
	if ! readyToBlow:
		return
	balloon.inflate()

func on_input_release():
	balloon.stopInflate()

func on_player_request_report():
	readyToBlow = false
	on_input_release();
	playerReport.emit(PointsReport.new(playerId, balloon.get_points(), eliminatedTime, ""))

func on_player_send_winner(winnersId : Array[int]):
	if ! playerId in winnersId:
		return
		
	play_dropdown_effect(winner_scene)

func _on_character_arm_animation_finished(state: ArmState.State):
	readyToBlow = state == ArmState.State.ENABLED

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
