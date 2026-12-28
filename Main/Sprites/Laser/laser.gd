extends Area2D


var speed: int = Global.laser_speed
var shooter: CharacterBody2D
var reverse_direction: bool


func _ready() -> void:
	Global.reset.connect(queue_free)
	if Global.laser_sound != null:
		$AudioStreamPlayer2D.stream = Global.laser_sound
		$AudioStreamPlayer2D.volume_db = linear_to_db(0.5)
		$AudioStreamPlayer2D.play()
	$Sprite2D.texture = Global.laser_texture
	if reverse_direction:
		rotate(PI)
		modulate = Color(0.1,0.4,1)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if reverse_direction:
		self.position.y += speed * delta
	else: self.position.y -= speed * delta


func _on_timer_timeout() -> void:
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if 'hit' in area:
		area.hit()
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body == shooter: return
	if 'hit' in body:
		body.hit(-1)
	queue_free()
