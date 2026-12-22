extends Node3D
const Xros = preload("res://xros.gd")
const LINES = [preload("res://ask1.wav"),preload("res://ask2.wav")]
const LIPS = [
	[0,0,35,65,19,11,92,55,100,100,11,75,47,13,100,83,37,27,4,4,3,3,3,1,0,0,0,0],
	[0,0,1,40,70,54,30,100,72,1,80,100,100,76,64,100,91,94,75,33,5,0,0,0,0,0]]
const LENGTH = 7.0
const FIRST_WAIT = Vector2(12,55)
const REPEAT_WAIT = Vector2(28,68)
const HANDOVER = Vector3(-0.063,1.119,-0.254)
const STASH = Vector3(-0.267,0.939,-0.084)
var active = false
var preview = false
var next_time = INF
var t = 0.0
var line_id = 0
var rng = RandomNumberGenerator.new()
var voice = AudioStreamPlayer.new()
var device = Xros.new()
var arms = []
var vapor = []
var talking = Node3D.new()

func make(game,grain):
	var car = game.hero
	car.add_child(self)
	add_child(voice)
	voice.volume_db = -2
	add_child(device)
	device.make(car)
	car.driver_head.add_child(talking)
	talking.position = Vector3(0,-0.069,-0.107)
	car.oval(0,0,0,0.061,0.024,0.005,"572926")
	car.oval(0,0.006,-0.002,0.043,0.006,0.003,"fff1da")
	car.flush(talking)
	talking.hide()
	# Pocket mouth, fabric rim and short zipper under the driver's right hand.
	car.box(0.088,0.401,-0.169,0.092,0.007,0.021,"101116")
	car.box(0.088,0.397,-0.179,0.094,0.007,0.006,"4b4c52")
	car.box(0.129,0.39,-0.184,0.008,0.02,0.004,"959599")
	car.flush(car.driver)
	for s in [-1,1]:
		var hand = Node3D.new()
		add_child(hand)
		for j in 4:
			var y = (1.5-j)*0.0162
			var x = 0.008+absf(1.5-j)*0.002
			car.oval(s*0.024,y,0.004,0.03,0.019,0.042,car.SKIN)
			car.oval(s*x,y,-0.012,0.032,0.0168,0.016,car.SKIN)
			car.oval(s*0.002,y,-0.019,0.01,0.0105,0.002,"efb59a")
		car.oval(s*0.04,-0.001,0.021,0.061,0.081,0.063,car.SKIN)
		car.link(Vector3(0.042*s,-0.027,0.014),Vector3(s*0.011,0.019,0.014),0.024,car.SKIN)
		car.oval(s*0.016,0.02,0.015,0.026,0.033,0.022,car.SKIN)
		car.oval(s*0.057,-0.026,0.037,0.049,0.06,0.055,car.SKIN)
		car.flush(hand)
		var upper = car.sleeve("24242f" if s<0 else "202028")
		var forearm = car.sleeve("292a32" if s<0 else "1c1c24")
		var cuff = car.sleeve("12131a")
		var elbow = car.sleeve("22232a")
		elbow.mesh = car.shapes.o
		elbow.scale = Vector3.ONE*0.134
		for mesh in [upper,forearm,cuff,elbow]: mesh.reparent(self,false)
		arms.append([hand,upper,forearm,cuff,elbow])
	var quad = QuadMesh.new()
	for i in 17:
		var cloud = MeshInstance3D.new()
		cloud.mesh = quad
		cloud.layers = 8
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m = ShaderMaterial.new()
		m.shader = preload("res://vapour.gdshader")
		m.set_shader_parameter("grain",grain)
		m.set_shader_parameter("seed",i*0.37)
		cloud.material_override = m
		add_child(cloud)
		vapor.append(cloud)
	hide()

func schedule(elapsed=0.0):
	# Race time stops on pause. Preview and intro do not advance it.
	var wait = FIRST_WAIT if elapsed==0 else REPEAT_WAIT
	next_time = elapsed+rng.randf_range(wait.x,wait.y)

func eligible(g):
	if g.elapsed<next_time or g.speed<7: return false
	if g.junction.active or g.impact>0.12: return false
	if g.crowd.reply.playing or g.crowd.voices.any(func(v):return v.playing): return false
	return true

func begin(g,showcase=false):
	active = true
	preview = showcase
	if not preview: next_time = INF
	t = 0
	line_id = rng.randi_range(0,1)
	voice.stream = LINES[line_id]
	voice.stream_paused = false
	device.paint(rng.randi_range(0,Xros.COLORS.size()-1))
	show()
	if preview:
		g.menu.hide()
		g.intro.show()
		g.hero.glass.hide()
		g.hero.speak(0.0)
		step(g,0)

func stop(g):
	if not active: return
	active = false
	voice.stop()
	voice.stream_paused = false
	g.hero.driver_head.rotation.y = 0
	g.hero.passenger_arm.show()
	for j in range(1,6): g.hero.arms[1][j].show()
	talking.hide()
	hide()
	if preview:
		g.intro.hide()
		g.menu.show()
		g.position_cameras()
		preview = false

func arm_pose(car,index,target,orientation):
	var rig = arms[index]
	var s = -1 if index==0 else 1
	var hand = rig[0]
	hand.transform = Transform3D(orientation,target)
	var shoulder = Vector3(-0.165,0.989,0.068) if index==0 else Vector3(0.156,0.992,0.056)
	var wrist = hand.transform*Vector3(0.059*s,-0.033,0.046)
	var delta = wrist-shoulder
	var axis = delta.normalized()
	var outward = Vector3(-s*0.34,-1,0.13)
	var bend = (outward-axis*axis.dot(outward)).normalized()
	var elbow = shoulder+delta*0.5+bend*sqrt(maxf(0.001,0.292*0.292-delta.length_squared()*0.25))
	car.span(rig[1],shoulder,elbow,0.134)
	car.span(rig[2],elbow,elbow.lerp(wrist,0.91),0.116)
	car.span(rig[3],elbow.lerp(wrist,0.87),wrist,0.089)
	rig[4].position = elbow

func move_prop(car,lips):
	var lift = smoothstep(1.28,2.38,t)
	var take = smoothstep(2.74,3.54,t)
	var lower = smoothstep(4.29,4.87,t)
	var pocket = smoothstep(5.02,5.63,t)
	var deposit = smoothstep(5.63,6.11,t)
	var start = Vector3(0.221,0.714,-0.173)
	var angle = Vector3(-0.94,0.21,-0.2).lerp(Vector3(-0.04,-0.12,0.06),lift)
	var pos = start.lerp(HANDOVER,lift)
	pos.z -= 0.055*sin(lift*PI)
	var draw = Vector3(0.97,-0.18,-0.19)
	var at_lips = lips-Basis.from_euler(draw)*Xros.TIP
	pos = pos.lerp(at_lips,take)
	pos.z -= 0.087*sin(take*PI)
	pos.y += 0.029*sin(take*PI)
	angle = angle.lerp(draw,take)
	pos = pos.lerp(Vector3(-0.188,1.011,-0.218),lower)
	angle = angle.lerp(Vector3(0.1,-0.36,-0.15),lower)
	pos = pos.lerp(STASH+Vector3(0,0.068,0),pocket)
	angle = angle.lerp(Vector3.ZERO,pocket)
	pos += Vector3(0,-0.153,0.018)*deposit
	device.transform = Transform3D(Basis.from_euler(angle),pos)
	device.visible = t>1.24 and t<6.08
	device.led_node.visible = t>3.55 and t<4.29
	var give = smoothstep(2.58,3.32,t)
	var left_grip = Vector3(0.218,0.72,-0.194)
	var handoff = Transform3D(Basis.from_euler(Vector3(-0.04,-0.12,0.06)),HANDOVER)
	var left_pose = device.transform if t<2.58 else handoff
	var p = (left_pose*Vector3(0,-0.026,0)).lerp(left_grip,give)
	p.z += 0.081*sin(PI*give)
	var offer = t>=1.14 and t<3.36
	car.passenger_arm.visible = not offer
	for node in arms[1]: node.visible = offer
	if offer: arm_pose(car,1,p,left_pose.basis.slerp(Basis(Vector3.RIGHT,-1.23),give))
	var grab = smoothstep(1.93,2.53,t)
	var back = smoothstep(6.01,6.67,t)
	var reach = t>=1.93 and t<6.67
	for j in range(1,6): car.arms[1][j].visible = not reach
	for node in arms[0]: node.visible = reach
	if reach:
		var wheel_pos = car.wheel.transform*car.arms[1][1].position
		var grip = device.transform*Vector3(0,0.018+0.043*deposit,0)
		grip.z = minf(grip.z,-0.104)
		var right = wheel_pos.lerp(grip,grab).lerp(wheel_pos,back)
		right.y += 0.067*(sin(PI*grab)+sin(PI*back))
		right.z -= 0.038*sin(PI*back)
		arm_pose(car,0,right,Basis.IDENTITY.slerp(device.basis,grab*(1-back)))

func frame_camera(g):
	var eye = Vector3(-0.051,1.157,-0.821)
	var focus = Vector3(-0.058,1.078,0.032)
	var fov = 52.0
	if t>=1.57 and t<2.92:
		var f = smoothstep(1.57,2.92,t)
		eye = Vector3(-0.018+f*0.043,1.078,-0.603+f*0.038)
		focus = device.position+Vector3(0,0.01,0)
		fov = 45.0-5*f
	elif t>=2.92 and t<5.13:
		var f = smoothstep(2.92,5.13,t)
		eye = Vector3(0.062-0.065*f,1.187,-0.48-0.04*f)
		focus = Vector3(-0.251-0.066*f,1.102+0.042*f,-0.047)
		fov = 42
	elif t>=5.13 and t<6.32:
		eye = Vector3(0.011,1.086,-0.364)
		focus = Vector3(-0.269,0.941,-0.073)
		fov = 40
	g.camera.fov = fov
	g.camera.global_position = g.hero.to_global(eye+Vector3.UP*0.002*sin(6*t))
	g.camera.look_at(g.hero.to_global(focus),g.hero.global_basis.y)

func step(g,dt):
	var old = t
	t += dt
	if t>=LENGTH:
		if not preview: schedule(g.elapsed)
		stop(g)
		return
	if old<0.24 and t>=0.24: voice.play()
	var car = g.hero
	# During a chase the driving loop has already posed the wheel and both occupants.
	if preview: car.animate(g.elapsed+t,g.speed,0,0,false)
	var ask = smoothstep(0.04,0.44,t)-smoothstep(1.32,2.03,t)
	var glance = smoothstep(1.38,1.9,t)-smoothstep(2.86,3.37,t)
	var puff = smoothstep(3.21,3.52,t)-smoothstep(4.36,4.64,t)
	car.driver_head.rotation.y = -0.75*ask-0.37*glance-0.12*puff
	car.driver_head.rotation.x += -0.22*glance-0.15*puff-0.27*(smoothstep(5.12,5.53,t)-smoothstep(6.04,6.48,t))
	car.head.rotation.y = 0.18+0.69*(smoothstep(0.5,1.16,t)-smoothstep(3.32,4.21,t))
	car.head.rotation.x -= 0.39*(smoothstep(1.03,1.46,t)-smoothstep(2.44,2.97,t))
	var key = clampi(int((t-0.24)*20),0,LIPS[line_id].size()-1)
	var level = LIPS[line_id][key]*0.01
	talking.visible = level>0.08 or puff>0.1 or (t>4.42 and t<4.95)
	talking.scale.y = maxf(0.32,level)
	var lips = car.driver.transform*car.driver_head.transform*Vector3(0,-0.067,-0.111)
	move_prop(car,lips)
	if preview: frame_camera(g)
	exhale(g,lips)

func exhale(g,lips):
	# A brief jet spreads along the windshield, then thins and rises.
	var facing = global_basis.inverse()*g.camera.global_basis
	for i in vapor.size():
		var age = (t-4.47-i*0.04)/1.85
		var cloud = vapor[i]
		cloud.visible = age>0 and age<1
		if not cloud.visible: continue
		var travel = 1.0-pow(1.0-age,3.8)
		var drift = Vector3(0.045+0.185*sin(i*2.4),0.056+0.093*cos(i*1.95),-0.44+0.053*cos(i))
		cloud.position = lips+drift*travel+Vector3(0.044*age,0.2*age*age,-0.024)
		var width = 0.041+0.43*travel+0.42*age
		if preview: width *= 0.71
		cloud.basis = (facing*Basis(Vector3.BACK,i*2.4+sin(i)*age)).scaled_local(Vector3.ONE*width)
		cloud.material_override.set_shader_parameter("age",age)
