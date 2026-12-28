extends Spaceship


var level: int
var moving: bool
var health: int:
	set(val):
		health = val
		progress_bar.value = health
		if health <= 0: queue_free()


# frequently accessed nodes
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var progress_bar: ProgressBar = $AnimatedSprite2D/ProgressBar


func _ready() -> void:
	rotate(PI)
	progress_bar.max_value = health
	progress_bar.value = health
	var tween = create_tween()
	tween.tween_property(self, 'global_position.y', 30, 2).from(0)


func _on_viewport_resized() -> void:
	global_position.y = 30


func _process(delta: float) -> void:
	if round(global_position.x / 100) != round(Global.player_pos.x / 100):
		var direction = (Global.player_pos - position).normalized()
		velocity = Vector2(direction.x, 0) * 300 * delta
		move_and_collide(velocity)

	# laser shooting input
	if can_laser and Input.is_action_pressed("attack"):
		can_laser = false
		if level <= 3:
			laser.emit($LaserStartPositions/Marker2D.global_position, self)
		elif level <= 6:
			laser.emit($LaserStartPositions/Marker2D2.global_position, self)
			laser.emit($LaserStartPositions/Marker2D3.global_position, self)
		else:
			laser.emit($LaserStartPositions/Marker2D2.global_position, self)
			laser.emit($LaserStartPositions/Marker2D3.global_position, self)
			laser.emit($LaserStartPositions/Marker2D4.global_position, self)
			laser.emit($LaserStartPositions/Marker2D5.global_position, self)
		await get_tree().process_frame

	if not can_laser:
		last_laser_time += delta
		if last_laser_time >= Global.laser_cooldown:
			can_laser = true
			last_laser_time = 0.0


func hit(value):
	health += value
	$Damage.play()
	sprite.material.set_shader_parameter("progress", 1)
	await get_tree().create_timer(0.5).timeout
	sprite.material.set_shader_parameter("progress", 0)
