extends CanvasLayer

# -----------------------------------------------------------------------
# InstructionPanel.gd  —  "How to Play" screen with 3 looping videos
#
# BUILT ENTIRELY IN CODE — no scene editor children needed except the
# CanvasLayer node itself with this script attached.
#
# ── VIDEO FILE SETUP ────────────────────────────────────────────────────
# Godot 3 only plays .ogv (Ogg Theora) video natively.
# Convert your Mac screen recordings (.mov / .mp4) with FFmpeg:
#
#   ffmpeg -i collect.mov -codec:v libtheora -qscale:v 7 \
#          -an collect.ogv
#
#   (The -an flag strips audio — not needed for silent demo clips.)
#
# Place the 3 files in:   res://video/
#   res://video/collect.ogv       ← collecting logs demo
#   res://video/build.ogv         ← building houses demo
#   res://video/rescue.ogv        ← escorting villagers demo
#
# If a file is missing the tile shows a coloured placeholder instead —
# so you can run the game before you have all videos ready.
#
# ── SIGNAL ──────────────────────────────────────────────────────────────
# instructions_dismissed  — connect this to start gameplay / start timer
# -----------------------------------------------------------------------

signal instructions_dismissed

const SCREEN_W      := 640
const SCREEN_H      := 352
const FADE_DURATION := 0.5

# ── Video file paths — edit these to match your actual filenames ─────────
const VIDEO_PATHS = [
	"res://video/collect.webm",
	"res://video/build.webm",
	"res://video/rescue.webm"
]

# ── Captions shown beneath each video ────────────────────────────────────
const CAPTIONS = [
	"1.  Collect Materials\nChop trees to gather logs.\n5 logs = 1 house",
	"2.  Build Houses\nSpend logs to build safe houses.\nBuild 5 houses",
	"3.  Rescue Townspeople\nGuide Townspeople to high ground before the flood!"
]

# ── Layout constants ──────────────────────────────────────────────────────
const TILE_W      := 172     # width of each video tile
const TILE_H      := 114     # height of the video area inside each tile
const TILE_GAP    := 12      # gap between tiles
const TILE_Y      := 52      # top edge of video tiles
const CAPTION_H   := 70      # height reserved for caption text below video
const PANEL_PAD   := 16      # inner padding

# Calculated total row width — used to centre the row
const ROW_W = TILE_W * 3 + TILE_GAP * 2   # = 540

# Internal state
var _root_panel   : Panel           # main background panel — fade target
var _dismissing   := false
var _video_players := []            # VideoPlayer nodes, one per tile

func _ready():
	layer = 15
	_build_ui()
	_root_panel.modulate = Color(1, 1, 1, 0)   # start invisible
	_fade_to(0.0, 1.0, FADE_DURATION, "")       # fade in

# ========================================================================
# UI CONSTRUCTION
# ========================================================================
func _build_ui():
	# ── Dark background panel ──────────────────────────────────────────
	_root_panel = Panel.new()
	_root_panel.rect_position = Vector2(0, 0)
	_root_panel.rect_size     = Vector2(SCREEN_W, SCREEN_H)

	var bg_style          = StyleBoxFlat.new()
	bg_style.bg_color     = Color(0.06, 0.06, 0.10, 0.97)
	_root_panel.add_stylebox_override("panel", bg_style)
	add_child(_root_panel)

	# ── "How to Play" header ───────────────────────────────────────────
	var header            = Label.new()
	header.text           = "How to Play"
	header.align          = Label.ALIGN_CENTER
	header.rect_position  = Vector2(0, 10)
	header.rect_size      = Vector2(SCREEN_W, 30)
	header.add_color_override("font_color", Color(1.0, 0.90, 0.5))
	_root_panel.add_child(header)

	# ── Three video tiles ──────────────────────────────────────────────
	var row_x = (SCREEN_W - ROW_W) / 2   # centres the three tiles

	for i in range(3):
		var tile_x = row_x + i * (TILE_W + TILE_GAP)
		_build_tile(i, tile_x, TILE_Y)

	# ── "Start Game" button ────────────────────────────────────────────
	var btn_w             = 160
	var btn               = Button.new()
	btn.text              = "▶  Start Game"
	btn.rect_size         = Vector2(btn_w, 36)
	btn.rect_position     = Vector2((SCREEN_W - btn_w) / 2, SCREEN_H - 50)
	_root_panel.add_child(btn)
	btn.connect("pressed", self, "_on_start_pressed")

func _build_tile(index: int, x: float, y: float):
	var total_h = TILE_H + CAPTION_H + PANEL_PAD * 2

	# ── Tile background panel ──────────────────────────────────────────
	var tile              = Panel.new()
	tile.rect_position    = Vector2(x, y)
	tile.rect_size        = Vector2(TILE_W, total_h)

	var tile_style        = StyleBoxFlat.new()
	tile_style.bg_color   = Color(0.10, 0.10, 0.16)
	tile_style.border_width_top    = 2
	tile_style.border_width_bottom = 2
	tile_style.border_width_left   = 2
	tile_style.border_width_right  = 2
	tile_style.border_color        = Color(0.25, 0.25, 0.35)
	tile_style.corner_radius_top_left     = 4
	tile_style.corner_radius_top_right    = 4
	tile_style.corner_radius_bottom_left  = 4
	tile_style.corner_radius_bottom_right = 4
	tile.add_stylebox_override("panel", tile_style)
	_root_panel.add_child(tile)

	# ── VideoPlayer (or placeholder if file missing) ───────────────────
	var video_path = VIDEO_PATHS[index]
	var stream     = load(video_path) if ResourceLoader.exists(video_path) else null

	if stream:
		var vp              = VideoPlayer.new()
		vp.stream           = stream
		vp.rect_position    = Vector2(PANEL_PAD, PANEL_PAD)
		vp.rect_size        = Vector2(TILE_W - PANEL_PAD * 2, TILE_H)
		vp.expand          = true
		vp.autoplay         = true
		tile.add_child(vp)
		_video_players.append(vp)
		# Loop: when finished, seek back to 0 and replay
		vp.connect("finished", self, "_on_video_finished", [vp])
	else:
		# Placeholder coloured rect while video files aren't ready yet
		var placeholder_colors = [
			Color(0.15, 0.30, 0.15),
			Color(0.15, 0.15, 0.30),
			Color(0.30, 0.15, 0.15)
		]
		var ph              = ColorRect.new()
		ph.color            = placeholder_colors[index]
		ph.rect_position    = Vector2(PANEL_PAD, PANEL_PAD)
		ph.rect_size        = Vector2(TILE_W - PANEL_PAD * 2, TILE_H)
		tile.add_child(ph)

		var ph_lbl          = Label.new()
		ph_lbl.text         = "(video coming soon)"
		ph_lbl.align        = Label.ALIGN_CENTER
		ph_lbl.rect_position = Vector2(0, TILE_H / 2 - 10)
		ph_lbl.rect_size    = Vector2(TILE_W, 20)
		ph_lbl.add_color_override("font_color", Color(0.5, 0.5, 0.5))
		tile.add_child(ph_lbl)

	# ── Caption label beneath the video ───────────────────────────────
	var cap              = Label.new()
	cap.text             = CAPTIONS[index]
	cap.align            = Label.ALIGN_CENTER
	cap.autowrap         = true
	cap.rect_position    = Vector2(PANEL_PAD, PANEL_PAD + TILE_H + 4)
	cap.rect_size        = Vector2(TILE_W - PANEL_PAD * 2, CAPTION_H - 4)
	cap.add_color_override("font_color", Color(0.9, 0.9, 0.9))
	tile.add_child(cap)

# ========================================================================
# VIDEO LOOPING
# ========================================================================
func _on_video_finished(vp: VideoPlayer):
	vp.stream_position = 0.0
	vp.play()

# ========================================================================
# DISMISS
# ========================================================================
func _on_start_pressed():
	if _dismissing:
		return
	_dismissing = true
	# Stop all videos cleanly before hiding
	for vp in _video_players:
		if is_instance_valid(vp):
			vp.stop()
	_fade_to(1.0, 0.0, FADE_DURATION, "_on_fade_done")

func _on_fade_done():
	hide()
	emit_signal("instructions_dismissed")

# ========================================================================
# FADE HELPER  (animates _root_panel.modulate.a — Panel is a CanvasItem)
# ========================================================================
func _fade_to(from_a: float, to_a: float, duration: float, callback: String):
	var tween = Tween.new()
	add_child(tween)
	tween.interpolate_property(
		_root_panel, "modulate:a",
		from_a, to_a,
		duration,
		Tween.TRANS_SINE, Tween.EASE_IN_OUT
	)
	tween.start()
	if callback != "":
		tween.connect("tween_all_completed", self, callback)
	tween.connect("tween_all_completed", tween, "queue_free")
