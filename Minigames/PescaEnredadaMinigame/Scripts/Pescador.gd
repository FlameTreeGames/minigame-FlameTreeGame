@tool
extends CharacterBody2D

@export var flecha: Sprite2D
@export var ID: int
var target: float

func _ready() -> void:
	if not Engine.is_editor_hint():
		$Area2D.set_collision_layer_value(ID+1, true)
		$Area2D.set_collision_mask_value(ID+1, true)
		$Ropa.self_modulate = flecha.self_modulate
		flecha.visible = false
		flecha.position.y = 0
	if PlayersController.activePlayers[ID] == false:
		visible = false
func _process(_delta: float) -> void:
	if Engine.is_editor_hint() and flecha != null and $Ropa.self_modulate != flecha.self_modulate:
		$Ropa.self_modulate = flecha.self_modulate
	else:
		move_and_slide()

func Moverse():
	Caminar()
	flecha.visible = true
	match ID:
		0: $"../..".ocupada1 = 0
		1: $"../..".ocupada2 = 0
		2: $"../..".ocupada3 = 0
		3: $"../..".ocupada4 = 0
	MoverFlecha()
	while flecha.position.x == $"../..".ocupada1\
	or flecha.position.x == $"../..".ocupada2\
	or flecha.position.x == $"../..".ocupada3\
	or flecha.position.x == $"../..".ocupada4:
		MoverFlecha()
	match ID:
		0: $"../..".ocupada1 = flecha.position.x
		1: $"../..".ocupada2 = flecha.position.x
		2: $"../..".ocupada3 = flecha.position.x
		3: $"../..".ocupada4 = flecha.position.x

func MoverFlecha():
	flecha.position.y = 44
	flecha.position.x += 213
	if flecha.position.x > 1800:
		flecha.position.x = 214
	if flecha.position.x == 214:
		target = $"../Cañas/Caña1/CollisionShape2D".global_position.x
	if flecha.position.x == 427:
		target = $"../Cañas/Caña2/CollisionShape2D".global_position.x
	if flecha.position.x == 640:
		target = $"../Cañas/Caña3/CollisionShape2D".global_position.x
	if flecha.position.x == 853:
		target = $"../Cañas/Caña4/CollisionShape2D".global_position.x
	if flecha.position.x == 1066:
		target = $"../Cañas/Caña5/CollisionShape2D".global_position.x
	if flecha.position.x == 1279:
		target = $"../Cañas/Caña6/CollisionShape2D".global_position.x
	if flecha.position.x == 1492:
		target = $"../Cañas/Caña7/CollisionShape2D".global_position.x
	if flecha.position.x == 1705:
		target = $"../Cañas/Caña8/CollisionShape2D".global_position.x
	if target > global_position.x:
		$Cuerpo.flip_h = true
		$Ropa.flip_h = true
#		Ajustar la velocidad de los pescadores
		velocity.x = 500
	else:
		velocity.x = -500
		$Ropa.flip_h = false
		$Cuerpo.flip_h = false

func _on_area_2d_area_entered(_area: Area2D) -> void:
	Idle()
	velocity.x = 0
	if position.x > 960: 
		$Ropa.flip_h = true
		$Cuerpo.flip_h = true
	else:
		$Cuerpo.flip_h = false
		$Ropa.flip_h = false
func Caminar():
	$Cuerpo.play("Caminar")
	$Ropa.play("Caminar")


func Idle():
	$Cuerpo.play("Idle")
	$Ropa.play("Idle")
