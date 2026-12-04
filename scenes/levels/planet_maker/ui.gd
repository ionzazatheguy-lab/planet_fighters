extends CanvasLayer

@export var settings:PlanetSettings
@export var shader_setting:ShaderMaterial
var default_setting:PlanetSettings
var default_shader_setting:ShaderMaterial

#mountains
@onready var planet_maker: Label = $mesh/VBoxContainer/Planet_maker
@onready var mountain_height: Label = $mesh/VBoxContainer/mountain_height
@onready var mountain_height_hs: HScrollBar = $mesh/VBoxContainer/mountain_height_hs
@onready var mountain_exponent: Label = $mesh/VBoxContainer/mountain_exponent
@onready var mountain_exponent_hs: HScrollBar = $mesh/VBoxContainer/mountain_exponent_hs


#noise
@onready var noise_textture: Label = $mesh/VBoxContainer/Noise_textture
@onready var seed: Label = $mesh/VBoxContainer/seed
@onready var seed_picker: SpinBox = $mesh/VBoxContainer/seed_picker
@onready var noise_zoom: Label = $mesh/VBoxContainer/noise_zoom
@onready var noise_zoom_hs: HScrollBar = $mesh/VBoxContainer/noise_zoom_hs

@onready var reset: Button = $mesh/VBoxContainer/reset

#shaders

@onready var shader: Label = $mesh/shaders/shader
@onready var low: Label = $mesh/shaders/low
@onready var low_hs: HScrollBar = $mesh/shaders/low_hs
@onready var mid: Label = $mesh/shaders/mid
@onready var mid_hs: HScrollBar = $mesh/shaders/mid_hs
@onready var high: Label = $mesh/shaders/high
@onready var high_hs: HScrollBar = $mesh/shaders/high_hs
@onready var shader_colors: Label = $mesh/shaders/shader_colors
@onready var deep: Label = $mesh/shaders/deep
@onready var deep_cp: ColorPickerButton = $mesh/shaders/deep_cp
@onready var low_color: Label = $mesh/shaders/low_color
@onready var low_cp: ColorPickerButton = $mesh/shaders/low_cp
@onready var medium_coloir: Label = $mesh/shaders/medium_coloir
@onready var medium_cp: ColorPickerButton = $mesh/shaders/medium_cp
@onready var high_color: Label = $mesh/shaders/high_color
@onready var high_cp: ColorPickerButton = $mesh/shaders/high_cp



func _ready() -> void:
	
	if settings == null:
		settings = PlanetSettings.new()
	default_setting = settings.duplicate(true)
	if shader_setting == null :
		shader_setting  = ShaderMaterial.new()
	default_shader_setting = shader_setting.duplicate(true)

	# Configure ranges (adjust min/max/step to taste)
	set_values(mountain_height_hs , 0.0 , 10.0 , 0.015)

	set_values(mountain_exponent_hs,0.1 , 3.0 , 0.05)

	set_values(seed_picker , -2147483648 , 2147483647 , 1)

	set_values(noise_zoom_hs , 0.01 , 0.2 , 0.01)
	
#	shader vallues
	var shaders_names = [low_hs,mid_hs , high_hs]
	for i in shaders_names:
		set_values(i , 0.0 , 1.0 , 0.01)
	
	
	
	_sync_from_settings()
	_connect_signals()
	
	
func _sync_from_settings() -> void:
	mountain_height_hs.value = settings.mountain_height
	mountain_exponent_hs.value = settings.mountain_exponent
	low_hs.value  = shader_setting.get_shader_parameter("level_low")
	mid_hs.value  = shader_setting.get_shader_parameter("level_mid")
	high_hs.value  = shader_setting.get_shader_parameter("level_high")
	deep_cp.color = shader_setting.get_shader_parameter("color_deep")
	low_cp.color = shader_setting.get_shader_parameter("color_low")
	medium_cp.color = shader_setting.get_shader_parameter("color_mid")
	high_cp.color = shader_setting.get_shader_parameter("color_high")
	
	if settings.terrain_noise:
		seed_picker.value = settings.terrain_noise.seed
		noise_zoom_hs.value = settings.terrain_noise.frequency

func _connect_signals() -> void:
	mountain_height_hs.value_changed.connect(func(v: float) -> void:
		settings.mountain_height = v
	)
	mountain_exponent_hs.value_changed.connect(func(v: float) -> void:
		settings.mountain_exponent = v
	)
	seed_picker.value_changed.connect(func(v: float) -> void:
		if settings.terrain_noise:
			settings.terrain_noise.seed = int(v)
			settings.emit_changed()
	)
	noise_zoom_hs.value_changed.connect(func(v: float) -> void:
		if settings.terrain_noise:
			settings.terrain_noise.frequency = v
			settings.emit_changed()
	)
	var sliders = {
		low_hs : "level_low",
		mid_hs : "level_mid",
		high_hs: "level_high"
	}
	for slider in sliders:
		slider.value_changed.connect(_set_shader.bind(sliders[slider]))
#		bind() passes the parameter name after the signal's own value
	var color_pickers = {
		deep_cp : "color_deep",
		low_cp : "color_low",
		medium_cp : "color_med",
		high_cp : "color_high"
	}
	for color in color_pickers:
		color.color_changed.connect(_set_shader.bind(color_pickers[color]))

func _on_reset_pressed() -> void:
	if default_setting == null:
		return
	
	settings.mountain_height = default_setting.mountain_height
	settings.mountain_exponent = default_setting.mountain_exponent
	settings.mask_sharpness = default_setting.mask_sharpness
	settings.terrain_scale = default_setting.terrain_scale
	
	if default_setting.terrain_noise:
		if settings.terrain_noise == null:
			settings.terrain_noise = FastNoiseLite.new()
		settings.terrain_noise.frequency = default_setting.terrain_noise.frequency
		settings.terrain_noise.seed = default_setting.terrain_noise.frequency
	
	if default_setting.continent_mask:
			if settings.continent_mask == null:
				settings.continent_mask = FastNoiseLite.new()
			settings.continent_mask.seed = default_setting.continent_mask.seed
			settings.continent_mask.frequency = default_setting.continent_mask.frequency
	_sync_from_settings()
	settings.emit_changed()


func _on_reset_shaders_pressed() -> void:
	if default_shader_setting == null:
		return
	var params = ["level_low", "level_mid", "level_high", "color_deep", "color_low", "color_mid", "color_high"]
	for p in params :
		shader_setting.set_shader_parameter(p, default_shader_setting.get_shader_parameter(p))
	

func set_values(hs, min , max ,step):
	hs.max_value = max
	hs.min_value = min
	hs.step = step
	
func _set_shader(value: Variant, param: String) -> void:
	shader_setting.set_shader_parameter(param, value)
