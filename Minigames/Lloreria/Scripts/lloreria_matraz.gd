extends Node2D
class_name LloreriaMatraz

@onready var nivelPath: PathFollow2D = $Recorrido/Nivel
@onready var barra: TextureProgressBar = $Recorrido/BarraLlenado
@onready var label: RichTextLabel = $Recorrido/Nivel/Porcentaje
@export var volumenlagrima: float = 0.03

var jugador: LloreriaJugador
var nivel: float

func _ready() -> void:
	print("onready matraz")
	print(self)
	print("jugador should be")
	jugador = get_parent().get_parent() #limpiar esto please
	jugador.matraz = self

func _process(delta: float) -> void:
	self.nivel = nivelPath.progress_ratio*100
	label.text = "{0}%".format([nivel])
	#barra.value = nivelPath.progress_ratio * 100
	barra.value = nivel

func _on_area_body_entered(body: Node2D) -> void:
	if (nivelPath.progress_ratio + volumenlagrima < 1.0):
		nivelPath.progress_ratio += volumenlagrima
	
	elif (nivelPath.progress_ratio + volumenlagrima >= 1.0):
		nivelPath.progress_ratio = 1.0
		jugador.boom()
