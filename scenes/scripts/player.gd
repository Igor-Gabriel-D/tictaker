extends CharacterBody2D

# =========================
# MOVIMENTO
# =========================
const MAX_SPEED := 300.0
const ACCEL := 2000.0
const FRICTION := 1800.0

# =========================
# PULO
# =========================
const JUMP_VELOCITY := -400.0
const GRAVITY := 1200.0
const FALL_GRAVITY := 1800.0
const LOW_JUMP_GRAVITY := 2000.0

const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1

var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var jumps := 2

# =========================
# DASH (DISTÂNCIA FIXA)
# =========================
const DASH_DISTANCE := 64.0
const DASH_TIME := 0.12

var dash_speed := DASH_DISTANCE / DASH_TIME
var dash_direction := Vector2.RIGHT
var dash_timer := 0.0
var is_dashing := false

# =========================
# PONTOS
# =========================
var points = 0

func add_points(val: int):
	points += val
	print("points: %d" % points)


func _physics_process(delta: float) -> void:
	var sprite = $AnimatedSprite2D
	# =========================
	# INPUT DIREÇÃO (8 DIREÇÕES)
	# =========================
	var input_dir := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	if input_dir.x > 0:
		$AnimatedSprite2D.flip_h = false
		sprite.play("walking")
	elif input_dir.x < 0:
		$AnimatedSprite2D.flip_h = true
		sprite.play("walking")
	else:
		sprite.play("default")
	# =========================
	# DASH (IGNORA GRAVIDADE)
	# =========================
	if is_dashing:
		dash_timer -= delta

		velocity = dash_direction * dash_speed

		if dash_timer <= 0:
			is_dashing = false

		move_and_slide()
		return

	# =========================
	# ATUALIZA DIREÇÃO DO DASH
	# =========================
	if input_dir != Vector2.ZERO:
		dash_direction = input_dir.normalized()

	# =========================
	# COYOTE TIME
	# =========================
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		jumps = 1
	else:
		coyote_timer -= delta

	# =========================
	# JUMP BUFFER
	# =========================
	if Input.is_action_just_pressed("ui_accept"):
		jump_buffer_timer = JUMP_BUFFER
	else:
		jump_buffer_timer -= delta

	# =========================
	# PULO
	# =========================
	if jump_buffer_timer > 0 and (coyote_timer > 0 or jumps > 0):
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0
		jumps -= 1

	# =========================
	# GRAVIDADE MELHORADA
	# =========================
	if velocity.y < 0 and not Input.is_action_pressed("ui_accept"):
		velocity.y += LOW_JUMP_GRAVITY * delta
	elif velocity.y > 0:
		velocity.y += FALL_GRAVITY * delta
	else:
		velocity.y += GRAVITY * delta

	# =========================
	# MOVIMENTO HORIZONTAL SUAVE
	# =========================
	if input_dir.x != 0:
		velocity.x = move_toward(velocity.x, input_dir.x * MAX_SPEED, ACCEL * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, FRICTION * delta)

	# =========================
	# DASH INPUT (Z)
	# =========================
	if Input.is_action_just_pressed("Z"):
		is_dashing = true
		dash_timer = DASH_TIME

		if input_dir != Vector2.ZERO:
			dash_direction = input_dir.normalized()

	move_and_slide()
