extends AnimatableBody2D

@export var move_distance = Vector2(200, 0)  # 이동 거리 (x: 수평, y: 수직)
@export var move_speed = 100.0  # 이동 속도
@export var wait_time = 0.5  # 끝점에서 대기 시간

var start_pos: Vector2
var end_pos: Vector2
var target_pos: Vector2
var wait_timer = 0.0
var waiting = false

func _ready():
	start_pos = global_position
	end_pos = global_position + move_distance
	target_pos = end_pos

func _physics_process(delta):
	if waiting:
		wait_timer -= delta
		if wait_timer <= 0.0:
			waiting = false
			target_pos = start_pos if global_position.distance_to(end_pos) < 5.0 else end_pos
		return

	global_position = global_position.move_toward(target_pos, move_speed * delta)

	if global_position.distance_to(target_pos) < 2.0:
		global_position = target_pos
		waiting = true
		wait_timer = wait_time
		target_pos = start_pos if target_pos == end_pos else end_pos
