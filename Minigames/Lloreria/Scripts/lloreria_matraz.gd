extends Node2D
class_name LloreriaMatraz

@onready var nivelPath: PathFollow2D = $Recorrido/Nivel
@onready var liquido: ShaderMaterial = $Liquido.get_material()
@export var volumenlagrima: float = 0.05 #era 0.03

var jugador: LloreriaJugador
var nivel: float
var on_tick: int #en caso de empate devuelve el tick para comparar quien lo hizo antes
var shader_min: float = -4.485
var shader_max: float = -0.291
var shader_rango: float = shader_max - shader_min
var tinteJugadore: Color
var boomed = false

func _ready() -> void:
	jugador = get_parent().get_parent() #limpiar esto please, ta feo
	jugador.matraz = self
	liquido.set_shader_parameter("Tint", tinteJugadore)
	

func _process(delta: float) -> void:
	self.nivel = nivelPath.progress_ratio*100
	liquido.set_shader_parameter("Liquid_Amount", escupir_valor())
	liquido.set_shader_parameter("Texture_Transitions", (nivel-10)/100)

func boom():
	$Liquido.hide()
	var humoScena = load("res://Minigames/Lloreria/Escenas/vfx_humo.tscn")
	var humoInstancia = humoScena.instantiate()
	self.add_child.call_deferred(humoInstancia)
	humoInstancia.set_emitting(true)
	$Crack.play()
	$Poof.play()
	$MatrazRoto.show()

func escupir_valor(): #tira un valor proporcional dentro del rango del shader
	return (shader_min + (shader_rango) * nivelPath.progress_ratio)

func _on_area_body_entered(body: Node2D) -> void:
	body.queue_free()
	if not jugador.running:
		return
	if (nivelPath.progress_ratio + volumenlagrima < 1.0):
		nivelPath.progress_ratio += volumenlagrima
		on_tick = jugador.ticktimer
	
	elif (nivelPath.progress_ratio + volumenlagrima >= 1.0):
		nivelPath.progress_ratio = 1.0
		if not boomed:
			boomed = true
			boom()
			jugador.boom()
