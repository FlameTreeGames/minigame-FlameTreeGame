extends Node2D
class_name LloreriaAnimalito

@onready var ojoIzq: Node2D = $OjoIzq
@onready var ojoDer: Node2D = $OjoDer
@onready var lagrima = load("res://Minigames/Escenas/lagrima.tscn")

@onready var ojoALlorar: Dictionary[bool, Node2D] = {
	true : ojoIzq, false : ojoDer}

var ojoBool : bool = randi() % 2 #elige un ojo para comenzar
var ojo: Node2D

func _ready() -> void:
	print(self)
	print(ojoBool)

func llorar(nodoDeOjo: Node2D):
	var instancia = lagrima.instantiate()
	instancia.dir = nodoDeOjo.rotation
	instancia.posInicial = nodoDeOjo.global_position 
	instancia.rotInicial = nodoDeOjo.rotation
	nodoDeOjo.add_child.call_deferred(instancia)

func llora_uno():
	llorar(ojoALlorar[ojoBool])
	cambia_ojo()

func lloran_dos():
	llorar(ojoIzq)
	llorar(ojoDer)

func cambia_ojo():
	ojo = ojoALlorar[ojoBool]
	print ("ojobool era "+ str(ojoBool))
	ojoBool = !ojoBool
	print ("ojobool es "+ str(ojoBool))
