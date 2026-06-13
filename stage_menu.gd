extends Control

@onready var stage1_button = $HBoxContainer/Stage1Button
@onready var stage2_button = $HBoxContainer/Stage2Button
@onready var stage3_button = $HBoxContainer/Stage3Button
@onready var clear_mark1 = $HBoxContainer/Stage1Button/clearMark1
@onready var clear_mark2 = $HBoxContainer/Stage2Button/clearMark2
@onready var clear_mark3 = $HBoxContainer/Stage3Button/clearMark3

@onready var settings_popup = $Settings

func _ready():
	GameManager.play_bgm("title")
	update_buttons()

func update_buttons():
	var cleared = GameManager.cleared_stages

	# 버튼 활성화/비활성화
	stage1_button.disabled = false
	stage2_button.disabled = cleared < 1
	stage3_button.disabled = cleared < 2

	# 클리어 마크 표시
	clear_mark1.visible = cleared >= 1
	clear_mark2.visible = cleared >= 2
	clear_mark3.visible = cleared >= 3



func _on_stage_1_button_pressed() -> void:
	GameManager.play_select_sound()
	GameManager.go_to_scene("tutorial")


func _on_stage_2_button_pressed() -> void:
	GameManager.play_select_sound()
	GameManager.go_to_scene("stage_1")


func _on_stage_3_button_pressed() -> void:
	GameManager.play_select_sound()
	GameManager.go_to_scene("stage_2")


func _on_title_button_pressed() -> void:
	GameManager.play_select_sound()
	GameManager.go_to_scene("title")


func _on_settings_button_pressed() -> void:
	GameManager.play_select_sound()
	settings_popup.open()
