extends Control

@onready var mute_toggle: CheckButton = $Buttons/Mute
@onready var volume_slider: HSlider = $Buttons/Volume
@onready var close_button: Button = $Buttons/Exit
const SAVE_PATH := "user://settings.cfg"
var bus := AudioServer.get_bus_index("Master")
signal close_requested

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_settings()
	close_button.pressed.connect(func(): close_requested.emit())
	volume_slider.value_changed.connect(_on_volume_changed)
	mute_toggle.toggled.connect(_on_mute_toggled)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_mute_toggled(pressed: bool) -> void:
	AudioServer.set_bus_mute(bus, pressed)
	save_settings()


func _on_volume_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	save_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "muted", mute_toggle.button_pressed)
	cfg.set_value("audio", "volume", volume_slider.value)
	cfg.save(SAVE_PATH)
	
func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		mute_toggle.button_pressed = cfg.get_value("audio", "muted", false)
		volume_slider.value = cfg.get_value("audio", "volume", 1.0)
	AudioServer.set_bus_mute(bus, mute_toggle.button_pressed)
	AudioServer.set_bus_volume_db(bus, linear_to_db(volume_slider.value))
	
	
