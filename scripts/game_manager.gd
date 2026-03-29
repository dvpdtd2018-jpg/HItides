extends Node

# -----------------------------------------------------------------------
# game_manager.gd
#
# CHANGES FROM ORIGINAL:
#   - Added total_runs (int, starts at 1) — incremented by EndingPanel
#     on each restart, saved alongside endings_unlocked to disk.
#   - save_endings() / load_endings() now also write/read total_runs.
#   - Added play_sfx() and fade_music() helpers at the bottom so any
#     script can trigger audio via GameManager without needing a reference
#     to SoundManager (SoundManager is still the preferred way if you use
#     the AutoLoad singleton).
# -----------------------------------------------------------------------

signal materials_changed(amount)
signal timer_updated(time)
signal timer_finished
signal npc_delivered(total)
signal all_houses_built
signal game_over(ending)
signal rain_intensity_changed(intensity)
signal book_found

var materials        := 0
var total_collected  := 0
var time_left        := 90.0
var timer_running    := false
var npcs_delivered   := 0
var npcs_required    := 5
var houses_built     := 0
var total_houses_needed := 5
var book_collected   := false

# ---- Persistent across resets ------------------------------------------
# endings_unlocked: once true, never set back to false.
var endings_unlocked := {
	"BASIC":         false,
	"DEFORESTATION": false,
	"TOO_LATE":      false,
	"GLIMPSE":       false
}

# total_runs starts at 1 (first play-through = run 1).
# EndingPanel increments this before every reload_current_scene().
var total_runs := 1

var SAVE_PATH := "user://endings_save.cfg"

# ---- Per-run checklist (reset on restart) ------------------------------
var checklist := {
	"collected_25_logs":     false,
	"built_all_houses":      false,
	"rescued_all_villagers": false
}

# ========================================================================
# Core game loop
# ========================================================================
func _process(delta):
	if timer_running:
		time_left -= delta
		emit_signal("timer_updated", time_left)

		var intensity = clamp(1.0 - (time_left / 90.0), 0.0, 1.0)
		emit_signal("rain_intensity_changed", intensity)

		if time_left <= 0:
			time_left = 0
			timer_running = false
			emit_signal("timer_finished")
			_end_game()

func _end_game():
	timer_running = false
	var ending = determine_ending()
	endings_unlocked[ending] = true
	save_endings()
	emit_signal("rain_intensity_changed", 1.0)
	emit_signal("game_over", ending)

func start_timer():
	timer_running = true

func stop_timer():
	timer_running = false

func add_material(amount):
	materials       += amount
	total_collected += amount
	if total_collected >= 25:
		checklist["collected_25_logs"] = true
	emit_signal("materials_changed", materials)

	if total_collected > 30:
		timer_running = false
		endings_unlocked["DEFORESTATION"] = true
		save_endings()
		emit_signal("rain_intensity_changed", 1.0)
		emit_signal("game_over", "DEFORESTATION")

func spend_material(amount):
	materials -= amount
	emit_signal("materials_changed", materials)

func build_spot_filled(_spot_index):
	houses_built += 1
	print("House built: ", houses_built, "/", total_houses_needed)
	if houses_built >= total_houses_needed:
		checklist["built_all_houses"] = true
		emit_signal("all_houses_built")

func deliver_npc():
	npcs_delivered += 1
	emit_signal("npc_delivered", npcs_delivered)
	print("NPC delivered: ", npcs_delivered, "/", npcs_required)
	if npcs_delivered >= npcs_required:
		checklist["rescued_all_villagers"] = true
		_end_game()

func collect_book():
	if book_collected:
		return
	book_collected = true
	emit_signal("book_found")

func determine_ending() -> String:
	if not checklist["rescued_all_villagers"]:
		return "TOO_LATE"
	if book_collected:
		return "GLIMPSE"
	return "BASIC"

func get_time_formatted() -> String:
	var seconds = ceil(time_left)
	var minutes = int(seconds) / 60
	var secs    = int(seconds) % 60
	return "%02d:%02d" % [minutes, secs]

# ========================================================================
# Persistence — saves endings_unlocked AND total_runs
# ========================================================================
func save_endings():
	var cfg = ConfigFile.new()
	for key in endings_unlocked:
		cfg.set_value("endings", key, endings_unlocked[key])
	cfg.set_value("meta", "total_runs", total_runs)
	cfg.save(SAVE_PATH)

func load_endings():
	var cfg = ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		for key in endings_unlocked:
			endings_unlocked[key] = cfg.get_value("endings", key, false)
		total_runs = cfg.get_value("meta", "total_runs", 1)

# ========================================================================
# Convenience audio helpers (no dependency on SoundManager AutoLoad)
# ========================================================================

# Play a fire-and-forget SFX from any path.
# Requires the "SFX" Audio Bus to exist (Project Settings → Audio).
# Falls back gracefully if the bus or file is missing.
func play_sfx(path: String, volume_db: float = 0.0):
	var stream = load(path)
	if stream == null:
		push_warning("GameManager.play_sfx: file not found: " + path)
		return
	var asp         = AudioStreamPlayer.new()
	asp.stream      = stream
	asp.volume_db   = volume_db
	asp.bus         = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	get_tree().root.add_child(asp)
	asp.play()
	asp.connect("finished", asp, "queue_free")

# Fade the Music bus volume over `duration` seconds.
# target_linear: 0.0 = silent, 1.0 = full volume.
func fade_music(target_linear: float, duration: float):
	var bus_idx = AudioServer.get_bus_index("Music")
	if bus_idx < 0:
		return   # Music bus not configured yet
	var start_db  = AudioServer.get_bus_volume_db(bus_idx)
	var target_db = linear2db(max(target_linear, 0.0001))
	var tween     = Tween.new()
	get_tree().root.add_child(tween)
	tween.interpolate_method(
		self, "_apply_music_db",
		start_db, target_db,
		duration,
		Tween.TRANS_LINEAR, Tween.EASE_IN_OUT
	)
	tween.start()
	tween.connect("tween_all_completed", tween, "queue_free")

func _apply_music_db(db: float):
	var bus_idx = AudioServer.get_bus_index("Music")
	if bus_idx >= 0:
		AudioServer.set_bus_volume_db(bus_idx, db)
