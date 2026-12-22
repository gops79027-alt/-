extends "res://people.gd"
# All positions are relative to the stopped car. Forward is -Z.
const DRIVER = Vector3(-1.43,0,.24)
const OFFICER = Vector3(-1.61,0,1.07)
const LENGTH = 8.0
const CLOSE = [2.41,3.22]
var time = 0.0
var cuffs = []
var chain = []
var clicks
var steps
var lamps = []
var saved = []

func build(game):
	g = game
	car = g.hero
	for i in 3: actors.append(actor(i))
	for s in [-1,1]: cuffs.append(make_cuff(s))
	for i in 5:
		var link = joint(self)
		var mesh = TorusMesh.new()
		mesh.inner_radius = .0054
		mesh.outer_radius = .0094
		mesh.rings = 16
		mesh.ring_segments = 6
		var steel = StandardMaterial3D.new()
		steel.albedo_color = Color(SILVER)
		steel.roughness = .24
		var ring = MeshInstance3D.new()
		ring.mesh = mesh
		ring.material_override = steel
		ring.rotation.x = PI*.5 if i%2 else .25
		ring.scale.x = 1.43
		link.add_child(ring)
		chain.append(link)
	for s in [-1,1]:
		var light = OmniLight3D.new()
		light.position = DRIVER+Vector3(s*1.14,1.43,1.47)
		light.light_color = Color("ff2634" if s<0 else "226bff")
		light.omni_range = 4.5
		add_child(light)
		lamps.append(light)
	var fill = OmniLight3D.new()
	fill.position = DRIVER+Vector3(.34,1.55,.65)
	fill.light_color = Color("fff1db")
	fill.light_energy = .49
	fill.omni_range = 1.47
	add_child(fill)
	clicks = effect(true)
	steps = effect(false)

func effect(metal):
	var rng = RandomNumberGenerator.new()
	rng.seed = 43
	var bytes = PackedByteArray()
	var rumble = 0.0
	for i in 6615:
		var t = i/22050.
		var noise = rng.randf_range(-1,1)
		rumble = lerpf(rumble,noise,.17)
		var a = .53*sin(TAU*(110.-145.*t)*t)*exp(-27*t)+rumble*exp(-19*t)*1.3
		if metal:
			var u = fmod(t,.032)
			a = .46*noise*exp(-u*295.-t*18.)+.31*(sin(t*9751)+sin(t*17013))*exp(-t*24.)
			if t>.072: a += (.56*sin((t-.072)*13791.)+.43*noise)*exp(-49.*(t-.072))
		bytes.append(roundi(clampf(a,-1,1)*126)&255)
	var wave = AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_8_BITS
	wave.mix_rate = 22050
	wave.data = bytes
	var p = AudioStreamPlayer.new()
	p.stream = wave
	p.max_polyphony = 2
	add_child(p)
	return p

func make_cuff(s):
	var base = joint(self)
	var hinge = joint(base,Vector3(s*.047,0,0))
	for half in [0,1]:
		var axis = hinge.position if half else Vector3.ZERO
		for i in 18:
			var a = PI*i/18
			var b = PI*(i+1)/18
			var side = 1 if half else -1
			var p = Vector3(cos(a),0,side*sin(a))*.047-axis
			var q = Vector3(cos(b),0,side*sin(b))*.047-axis
			car.link(p,q,.012,"a0acb9","b")
			car.link(p+Vector3.UP*.006,q+Vector3.UP*.006,.004,SILVER,"b")
		car.flush(hinge if half else base)
	car.box(-s*.048,0,0,.027,.027,.028,SILVER)
	car.oval(-s*.048,.014,0,.009,.003,.009,"1c2736")
	car.oval(s*.047,0,0,.019,.022,.021,"cad6e5")
	car.flush(base)
	return [base,hinge]

func secure(t):
	var d = actors[0]
	var cop = actors[1]
	var ready = smoothstep(.34,1.67,t)
	d[0].position = DRIVER
	d[1].rotation.x = -.08*ready
	d[2].rotation = Vector3(-.13-.31*ready,.42*sin(t*1.6),-.06)
	cop[0].position = OFFICER
	cop[0].rotation.y = -.26
	cop[1].rotation.x = -.16*ready
	cop[2].rotation.x = -.37-.24*ready
	var press = smoothstep(1.63,2.1,t)
	var release = smoothstep(3.35,3.94,t)
	for j in 2:
		var s = j*2-1
		var wrist = Vector3(s*lerpf(.29,.084,ready),.846+.08*ready,.06+.213*ready)
		var elbow = Vector3(s*(.267-.116*ready),1.122,.219*ready)
		arm(d[3][j],Vector3(.205*s,1.394,-.04),elbow,wrist)
		span(d[3][j][1],elbow,wrist.lerp(elbow,.32))
		d[3][j][2].rotation.x = -.12
		var c = cuffs[j]
		c[0].visible = t>1.47
		c[0].position = DRIVER+wrist+Vector3(0,.012,-.003-.147*(1-press))
		c[0].rotation.x = -.20
		c[1].rotation.y = s*1.96*(1-smoothstep(CLOSE[j]-.29,CLOSE[j],t))
		var near = smoothstep(.93,1.98,t)*(1-release)
		var reach = Vector3(.258*s,.89,-.21)
		var target = c[0].position+Vector3(s*.088,.059,.046+.05*(1-smoothstep(CLOSE[j]-.32,CLOSE[j],t)))
		var palm = reach.lerp(cop[0].transform.affine_inverse()*target,near)
		var shoulder = Vector3(.213*s,1.38,-.085)
		var bend = shoulder.lerp(palm,.53)+Vector3(.083*s,-.085,.087)
		arm(cop[3][j],shoulder,bend,palm)
		cop[3][j][2].rotation = Vector3(.65,s*.47,.11*s)
	for i in chain.size():
		var u = (i+1.)/6
		chain[i].visible = t>1.47
		chain[i].position = cuffs[0][0].position.lerp(cuffs[1][0].position,u)+Vector3(.104*(.5-u),-.026*sin(u*PI),.003*sin(12*t+i))

func shot(eye,aim,fov):
	g.camera.position = position+eye
	g.camera.look_at(to_global(aim),global_basis.y)
	g.camera.fov = fov

func begin(game):
	if not g: build(game)
	g.state = "arrest"
	g.dragging = false
	g.scene_event.stop(g)
	g.fault.reset()
	g.engine.stop()
	g.radio.stop()
	g.crash.stop()
	g.crowd.pause_audio(true)
	g.hud.hide()
	g.intro.show()
	g.siren.volume_db = -13
	g.camera.near = .025
	# Keep the arrest clear of the blockpost, even on a failed turn.
	var station = g.distance
	for entry in g.route.entries:
		if station>entry-18 and station<entry+65: station = entry-24
	g.road_frame.transform = g.route.carrier(station,g.way)
	position = Vector3(0,0,-station)
	car.position = position
	car.rotation = Vector3.ZERO
	car.glass.show()
	g.patrol_frame.transform = g.road_frame.transform
	g.patrol.position = position+Vector3(-2.16,0,5.63)
	g.patrol.rotation.y = -.125
	for item in g.traffic:
		if absf(item.model.position.z+station)<26: item.model.hide()
	for node in [car.driver,car.passenger,car.lower_body,g.crowd]:
		conceal(node)
	for arm_nodes in car.arms:
		for j in range(1,6): conceal(arm_nodes[j])
	g.mirrors.follow()
	time = 0.
	show()
	step(0)

func conceal(node):
	saved.append([node,node.visible])
	node.hide()

func reset():
	if not g: return
	for entry in saved: entry[0].visible = entry[1]
	saved.clear()
	g.patrol.rotation.y = 0.
	clicks.stop()
	steps.stop()
	hide()

func step(dt):
	var old = time
	time = minf(LENGTH,time+dt)
	var t = time
	g.siren.volume_db = -13-24*smoothstep(.15,1.95,t)
	for j in 2:
		lamps[j].light_energy = .15+1.18*pow(maxf(0,sin(17*t+PI*j)),4)
		if old<CLOSE[j] and t>=CLOSE[j]:
			clicks.pitch_scale = 1.-j*.13
			clicks.play()
	stand(0,t)
	stand(1,t)
	secure(t)
	var man = actors[2]
	var start = maxf(0,t-4.39)
	var run = smoothstep(0,.5,start)
	var travel = 4.65*(start-.25) if start>.5 else 4.65*start*start
	var stride = travel*2.52
	man[0].position = Vector3(1.34+.272*travel,0,-.32-.963*travel)
	man[0].rotation.y = lerpf(.56,-.276,smoothstep(4.14,4.76,t))
	man[1].rotation = Vector3(-.23*run,.18*sin(stride)*run,run*.054*cos(stride))
	man[2].rotation.y = .92*(1-smoothstep(4.21,4.65,t))+.81*(smoothstep(5.31,5.66,t)-smoothstep(5.7,6.12,t))
	stand(2,t,run,stride)
	if floori(stride/PI)>floori(maxf(0,travel-4.65*dt)*2.52/PI):
		steps.volume_db = -6-travel*.77
		steps.pitch_scale = 1.+.085*sin(stride*.5)
		steps.play()
	if t<1.6:
		shot(Vector3(-3.04+.57*t,1.45,-3.65+.65*t),Vector3(-.86,1.12,.09),37)
	elif t<3.86:
		shot(DRIVER+Vector3(.048-.019*t,.993,.597),DRIVER+Vector3(0,.934,.265),55.-2.8*t)
	elif t<6.35:
		var f = smoothstep(3.86,6.35,t)
		shot(Vector3(2.94+1.45*f,1.51-.56*f,-2.16-1.5*f),man[0].position+Vector3(0,1.39-.42*f,0),39+25*f)
	else:
		shot(Vector3(-3.88-.17*(t-6.35),1.66,3.06),Vector3(-1.94,1.13,.21),42)
	if time>=LENGTH: end_shot()

func finish():
	time = LENGTH
	step(0)

func end_shot():
	g.intro.hide()
	clicks.stop()
	steps.stop()
	g.set_mode("lost")
