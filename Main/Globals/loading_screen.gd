extends CanvasLayer


@onready var progress_bar = $ColorRect/ProgressBar
@onready var label = $ColorRect/ProgressBar/CenterContainer2/Status

var urls: Array = [
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/images/laser.png',
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/audio/laser.wav',
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/audio/explosion.wav',
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/audio/damage.ogg',
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/audio/game_music.wav'
]


# This dictionary will hold all your files in RAM.
# Key = filename (e.g., "laser.png"), Value = PackedByteArray
var downloaded_assets: Dictionary = {}

func download_all_assets(urls: Array, display_callback: Callable) -> void:
	# Loop through the list of URLs one by one
	for i in range(urls.size()):
		var url = urls[i]
		var file_name = url.get_file() # Extracts e.g., "laser.png" from the URL
		var current_num = i + 1
		
		display_callback.call("Starting download %d/%d: %s" % [current_num, urls.size(), file_name], 0.0, false)
		
		# Wait for this specific file to download into RAM
		var file_data = await _download_single_to_ram(url, file_name, current_num, urls.size(), display_callback)
		
		# If it succeeded, store it in the dictionary
		if file_data.size() > 0:
			downloaded_assets[file_name] = file_data
			print("✅ Saved %s to RAM (Size: %d bytes)" % [file_name, file_data.size()])
		else:
			push_error("❌ Failed to download %s" % file_name)
			
	# All done!
	display_callback.call("All downloads complete!", 100.0, false)
	print("All files are in RAM. Ready to use!")


func _download_single_to_ram(url: String, file_name: String, current_idx: int, total_files: int, display_callback: Callable) -> PackedByteArray:
	var http = HTTPRequest.new()
	http.timeout = 10.0
	http.accept_gzip = false # Prevents GitHub CDN decompression stalls
	http.use_threads = false # Avoids thread-polling race conditions
	add_child(http)

	var is_done = false
	var final_data = PackedByteArray()

	http.request_completed.connect(func(result, code, _headers, body):
		if result == HTTPRequest.RESULT_SUCCESS and code == 200:
			final_data = body
		else:
			push_error("⚠️ Failed %s (Result: %d, Code: %d)" % [file_name, result, code])
		is_done = true
	)

	var headers = ["User-Agent: GodotEngine/4.0"]
	var err = http.request(url, headers)
	if err != OK:
		http.queue_free()
		return PackedByteArray()

	# Hard manual timeout fallback (12 seconds max)
	var start_time = Time.get_ticks_msec()
	var max_wait_ms = 12000

	while not is_done:
		# Force-abort if Godot's internal HTTPRequest stalls at 100%
		if Time.get_ticks_msec() - start_time > max_wait_ms:
			push_error("⏱️ Hard timeout triggered for %s (Status: %d)" % [file_name, http.get_http_client_status()])
			http.cancel_request()
			break

		var downloaded = http.get_downloaded_bytes()
		var total_size = http.get_body_size()
		
		if total_size > 0:
			var percent = (float(downloaded) / float(total_size)) * 100.0
			display_callback.call("[%d/%d] %s: %.1f%% (%.1f/%.1f KB)" % [current_idx, total_files, file_name, percent, downloaded / 1024.0, total_size / 1024.0], percent, false)
		else:
			display_callback.call("[%d/%d] %s: %.1f KB" % [current_idx, total_files, file_name, downloaded / 1024.0], 50.0, false)

		await get_tree().process_frame
		
	http.queue_free()
	return final_data


func _ready() -> void:
	await get_tree().create_timer(4.0).timeout
	$ColorRect.visible = true
	$ColorRect2.visible = false
	$ColorRect2.queue_free()

	# Start the downloads
	await download_all_assets(urls, _update_ui)

	# --- ALL FILES ARE NOW IN RAM ---

	# 1. Load the Image
	if downloaded_assets.has("laser.png"):
		var img = Image.new()
		img.load_png_from_buffer(downloaded_assets["laser.png"])
		$Sprite2D.texture = ImageTexture.create_from_image(img)

	# 2. Load the Audio
	if downloaded_assets.has("laser.wav"):
		var audio = AudioStreamWAV.load_from_buffer(downloaded_assets["laser.wav"])
		$AudioStreamPlayer.stream = audio
		$AudioStreamPlayer.play()


func _update_ui(message: String, percent: float, _is_error: bool) -> void:
	label.text = message
	progress_bar.set_value_no_signal(percent)
