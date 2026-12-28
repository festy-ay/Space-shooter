extends Spaceship


# frequently accessed nodes
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var progress_bar: ProgressBar = $AnimatedSprite2D/ProgressBar


var level: int
var health: int:
	set(val):
		health = val
		if progress_bar != null:
			progress_bar.value = health
		if health <= 0: queue_free()
var speed: int = 300 + (level * 100)
var all_ready: bool = false


func _ready() -> void:
	rotate(PI)
	progress_bar.max_value = health
	progress_bar.value = health
	load_audio()
	var tween = create_tween()
	tween.tween_property(self, 'global_position', Vector2(Global.player_pos.x, 30), 2).from(Vector2(randi_range(200, 600), 0))
	await tween.finished
	all_ready = true


func _on_viewport_resized() -> void:
	global_position.y = 30


func _process(delta: float) -> void:
	if round(global_position.x / 50) != round(Global.player_pos.x / 50):
		var direction = (Global.player_pos - position).normalized()
		velocity = Vector2(direction.x, 0) * speed * delta
		move_and_collide(velocity)

	# laser shooting input
	if can_laser:
		can_laser = false
		if level <= 3:
			laser.emit($LaserStartPositions/Marker2D.global_position, self, true)
		elif level <= 6:
			laser.emit($LaserStartPositions/Marker2D2.global_position, self, true)
			laser.emit($LaserStartPositions/Marker2D3.global_position, self, true)
		else:
			laser.emit($LaserStartPositions/Marker2D2.global_position, self, true)
			laser.emit($LaserStartPositions/Marker2D3.global_position, self, true)
			laser.emit($LaserStartPositions/Marker2D4.global_position, self, true)
			laser.emit($LaserStartPositions/Marker2D5.global_position, self, true)
		await get_tree().process_frame

	if not can_laser and all_ready:
		last_laser_time += delta
		if last_laser_time >= Global.laser_cooldown:
			can_laser = true
			last_laser_time = 0.0


func hit(value):
	health += value
	$Damage.play()
	sprite.material.set_shader_parameter("progress", 1)
	await get_tree().create_timer(0.2).timeout
	sprite.material.set_shader_parameter("progress", 0)
