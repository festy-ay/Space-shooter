extends CanvasLayer


signal done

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
		if value <= 0:
			$UI.modulate = Color()
			get_tree().quit()
		for i in range(5):
			get_node('UI/HBoxContainer/TextureRect%s' % (i + 1)).visible = false
		for i in range(value):
			get_node('UI/HBoxContainer/TextureRect%s' % (i + 1)).visible = true
		print(player_health)
		player_health = value

var time_spent := 0:
	set(value):
		$UI/Label.text = "Game time: %smins\nPress 'Enter' or click the pause icon to pause the game" % (round(((value / 1000.0) / 60.0) * 100) / 100)
		time_spent = value

var current_level := 0:
	set(value):
		$UI/MarginContainer2/VBoxContainer/Level.text = 'Player Level: %s' % value
		current_level = value
var difficulty := 1:
	set(value):
		$UI/MarginContainer2/VBoxContainer/Difficulty.text = 'Difficulty Level: %s' % value
		difficulty = value

var score := 0:
	set(value):
		$UI/MarginContainer/VBoxContainer/Score.text = 'Score: %s' % value
		score = value
var next_level := 20:
	set(value):
		$UI/MarginContainer/VBoxContainer/NextLevel.text = 'Next Level: %smeteors' % value
		next_level = value
var high_score := 0:
	set(value):
		$UI/MarginContainer/VBoxContainer/HighScore.text = 'High Score: %s' % value
		high_score = value

var laser_speed := 600
var reference_time: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await $LoadingScreen.start_pressed
	if game_music != null:
		$AudioStreamPlayer.stream = game_music
		$AudioStreamPlayer.volume_db = linear_to_db(0.3)
		$AudioStreamPlayer.play()

	$Intro.set_deferred('process_mode', PROCESS_MODE_INHERIT)
	$ShaderBackground.set_deferred('process_mode', PROCESS_MODE_INHERIT)
	await get_tree().process_frame
	await $Intro.done
	$UI.visible = true
	reference_time = Time.get_ticks_msec()
	done.emit()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	time_spent = Time.get_ticks_msec() - reference_time


func _on_button_pressed() -> void:
	# To pause the game
	get_tree().paused = not get_tree().paused
