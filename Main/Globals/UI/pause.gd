extends Button


func _input(event: InputEvent) -> void:
	if event.is_action_pressed('pause'): _on_pressed()
	if event.is_action_pressed('ui_cancel'):
		$"../ColorRect".visible = true
		await get_tree().process_frame
		get_tree().quit()


func _on_pressed() -> void:
	if Global.pausable == true:
		# To pause the game
		get_tree().paused = not get_tree().paused
		$"../Pause".visible = not $"../Pause".visible
		await get_tree().process_frame
