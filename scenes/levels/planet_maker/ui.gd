extends CanvasLayer

@export var settings:PlanetSettings

#mountains
@onready var planet_maker: Label = $HBoxContainer/VBoxContainer/Planet_maker
@onready var mountain_height: Label = $HBoxContainer/VBoxContainer/mountain_height
@onready var mountain_height_hs: HScrollBar = $HBoxContainer/VBoxContainer/mountain_height_hs
@onready var mountain_exponent: Label = $HBoxContainer/VBoxContainer/mountain_exponent
@onready var mountain_exponent_hs: HScrollBar = $HBoxContainer/VBoxContainer/mountain_exponent_hs

#noise
@onready var noise_textture: Label = $HBoxContainer/VBoxContainer2/Noise_textture
@onready var seed: Label = $HBoxContainer/VBoxContainer2/seed
@onready var seed_picker: SpinBox = $HBoxContainer/VBoxContainer2/seed_picker
@onready var noise_zoom: Label = $HBoxContainer/VBoxContainer2/noise_zoom
@onready var noise_zoom_hs: HScrollBar = $HBoxContainer/VBoxContainer2/noise_zoom_hs



func _ready() -> void:
	if settings == null:
		settings = PlanetSettings.new()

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

	noise_zoom_hs.min_value = 1.0
	noise_zoom_hs.max_value = 100.0
	noise_zoom_hs.step = 0.5

	_sync_from_settings()
	_connect_signals()
	
	
func _sync_from_settings() -> void:
	mountain_height_hs.value = settings.mountain_height
	mountain_exponent_hs.value = settings.mountain_exponent

	if settings.terrain_noise:
		seed_picker.value = settings.terrain_noise.seed
	noise_zoom_hs.value = settings.terrain_scale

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
		settings.terrain_scale = v
	)
	
