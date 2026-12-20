extends ReferenceRect

@export var class_to_spawn : PackedScene
@export var texture_to_spawn : Array[CompressedTexture2D]
@export var spawn_interval : float = 0.5;
@export var runtimePool : Node2D;
@export var SpritePool : Node2D;
var timer : Timer = null;

func startSpawning() -> void:
	timer = Timer.new();
	add_child(timer)
	timer.timeout.connect(spawn_new_thing)
	timer.one_shot = false;
	timer.start(spawn_interval)

func spawn_new_thing() -> void:
	var spawn_node: Node2D

	if SpritePool.get_child_count() > 0:
		spawn_node = SpritePool.get_child(0)
		spawn_node.reparent(runtimePool, false)
	else:
		spawn_node = class_to_spawn.instantiate()
		runtimePool.add_child(spawn_node)


	var random_index := randi_range(0, texture_to_spawn.size() - 1)
	spawn_node.set_texture(texture_to_spawn[random_index])
		
	spawn_node.position = get_random_spawn_position()
	spawn_node.set_deferred('sleeping', false) 
	
func get_random_spawn_position() -> Vector2:
	var world_rect: Rect2 = get_global_transform_with_canvas().affine_inverse() * get_global_rect()
	
	var margin := 64.0 
	var random_x = randf_range(world_rect.position.x + margin, world_rect.end.x - margin)
	var random_y = randf_range(world_rect.position.y + margin, world_rect.end.y - margin)
	
	return Vector2(random_x, random_y)
