extends CharacterBody2D
class_name Spaceship


signal laser(pos: Vector2, shooter: CharacterBody2D, reverse_direction: bool)
var mouse: bool = true
var can_laser: bool = false
const SPEED := 300.0
var last_laser_time := 0.0


func _ready() -> void:
	get_viewport().size_changed.connect(_on_viewport_resized)
	_on_viewport_resized()
	Global.done.connect(load_audio)


func load_audio() -> void:
	if Global.damage_sound != null:
		$Damage.stream = Global.damage_sound
		$Damage.pitch_scale = $Damage.stream.get_length() / 0.5


func _on_viewport_resized() -> void:
	var vh: float = get_viewport_rect().size.y
	global_position.y = vh - 30


func _process(delta: float) -> void:
	# input
	var direction := Input.get_axis("ui_left", "ui_right")
	var mouse_pos: Vector2 = get_global_mouse_position()
	if direction:
		velocity.x = direction * SPEED; mouse = false; move_and_slide()
	elif round(mouse_pos.x/50) == round(global_position.x/50) or mouse:
		global_position.x = mouse_pos.x; mouse = true

	# accelerating
	if Input.is_action_pressed("accelerate") or Input.is_action_pressed('ui_up'):
		$AnimatedSprite2D.play("accelerate")
	else: $AnimatedSprite2D.play("default")

	# laser shooting input
	if can_laser and Input.is_action_pressed("attack"):
		can_laser = false
		if Global.current_level <= 3:
			laser.emit($LaserStartPositions/Marker2D.global_position, self)
		elif Global.current_level <= 6:
			laser.emit($LaserStartPositions/Marker2D2.global_position, self)
			laser.emit($LaserStartPositions/Marker2D3.global_position, self)
		else:
			laser.emit($LaserStartPositions/Marker2D2.global_position, self)
			laser.emit($LaserStartPositions/Marker2D3.global_position, self)
			laser.emit($LaserStartPositions/Marker2D4.global_position, self)
			laser.emit($LaserStartPositions/Marker2D5.global_position, self)
		await get_tree().process_frame

	global_position.x = max(0, min(global_position.x, get_viewport_rect().size.x))

	if Global.time_spent > 0 and not can_laser:
		last_laser_time += delta
		if last_laser_time >= Global.laser_cooldown:
			can_laser = true
			last_laser_time = 0.0

	Global.player_pos = global_position


func hit(value):
	Global.player_health += value
	$Damage.play()
	$AnimatedSprite2D.material.set_shader_parameter("progress", 1)
	await get_tree().create_timer(0.2).timeout
	$AnimatedSprite2D.material.set_shader_parameter("progress", 0)
