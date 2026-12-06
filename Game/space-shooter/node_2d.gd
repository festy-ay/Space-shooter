extends Node2D

var urls: Array[String] = [
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/images/laser.png',
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/audio/laser.wav',
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/audio/explosion.wav',
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/audio/damage.ogg',
	'https://raw.githubusercontent.com/clear-code-projects/5games/main/space%20shooter/audio/game_music.wav'
]

#var _http: HTTPRequest
#var is_downloading: bool = false
#var current_url_index: int = 0
#
#func _ready() -> void:
	#print("Files are saved here: ", OS.get_user_data_dir())
	#$ProgressBar.visible = true
	#_start_next_download()
#
## We use this function to kick off the next item in the list
#func _start_next_download() -> void:
	#if current_url_index >= urls.size():
		#print("All downloads complete!")
		#$ProgressBar.visible = false
		#return
		#
	#var url = urls[current_url_index]
	#
	## Extract the filename from the URL (e.g., "laser.png" from ".../images/laser.png")
	#var filename = url.split("/")[-1]
	#var save_path = "user://tmp/" + filename
	#
	#print("Starting download: ", filename)
	#download_file(url, save_path)
#
#func download_file(url: String, save_path: String) -> bool:
	#if is_downloading:
		#return false
		#
	#is_downloading = true
	#DirAccess.make_dir_recursive_absolute(save_path.get_base_dir())
#
	#var tmp_path := save_path + ".part"
	#
	#_http = HTTPRequest.new()
	#_http.download_file = tmp_path 
	#add_child(_http)
	#
	#_http.request_completed.connect(_on_download_finished.bind(save_path, tmp_path))
#
	#if _http.request(url) != OK:
		#_http.queue_free()
		#_http = null
		#is_downloading = false
		#print("Failed to start request!")
		#return false
		#
	#return true
#
#func _on_download_finished(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray, final_path: String, tmp_path: String) -> void:
	#if _http:
		#_http.queue_free()
		#_http = null
#
	#is_downloading = false
#
	#if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		#DirAccess.remove_absolute(tmp_path)
		#push_error("Download failed with result %d and code %d" % [result, response_code])
	#else:
		#if DirAccess.rename_absolute(tmp_path, final_path) != OK:
			#push_error("Failed to rename downloaded file.")
		#else:
			#print("Successfully saved: ", final_path)
#
	## Move to the next file in the array!
	#current_url_index += 1
	#_start_next_download()
#
## ONLY use _process to update the progress bar UI
#func _process(_delta: float) -> void:
	#if is_downloading and _http:
		#var total_size = _http.get_body_size()
		#var downloaded_bytes = _http.get_downloaded_bytes()
		#
		## Only update if the server sent the total file size
		#if total_size > 0:
			#$ProgressBar.max_value = total_size
			#$ProgressBar.value = downloaded_bytes
#









@onready var progress_bar = $ProgressBar
@onready var label = $Label

func _ready() -> void:
	for url in urls:
		var file_extension = url.split('/')[-1].split('.')[-1]
		
		# Start the download
		var file_data: PackedByteArray = await get_assets(url, _update_display)
		
		# Check if we actually got data back
		if file_data.size() > 0:
			print("Successfully downloaded to memory! Size: ", file_data.size())
			
			if file_extension == 'png':
				# --- Example: Loading the image from memory ---
				var image = Image.new()
				var error = image.load_png_from_buffer(file_data)
				if error == OK:
					var texture = ImageTexture.create_from_image(image)
					
					# 1. Create the Sprite2D node in memory
					var new_sprite = Sprite2D.new()
					new_sprite.texture = texture
					
					# 2. Position it wherever you want (optional)
					new_sprite.position = Vector2(500, 300) 
					
					# 3. Add it to the scene tree so it actually shows up
					add_child(new_sprite)

	await get_tree().create_timer(1.0).timeout

# This is the function passed as 'display_callback'
func _update_display(message: String, percent: float, is_error: bool) -> void:
	if is_error:
		label.text = "❌ " + message
		label.modulate = Color.RED
		print(message)
	else:
		label.text = message
		label.modulate = Color.WHITE
		progress_bar.value = percent
		print(message)


# We use 'await' to make this function asynchronous.
# 'display_callback' is a Callable (a reference to a function).
func get_assets(url: String, display_callback: Callable) -> PackedByteArray:
	var file_name: String = url.split("/")[-1]
	
	# Create the HTTPRequest node
	var http = HTTPRequest.new()
	
	# Set timeout (15 seconds for desktop, but Web handles timeouts differently).
	# Godot's HTTPRequest timeout applies to the connection/request phase.
	http.timeout = 15.0 
	add_child(http)

	# Add the User-Agent header so GitHub doesn't reject the request.
	# In Godot 4, headers are passed as a PackedStringArray.
	var headers = ["User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)"]

	display_callback.call("Getting %s..." % file_name, 0.0, false)
	display_callback.call("Downloading %s..." % file_name, 0.0, false)

	# Start the request. Note: We do NOT set http.download_file!
	var err = http.request(url, headers)
	
	if err != OK:
		display_callback.call("Downloading %s failed!\nFailed to start request. Error code: %d" % [file_name, err], 0.0, true)
		http.queue_free()
		return PackedByteArray()

	# --- PROGRESS LOOP ---
	# While the request is active, we poll for progress and update the UI.
	# This mimics the Python `while True: buffer = response.read()` loop.
	while http.get_http_client_status() == HTTPClient.STATUS_REQUESTING or http.get_http_client_status() == HTTPClient.STATUS_BODY:
		var downloaded = http.get_downloaded_bytes()
		var total_size = http.get_body_size()
		
		if total_size > 0:
			var percent = (float(downloaded) / float(total_size)) * 100.0
			var kb_downloaded = downloaded / 1024.0
			var kb_total = total_size / 1024.0
			display_callback.call("Downloading %s...\n(%.1f KB/%.1f KB) %.1f%%" % [file_name, kb_downloaded, kb_total, percent], percent, false)
		else:
			# Fallback if server doesn't provide file size
			var kb_downloaded = downloaded / 1024.0
			display_callback.call("Downloaded: %.1f KB..." % kb_downloaded, 100.0, false)
			
		# Wait for the next frame before checking again
		await get_tree().process_frame

	# --- COMPLETION ---
	# Wait for the final signal to get the result array
	var result = await http.request_completed
	# result format: [result_code, response_code, headers, body]
	var result_code = result[0]
	var response_code = result[1]
	var body: PackedByteArray = result[3]

	http.queue_free() # Clean up the node

	if result_code == HTTPRequest.RESULT_SUCCESS and response_code == 200:
		display_callback.call("Downloaded %d bytes from %s" % [body.size(), url], 100.0, false)
		return body # Return the in-memory bytes!
	else:
		# Handle timeout or network errors
		var error_msg = "Download failed. Result code: %d, Response code: %d" % [result_code, response_code]
		if result_code == HTTPRequest.RESULT_TIMEOUT:
			error_msg = "Attempt %s timed out for %s" % [file_name, url]

		display_callback.call(error_msg, 0.0, true)
		return PackedByteArray()
