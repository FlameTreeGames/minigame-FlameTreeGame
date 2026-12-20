class_name PointsReport
extends RefCounted

var player_id: int
var points: int
var timespan: float
var state: Variant

var extra: Dictionary = {}

func _init(
    p_player_id: int,
    p_points: int,
    p_timespan: float = 0.0,
    p_state: Variant = null
) -> void:
    player_id = p_player_id
    points = p_points
    timespan = p_timespan
    state = p_state