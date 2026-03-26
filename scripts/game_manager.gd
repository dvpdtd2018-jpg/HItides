extends Node

signal materials_changed(amount)
signal timer_updated(time)
signal timer_finished
signal npc_delivered(total)
signal chapter_changed(chapter)
signal zoom_out
signal build_house
signal all_houses_built

var materials := 0
var time_left := 90.0
var timer_running := false
var chapter := 1
var npcs_delivered := 0
var npcs_required := 5
var houses_built := 0
var wood_per_house := 5
var total_houses_needed := 5

func _process(delta):
	if timer_running:
		time_left -= delta
		emit_signal("timer_updated", time_left)
		if time_left <= 0:
			time_left = 0
			timer_running = false
			emit_signal("timer_finished")
			_restart_game()

func _restart_game():
	materials = 0
	time_left = 90.0
	timer_running = false
	chapter = 1
	npcs_delivered = 0
	houses_built = 0
	get_tree().reload_current_scene()

func start_timer():
	timer_running = true

func stop_timer():
	timer_running = false

func add_material(amount):
	materials += amount
	emit_signal("materials_changed", materials)
	if materials >= 2 and chapter == 1:
		chapter = 2
		emit_signal("chapter_changed", chapter)
		emit_signal("zoom_out")

func build_spot_filled(spot_index):
	houses_built += 1
	emit_signal("build_house", spot_index)
	print("House built: ", houses_built, "/", total_houses_needed)
	if houses_built >= total_houses_needed:
		emit_signal("all_houses_built")
		print("ALL HOUSES BUILT - Villager phase begins")

func deliver_npc():
	npcs_delivered += 1
	emit_signal("npc_delivered", npcs_delivered)
	if npcs_delivered >= npcs_required:
		stop_timer()
		print("YOU WIN")

func get_time_formatted() -> String:
	var seconds = ceil(time_left)
	var minutes = int(seconds) / 60
	var secs = int(seconds) % 60
	return "%02d:%02d" % [minutes, secs]
