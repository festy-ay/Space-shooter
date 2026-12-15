extends CanvasLayer
## Loading screen: downloads the game's assets with a progress bar and a status label.
## GDScript version of url_get() / get_assets() / log() / imports() from the pygame game.

signal start_pressed                       # emitted when the player clicks / presses space after loading

@onready var progress_bar: ProgressBar = $ColorRect/VBoxContainer/ProgressBar
@onready var status_label: Label = $ColorRect/VBoxContainer/Status
@export var base_url := "https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/"
@export var stall_seconds := 15.0       # give up on a file if no data arrives for this long
@export var error_pause := 0.8          # seconds an error stays on screen
@export var use_cache := false          # keep downloads in user://downloads so the next launch doesn't download again


const RESULT_TEXT := {
	HTTPRequest.RESULT_CANT_CONNECT: "can't connect to the server",
	HTTPRequest.RESULT_CANT_RESOLVE: "can't find the server (no internet?)",
	HTTPRequest.RESULT_CONNECTION_ERROR: "connection error",
	HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR: "secure connection (TLS) failed",
	HTTPRequest.RESULT_NO_RESPONSE: "no response from the server",
	HTTPRequest.RESULT_TIMEOUT: "timed out (no data received)",
}

var _http: HTTPRequest          # the download in progress (so _process can read its progress)
var _last_bytes := 0
var _idle := 0.0                # seconds since the last bytes arrived
var _file_name := ""
var _had_error := false
var _waiting_for_start := false
var _start_text := ""
var _dots := 0
var _dot_time := 0.0


func _ready() -> void:
	progress_bar.min_value = 0.0
	progress_bar.max_value = 100.0
	await get_tree().create_timer(4.0).timeout
	$ColorRect/AnimatedSprite2D.queue_free()
	$ColorRect/VBoxContainer.visible = true
	imports()


func _process(delta: float) -> void:
	if _http != null:                                    # a download is running: show how far it is
		var total := _http.get_body_size()               # -1 until the server says how big the file is
		var got := _http.get_downloaded_bytes()
		if got != _last_bytes:
			_last_bytes = got
			_idle = 0.0
		else:
			_idle += delta
			if _idle >= stall_seconds:                   # nothing arrived for too long: give up on this file
				var stalled := _http
				_http = null
				stalled.cancel_request()
				stalled.request_completed.emit(HTTPRequest.RESULT_TIMEOUT, 0, PackedStringArray(), PackedByteArray())
				return
		if total > 0:
			percent = 100.0 * got / total
			_show("Downloading %s...\n(%.1f MB/%.1f MB) %.1f%%" % [_file_name, got / 1024.0 / 1024.0, total / 1024.0 / 1024.0, percent], percent, false)
		elif got > 0:
			_show("Downloading %s...\n%.1f KB" % [_file_name, got / 1024.0 / 1024.0], 50, false)
	elif _waiting_for_start:                             # animated dots after "Click or press space to begin"
		_dot_time += delta
		if _dot_time >= 0.5:
			_dot_time = 0.0
			_dots = (_dots + 1) % 4
			_show(_start_text + ".".repeat(_dots))


func _input(event: InputEvent) -> void:
	if not _waiting_for_start:
		return
	if event.is_action_pressed("attack"):
		_waiting_for_start = false
		start_pressed.emit()
		queue_free()


## Same job as your Python url_get(). Downloads `url` and returns
##   a Texture2D       for png / jpg / webp,
##   an AudioStream    for wav / ogg / mp3,
##   the raw bytes     (PackedByteArray) for anything else,
##   null              if something went wrong (the problem is shown on the label).
## Pass loop = true for sounds that should repeat (the game music).
## Download one file at a time: `await` each call before starting the next.
func url_get(url: String, loop := false) -> Variant:
	_file_name = url.get_file().uri_decode()
	var cache_file := "user://downloads/" + _file_name
	var from_cache := use_cache and FileAccess.file_exists(cache_file)
	var body := PackedByteArray()

	if from_cache:
		body = FileAccess.get_file_as_bytes(cache_file)
		_show("Loaded %s from the cache" % _file_name, 100.0, false)
	else:
		_show("Getting %s..." % _file_name, false)
		var http := HTTPRequest.new()
		add_child(http)
		_http = http
		_last_bytes = 0
		_idle = 0.0
		var err := http.request(url)
		if err != OK:
			return await _fail("Could not start downloading %s (%s)" % [_file_name, error_string(err)], http)

		var response: Array = await http.request_completed    # [result, response_code, headers, body]
		_http = null
		http.queue_free()
		if response[0] != HTTPRequest.RESULT_SUCCESS:
			return await _fail("Downloading %s failed: %s" % [_file_name, RESULT_TEXT.get(response[0], "error %d" % response[0])])
		if response[1] != 200:
			return await _fail("Downloading %s failed: HTTP %d" % [_file_name, response[1]])
		body = response[3]
		_show("Downloaded %s (%.1f KB)" % [_file_name, body.size() / 1024.0 / 1024.0], 100.0, false)

	var result: Variant = _decode(body, _file_name.get_extension().to_lower(), loop)
	if result == null:
		if from_cache:                                    # the cached copy is damaged: delete it and download a fresh one
			DirAccess.remove_absolute(cache_file)
			return await url_get(url, loop)
		return await _fail("Could not read %s (damaged file, or not the expected type)" % _file_name)
	if use_cache and not from_cache:                      # only keep files that were read successfully
		DirAccess.make_dir_recursive_absolute("user://downloads")
		var file := FileAccess.open(cache_file, FileAccess.WRITE)
		if file:
			file.store_buffer(body)
	return result


func _decode(body: PackedByteArray, ext: String, loop: bool) -> Variant:
	match ext:
		"png", "jpg", "jpeg", "webp":
			var image := Image.new()
			var err: Error
			match ext:
				"png": err = image.load_png_from_buffer(body)
				"webp": err = image.load_webp_from_buffer(body)
				_: err = image.load_jpg_from_buffer(body)
			return ImageTexture.create_from_image(image) if err == OK else null
		"wav":
			var wav := AudioStreamWAV.load_from_buffer(body)
			if wav != null and loop:
				wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
				wav.loop_begin = 0
				wav.loop_end = roundi(wav.get_length() * wav.mix_rate)   # without an end point the sound would play only once
			return wav
		"ogg":
			var ogg := AudioStreamOggVorbis.load_from_buffer(body)
			if ogg != null:
				ogg.loop = loop
			return ogg
		"mp3":
			var mp3 := AudioStreamMP3.load_from_buffer(body)
			if mp3 != null:
				mp3.loop = loop
			return mp3
	return body                                           # anything else: the raw bytes


## Shows the error, keeps it on screen long enough to read, and returns null.
func _fail(message: String, http: HTTPRequest = null) -> Variant:
	if http != null:
		_http = null
		http.queue_free()
	_had_error = true
	_show(message, percent, true)
	await get_tree().create_timer(error_pause).timeout
	return null


var percent := 0.0
var is_error := false
func _show(text: String, percentage = percent, error = is_error) -> void:
	status_label.text = text
	percent = percentage
	progress_bar.value = percent
	is_error = error
	progress_bar.self_modulate = Color.RED if is_error else Color.WHITE


## Same flow as your Python imports(): download everything, carry on if something fails,
## then wait for a click or the space bar.
func imports() -> void:
	_had_error = false
	Global.laser_texture = await url_get(base_url + "images/laser.png")
	Global.laser_sound = await url_get(base_url + "audio/laser.wav")
	Global.explosion_sound = await url_get(base_url + "audio/explosion.wav")
	Global.damage_sound = await url_get(base_url + "audio/damage.ogg")
	Global.game_music = await url_get(base_url + "audio/game_music.wav", true)   # true = loop

	if Global.laser_texture == null:                             # same fallback as the pygame version: a plain pink bar
		var image := Image.create_empty(8, 50, false, Image.FORMAT_RGBA8)
		image.fill(Color("#f0a0f0"))
		Global.laser_texture = ImageTexture.create_from_image(image)

	_start_text = "Click or press space to begin"
	if _had_error:
		_start_text = "Restart the game to download assets or continue without some assets!\n" + _start_text
	_waiting_for_start = true
	_dots = 0
	_dot_time = 0.0
	_show(_start_text)
	while _waiting_for_start:                             # _input() clears this flag on a click or space
		await get_tree().process_frame
