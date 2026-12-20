extends TextureRect
class_name Polaroid

@export var photo: TextureRect
@export var player_tag: ColorRect
@export var player_label: Label


func set_photo(image: Texture2D, player_id: int) -> void:
	photo.texture = image
	player_tag.color = FotomatonUtils.get_player_color(player_id)
	player_label.text = "PLAYER " + str(player_id + 1)
