extends StaticBody2D

signal button_pressed
signal button_released

enum ButtonType { COUNTER, TOGGLE }
@export var button_type: ButtonType = ButtonType.TOGGLE

var press_count = 0

@onready var button_sound = $ButtonSound
@onready var animated_sprite = $AnimatedSprite2D
@onready var detect_area = $DetectArea

func _ready():
	detect_area.body_entered.connect(_on_body_entered)
	detect_area.body_exited.connect(_on_body_exited)
	detect_area.area_entered.connect(_on_area_entered)
	detect_area.area_exited.connect(_on_area_exited)
	animated_sprite.play("off")

func is_active():
	return press_count > 0

func try_press():
	press_count += 1
	if press_count == 1:
		animated_sprite.play("on")
		GameManager.play_sfx(button_sound)
		button_pressed.emit()

func try_release():
	press_count -= 1
	if press_count <= 0:
		press_count = 0
		animated_sprite.play("off")
		button_released.emit()

func _on_body_entered(body):
	if body.is_in_group("player") or body.is_in_group("pottery"):
		try_press()

func _on_body_exited(body):
	if body.is_in_group("player") or body.is_in_group("pottery"):
		try_release()

func _on_area_entered(area):
	if area.get_parent().is_in_group("block"):
		try_press()

func _on_area_exited(area):
	if area.get_parent().is_in_group("block"):
		try_release()
