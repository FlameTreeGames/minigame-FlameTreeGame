extends Node2D

@onready var Filling := 0
@onready var cerveza := -10.0
@onready var espuma := 0.0

@onready var loser := false

@onready var height := 500

@onready var goal := 300.0

@onready var current_beer := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	%Goal3.position.y = goal
	if cerveza > 0:
		%ProgressBar3.value = cerveza + espuma
		%Cerveza3.size.y = cerveza * height / 100
		%Espuma3.size.y = (cerveza + espuma) * height / 100

	if !loser:
		if Filling == 1:
			%BeerParticles3.emitting = true
			fill()
		if Filling == -1:
			%BeerParticles3.emitting = false
			empty()
	else:
		%BeerParticles3.emitting = false
		lost()
	#print('Cerveza: ', cerveza, ', Espuma: ', espuma, ', Total: ', %Progress.value)
		
func fill() -> void:
	if %ProgressBar3.value < 99.7:
		cerveza += 0.2
		current_beer += 0.2
		if current_beer > 1:
			espuma += 0.1
	else:
		loser = true

func empty() -> void:
	if current_beer >= 1.0:
		current_beer -= 1
	else:
		current_beer = 0
	if espuma > 0 and current_beer <= 0:
		espuma -= 0.1
	elif current_beer > 0:
		espuma += 0.1
		
func lost() -> void:
	%Lost3.visible = true
