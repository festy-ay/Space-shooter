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


func _physics_process(_delta: float) -> void:
	if $"../CenterBox/GameOver".visible == true:
			if Input.is_action_just_pressed("attack"):
				$"../ColorRect".visible = true
				$"../CenterBox/GameOver".visible = false
				$"../CenterBox/Loading".visible = true
				Global.reset_game()
				await get_tree().create_timer(0.5).timeout
				$"../CenterBox/Loading".visible = false
				$"../ColorRect".visible = false
				get_tree().paused = false
				Global.pausable = true
