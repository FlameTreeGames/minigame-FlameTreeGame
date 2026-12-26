extends MinigameBase
class_name Minigamebeer

@onready var playing := false

@onready var goal := randi_range(360, 620)

@onready var grifos := [%Grifo1, %Grifo2, %Grifo3, %Grifo4]

@onready var id_grifos := {%Grifo1:0, %Grifo2:1, %Grifo3:2, %Grifo4:3}

@onready var winner := {%Grifo1:0}

@onready var win := false

const PLAYER_ACTIONS := {
	0: "p1_button",
	1: "p2_button",
	2: "p3_button",
	3: "p4_button"
}

var playerButtonIsBeingPressed : Array[bool] = [false,false,false,false]

func OnMinigameStarted() -> void:
	for i in 3:
		%Beep1.play()
		await %Beep1.finished
		await get_tree().create_timer(0.5).timeout
	%Beep2.play()
	await %Beep2.finished
	playing = true
	%Timer.start()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for grifo in grifos:
		grifo.goal = goal

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if playing:
		for playerId in PLAYER_ACTIONS:
			var action: String = PLAYER_ACTIONS[playerId]
			playerButtonIsBeingPressed[playerId] = Input.is_action_pressed(action)
		
			if Input.is_action_just_released(action) and grifos[playerId].Filling > 0:
				grifos[playerId].Filling = -1
		for grifo in grifos:
			if (843 - (500 * grifo.cerveza / 100)) < goal:
				grifo.loser = true
		%Label.text = str(roundi(%Timer.time_left))
	


func GameEnded(winner:int)-> void:
	if winner > 0:
		ScoreManager.AddVictoryToPlayer(winner)
	#Hace que no pueda recibir más input el minijuego
	StopMinigame()
	await get_tree().create_timer(1).timeout
	TransitionToNextMinigame()

func _on_timer_timeout() -> void:
	end()

func OnPlayerPressed(playerId: int) -> void:
	if playing:
		grifos[playerId].Filling = 1
	
func OnInputPlayerReleased(playerId: int) -> void:
	if playing:
		if grifos[playerId].Filling > 0:
			grifos[playerId].Filling = -1

func end() -> void:
	for grifo in grifos:
		if !grifo.loser:
			if grifo.cerveza + grifo.espuma > winner.values()[0]:
				winner = {grifo:grifo.cerveza + grifo.espuma}
			win = true
	if win: 
		GameEnded(id_grifos[winner.keys()[0]])
	else:
		GameEnded(-1)
