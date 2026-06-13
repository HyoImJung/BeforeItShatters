extends Area2D

signal stage_clear

var is_open = false

@export var stage_number = 1

@onready var open_sound = $OpenSound
@onready var locked_sound = $LockedSound
@onready var animated_sprite = $AnimatedSprite2D
@onready var locked_label = $LockedLabel
@onready var locked_icon = $LockedIcon

func _ready():
	animated_sprite.play("closed")
	body_entered.connect(_on_body_entered)
	locked_label.visible = false
	locked_icon.visible = false

func _input(event):
	if is_open:
		return
	if Input.is_action_just_pressed("interact"):
		var counter_buttons = get_tree().get_nodes_in_group("counter_button")
		var all_pressed = true
		for button in counter_buttons:
			if not button.is_active():
				all_pressed = false
				break

		var player = get_tree().get_first_node_in_group("player")
		var player_in_range = false
		if player:
			var dist = global_position.distance_to(player.global_position)
			player_in_range = dist < 100.0

		if player_in_range and all_pressed:
			open_door()
		elif player_in_range and not all_pressed:
			GameManager.play_sfx(locked_sound)
			var remaining = 0
			for button in counter_buttons:
				if not button.is_active():
					remaining += 1
			locked_label.text = "남은 버튼 : " + str(remaining) + "개"
			locked_label.visible = true
			locked_icon.visible = true
			await get_tree().create_timer(2.0).timeout
			locked_label.visible = false
			locked_icon.visible = false

func open_door():
	is_open = true
	GameManager.play_sfx(open_sound)
	animated_sprite.play("open")

func _on_body_entered(body):
	if is_open and body.is_in_group("pottery"):
		stage_clear.emit()
		GameManager.clear_stage(stage_number)
		var stage = get_tree().current_scene
		if stage.has_method("show_clear"):
			stage.show_clear()
