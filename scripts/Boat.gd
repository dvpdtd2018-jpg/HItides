extends KinematicBody2D

export var speed = 60
export var friction = 0.85

var velocity = Vector2.ZERO
var facing = "down"

func _physics_process(delta):
	var input = Vector2.ZERO

	if Input.is_action_pressed("w"):
		input.y = -1
		facing = "up"
	elif Input.is_action_pressed("s"):
		input.y = 1
		facing = "down"
	if Input.is_action_pressed("a"):
		input.x = -1
		facing = "left"
	elif Input.is_action_pressed("d"):
		input.x = 1
		facing = "right"

	if input != Vector2.ZERO:
		velocity = velocity.lerp(input.normalized() * speed, 0.2)
	else:
		velocity = velocity.lerp(Vector2.ZERO, 1 - friction)

	velocity = move_and_slide(velocity)
