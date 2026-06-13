extends CharacterBody2D

@export var walk_speed = 150
@export var run_speed = 250
@export var crawl_speed = 80
@export var jump_speed = -400
@export var acceleration = 60
@export var friction = 20
@export var carry_range = 80.0
@export var carry_offset = Vector2(24, -16)
@export var push_speed = 80.0
@export var pickup_cooldown_time = 1.0  # 내려놓고 다시 들기까지 쿨타임

var coyote = false
var last_floor = false
var jumping = false
var carrying = false
var crawling = false
var pickup_cooldown = 0.0  # 내려놓기 후 쿨타임

var carried_object = null
var carried_type = ""
var is_running = false

@onready var stand_shape = $StandShape
@onready var crawl_shape = $CrawlShape

func set_crawling(is_crawling: bool):
	# 들고 있는 상태에서는 crawl 불가
	if carrying:
		crawling = false
		stand_shape.disabled = false
		crawl_shape.disabled = true
		return
	crawling = is_crawling
	stand_shape.disabled = is_crawling
	crawl_shape.disabled = !is_crawling

func try_pickup():
	if pickup_cooldown > 0.0:
		return

	for pottery in get_tree().get_nodes_in_group("pottery"):
		if global_position.distance_to(pottery.global_position) <= carry_range:
			carried_object = pottery
			carried_type = "pottery"
			pottery.is_being_carried = true
			pottery.carry_timer = 0.0
			pottery.set_collision_layer_value(3, false)
			pottery.set_collision_mask_value(2, false)
			carrying = true
			return

	for box in get_tree().get_nodes_in_group("block"):
		if global_position.distance_to(box.global_position) <= carry_range:
			carried_object = box
			carried_type = "box"
			box.set_carried(true)
			carrying = true
			return

	carrying = false

func try_putdown():
	if carried_object:
		if carried_type == "pottery":
			carried_object.is_being_carried = false
			carried_object._on_carry_released()
			carried_object.carry_timer = 0.0
			carried_object.set_collision_layer_value(3, true)
			carried_object.set_collision_mask_value(1, true)
			carried_object.set_collision_mask_value(2, true)
			carried_object.putdown_cooldown = 2.0
		elif carried_type == "box":
			carried_object.set_carried(false)
		carried_object = null
		carried_type = ""
	carrying = false
	pickup_cooldown = pickup_cooldown_time  # 쿨타임 시작

func force_drop_pottery():
	if carried_object and carried_type == "pottery":
		carried_object.is_being_carried = false
		carried_object.carry_timer = 0.0
		carried_object.set_collision_layer_value(3, true)
		carried_object.set_collision_mask_value(1, true)
		carried_object = null
		carried_type = ""
	carrying = false
	pickup_cooldown = pickup_cooldown_time

func push_boxes():
	if carrying:
		return
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and collider.is_in_group("block"):
			collider.push_velocity = velocity.x * 0.5

func get_input(delta):
	var direction = Input.get_axis("walk_left", "walk_right")
	var running = Input.is_action_pressed("run") and not carrying
	is_running = running

	if Input.is_action_just_pressed("carry"):
		if carrying:
			try_putdown()
		else:
			try_pickup()

	# 들고 있으면 crawl 불가
	if Input.is_action_pressed("crawl") and not carrying:
		set_crawling(true)
	else:
		set_crawling(false)

	if direction:
		var current_speed = crawl_speed if crawling else (walk_speed if carrying else (run_speed if running else walk_speed))
		velocity.x = direction * current_speed
	else:
		velocity.x = lerp(velocity.x, 0.0, friction * delta)

	if carried_object:
		var offset = carry_offset
		offset.x *= sign(velocity.x) if velocity.x != 0 else (1 if not $AnimatedSprite2D.flip_h else -1)
		carried_object.global_position = global_position + offset

	# 애니메이션 — 들고 있으면 점프 중에도 carry 유지
	if crawling:
		$AnimatedSprite2D.play("crawl")
	elif carrying:
		$AnimatedSprite2D.play("carry")
	elif jumping:
		if velocity.y < 0:
			$AnimatedSprite2D.play("run")
		elif velocity.y > 0:
			$AnimatedSprite2D.play("walk")
	elif direction:
		$AnimatedSprite2D.play("run" if running else "walk")
	else:
		$AnimatedSprite2D.play("idle")

	if Input.is_action_just_pressed("jump") and (is_on_floor() or coyote):
		velocity.y = jump_speed
		jumping = true
		coyote = false

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	pickup_cooldown -= delta

	get_input(delta)

	move_and_slide()
	push_boxes()

	if is_on_floor() and jumping:
		jumping = false
	if !is_on_floor() and last_floor and !jumping:
		coyote = true
	if velocity.x > 0:
		$AnimatedSprite2D.flip_h = false
	if velocity.x < 0:
		$AnimatedSprite2D.flip_h = true
	last_floor = is_on_floor()
