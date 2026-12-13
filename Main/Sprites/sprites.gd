extends Area2D
class_name Sprites


@export var speed: int

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.y += speed * delta


func _on_body_entered(_body: Node2D) -> void:
	queue_free()
