extends CenterContainer


func _on_timer_timeout() -> void:
	$TextureRect.visible = not $TextureRect.visible
	$TextureRect2.visible = not $TextureRect2.visible
