extends Sprites


func _on_body_entered(body: Node2D) -> void:
	Global.player_health += 1
	super(body)
