extends Area2D

var player

func _ready():
	connect("body_entered", self, "_on_body_entered")
	_setup_sound()

func _setup_sound():
	player = AudioStreamPlayer.new()
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 44100
	stream.buffer_length = 0.1
	player.stream = stream
	add_child(player)

func _play_pickup_sound():
	player.play()
	var playback = player.get_stream_playback()
	var sample_rate = 44100
	var duration = 0.15
	var frames = int(sample_rate * duration)
	for i in range(frames):
		var t = float(i) / sample_rate
		var freq = lerp(880.0, 1200.0, float(i) / frames)
		var sample = sin(t * freq * TAU) * (1.0 - float(i) / frames)
		playback.push_frame(Vector2(sample, sample))

func _on_body_entered(body):
	if body.name == "Player1":
		GameManager.add_material(1)
		_play_pickup_sound()
		$Sprite.visible = false
		yield(get_tree().create_timer(0.3), "timeout")
		queue_free()
