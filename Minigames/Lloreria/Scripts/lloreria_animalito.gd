extends Node2D
class_name LloreriaAnimalito

@onready var ojoIzq: Node2D = $OjoIzq
@onready var ojoDer: Node2D = $OjoDer
@onready var sprite: AnimatedSprite2D = $AnimalitoSprite
@onready var lagrima = load("res://Minigames/Lloreria/Escenas/lagrima.tscn")
@onready var brillito = load("res://Minigames/Lloreria/Escenas/vfx_brillito_ojos.tscn")
@onready var ojoALlorar: Dictionary[bool, Node2D] = {
	true : ojoIzq, false : ojoDer}

var ojoBool : bool = randi() % 2 #elige un ojo para comenzar
var ojo: Node2D

func _ready() -> void:
	print(self)
	get_parent().get_parent().animalito = self #chapuza

func animar(estadoAnimalito):
	sprite.play(estadoAnimalito)

func llorar(nodoDeOjo: Node2D):
	var instancia = lagrima.instantiate()
	instancia.dir = nodoDeOjo.rotation
	instancia.posInicial = nodoDeOjo.global_position 
	instancia.rotInicial = nodoDeOjo.rotation
	nodoDeOjo.add_child.call_deferred(instancia)

func ganadore():
	var brilloIzq = brillito.instantiate()
	var brilloDer = brillito.instantiate()
	var izqWin: Node2D = $OjoIzq/OjoIzqWin
	var derWin: Node2D = $OjoDer/OjoDerWin
	$"../../../vfx/vfx_ganadore".global_position = self.global_position
	izqWin.add_child.call_deferred(brilloIzq)
	derWin.add_child.call_deferred(brilloDer)

func llora_uno():
	llorar(ojoALlorar[ojoBool])
	cambia_ojo()

func lloran_dos():
	llorar(ojoIzq)
	llorar(ojoDer)

func cambia_ojo():
	ojo = ojoALlorar[ojoBool]
	ojoBool = !ojoBool
