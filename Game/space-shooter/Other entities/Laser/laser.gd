extends Area2D
var speed: int = 1000

func _process(delta: float) -> void:
	position.y -= speed * delta


func _on_body_entered(body: RigidBody2D) -> void:
	visible = false
	set_deferred('process_mode', Node.PROCESS_MODE_DISABLED)
	body.get_node('CollisionShape2D').set_deferred('disabled', true)
	body.gravity_scale = 0
	body.linear_velocity = Vector2(0,0)
	body.get_node('AnimatedSprite2D').play('explosion')
	await body.get_node('AnimatedSprite2D').animation_finished
	body.queue_free()
	queue_free()
