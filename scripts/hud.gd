extends CanvasLayer

# -----------------------------------------------------------------------
# hud.gd  —  640×352 viewport
#
# Responsibilities:
#   1. HUD labels (timer, logs, villager count)
#   2. Ambient rain that ramps up as the timer runs down
#   3. Flood cinematic:  timer hits 0 → player locked → heavy rain →
#      blue flood rises from bottom → THEN EndingPanel is told to show
#      via the flood_cinematic_finished signal
# -----------------------------------------------------------------------

# ---- Rain ---------------------------------------------------------------
var rain_control   : Control
var rain_drops     := []
var rain_intensity := 0.0
var rng            := RandomNumberGenerator.new()

const MAX_DROPS = 600
const SCREEN_W  = 640
const SCREEN_H  = 352

# ---- Flood cinematic ----------------------------------------------------
# ColorRect that slides up from the bottom, over the game world.
# Lives on CanvasLayer layer 1 (HUD), so it renders ABOVE the game world
# but BELOW EndingPanel which should be on a higher layer (e.g. layer 10).
var flood_rect             : ColorRect
var flood_cinematic_active := false
var _pending_ending        := ""

const FLOOD_RISE_DURATION   = 3.5   # seconds water takes to rise
const RAIN_BUILDUP_DURATION = 1.5   # seconds of heavy rain before water starts

# EndingPanel listens to this to know when to show itself
signal flood_cinematic_finished(ending)

func _ready():
	GameManager.connect("timer_updated",         self, "_on_timer_updated")
	GameManager.connect("materials_changed",      self, "_on_materials_changed")
	GameManager.connect("timer_finished",         self, "_on_timer_finished")
	GameManager.connect("npc_delivered",          self, "_on_npc_delivered")
	GameManager.connect("rain_intensity_changed", self, "_on_rain_intensity_changed")
	GameManager.connect("game_over",              self, "_on_game_over")

	if GameManager.has_signal("chapter_changed"):
		GameManager.connect("chapter_changed", self, "_on_chapter_changed")

	GameManager.start_timer()
	

	$Control/NPCProgress.visible = false
	_on_timer_updated(0)
	_on_materials_changed(GameManager.materials)

	_setup_rain()
	_setup_flood_rect()

# ---- Rain setup ---------------------------------------------------------
func _setup_rain():
	rain_control              = _RainControl.new()
	rain_control.hud          = self
	rain_control.anchor_right  = 1.0
	rain_control.anchor_bottom = 1.0
	rain_control.mouse_filter  = Control.MOUSE_FILTER_IGNORE
	add_child(rain_control)

	rng.randomize()
	for _i in range(MAX_DROPS):
		rain_drops.append(_make_drop())

func _make_drop() -> Dictionary:
	return {
		"pos":   Vector2(rng.randf_range(0, SCREEN_W), rng.randf_range(0, SCREEN_H)),
		"speed": rng.randf_range(280, 480),
		"len":   rng.randf_range(8, 18),
		"alpha": rng.randf_range(0.3, 0.75)
	}

func _process(delta):
	if rain_intensity <= 0.01:
		return
	var active_count = int(rain_intensity * MAX_DROPS)
	for i in range(active_count):
		var d = rain_drops[i]
		d["pos"].y += d["speed"] * delta
		d["pos"].x += d["speed"] * 0.2 * delta
		if d["pos"].y > SCREEN_H:
			d["pos"].y = rng.randf_range(-30, 0)
			d["pos"].x = rng.randf_range(0, SCREEN_W)
	rain_control.update()

func _on_rain_intensity_changed(intensity):
	rain_intensity = intensity

# ---- Flood rect setup ---------------------------------------------------
func _setup_flood_rect():
	flood_rect             = ColorRect.new()
	flood_rect.rect_position = Vector2(0, SCREEN_H)       # starts fully below screen
	flood_rect.rect_size     = Vector2(SCREEN_W, SCREEN_H) # tall enough to fill when risen
	flood_rect.color         = Color(0.08, 0.22, 0.65, 0.82)
	flood_rect.mouse_filter  = Control.MOUSE_FILTER_IGNORE
	flood_rect.visible       = false
	add_child(flood_rect)

# ---- Game-over routing --------------------------------------------------
func _on_game_over(ending):
	if ending == "TOO_LATE" or ending == "DEFORESTATION":
		_pending_ending = ending
		_play_flood_cinematic()
	else:
		# Non-flood endings skip the cinematic entirely
		emit_signal("flood_cinematic_finished", ending)

func _play_flood_cinematic():
	flood_cinematic_active = true
	flood_rect.visible     = true
	rain_intensity         = 1.0   # instant heavy rain

	# Wait for rain buildup, then start the water rising
	var buildup = Timer.new()
	buildup.wait_time = RAIN_BUILDUP_DURATION
	buildup.one_shot  = true
	add_child(buildup)
	buildup.connect("timeout", self, "_start_flood_rise")
	buildup.start()

func _start_flood_rise():
	var tween = Tween.new()
	add_child(tween)

	var screen_h = get_viewport().size.y

	# Start below screen
	flood_rect.rect_position = Vector2(0, screen_h)

	# Animate upward (clean, single tween)
	tween.interpolate_property(
		flood_rect,
		"rect_position:y",
		screen_h,
		screen_h * 0.22,  # adjust this if needed
		FLOOD_RISE_DURATION,
		Tween.TRANS_CUBIC,
		Tween.EASE_IN
	)

	tween.start()
	tween.connect("tween_all_completed", self, "_on_flood_rise_complete")

func _on_flood_rise_complete():
	# Gentle looping ripple on the flood surface
	var ripple = Tween.new()
	add_child(ripple)
	ripple.interpolate_property(flood_rect, "rect_position:y",
		flood_rect.rect_position.y, flood_rect.rect_position.y + 5,
		1.0, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	ripple.interpolate_property(flood_rect, "rect_position:y",
		flood_rect.rect_position.y + 5, flood_rect.rect_position.y,
		1.0, Tween.TRANS_SINE, Tween.EASE_IN_OUT, 1.0)
	ripple.repeat = true
	ripple.start()

	# Short dramatic pause before revealing the ending panel
	var pause = Timer.new()
	pause.wait_time = 1.4
	pause.one_shot  = true
	add_child(pause)
	pause.connect("timeout", self, "_show_ending_after_flood")
	pause.start()

func _show_ending_after_flood():
	# IMPORTANT: hide the flood rect so it doesn't bleed over the UI panel
	flood_rect.visible = false
	rain_intensity     = 0.30   # keep a light rain atmosphere on the panel
	emit_signal("flood_cinematic_finished", _pending_ending)

# ---- HUD label callbacks ------------------------------------------------
func _on_timer_updated(_time):
	$Control/Timer.text = GameManager.get_time_formatted()

func _on_materials_changed(amount):
	$Control/Materials.text = "    Logs: " + str(amount)

func _on_timer_finished():
	$Control/Timer.text = "00:00"

func _on_npc_delivered(total):
	$Control/NPCProgress.visible = true
	$Control/NPCProgress.text    = "Villagers: " + str(total) + "/" + str(GameManager.npcs_required)

# -----------------------------------------------------------------------
# Inner class — draws rain lines each frame via _draw()
# -----------------------------------------------------------------------
class _RainControl:
	extends Control
	var hud

	func _draw():
		if hud == null or hud.rain_intensity <= 0.01:
			return
		var active = int(hud.rain_intensity * hud.MAX_DROPS)
		for i in range(active):
			var d   = hud.rain_drops[i]
			var col = Color(0.55, 0.78, 1.0, d["alpha"] * hud.rain_intensity)
			var s   = d["pos"]
			var e   = s + Vector2(d["len"] * 0.2, d["len"])
			draw_line(s, e, col, 1.2)
