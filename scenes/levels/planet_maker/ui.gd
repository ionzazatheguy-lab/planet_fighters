extends CanvasLayer

@export var settings:PlanetSettings
@export var shader_setting:ShaderMaterial
var default_setting:PlanetSettings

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




func _ready() -> void:
	
	if settings == null:
		settings = PlanetSettings.new()
	default_setting = settings.duplicate(true)

	# Configure ranges (adjust min/max/step to taste)
	mountain_height_hs.min_value = 0.0
	mountain_height_hs.max_value = 10.0
	mountain_height_hs.step = 0.05

	mountain_exponent_hs.min_value = 0.1
	mountain_exponent_hs.max_value = 3.0
	mountain_exponent_hs.step = 0.05

	seed_picker.min_value = -2147483648
	seed_picker.max_value = 2147483647
	seed_picker.step = 1

	noise_zoom_hs.min_value = 0.01
	noise_zoom_hs.max_value = 0.2
	noise_zoom_hs.step = 0.01

	_sync_from_settings()
	_connect_signals()
	
	
func _sync_from_settings() -> void:
	mountain_height_hs.value = settings.mountain_height
	mountain_exponent_hs.value = settings.mountain_exponent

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
