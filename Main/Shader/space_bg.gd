extends ColorRect
## Drives the space background. Attach this to the ColorRect that has the ShaderMaterial (space_bg.gdshader).
## Keep space_bg.gdshader, space_bg_nebula.gdshader and this script in the same folder.
##
## Two things make it cheaper than drawing everything at full size:
##  * the nebula is soft, so it is drawn into a small SubViewport (space_bg_nebula.gdshader) and stretched;
##  * on weak devices (phones, the web) the stars and planets can be drawn smaller too: see `render_shrink`.

@export var nebula_shader: Shader = preload("space_bg_nebula.gdshader")
@export_range(1, 8) var nebula_downscale := 4.0      # nebula size divider: 1 = full size, 2 = half, 4 = quarter (use 2 if toon is above about 0.8)
@export_range(1.0, 4.0, 0.25) var render_shrink := 1.0       # 1 = everything at full size; 2 = stars and planets at half size (about 1.8x faster, tiny sparkles get softer)
@export_range(1.0, 4.0, 0.25) var web_render_shrink := 1.0   # the same setting, used instead of the one above in a web export (try 1.5 or 2 if it is still slow)
@export var unit := 768.0                          # window pixels per shader unit; fixed, so a bigger window shows more sky
@export var scroll_speed := 0.05                   # SCROLL_SPEED from the pygame version
@export var idle_boost := 15.0                     # background speed multiplier normally...
@export var accel_boost := 55.0                    # ...and while the player accelerates (15 + 40)
@export var random_seed := true                    # new sky every run; untick it and set `seed` in the material for a fixed sky

var accelerating := false                          # set this from your player script
var _shrink := 1.0                                 # the render_shrink actually in use
var _time := 0.0
var _scroll := Vector2.ZERO
var _mat: ShaderMaterial                           # the material you assigned (space_bg.gdshader)
var _main_vp: SubViewport                          # only used when render_shrink > 1
var _nebula_vp: SubViewport
var _nebula_mat: ShaderMaterial
# values you set on the main material that the nebula layer needs as well
const SHARED := ["seed", "toon", "nebula_amount"]
const BLIT_CODE := "shader_type canvas_item;\nuniform sampler2D tex : filter_linear, repeat_disable;\nvoid fragment() { COLOR = texture(tex, UV); }\n"


func _ready() -> void:
	Global.reset.connect(new_seed)
	mouse_filter = Control.MOUSE_FILTER_IGNORE      # don't swallow clicks and taps meant for the game
	_mat = material as ShaderMaterial
	if _mat == null:
		push_error("space_bg.gd: give this ColorRect a ShaderMaterial that uses space_bg.gdshader.")
		set_process(false)
		return
	_shrink = web_render_shrink if OS.has_feature("web") else render_shrink
	if random_seed:
		_mat.set_shader_parameter("seed", randi() % 1000000)
	_build_main_layer()
	_build_nebula_layer()
	resized.connect(_update_size)
	_update_size()
	update_background(0.0, _scroll)


func new_seed() -> void:
	_mat.set_shader_parameter("seed", randi() % 1000000)
	_build_main_layer()
	_build_nebula_layer()
	resized.connect(_update_size)
	_update_size()
	update_background(0.0, _scroll)


## When the shrink is above 1: the stars and planets are drawn into a smaller SubViewport, this node just shows the result.
func _build_main_layer() -> void:
	if _shrink <= 1.0:
		return
	_main_vp = SubViewport.new()
	_main_vp.disable_3d = true
	_main_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_main_vp)
	var inner := ColorRect.new()
	inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner.material = _mat
	_main_vp.add_child(inner)
	var blit := ShaderMaterial.new()
	blit.shader = Shader.new()
	blit.shader.code = BLIT_CODE
	blit.set_shader_parameter("tex", _main_vp.get_texture())
	material = blit


func _build_nebula_layer() -> void:
	if nebula_shader == null:
		push_error("space_bg.gd: no nebula shader assigned (Inspector > Nebula Shader).")
		return
	_nebula_vp = SubViewport.new()
	_nebula_vp.disable_3d = true
	_nebula_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_nebula_vp)
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_nebula_mat = ShaderMaterial.new()
	_nebula_mat.shader = nebula_shader
	rect.material = _nebula_mat
	_nebula_vp.add_child(rect)
	_mat.set_shader_parameter("nebula_tex", _nebula_vp.get_texture())


func _update_size() -> void:
	var drawn := Vector2i(maxi(1, roundi(size.x / _shrink)), maxi(1, roundi(size.y / _shrink)))   # size of the stars/planets picture
	if _main_vp != null:
		_main_vp.size = drawn
	var drawn_unit := unit * drawn.y / maxf(size.y, 1.0)
	_mat.set_shader_parameter("rect_size", Vector2(drawn))
	_mat.set_shader_parameter("unit", drawn_unit)
	_mat.set_shader_parameter("pixel_scale", size.y / drawn.y)       # screen pixels per drawn pixel
	if _nebula_vp != null:
		var small := Vector2i(maxi(1, roundi(drawn.x / nebula_downscale)), maxi(1, roundi(drawn.y / nebula_downscale)))
		_nebula_vp.size = small
		_nebula_mat.set_shader_parameter("rect_size", Vector2(small))
		_nebula_mat.set_shader_parameter("unit", drawn_unit * small.y / drawn.y)   # same sky, fewer pixels


## Sets everything the shaders need for one moment. _process() calls this every frame.
func update_background(time: float, scroll: Vector2) -> void:
	_mat.set_shader_parameter("game_time", time)
	_mat.set_shader_parameter("scroll", scroll)
	if _nebula_mat != null:
		_nebula_mat.set_shader_parameter("scroll", scroll)
		for key in SHARED:
			_nebula_mat.set_shader_parameter(key, _mat.get_shader_parameter(key))    # null = back to the default


func _process(delta: float) -> void:
	_time += delta
	_scroll.y += scroll_speed * (accel_boost if accelerating else idle_boost) * delta
	update_background(_time, _scroll)

	if Input.is_action_pressed("accelerate") or Input.is_action_pressed('ui_up'): accelerating = true
	else: accelerating = false

	Global.time_spent += delta
