extends Node
class_name FotomatonCamera

@export var battery: Battery
@export var camera_lens: CameraLens
@export var photo_viewport: FotomatonPhotoViewport
@export var print_slot: PrintSlot


func _ready() -> void:
	battery.charged.connect(func(): camera_lens.turn_on())


func is_charged() -> bool: return battery.is_charged()


func take_photo() -> void:
	battery.recharge()
	camera_lens.take_photo()


func print_photo(player_id: int) -> void:
	var photo := await photo_viewport.capture()
	print_slot.print_photo(photo, player_id)
