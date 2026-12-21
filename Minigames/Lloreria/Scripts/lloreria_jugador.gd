extends Node
class_name LloreriaJugador

@onready var mano: PathFollow2D = $Camino/Mano
@onready var posAnimalito: Node2D = $PosAnimalito
@onready var posMatraz: Node2D = $PosMatraz
@onready var posCebolla: Node2D = $Camino/Mano/PosCebolla
@onready var bonkTimer: Timer = $Bonk
@onready var coord = get_parent() #chapuza pero bueno
@export var retroceso: float = 0.6
@export var avance: float = 0.2
@export var limiteinferior: float = 0.4 #comienza a llorar
@export var limitemedio: float = 0.7 #llora más fuerte
@onready var estado: String = "normal" #super intestable, pero bueno

var ticktimer: int = 0
var animalito: LloreriaAnimalito
var is_bonked: bool = false
var matraz: LloreriaMatraz
var dead: bool = false
var win: bool = false
var score: float
var running: bool

func _ready() -> void:
	coord.tearBeat.connect(on_tearBeat)
	bonkTimer.timeout.connect(_on_bonktimer_timeout)

func _process(delta: float) -> void:
	if (mano.progress_ratio > 0.01):
		mano.progress_ratio -= retroceso * delta

func PressedButton() -> void:
	if running:
		if dead:
			return
		if (mano.progress_ratio + avance < 1):
			mano.progress_ratio += avance
		elif (mano.progress_ratio + avance >= 1):
			mano.progress_ratio = 1
			bonk()
	elif (!running):
		return

func comienza():
	running = true
	
func seAcabo():
	running = false
	control_estado()
	animalito.animar(estado)

	
func boom():
	dead = true

func bonk():
	TweenAnimator.ShakeNode2D(animalito, 0.3, 3)
	bonkTimer.start()
	self.is_bonked = true

func ganadore():
	win = true
	control_estado()
	animalito.ganadore()

func reportar_score():
	control_estado()
	animalito.animar(estado)
	if (not dead):
		score = matraz.nivel
		
	elif (dead):
		score = 0.0
	return score

func reportar_ontick():
	return matraz.on_tick

func control_estado():
	if dead:
		estado = "muerto"
		return
	
	if running:
		if dead:
			estado = "muerto"
		elif is_bonked:
			estado = "bonk"
		elif (mano.progress_ratio <= limiteinferior):
			estado = "normal"
		elif (mano.progress_ratio > limiteinferior):
			estado = "llora"
	
	elif (!running):
		if win:
			estado = "win"
		else:
			estado = "normal"
		animalito.animar(estado)

func crear_animalito(escenaAnimalito: PackedScene, cebolla: Sprite2D):
	var animaInstancia = escenaAnimalito.instantiate()
	if cebolla.get_parent():
		cebolla.get_parent().remove_child(cebolla)
		posCebolla.add_child(cebolla)
	
	cebolla.set_position(Vector2(0,0))
	cebolla.set_rotation(0.0)
	posAnimalito.add_child.call_deferred(animaInstancia)

func sacar_matraz(escenaMatraz: PackedScene, tinte: Color):
	mano.show()
	var matrazInstancia = escenaMatraz.instantiate()
	matrazInstancia.tinteJugadore = tinte
	posMatraz.add_child.call_deferred(matrazInstancia)

func _on_bonktimer_timeout():
	self.is_bonked = false

func on_tearBeat():
	if not running:
		return
	ticktimer += 1
	control_estado()
	animalito.animar(estado)
	if (mano.progress_ratio <= limiteinferior):
		return
	elif is_bonked:
		return
	elif (mano.progress_ratio > limiteinferior) && (mano.progress_ratio < limitemedio):
		animalito.llora_uno()
	elif (mano.progress_ratio >= limitemedio) && (mano.progress_ratio < 0.99):
		animalito.lloran_dos()
