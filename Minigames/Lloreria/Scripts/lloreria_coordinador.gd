extends Node
class_name coordinadorLloreria

@onready var temporizador : Timer = $Temporizador
@onready var barra_tiempo: TextureProgressBar = $Temporizador/BarraTiempo
@onready var tick: Timer = $Tick
@onready var porcentaje_de_tiempo
#Gracias señor averagegodotenjoyed por el tutorial en YouTube <3
# crear los animalitos

#@onready var animalitoEscena = load("res://Minigames/Lloreria/Escenas/animalito.tscn")

@onready var Jugador1: LloreriaJugador = $Jugador1
@onready var Jugador2: LloreriaJugador = $Jugador2
@onready var Jugador3: LloreriaJugador = $Jugador3
@onready var Jugador4: LloreriaJugador = $Jugador4
@onready var players : Dictionary[int, LloreriaJugador] = {
	0 : Jugador1, 1 : Jugador2, 2 : Jugador3, 3 : Jugador4}

var current_players
var miniGameLloreria : minigameLloreria

signal tearBeat
	
func _ready() -> void:
	print ("coord")

func Initialize(miniGame : minigameLloreria) -> void:
	miniGameLloreria = miniGame
	current_players = PlayersController.GetCurrentPlayersIds()
	crear_animalitos()
	temporizador.start()
	tick.start()
	
func _process(delta: float) -> void:
	if temporizador.get_time_left() > 0:
		porcentaje_de_tiempo = (
			(1 - temporizador.get_time_left() / temporizador.get_wait_time()) * 100
			)
		barra_tiempo.value = porcentaje_de_tiempo
	

func PlayerPressedButton(playerId: int) -> void:
	print("player is" + str(playerId))
	print("current players is" + str(current_players))
	print("player in current_players is" + str((playerId in current_players)))
	if (playerId in current_players):
		players[playerId].PressedButton()

func seAcabo() -> void: #id_ganador: int
	miniGameLloreria.GameEnded(0)
	tick.stop()

func crear_animalitos(): 
	var animalScena = load("res://Minigames/Lloreria/Escenas/animalito.tscn")
	for player in current_players:
		players[player].crear_animalito(animalScena)

func _on_temporizador_timeout() -> void:
	print ("se acabó el tiempo")
	tick.stop()
	barra_tiempo.hide()
	seAcabo()

func _on_tick_timeout() -> void:
	if temporizador.get_time_left() == 0:
		tick.stop()
	tearBeat.emit()
