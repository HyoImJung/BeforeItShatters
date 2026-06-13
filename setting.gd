extends CanvasLayer

@export var bgm_on_texture: Texture2D
@export var bgm_off_texture: Texture2D
@export var sfx_on_texture: Texture2D
@export var sfx_off_texture: Texture2D

@onready var bgm_button = $Control/BGMButton
@onready var sfx_button = $Control/SFXButton
@onready var close_button = $Control/CloseButton

func _ready():
	visible = false
	close_button.pressed.connect(_on_close)
	bgm_button.pressed.connect(_on_bgm_toggle)
	sfx_button.pressed.connect(_on_sfx_toggle)
	update_buttons()

func open():
	visible = true
	get_tree().paused = true

func close():
	visible = false
	get_tree().paused = false

func update_buttons():
	if GameManager.bgm_enabled:
		bgm_button.texture_normal = bgm_on_texture
	else:
		bgm_button.texture_normal = bgm_off_texture

	if GameManager.sfx_enabled:
		sfx_button.texture_normal = sfx_on_texture
	else:
		sfx_button.texture_normal = sfx_off_texture

func _on_bgm_toggle():
	GameManager.play_select_sound()
	GameManager.set_bgm(not GameManager.bgm_enabled)
	update_buttons()

func _on_sfx_toggle():
	GameManager.play_select_sound()
	GameManager.set_sfx(not GameManager.sfx_enabled)
	update_buttons()

func _on_close():
	GameManager.play_select_sound()
	close()
