extends Area2D

# -----------------------------------------------------------------------
# Book.gd
#
# Place this node somewhere on the map (hidden or slightly obscured).
# When the player walks into it, the book is collected and the GLIMPSE
# ending becomes available.
#
# Scene setup:
#   Book (Area2D)          ← this script
#     ├── Sprite           ← book graphic (any small sprite)
#     ├── CollisionShape2D ← small circle/rect
#     └── (optional) AnimationPlayer for idle bob
# -----------------------------------------------------------------------

export var bob_amplitude := 2.0   # gentle up/down float
export var bob_speed     := 1.8

var _time := 0.0
var _start_y : float

func _ready():
	connect("body_entered", self, "_on_body_entered")
	if has_node("Sprite"):
		_start_y = $Sprite.position.y

func _process(delta):
	if not visible:
		return
	_time += delta
	if has_node("Sprite"):
		$Sprite.position.y = _start_y + sin(_time * bob_speed) * bob_amplitude

func _on_body_entered(body):
	if body.is_in_group("player"):
		GameManager.collect_book()
		# Show brief pickup label
		_show_pickup_hint()
		visible = false
		set_process(false)

func _show_pickup_hint():
	var lbl = Label.new()
	lbl.text = "📖  You found a notebook..."
	lbl.add_color_override("font_color", Color(1.0, 0.95, 0.6))
	lbl.rect_position = Vector2(-60, -30)
	get_parent().add_child(lbl)

	var tween = Tween.new()
	get_parent().add_child(tween)
	tween.interpolate_property(lbl, "rect_position:y",
		lbl.rect_position.y, lbl.rect_position.y - 24,
		1.6, Tween.TRANS_QUAD, Tween.EASE_OUT)
	tween.interpolate_property(lbl, "modulate:a",
		1.0, 0.0,
		1.6, Tween.TRANS_QUAD, Tween.EASE_IN, 0.6)
	tween.start()
	tween.connect("tween_all_completed", lbl, "queue_free")
