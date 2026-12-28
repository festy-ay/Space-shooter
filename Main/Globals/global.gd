extends CanvasLayer


signal done
signal event_change
signal reset
signal game_lost
signal add_enemy(health: int, level: int)


# Downloaded assets at runtime
var laser_texture: Texture2D
var laser_sound: AudioStream
var explosion_sound: AudioStream
var damage_sound: AudioStream
var game_music: AudioStream


# Set global variables to be used across scenes
var levels_won: int = 0

var player_health := 5:
	set(value):
		if value > 5:
			player_health = 5
			return
		if value <= 0:
			get_tree().paused = true
			$UI/CenterBox/GameOver.visible = true
			pausable = false
			game_lost.emit()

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

var current_level: int = 0:
	set(value):
		if value >= 10:
			level.text = 'Player Level: max'
		else:
			level.text = 'Player Level: %s' % current_level
			level_up.visible = true
			level_up_duration.start()
			level_up_timer.start()
		current_level = value
var difficulty: int = 1:
	set(value):
		if value >= 9:
			difficulty_disp.text = 'Difficulty Level: max'
			#levels_won += 1
			#if levels_won >= 8:
				#for i in range(8): add_enemy.emit(5, levels_won)
			#elif levels_won >= 5:
				#for i in range(5): add_enemy.emit(5, levels_won)
			#elif levels_won >= 3:
				#for i in range(3): add_enemy.emit(5, levels_won)
			#elif levels_won > 0:
				#for i in range(2): add_enemy.emit(5, levels_won)

			#reset_game(false)
		else:
			if value > difficulty:
				set_event()
				difficulty = value
				if difficulty == 4:
					add_enemy.emit(5, 1)
				if difficulty == 8:
					add_enemy.emit(5, 3)
					add_enemy.emit(5, 3)
			difficulty_disp.text = 'Difficulty Level: %s' % difficulty

var score: int = 0:
	set(value):
		$UI/MarginContainer/VBoxContainer/Score.text = 'Score: %s' % value
		score = value
		if score >= next_level and difficulty < 9:
			current_level += 1
			laser_speed = 600 + (current_level * 100)
			laser_cooldown -= current_level * 0.01 if laser_cooldown > 0.1 else 0
			next_level += 30 + (current_level * 5)
var next_level = 20:
	set(value):
		if difficulty < 9:
			$UI/MarginContainer/VBoxContainer/NextLevel.text = 'Next Level: %smeteors' % value
			next_level = value
		else: $UI/MarginContainer/VBoxContainer/NextLevel.text = '-'
var high_score := 0:
	set(value):
		if value >= high_score:
			high_score = value
			$UI/MarginContainer/VBoxContainer/HighScore.text = 'High Score: %s' % value

var laser_speed := 600
var laser_cooldown := 0.6
var meteor_event := 1.1
var orb_event := 30

var player_pos

var pausable := false


# frequently accessed nodes
@onready var level: Label = $UI/MarginContainer2/PanelContainer/VBoxContainer/Level
@onready var difficulty_disp: Label = $UI/MarginContainer2/PanelContainer/VBoxContainer/Difficulty
@onready var fps_display: Label = $UI/MarginContainer3/FPS
@onready var level_up: Label = $UI/CenterBox/LevelUp
@onready var level_up_timer: Timer = $UI/CenterBox/LevelUp/Timer
@onready var level_up_duration: Timer = $UI/CenterBox/LevelUp/Duration


func set_event() -> void:
	meteor_event = (meteor_event + 0.1) * 2 / (difficulty + 1)
	orb_event -= 5 if difficulty < 5 else -10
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
	await get_tree().process_frame
	pausable = true
	done.emit()
	time_spent = 0.0


func game_sound():
		$AudioStreamPlayer.stream = game_music
		$AudioStreamPlayer.volume_db = linear_to_db(0.3)
		$AudioStreamPlayer.play()


func _process(delta: float) -> void:
	var fps = Engine.get_frames_per_second()
	fps_display.text = '%sfps' % str(round(fps))
	if fps >= 50:
		fps_display.label_settings.font_color = Color('#00ff00')
		fps_display.label_settings.shadow_color = Color('#ffff00')
	elif fps >= 30:
		fps_display.label_settings.font_color = Color('#ffff00')
		fps_display.label_settings.shadow_color = Color('#ff0000')
	else:
		fps_display.label_settings.font_color = Color('#ff0000')
		fps_display.label_settings.shadow_color = Color('#ffff00')

	if pausable: time_spent += delta


func reset_game(full: bool = true) -> void:
	if full:
		reset.emit()
		player_health = 5
		time_spent = 0.0
		difficulty = 1
		high_score = score
		score = 0
		next_level = 20
		meteor_event = 1.1

	current_level = 0
	laser_speed = 600
	laser_cooldown = 0.6
	orb_event = 30
	pausable = true
	level_up_timer.stop()
	level_up.visible = false
	level_up_duration.stop()


func _on_duration_timeout() -> void:
	level_up.visible = false
	level_up_timer.stop()


func _on_timer_timeout() -> void:
	if level_up.label_settings.font_color != Color('#ff0000'):
		level_up.label_settings.font_color = Color('#ff0000')
		level_up.label_settings.shadow_color = Color('#ffff00')
	else:
		level_up.label_settings.font_color = Color('#ffff00')
		level_up.label_settings.shadow_color = Color('#ff0000')
	level_up_timer.start()
