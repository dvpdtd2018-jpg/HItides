extends KinematicBody2D

var following = false
var player = null
var speed = 50.0
var follow_offset = Vector2(20, 0)

func _ready():
	add_to_group("villager")
	GameManager.connect("all_houses_built", self, "_on_all_houses_built")
	visible = false

func _on_all_houses_built():
	visible = true

func _physics_process(delta):
	if following and player != null:
		var direction = (player.global_position + follow_offset - global_position)
		if direction.length() > 10:
			move_and_slide(direction.normalized() * speed)

func start_following(p):
	following = true
	player = p
