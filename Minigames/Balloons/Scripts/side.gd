extends Node2D
class_name Side
@onready var singleLayout : Node2D = $Single
@onready var duoLayout : Node2D = $Duo

@export var currentMode : SideEnum.Mode = SideEnum.Mode.None 
var availablePlayers : int = -1
var rootNode : Node2D

func set_layout_mode(mode: SideEnum.Mode):
	currentMode = mode
	match(mode):
		SideEnum.Mode.SINGLE:
			rootNode = singleLayout
			singleLayout.show()
			availablePlayers = 1
		SideEnum.Mode.DUO:
			rootNode = duoLayout
			duoLayout.show();
			availablePlayers = 2

func get_player_avalibity() -> int: 
	return availablePlayers

func add_player(player: Node2D) -> bool:
	if availablePlayers <= 0:
		return false

	var noSpawnContable : int

	for spawnMark in rootNode.get_children():
		noSpawnContable = 0
		for child in spawnMark.get_children():
			if child is EditorMark:
				noSpawnContable += 1
				continue

		if (spawnMark.get_child_count() -  noSpawnContable) > 0:
			continue

		if player.get_parent() == null:
			spawnMark.add_child(player)
			availablePlayers -= 1
		else:
			player.reparent(spawnMark, false)
			player.transform = Transform2D.IDENTITY

		return true

	return false

# Called when the node enters the scene tree for the first time.
func _ready():
	_initialize_spawner()

func _initialize_spawner():
	availablePlayers = 0
	singleLayout.hide()
	duoLayout.hide()

	if currentMode != SideEnum.Mode.None:
		set_layout_mode(currentMode)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
