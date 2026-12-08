extends Node
class_name LloreriaJugador

@onready var label: RichTextLabel = $Camino/Mano/Porcentaje
@onready var mano: PathFollow2D = $Camino/Mano
@onready var animalito: Node2D = $Animalito
@onready var coord = get_parent()
var ticktimer: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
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
