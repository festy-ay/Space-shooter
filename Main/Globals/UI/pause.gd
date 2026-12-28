extends Button


func _input(event: InputEvent) -> void:
	if event.is_action_pressed('pause'): _on_pressed()
	if event.is_action_pressed('ui_cancel'):
		$"../ColorRect".visible = true
		await get_tree().process_frame
		get_tree().quit()


@onready var pause: PanelContainer = $"../PanelContainer"
func _on_pressed() -> void:
	if Global.pausable == true:
		# To pause the game
		get_tree().paused = not get_tree().paused
		pause.visible = not pause.visible
		await get_tree().process_frame


var _panel_stylebox: StyleBoxFlat
func _ready() -> void:
	Global.game_lost.connect(reload)
	_panel_stylebox = pause.get_theme_stylebox("panel").duplicate()
	pause.add_theme_stylebox_override("panel", _panel_stylebox)


func reload() -> void:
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


var red = 1
var blue = 1
var green = 1
var decrease = true

func _physics_process(delta: float) -> void:
	if get_tree().paused == true:
		red += -randf_range(0.1, 0.5) * delta if decrease else randf_range(0.1, 0.5) * delta
		blue += -randf_range(0.1, 0.5) * delta if decrease else randf_range(0.1, 0.5) * delta
		green += -randf_range(0.1, 0.5) * delta if decrease else randf_range(0.1, 0.5) * delta

		if red <= 0: decrease = false
		elif red >= 1: decrease = true

		_panel_stylebox.border_color = Color(red, blue, green, 0.8)
		_panel_stylebox.shadow_color = Color(red, blue, green, 0.6)
