class_name PlayerInputRouter
extends Node

var players: Dictionary[int, Node] = {}

func register_player(player_id: int, player: Node) -> void:
    players[player_id] = player

func unregister_player(player_id: int) -> void:
    players.erase(player_id)

func on_input_pressed(player_id: int) -> void:
    var player = players.get(player_id)

    if is_instance_valid(player):
        player.on_input_pressed()

func on_input_released(player_id: int) -> void:
    var player = players.get(player_id)

    if is_instance_valid(player):
        player.on_input_release()