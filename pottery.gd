extends CharacterBody2D

@export var walk_speed = 120
@export var run_speed = 230
@export var jump_speed = -400
@export var carry_limit = 5.0
@export var fall_damage_threshold = 200.0

var direction = 1
var move_timer = 0.0
var move_duration = 3.0
var turn_cooldown = 0.0
var jumping = false

var is_running = false
var run_timer = 0.0
var run_cooldown = 0.0

var is_being_carried = false
var carry_timer = 0.0
var putdown_cooldown = 0.0

var is_tumbling = false
var is_shattering = false
var tumble_frames = 0

var fall_start_y = 0.0

@onready var shatter_sound = $ShatterSound
@onready var animated_sprite = $AnimatedSprite2D
@onready var warn_icon = $WarnIcon

func _ready():
	animated_sprite.animation_finished.connect(_on_animation_finished)
	warn_icon.visible = false

func _on_animation_finished():
	if animated_sprite.animation == "shatter":
		var stage = get_tree().current_scene
		if stage.has_method("show_game_over"):
			stage.show_game_over()

func shatter():
	if is_shattering:
		return
	is_shattering = true
	is_tumbling = false
	velocity = Vector2.ZERO
	set_collision_mask_value(2, true)
	GameManager.play_sfx(shatter_sound)
	animated_sprite.play("shatter")

func _physics_process(delta: float) -> void:
	if is_shattering:
		return

	if is_being_carried:
		carry_timer += delta
		animated_sprite.play("escape")
		
		# carry_limit 0.5초 전에 경고 아이콘 표시
		if carry_timer >= carry_limit - 0.5:
			warn_icon.visible = true
		
		if carry_timer >= carry_limit:
			warn_icon.visible = false
			var player = get_tree().get_first_node_in_group("player")
			if player:
				player.force_drop_pottery()
			is_tumbling = true
			tumble_frames = 0
			velocity = Vector2(-100 * direction, -200)
			animated_sprite.play("tumble")
		return

	if is_tumbling:
		if tumble_frames < 2:
			tumble_frames += 1
			velocity += get_gravity() * delta
			move_and_slide()
		elif not is_on_floor():
			velocity += get_gravity() * delta
			move_and_slide()
		else:
			tumble_frames = 0
			shatter()
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	turn_cooldown -= delta
	run_cooldown -= delta
	putdown_cooldown -= delta

	var player = get_tree().get_first_node_in_group("player")
	if player and run_cooldown <= 0.0 and not is_running and putdown_cooldown <= 0.0:
		var dist = global_position.distance_to(player.global_position)
		if dist < 200.0:
			is_running = true
			run_timer = 2.0
			run_cooldown = 5.0

	if is_running:
		run_timer -= delta
		if run_timer <= 0.0:
			is_running = false

	var current_speed = run_speed if is_running else walk_speed
	velocity.x = direction * current_speed

	# 박스와 충돌 시 방향 전환 (밀지 않음)
	if is_on_wall() and turn_cooldown <= 0.0:
		direction *= -1
		move_timer = 0.0
		turn_cooldown = 0.5

	if not is_running:
		move_timer += delta
		if move_timer >= move_duration:
			move_timer = 0.0
			direction *= -1

	if is_on_floor() and jumping:
		jumping = false

	move_and_slide()

	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and collider.is_in_group("block"):
			velocity.x = 0.0
			
	if player and player.is_running and not is_being_carried:
		for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			if collision.get_collider() == player:
				shatter()
				return
				
	# 착지 후 낙하 거리 체크
	if not is_on_floor() and velocity.y > 0:
		if fall_start_y == 0.0:
			fall_start_y = global_position.y

	if is_on_floor():
		if fall_start_y != 0.0:
			var fall_distance = global_position.y - fall_start_y
			if fall_distance >= fall_damage_threshold:
				shatter()
				return
		fall_start_y = 0.0

	animated_sprite.flip_h = velocity.x < 0

	if jumping:
		animated_sprite.play("walk" if velocity.y > 0 else "run")
	elif is_running:
		animated_sprite.play("run")
	elif abs(velocity.x) > 0:
		animated_sprite.play("walk")
	else:
		animated_sprite.play("idle")

func _on_carry_released():
	warn_icon.visible = false
	carry_timer = 0.0
