extends Node2D

@export var stage_number = 1  # 씬마다 1, 2, 3으로 설정

@onready var game_over_ui = $GameOverUI
@onready var clear_ui = $ClearUI
@onready var retry_button = $GameOverUI/Control/RetryButton
@onready var game_over_menu_button = $GameOverUI/Control/MenuButton
@onready var next_button = $ClearUI/Control/NextButton
@onready var clear_menu_button = $ClearUI/Control/MenuButton
@onready var settings_popup = $Settings
@onready var ingame_ui = $InGameUI

func _ready():
	GameManager.play_bgm("stage")
	game_over_ui.visible = false
	clear_ui.visible = false
	
	ingame_ui.settings_pressed.connect(func(): settings_popup.open())
	ingame_ui.restart_pressed.connect(_on_retry)
	ingame_ui.menu_pressed.connect(_on_menu)
	retry_button.pressed.connect(_on_retry)
	game_over_menu_button.pressed.connect(_on_menu)
	next_button.pressed.connect(_on_next)
	clear_menu_button.pressed.connect(_on_menu)

func show_game_over():
	get_tree().paused = true
	game_over_ui.visible = true
	ingame_ui.visible = false

func show_clear():
	get_tree().paused = true
	clear_ui.visible = true
	ingame_ui.visible = false

func _on_retry():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu():
	get_tree().paused = false
	GameManager.go_to_scene("stage_menu")

func _on_next():
	get_tree().paused = false
	match stage_number:
		1: GameManager.go_to_scene("stage_1")
		2: GameManager.go_to_scene("stage_2")
		3: GameManager.go_to_scene("stage_menu")  # 마지막 스테이지면 메뉴로
