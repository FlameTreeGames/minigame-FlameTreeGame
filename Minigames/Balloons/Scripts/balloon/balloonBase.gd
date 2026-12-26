class_name BalloonBase
extends Node2D

signal exploded
var isExploded = false

func inflate() -> void:
    assert(false, "inflate() must be implemented by child classes")

func stopInflate() -> void:
    assert(false, "stopInflate() must be implemented by child classes")

func get_points() -> int:
    assert(false, "get_points() must be implemented by child classes")
    return -1

func explode() -> void:
    print_debug("EXPLODED!")
    isExploded = true
    exploded.emit()