extends StaticBody2D

@export var linked_button: NodePath

@onready var col = $CollisionShape2D
@onready var sprite = $Sprite2D

func _ready():
	if linked_button:
		var button = get_node(linked_button)
		button.button_pressed.connect(func(): set_active(true))
		button.button_released.connect(func(): set_active(false))
	await get_tree().physics_frame  # 물리 프레임 한 번 기다림
	set_active(false)

func set_active(value: bool):
	col.set_deferred("disabled", !value)
	visible = value
