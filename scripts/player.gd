extends KinematicBody2D

# -----------------------------------------------------------------------
# player.gd
#
# Changes:
#   - Input is locked immediately on game_over (before flood cinematic)
#   - Flood knock-back plays during the cinematic window
#   - Book pickup via _on_Book_body_entered
# -----------------------------------------------------------------------

const SPEED        = 80
const SPRINT_SPEED = 140
const MAX_LOGS     = 10

var velocity      = Vector2.ZERO
var log_count     = 0
var floating_logs = []

var input_locked  := false   # set true on game_over; blocks all movement
var knocked       := false
var knock_velocity := Vector2.ZERO

func _ready():
	add_to_group("player")
	if GameManager.has_signal("zoom_out"):
		GameManager.connect("zoom_out",     self, "_on_zoom_out")
	GameManager.connect("all_houses_built", self, "_on_all_houses_built")
	GameManager.connect("game_over",        self, "_on_game_over")

func _on_game_over(ending):
	input_locked = true   # freeze player immediately for ALL endings
	if ending == "TOO_LATE" or ending == "DEFORESTATION":
		_start_flood_knockback()

func _start_flood_knockback():
	knocked        = true
	knock_velocity = Vector2(randf() * 80 - 40, -60)
	var tween = $Tween
	tween.interpolate_property(
		$AnimatedSprite, "rotation_degrees",
		0.0, 540.0,
		1.4, Tween.TRANS_QUAD, Tween.EASE_IN
	)
	tween.interpolate_property(
		$AnimatedSprite, "modulate:a",
		1.0, 0.0,
		1.6, Tween.TRANS_QUAD, Tween.EASE_IN, 0.4
	)
	tween.start()

# Book pickup — connect Book Area2D body_entered to this in the editor
func _on_Book_body_entered(body):
	if body == self:
		GameManager.collect_book()
		var book_node = get_node_or_null("../Book")
		if book_node:
			book_node.visible = false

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
	var log_sprite           = Sprite.new()
	log_sprite.texture       = preload("res://assets/wood.png")
	log_sprite.region_enabled = true
	log_sprite.region_rect   = Rect2(0, 0, 32, 32)
	log_sprite.scale         = Vector2(0.4, 0.4)
	add_child(log_sprite)
	floating_logs.append(log_sprite)

func _update_floating_logs():
	for i in range(floating_logs.size()):
		var angle  = (TAU / floating_logs.size()) * i
		var radius = 20.0
		var target = Vector2(cos(angle), sin(angle)) * radius
		floating_logs[i].position = floating_logs[i].position.lerp(target, 0.15)

func _update_log_label():
	$CanvasLayer/LogLabel.text = "Logs: " + str(log_count) + "/" + str(MAX_LOGS)

func _on_zoom_out():
	$Tween.interpolate_property(
		$Camera2D, "zoom", $Camera2D.zoom, Vector2(2.5, 2.5),
		0.4, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	$Tween.interpolate_property(
		$Camera2D, "zoom", Vector2(1.5, 1.5), Vector2(1.0, 1.0),
		0.6, Tween.TRANS_CUBIC, Tween.EASE_IN, 3.0)
	$Tween.start()

func _on_all_houses_built():
	$Tween.interpolate_property(
		$Camera2D, "zoom", $Camera2D.zoom, Vector2(2.0, 2.0),
		0.6, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	$Tween.interpolate_property(
		$Camera2D, "zoom", Vector2(2.0, 2.0), Vector2(1.0, 1.0),
		0.8, Tween.TRANS_CUBIC, Tween.EASE_IN, 4.0)
	$Tween.start()

func _physics_process(delta):
	if input_locked:
		if knocked:
			knock_velocity.y += 150 * delta
			move_and_slide(knock_velocity)
		return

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
