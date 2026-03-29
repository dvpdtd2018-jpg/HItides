extends CanvasLayer

# -----------------------------------------------------------------------
# IntroPanel.gd  —  Full-screen intro image shown at game start
#
# Matches Intropanel.tscn node structure:
#   CanvasLayer  ← this script lives here
#     ├─ Cover        (TextureRect)
#     ├─ ColorRect    (dark tint — used for the fade effect)
#     ├─ TitleLabel   (Label)
#     └─ StartButton  (Button)
#
# WHY NO modulate:
#   CanvasLayer does NOT inherit from CanvasItem, so it has no modulate
#   property — that's what caused the parser error. Instead we animate
#   the ColorRect's alpha: start fully black (alpha=1) and fade out to
#   reveal the image underneath, then reverse on dismiss.
# -----------------------------------------------------------------------

signal intro_dismissed

const FADE_DURATION := 0.6

var _dismissing := false   # guard: blocks dismiss() running twice

onready var overlay      = $ColorRect
onready var start_button = $StartButton

func _ready():
	layer = 20
	show()
	overlay.color = Color(0.0, 0.0, 0.0, 1.0)

	# Only connect if not already wired in the scene editor — prevents double calls
	if not start_button.is_connected("pressed", self, "_on_start_pressed"):
		start_button.connect("pressed", self, "_on_start_pressed")

	_tween_overlay(1.0, 0.0, FADE_DURATION, "")

func _on_start_pressed():
	dismiss()

func dismiss():
	if _dismissing:
		return
	_dismissing = true
	_tween_overlay(overlay.color.a, 1.0, FADE_DURATION, "_on_fade_out_complete")

func _tween_overlay(from_a: float, to_a: float, duration: float, callback: String):
	# Stop and remove any tween already running so they don't stack
	for child in get_children():
		if child is Tween:
			child.stop_all()
			child.queue_free()

	var tween = Tween.new()
	add_child(tween)
	tween.interpolate_property(
		overlay, "color:a",
		from_a, to_a,
		duration,
		Tween.TRANS_SINE, Tween.EASE_IN_OUT
	)
	tween.start()
	if callback != "":
		tween.connect("tween_all_completed", self, callback)
	tween.connect("tween_all_completed", tween, "queue_free")

func _on_fade_out_complete():
	hide()
	emit_signal("intro_dismissed")
