extends RigidBody2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if global_position.y > get_viewport_rect().size.y + 100:
		queue_free()


func _on_body_entered(body: CharacterBody2D) -> void:
	body.health -= 1
	$CollisionShape2D.set_deferred('disabled', true)
	gravity_scale = 0
	linear_velocity = Vector2(0,0)
	$AnimationPlayer.play("explosion")
