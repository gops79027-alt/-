extends Node3D

const HITS = 5
const FLICKER = 0.155
const WINDOW = 3.5
const PANEL = Rect2(36,552,379,130)
const ORIGIN = Vector3(0.128,0.853,-0.419)
const SPARK_COUNT = 54
const END_TIME = 3.8
enum {IDLE, REPAIR, FIXED, BURN}
var phase = IDLE
var game
var car
var radio
var rng = RandomNumberGenerator.new()
var next_time = INF
var timer = 0.0
var count = 0
var since_hit = 0.0
var grip
var home: Transform3D
var prompt
var pulse_strip
var heading
var clock
var key
var message
var fill
var cells = []
var clang
var alert
var crackle
var chime
var flash = OmniLight3D.new()
var sparks = MultiMesh.new()
var streaks = []
var smoke = []
var tint = ShaderMaterial.new()
var skin_nodes = []
var head_start: Vector3
var head_pos: Vector3
var eye_start: Transform3D

func setup(g):
	game = g
	car = g.hero
	radio = g.radio
	car.add_child(self)
	grip = car.arms[1][1]
	home = grip.transform
	head_pos = car.head.position
	tint.shader = preload("res://blue.gdshader")
	for mesh in car.passenger.find_children("*","MeshInstance3D",true,false)+car.passenger.find_children("*","MultiMeshInstance3D",true,false):
		if mesh.material_override==car.sunlit: skin_nodes.append(mesh)
	make_prompt()
	clang = sound(0,0.21,-4)
	clang.max_polyphony = 4
	alert = sound(1,0.56,-8)
	chime = sound(2,0.32,-10)
	crackle = sound(3,2.38,-7)
	make_effects()
	reset()

func make_prompt():
	prompt = game.box(game.hud,PANEL.position.x,PANEL.position.y,PANEL.size.x,PANEL.size.y,"10192af7")
	pulse_strip = game.box(prompt,0,0,PANEL.size.x,4,"66f5df")
	heading = game.label(prompt,16,6,266,35,18,"","ffb531")
	heading.clip_text = true
	heading.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	clock = game.label(prompt,292,6,70,35,20)
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	key = game.box(prompt,16,46,109,38,game.GOLD)
	var label = game.label(key,0,0,109,38,17,"ПРОБЕЛ",game.DARK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_constant_override("outline_size",0)
	message = game.label(prompt,139,44,235,42,18)
	for i in HITS:
		cells.append(game.box(prompt,16+70*i,96,66,12,"404c63"))
	game.box(prompt,0,124,PANEL.size.x,6,"34425b")
	fill = game.box(prompt,0,124,PANEL.size.x,6,"ff6544")

func sound(kind,seconds,db):
	var data = PackedByteArray()
	var coarse = 0.0
	var spike = 0.0
	for i in int(22050*seconds):
		var t = i/22050.0
		var noise = rng.randf_range(-1,1)
		coarse = lerpf(coarse,noise,0.35)
		var sample = 0.0
		match kind:
			0:
				sample = 0.82*sin(TAU*(131*t-184*t*t))*exp(-24*t)+coarse*exp(-58*t)
				sample += 0.28*sin(TAU*645*t)*exp(-45*t)+0.25*noise*exp(-125*absf(t-0.041))
			1:
				sample = 0.55*noise*exp(-22*t)+0.48*sin(TAU*725*t)*exp(-26*fmod(t,0.28))
			2:
				sample = 0.5*sin(TAU*660*t)*exp(-20*t)
				if t>0.095: sample += 0.54*sin(TAU*990*t)*exp(-14*(t-0.095))
			3:
				if rng.randf()<0.003: spike = rng.randf_range(0.22,1)
				spike *= 0.986
				sample = (noise*(0.14+spike)+sin(TAU*116*t)*spike*0.31)*(1-smoothstep(1.35,seconds,t))
		data.append(roundi(clampf(sample,-1,1)*126)&255)
	var wave = AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_8_BITS
	wave.mix_rate = 22050
	wave.data = data
	var node = AudioStreamPlayer.new()
	node.stream = wave
	node.volume_db = db
	add_child(node)
	return node

func make_effects():
	flash.position = ORIGIN+Vector3(0,0,0.1)
	flash.light_color = Color("ff9e43")
	flash.omni_range = 0.78
	add_child(flash)
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	sparks.transform_format = MultiMesh.TRANSFORM_3D
	sparks.use_colors = true
	sparks.mesh = BoxMesh.new()
	sparks.instance_count = SPARK_COUNT
	var sparks_node = MultiMeshInstance3D.new()
	sparks_node.material_override = mat
	sparks_node.multimesh = sparks
	sparks_node.layers = 8
	sparks_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sparks_node)
	for i in SPARK_COUNT:
		var v = Vector3(rng.randf_range(-0.88,0.88),rng.randf_range(0.12,1.43),rng.randf_range(0.1,1.32))
		streaks.append([v,rng.randf_range(0.23,0.48),rng.randf_range(0,0.42)])
	var quad = QuadMesh.new()
	for i in 20:
		var cloud = MeshInstance3D.new()
		cloud.mesh = quad
		cloud.layers = 8
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m = ShaderMaterial.new()
		m.shader = preload("res://vapour.gdshader")
		m.set_shader_parameter("grain",car.veneer.get_shader_parameter("grain"))
		m.set_shader_parameter("seed",i*0.41)
		m.set_shader_parameter("tint",Vector3(0.13,0.14,0.17))
		cloud.material_override = m
		add_child(cloud)
		smoke.append(cloud)

func reset():
	phase = IDLE
	next_time = game.elapsed+rng.randf_range(24,62)
	timer = 0.0
	count = 0
	for node in [clang,alert,crackle,chime]:
		node.stop()
		node.stream_paused = false
	hide()
	prompt.hide()
	radio.panel.show()
	radio.offline = false
	radio.flicker = false
	radio.deck.position = Vector3.ZERO
	radio.lcd.modulate = Color("ffc153")
	radio.refresh()
	grip.transform = home
	car.head.position = head_pos
	car.passenger.rotation = Vector3.ZERO
	for mesh in skin_nodes: mesh.material_override = car.sunlit

func pause_audio(paused):
	for node in [clang,alert,crackle,chime]:
		if node.playing or node.stream_paused: node.stream_paused = paused

func eligible():
	if phase!=IDLE or game.elapsed<next_time: return false
	if game.scene_event.active or game.junction.active or game.impact>0.1: return false
	if game.route.next_entry()-game.distance<170 or game.GOAL-game.distance<150: return false
	if not radio.enabled or radio.failed or radio.loading or not radio.player.playing: return false
	return game.speed>6 and game.gap>9

func begin():
	phase = REPAIR
	next_time = INF
	timer = WINDOW
	since_hit = 1.0
	count = 0
	radio.offline = true
	radio.sync()
	radio.panel.hide()
	radio.lcd.text = ""
	prompt.show()
	key.show()
	alert.play()
	update_prompt()

func update_prompt():
	var fixed = phase==FIXED
	var color = Color("59e5ab" if fixed else ("ff6953" if timer<1.4 else game.GOLD))
	heading.text = "МАГНИТОЛА РАБОТАЕТ" if fixed else "МАГНИТОЛА СЛОМАЛАСЬ"
	heading.add_theme_color_override("font_color",color)
	clock.text = "%d/%d" % [count,HITS] if fixed else ("%.1f с" % (ceilf(timer*10)/10.0)).replace(".",",")
	message.position.x = 16 if fixed else 139
	message.text = "Музыка снова играет" if fixed else "Бей быстрее!   %d / %d" % [count,HITS]
	pulse_strip.visible = radio.flicker
	if radio.flicker:
		heading.text = "♫  "+str(radio.TRACKS[radio.selected][1])
		heading.add_theme_color_override("font_color",Color("66f5df"))
	key.visible = not fixed
	key.color = Color("fff7dc" if since_hit<0.09 else game.GOLD)
	for i in HITS: cells[i].color = color if i<count else Color("404c63")
	fill.color = color
	fill.size.x = PANEL.size.x*(1 if fixed else timer/WINDOW)

func strike():
	if phase!=REPAIR or game.state!="race": return
	count += 1
	since_hit = 0.0
	clang.pitch_scale = rng.randf_range(0.88,1.13)
	clang.play()
	if count<HITS:
		radio.flicker = true
		radio.sync()
		radio.lcd.text = "MP3  %02d" % (radio.selected+1)
		radio.lcd.modulate = Color("fff3ac")
	else:
		radio.flicker = false
		phase = FIXED
		timer = 0.9
		alert.stop()
		chime.play()
		radio.offline = false
		radio.sync()
		radio.refresh()
		radio.lcd.modulate = Color("8affe4")
		next_time = game.elapsed+rng.randf_range(65,110)
		game.scene_event.next_time = maxf(game.scene_event.next_time,game.elapsed+5)
	update_prompt()

func step(dt):
	if phase!=REPAIR and phase!=FIXED: return
	timer = maxf(0,timer-dt)
	since_hit += dt
	var reach = smoothstep(0,0.24,WINDOW-timer) if phase==REPAIR else 1.0-smoothstep(0.19,0.51,0.9-timer)
	var punch = smoothstep(0,0.063,since_hit)*(1-smoothstep(0.065,0.215,since_hit))
	var p = Vector3(0.012,0.915,-0.295).lerp(Vector3(0.076,0.859,-0.393),punch)
	var fist = Transform3D(Basis.from_euler(Vector3(0.24,0.1,-0.48)),p)
	grip.transform = home.interpolate_with(car.wheel.transform.affine_inverse()*fist,reach)
	car.pose_driver(game.elapsed,game.impact)
	radio.deck.position.z = -0.005*punch
	if phase==REPAIR:
		if radio.flicker and since_hit>=FLICKER:
			radio.flicker = false
			radio.sync()
			radio.lcd.text = ""
		update_prompt()
	if timer>0: return
	grip.transform = home
	radio.deck.position = Vector3.ZERO
	prompt.hide()
	if phase==FIXED:
		phase = IDLE
		radio.panel.show()
		radio.lcd.modulate = Color("ffc153")
	else:
		short_circuit()

func short_circuit():
	phase = BURN
	game.state = "short_circuit"
	game.hud.hide()
	game.dragging = false
	game.engine.stop()
	game.siren.stop()
	game.crowd.pause_audio(true)
	radio.flicker = false
	game.radio.stop()
	radio.lcd.text = ""
	car.pose_driver(game.elapsed,0)
	car.speak(0.0)
	head_start = car.head.rotation
	eye_start = car.transform.affine_inverse()*game.camera.transform
	for mesh in skin_nodes: mesh.material_override = tint
	crackle.play()
	show()
	failure(0)

func failure(dt):
	timer += dt
	var t = timer
	var slump = smoothstep(1.68,3.04,t)
	var blue = smoothstep(0.82,2.48,t)
	var facing = smoothstep(0.39,1.27,t)
	tint.set_shader_parameter("amount",blue)
	car.passenger.rotation.x = -0.15*slump
	car.passenger.rotation.z = -0.12*slump
	car.head.rotation = head_start.lerp(Vector3(-0.18,1.0,-0.06),facing).lerp(Vector3(-0.73,0.78,-0.53),slump)
	car.head.position = head_pos+Vector3(0,-0.023,-0.036)*slump
	car.blink.visible = t>1.82
	car.speak(facing*(1-slump)*0.84)
	var pan = smoothstep(0.85,2.35,t)
	var eye = Vector3(-0.27,1.143,0.048).lerp(Vector3(-0.145,1.15,-0.32),pan)
	var aim = ORIGIN.lerp(Vector3(0.29,1.121,-0.208),pan)
	var shot = Transform3D(Basis.IDENTITY,eye).looking_at(aim)
	var cut = smoothstep(0,0.42,t)
	game.camera.transform = car.transform*eye_start.interpolate_with(shot,cut)
	game.camera.fov = lerpf(74,54,cut)-9*pan
	flash.light_energy = (0.23+0.74*pow(absf(sin(29*t)),6))*(1-smoothstep(0.51,1.87,t))
	for i in SPARK_COUNT:
		var s = streaks[i]
		var age = fposmod(t-s[2],s[1])
		if t< s[2] or t-age>1.45:
			sparks.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO),ORIGIN))
			continue
		var v = s[0]+Vector3.DOWN*age*6
		var p = ORIGIN+s[0]*age+Vector3.DOWN*age*age*3
		var size = Vector3(0.0028,0.024*v.length(),0.0028)*(1-age/s[1])
		sparks.set_instance_transform(i,Transform3D(Basis(Quaternion(Vector3.UP,v.normalized())).scaled_local(size),p))
		sparks.set_instance_color(i,Color("fffadc").lerp(Color("ff6510"),age/s[1]))
	for i in smoke.size():
		var age = (t-0.04-i*0.117)/1.53
		var cloud = smoke[i]
		cloud.visible = age>0 and age<1
		if not cloud.visible: continue
		cloud.position = ORIGIN+Vector3(sin(1.8*i+age*5)*0.097*age,0.62*age,0.035+0.14*age)
		cloud.basis = (car.global_basis.inverse()*game.camera.global_basis*Basis(Vector3.BACK,i*2.7+age)).scaled_local(Vector3.ONE*(0.058+0.44*age))
		cloud.material_override.set_shader_parameter("age",age)
	if t>=END_TIME:
		hide()
		game.set_mode("fatal")
