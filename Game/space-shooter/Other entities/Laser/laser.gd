extends Area2D
var speed: int = 1000

func _process(delta: float) -> void:
	position.y -= speed * delta



func _on_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
