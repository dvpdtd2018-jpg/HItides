extends Area2D

export var spot_index = 0

var wood_stored := 0
var wood_needed := 5
var player_inside = false
var is_built = false
var deposit_timer = 0.0
var deposit_interval = 0.5

onready var label = $Label
onready var house_sprite = $HouseSprite

var sound_player

func _ready():
	connect("body_entered", self, "_on_body_entered")
	connect("body_exited", self, "_on_body_exited")
	
	house_sprite.visible = false
	house_sprite.modulate.a = 0
	
	_setup_sound()
	_update_label()

func _setup_sound():
	sound_player = AudioStreamPlayer.new()
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 44100
	stream.buffer_length = 0.1
	sound_player.stream = stream
	add_child(sound_player)

func _process(delta):
	if player_inside and not is_built:
		deposit_timer += delta
		if deposit_timer >= deposit_interval:
			deposit_timer = 0.0
			var player = get_tree().get_nodes_in_group("player")[0]
			if GameManager.materials > 0:
				_deposit_log(player)

func _deposit_log(player):
	GameManager.materials -= 1
	wood_stored += 1
	GameManager.emit_signal("materials_changed", GameManager.materials)
	
	_spawn_flying_log(player)
	_play_chop_sound() # 🔊 sound per deposit
	
	_update_label()
	
	if wood_stored >= wood_needed:
		_build_house()

func _spawn_flying_log(player):
	var log_sprite = Sprite.new()
	log_sprite.texture = preload("res://assets/wood.png")
	log_sprite.region_enabled = true
	log_sprite.region_rect = Rect2(0, 0, 32, 32)
	log_sprite.scale = Vector2(0.5, 0.5)
	get_tree().current_scene.add_child(log_sprite)
	log_sprite.global_position = player.global_position
	
	var tween = Tween.new()
	get_tree().current_scene.add_child(tween)
	tween.interpolate_property(
		log_sprite, "global_position",
		log_sprite.global_position, global_position,
		0.4,
		Tween.TRANS_CUBIC,
		Tween.EASE_OUT
	)
	tween.start()
	yield(tween, "tween_all_completed")
	log_sprite.queue_free()
	tween.queue_free()

func _build_house():
	is_built = true
	label.visible = false
	
	$HouseSprite.visible = true
	$HouseSprite.modulate.a = 0
	$HouseSprite.position.y = 40
	
	var tween = Tween.new()
	add_child(tween)
	tween.interpolate_property(
		$HouseSprite, "modulate:a",
		0.0, 1.0,
		0.8,
		Tween.TRANS_CUBIC,
		Tween.EASE_OUT
	)
	tween.interpolate_property(
		$HouseSprite, "position:y",
		40.0, 0.0,
		0.8,
		Tween.TRANS_CUBIC,
		Tween.EASE_OUT
	)
	tween.start()
	
	# 🔊 BUILD SOUND (deeper + longer)
	_play_build_sound()
	
	GameManager.build_spot_filled(spot_index)

func _play_chop_sound():
	sound_player.play()
	var playback = sound_player.get_stream_playback()
	var sample_rate = 44100
	var duration = 0.15
	var frames = int(sample_rate * duration)

	for i in range(frames):
		var t = float(i) / sample_rate
		var freq = lerp(300.0, 500.0, float(i) / frames) # wood pop
		var sample = sin(t * freq * TAU) * (1.0 - float(i) / frames)
		playback.push_frame(Vector2(sample, sample))

func _play_build_sound():
	sound_player.play()
	var playback = sound_player.get_stream_playback()
	var sample_rate = 44100
	var duration = 0.35
	var frames = int(sample_rate * duration)

	for i in range(frames):
		var t = float(i) / sample_rate
		
		# 👇 deeper + more impact
		var freq = lerp(120.0, 250.0, float(i) / frames)
		
		# smoother fade (heavier feel)
		var envelope = pow(1.0 - float(i) / frames, 2)
		
		var sample = sin(t * freq * TAU) * envelope
		playback.push_frame(Vector2(sample, sample))

func _update_label():
	label.text = str(wood_stored) + "/" + str(wood_needed)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_inside = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_inside = false
		deposit_timer = 0.0
