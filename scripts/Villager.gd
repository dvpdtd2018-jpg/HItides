extends KinematicBody2D

var following = false
var player = null
var leader = null
var chain_index = 0

var speed = 50.0
var follow_distance = 10.0

const LEADER_FOOT_OFFSET = Vector2(0, 8)

func _ready():
	add_to_group("villager")
	GameManager.connect("all_houses_built", self, "_on_all_houses_built")
	visible = false

func _on_all_houses_built():
	visible = true

func _physics_process(delta):
	if not following or leader == null:
		return

	# If leader was freed, re-link to the player so the chain keeps moving
	if not is_instance_valid(leader):
		leader = player
		chain_index = 1
		return

	var target = leader.global_position + LEADER_FOOT_OFFSET
	var direction = target - global_position
	if direction.length() > follow_distance:
		move_and_slide(direction.normalized() * speed)

func start_following(p):
	if following:
		return

	following = true
	player = p

	var followers = []
	for v in get_tree().get_nodes_in_group("villager"):
		if v != self and v.following:
			followers.append(v)

	if followers.size() == 0:
		leader = p
		chain_index = 1
	else:
		followers.sort_custom(self, "_sort_by_chain")
		leader = followers.back()
		chain_index = leader.chain_index + 1

	print("Villager joining chain at index ", chain_index)

func _sort_by_chain(a, b):
	return a.chain_index < b.chain_index

func _on_Area2D_body_entered(body):
	if body.is_in_group("player"):
		start_following(body)
