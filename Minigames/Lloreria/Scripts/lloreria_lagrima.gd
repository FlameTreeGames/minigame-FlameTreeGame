extends CharacterBody2D
# gracias al señor Guizz por el tutorial de proyectiles

@export var velocidad = 200

var dir : float
var posInicial: Vector2
var rotInicial: float

func _ready():
	global_position = posInicial
	global_rotation = rotInicial

func _physics_process(delta) -> void:
	velocity = Vector2(0, velocidad)
	move_and_slide()


func _on_expiración_timeout() -> void:
	queue_free()
