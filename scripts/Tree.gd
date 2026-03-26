extends Area2D

export var chop_interval = 0.5
export var logs_per_chop = 1

var player_inside = false
var chop_timer = 0.0
var chopping = false

var sound_player

func _ready():
	connect("body_entered", self, "_on_body_entered")
	connect("body_exited", self, "_on_body_exited")
	_setup_sound()

func _setup_sound():
	sound_player = AudioStreamPlayer.new()
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 44100
	stream.buffer_length = 0.1
	sound_player.stream = stream
	add_child(sound_player)

func _process(delta):
	if player_inside and not chopping:
		chop_timer += delta
		if chop_timer >= chop_interval:
			chop_timer = 0.0
			_chop()

func _chop():
	chopping = true
	var player = get_tree().get_nodes_in_group("player")[0]
	for i in range(logs_per_chop):
		_spawn_flying_log(player)
	chopping = false

func _spawn_flying_log(player):
	var log_sprite = Sprite.new()
	log_sprite.texture = preload("res://assets/wood.png")
	log_sprite.region_enabled = true
	log_sprite.region_rect = Rect2(0, 0, 32, 32)
	log_sprite.scale = Vector2(0.5, 0.5)
	get_tree().current_scene.add_child(log_sprite)
	log_sprite.global_position = global_position
	_fly_log_to_player(log_sprite, player)

func _fly_log_to_player(log_sprite, player):
	var tween = Tween.new()
	get_tree().current_scene.add_child(tween)
	tween.interpolate_property(
		log_sprite, "global_position",
		log_sprite.global_position, player.global_position,
		0.4,
		Tween.TRANS_CUBIC,
		Tween.EASE_IN
	)
	tween.start()
	yield(tween, "tween_all_completed")

	# 🔊 Play LOWER-PITCH pop sound
	_play_chop_sound()

	GameManager.add_material(1)

	log_sprite.queue_free()
	tween.queue_free()

func _play_chop_sound():
	sound_player.play()
	var playback = sound_player.get_stream_playback()
	var sample_rate = 44100
	var duration = 0.18
	var frames = int(sample_rate * duration)

	for i in range(frames):
		var t = float(i) / sample_rate
		
		# 👇 LOWER pitch than original (was ~880–1200)
		var freq = lerp(300.0, 500.0, float(i) / frames)
		
		var sample = sin(t * freq * TAU) * (1.0 - float(i) / frames)
		playback.push_frame(Vector2(sample, sample))

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_inside = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_inside = false
		chop_timer = 0.0
