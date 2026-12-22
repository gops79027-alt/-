extends Node3D
const Walker = preload("res://walker.gd")
const MALE = preload("res://man.wav")
const FEMALE = [preload("res://woman.wav"),preload("res://woman2.wav")]
const RADIO = preload("res://music_reply.wav")
const RADIO_LIPS = [0,0,0,2,4,2,4,10,82,100,100,100,100,100,50,37,48,100,100,100,73,100,100,100,100,74,100,100,34,25,55,86,38,14,12,7,76,100,100,64,6,4,3,3,3,2,2,3,0]
const HIT = preload("res://lysy_hit.wav")
const HIT_LIPS = [0, 1, 2, 2, 1, 2, 2, 3, 2, 0, 34, 88, 100, 100, 78, 31, 71, 56, 100, 96, 84, 72, 78, 63, 36, 10, 4, 1, 4, 6, 4, 1, 0, 0, 0, 0]
const GRANNY = preload("res://granny.wav")
const LYSY = preload("res://lysy_granny.wav")
# RMS of Lysy's two lines, sampled every 50 ms including their lead-in.
const SPEECH = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 5, 82, 66, 54, 65, 52, 96, 71, 72, 71, 98, 69, 79, 94, 64, 48, 83, 79, 100, 100, 100, 78, 41, 43, 46, 70, 72, 74, 57, 58, 36, 19, 4, 0, 0, 0, 0, 0, 4, 4, 1, 0, 54, 56, 91, 100, 100, 72, 51, 40, 63, 100, 100, 66, 28, 36, 34, 79, 53, 41, 82, 86, 67, 100, 62, 30, 3, 0, 0, 0, 0, 0, 0]
const CROSSINGS = [53.0,198.0,353.0,480.0,596.0,704.6]
const FIRST_EXITS = [785,940,1148,1355,1510,1669,1858,1953]
var exits = FIRST_EXITS.duplicate()
var next_crossing = 0
var groups = []
var people = []
var voices = []
var reply = AudioStreamPlayer.new()
var chance = RandomNumberGenerator.new()
var speech_chance = RandomNumberGenerator.new()
var queued_lines = []
var shapes = [BoxMesh.new(),SphereMesh.new(),CylinderMesh.new()]

func setup(game):
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.87
	shapes[1].radial_segments = 12
	shapes[1].rings = 7
	shapes[2].top_radius = 0.5
	shapes[2].bottom_radius = 0.414
	shapes[2].height = 1
	shapes[2].radial_segments = 12
	shapes[2].rings = 1
	for mesh in shapes: mesh.material = mat
	reply.finished.connect(next_line)
	reply.volume_db = -3
	add_child(reply)
	for sample in [MALE,FEMALE[0],FEMALE[1],GRANNY]:
		var player = AudioStreamPlayer.new()
		player.stream = sample
		player.volume_db = -4
		player.max_polyphony = 2
		add_child(player)
		voices.append(player)
	for d in range(2150,game.GOAL,200): exits.append(d)
	for d in CROSSINGS: crossing(game,0,d)
	for road in [-1,1]:
		for d in exits: crossing(game,road,d)
	reset(game)

func crossing(game,road,d):
	var anchor = Node3D.new()
	game.route.mounts[game.route.leg(d)].add_child(anchor)
	anchor.transform = game.route.local_frame(d,road)
	if d!=704.6:
		for i in range(-7,8):
			game.block(i*0.842,0.023,0,0.463,0.016,3.55,"f5f0d7")
		for s in [-1,1]:
			game.block(s*3.13,0.023,3.66,6.12,0.016,0.27,"f2eed7")
	for s in [-1,1]:
		var x = 7.09*s
		var z = 2.12 if s>0 else -2.12
		game.block(x,1.52,z,0.077,3.04,0.077,"606777")
		game.block(x,2.77,z,1.11,1.11,0.077,"d7fa35")
		game.block(x,2.77,z+0.044,0.931,0.931,0.024,"f7f9fa")
		game.block(x,2.77,z+0.059,0.875,0.875,0.018,"1168ce")
		for i in 26:
			game.block(x,3.11-i*0.026,z+0.071,0.035+i*0.029,0.029,0.012,"ffffff")
		game.block(x+0.035,2.943,z+0.082,0.075,0.075,0.016,"181e28")
		game.block(x,2.803,z+0.082,0.079,0.195,0.016,"181e28",0.26)
		for a in [-1,1]:
			game.block(x+a*0.084,2.783,z+0.082,0.04,0.159,0.014,"181e28",-a*0.88)
			game.block(x+a*0.074,2.647,z+0.082,0.054,0.215,0.014,"181e28",-a*0.74)
		for j in range(-2,3):
			game.block(x+j*0.121,2.526,z+0.082,0.064,0.046,0.013,"181e28")
	game.bake(anchor)
	if d<2000: make_people(road,d,people.size())

func make_people(road,d,index):
	# Stagger groups, with two opposing footpaths on the zebra and one along the curb.
	for i in 3:
		if i==2 and d==704.6: continue
		var person = Walker.new()
		add_child(person)
		var offset = [4.57,16.02,2.8][i] if d==53 else fposmod(d*0.077+road*2.7+[0.0,12.5,6.0][i],31.2)
		var lane = [0.67,-0.67,7.99 if index%2 else -7.99][i]
		var granny = i==1 and (int(d) in [53,353,596,940,1355,1669,1953] or (d>2000 and int(d)%400==150))
		if granny and d==53: offset = 17.87
		person.setup(road,d,lane,offset,index+i,shapes,granny)
		people.append(person)

func update_groups(game):
	# A group stays in the scene until it and any hit pedestrian clear the mirrors.
	while groups and groups.front()[0].station<game.distance-320:
		for person in groups.pop_front():
			people.erase(person)
			person.queue_free()
	while next_crossing<exits.size() and exits[next_crossing]<game.distance+260:
		var d = exits[next_crossing]
		if d>=game.distance-160:
			var leg = game.route.leg(d)
			var roads = [-1,1] if leg>game.route.choices.size() else [game.route.choices[leg-1]]
			for road in roads:
				make_people(road,d,67+3*next_crossing)
				groups.append(people.slice(-3))
		next_crossing += 1

func say(clip):
	if reply.playing or reply.stream_paused:
		queued_lines.append(clip)
	else:
		reply.stream = clip
		reply.play()

func next_line():
	if not queued_lines.is_empty(): say(queued_lines.pop_front())

func impact_voice():
	if speech_chance.randf()<0.25: say(HIT)

func reset(game):
	next_crossing = FIRST_EXITS.size()
	for group in groups:
		for person in group:
			people.erase(person)
			person.queue_free()
	groups.clear()
	queued_lines.clear()
	reply.stop()
	reply.stream_paused = false
	game.hero.speak(0.0)
	for player in voices:
		player.stop()
		player.stream_paused = false
	for p in people:
		p.stage = Walker.WALK
		p.clock = 0
		p.visible = p.station<150
		if p.visible: p.walk(game,true)

func pause_audio(paused):
	reply.stream_paused = paused
	for player in voices: player.stream_paused = paused

func resolve(game,p,delta):
	var caught = chance.randf()<0.5
	p.contact(game,caught)
	if p.granny:
		voices[3].play()
		say(LYSY)
	else:
		voices[chance.randi_range(1,2) if p.female else 0].play()
	var strength = clampf(game.speed/39.0,0,1)
	var damage = mini(game.hp,roundi(5+7*strength))
	game.take_damage(damage,signf(delta.x) if absf(delta.x)>0.01 else p.push)
	game.speed *= 0.91
	game.impact = maxf(game.impact,0.31)
	game.gap -= 2
	game.crash.volume_db = -13
	game.crash.pitch_scale = 0.79
	game.crash.play()

func dialogue(game):
	var level = 0.0
	if reply.playing:
		var t = reply.get_playback_position()
		var envelope = HIT_LIPS if reply.stream==HIT else SPEECH
		if reply.stream==RADIO: envelope = RADIO_LIPS
		var frame = clampi(int(t*20),0,envelope.size()-1)
		level = envelope[frame]*0.01
		game.hero.head.rotation.y += 0.35*smoothstep(1.13,1.63,t)*(1-smoothstep(4.0,4.7,t))
		game.hero.head.rotation.x += 0.055*level
	game.hero.speak(level)

func step(game,dt):
	update_groups(game)
	dialogue(game)
	for p in people:
		var dist = p.station-game.distance
		if p.stage!=Walker.WALK:
			if p.stage==Walker.DOWN:
				p.visible = p.global_position.distance_squared_to(game.hero.global_position)<125*125
			else:
				p.react(game,dt)
			continue
		p.visible = dist<160 and dist> -112
		if not p.visible: continue
		p.walk(game,absf(dist)<67)
		if p.branch!=0 and p.branch!=game.way: continue
		if absf(dist)>20 or game.hp<=0 or game.speed<0.7: continue
		var delta = game.hero.to_local(p.global_position)
		if absf(delta.x)<1.09 and delta.z> -2.41 and delta.z<1.88:
			resolve(game,p,delta)
