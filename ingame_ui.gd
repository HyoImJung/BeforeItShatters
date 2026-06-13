extends CanvasLayer

@onready var settings_button = $Control/SettingsButton
@onready var restart_button = $Control/RestartButton
@onready var menu_button = $Control/MenuButton

signal settings_pressed
signal restart_pressed
signal menu_pressed

func _ready():
	settings_button.pressed.connect(func(): settings_pressed.emit())
	restart_button.pressed.connect(func(): restart_pressed.emit())
	menu_button.pressed.connect(func(): menu_pressed.emit())
