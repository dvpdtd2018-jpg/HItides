extends Node

# -----------------------------------------------------------------------
# SoundManager.gd  —  AutoLoad audio singleton
#
# SETUP (do this once):
#   1. Project → Project Settings → Audio → add buses:
#        Master (auto-exists)
#        Music    → send to Master
#        SFX      → send to Master
#        Ambience → send to Master
#
#   2. Project → Project Settings → AutoLoad → add this script:
#        Path: res://scripts/SoundManager.gd   (adjust to your folder)
#        Name: SoundManager
#        Enable: ✔
#
#   Now call SoundManager.play_sfx(...) from any script.
#
# RECOMMENDED AUDIO FILES (place in res://audio/):
#   music/ambient_calm.ogg      — gentle background loop (main gameplay)
#   music/gameplay_tense.ogg    — faster loop (optional, as timer runs low)
#   ambience/rain_loop.ogg      — looping rain (hud.gd drives its volume)
#   sfx/log_pickup.ogg          — short thud/pop when collecting a log
#   sfx/house_built.ogg         — construction sound when a house is done
#   sfx/villager_saved.ogg      — warm chime when a villager is delivered
#   sfx/book_pickup.ogg         — page-flip shimmer
#   sfx/button_click.ogg        — UI button press
#   sfx/game_win.ogg            — short jingle (BASIC / GLIMPSE endings)
#   sfx/game_lose.ogg           — sombre tone (TOO_LATE / DEFORESTATION)
#
# Free sources:  freesound.org  |  opengameart.org  |  pixabay.com/sound
# Import tip:    set Loop Mode = "Forward" on .ogg files that should loop.
#
# WHERE TO CALL SFX IN YOUR EXISTING SCRIPTS:
#   player.gd   — log collected:     SoundManager.play_sfx("res://audio/sfx/log_pickup.ogg")
#   SafeSpot.gd — villager saved:    SoundManager.play_sfx("res://audio/sfx/villager_saved.ogg")
#   Book.gd     — book picked up:    SoundManager.play_sfx("res://audio/sfx/book_pickup.ogg")
#   hud.gd _ready():                 SoundManager.play_ambience("res://audio/ambience/rain_loop.ogg")
#   hud.gd _on_rain_intensity_changed(i): SoundManager.set_ambience_volume(i)
#   EndingPanel.gd _show_panel():
#       SoundManager.fade_music(0.0, 2.5)
#       if ending == "BASIC" or ending == "GLIMPSE":
#           SoundManager.play_sfx("res://audio/sfx/game_win.ogg", -3.0)
#       else:
#           SoundManager.play_sfx("res://audio/sfx/game_lose.ogg", -3.0)
# -----------------------------------------------------------------------

var _music_player    : AudioStreamPlayer
var _ambience_player : AudioStreamPlayer

func _ready():
	_music_player          = AudioStreamPlayer.new()
	_music_player.bus      = "Music"
	_music_player.name     = "MusicPlayer"
	add_child(_music_player)

	_ambience_player       = AudioStreamPlayer.new()
	_ambience_player.bus   = "Ambience"
	_ambience_player.name  = "AmbiencePlayer"
	add_child(_ambience_player)

# ========================================================================
# MUSIC
# ========================================================================

func play_music(path: String, vol_db: float = -6.0):
	var stream = load(path)
	if stream == null:
		push_warning("SoundManager: music not found: " + path)
		return
	_music_player.stream    = stream
	_music_player.volume_db = vol_db
	_music_player.play()

func stop_music():
	_music_player.stop()

# Fade Music bus to target_linear (0.0=silent, 1.0=full) over duration secs.
func fade_music(target_linear: float, duration: float):
	var bus_idx  = AudioServer.get_bus_index("Music")
	if bus_idx < 0: return
	var start_db = AudioServer.get_bus_volume_db(bus_idx)
	var end_db   = linear2db(max(target_linear, 0.0001))
	var tween    = Tween.new()
	add_child(tween)
	tween.interpolate_method(self, "_set_music_db", start_db, end_db, duration,
		Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	tween.start()
	tween.connect("tween_all_completed", tween, "queue_free")

func _set_music_db(db: float):
	var idx = AudioServer.get_bus_index("Music")
	if idx >= 0: AudioServer.set_bus_volume_db(idx, db)

# ========================================================================
# AMBIENCE  (rain, wind, etc.)
# ========================================================================

func play_ambience(path: String):
	var stream = load(path)
	if stream == null:
		push_warning("SoundManager: ambience not found: " + path)
		return
	_ambience_player.stream    = stream
	_ambience_player.volume_db = linear2db(0.001)   # near-silent; ramped by set_ambience_volume
	_ambience_player.play()

# Call from hud.gd _on_rain_intensity_changed(intensity) every frame:
#   SoundManager.set_ambience_volume(intensity)
func set_ambience_volume(linear: float):
	_ambience_player.volume_db = linear2db(max(linear, 0.0001))

func stop_ambience():
	_ambience_player.stop()

# ========================================================================
# SOUND EFFECTS  — one-shot, self-cleaning
# ========================================================================

func play_sfx(path: String, vol_db: float = 0.0, pitch: float = 1.0):
	var stream = load(path)
	if stream == null:
		push_warning("SoundManager: SFX not found: " + path)
		return
	var asp           = AudioStreamPlayer.new()
	asp.stream        = stream
	asp.bus           = "SFX"
	asp.volume_db     = vol_db
	asp.pitch_scale   = pitch
	add_child(asp)
	asp.play()
	asp.connect("finished", asp, "queue_free")

# ========================================================================
# VOLUME UTILITIES
# ========================================================================

func set_master_volume(linear: float):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear2db(max(linear, 0.0001)))

func set_sfx_volume(linear: float):
	var idx = AudioServer.get_bus_index("SFX")
	if idx >= 0: AudioServer.set_bus_volume_db(idx, linear2db(max(linear, 0.0001)))

func mute_music(muted: bool):
	var idx = AudioServer.get_bus_index("Music")
	if idx >= 0: AudioServer.set_bus_mute(idx, muted)
