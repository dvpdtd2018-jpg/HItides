extends KinematicBody2D

const SPEED = 80
const SPRINT_SPEED = 140
const MAX_LOGS = 10

var velocity = Vector2.ZERO
var log_count = 0
var floating_logs = []

func _ready():
	add_to_group("player")
	GameManager.connect("zoom_out", self, "_on_zoom_out")
	GameManager.connect("all_houses_built", self, "_on_all_houses_built")

func _on_villager_nearby(villager):
	villager.start_following(self)

func add_log():
	if log_count >= MAX_LOGS:
		return false
	log_count += 1
	_spawn_floating_log()
	_update_log_label()
	return true

func remove_log():
	if log_count <= 0:
		return false
	log_count -= 1
	if floating_logs.size() > 0:
		var last = floating_logs.pop_back()
		last.queue_free()
	_update_log_label()
	return true

func _spawn_floating_log():
	var log_sprite = Sprite.new()
	log_sprite.texture = preload("res://assets/wood.png")
	log_sprite.region_enabled = true
	log_sprite.region_rect = Rect2(0, 0, 32, 32)
	log_sprite.scale = Vector2(0.4, 0.4)
	add_child(log_sprite)
	floating_logs.append(log_sprite)

func _update_floating_logs():
	for i in range(floating_logs.size()):
		var angle = (TAU / floating_logs.size()) * i
		var radius = 20.0
		var target = Vector2(cos(angle), sin(angle)) * radius
		floating_logs[i].position = floating_logs[i].position.lerp(target, 0.15)

func _update_log_label():
	$CanvasLayer/LogLabel.text = "Logs: " + str(log_count) + "/" + str(MAX_LOGS)

func _on_zoom_out():
	$Tween.interpolate_property(
		$Camera2D, "zoom",
		$Camera2D.zoom, Vector2(2.5, 2.5),
		0.4,
		Tween.TRANS_CUBIC,
		Tween.EASE_OUT
	)
	$Tween.interpolate_property(
		$Camera2D, "zoom",
		Vector2(1.5, 1.5), Vector2(1.0, 1.0),
		0.6,
		Tween.TRANS_CUBIC,
		Tween.EASE_IN,
		3.0
	)
	$Tween.start()

func _on_all_houses_built():
	$Tween.interpolate_property(
		$Camera2D, "zoom",
		$Camera2D.zoom, Vector2(2.0, 2.0),
		0.6,
		Tween.TRANS_CUBIC,
		Tween.EASE_OUT
	)
	$Tween.interpolate_property(
		$Camera2D, "zoom",
		Vector2(2.0, 2.0), Vector2(1.0, 1.0),
		0.8,
		Tween.TRANS_CUBIC,
		Tween.EASE_IN,
		4.0
	)
	$Tween.start()

func _physics_process(delta):
	velocity = Vector2.ZERO
	var speed = SPRINT_SPEED if Input.is_action_pressed("ui_select") else SPEED
	if Input.is_action_pressed("ui_right"):
		velocity.x = speed
	elif Input.is_action_pressed("ui_left"):
		velocity.x = -speed
	elif Input.is_action_pressed("ui_down"):
		velocity.y = speed
	elif Input.is_action_pressed("ui_up"):
		velocity.y = -speed
	move_and_slide(velocity)
	_update_floating_logs()
	_update_animation()

func _update_animation():
	var anim = $AnimatedSprite
	if velocity == Vector2.ZERO:
		anim.stop()
		anim.frame = 1
	elif velocity.x > 0:
		anim.flip_h = true
		anim.play("left")
	elif velocity.x < 0:
		anim.flip_h = false
		anim.play("left")
	elif velocity.y > 0:
		anim.play("down")
	elif velocity.y < 0:
		anim.play("up")
