extends CPUParticles2D

func _ready():
	amount = 60                 # more particles
	lifetime = 6.0              # live longer
	preprocess = 4.0            # pre-simulate more so map is already full on start
	speed_scale = 1.0
	emitting = true
	
	# cover the full map plus some extra padding
	emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	emission_rect_extents = Vector2(400, 250)    # slightly bigger than your 640x352 map
	
	# gentle drift
	direction = Vector2(0.1, -1)
	spread = 45.0               # wider spread angle
	initial_velocity = 6.0      # slower so they stay on screen longer
	initial_velocity_random = 1.0
	
	angular_velocity = 15.0
	angular_velocity_random = 1.0
	
	scale_amount = 2.0
	scale_amount_random = 0.8
	
	# fade in and out
	var gradient = Gradient.new()
	gradient.add_point(0.0, Color(1, 1, 1, 0.0))
	gradient.add_point(0.2, Color(1, 1, 1, 0.5))
	gradient.add_point(0.8, Color(1, 1, 1, 0.5))
	gradient.add_point(1.0, Color(1, 1, 1, 0.0))
	color_ramp = gradient
	
	color = Color(0.0, 0.1, 0.7, 1.0)
	
	var img = Image.new()
	img.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	var tex = ImageTexture.new()
	tex.create_from_image(img)
	texture = tex
