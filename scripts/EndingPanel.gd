extends CanvasLayer

# -----------------------------------------------------------------------
# EndingPanel.gd  —  640×352 viewport
# -----------------------------------------------------------------------

const NOTEBOOK_PAGES = [
	{
		"headline": "UN SDG 13: Climate Action",
"body": "Climate change is now affecting every country on every continent.\nFloods, droughts, and rising seas displace millions each year.\nSDG 13 calls for urgent action to combat climate change and its impacts.\n\nSince 1990, extreme weather events have risen by over 400%.\nThe world's poorest communities bear the greatest burden.",
"source": "— UN Sustainable Development Goals Report, 2023",
},
{
"headline": "Southeast Asia's Flood Crisis",
"body": "In 2022, floods across Pakistan submerged one-third of the country,\naffecting 33 million people and destroying 2 million homes.\n\nIn Vietnam, intensifying monsoons cause flooding and landslides\nevery year, destroying thousands of homes in rural provinces.\nRecovery takes years — and the floods keep coming.",
"source": "— UN OCHA Situation Reports, 2022–2023",
},
{
"headline": "Deforestation Worsens Floods",
"body": "Forests act as natural sponges — roots absorb rainwater\nand slow runoff. When cleared, floodwaters move faster\nand rise higher.\n\nThe World Resources Institute found that deforested\nwatersheds experience up to 25% higher flood peaks.\nReplanting trees is now a frontline climate adaptation\nstrategy in flood-prone regions.",
"source": "— World Resources Institute, Global Forest Watch 2023",
},
{
"headline": "Communities on the Front Lines",
"body": "Across the Mekong Delta, rising waters are forcing entire\nvillages to relocate. Families who farmed the same land\nfor generations move to higher ground with little support.\n\n\"We never had floods like this when I was young,\" said one\nelder from Can Tho province. \"Now it happens every year —\nand every year it's worse.\"",
"source": "— Reuters, Climate Displacement Report 2023",
},
{
"headline": "What You Can Do",
"body": "• Support reforestation in your region.\n• Reduce your carbon footprint — transport, diet,\n  and energy all matter.\n• Advocate for climate-resilient infrastructure.\n• Support the UN SDGs — especially SDG 11,\n  SDG 13, and SDG 15.\n\nSmall actions add up. This story reflects a reality\nmillions live every day.",
"source": "— IPCC Sixth Assessment Report, 2022",
}
]

const ENDING_THEMES = {
	"BASIC": {
		"bg_top":    Color(0.04, 0.12, 0.22),
		"bg_bot":    Color(0.06, 0.25, 0.38),
		"accent":    Color(0.20, 0.65, 1.00),
		"icon":      "🌊",
		"show_sdgs": true
	},
	"DEFORESTATION": {
		"bg_top":    Color(0.10, 0.07, 0.02),
		"bg_bot":    Color(0.22, 0.12, 0.03),
		"accent":    Color(0.75, 0.38, 0.08),
		"icon":      "🌲",
		"show_sdgs": false
	},
	"TOO_LATE": {
		"bg_top":    Color(0.08, 0.04, 0.04),
		"bg_bot":    Color(0.18, 0.06, 0.06),
		"accent":    Color(0.80, 0.18, 0.18),
		"icon":      "⏳",
		"show_sdgs": false
	},
	"GLIMPSE": {
		"bg_top":    Color(0.04, 0.10, 0.10),
		"bg_bot":    Color(0.06, 0.22, 0.20),
		"accent":    Color(0.20, 0.90, 0.65),
		"icon":      "📖",
		"show_sdgs": true
	}
}

const SCREEN_W      = 640
const SCREEN_H      = 352
const FADE_DURATION = 0.45

const SDG_PATHS = [
	"res://GSD/GSD13.png",
	"res://GSD/GSD15.png",
	"res://GSD/GSD9.png"
]

var current_page    := 0
var notebook_layer  : Control
var _current_ending := "BASIC"

var _root        : Control
var _bg_top      : ColorRect
var _bg_bot      : ColorRect
var _accent_bar  : ColorRect
var _icon_lbl    : Label
var _title_lbl   : Label
var _desc_lbl    : Label
var _sdg_row     : HBoxContainer
var _checklist   : VBoxContainer
var _run_lbl     : Label
var _restart_btn : Button
var _notebook_btn: Button

# ========================================================================
func _ready():
	layer = 10
	hide()
	GameManager.load_endings()
	GameManager.connect("game_over", self, "_on_game_over")
	call_deferred("_connect_to_hud")
	_build_ui()

func _connect_to_hud():
	var scene_root = get_tree().current_scene
	for child in scene_root.get_children():
		if child.has_signal("flood_cinematic_finished"):
			child.connect("flood_cinematic_finished", self, "_show_panel")
			return
	GameManager.connect("game_over", self, "_show_panel_fallback")

func _on_game_over(ending):
	if ending != "TOO_LATE" and ending != "DEFORESTATION":
		_show_panel(ending)

func _show_panel_fallback(ending):
	_show_panel(ending)

# ========================================================================
# UI CONSTRUCTION
# ========================================================================
func _build_ui():
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_WIDE)
	_root.rect_size = Vector2(SCREEN_W, SCREEN_H)
	_root.modulate  = Color(1, 1, 1, 0)
	add_child(_root)

	_bg_top = ColorRect.new()
	_bg_top.rect_position = Vector2(0, 0)
	_bg_top.rect_size     = Vector2(SCREEN_W, SCREEN_H / 2)
	_root.add_child(_bg_top)

	_bg_bot = ColorRect.new()
	_bg_bot.rect_position = Vector2(0, SCREEN_H / 2)
	_bg_bot.rect_size     = Vector2(SCREEN_W, SCREEN_H / 2)
	_root.add_child(_bg_bot)

	var vignette = ColorRect.new()
	vignette.rect_size = Vector2(SCREEN_W, SCREEN_H)
	vignette.color     = Color(0, 0, 0, 0.28)
	_root.add_child(vignette)

	_accent_bar = ColorRect.new()
	_accent_bar.rect_size = Vector2(SCREEN_W, 5)
	_root.add_child(_accent_bar)

	# ── LEFT COLUMN ──────────────────────────────────────────────────────
	var left_x = 20
	var left_w = 340

	_icon_lbl = Label.new()
	_icon_lbl.rect_position = Vector2(left_x, 14)
	_icon_lbl.rect_size     = Vector2(44, 36)
	_icon_lbl.add_color_override("font_color", Color(1, 1, 1, 0.9))
	_root.add_child(_icon_lbl)

	_title_lbl = Label.new()
	_title_lbl.rect_position = Vector2(left_x + 48, 16)
	_title_lbl.rect_size     = Vector2(left_w - 48, 32)
	_title_lbl.add_color_override("font_color", Color(1, 1, 1))
	_root.add_child(_title_lbl)

	var sep = ColorRect.new()
	sep.rect_position = Vector2(left_x, 52)
	sep.rect_size     = Vector2(left_w, 1)
	sep.color         = Color(1, 1, 1, 0.15)
	_root.add_child(sep)

	_desc_lbl = Label.new()
	_desc_lbl.rect_position = Vector2(left_x, 58)
	_desc_lbl.rect_size     = Vector2(left_w, 172)
	_desc_lbl.autowrap      = true
	_desc_lbl.add_color_override("font_color", Color(0.88, 0.92, 0.96))
	_root.add_child(_desc_lbl)

	_sdg_row = HBoxContainer.new()
	_sdg_row.rect_position = Vector2(left_x, 236)
	_sdg_row.rect_size     = Vector2(left_w, 56)
	_sdg_row.set("custom_constants/separation", 8)
	_root.add_child(_sdg_row)
	_build_sdg_badges()

	# ── RIGHT COLUMN ─────────────────────────────────────────────────────
	var card_x = 372
	var card_w = 250
	var card_h = 222

	var card = Panel.new()
	card.rect_position = Vector2(card_x, 14)
	card.rect_size     = Vector2(card_w, card_h)
	var card_style = StyleBoxFlat.new()
	card_style.bg_color                   = Color(0, 0, 0, 0.38)
	card_style.border_width_top           = 1
	card_style.border_width_bottom        = 1
	card_style.border_width_left          = 1
	card_style.border_width_right         = 1
	card_style.border_color               = Color(1, 1, 1, 0.12)
	card_style.corner_radius_top_left     = 6
	card_style.corner_radius_top_right    = 6
	card_style.corner_radius_bottom_left  = 6
	card_style.corner_radius_bottom_right = 6
	card.add_stylebox_override("panel", card_style)
	_root.add_child(card)

	var card_title = Label.new()
	card_title.text          = "Endings Found"
	card_title.rect_position = Vector2(10, 8)
	card_title.rect_size     = Vector2(card_w - 20, 20)
	card_title.add_color_override("font_color", Color(0.70, 0.80, 1.0))
	card.add_child(card_title)

	var card_sep = ColorRect.new()
	card_sep.rect_position = Vector2(10, 30)
	card_sep.rect_size     = Vector2(card_w - 20, 1)
	card_sep.color         = Color(1, 1, 1, 0.12)
	card.add_child(card_sep)

	_checklist = VBoxContainer.new()
	_checklist.rect_position = Vector2(10, 36)
	_checklist.rect_size     = Vector2(card_w - 20, 148)
	_checklist.set("custom_constants/separation", 4)
	card.add_child(_checklist)

	_run_lbl = Label.new()
	_run_lbl.rect_position = Vector2(10, 188)
	_run_lbl.rect_size     = Vector2(card_w - 20, 20)
	_run_lbl.add_color_override("font_color", Color(0.55, 0.55, 0.55))
	card.add_child(_run_lbl)

	# ── BOTTOM BUTTONS ────────────────────────────────────────────────────
	_notebook_btn = Button.new()
	_notebook_btn.text          = "📖  Open Notebook"
	_notebook_btn.rect_position = Vector2(card_x, 244)
	_notebook_btn.rect_size     = Vector2(card_w, 34)
	_notebook_btn.visible       = false
	_root.add_child(_notebook_btn)
	_notebook_btn.connect("pressed", self, "_open_notebook")

	_restart_btn = Button.new()
	_restart_btn.text          = "↺  Play Again"
	_restart_btn.rect_position = Vector2(card_x, 286)
	_restart_btn.rect_size     = Vector2(card_w, 34)
	_root.add_child(_restart_btn)
	_restart_btn.connect("pressed", self, "_on_RestartButton_pressed")

	var watermark = Label.new()
	watermark.text          = "Based on UN Sustainable Development Goals"
	watermark.rect_position = Vector2(left_x, SCREEN_H - 18)
	watermark.rect_size     = Vector2(left_w, 14)
	watermark.add_color_override("font_color", Color(1, 1, 1, 0.20))
	_root.add_child(watermark)

func _build_sdg_badges():
	for path in SDG_PATHS:
		var tex = load(path) if ResourceLoader.exists(path) else null
		if tex:
			var tr = TextureRect.new()
			tr.texture       = tex
			tr.rect_min_size = Vector2(48, 48)
			tr.expand        = true
			tr.stretch_mode  = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_sdg_row.add_child(tr)
		else:
			var ph = ColorRect.new()
			ph.color         = Color(0.2, 0.2, 0.3)
			ph.rect_min_size = Vector2(48, 48)
			_sdg_row.add_child(ph)

# ========================================================================
# SHOW PANEL
# ========================================================================
func _show_panel(ending):
	_current_ending = ending
	show()
	_apply_theme(ending)
	_update_main_text(ending)
	_update_checklist_display()
	_notebook_btn.visible = (ending == "GLIMPSE")

	_root.modulate = Color(1, 1, 1, 0)
	var tween = Tween.new()
	add_child(tween)
	tween.interpolate_property(_root, "modulate:a", 0.0, 1.0, FADE_DURATION,
		Tween.TRANS_SINE, Tween.EASE_OUT)
	tween.start()
	tween.connect("tween_all_completed", tween, "queue_free")

func _apply_theme(ending):
	var t = ENDING_THEMES[ending]
	_bg_top.color     = t["bg_top"]
	_bg_bot.color     = t["bg_bot"]
	_accent_bar.color = t["accent"]
	_icon_lbl.text    = t["icon"]
	_sdg_row.visible  = t["show_sdgs"]

func _update_main_text(ending):
	match ending:
		"BASIC":
			_title_lbl.text = "You Made It"
			_desc_lbl.text  = "The waters rose, but you got everyone out.\n\nThe village is gone — but the people aren't.\nThat's enough. For now.\n\nYour actions reflect what the world needs:\nclimate resilience, community, and care."
		"DEFORESTATION":
			_title_lbl.text = "Deforestation"
			_desc_lbl.text  = "In your rush to build, you stripped the land bare.\n\nWithout trees to hold back the water, the floods came faster and hit harder.\nThe village — and the forest — are gone.\n\nThe earth remembers what we take."
		"TOO_LATE":
			_title_lbl.text = "Too Late"
			_desc_lbl.text  = "The flood didn't wait.\n\nNot everyone made it out.\nNext time, you'll know what to do.\n\nEvery second counts when the waters rise."
		"GLIMPSE":
			_title_lbl.text = "Glimpse at Reality"
			_desc_lbl.text  = "You saved them — and you found the truth.\n\nThis isn't just a game.\nOpen the notebook to read what's really happening in the world right now.\n\nKnowledge is the first step toward change."

# ========================================================================
# CHECKLIST
# ========================================================================
func _update_checklist_display():
	for child in _checklist.get_children():
		child.queue_free()

	var u = GameManager.endings_unlocked
	_make_checklist_item(u["BASIC"],         "You Made It",        "🌊")
	_make_checklist_item(u["DEFORESTATION"], "Deforestation",      "🌲")
	_make_checklist_item(u["TOO_LATE"],      "Too Late",           "⏳")
	_make_checklist_item(u["GLIMPSE"],       "Glimpse at Reality", "📖")

	var found = 0
	for key in u:
		if u[key]: found += 1

	var run_num = GameManager.total_runs
	if found == 4:
		_run_lbl.text = "Run #%d  •  All 4 found! 🎉" % run_num
		_run_lbl.add_color_override("font_color", Color(1.0, 0.85, 0.2))
	else:
		_run_lbl.text = "Run #%d  •  %d / 4 endings" % [run_num, found]
		_run_lbl.add_color_override("font_color", Color(0.55, 0.55, 0.55))

func _make_checklist_item(unlocked: bool, label_text: String, icon: String):
	var row = HBoxContainer.new()
	row.set("custom_constants/separation", 6)

	var icon_lbl = Label.new()
	icon_lbl.text          = icon if unlocked else "☐"
	icon_lbl.rect_min_size = Vector2(22, 0)
	icon_lbl.add_color_override("font_color",
		Color(0.35, 1.0, 0.45) if unlocked else Color(0.38, 0.38, 0.38))
	row.add_child(icon_lbl)

	var txt = Label.new()
	txt.text = label_text
	txt.add_color_override("font_color",
		Color(0.90, 0.95, 1.0) if unlocked else Color(0.35, 0.35, 0.40))
	row.add_child(txt)

	_checklist.add_child(row)

# ========================================================================
# NOTEBOOK  — fixed layout, all content within bounds
#
# Book is 580 × 300, positioned at (30, 26) inside the CanvasLayer.
# Layout zones:
#   [0  – 44 ] : headline row  (text left, badge top-right 40×40)
#   [44 – 46 ] : thin rule
#   [46 – 234] : body text  (width capped at 500 so badge never overlaps)
#   [234– 252] : source line
#   [256– 280] : prev / page# / next / close buttons
# ========================================================================
func _open_notebook():
	if notebook_layer:
		notebook_layer.queue_free()

	notebook_layer = Control.new()
	notebook_layer.set_anchors_preset(Control.PRESET_WIDE)
	add_child(notebook_layer)

	# ── Dim backdrop ──────────────────────────────────────────────────────
	var bg = ColorRect.new()
	bg.color     = Color(0.02, 0.02, 0.06, 0.92)
	bg.rect_size = Vector2(SCREEN_W, SCREEN_H)
	notebook_layer.add_child(bg)

	# ── Book panel ────────────────────────────────────────────────────────
	# Screen is 640 × 352. Book must fit fully inside it.
	# BX=20, BW=600 → right edge = 620 ✓  (20px margin each side)
	# BY=10, BH=332 → bottom edge = 342 ✓  (10px margin top, ~10px bottom)
	var bx = 20
	var by = 10
	var bw = 600
	var bh = 332

	var book = Panel.new()
	book.rect_position = Vector2(bx, by)
	book.rect_size     = Vector2(bw, bh)

	var book_style = StyleBoxFlat.new()
	book_style.bg_color                   = Color(0.97, 0.93, 0.84)
	book_style.corner_radius_top_left     = 5
	book_style.corner_radius_top_right    = 5
	book_style.corner_radius_bottom_left  = 5
	book_style.corner_radius_bottom_right = 5
	book.add_stylebox_override("panel", book_style)
	notebook_layer.add_child(book)

	# ── Left red margin line ──────────────────────────────────────────────
	var margin = ColorRect.new()
	margin.color         = Color(0.80, 0.25, 0.25, 0.45)
	margin.rect_position = Vector2(48, 0)
	margin.rect_size     = Vector2(2, bh)
	book.add_child(margin)

	# ── Ruled lines ───────────────────────────────────────────────────────
	for i in range(13):
		var rule = ColorRect.new()
		rule.color         = Color(0.55, 0.70, 0.95, 0.25)
		rule.rect_position = Vector2(0, 44 + i * 22)
		rule.rect_size     = Vector2(bw, 1)
		book.add_child(rule)

	var text_x = 58
	var pad_r  = 14
	var text_w = bw - text_x - pad_r

	var page_data = NOTEBOOK_PAGES[current_page]

	var headline = Label.new()
	headline.text          = page_data["headline"]
	headline.rect_position = Vector2(text_x, 8)
	headline.rect_size     = Vector2(text_w, 34)
	headline.autowrap      = true
	headline.add_color_override("font_color", Color(0.08, 0.08, 0.32))
	book.add_child(headline)

	# ── Thin rule under headline ──────────────────────────────────────────
	var h_rule = ColorRect.new()
	h_rule.color         = Color(0.55, 0.70, 0.95, 0.40)
	h_rule.rect_position = Vector2(text_x, 44)
	h_rule.rect_size     = Vector2(text_w, 1)
	book.add_child(h_rule)

	# ── Body text ─────────────────────────────────────────────────────────
	# Starts at y=47, ends at y=47+200=247. Source at 250. Buttons at 272.
	# 272+26=298 < bh=332 ✓
	var body = Label.new()
	body.text          = page_data["body"]
	body.rect_position = Vector2(text_x, 47)
	body.rect_size     = Vector2(text_w, 200)
	body.autowrap      = true
	body.add_color_override("font_color", Color(0.12, 0.09, 0.06))
	book.add_child(body)

	# ── Source line ───────────────────────────────────────────────────────
	var src = Label.new()
	src.text          = page_data["source"]
	src.rect_position = Vector2(text_x, 252)
	src.rect_size     = Vector2(text_w, 18)
	src.add_color_override("font_color", Color(0.38, 0.28, 0.18))
	book.add_child(src)

	# ── Navigation buttons ────────────────────────────────────────────────
	# Row at y=275, height=26, bottom edge = 301 < bh=332 ✓
	var btn_y = 275
	var btn_h = 26
	var btn_w = 78

	var prev_btn = Button.new()
	prev_btn.text          = "◀ Prev"
	prev_btn.rect_position = Vector2(text_x, btn_y)
	prev_btn.rect_size     = Vector2(btn_w, btn_h)
	prev_btn.disabled      = current_page == 0
	book.add_child(prev_btn)
	prev_btn.connect("pressed", self, "_notebook_prev")

	var page_lbl = Label.new()
	page_lbl.text          = "%d / %d" % [current_page + 1, NOTEBOOK_PAGES.size()]
	page_lbl.align         = Label.ALIGN_CENTER
	page_lbl.rect_position = Vector2(bw / 2 - 26, btn_y + 4)
	page_lbl.rect_size     = Vector2(52, 18)
	page_lbl.add_color_override("font_color", Color(0.30, 0.24, 0.14))
	book.add_child(page_lbl)

	var next_btn = Button.new()
	next_btn.text          = "Next ▶"
	next_btn.rect_position = Vector2(bw - text_x - btn_w, btn_y)
	next_btn.rect_size     = Vector2(btn_w, btn_h)
	next_btn.disabled      = current_page >= NOTEBOOK_PAGES.size() - 1
	book.add_child(next_btn)
	next_btn.connect("pressed", self, "_notebook_next")

	# Close button — top-right, inside bw
	var close_btn = Button.new()
	close_btn.text          = "✕"
	close_btn.rect_position = Vector2(bw - 30, 4)
	close_btn.rect_size     = Vector2(26, 26)
	book.add_child(close_btn)
	close_btn.connect("pressed", self, "_close_notebook")

func _notebook_prev():
	if current_page > 0:
		current_page -= 1
		_open_notebook()

func _notebook_next():
	if current_page < NOTEBOOK_PAGES.size() - 1:
		current_page += 1
		_open_notebook()

func _close_notebook():
	if notebook_layer:
		notebook_layer.queue_free()
		notebook_layer = null
	current_page = 0

# ========================================================================
# RESTART
# ========================================================================
func _on_RestartButton_pressed():
	GameManager.total_runs += 1
	GameManager.save_endings()

	GameManager.materials       = 0
	GameManager.total_collected = 0
	GameManager.time_left       = 90.0
	GameManager.timer_running   = false
	GameManager.npcs_delivered  = 0
	GameManager.houses_built    = 0
	GameManager.book_collected  = false
	GameManager.checklist = {
		"collected_25_logs":     false,
		"built_all_houses":      false,
		"rescued_all_villagers": false
	}
	get_tree().reload_current_scene()
