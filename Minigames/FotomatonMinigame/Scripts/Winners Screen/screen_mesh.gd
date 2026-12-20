@tool
extends MeshInstance3D

@export var viewport: SubViewport
## Resolución vertical en píxeles; el ancho se calcula con la proporción del mesh
@export var pixel_height: int = 1024

var _last_size := Vector2.ZERO

func _process(_delta: float) -> void:
	var s := _get_screen_size()
	if s == _last_size or s.x <= 0.0 or s.y <= 0.0 or viewport == null:
		return
	var target := Vector2i(roundi(pixel_height * s.x / s.y), pixel_height)
	if viewport.size != target:
		viewport.size = target
	if not Engine.is_editor_hint():
		set_process(false)

func _get_screen_size() -> Vector2:
	var sc := scale
	if mesh is QuadMesh:
		return mesh.size * Vector2(sc.x, sc.y)
	if mesh is PlaneMesh:
		return mesh.size * Vector2(sc.x, sc.z)
	if mesh:
		var a := mesh.get_aabb().size
		return Vector2(a.x * sc.x, a.y * sc.y)
	return Vector2.ZERO
