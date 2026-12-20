extends Node
class_name LloreriaJugador

#@onready var label: RichTextLabel = $Camino/Mano/Porcentaje
@onready var mano: PathFollow2D = $Camino/Mano
@onready var posAnimalito: Node2D = $PosAnimalito
@onready var posMatraz: Node2D = $PosMatraz
@onready var posCebolla: Node2D = $Camino/Mano/PosCebolla
@onready var bonkTimer: Timer = $Bonk
@onready var coord = get_parent() #get_tree().get_root().get_node("CoordinadorLloreria") #arreglar esta vaina
@export var retroceso: float = 0.005
@export var avance: float = 0.1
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
	#label.text = str(estado)
	if (mano.progress_ratio > 0.01):
		mano.progress_ratio -= retroceso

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
	#kill player, efectitos
	dead = true

func bonk():
	#efecto BONK en animalito
	#animalito is bonked animacion
	bonkTimer.start()
	self.is_bonked = true

func ganadore():
	print(self)
	print("is running winner")
	win = true
	animalito.ganadore()

func reportar_score():
	control_estado()
	animalito.animar(estado)
	print (self)
	if (not dead):
		score = matraz.nivel
		print ("not dead, score = " + str(score))
		
	elif (dead):
		score = 0.0
		print ("dead, score = " + str(score))
	print (score)
	return score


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
	print ("sacando matraces")
	mano.show()
	var matrazInstancia = escenaMatraz.instantiate()
	matrazInstancia.tinteJugadore = tinte
	posMatraz.add_child.call_deferred(matrazInstancia)

func _on_bonktimer_timeout():
	self.is_bonked = false

func on_tearBeat():
	if not running:
		return
	print ("TICK " + str(ticktimer))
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
