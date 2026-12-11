extends Node
class_name LloreriaJugador

@onready var label: RichTextLabel = $Camino/Mano/Porcentaje
@onready var mano: PathFollow2D = $Camino/Mano
@onready var posAnimalito: Node2D = $PosAnimalito
@onready var posMatraz: Node2D = $PosMatraz
@onready var bonkTimer: Timer = $Bonk
@onready var coord = get_parent() #get_tree().get_root().get_node("CoordinadorLloreria") #arreglar esta vaina
@export var retroceso: float = 0.005
@export var avance: float = 0.1

var ticktimer: int = 0
var animalito: LloreriaAnimalito
var is_bonked: bool = false
var matraz: LloreriaMatraz
var dead: bool = false
var score: float

func _ready() -> void:
	coord.tearBeat.connect(on_tearBeat)
	bonkTimer.timeout.connect(_on_bonktimer_timeout)

func _process(delta: float) -> void:
	label.text = "{0}%".format([mano.progress_ratio*100])
	if (mano.progress_ratio > 0.01):
		mano.progress_ratio -= retroceso

func PressedButton() -> void:
	if (dead):
		return
	if (mano.progress_ratio + avance < 1):
		mano.progress_ratio += avance
	elif (mano.progress_ratio + avance >= 1):
		mano.progress_ratio = 1
		bonk()

func boom():
	#kill player, efectitos
	dead = true

func bonk():
	#efecto BONK en animalito
	#animalito is bonked animacion
	bonkTimer.start()
	self.is_bonked = true

func reportar_score():
	print (self)
	if (not dead):
		score = matraz.nivel
		print ("not dead, score = " + str(score))
		
	elif (dead):
		score = 0.0
		print ("dead, score = " + str(score))
	print (score)
	return score

func crear_animalito(escenaAnimalito: PackedScene):
	var animaInstancia = escenaAnimalito.instantiate()
	animaInstancia.global_position = posAnimalito.global_position 
	animaInstancia.rotation = posAnimalito.rotation
	self.add_child.call_deferred(animaInstancia)

func sacar_matraz(escenaMatraz: PackedScene):
	print ("sacando matraces")
	var matrazInstancia = escenaMatraz.instantiate()
	matrazInstancia.global_position = posMatraz.global_position 
	matrazInstancia.rotation = posMatraz.rotation
	posMatraz.add_child.call_deferred(matrazInstancia)
	print (posMatraz)

func _on_bonktimer_timeout():
	self.is_bonked = false

func on_tearBeat():
	print ("TICK " + str(ticktimer))
	ticktimer += 1
	if (mano.progress_ratio < 0.4):
		return
	elif (mano.progress_ratio > 0.4) && (mano.progress_ratio < 0.7) && (!is_bonked):
		animalito.llora_uno()
	elif (mano.progress_ratio > 0.7) && (mano.progress_ratio < 0.99) && (!is_bonked):
		animalito.lloran_dos()
