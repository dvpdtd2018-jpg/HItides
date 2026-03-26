extends Area2D

func _ready():
	connect("body_entered", self, "_on_body_entered")

func _on_body_entered(body):
	if body.is_in_group("villager") and body.following:
		GameManager.deliver_npc()
		body.queue_free()
		print("Villager delivered!")
