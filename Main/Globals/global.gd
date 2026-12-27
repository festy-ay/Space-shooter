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

		for child in $UI/PlayerLife.get_children(): child.visible = false
		for i in range(value): get_node('UI/PlayerLife/TextureRect%s' % (i + 1)).visible = true
		player_health = value

var time_spent := 0.0:
	set(value):
		var minutes = round((value / 60.0) * 100) / 100
		$UI/Label.text = "Game time: %smins\nPress 'Enter' or click the pause icon to pause the game" % minutes
		if int(minutes) > int(time_spent / 60.0):
			difficulty = int(minutes) + 1
		time_spent = value

var current_level = 0:
	set(value):
		if value >= 10:
			$UI/MarginContainer2/VBoxContainer/Level.text = 'Player Level: max'
		else:
			$UI/MarginContainer2/VBoxContainer/Level.text = 'Player Level: %s' % current_level
		current_level = value
var difficulty = 1:
	set(value):
		if value >= 9:
			$UI/MarginContainer2/VBoxContainer/Difficulty.text = 'Difficulty Level:max'
		else:
			if value > difficulty: set_event()
			$UI/MarginContainer2/VBoxContainer/Difficulty.text = 'Difficulty Level: %s' % difficulty
		difficulty = value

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
	$LoadingScreen.game_sound.connect(game_sound)
	await $LoadingScreen.start_pressed
	$Intro.set_deferred('process_mode', PROCESS_MODE_INHERIT)
	$ShaderBackground.set_deferred('process_mode', PROCESS_MODE_INHERIT)
	$UI.set_deferred('process_mode', PROCESS_MODE_INHERIT)
	await get_tree().process_frame
	await $Intro.done
	$UI.visible = true
	$UI.set_deferred('process_mode', PROCESS_MODE_INHERIT)
	await get_tree().process_frame
	pausable = true
	done.emit()
	time_spent = 0.0


func game_sound():
		$AudioStreamPlayer.stream = game_music
		$AudioStreamPlayer.volume_db = linear_to_db(0.3)
		$AudioStreamPlayer.play()


func _physics_process(_delta: float) -> void:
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
