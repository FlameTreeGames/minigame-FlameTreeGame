extends Node2D
class_name LloreriaMatraz

@onready var nivelPath: PathFollow2D = $Recorrido/Nivel
@onready var barra: TextureProgressBar = $Recorrido/BarraLlenado
@onready var label: RichTextLabel = $Recorrido/Nivel/Porcentaje
@onready var liquidoSprite: ShaderMaterial = $Liquido.get_material()
@onready var liquido: ShaderMaterial = $Liquido.get_material()
@export var volumenlagrima: float = 0.05 #era 0.03

var jugador: LloreriaJugador
var nivel: float
var shader_min: float = -4.485
var shader_max: float = -0.291
var shader_rango: float = shader_max - shader_min

func _ready() -> void:
	print("onready matraz")
	print(self)
	print("jugador should be")
	jugador = get_parent().get_parent() #limpiar esto please
	jugador.matraz = self
	for u in liquido.shader.get_shader_uniform_list():
		print(u["name"], " : ", u["type"])

func _process(delta: float) -> void:
	self.nivel = nivelPath.progress_ratio*100
	label.text = "{0}%".format([liquido.get_shader_parameter("Liquid_Amount")])
	#barra.value = nivelPath.progress_ratio * 100
	barra.value = nivel
	liquido.set_shader_parameter("Liquid_Amount", escupir_valor())

func escupir_valor():
	return (shader_min + (shader_rango) * nivelPath.progress_ratio)

func _on_area_body_entered(body: Node2D) -> void:
	body.queue_free()
	if (nivelPath.progress_ratio + volumenlagrima < 1.0):
		nivelPath.progress_ratio += volumenlagrima
	
	elif (nivelPath.progress_ratio + volumenlagrima >= 1.0):
		nivelPath.progress_ratio = 1.0
		jugador.boom()
