extends Area2D


var speed: int = 600


func _ready() -> void:
	if Global.laser_sound != null:
		$AudioStreamPlayer2D.stream = Global.laser_sound
		$AudioStreamPlayer2D.volume_db = linear_to_db(0.5)
		$AudioStreamPlayer2D.play()

	$Sprite2D.texture = Global.laser_texture


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	self.position.y -= speed * delta


func _on_timer_timeout() -> void:
	queue_free()


func _on_area_entered(_area: Area2D) -> void:
	#$CollisionShape2D.set_deferred('disabled', true)
	#visible = false
	queue_free()
	await get_tree().process_frame
