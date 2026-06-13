extends StaticBody2D

var is_being_carried = false
var push_velocity = 0.0
var vertical_velocity = 0.0
@export var push_resistance = 6.0
@export var gravity = 980.0

func _ready():
	add_to_group("block")

func set_carried(value: bool):
	is_being_carried = value
	$CollisionShape2D.set_deferred("disabled", value)

func _physics_process(delta):
	if is_being_carried:
		push_velocity = 0.0
		vertical_velocity = 0.0
		return

	vertical_velocity += gravity * delta
	push_velocity = lerp(push_velocity, 0.0, push_resistance * delta)

	var motion = Vector2(push_velocity, vertical_velocity) * delta
	var collision = move_and_collide(motion)

	if collision:
		if collision.get_normal().y < -0.5:
			vertical_velocity = 0.0
		if abs(collision.get_normal().x) > 0.5:
			push_velocity = 0.0
