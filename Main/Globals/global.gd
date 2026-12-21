extends CanvasLayer


signal done
signal event_change
signal reset


# Downloaded assets at runtime
var laser_texture: Texture2D
var laser_sound: AudioStream
var explosion_sound: AudioStream
var damage_sound: AudioStream
var game_music: AudioStream


# Set global variables to be used across scenes
var player_health := 5:
	set(value):
		if value > 5:
			player_health = 5
			return
		if value <= 0:
			get_tree().paused = true
			$UI/CenterBox/GameOver.visible = true
			pausable = false

		for i in range(5): get_node('UI/HBoxContainer/TextureRect%s' % (i + 1)).visible = false
		for i in range(value): get_node('UI/HBoxContainer/TextureRect%s' % (i + 1)).visible = true
		player_health = value

var time_spent := 0.0:
	set(value):
		var minutes = round((value / 60.0) * 100) / 100
		$UI/Label.text = "Game time: %smins\nPress 'Enter' or click the pause icon to pause the game" % minutes
		if int(minutes) > int(time_spent / 60.0):
			difficulty = int(minutes)
		time_spent = value

var current_level = 0:
	set(value):
		if value >= 10:
			current_level = 'max'
		else: current_level = value
		$UI/MarginContainer2/VBoxContainer/Level.text = 'Player Level: %s' % current_level
var difficulty = 1:
	set(value):
		if value >= 9:
			difficulty = 'max'
		else:
			if value > difficulty: set_event()
			difficulty = value
		$UI/MarginContainer2/VBoxContainer/Difficulty.text = 'Difficulty Level: %s' % difficulty

var score := 0:
	set(value):
		$UI/MarginContainer/VBoxContainer/Score.text = 'Score: %s' % value
		score = value
		if score >= next_level and current_level is not String:
			current_level += 1
			laser_speed = 600 + (current_level * 100)
			laser_cooldown -= current_level * 0.01 if laser_cooldown > 0.1 else 0
			next_level += 30 + (current_level * 5)
var next_level := 20:
	set(value):
		$UI/MarginContainer/VBoxContainer/NextLevel.text = 'Next Level: %smeteors' % value
		next_level = value
var high_score := 0:
	set(value):
		if value >= high_score:
			high_score = value
			$UI/MarginContainer/VBoxContainer/HighScore.text = 'High Score: %s' % value

var laser_speed := 600
var laser_cooldown := 0.6
var meteor_event := 1.1
var orb_event := 30

var pausable := false


func set_event() -> void:
	meteor_event = (meteor_event + 0.1) * 2 / (difficulty + 1)
	orb_event -= 5 if difficulty < 6 else -10
	event_change.emit()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_CROSS)
	await $LoadingScreen.start_pressed
	if game_music != null:
		$AudioStreamPlayer.stream = game_music
		$AudioStreamPlayer.volume_db = linear_to_db(0.3)
		$AudioStreamPlayer.play()

	$Intro.set_deferred('process_mode', PROCESS_MODE_INHERIT)
	$ShaderBackground.set_deferred('process_mode', PROCESS_MODE_PAUSABLE)
	await get_tree().process_frame
	await $Intro.done
	$UI.visible = true
	pausable = true
	done.emit()
	time_spent = 0.0


func _process(_delta: float) -> void:
		$UI/MarginContainer3/FPS.text = '%sfps' % str(round(Engine.get_frames_per_second()))
		if $UI/CenterBox/GameOver.visible == true:
			if Input.is_action_just_pressed("attack"):
				$UI/ColorRect.visible = true
				$UI/CenterBox/GameOver.visible = false
				$UI/CenterBox/Loading.visible = true
				reset_game()
				await get_tree().create_timer(0.5).timeout
				$UI/CenterBox/Loading.visible = false
				$UI/ColorRect.visible = false
				get_tree().paused = false
				pausable = true


func reset_game() -> void:
	reset.emit()

	player_health = 5

	time_spent = 0.0

	current_level = 0
	difficulty = 1

	high_score = score
	score = 0
	next_level = 20

	laser_speed = 600
	laser_cooldown = 0.6
	meteor_event = 1.1
	orb_event = 30


func _input(event: InputEvent) -> void:
	if event.is_action_pressed('pause'): pause()
	if event.is_action_pressed('ui_cancel'):
		$UI/ColorRect.visible = true
		await get_tree().process_frame
		get_tree().quit()


func _on_button_pressed() -> void:
	pause()


func pause() -> void:
	if pausable == true:
		# To pause the game
		get_tree().paused = not get_tree().paused
		$UI/Pause.visible = not $UI/Pause.visible
		await get_tree().process_frame
