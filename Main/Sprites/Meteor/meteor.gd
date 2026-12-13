extends Sprites


func _ready() -> void:
	speed = randi_range(400, 500)
	var x = randf_range(0.8,1.2)
	scale = Vector2(x,x)


func _process(delta: float) -> void:
	if global_position.y > get_viewport_rect().size.y + 100:
		queue_free()
	super(delta)


func _on_body_entered(body: Node2D) -> void:
	await explode()
	super(body)


func _on_area_entered(_area: Area2D) -> void:
	await explode()
	queue_free()


func explode() -> void:
	speed = 100
	$CollisionShape2D.set_deferred('disabled', true)
	$AnimationPlayer.play("explode")
	await $AnimationPlayer.animation_finished
