extends Area2D
@export var SpritePool : Node2D; 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.body_entered.connect(CollisionEnter)

func CollisionEnter(node : RigidBody2D):
	node.set_deferred('sleeping', true)
	node.call_deferred("reparent", SpritePool, false)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
