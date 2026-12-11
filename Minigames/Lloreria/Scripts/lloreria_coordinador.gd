extends Node
class_name coordinadorLloreria

@onready var temporizador : Timer = $Temporizador
@onready var barra_tiempo: TextureProgressBar = $Temporizador/BarraTiempo
@onready var tick: Timer = $Tick
# Gracias señor averagegodotenjoyed por el tutorial en YouTube del progress bar
# y gracias al señor Guizz por el tutorial de proyectiles
# no funciona bien lo de meter los matraces for some reason

@onready var Jugador1: LloreriaJugador = $Jugador1
@onready var Jugador2: LloreriaJugador = $Jugador2
@onready var Jugador3: LloreriaJugador = $Jugador3
@onready var Jugador4: LloreriaJugador = $Jugador4
@onready var players : Dictionary[int, LloreriaJugador] = {
	0 : Jugador1, 1 : Jugador2, 2 : Jugador3, 3 : Jugador4}

var porcentaje_de_tiempo
var current_players
var miniGameLloreria : minigameLloreria

signal tearBeat

func Initialize(miniGame : minigameLloreria) -> void:
	miniGameLloreria = miniGame
	current_players = PlayersController.GetCurrentPlayersIds()
	crear_animalitos()
	#sacar_matraces()
	temporizador.start()
	tick.start()
	
func _process(delta: float) -> void:
	if temporizador.get_time_left() > 0:
		porcentaje_de_tiempo = (
			(1 - temporizador.get_time_left() / temporizador.get_wait_time()) * 100)
		barra_tiempo.value = porcentaje_de_tiempo

func PlayerPressedButton(playerId: int) -> void:
	if (playerId in current_players):
		players[playerId].PressedButton()

func seAcabo() -> void: #id_ganador: int
	tick.stop()
	miniGameLloreria.GameEnded(calcular_ganadore())

func calcular_ganadore() -> int:
	var highest_score: float = 0.1
	var ganador_id: int = 0 #####ver el asunto de si no gana nadie klk
	var player_score: float
	for player in current_players:
		print ("player is " + str(player))
		player_score = players[player].reportar_score()
		if player_score > highest_score:
			ganador_id = player
			highest_score = player_score
			print ("es mas alto")
	print ("gana "+ str(ganador_id) + "con " +str(highest_score))
	return ganador_id


func crear_animalitos(): 
	var animalScena = load("res://Minigames/Lloreria/Escenas/animalito.tscn")
	for player in current_players:
		players[player].crear_animalito(animalScena)

func sacar_matraces(): 
	var matrazScena = load("res://Minigames/Lloreria/Escenas/matraz.tscn")
	for player in current_players:
		players[player].sacar_matraz(matrazScena)

func _on_temporizador_timeout() -> void:
	print ("se acabó el tiempo")
	tick.stop()
	barra_tiempo.hide()
	seAcabo()

func _on_tick_timeout() -> void:
	if temporizador.get_time_left() == 0:
		tick.stop()
	tearBeat.emit()
