extends KinematicBody2D

const WANDER_SPEED = 40
const FOLLOW_SPEED = 60
const WANDER_CHANGE_TIME = 2.0

var state = "wander"
var velocity = Vector2.ZERO
var wander_direction = Vector2.ZERO
var wander_timer = 0.0
var player = null

func _ready():
	add_to_group("npc")
	_pick_wander_direction()

func _physics_process(delta):
	if player == null:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			player = players[0]
		return

	match state:
		"wander":
			_wander(delta)
		"following":
			_follow_player(delta)

func _wander(delta):
	wander_timer -= delta
	if wander_timer <= 0:
		_pick_wander_direction()
	velocity = wander_direction * WANDER_SPEED
	move_and_slide(velocity)

func _pick_wander_direction():
	wander_timer = WANDER_CHANGE_TIME
	var angle = randf() * 2 * PI
	wander_direction = Vector2(cos(angle), sin(angle))

func _follow_player(delta):
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * FOLLOW_SPEED
	move_and_slide(velocity)

func _input(event):
	if event.is_action_pressed("ui_accept") and state == "wander":
		if player and global_position.distance_to(player.global_position) < 48:
			state = "following"

func deliver():
	state = "delivered"
	velocity = Vector2.ZERO
	GameManager.deliver_npc()
	queue_free()
