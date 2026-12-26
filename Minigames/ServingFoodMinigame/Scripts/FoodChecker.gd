extends Node
class_name FoodChecker

@export var peopleLine : PeopleLine
@export var actionButtons : MinigameActionButton
@export var initialAnimation: ServingFoodInitialAnimation
@export var gameMusic: AudioStreamPlayer2D
var food : Dictionary[String,int] = {"Patatas"=0,"Palmera"=1,"Tortelini"=2,"Pizza"=3}
# Representa el id de jugador y su comida asignada
var currentFoodAvailableForPlayers: Dictionary[int,String]
@export var countDown : IncrementalCountDown

@export var foodSprites : Array[Node2D]
@export var playerPlates : Array[Node2D]

@export var  failOrSuccessColorRect:ColorRect
@export var successColor: Color
@export var failColor: Color

var nextFood : String
var foodIndex : int
var miniGameLunchTime : MinigameLunchTime

# Called when the node enters the scene tree for the first time.
func Initialize(miniGame: MinigameLunchTime) -> void:
	miniGameLunchTime = miniGame
	HideSprites()
	currentFoodAvailableForPlayers = SetRandomFoodToPlayers()
	actionButtons.SetButtonSprites(currentFoodAvailableForPlayers,food)
	SetNextFood()
	countDown.CountDownFinished.connect(TimeIsUp)
	gameMusic.play()
	StartAnimation()

func StartAnimation() -> void:
	# Primer texto
	await get_tree().create_timer(0.2).timeout
	initialAnimation.Animation1()
	await get_tree().create_timer(0.4).timeout
	#Segundo texto
	initialAnimation.Animation2()
	await get_tree().create_timer(1).timeout
	#tercer texto
	initialAnimation.Animation3()
	#Quitar texto y empezar
	await get_tree().create_timer(1.2).timeout
	initialAnimation.FinishAnimation()
	countDown.StartCountDown()

func TimeIsUp() -> void:
	var playerIdEliminated : int
	for playerId in currentFoodAvailableForPlayers.keys():
		if(currentFoodAvailableForPlayers[playerId] == nextFood):
			playerIdEliminated = playerId
			TweenAnimator.FadeInOutColorRect(failOrSuccessColorRect,failColor, 0.3,0.3)
	
	DeletePlayer(playerIdEliminated)
	if(currentFoodAvailableForPlayers.size() > 1):
		ShowNextFood()
		await get_tree().create_timer(0.5).timeout
		countDown.NextCountDown()

func PlayerPressedButton(playerId: int) -> void:
	if(not currentFoodAvailableForPlayers.has(playerId)):
		return 
	print("Player ",playerId," send: ",currentFoodAvailableForPlayers[playerId], " next food is: ",nextFood)
	if(currentFoodAvailableForPlayers[playerId] == nextFood):
		#Sonidito y efecto de acierto
		TweenAnimator.FadeInOutColorRect(failOrSuccessColorRect,successColor, 0.3,0.3)
		ShowNextFood()
		countDown.StopCountDown()
		await get_tree().create_timer(0.5).timeout
		if currentFoodAvailableForPlayers.size() > 1:
			countDown.NextCountDown()
	else:
		TweenAnimator.FadeInOutColorRect(failOrSuccessColorRect,failColor, 0.5,0.3)
		DeletePlayer(playerId)
		if(currentFoodAvailableForPlayers.size() <= 1):
			countDown.StopCountDown()
		

func IsPlayerEliminated(playerId : int) -> bool:
	return currentFoodAvailableForPlayers.has(playerId)

func DeletePlayer(playerId: int) -> void:
	#Sonidito y efecto de error
		actionButtons.DeletePlayer(playerId,food[currentFoodAvailableForPlayers[playerId]])
		RemovePlayer(playerId)
		if currentFoodAvailableForPlayers.size() == 1:
			print("SE ACABÓ")
			miniGameLunchTime.GameEnded(currentFoodAvailableForPlayers.keys()[0])
		
func ShowNextFood() -> void:
	HideSprites()
	nextFood = ""
	peopleLine.MovePeopleToPosition()
	await get_tree().create_timer(0.5).timeout
	SetNextFood()
	

func SetNextFood() -> void:
	var availableFood = currentFoodAvailableForPlayers.values()
	availableFood.shuffle()
	nextFood = availableFood[0]
	var index = food[nextFood]
	foodSprites[index].show()
	playerPlates[GetPlayerIdFromFoodName(nextFood)].show()

func RemovePlayer(playerId:int) -> void:
	#Quitar el jugador y las comidas de ese jugador de la lista
	currentFoodAvailableForPlayers.erase(playerId)
	pass

func HideSprites() -> void:
	for sprite in foodSprites:
		sprite.hide()
	for sprite in playerPlates:
		sprite.hide()

func SetRandomFoodToPlayers() -> Dictionary[int,String]:
	var shuffledFood = food.keys().duplicate()
	shuffledFood.shuffle()
	shuffledFood.slice(0,PlayersController.activePlayerCount)
	var playersIds = PlayersController.GetCurrentPlayersIds()
	var foodDictionary : Dictionary[int,String]
	
	for index in playersIds.size():
		foodDictionary.set(playersIds[index],shuffledFood[index])
		print("Jugador ",playersIds[index]," tiene ", shuffledFood[index])
	
	return foodDictionary

func GetPlayerIdFromFoodName(foodName:String) -> int:
	var playerId :int
	for index in currentFoodAvailableForPlayers.keys():
		if currentFoodAvailableForPlayers[index] == foodName:
			playerId = index
	
	return playerId
