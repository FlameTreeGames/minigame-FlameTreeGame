extends Node
class_name ServingFoodInitialAnimation

@export var texto1: Label
@export var texto2: Label
@export var texto3: Label
@export var background: ColorRect
var originalSizeTexto1 : Vector2
var originalSizeTexto2 : Vector2
var originalSizeTexto3 : Vector2

func _ready() -> void:
	originalSizeTexto1 = texto1.scale
	texto1.scale = Vector2.ZERO
	originalSizeTexto2 = texto2.scale
	texto2.scale = Vector2.ZERO	
	originalSizeTexto3 = texto3.scale
	texto3.scale = Vector2.ZERO

func Animation1() -> void:
	TweenAnimator.ScaleAndPunchControNode(texto1,originalSizeTexto1,originalSizeTexto1 * 1.1,0.3)

func Animation2() -> void:
	TweenAnimator.ScaleAndPunchControNode(texto2,originalSizeTexto2,originalSizeTexto2 * 1.1,0.3)

func Animation3() -> void:
	TweenAnimator.ScaleAndPunchControNode(texto3,originalSizeTexto3,originalSizeTexto3 * 1.1,0.3)

func FinishAnimation() -> void:
	texto1.hide()
	texto2.hide()
	texto3.hide()
	background.hide()
	
