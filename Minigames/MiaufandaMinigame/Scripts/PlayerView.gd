class_name PlayerView
extends Node2D

@onready var MainCat: Sprite2D = $Control/MainCat
@onready var SmallCat1: Sprite2D = $"Control/Small Cat 1"
@onready var SmallCat2: Sprite2D = $"Control/Small Cat 2"
@onready var SmallCatDummy: Sprite2D = $"Control/Small Cat (Dummy)"

@onready var mainCatPosition: Vector2 = MainCat.position
@export var mainCatOutOfBoundsPosition: Vector2
@onready var smallCat1Position: Vector2 = SmallCat1.position
@onready var smallCat2Position: Vector2 = SmallCat2.position
@onready var smallCatDummyPosition: Vector2 = SmallCatDummy.position

@onready var mainCatScale: Vector2 = MainCat.scale
@onready var smallCat1Scale: Vector2 = SmallCat1.scale

@export var move_cats_duration: float
@export var wobble_degrees: float = 6.0
@export var wobble_count: int = 4

var playerSequencePosition: PlayerSequencePosition 
@onready var sequenceHolder: SequenceHolder = $"Control/Sequence holder"

@export var sticker_mat: ShaderMaterial
@export var stickers_folder: String = "res://Minigames/MiaufandaMinigame/Sprites/Clothes/"


var clothes: Dictionary = {}
var used_clothes: Array[String] = []

var mainCatStyle: int
var smallCat1Style: int
var smallCat2Style: int
var smallCatDummyStyle:int

@export var normal_cats: Array[Texture2D]
@export var sad_cats: Array[Texture2D]
@export var happy_cats: Array[Texture2D]
@export var askings_cats: Array[Texture2D]

@onready var sound:= $"Sound"
@onready var sound_fail:AudioStreamPlayer = $"Sound/FailedPressSound"
@onready var sound_end_sequence:AudioStreamPlayer = $"Sound/EndSequenceSound"

func generate_random_cat() ->int:
    return randi() % normal_cats.size()

func _ready():
    load_clothes()
    mainCatStyle = generate_random_cat()
    smallCat1Style = generate_random_cat()
    smallCat2Style = generate_random_cat()
    smallCatDummyStyle = generate_random_cat()
    
    MainCat.texture = normal_cats[mainCatStyle]
    SmallCat1.texture = normal_cats[smallCat1Style]
    SmallCat2.texture = normal_cats[smallCat2Style]
    SmallCatDummy.texture = normal_cats[smallCatDummyStyle]
    await get_tree().create_timer(0.7).timeout
    MainCat.texture = askings_cats[mainCatStyle]

func load_clothes():
    clothes.clear()

    var dir := DirAccess.open(stickers_folder)
    if dir == null:
        push_error("Can't open stickers folder: %s (error %s)" % [stickers_folder, DirAccess.get_open_error()])
        return

    for folder_name in dir.get_directories():
        if folder_name.begins_with("."):
            continue

        var folder_path := stickers_folder.path_join(folder_name)
        var textures: Array[Texture2D] = []

        for file_name in DirAccess.get_files_at(folder_path):
            # Exported builds list "x.png.import" / "x.png.remap" instead of "x.png"
            var clean_name := file_name.trim_suffix(".import").trim_suffix(".remap")

            if clean_name.get_extension().to_lower() != "png":
                continue

            var tex := load(folder_path.path_join(clean_name)) as Texture2D
            if tex and not textures.has(tex):
                textures.append(tex)

        if not textures.is_empty():
            clothes[folder_name] = textures

    print("Loaded clothes categories: ", clothes.keys())


func add_sticker():
    
    sound_end_sequence.play()
    
    MainCat.texture = askings_cats[mainCatStyle]
    if sticker_mat == null:
        push_error("sticker_mat is not assigned in the inspector")
        return

    var available_keys: Array[String] = []
    for key in clothes.keys():
        if not used_clothes.has(key):
            available_keys.append(key)

    if available_keys.is_empty():
        print("All stickers have been used!")
        return

    var random_key: String = available_keys.pick_random()
    var textures: Array = clothes[random_key]
    var random_texture: Texture2D = textures.pick_random()

    var sticker := Sprite2D.new()
    sticker.texture = random_texture

    var mat := sticker_mat.duplicate() as ShaderMaterial
    mat.set_shader_parameter("progress", 1.0)
    sticker.material = mat

    MainCat.add_child(sticker)
    used_clothes.append(random_key)

    var tween := sticker.create_tween()
    tween.tween_property(mat, "shader_parameter/progress", 0.0, 1.5) \
        .set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func reset_stickers():
    for child in MainCat.get_children():
        child.queue_free()

    used_clothes.clear()

func failed():
    MainCat.texture = sad_cats[mainCatStyle]
    sound_fail.play()

func move_cats(remaining_cats:int):
    await get_tree().create_timer(0.5).timeout

    MainCat.texture = happy_cats[mainCatStyle]
    var tween = create_tween()
    
    tween.set_trans(Tween.TRANS_SINE)
    tween.set_ease(Tween.EASE_IN_OUT)
    
    tween.set_parallel(true)
    
    tween.tween_property(MainCat, "position", mainCatOutOfBoundsPosition, move_cats_duration)
    
    tween.tween_property(SmallCat1, "position", mainCatPosition, move_cats_duration)
    tween.tween_property(SmallCat1, "scale", mainCatScale, move_cats_duration)
    
    tween.tween_property(SmallCat2, "position", smallCat1Position, move_cats_duration)
    
    tween.tween_property(SmallCatDummy, "position", smallCat2Position, move_cats_duration)
    
    tween.tween_method(_wobble_cats, 0.0, 1.0, move_cats_duration).set_trans(Tween.TRANS_LINEAR)
    
    await tween.finished
    
    mainCatStyle = smallCat1Style
    smallCat1Style = smallCat2Style
    smallCat2Style = smallCatDummyStyle
    smallCatDummyStyle = generate_random_cat()
    
    MainCat.texture = askings_cats[mainCatStyle]
    SmallCat1.texture = normal_cats[smallCat1Style]
    SmallCat2.texture = normal_cats[smallCat2Style]
    SmallCatDummy.texture = normal_cats[smallCatDummyStyle]

    reset_stickers()
    MainCat.position = mainCatPosition
    MainCat.scale = mainCatScale
    MainCat.rotation = 0.0
    
    SmallCat1.position = smallCat1Position
    SmallCat1.scale = smallCat1Scale
    SmallCat1.rotation = 0.0
    
    SmallCat2.position = smallCat2Position
    SmallCat2.rotation = 0.0
    
    SmallCatDummy.position = smallCatDummyPosition
    SmallCatDummy.rotation = 0.0
    
    if remaining_cats < 4:
        SmallCatDummy.visible = false
        
    if  remaining_cats <3:
        SmallCat2.visible = false
    
    if remaining_cats <2: 
        SmallCat1.visible = false
    
func _wobble_cats(progress: float) -> void:
    var envelope := sin(progress * PI)

    var cats: Array[Sprite2D] = [MainCat, SmallCat1, SmallCat2, SmallCatDummy]
    for i in cats.size():
        var phase := i * 0.8  # desfase para que no se muevan todos a la vez
        var wobble := sin(progress * PI * wobble_count + phase)
        cats[i].rotation = deg_to_rad(wobble_degrees) * envelope * wobble
