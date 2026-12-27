extends Spaceship


var level: int
var moving: bool
var health: int:
	set(val):
		health = val
		$AnimatedSprite2D/ProgressBar.value = health
		if health <= 0: queue_free()


func _ready() -> void:
	super()
	rotate(PI)
	$AnimatedSprite2D/ProgressBar.max_value = health
	$AnimatedSprite2D/ProgressBar.value = health


func _process(delta: float) -> void:
	if round(global_position.x / 50) != round(Global.player_pos.x / 50):
		set_enemy_position()


func set_enemy_position():
	var tween = create_tween()
	tween.tween_property(self, 'global_position', Global.player_pos, randf_range(0.3, 0.5))
	moving = true
	await tween.finished


func hit(value):
	health += value
	$Damage.play()
	$AnimatedSprite2D.material.set_shader_parameter("progress", 1)
	await get_tree().create_timer(0.5).timeout
	$AnimatedSprite2D.material.set_shader_parameter("progress", 0)
