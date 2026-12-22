extends Node3D

# The wreck stays in the car's local stretch of road, even after a junction.
const DURATION = 2.45
const IGNITION = 0.21
var reason = ""
var clock = 0.0
var light = OmniLight3D.new()
var puffs = []
var shards = []
var rng = RandomNumberGenerator.new()
var bearing = 1.0
var boom
var flash
var base_height = 0.0

func setup(game,grain):
	rng.seed = 612
	light.light_color = Color("ff9c36")
	light.omni_range = 9
	light.position = Vector3(0,1.9,-1.45)
	add_child(light)
	var quad = QuadMesh.new()
	for i in 36:
		var cloud = MeshInstance3D.new()
		cloud.mesh = quad
		cloud.layers = 8
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m = ShaderMaterial.new()
		m.shader = preload("res://flame.gdshader")
		m.set_shader_parameter("grain",grain)
		m.set_shader_parameter("seed",rng.randf())
		cloud.material_override = m
		add_child(cloud)
		# Initial fireball, followed by smaller flames and a rising smoke column.
		var first = i<14
		var a = TAU*i/14.0
		var delay = rng.randf_range(0,0.15) if first else 0.29+(i-14)*0.103
		var wind = Vector3(cos(a),0,sin(a))*(rng.randf_range(0.15,1.65) if first else 0.54)
		wind.y = rng.randf_range(1.7,3.8) if first else rng.randf_range(1.2,2.4)
		var width = rng.randf_range(2.3,3.8) if first else rng.randf_range(1.1,1.95)
		puffs.append([cloud,delay,wind,width,rng.randf_range(1.22,1.88)])
	var spark = StandardMaterial3D.new()
	spark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark.albedo_color = Color("ffca4c")
	var steel = StandardMaterial3D.new()
	steel.albedo_color = Color("263844")
	var box = BoxMesh.new()
	for i in 84:
		var piece = MeshInstance3D.new()
		piece.layers = 8
		piece.mesh = box
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(piece)
		var hot = i>=16
		piece.material_override = spark if hot else steel
		var a = rng.randf()*TAU
		var v = Vector3(cos(a),0,sin(a))*rng.randf_range(2,7)
		v.y = rng.randf_range(2.6,9.3)
		shards.append([piece,v,hot,rng.randf_range(0.6,1.4)])
	boom = game.sound(3)
	boom.volume_db = -3
	flash = game.box(game.ui,0,0,1280,720,"ffda8b00")
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func reset(car):
	hide()
	flash.color.a = 0
	boom.stop()
	car.sunlit.albedo_color = Color.WHITE
	reason = ""

func begin(game,cause):
	reason = cause
	clock = 0
	var car = game.hero
	position = car.position
	base_height = position.y
	bearing = -1.0 if position.x>0 else 1.0
	car.driver.show()
	car.glass.show()
	show()
	step(game,0)

func step(game,dt):
	var old = clock
	clock += dt
	if old<IGNITION and clock>=IGNITION: boom.play()
	var t = maxf(0,clock-IGNITION)
	var car = game.hero
	var camera = game.camera
	var f = smoothstep(0,DURATION,clock)
	var kick = sin(PI*clampf(t/0.61,0,1))
	car.position.y = base_height+kick*0.33
	car.rotation = Vector3(kick*0.134,0,bearing*(0.14*kick+0.042*f))
	car.sunlit.albedo_color = Color.WHITE.lerp(Color("727276"),smoothstep(0.09,0.73,t))
	var jolt = exp(-t*6.2) if t>0 else 0.0
	flash.color.a = jolt*0.55
	light.light_energy = (8*jolt+1.6+0.4*sin(t*24)) if t>0 else 0
	camera.fov = 49+6*f
	var behind = reason=="blocked"
	var offset = Vector3(bearing*(4.15+1.9*f),2.02+0.98*f,4.6 if behind else -4.5+f)
	camera.position = position+offset+Vector3(sin(68*t),cos(57*t),0)*0.19*jolt
	camera.look_at(global_position+global_basis*Vector3(0,1.03+0.63*f,-0.46))
	camera.rotate_object_local(Vector3.UP,0.35*smoothstep(1.44,DURATION,clock))
	for p in puffs:
		var age = t-p[1]
		var cloud = p[0]
		cloud.visible = age>0 and age<p[4]
		if not cloud.visible: continue
		var phase = age/p[4]
		var spread = 1-exp(-age*5)
		cloud.position = Vector3(0,0.83,-1.31)+p[2]*Vector3(spread,age,spread)
		cloud.position.x += age*age*0.47
		cloud.basis = camera.basis.scaled_local(Vector3.ONE*p[3]*(0.17+0.75*spread+0.69*phase))
		cloud.material_override.set_shader_parameter("phase",phase)
	for p in shards:
		var piece = p[0]
		var v = p[1]
		var pos = Vector3(0,0.94,-1.38)+v*t-Vector3.UP*6.6*t*t
		piece.visible = t>0 and (not p[2] or (pos.y>0 and t<p[3]))
		if not piece.visible: continue
		if pos.y<0:
			var landing = (v.y+sqrt(v.y*v.y+4*6.6*0.94))/13.2
			pos = Vector3(0,0,-1.38)+v*landing
			pos.y = 0.16
		piece.position = pos
		if p[2]:
			var aim = v-Vector3.UP*13.2*t
			piece.basis = Basis(Quaternion(Vector3.UP,aim.normalized())).scaled_local(Vector3(0.021,0.31,0.021)*p[3])
		else:
			if pos.y>0.16: piece.rotation = v*t*1.52
			piece.scale = Vector3(0.17,0.044,0.28)*p[3]
	if clock>=DURATION:
		game.set_mode(reason)
