extends StaticBody2D

var built := false
var full_height = 192.0
var shake_amount = 3.0
var shake_duration = 0.4
var shake_timer = 0.0
var is_shaking = false
var camera = null

func _ready():
	$Sprite.modulate.a = 0.0
	$Sprite.position.y = full_height
	GameManager.connect("materials_changed", self, "_on_materials_changed")

func _process(delta):
	if is_shaking:
		shake_timer -= delta
		if shake_timer > 0:
			camera.offset = Vector2(
				rand_range(-shake_amount, shake_amount),
				rand_range(-shake_amount, shake_amount)
			)
		else:
			is_shaking = false
			camera.offset = Vector2.ZERO

func _on_materials_changed(amount):
	if amount >= 2 and not built:
		built = true
		_build_house()

func _build_house():
	# get the camera from the player
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		camera = players[0].get_camera()
		is_shaking = true
		shake_timer = shake_duration

	# rise up
	$Tween.interpolate_property(
		$Sprite, "position:y",
		full_height, 0,
		1,
		Tween.TRANS_ELASTIC,
		Tween.EASE_OUT
	)
	# fade in fast
	$Tween.interpolate_property(
		$Sprite, "modulate:a",
		0.0, 1.0,
		1,
		Tween.TRANS_LINEAR,
		Tween.EASE_IN
	)
	$Tween.start()

func _on_Area2D_body_entered(body):
	if built and body.is_in_group("npc"):
		body.deliver()
