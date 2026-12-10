extends Node
class_name LloreriaJugador

@onready var label: RichTextLabel = $Camino/Mano/Porcentaje
@onready var mano: PathFollow2D = $Camino/Mano
@onready var posAnimalito: Node2D = $PosAnimalito
@onready var coord = get_parent()
#get_tree().get_root().get_node("CoordinadorLloreria") #arreglar esta vaina

var ticktimer: int = 0
var animalito: LloreriaAnimalito

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("jugador")
	coord.tearBeat.connect(on_tearBeat)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	label.text = "{0}%".format([mano.progress_ratio*100])
	if (mano.progress_ratio > 0.01):
		mano.progress_ratio -= 0.005

func PressedButton() -> void:
	if (mano.progress_ratio < 1):
		print ("player pressed button mano + 5%")
		mano.progress_ratio += 0.1
	
func on_tearBeat():
	print ("TICK " + str(ticktimer))
	ticktimer += 1
	if (mano.progress_ratio < 0.4):
		return
	elif (mano.progress_ratio > 0.4) && (mano.progress_ratio < 0.7):
		animalito.llora_uno()
	elif (mano.progress_ratio > 0.7) && (mano.progress_ratio < 0.99):
		animalito.lloran_dos()
	#falta bonk, el limite de 100

func crear_animalito(escenaAnimalito: PackedScene):
	var animaInstancia = escenaAnimalito.instantiate()
	animaInstancia.global_position = posAnimalito.global_position 
	animaInstancia.rotation = posAnimalito.rotation
	self.add_child.call_deferred(animaInstancia)
