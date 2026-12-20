extends MinigameBase
class_name MinijuegoPescaEnredada
var anzuelo: int
var ocupada1: int
var ocupada2: int
var ocupada3: int
var ocupada4: int
var movible: bool
var ganador: int
@export var tiempo: int = 10

func _ready() -> void:
	ganador = -1
	movible = false
	$Todo/Crono.text = str(tiempo)
	$Todo/Cuerdas/Cuerdas1.play(str(randi_range(1,8)))
	$Todo/Cuerdas/Cuerdas2.play(str(randi_range(1,8)))
	$Todo/Cuerdas/Cuerdas3.play(str(randi_range(1,8)))
	$Todo/Cuerdas/Cuerdas4.play(str(randi_range(1,8)))
	anzuelo = randi_range(1,8)
	if anzuelo < 5:
		$Todo/Anzuelos/Anzuelo1.flip_h = true
		$Todo/Anzuelos/Anzuelo2.flip_h = true
		$Todo/Anzuelos/Anzuelo3.flip_h = true
		$Todo/Anzuelos/Anzuelo4.flip_h = true
		$Todo/Anzuelos/Anzuelo5.flip_h = true
		$Todo/Anzuelos/Anzuelo6.flip_h = true
		$Todo/Anzuelos/Anzuelo7.flip_h = true
		$Todo/Anzuelos/Anzuelo8.flip_h = true
		$Todo/Pez.flip_h = false

func OnMinigameStarted() -> void:
	$Sonidos/Agua.play()
	$"Todo/Pez/Animación entrar".play(str(anzuelo))
	determinarCañaBuena($Todo/Cuerdas/Cuerdas4)
	determinarCañaBuena($Todo/Cuerdas/Cuerdas3)
	determinarCañaBuena($Todo/Cuerdas/Cuerdas2)
	determinarCañaBuena($Todo/Cuerdas/Cuerdas1)
	await get_tree().create_timer(0.1).timeout
	$"Sonidos/Música".play()
	await get_tree().create_timer(1.6).timeout
	$Sonidos/Mordisco.play()

func GameEnded(winner:int)-> void:
	if ganador != -1:
		ScoreManager.AddVictoryToPlayer(winner)
	StopMinigame()
	await get_tree().create_timer(1).timeout
	TransitionToNextMinigame()


func OnPlayerPressed(playerId: int) -> void:
	if movible == true:
		match playerId:
			0:
				$Todo/Pescador0.Moverse()
			1:
				$Todo/Pescador1.Moverse()
			2:
				$Todo/Pescador2.Moverse()
			3:
				$Todo/Pescador3.Moverse()

func determinarCañaBuena(Cuerdas: AnimatedSprite2D):
	match Cuerdas.animation:
		"1":
			match anzuelo: 
				1: anzuelo = 4
				2: anzuelo = 5
				3: anzuelo = 8
				4: anzuelo = 3
				5: anzuelo = 7
				6: anzuelo = 6
				7: anzuelo = 1
				8: anzuelo = 2
		"2":
			match anzuelo: 
				1: anzuelo = 2
				2: anzuelo = 7
				3: anzuelo = 6
				4: anzuelo = 5
				5: anzuelo = 1
				6: anzuelo = 3
				7: anzuelo = 4
				8: anzuelo = 8
		"3":
			match anzuelo: 
				1: anzuelo = 5
				2: anzuelo = 2
				3: anzuelo = 1
				4: anzuelo = 8
				5: anzuelo = 4
				6: anzuelo = 7
				7: anzuelo = 6
				8: anzuelo = 3
		"4":
			match anzuelo: 
				1: anzuelo = 7
				2: anzuelo = 3
				3: anzuelo = 4
				4: anzuelo = 2
				5: anzuelo = 6
				6: anzuelo = 1
				7: anzuelo = 8
				8: anzuelo = 5
		"5":
			match anzuelo: 
				1: anzuelo = 1
				2: anzuelo = 6
				3: anzuelo = 5
				4: anzuelo = 4
				5: anzuelo = 8
				6: anzuelo = 2
				7: anzuelo = 3
				8: anzuelo = 7
		"6":
			match anzuelo: 
				1: anzuelo = 3
				2: anzuelo = 8
				3: anzuelo = 7
				4: anzuelo = 1
				5: anzuelo = 5
				6: anzuelo = 4
				7: anzuelo = 2
				8: anzuelo = 6
		"7":
			match anzuelo: 
				1: anzuelo = 8
				2: anzuelo = 4
				3: anzuelo = 2
				4: anzuelo = 6
				5: anzuelo = 3
				6: anzuelo = 5
				7: anzuelo = 7
				8: anzuelo = 1
		"8":
			match anzuelo: 
				1: anzuelo = 6
				2: anzuelo = 1
				3: anzuelo = 3
				4: anzuelo = 7
				5: anzuelo = 2
				6: anzuelo = 8
				7: anzuelo = 5
				8: anzuelo = 4


func _on_animación_entrar_animation_finished(anim_name: StringName) -> void:
	if anim_name != "RESET":
		movible = true
		await get_tree().create_timer(0.5).timeout
		tiempo -= 1
		$Todo/Crono.text = str(tiempo)
		$"Todo/Crono/Cuenta atrás".play("CuentaAtras")


func _on_cuenta_atrás_animation_finished(anim_name: StringName) -> void:
	print("cuenta atrás ha terminado: "+anim_name)
	if tiempo > 0 and anim_name == "CuentaAtras":
		await get_tree().create_timer(0.5).timeout
		tiempo -=1
		$Todo/Crono.text = str(tiempo)
		$"Todo/Crono/Cuenta atrás".play("CuentaAtras")
	else:
		movible = false
		if ocupada1 == ((anzuelo*213)+1):
			ganador = 0
		if ocupada2 == ((anzuelo*213)+1):
			ganador = 1
		if ocupada3 == ((anzuelo*213)+1):
			ganador = 2
		if ocupada4 == ((anzuelo*213)+1):
			ganador = 3
		$Sonidos/Foto.play()
		$Todo/Flash/Flash.play("Flash")
		if ganador == -1:
			$Todo/FotoFinal/GanaElPez.visible = true
		match PlayersController.activePlayers:
			[true,true,true,true]:
				match ganador:
					0:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DecaidoRopa.self_modulate = Color(0.8, 0.475, 0.655)
					1:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DecaidoRopa.self_modulate = Color(0.8, 0.475, 0.655)
					2:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DecaidoRopa.self_modulate = Color(0.8, 0.475, 0.655)
					3:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DecaidoRopa.self_modulate = Color(0.337, 0.706, 0.914)
			
			[false,true,true,true]:
				match ganador:
					1:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/DecaidoRopa.visible = false
					2:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/DecaidoRopa.visible = false
					3:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DecaidoRopa.visible = false
			
			[true,false,true,true]:
				match ganador:
					0:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/DecaidoRopa.visible = false
					2:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/DecaidoRopa.visible = false
					3:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DecaidoRopa.visible = false
			
			[true,true,false,true]:
				match ganador:
					0:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/DecaidoRopa.visible = false
					1:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/DecaidoRopa.visible = false
					3:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DecaidoRopa.visible = false
			
			[true,true,true,false]:
				match ganador:
					0:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DecaidoRopa.visible = false
					1:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DecaidoRopa.visible = false
					2:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DesesperadoRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DecaidoRopa.visible = false
			
			[true,true,false,false]:
				match ganador:
					0:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
					1:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
			
			[true,false,true,false]:
				match ganador:
					0:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
					2:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
			
			[true,false,false,true]:
				match ganador:
					0:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
					3:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.337, 0.706, 0.914)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
			
			[false,true,true,false]:
				match ganador:
					1:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
					2:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
			
			[false,true,false,true]:
				match ganador:
					1:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
					3:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.0, 0.62, 0.451)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
			
			[false,false,true,true]:
				match ganador:
					2:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
					3:
						$Todo/FotoFinal/GanadorRopa.self_modulate = Color(0.8, 0.475, 0.655)
						$Todo/FotoFinal/SeñaladorRopa.self_modulate = Color(0.941, 0.894, 0.259)
						$Todo/FotoFinal/DecaidoRopa.visible = false
						$Todo/FotoFinal/DesesperadoRopa.visible = false
				
		await get_tree().create_timer(4).timeout
		GameEnded(ganador)
