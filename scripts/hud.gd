extends CanvasLayer

func _ready():
	print($Control/Timer)
	print($Control/Materials)
	print($Control/NPCProgress)

	GameManager.connect("timer_updated", self, "_on_timer_updated")
	GameManager.connect("materials_changed", self, "_on_materials_changed")
	GameManager.connect("timer_finished", self, "_on_timer_finished")
	GameManager.connect("npc_delivered", self, "_on_npc_delivered")
	GameManager.connect("chapter_changed", self, "_on_chapter_changed")

	GameManager.start_timer()

	$Control/NPCProgress.visible = false

	# ✅ ADD THESE LINES
	_on_timer_updated(0)
	_on_materials_changed(GameManager.materials)

func _on_timer_updated(time):
	$Control/Timer.text = GameManager.get_time_formatted()

func _on_materials_changed(amount):
	$Control/Materials.text = "Materials: " + str(amount)

func _on_timer_finished():
	$Control/Timer.text = "00:00"

func _on_npc_delivered(total):
	$Control/NPCProgress.text = "Villagers: " + str(total) + "/" + str(GameManager.npcs_required)

func _on_chapter_changed(chapter):
	if chapter == 2:
		$Control/Materials.visible = false
		$Control/NPCProgress.visible = true
