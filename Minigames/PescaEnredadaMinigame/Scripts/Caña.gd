extends Area2D


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	$Flecha.area_entered.connect(_on_flecha_area_entered)
	$Flecha.area_exited.connect(_on_flecha_area_exited)
	
	$Flecha.set_collision_mask_value(1, true)
	$Flecha.set_collision_mask_value(2, true)
	$Flecha.set_collision_mask_value(3, true)
	$Flecha.set_collision_mask_value(4, true)
	
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	set_collision_layer_value(2, false)
	set_collision_mask_value(2, false)
	set_collision_layer_value(3, false)
	set_collision_mask_value(3, false)
	set_collision_layer_value(4, false)
	set_collision_mask_value(4, false)


func _on_area_entered(_area: Area2D) -> void:
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	set_collision_layer_value(2, false)
	set_collision_mask_value(2, false)
	set_collision_layer_value(3, false)
	set_collision_mask_value(3, false)
	set_collision_layer_value(4, false)
	set_collision_mask_value(4, false)


func _on_flecha_area_entered(area: Area2D) -> void:
	print("Flecha")
	print(area.z_index)
	set_collision_mask_value(area.z_index, true)
	set_collision_layer_value(area.z_index, true)
	match area.z_index:
		1:
			$Flecha.set_collision_mask_value(2, false)
			$Flecha.set_collision_mask_value(3, false)
			$Flecha.set_collision_mask_value(4, false)
		2:
			$Flecha.set_collision_mask_value(1, false)
			$Flecha.set_collision_mask_value(3, false)
			$Flecha.set_collision_mask_value(4, false)
		3:
			$Flecha.set_collision_mask_value(1, false)
			$Flecha.set_collision_mask_value(2, false)
			$Flecha.set_collision_mask_value(4, false)
		4:
			$Flecha.set_collision_mask_value(1, false)
			$Flecha.set_collision_mask_value(2, false)
			$Flecha.set_collision_mask_value(3, false)


func _on_flecha_area_exited(_area: Area2D) -> void:
	$Flecha.set_collision_mask_value(1, true)
	$Flecha.set_collision_mask_value(2, true)
	$Flecha.set_collision_mask_value(3, true)
	$Flecha.set_collision_mask_value(4, true)
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	set_collision_layer_value(2, false)
	set_collision_mask_value(2, false)
	set_collision_layer_value(3, false)
	set_collision_mask_value(3, false)
	set_collision_layer_value(4, false)
	set_collision_mask_value(4, false)
