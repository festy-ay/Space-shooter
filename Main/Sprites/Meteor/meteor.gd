extends Sprites


func _ready() -> void:
	speed = randi_range(400, 500)
	var x = randf_range(0.8,1.2)
	scale = Vector2(x,x)
	if Global.explosion_sound != null:
		$Explosion.stream = Global.explosion_sound


func _process(delta: float) -> void:
	if global_position.y > get_viewport_rect().size.y + 100:
		queue_free()
	super(delta)


func _on_body_entered(body: Node2D) -> void:
	Global.player_health -= 1
	super(body)


func _on_area_entered(_area: Area2D) -> void:
	Global.score += 1
	$Explosion.play()
	await explode()
	queue_free()


func explode() -> void:
	speed = 100
	$CollisionShape2D.set_deferred('disabled', true)
	await get_tree().process_frame
	$AnimationPlayer.play("explode")
	await $AnimationPlayer.animation_finished
