extends Control

func _ready():
	GameManager.play_bgm("title")



func _on_start_button_pressed() -> void:
	GameManager.play_select_sound()
	GameManager.go_to_scene("stage_menu")


func _on_quit_button_pressed() -> void:
	GameManager.play_select_sound()
	get_tree().quit()
