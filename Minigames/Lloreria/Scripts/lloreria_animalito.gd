extends Node2D
class_name LloreriaAnimalito

@onready var ojoIzq: Node2D = $OjoIzq
@onready var ojoDer: Node2D = $OjoDer
@onready var sprite: AnimatedSprite2D = $AnimalitoSprite
@onready var coordinador: coordinadorLloreria = get_parent().get_parent().get_parent() #chapuza pero bueno
@onready var lagrima = coordinador.lagrima
@onready var brillito = coordinador.brillito
@onready var fuegoGanadore = coordinador.fuegoGanadore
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
	var fueguito = fuegoGanadore.instantiate()
	var izqWin: Node2D = $OjoIzq/OjoIzqWin
	var derWin: Node2D = $OjoDer/OjoDerWin
	self.add_child.call_deferred(fueguito)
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
