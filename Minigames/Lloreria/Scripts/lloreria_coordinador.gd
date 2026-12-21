extends Node
class_name coordinadorLloreria

@onready var temporizador : Timer = $Temporizador
@onready var barra_de_tiempo: TextureRect = $Temporizador/BarraDeTiempo
@onready var timer_material: Material = barra_de_tiempo.get_material()
@onready var tick: Timer = $Tick

@onready var players : Dictionary[int, LloreriaJugador] = {
	0 : $Jugador1, 1 : $Jugador2, 2 : $Jugador3, 3 : $Jugador4}

@onready var colores : Dictionary[int, Color] = {
	0 : Color(0.8, 0.475, 0.655, 1.0), 1 : Color(0.337, 0.706, 0.914, 1.0), 
	2 : Color(0.0, 0.62, 0.451, 1.0), 3 : Color(0.941, 0.894, 0.259, 1.0)}

@onready var marta = "res://Minigames/Lloreria/Escenas/marta.tscn"
@onready var perro = "res://Minigames/Lloreria/Escenas/perro.tscn"
@onready var rana = "res://Minigames/Lloreria/Escenas/rana.tscn"
@onready var zorro = "res://Minigames/Lloreria/Escenas/zorro.tscn"
@onready var animalitos : Array[String] = [marta, perro, rana, zorro]

@onready var cebollas : Array[Sprite2D] = [$Cebollas/CebaBlanca, $Cebollas/CebaRoja, 
$Cebollas/CebaVerde]
@onready var pollo: Sprite2D = $Cebollas/Pollo

@onready var lagrima = load("res://Minigames/Lloreria/Escenas/lagrima.tscn")
@onready var brillito = load("res://Minigames/Lloreria/Escenas/vfx_brillito_ojos.tscn")
@onready var fuegoGanadore = load("res://Minigames/Lloreria/Escenas/vfx_ganadore.tscn")

var porcentaje_de_tiempo
var current_players
var miniGameLloreria : minigameLloreria
var acabando: bool = false

signal tearBeat

func Initialize(miniGame : minigameLloreria) -> void:
	miniGameLloreria = miniGame
	for player in current_players:
		players[player].comienza()
		$Escuchador/Musiquita.play(16.8)
	temporizador.start()
	tick.start()
	
func _process(delta: float) -> void:
	if temporizador.get_time_left() > 0:
		porcentaje_de_tiempo = (
			(1 - temporizador.get_time_left() / temporizador.get_wait_time()))
		timer_material.set_shader_parameter("DissolveValue", porcentaje_de_tiempo)
		if porcentaje_de_tiempo > 0.70 && !acabando:
			$vfx/vfx_fuego_tiempo.set_emitting(true)
			acabando = true

func PlayerPressedButton(playerId: int) -> void:
	if (playerId in current_players):
		players[playerId].PressedButton()

func last_one_standing() -> bool:
	var still_standing = []
	for player in current_players:
		if (players[player].dead == false):
			still_standing.append(player)
	return (still_standing.size() == 1)

func seAcabo() -> void:
	tick.stop()
	var tween_out = get_tree().create_tween()
	tween_out.tween_property($Escuchador/Musiquita, "volume_db", -50, 4)
	for player in current_players:
		players[player].seAcabo()
	var ganadore = calcular_ganadore()
	if !(ganadore == null):
		players[ganadore].ganadore()
		$Escuchador/Yay.play()
	await get_tree().create_timer(1).timeout
	miniGameLloreria.GameEnded(ganadore)

func calcular_ganadore():
	var highest_score: float = 0.01
	var ganador_id = null
	var player_score: float
	var lowest_tick
	for player in current_players:
		player_score = players[player].reportar_score()
		if player_score > highest_score:
			ganador_id = player
			highest_score = player_score
			lowest_tick = players[player].reportar_ontick()
		elif player_score == highest_score:
			var player_ontick = players[player].reportar_ontick()
			if (player_ontick < lowest_tick):
				ganador_id = player
				highest_score = player_score
				lowest_tick = player_ontick
	return ganador_id

func crear_animalitos(): 
	var animalScena: PackedScene
	var direccion: String
	var cebolla: Sprite2D
	for player in current_players:
		direccion = animalitos.pick_random()
		animalitos.erase(direccion)
		animalScena = load(direccion)
		if (direccion == perro):
			players[player].crear_animalito(animalScena, pollo)
		else:
			cebolla = cebollas.pick_random()
			cebollas.erase(cebolla)
			players[player].crear_animalito(animalScena, cebolla)

func sacar_matraces(): 
	var matrazScena = load("res://Minigames/Lloreria/Escenas/matraz.tscn")
	for player in current_players:
		players[player].sacar_matraz(matrazScena, colores[player])

func _on_temporizador_timeout() -> void:
	tick.stop()
	seAcabo()

func _on_tick_timeout() -> void:
	if temporizador.get_time_left() == 0:
		tick.stop()
	if last_one_standing():
		temporizador.stop()
		seAcabo()
	tearBeat.emit()
