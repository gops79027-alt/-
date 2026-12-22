extends Node3D

const Route = preload("res://route.gd")
var planters = preload("res://planters.gd").new()
var crowd = preload("res://crowd.gd").new()
var summer = preload("res://summer.gd").new()
var route = Route.new()
var way = 0
var road_frame = Node3D.new()
var ground = Node3D.new()
var patrol_frame = Node3D.new()
var turn_panel = Control.new()
const Junction = preload("res://junction.gd")
var junction = Junction.new()
var exit_yaw = 0.0
var turn_title
var intro = Control.new()
var fault = preload("res://radio_fault.gd").new()
var fault_link
var radio = preload("res://radio.gd").new()
var music_readout
var music_slider: HSlider
var last_volume_ms = 0
var scene_event = preload("res://cabin_event.gd").new()
var preview_link
var film_time = 0.0
var intro_line = AudioStreamPlayer.new()
const INTRO_LIPS = [0, 0, 0, 0, 1, 3, 1, 0, 1, 1, 0, 12, 99, 100, 92, 70, 49, 58, 79, 85, 76, 75, 77, 79, 84, 91, 15, 1, 28, 100, 100, 74, 50, 67, 71, 72, 38, 12, 16, 16, 59, 83, 74, 72, 75, 52, 11, 14, 20, 63, 100, 97, 92, 60, 13, 65, 97, 100, 100, 100, 100, 95, 54, 39, 23, 5, 1, 1, 0, 0, 0, 0, 0, 0]
const ASPHALT = 6.5
const VERGE = 9.0
const HALF_WIDTH = 0.9
var finale = preload("res://finale.gd").new()
var arrest = preload("res://arrest.gd").new()
var blast = preload("res://blast.gd").new()
var verge_panel = Control.new()
var verge_prompt
var verge_fill
const GOAL = Route.GOAL
var loaded_blocks = {}
var current_block = -1
const DARK = "172033"
const WHITE = "e9edff"
const GOLD = "ffb831"
var cube = BoxMesh.new()
var street = ShaderMaterial.new()
var paint = StandardMaterial3D.new()
var parts = []
var dragging = false
var gaze = Vector2.ZERO
var sensitivity = 1.0
var volume = 0.72
var mirrors = preload("res://mirrors.gd").new()
var sound_readout
var sensitivity_readout
var settings = ConfigFile.new()
var hero
var patrol
var lamps = []
var glow = []
var stats = Control.new()
var camera = Camera3D.new()

const Obstacle = preload("res://obstacle.gd")
var traffic: Array[Obstacle] = []
var hp = 100
var health_bar
var damage_trail
var hp_text
var loss_text
var shown_hp = 100.0
var loss_time = 0.0
var recent_damage = 0
var shove = 0.0
var rng = RandomNumberGenerator.new()
var distance = 0.0
var speed = 0.0
var gap = 24.0
var side = 0.0
var elapsed = 0.0
var impact = 0.0
var hits = 0
var state = "start"
var ui = CanvasLayer.new()
var menu = Control.new()
var hud = Control.new()
var title
var subtitle
var action
var gauge
var remaining
var pursuit
var progress
var warning
var engine
var siren
var crash
var muted = false
var pointer_mode = false
const BRAKE_FORCE = 14.0
const BRAKE_PAD = Rect2(552,573,176,83)
var pointer_brake = false
var roll = 0.0
var pitch = 0.0
var pointer_steer = 0
var pointer_hints = Control.new()

func block(x,y,z,w,h,d,color,angle=0.0):
	parts.append([Transform3D(Basis(Vector3.FORWARD,angle).scaled_local(Vector3(w,h,d)),Vector3(x,y,z)),Color(color)])

func bake(parent):
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = cube
	mm.instance_count = parts.size()
	for i in parts.size():
		mm.set_instance_transform(i,parts[i][0])
		mm.set_instance_color(i,parts[i][1])
	var model = MultiMeshInstance3D.new()
	model.multimesh = mm
	parent.add_child(model)
	parts.clear()
	return model

func sign3d(parent,words,x,y,z,size,color):
	var l = Label3D.new()
	l.text = words
	l.font_size = 64
	l.pixel_size = size/64.0
	l.modulate = Color(color)
	l.outline_size = 0
	l.position = Vector3(x,y,z)
	parent.add_child(l)

func vehicle(color,cop=false):
	var car = Node3D.new()
	add_child(car)
	block(0,0.019,0,1.93,0.01,4.21,"262738")
	block(0,0.62,0,1.98,0.64,4.4,color)
	block(0,0.96,0,1.94,0.15,4.32,color)
	block(0,1.26,0.04,1.78,0.53,2.48,"243043")
	block(0,1.54,0.04,1.87,0.12,2.57,color)
	for s in [-1,1]:
		for t in [-1,1]:
			block(s*0.88,1.26,t*1.16+0.04,0.09,0.55,0.14,color)
			for hub in [false,true]:
				var wheel = MeshInstance3D.new()
				var disk = CylinderMesh.new()
				disk.top_radius = 0.21 if hub else 0.36
				disk.bottom_radius = disk.top_radius
				disk.height = 0.28 if hub else 0.25
				disk.radial_segments = 16
				var rubber = StandardMaterial3D.new()
				rubber.albedo_color = Color("9aabbb" if hub else "151724")
				disk.material = rubber
				wheel.mesh = disk
				wheel.rotation.z = PI/2
				wheel.position = Vector3(s*0.955,0.36,1.41*t)
				car.add_child(wheel)
		block(s*0.9,1.26,0,0.07,0.51,0.12,DARK)
		block(s*1.04,1.09,-0.91,0.26,0.15,0.21,color)
		block(s*0.99,0.76,0,0.036,0.19 if cop else 0.06,4.32,"1863d9" if cop else DARK)
		block(0,0.42,s*2.22,2.02,0.18,0.13,DARK)
		block(0,0.48,s*2.29,1.92,0.04,0.02,"abb1be")
		block(s*0.71,0.77,2.22,0.52,0.23,0.06,"ff2027")
		block(s*0.52,0.77,2.26,0.1,0.22,0.02,"ffa731")
		block(s*0.7,0.79,-2.21,0.53,0.22,0.05,"fff9b1")
		if cop:
			var light = MeshInstance3D.new()
			light.mesh = BoxMesh.new()
			light.scale = Vector3(0.61,0.24,0.34)
			light.position = Vector3(s*0.33,1.76,0)
			var mat = StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			light.material_override = mat
			lamps.append(mat)
			car.add_child(light)
			var flare = Sprite3D.new()
			var bloom = GradientTexture2D.new()
			bloom.fill = GradientTexture2D.FILL_RADIAL
			bloom.fill_from = Vector2(0.5,0.5)
			bloom.fill_to = Vector2(1,0.5)
			bloom.gradient = Gradient.new()
			bloom.gradient.offsets = PackedFloat32Array([0.0,0.16,0.42,1.0])
			var tint = Color("ff1e30" if s<0 else "157aff")
			bloom.gradient.colors = PackedColorArray([Color.WHITE,tint,Color(tint,0.35),Color(tint,0)])
			flare.texture = bloom
			flare.pixel_size = 0.024
			flare.position = light.position+Vector3(0,0,-0.23)
			flare.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			car.add_child(flare)
			glow.append(flare)
	block(0,1.03,1.81,1.99,0.08,0.12,DARK)
	block(0,1.07,1.81,1.88,0.04,0.11,color)
	block(0,1.02,1.31,0.46,0.055,0.05,"ff3322")
	block(0,0.78,-2.22,0.84,0.24,0.05,DARK)
	block(0,0.73,2.23,0.69,0.17,0.04,WHITE)
	sign3d(car,"К 043 ВЯ 43",0,0.73,2.26,0.105,DARK)
	block(-0.63,0.27,2.21,0.14,0.12,0.24,"565461")
	if cop:
		block(0,0.98,-2.16,1.95,0.1,0.09,"1863d9")
	bake(car)
	return car

func city():
	var noise = FastNoiseLite.new()
	noise.frequency = 0.118
	noise.fractal_octaves = 4
	var texture_image = noise.get_seamless_image(256,256)
	texture_image.generate_mipmaps()
	var grain = ImageTexture.create_from_image(texture_image)
	road_frame.add_child(finale)
	finale.hide()
	road_frame.add_child(arrest)
	arrest.hide()
	road_frame.add_child(blast)
	blast.setup(self,grain)
	scene_event.make(self,grain)
	hero.veneer.set_shader_parameter("grain",grain)
	street.shader = preload("res://street.gdshader")
	street.set_shader_parameter("grain",grain)
	summer.greenery.set_shader_parameter("grain",grain)
	hero.inside.set_shader_parameter("grain",grain)
	for pane in hero.glass.get_children(): pane.material_override.set_shader_parameter("grain",grain)
	get_world_3d().environment.sky.sky_material.set_shader_parameter("clouds",grain)
	var asphalt = ShaderMaterial.new()
	asphalt.shader = preload("res://road.gdshader")
	asphalt.set_shader_parameter("grain",grain)
	# A moveable grass base keeps the ground under every combination of turns.
	route.setup(self)
	block(0,-0.15,0,1200,0.18,1200,"527634")
	bake(ground)
	add_child(ground)
	var opening = route.mounts[0]
	block(0,-0.18,204,13.04,0.29,408,"41434f")
	bake(opening)
	route.ribbon(opening,asphalt,0,-408,0)
	route.ribbon(opening,asphalt,0,0,route.street_end(0))
	for i in range(-8,15):
		build_block(i if i>=-2 else 69-i,i*48.0,0)
	for branch in [-1,1]:
		for k in range(1,route.mounts.size()):
			var begin = route.street_start(k)
			while begin<route.street_end(k):
				var end = minf(begin+240,route.street_end(k))
				route.ribbon(route.mounts[k],asphalt,branch,begin,end)
				begin = end
		for km in range(1,GOAL/1000): marker(branch,km)
		finish_line(branch)
	stream_blocks()

func marker(branch,km):
	var post = Node3D.new()
	route.mounts[route.leg(km*1000)].add_child(post)
	post.transform = route.local_frame(km*1000,branch)
	block(-10.43,1.64,0,0.17,3.28,0.17,"656e74")
	block(-10.43,3.28,0,5.1,1.96,0.16,"f1f3ea")
	block(-10.43,3.28,0.09,4.98,1.84,0.05,"146450")
	sign3d(post,"ПТУ № 43",-10.43,3.69,0.13,0.53,WHITE)
	sign3d(post,"%d КМ" % (GOAL/1000-km),-10.43,2.92,0.13,0.72,WHITE)
	bake(post)

func stream_blocks():
	# Stream both exits in advance. Keep the approach visible in the mirrors.
	var index = floori(distance/48.0)
	if index==current_block: return
	current_block = index
	var keep = {}
	for k in range(1,route.mounts.size()):
		var begin = route.street_start(k)
		var end = route.street_end(k)
		if end<distance-350 or begin>distance+420: continue
		var first = maxi(0,floori((distance-320-begin)/48))
		var last = mini(roundi((end-begin)/48),ceili((distance+420-begin)/48))
		for j in range(first,last):
			var center = begin+24+j*48
			if center>=GOAL: continue
			for branch in [-1,1]:
				if k<=route.choices.size() and branch!=route.choices[k-1] and j>=7: continue
				var key = Vector3i(k,j,branch)
				keep[key] = true
				if loaded_blocks.has(key): continue
				var i = roundi(center/48.0)
				rng.seed = 23000+3*i+branch
				summer.seedling.seed = 55000+3*i+branch
				loaded_blocks[key] = build_block(i+(3 if branch>0 else 0),center,branch)
	for key in loaded_blocks.keys():
		if not keep.has(key):
			loaded_blocks[key].queue_free()
			loaded_blocks.erase(key)
	var passed = route.choices.size()
	if passed>0 and distance>route.street_start(passed)+320:
		route.mounts[passed-1].hide()

func build_block(i,center,branch):
	var section = Node3D.new()
	route.mounts[route.leg(center)].add_child(section)
	section.transform = route.local_frame(center,branch)
	var local = section.transform.affine_inverse()
	var district = 0 if branch==0 else (1 if branch<0 else 2)
	if center>=2000:
		var zones = [0,3,2,1,0,2,3,0,1,2,0,3,1,0,2,3]
		district = zones[(floori((center-2000)/510)+(5 if branch>0 else 0))%zones.size()]
	for s in [-1,1]:
		for k in 24:
			var tr = local*route.local_frame(center+23-k*2,branch)
			parts.append([tr.translated_local(Vector3(s*6.26,0.01,0)).scaled_local(Vector3(0.11,0.015,2.13)),Color(WHITE)])
			if k%4<2:
				parts.append([tr.translated_local(Vector3(s*2,0.011,0)).scaled_local(Vector3(0.13,0.015,2.08)),Color("ddd9cf")])
			var paint_color = "df6239" if k%2 else "fff1cf"
			parts.append([tr.translated_local(Vector3(s*(VERGE-0.09),0.105,0)).scaled_local(Vector3(0.18,0.015,2.13)),Color(paint_color)])
			var height = 0.19
			parts.append([tr.translated_local(Vector3(s*6.66,height*0.5-0.05,0)).scaled_local(Vector3(0.32,height,2.15)),Color("a7a69d")])
			parts.append([tr.translated_local(Vector3(s*7.9,0.018,0)).scaled_local(Vector3(2.17,0.16,2.15)),Color("978f82")])
		for k in [-12,12]:
			block(10.62*s,4,k,0.116,8,0.116,"485064")
			block(8.64*s,8.02,k,4.08,0.084,0.084,"495262",s*.146)
			block(6.27*s,8.31,k,1.24,0.158,0.43,"343d44")
			block(10.62*s,7.4,k,0.022,0.022,24,DARK)
			block(6.27*s,8.227,k,1.05,.043,.346,"fff0c4")
			block(10.62*s,.73,k,.201,1.46,.201,"c4c0af")
			block(10.62*s,.29,k,.219,.58,.219,"343838")
			summer.tree(self,10.48*s,k+4,rng.randf_range(5.25,7.5))
		summer.garden(self,s*13.15,-19)
		if (i+s)%3!=0:
			summer.tree(self,s*11.54,3,5.65)
	for s in [-1,1]:
		if (i+2*s)%7==0 or (district==3 and (i+s)%4!=0):
			for j in 8:
				summer.tree(self,44*s,j*6-21,summer.seedling.randf_range(7.5,12))
			for k in range(-2,3):
				summer.tree(self,18*s,k*8,rng.randf_range(5.0,8.6))
				summer.tree(self,30*s,k*8+3,rng.randf_range(6.5,10.3))
			continue
		if district==1 and (i+s)%3==0:
			block(22*s,3.4,0,14,6.8,36,"9c5946")
			block(22*s,6.82,0,14.4,0.36,36.4,"505a65")
			for k in range(-3,4):
				block(14.98*s,2.1,4.8*k,0.12,4.2,3.9,"394456")
				block(14.94*s,5.14,4.8*k,0.16,1.12,3.9,"ffce89")
			for k in 7:
				block(25*s,2.5+5*k,5,2.55,5,2.55,"ac4f3d" if k%2==0 else "e5dfd5")
			block(12*s,2.25,8,0.18,4.5,0.18,DARK)
			block(12*s,4,8,5.1,1.5,0.2,"354e71")
			sign3d(section,"ЗАВОД",12*s,4,8.15,0.85,WHITE)
			continue
		var floors = rng.randi_range(3,6) if district==0 or (district==1 and i<36) else 2
		if district==2: floors = 2 if i%2 else 1
		var h = floors*3
		var wall = ["bd8270","c9b9a7","a19694","d1ae8d","939da9"][rng.randi_range(0,4)]
		block(s*21,h/2,0,12,h,37,wall)
		block(s*21,h,0,12.5,0.5,37.5,"545d66")
		block(s*21,h+0.5,5,2,1.5,2,"8b7373")
		block(s*21,h-.35,0,12.25,.17,37.28,"ad9e8c")
		block(s*21,.36,0,12.14,.72,37.1,"625f5a")
		for end in [-1,1]:
			block(s*14.79,h/2,end*18.13,.142,h,.14,"645f57")
			block(s*18,h+.62,end*11.6,1.5,1.29,.94,"988478")
			block(s*18,h+1.3,end*11.6,1.71,.13,1.09,"514d4a")
			block(s*14.62,1.28,end*9.75,.41,2.46,2.34,"45423f")
			block(s*14.37,1.19,end*9.75,.11,2.28,1.53,"263b3b")
			block(s*13.9,2.57,end*9.75,2.34,.182,3.53,"726d65")
			for step in 3:
				block(s*(14.22-step*.34),.18-step*.052,end*9.75,.48,.32-step*.088,2.82,"938e82")
		for f in floors:
			var y = f*3+1.65
			block(s*14.96,y-1.42,0,0.12,0.12,37,"7d777b")
			for k in range(-5,6):
				var c = "93b5cc" if rng.randf()<0.38 else "435867"
				block(s*14.92,y,k*3.25,0.18,1.55,1.64,c)
				block(s*14.81,y,k*3.25,0.06,1.55,0.056,"babbb1")
				block(s*14.82,y-.81,k*3.25,.38,.084,1.86,"b9b9b0")
				if k%4==0 and f>0:
					block(s*14.35,y-0.6,k*3.25,1.45,0.79,2.7,["637674","948980","657684"][abs(i+k)%3])
					block(s*14.35,y-0.08,k*3.25,1.5,0.084,2.8,"c1c0b9")
					block(s*14.35,y-1.085,k*3.25,1.59,.138,2.89,"655e57")
					for j in [-1,0,1]:
						block(s*13.604,y-.63,k*3.25+j*.795,.067,.83,.054,"cec9b9")
			for k in 4:
				block(s*(16.5+3*k),y,18.55,1.6,1.52,0.16,"9bbbd0" if rng.randf()<0.32 else "435867")
		if (i+s)%3==0:
			block(14.5*s,1.8,9,5,3.6,12,"4a535e")
			block(14.5*s,3.5,9,5.3,0.21,12.3,"6e3940")
			for w in [-1,0,1]:
				block((14.5+w*1.43)*s,1.24,15.074,1.34,2.04,.081,"293746")
				block((14.5+w*1.43)*s,1.85,15.116,1.29,.51,.023,"607582")
				block((14.5+w*1.43)*s,.98,15.117,1.29,1.09,.022,"37434c")
			for w in 6:
				block(11.94*s,1.39,4.2+w*1.88,.085,1.64,1.75,"324152")
			block(14.5*s,2.39,15.42,5.43,.13,1.06,"9b4533")
			block(14.5*s,2.85,15.1,5,1,0.2,"942f37")
			sign3d(section,["ПРОДУКТЫ","ШИНЫ","ПОЧТА","АПТЕКА"][i%4],14.5*s,2.85,15.23,0.68,"fff9e0")
	if i%6==1 and center<2000:
		block(12.6,2,18,0.15,4,0.15,DARK)
		block(12.6,4,18,4.3,1.5,0.18,"245898")
		sign3d(section,"КИРОВ",12.6,4,18.12,0.78,WHITE)
	summer.finish(section)
	bake(section).material_override = street
	return section

func finish_line(branch):
	var yard = preload("res://yard.gd").new()
	route.mounts[-1].add_child(yard)
	yard.transform = route.local_frame(GOAL,branch)
	yard.build(self)
	finale.yards[branch] = yard

func try_finale():
	start()
	for branch in [-1,1,-1,1]: route.choose(branch)
	way = 1
	distance = GOAL
	hero.position.z = -distance
	stream_blocks()
	position_cameras()
	update_distance()
	finale.begin(self)

func obstacles():
	rng.seed = 214
	var pos = 85.0
	var next_row = 2050.0
	while pos<GOAL-30:
		if pos>525 and pos<824: pos = 824.0
		# Keep a clear interval between each new zebra and the nearest row.
		var extended = pos>=2000
		var lane = rng.randi_range(-1,1)
		var moving = rng.randf()<0.45 and (pos<300 or pos>860)
		var double_row = not moving and pos>450 and rng.randf()<0.55
		if extended:
			moving = rng.randf()<0.5
			double_row = not moving and rng.randf()<0.43
		var clear = true
		for entry in route.entries:
			if absf(pos-entry)<135: clear = false
			if absf(pos-entry)<245: moving = false
		for j in ((2 if double_row else 1) if clear else 0):
			var obj
			var velocity = 0.0
			if moving:
				obj = vehicle(["347d87","9e3644","e1e2d9","5983be"][rng.randi_range(0,3)])
				velocity = rng.randf_range(7,14)
			else:
				obj = Node3D.new()
				add_child(obj)
				block(0,0.54,0,3.35,0.9,0.58,"d53d17")
				for k in range(-2,3):
					block(0.61*k,0.54,0.3,0.27,0.9,0.05,WHITE,0.39)
				for s in [-1,1]:
					block(s*1.35,0.14,0,0.47,0.28,1,DARK)
					block(s*1.35,1.14,0,0.23,0.32,0.24,"ffbf16")
				bake(obj)
			var anchor = Node3D.new()
			add_child(anchor)
			obj.reparent(anchor,false)
			# A moving car enters 260 m ahead, reaching its row at racing speed.
			var station = pos-260*velocity/(38-velocity) if pos>860 else pos
			obj.position = Vector3(lane*4,0,-station)
			anchor.transform = route.carrier(station,0)
			traffic.append(Obstacle.new(obj,velocity))
			lane = (lane+2)%3-1
		if extended:
			next_row += 200
			pos = next_row+rng.randf_range(-22,22)
		else:
			pos += rng.randf_range(53,85)
			if pos>=1970: pos = next_row

func box(parent,x,y,w,h,color):
	var r = ColorRect.new()
	r.position = Vector2(x,y)
	r.size = Vector2(w,h)
	r.color = Color(color)
	parent.add_child(r)
	return r

func label(parent,x,y,w,h,sz,words="",color="ffffff"):
	var l = Label.new()
	l.position = Vector2(x,y)
	l.size = Vector2(w,h)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.text = words
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",Color(color))
	l.add_theme_color_override("font_outline_color",Color("10182985"))
	l.add_theme_constant_override("outline_size",4)
	parent.add_child(l)
	return l

var condensed = FontVariation.new()
var headline = FontVariation.new()
var campaign = Control.new()
var speed_ticks = []
var start_plate
var gear

func typeface(node,face):
	node.add_theme_font_override("font",face)
	node.add_theme_constant_override("outline_size",0)
	return node

func slant(parent,x,y,w,h,offset,color):
	# A sheared rectangle stays on the regular canvas quad path in WebGL.
	var pivot = Node2D.new()
	pivot.transform = Transform2D(Vector2.RIGHT,Vector2(-float(offset)/h,1),Vector2(x+offset,y))
	parent.add_child(pivot)
	return box(pivot,0,0,w,h,color)


func shade(parent,in_menu):
	var overlay = box(parent,0,0,1280,720,"ffffff")
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.material = ShaderMaterial.new()
	overlay.material.shader = preload("res://shade.gdshader")
	overlay.material.set_shader_parameter("menu",in_menu)

func menu_design():
	for face in [headline,condensed]:
		face.base_font = preload("res://Oswald.ttf")
		face.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"):700 if face==headline else 540}
	headline.variation_transform = Transform2D(Vector2(1,.17),Vector2.DOWN,Vector2.ZERO)
	shade(menu,true)
	menu.add_child(campaign)
	for i in 3: slant(menu,54+i*10,44,6,16,6,[GOLD,"ff8832","ea4937"][i])
	typeface(label(menu,101,32,390,36,19,"КИРОВСКАЯ  ОБЛАСТЬ     /     43","ede8d9"),condensed)
	typeface(label(campaign,57,60,220,105,69,"ДО","f9f6ec"),headline)
	for i in 3: slant(campaign,161+i*14,96,9,38,7,["ffb124","ff8333","f45236"][i])
	title = typeface(label(menu,56,136,522,115,101,"ПТУ",GOLD),headline)
	title.add_theme_constant_override("line_spacing",-15)
	subtitle = label(menu,56,253,540,62,20,"До ворот училища %d км. Оторвись от патруля." % (GOAL/1000),"eeeade")
	start_plate = slant(menu,54,330,435,67,13,GOLD)
	action = typeface(label(menu,74,330,408,66,27,"НАЧАТЬ ПОГОНЮ","10181d"),headline)
	typeface(label(menu,364,333,104,61,17,"ПРОБЕЛ","352801"),condensed)
	for j in 2:
		slant(menu,451+j*9,357,4,7,-7,"302800")
		slant(menu,444+j*9,364,4,7,7,"302800")
	for i in 2:
		var x = 56+196*i
		slant(campaign,x,421,30,27,5,"ffffff24")
		typeface(label(campaign,x+10,416,30,35,18,"F" if i else "X",GOLD),headline)
	preview_link = label(menu,55,411,191,46,16,"         Сцена в салоне","eceff0")
	fault_link = label(menu,251,411,263,46,16,"         Поломка магнитолы","eceff0")
	box(menu,56,471,434,1,"d9e7e345")
	label(menu,55,479,514,61,16,"W / S  Газ и тормоз     A / D  Руль     ПКМ  Обзор     Esc  Пауза\n← →  Треки      ↑ ↓  Громкость      B  Музыка","c9d2d7")
	box(menu,56,547,434,1,"d9e7e345")
	typeface(label(campaign,1017,603,202,52,32,"ВАЗ-2106","fff6dd"),headline).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	typeface(label(campaign,947,651,273,32,17,"1,6 Л    /    ЗАДНИЙ ПРИВОД","e1e4dc"),condensed).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	slant(campaign,1230,621,5,55,9,GOLD)
	slant(campaign,563,607,251,48,8,"0d141fe6")
	slant(campaign,566,607,5,48,8,GOLD)
	typeface(label(campaign,588,607,221,47,19,"P     ФИНАЛ  •  ДВОР ПТУ",GOLD),condensed)
	shade(hud,false)

func instruments():
	hud.add_child(stats)
	# Chequered flag and route progress.
	for i in 6:
		for j in 4:
			if (i+j)%2==0: slant(stats,44+5*i-1.1*j,44+5*j,5,5,1.1,"f5efdd")
	remaining = typeface(label(stats,88,27,270,51,26),condensed)
	box(stats,36,82,280,4,"e1efef54")
	progress = box(stats,36,82,1,4,GOLD)
	slant(stats,39,103,10,7,2,"ff5f4e")
	slant(stats,51,103,10,7,2,"67c4ff")
	pursuit = typeface(label(stats,74,86,240,39,19,"","dce5e6"),condensed)
	gauge = typeface(label(hud,1018,462,149,110,77),headline)
	gauge.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	typeface(label(hud,1187,513,66,48,21,"КМ/Ч",GOLD),condensed)
	slant(hud,987,514,37,35,6,"0a101cd2")
	gear = typeface(label(hud,998,505,48,50,25,"",GOLD),headline)
	for i in 24:
		speed_ticks.append(slant(hud,982+i*10.8,568,8,8,2,"ffffff52"))
	typeface(label(hud,981,633,152,36,18,"ПРОЧНОСТЬ","eef2ee"),condensed)
	hp_text = typeface(label(hud,1126,633,108,36,19),condensed)
	hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box(hud,982,673,252,6,"e1efef54")
	damage_trail = box(hud,982,673,252,6,"ff6748")
	health_bar = box(hud,982,673,252,6,"59e5ab")
	for i in range(1,10):
		box(hud,981+i*25.2,673,2,6,"10192a")
	loss_text = typeface(label(hud,963,586,274,40,22,"","ff9160"),condensed)
	loss_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func update_speed():
	var kmh = roundi(speed*3.6)
	gauge.text = str(kmh)
	var shift = clampi(1+floori(speed/10.0),1,5)
	gear.text = "%d" % shift
	var rpm = roundi(24*(.11+speed*.013+fmod(speed,10)*.018))
	for i in speed_ticks.size():
		speed_ticks[i].color = Color(("fd6939" if i>=20 else GOLD) if i<rpm else "fcffff53")

func interface():
	add_child(ui)
	var grade = box(ui,0,0,1280,720,"ffffff")
	grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grade.material = ShaderMaterial.new()
	grade.material.shader = preload("res://grade.gdshader")
	ui.add_child(menu)
	ui.add_child(hud)
	ui.add_child(intro)
	box(intro,0,0,1280,60,"090c14")
	box(intro,0,630,1280,90,"090c14")
	label(intro,42,0,630,60,17,"КИРОВСКАЯ ОБЛАСТЬ    /    43",GOLD)
	label(intro,958,0,300,60,16,"ПРОБЕЛ    /    ПРОПУСТИТЬ")
	intro.hide()
	hud.add_child(pointer_hints)
	menu_design()
	preferences()
	if OS.has_feature("web"):
		label(menu,54,666,500,35,15,"R   Заново      M   Звук      ЛКМ / касание   Автогаз","afbacc")
		box(hud,1180,33,56,46,"0b101654")
		label(hud,1180,33,56,46,22,"II").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box(pointer_hints,552,573,176,83,"201d258e")
		label(pointer_hints,552,573,176,83,22,"ТОРМОЗ","ff926c").horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		for x in [46,1114]:
			box(pointer_hints,x,415,120,88,"0b101658")
			label(pointer_hints,x,415,120,88,50,"<" if x==46 else ">",GOLD).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		label(menu,54,666,460,35,16,"R    Заново          M    Звук          Q    Выход","afbacc")
	hud.add_child(turn_panel)
	turn_panel.position = Vector2(411,32)
	box(turn_panel,0,0,458,53,"0d182bf2")
	box(turn_panel,0,0,5,53,GOLD)
	turn_title = label(turn_panel,8,0,442,53,19)
	turn_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_panel.hide()
	hud.add_child(verge_panel)
	verge_panel.position = Vector2(427,32)
	box(verge_panel,0,0,426,65,"10192af1")
	verge_prompt = label(verge_panel,0,0,426,57,22,"","ffcb67")
	verge_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box(verge_panel,0,58,426,7,"394256")
	verge_fill = box(verge_panel,0,58,1,7,"ff6538")
	verge_panel.hide()
	instruments()
	warning = box(hud,0,0,1280,720,"ff441100")
	hud.hide()

func sound(kind):
	var wav = AudioStreamWAV.new()
	var bytes = PackedByteArray()
	var n = [22050,22050,8000,39690][kind]
	var rumble = 0.0
	for i in n:
		var t = i/22050.0
		var sample = 0.0
		match kind:
			0: sample = 0.45*sin(TAU*48*t)+0.21*sin(TAU*96*t)+0.12*sin(TAU*145*t)+randf_range(-0.06,0.06)
			1: sample = 0.55*sin(TAU*790*t+210*sin(TAU*t))
			2: sample = randf_range(-1,1)*exp(-11*t)
			3:
				var noise = randf_range(-1,1)
				rumble = lerpf(rumble,noise,0.085)
				var thump = sin(TAU*(39*t+3.4*(1-exp(-26*t))))
				sample = tanh(noise*exp(-16*t)+1.2*thump*exp(-5*t)+4.2*rumble*exp(-2.6*t))
		bytes.append(int(125*sample)&255)
	wav.data = bytes
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	if kind<2:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = n
	var p = AudioStreamPlayer.new()
	p.stream = wav
	add_child(p)
	return p

func _ready():
	if OS.has_feature("web"):
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		Input.emulate_mouse_from_touch = true
	rng.seed = 43
	paint.vertex_color_use_as_albedo = true
	cube.material = paint
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky = ShaderMaterial.new()
	sky.shader = preload("res://sun.gdshader")
	env.sky.sky_material = sky
	env.fog_sky_affect = 0.11
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c5dcf4")
	env.ambient_light_energy = 0.56
	env.fog_enabled = true
	env.fog_light_color = Color("c8d6df")
	env.fog_density = 0.00365
	var world = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32,108,0)
	sun.light_color = Color("ffdfa9")
	sun.light_energy = 0.8
	sun.shadow_enabled = true
	if OS.has_feature("web"):
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 65
	add_child(sun)
	add_child(road_frame)
	road_frame.add_child(camera)
	camera.fov = 64
	camera.far = 190 if OS.has_feature("web") else 260
	hero = preload("res://six.gd").new()
	road_frame.add_child(hero)
	hero.add_child(mirrors)
	summer.reflection(hero)
	camera.near = 0.024
	patrol = vehicle("e2e8ff",true)
	add_child(patrol_frame)
	patrol.reparent(patrol_frame,false)
	city()
	obstacles()
	add_child(crowd)
	crowd.setup(self)
	planters.setup(self)
	interface()
	radio.setup(self)
	fault.setup(self)
	intro_line.stream = preload("res://intro.wav")
	intro_line.volume_db = -3
	add_child(intro_line)
	engine = sound(0)
	siren = sound(1)
	crash = sound(2)
	position_cameras()

func position_cameras():
	road_frame.transform = route.carrier(distance,way)
	var chase = distance-4.6-gap
	var follow_way = way
	if junction.active:
		road_frame.transform = junction.pose(distance)
		follow_way = int(signf(junction.pos.x))
	patrol_frame.transform = route.carrier(chase,follow_way)
	var car_center = road_frame.transform*hero.position
	ground.position = Vector3(snappedf(car_center.x,200),0,snappedf(car_center.z,200))
	var bend = route.heading(distance+6,way)-route.heading(distance-6,way)
	var hand_turn = clampf(side+bend*12,-7,7)
	if junction.active: hand_turn = junction.wheel*7
	var x = hero.position.x
	hero.glass.show()
	hero.driver.visible = state=="start"
	if state=="start":
		camera.fov = 37
		camera.position = Vector3(3.36,1.32,-5.69)
		camera.look_at(Vector3(0,0.77,-0.36))
		camera.rotate_y(0.182)
	else:
		camera.fov = 74
		camera.position = hero.position + hero.basis*Vector3(-0.355,1.242+impact*randf_range(-0.037,0.037),0.123)
		camera.rotation = Vector3(-0.125-gaze.y+pitch*0.8,-exit_yaw-gaze.x-side*0.006,roll*0.76-side*0.003)
	hero.animate(elapsed,speed,hand_turn,impact,gaze.x>0.67)
	mirrors.follow()
	patrol.position = Vector3(clampf(x*0.66,-5.1,5.1),0,4.6+gap-distance)

func launch():
	if state!="start":
		start()
		return
	film_time = 0
	menu.hide()
	state = "intro"
	intro.show()
	engine.volume_db = -17
	engine.pitch_scale = 1.54
	engine.play()
	play_scene(0)

func play_scene(dt):
	var previous = film_time
	film_time += dt
	const VOICE_AT = 3.68
	const CUT = 7.55
	if film_time>=CUT:
		start()
		return
	# The approach is on the straight section before the race's zero marker.
	distance = (film_time-CUT)*14
	speed = 14
	gap = 24+34*(1-smoothstep(1.7,6.6,film_time))
	hero.position.z = -distance
	position_cameras()
	var t = film_time
	var origin = hero.position
	patrol.visible = t>=2.04
	patrol.position.x = 2.9*(1-smoothstep(2.0,4.27,t))
	if previous<2.04 and t>=2.04: siren.play()
	siren.volume_db = lerpf(-36,-21,smoothstep(2.04,3.55,t))-6*smoothstep(3.55,4.0,t)
	if previous<VOICE_AT and t>=VOICE_AT: intro_line.play()
	hero.animate(t,speed,0,0,false)
	hero.driver.show()
	hero.glass.visible = t<3.64
	camera.near = 0.35 if t<2.04 else 0.024
	if t<2.04:
		var f = smoothstep(0,2.04,t)
		camera.fov = 43
		camera.position = origin+Vector3(3.55-f*1.41,1.29+0.38*f,-5.43+0.75*f)
		camera.look_at(origin+Vector3(0,0.83,-0.05))
	elif t<3.64:
		hero.driver.hide()
		camera.fov = lerpf(28,15.2,smoothstep(2.04,3.64,t))
		camera.position = origin+Vector3(-0.355,1.242,0.123)
		camera.look_at(origin+Vector3(-0.02,1.328,-0.403))
	else:
		var f = smoothstep(3.64,CUT,t)
		camera.fov = 56
		camera.position = origin+Vector3(-0.095+0.193*f,1.155+0.032*f,-0.833)
		camera.look_at(origin+Vector3(-0.085+0.225*f,1.06,0.04))
		hero.driver_head.rotation.y = -0.53*(smoothstep(3.91,4.44,t)-smoothstep(6.09,6.92,t))
		hero.head.rotation.y = 0.24+0.78*(smoothstep(3.65,4.51,t)-smoothstep(6.61,7.44,t))
		hero.head.rotation.x += 0.074*sin(t*8)
		var frame = clampi(int(intro_line.get_playback_position()*20),0,INTRO_LIPS.size()-1)
		hero.speak(INTRO_LIPS[frame]*0.01 if intro_line.playing else 0)

func try_fault():
	pointer_mode = true
	start()
	fault.next_time = 1.0

func start():
	finale.reset()
	arrest.reset()
	scene_event.stop(self)
	scene_event.schedule()
	campaign.hide()
	title.position = Vector2(56,74)
	title.size = Vector2(506,165)
	title.add_theme_font_size_override("font_size",64)
	preview_link.hide()
	fault_link.hide()
	camera.near = 0.024
	intro_line.stop()
	patrol.show()
	engine.volume_db = -13
	siren.volume_db = -21
	blast.reset(hero)
	verge_panel.hide()
	intro.hide()
	hero.driver_head.rotation.y = 0
	way = 0
	route.reset()
	current_block = -1
	junction.entry = -INF
	junction.active = false
	junction.blocked = false
	exit_yaw = 0.0
	roll = 0
	pitch = 0
	turn_panel.hide()
	distance = 0
	stream_blocks()
	update_distance()
	elapsed = 0
	fault.reset()
	side = 0
	speed = 14
	gap = 24
	impact = 0
	hits = 0
	hero.position = Vector3.ZERO
	hero.rotation = Vector3.ZERO
	crash.stop()
	hp = 100
	shown_hp = 100
	shove = 0
	loss_time = 0
	warning.color.a = 0
	hero.damage.reset()
	crowd.reset(self)
	planters.last_hit = -1
	update_health(0)
	for item in traffic:
		item.reset()
		item.model.get_parent().transform = route.carrier(-item.spawn.z,0)
	set_mode("race")
	radio.start()

func set_mode(mode):
	dragging = false
	gaze = Vector2.ZERO
	pointer_steer = 0
	pointer_brake = false
	state = mode
	if mode in ["pause","race"]:
		fault.pause_audio(mode=="pause")
	elif mode!="fatal" and fault.phase!=fault.IDLE:
		fault.reset()
	if mode in ["race","pause"]: radio.sync()
	else: radio.stop()
	if scene_event.active:
		if mode in ["pause","race"]:
			scene_event.voice.stream_paused = mode=="pause"
		else:
			scene_event.stop(self)
	crowd.pause_audio(mode in ["pause","fatal","lost"])
	menu.visible = state!="race"
	hud.visible = not menu.visible
	if state=="race":
		position_cameras()
		if scene_event.active: scene_event.step(self,0)
		engine.play()
		siren.play()
		return
	engine.stop()
	siren.stop()
	title.text = {"fatal":"ЛЫСЫЙ\nПОГИБ","outside":"ВЫЛЕТ С\nДОРОГИ","blocked":"УДАР В\nБЛОКПОСТ","broken":"МАШИНА\nРАЗБИТА","lost":"ПАТРУЛЬ\nДОГНАЛ","win":"УШЛИ ОТ\nПОГОНИ","pause":"ПАУЗА"}[mode]
	subtitle.text = "Пройдено %d м   •   Время %.1f с\nСтолкновений %d   •   Прочность %d HP" % [distance,elapsed,hits,hp]
	if mode=="fatal": subtitle.text = "Пройдено %d м   •   Время %.1f с\nКороткое замыкание в магнитоле." % [distance,elapsed]
	if mode=="outside": subtitle.text = "Пройдено %d м   •   Прочность 0 HP\nДержись внутри красно-белых линий." % distance
	action.text = "ПРОДОЛЖИТЬ" if mode=="pause" else "ЕЩЁ РАЗ"

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state=="battle" and not finale.paused: finale.pause_game()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == "race":
		set_mode("pause")

func _input(e):
	if finale.active and not (e is InputEventKey and e.physical_keycode in [KEY_R,KEY_M,KEY_UP,KEY_DOWN]):
		finale.control(e)
		return
	if state=="arrest":
		if (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_SPACE) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT):
			arrest.finish()
			return
		if not (e is InputEventKey and e.physical_keycode in [KEY_R,KEY_M]): return
	if scene_event.active and scene_event.preview:
		if (e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_SPACE) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT):
			scene_event.stop(self)
			return
		if e is InputEventKey and e.physical_keycode==KEY_ESCAPE:
			if e.pressed: scene_event.stop(self)
			return
		if not (e is InputEventKey and e.physical_keycode in [KEY_ESCAPE,KEY_M,KEY_R]): return
	if state in ["explosion","short_circuit"] and not (e is InputEventKey and e.physical_keycode in [KEY_R,KEY_M]): return
	if state=="race" and fault.phase in [fault.REPAIR,fault.FIXED]:
		if e is InputEventKey and e.physical_keycode in [KEY_SPACE,KEY_LEFT,KEY_RIGHT,KEY_B]:
			if e.physical_keycode==KEY_SPACE and e.pressed and not e.echo: fault.strike()
			return
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and fault.PANEL.has_point(e.position):
			if e.pressed: fault.strike()
			else:
				pointer_steer = 0
				pointer_brake = false
			return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_RIGHT:
		dragging = state=="race" and e.pressed
		return
	if dragging and e is InputEventMouseMotion:
		gaze += e.relative*0.006*sensitivity
		gaze = gaze.clamp(Vector2(-1.67,-0.55),Vector2(1.95,0.83))
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if state=="race" and e.pressed and radio.RECT.has_point(e.position):
			radio.click(e.position)
			return
		pointer_steer = 0
		pointer_brake = false
		if not e.pressed: return
		if state=="intro":
			start()
		elif state != "race":
			if state=="start" and Rect2(560,605,259,55).has_point(e.position):
				try_finale()
			elif state=="start" and preview_link.get_rect().has_point(e.position):
				scene_event.begin(self,true)
			elif state=="start" and fault_link.get_rect().has_point(e.position):
				try_fault()
			elif Rect2(54,330,448,67).has_point(e.position):
				pointer_mode = true
				if state == "pause": set_mode("race")
				else: launch()
		elif OS.has_feature("web") and e.position.x > 1120 and e.position.y < 130:
			set_mode("pause")
		else:
			pointer_mode = true
			pointer_brake = OS.has_feature("web") and BRAKE_PAD.has_point(e.position)
			if not pointer_brake: pointer_steer = -1 if e.position.x < 640 else 1
		return
	if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_UP,KEY_DOWN]:
		get_viewport().set_input_as_handled()
		var now = Time.get_ticks_msec()
		if e.echo and now-last_volume_ms<100: return
		last_volume_ms = now
		music_slider.value += 0.05 if e.physical_keycode==KEY_UP else -0.05
		if state=="race": radio.show_volume()
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode in [KEY_SPACE,KEY_W,KEY_S]:
			pointer_mode = false
		match e.physical_keycode:
			KEY_LEFT,KEY_RIGHT:
				if state=="race": radio.change(-1 if e.physical_keycode==KEY_LEFT else 1)
			KEY_B:
				if state=="race": radio.toggle()
			KEY_SPACE:
				if state=="pause": set_mode("race")
				elif state!="race": launch()
			KEY_ESCAPE:
				if state=="race": set_mode("pause")
				elif state=="pause": set_mode("race")
			KEY_P:
				if state=="start": try_finale()
			KEY_F:
				if state=="start": try_fault()
			KEY_X:
				if state=="start": scene_event.begin(self,true)
			KEY_R: start()
			KEY_Q:
				if state!="race" and not OS.has_feature("web"): get_tree().quit()
			KEY_M:
				muted = not muted
				save_preferences()

func _physics_process(dt):
	var flash = int(Time.get_ticks_msec()/140)%2
	glow[0].visible = flash==1
	glow[1].visible = flash==0
	lamps[0].albedo_color = Color("ff122c" if flash else "602131")
	lamps[1].albedo_color = Color("132863" if flash else "098aff")
	if finale.active:
		finale.step(dt)
		return
	if scene_event.active and scene_event.preview:
		scene_event.step(self,dt)
		return
	if state=="start":
		var drift = sin(Time.get_ticks_msec()*.00033)
		camera.position = Vector3(3.36+.178*drift,1.32+.046*drift,-5.69+.126*drift)
		camera.look_at(Vector3(0,.77,-.36))
		camera.rotate_y(.182)
	if menu.visible:
		start_plate.color = Color("ffce66" if Rect2(54,330,448,67).has_point(menu.get_local_mouse_position()) else GOLD)
	if state=="arrest":
		arrest.step(dt)
		return
	if state=="short_circuit":
		fault.failure(dt)
		return
	if state=="explosion":
		blast.step(self,dt)
		return
	if state=="intro":
		play_scene(dt)
		return
	if state!="race": return
	if fault.eligible(): fault.begin()
	if fault.phase==fault.IDLE and not scene_event.active and scene_event.eligible(self):
		scene_event.begin(self)
	if not dragging: gaze = gaze.move_toward(Vector2.ZERO,dt*6.4)
	var gas = Input.is_physical_key_pressed(KEY_W)
	var brake = Input.is_physical_key_pressed(KEY_S)
	var steer = int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A))
	pointer_hints.visible = pointer_mode
	var auto_gas = pointer_mode and not (junction.active and pointer_steer!=0)
	advance(dt,gas or auto_gas,brake or pointer_brake,pointer_steer if pointer_steer else steer)

func update_health(dt):
	loss_time = maxf(0,loss_time-dt)
	shown_hp = move_toward(shown_hp,hp,dt*22)
	var tint = Color("59e5ab") if hp>55 else (Color(GOLD) if hp>25 else Color("ff5f52"))
	health_bar.size.x = 2.52*hp
	health_bar.color = tint
	damage_trail.size.x = 2.52*shown_hp
	hp_text.text = "%d HP" % hp
	hp_text.modulate = tint
	loss_text.visible = loss_time>0
	loss_text.modulate.a = minf(1,loss_time*3)
	loss_text.position.y = 586+loss_time*10

func collide(item: Obstacle, contact: Vector2):
	var strength = contact.y
	var amount = mini(hp,roundi(4+strength*(15 if item.car else 10)))
	take_damage(amount,contact.x)
	impact = 0.3+0.35*strength
	shove = -contact.x*(1.9+strength*3.1)
	speed *= 1.0-strength*(0.30 if item.car else 0.21)
	gap -= 3+7*strength
	crash.volume_db = -10+strength*9
	crash.pitch_scale = 0.8 if item.car else 1.15
	crash.play()

func take_damage(amount,direction):
	crowd.impact_voice()
	hp -= amount
	hits += 1
	hero.damage.hit(direction,amount,hp)
	recent_damage = amount + (recent_damage if loss_time>0.92 else 0)
	loss_text.text = "−%d HP" % recent_damage
	loss_time = 1.15

func advance(dt,gas,brake,steer):
	elapsed += dt
	impact = maxf(0,impact-dt)
	var condition = hp/100.0
	var top_speed = 33.0+6.0*condition
	var acceleration = 5.2+2.8*condition
	var previous_distance = distance
	var previous_side = side
	var speed_change = BRAKE_FORCE if brake else (acceleration if gas else 1.65)
	speed = move_toward(speed,top_speed if gas and not brake else 0,dt*speed_change)
	pitch = lerpf(pitch,-0.032 if brake and speed>0.5 else (0.008 if gas and speed<top_speed else 0.0),1-exp(-dt*6))
	if distance>=route.next_entry() and not junction.active:
		junction.enter(route,hero.position.x,distance,side,speed)
		hero.position.x = 0
		side = 0
	if junction.active:
		var reached_exit = junction.drive(dt,speed,steer)
		distance = junction.progress()
		if reached_exit:
			# Only crossing an exit determines the next street.
			way = int(signf(junction.pos.x))
			route.choose(way)
			hero.position.x = -way*junction.pos.y
			exit_yaw = junction.yaw-way*PI/2
			side = speed*sin(exit_yaw)
			junction.active = false
	else:
		var shoulder = smoothstep(ASPHALT-HALF_WIDTH,ASPHALT+0.5,absf(hero.position.x))
		var limit = 8.0-4.5*shoulder if steer*hero.position.x>0 else 8.0
		side = move_toward(side,steer*minf(limit,speed*0.6),dt*34)
		hero.position.x += (side+shove)*dt
		exit_yaw = move_toward(exit_yaw,0,dt*1.52)
		distance += speed*dt*cos(exit_yaw)
	stream_blocks()
	planters.constrain(self,previous_distance)
	var lateral = junction.lateral() if junction.active else absf(hero.position.x)
	var on_curb = smoothstep(ASPHALT-HALF_WIDTH,ASPHALT+HALF_WIDTH,lateral)
	hero.position.y = on_curb*(0.1+0.012*sin(distance*3.1))-0.159*smoothstep(VERGE-HALF_WIDTH,VERGE+HALF_WIDTH,lateral)
	hero.position.z = -distance
	var lateral_g = clampf((side-previous_side)/33.0/dt,-1,1)*0.45
	if junction.active: lateral_g = junction.load_factor
	roll = lerpf(roll,lateral_g*0.055,1-exp(-dt*6.8))
	hero.rotation.x = pitch
	hero.rotation.y = -exit_yaw
	shove = move_toward(shove,0,dt*14)
	hero.rotation.z = roll-shove*0.008+signf(hero.position.x)*0.065*sin(on_curb*PI)
	var patrol_speed = 30.0
	var turn = route.next_entry() if distance>route.next_entry()-45 else junction.entry
	if distance>turn-45 and distance<turn+Route.ARC+58:
		patrol_speed = minf(patrol_speed,Junction.PATROL_TURN_SPEED+maxf(0,distance-turn-Route.ARC)*0.23)
	gap = minf(36,gap+dt*(speed-patrol_speed)*0.36)
	for item in traffic:
		# Distant traffic waits outside the view instead of driving off the map.
		var ahead = -item.model.position.z-distance
		if ahead>260 or (ahead < -125 and not item.model.visible): continue
		item.step(dt,distance)
		var at = -item.model.position.z
		if at>=route.next_entry(): item.model.visible = false
		if item.model.visible: item.model.get_parent().transform = route.carrier(at,way)
		if not item.model.visible or junction.active: continue
		var contact = item.contact(hero.position,Vector2(side+shove,speed))
		if contact.y>0 and hp>0:
			collide(item,contact)
	position_cameras()
	crowd.step(self,dt)
	if scene_event.active: scene_event.step(self,dt)
	radio.tick(dt)
	update_health(dt)
	engine.pitch_scale = 0.85+speed*0.054
	engine.volume_db = -13
	siren.volume_db = -11-gap*0.44
	warning.color.a = impact*0.46
	update_speed()
	update_distance()
	pursuit.text = "ПАТРУЛЬ   %d м" % maxi(0,ceili(gap))
	pursuit.modulate = Color("ff6953" if gap<12 else "ffffff")
	junction_ui()
	verge_panel.visible = lateral>ASPHALT-HALF_WIDTH and not junction.active
	if verge_panel.visible:
		turn_panel.hide()
		verge_fill.size.x = 426*clampf((lateral-ASPHALT+HALF_WIDTH)/(VERGE-ASPHALT+2*HALF_WIDTH),0,1)
		verge_prompt.text = "<  A    ВЕРНИСЬ НА ДОРОГУ" if hero.position.x>0 else "ВЕРНИСЬ НА ДОРОГУ    D  >"
		if pointer_mode:
			verge_prompt.text = "<    РУЛИ ВЛЕВО" if hero.position.x>0 else "РУЛИ ВПРАВО    >"
	if junction.blocked:
		explode("blocked")
	elif hp<=0:
		explode("broken")
	elif lateral-HALF_WIDTH>=VERGE:
		explode("outside")
	elif gap<=0: arrest.begin(self)
	elif distance>=GOAL:
		distance = GOAL
		finale.begin(self)
	elif fault.phase in [fault.REPAIR,fault.FIXED]:
		fault.step(dt)

func update_distance():
	remaining.text = "ДО ПТУ    %d м" % maxi(0,ceili(GOAL-distance))
	progress.size.x = 280*clampf(distance/GOAL,0,1)

func explode(cause):
	if fault.phase!=fault.IDLE: fault.reset()
	scene_event.stop(self)
	radio.stop()
	state = "explosion"
	hud.hide()
	dragging = false
	pointer_steer = 0
	engine.stop()
	siren.stop()
	if cause=="blocked": crowd.impact_voice()
	if cause!="broken": hits += 1
	hp = 0
	speed = 0
	update_health(0)
	hero.damage.hit(-1,45,0)
	hero.damage.hit(1,45,0)
	crash.volume_db = -5
	crash.play()
	blast.begin(self,cause)

func slider_row(y,caption,v,lo,hi,step):
	label(menu,54,y,200,40,17,caption)
	var slider = HSlider.new()
	slider.position = Vector2(247,y+3)
	slider.size = Vector2(181,36)
	slider.min_value = lo
	slider.max_value = hi
	slider.step = step
	slider.value = v
	slider.focus_mode = Control.FOCUS_NONE
	for name in ["slider","grabber_area","grabber_area_highlight"]:
		var track = StyleBoxFlat.new()
		track.bg_color = Color("ffffff46" if name=="slider" else GOLD)
		track.content_margin_top = 2
		track.content_margin_bottom = 2
		slider.add_theme_stylebox_override(name,track)
	var thumb = GradientTexture2D.new()
	thumb.gradient = Gradient.new()
	thumb.gradient.colors = PackedColorArray([Color("ffedc8"),Color("ffba3a")])
	thumb.width = 6
	thumb.height = 15
	for icon in ["grabber","grabber_highlight"]: slider.add_theme_icon_override(icon,thumb)
	menu.add_child(slider)
	return slider

func preferences():
	settings.load("user://drive.cfg")
	volume = settings.get_value("audio","volume",0.72)
	muted = settings.get_value("audio","mute",false)
	sensitivity = settings.get_value("mouse","sensitivity",1.0)
	radio.volume = settings.get_value("audio","music",0.56)
	var audio = slider_row(555,"Общий звук",volume,0,1,0.01)
	music_slider = slider_row(591,"Магнитола",radio.volume,0,1,0.01)
	var mouse = slider_row(627,"Чувствительность",sensitivity,0.25,3,0.05)
	music_readout = label(menu,448,591,92,40,17,"",GOLD)
	sound_readout = label(menu,448,555,92,40,17,"",GOLD)
	sensitivity_readout = label(menu,448,627,92,40,17,"",GOLD)
	audio.value_changed.connect(func(v):
		volume = v
		muted = false
		save_preferences())
	music_slider.value_changed.connect(func(v):
		radio.volume = v
		radio.apply_gain()
		save_preferences())
	mouse.value_changed.connect(func(v):
		sensitivity = v
		save_preferences())
	save_preferences()

func save_preferences():
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(volume,0.0001)))
	AudioServer.set_bus_mute(0,muted or volume==0)
	sound_readout.text = "Выкл" if muted else "%d%%" % roundi(volume*100)
	sensitivity_readout.text = "%.2f×" % sensitivity
	music_readout.text = "%d%%" % roundi(radio.volume*100)
	settings.set_value("audio","music",radio.volume)
	settings.set_value("audio","volume",volume)
	settings.set_value("audio","mute",muted)
	settings.set_value("mouse","sensitivity",sensitivity)
	settings.save("user://drive.cfg")

func junction_ui():
	var left = route.next_entry()-distance
	turn_panel.visible = left>0 and left<=Route.APPROACH
	if not turn_panel.visible: return
	turn_title.text = "ПЕРЕКРЁСТОК %d/%d   •   БЛОКПОСТ ЧЕРЕЗ %d м" % [route.choices.size()+1,route.entries.size(),ceili(left)]
	# Only a visual indication of the braking distance. No throttle overrides.
	var stopping_distance = maxf(0,(speed*speed-15.5*15.5)/(2*BRAKE_FORCE))
	turn_title.modulate = Color("ff7049") if stopping_distance+speed*0.52>left and speed>16.7 else Color.WHITE
