extends Area2D
class_name Sprites


@export var speed: int


func _ready() -> void:
	if Global.damage_sound != null:
		$Damage.stream = Global.damage_sound


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.y += speed * delta


func _on_body_entered(_body: Node2D) -> void:
	$CollisionShape2D.set_deferred('disabled', true)
	visible = false
	await get_tree().process_frame
	$Damage.play()
	await $Damage.finished
	queue_free()
