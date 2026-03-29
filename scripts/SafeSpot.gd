extends Area2D

func _ready():
	connect("body_entered", self, "_on_body_entered")
	connect("area_entered", self, "_on_area_entered")

func _on_body_entered(body):
	print("BODY entered SafeSpot: ", body.name, " | groups: ", body.get_groups())
	if body.is_in_group("villager") and body.following:
		GameManager.deliver_npc()
		body.queue_free()
		print("Villager delivered!")

func _on_area_entered(area):
	print("AREA entered SafeSpot: ", area.name, " | parent: ", area.get_parent().name, " | groups: ", area.get_parent().get_groups())
	var parent = area.get_parent()
	if parent.is_in_group("villager") and parent.following:
		GameManager.deliver_npc()
		parent.queue_free()
		print("Villager delivered via area!")
