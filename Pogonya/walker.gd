extends Node3D
# Origin at the hips, facing +Z. One shared mesh per shape, animated in groups.
enum { WALK, HOLD, FALL, DOWN }
const HOLD_TIME = 2.0
const FALL_TIME = 0.79
const STRIDE = 15.6
const TOPS = ["f1b431","de4842","178f8b","925bca","3868cd","e97132","6eab49","bc376b"]
const JEANS = ["29354b","38547b","292839","486481"]
const HAIR = ["4f3026","7a4123","2b2023","dda859"]
var female
var branch
var station
var lane
var phase
var rate
var stature
var stage = WALK
var clock = 0.0
var push = 1.0
var launch_pose
var impulse
var bones = []
var roots = []
var joints = []
var pieces = [[],[],[]]
var granny = false
var torso = MeshInstance3D.new()
var meshes = []
var skin
var hair
var top
var pants
var pack

func joint(parent,offset):
	roots.append(parent)
	joints.append(offset)
	bones.append(Transform3D.IDENTITY)
	return bones.size()-1

func part(bone,p,size,color,round_shape=false,angle=0.0):
	var tr = Transform3D(Basis(Vector3.RIGHT,angle).scaled_local(size),p)
	pieces[int(round_shape)].append([bone,tr,Color(color)])

# Elliptical sections give clothes a fitted waist, shoulders and a folded hem.
func clothing(width,index):
	var jacket = Color(top)
	var trim = jacket.darkened(0.24)
	var base = Color(pants)
	var w = width*0.5
	var waist = w*(0.78 if female else 0.88)
	var stripe = Color("fff3db") if not pack else trim
	var rows = [
		[0.015,w,0.135,trim],[0.046,w,0.136,jacket],
		[0.186,waist,0.115,jacket],[0.346,w,0.138,stripe],
		[0.362,w,0.139,jacket],[0.389,w,0.141,stripe],
		[0.431,w,0.14,jacket],[0.484,w+0.011,0.127,jacket],
		[0.521,w-0.017,0.105,jacket],[0.552,0.084,0.081,trim],
		[0.56,0.072,0.073,trim]]
	if granny:
		rows = [
			[-0.48,0.326,0.335,base],[-0.446,0.325,0.334,Color("d4afb3")],
			[-0.426,0.323,0.331,base],[-0.266,0.281,0.275,base],
			[-0.07,0.244,0.174,trim],[-0.039,0.245,0.177,jacket],
			[0.177,0.224,0.178,jacket],[0.352,0.231,0.186,jacket],
			[0.456,0.227,0.158,jacket],[0.51,0.213,0.139,jacket],
			[0.564,0.092,0.099,trim]]
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N = 32
	for i in rows.size():
		var ring = rows[i]
		var y = ring[0]
		for k in N:
			var a = TAU*k/N
			var fold = 1+0.048*cos(a*12)*clampf(-y*2,0,1) if granny else 1.0
			var point = Vector3(sin(a)*ring[1],y,cos(a)*ring[2])
			point.x *= fold
			point.z *= fold
			var normal = Vector3(sin(a),0,cos(a))
			if y>0.48: normal.y = (y-0.48)*16
			if granny and y<0: normal += Vector3(cos(a),0,-sin(a))*sin(a*12)*0.23
			st.set_normal(normal.normalized())
			st.set_color(ring[3])
			st.add_vertex(point)
			if i>0:
				var p = i*N+k
				var q = i*N+(k+1)%N
				for v in [p-N,p,q,q,q-N,p-N]: st.add_index(v)
	torso.mesh = st.commit()
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.96
	torso.material_override = mat
	add_child(torso)
	if granny:
		for i in 6:
			var y = 0.011+i*0.079
			part(0,Vector3(0,y,0.181),Vector3(0.031,0.031,0.016),"f8ddac",true)
		part(0,Vector3(0,0.222,0.177),Vector3(0.02,0.527,0.012),trim)
		for s in [-1,1]:
			part(0,Vector3(s*0.142,0.076,0.148),Vector3(0.103,0.096,0.032),trim,true)
	elif not pack:
		part(0,Vector3(w*0.48,0.421,0.129),Vector3(0.05,0.066,0.013),trim,true)
		part(0,Vector3(w*0.48,0.421,0.136),Vector3(0.034,0.05,0.008),"f2d89e",true)
	elif index%2==0:
		part(0,Vector3(0,0.267,0.138),Vector3(0.124,0.075,0.014),trim,true)

func scarf(head):
	var cloth = "b02c4d"
	part(head,Vector3(0,0.198,-0.056),Vector3(0.321,0.332,0.309),cloth,true)
	part(head,Vector3(0,0.276,0.007),Vector3(0.315,0.164,0.292),cloth,true)
	part(head,Vector3(0,0.237,0.042),Vector3(0.259,0.085,0.187),hair,true)
	part(head,Vector3(0,-0.006,0.119),Vector3(0.082,0.069,0.069),cloth,true)
	part(head,Vector3(0,0.144,0.144),Vector3(0.037,0.008,0.012),"654638")
	for s in [-1,1]:
		part(head,Vector3(0.125*s,0.126,-0.002),Vector3(0.064,0.254,0.189),cloth,true)
		part(head,Vector3(0.043*s,-0.062,0.139),Vector3(0.068,0.149,0.039),cloth,true,-0.28)
		for i in 9:
			var f = i/8.0
			part(head,Vector3(s*(0.134-0.113*f),0.103-0.122*f,0.046+0.069*f),Vector3(0.05,0.057,0.053),cloth,true)
		for i in 16:
			var a = TAU*i/16
			var center = Vector3(s*0.052+0.041*cos(a),0.154+0.036*sin(a),0.144)
			var rim = Basis(Vector3.BACK,a).scaled_local(Vector3(0.008,0.019,0.008))
			pieces[0].append([head,Transform3D(rim,center),Color("553731")])
		part(head,Vector3(s*0.099,0.156,0.096),Vector3(0.009,0.012,0.105),"553731")
		for xy in [Vector3(0.16,0.163,-0.036),Vector3(0.147,0.242,-0.106),Vector3(0.133,0.302,0.018),Vector3(0.083,0.292,0.13),Vector3(0.048,0.34,-0.12)]:
			var pos = Vector3(xy.x*s,xy.y,xy.z)
			for k in 5:
				var a = TAU*k/5.0
				part(head,pos+Vector3(0,0.017*cos(a),0.017*sin(a)),Vector3.ONE*0.019,"fff2de",true)
			part(head,pos,Vector3.ONE*0.021,"f9c960",true)

func shopping_bag(hand):
	var tote = joint(hand,Vector3(0.041,-0.296,0.01))
	for s in [-1,1]:
		part(tote,Vector3(0,-0.079,s*0.066),Vector3(0.019,0.205,0.021),"744635",false,-s*0.61)
	part(tote,Vector3(0,-0.271,0),Vector3(0.142,0.265,0.351),"c07844")
	part(tote,Vector3(0,-0.153,0),Vector3(0.151,0.044,0.36),"884937")
	for k in range(-2,3):
		part(tote,Vector3(0,-0.284,k*0.067),Vector3(0.146,0.206,0.012),"ffe0a2")
	for k in range(3):
		part(tote,Vector3(0,-0.21-k*0.075,0),Vector3(0.147,0.019,0.352),"ffdeb1")

func setup(road,distance,path,offset,index,shapes,elderly=false):
	granny = elderly
	branch = road
	station = distance
	lane = path
	phase = offset
	female = granny or index%2==1
	rate = 1.32+0.07*(index%5)
	stature = (0.95 if female else 1.0)+0.012*(index%4)
	top = TOPS[index%TOPS.size()]
	pants = JEANS[(index/2)%4]
	hair = HAIR[(index*3)%4]
	skin = ["ecb184","d79972","f1bb92","bc7955"][(index/3)%4]
	pack = index%3==0
	if granny:
		rate = 0.88
		stature = 0.895
		top = "44877d"
		hair = "d4c7bb"
		skin = "dfa47f"
		pants = "493651"
		pack = false
	var body = joint(-1,Vector3.ZERO)
	var head = joint(body,Vector3(0,0.585,0))
	var w = 0.444 if granny else (0.345 if female else 0.399)
	part(body,Vector3(0,0,0),Vector3(w,0.19,0.247),pants,true)
	clothing(w,index)
	part(body,Vector3(0,0.573,0),Vector3(0.116,0.14,0.126),skin)
	part(body,Vector3(0,0.527,0.091),Vector3(0.164,0.056,0.067),"f7ebd8",true)
	if pack:
		part(body,Vector3(0,0.323,-0.165),Vector3(0.309,0.399,0.15),"28384b")
		part(body,Vector3(0,0.256,-0.241),Vector3(0.276,0.183,0.038),"506880")
		part(body,Vector3(0,0.31,-0.262),Vector3(0.269,0.013,0.011),"a0bbc5")
		part(body,Vector3(0,0.24,-0.267),Vector3(0.061,0.045,0.011),"c7995d")
	part(head,Vector3(0,0.148,0.012),Vector3(0.239,0.303,0.242),skin,true)
	part(head,Vector3(0,0.131,0.136),Vector3(0.036,0.051,0.028),skin,true)
	part(head,Vector3(0,0.091,0.126),Vector3(0.057,0.012,0.009),"894f47")
	part(head,Vector3(0,0.241,-0.009),Vector3(0.269,0.166,0.27),hair,true)
	part(head,Vector3(0,0.159,-0.057),Vector3(0.246,0.225,0.179),hair,true)
	if granny:
		scarf(head)
	elif female:
		part(head,Vector3(0,0.195,-0.175),Vector3(0.156,0.155,0.149),hair,true)
		part(head,Vector3(0,0.070,-0.203),Vector3(0.131,0.258,0.11),hair,true,0.27)
	elif index%4==0:
		part(head,Vector3(0,0.271,0),Vector3(0.283,0.142,0.294),"243249",true)
		part(head,Vector3(0,0.231,0.128),Vector3(0.269,0.029,0.172),"263963",true)
	for s in [-1,1]:
		part(head,Vector3(0.117*s,0.141,0.005),Vector3(0.041,0.074,0.044),skin,true)
		part(head,Vector3(0.048*s,0.158,0.124),Vector3(0.043,0.018,0.012),"fff2df",true)
		part(head,Vector3(0.047*s,0.158,0.13),Vector3(0.017,0.019,0.011),"302936",true)
		part(head,Vector3(0.047*s-0.003,0.162,0.136),Vector3(0.005,0.006,0.003),"ffffff",true)
		part(head,Vector3(0.069*s,0.124,0.11),Vector3(0.045,0.024,0.012),Color(skin).darkened(0.08),true)
		if granny and s>0:
			for i in 2:
				part(head,Vector3(0,0.198+i*0.012,0.13-i*0.004),Vector3(0.092,0.005,0.004),"b7785e",true)
		elif female and not granny:
			part(head,Vector3(0.126*s,0.113,0.027),Vector3(0.019,0.027,0.02),"fce5a2",true)
		part(head,Vector3(0.05*s,0.191,0.119),Vector3(0.047,0.012,0.014),hair)
		if pack: part(body,Vector3(s*0.132,0.392,0.123),Vector3(0.042,0.317,0.032),"273448")
		var arm = joint(body,Vector3(s*(w/2+0.033),0.467,0))
		var forearm = joint(arm,Vector3(0,-0.281,0))
		var leg = joint(body,Vector3(0.095*s,0,0))
		var shin = joint(leg,Vector3(0,-0.414,0))
		part(arm,Vector3(0,-0.063,0),Vector3(0.143,0.225,0.169),top,true)
		part(arm,Vector3(0,-0.122,0),Vector3(0.138,0.15,0.155),top,2)
		part(arm,Vector3(0,-0.199,0),Vector3(0.118,0.024,0.132),Color(top).darkened(0.24),2)
		part(arm,Vector3(0,-0.239,0),Vector3(0.108,0.117,0.115),top if granny else skin,2)
		part(forearm,Vector3(0,0,0),Vector3(0.107,0.105,0.105),top if granny else skin,true)
		part(forearm,Vector3(0,-0.124,0),Vector3(0.107,0.262,0.109),top if granny else skin,2)
		if s<0 or granny:
			part(forearm,Vector3(0,-0.224,0),Vector3(0.102,0.037,0.103),Color(top).darkened(0.22) if granny else "333648",2)
		part(forearm,Vector3(0,-0.286,0.009),Vector3(0.092,0.152,0.107),skin,true)
		part(forearm,Vector3(-s*0.026,-0.285,0.05),Vector3(0.042,0.075,0.045),skin,true)
		part(leg,Vector3(0,-0.186,0),Vector3(0.181,0.474,0.202),pants,2)
		part(shin,Vector3(0,0,0),Vector3(0.15,0.133,0.158),pants,true)
		part(shin,Vector3(0,-0.188,0),Vector3(0.151,0.395,0.161),pants,2)
		part(shin,Vector3(0,-0.35,0),Vector3(0.131,0.042,0.14),Color(pants).darkened(0.25),2)
		var shoe = "583436" if granny else ("efeee3" if index%3==1 else "242532")
		part(shin,Vector3(0,-0.398,0.045),Vector3(0.152,0.128,0.279),shoe,true)
		part(shin,Vector3(0,-0.443,0.045),Vector3(0.155,0.048,0.279),"303039" if granny else "eee8df",true)
		for j in 3:
			part(shin,Vector3(0,-0.335-j*0.008,0.07+j*0.021),Vector3(0.083,0.009,0.012),Color(shoe).lightened(0.42),true)
	if granny: shopping_bag(7)
	for k in pieces.size():
		var inst = MultiMeshInstance3D.new()
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = shapes[k]
		mm.instance_count = pieces[k].size()
		for i in mm.instance_count: mm.set_instance_color(i,pieces[k][i][2])
		inst.multimesh = mm
		add_child(inst)
		meshes.append(mm)
	pose(0)

func rotate_joint(i,x,y=0.0,z=0.0):
	var t = Transform3D(Basis.from_euler(Vector3(x,y,z)),joints[i])
	bones[i] = bones[roots[i]]*t if roots[i]>=0 else t

func pose(t):
	var walking = stage==WALK
	var grip = stage==HOLD
	rotate_joint(0,(0.12 if granny else 0.038) if walking else 0,0.075*sin(t) if walking else 0,0.023*cos(t) if walking else 0)
	rotate_joint(1,-0.60 if grip else (-0.12 if granny else -0.035),0.22*sin(0.49*t) if walking else -push*0.3)
	for j in 2:
		var s = j*2-1
		var b = 2+j*4
		var stride = s*sin(t)
		if walking:
			rotate_joint(b,stride*(0.14 if granny else 0.36)-0.115*int(granny),0,s*(0.195 if granny else 0.093))
			rotate_joint(b+1,-0.26-0.1*stride)
			rotate_joint(b+2,-stride*(0.25 if granny else 0.416)-0.09-0.075*int(granny))
			rotate_joint(b+3,0.105+maxf(0,s*cos(t))*(0.27 if granny else 0.49))
		elif grip:
			rotate_joint(b,0.34,0,s*0.56)
			rotate_joint(b+1,-1.27,0,s*0.18)
			rotate_joint(b+2,-0.155+stride*0.09,0,s*0.13)
			rotate_joint(b+3,0.39+0.13*stride)
		else:
			rotate_joint(b,0.04,0,s*(1.17+stride*0.37))
			rotate_joint(b+1,-0.25)
			rotate_joint(b+2,-0.10,0,s*0.20)
			rotate_joint(b+3,0.175)
	torso.transform = bones[0]
	if granny:
		rotate_joint(10,-0.1+0.12*sin(t),0,-0.19)
		if walking:
			bones[10].basis = Basis(Vector3.RIGHT,0.09*cos(t))
	for k in pieces.size():
		var mm = meshes[k]
		for i in pieces[k].size():
			var p = pieces[k][i]
			mm.set_instance_transform(i,bones[p[0]]*p[1])

func walk(game,detail):
	var step = phase+game.elapsed*rate
	var offset = pingpong(step,STRIDE)-STRIDE*0.5
	var forward = fposmod(step,STRIDE*2)<STRIDE
	var cycle = step*TAU/(1.04 if granny else 1.49)
	var lift = stature*(0.862+0.012*cos(2*cycle) if granny else 0.854+0.027*cos(2*cycle))
	var frame = game.route.frame(station,branch)
	var angle = PI/2 if forward else -PI/2
	if absf(lane)>5:
		frame = game.route.frame(station+offset*2,branch)
		frame.origin += frame.basis.x*lane
		angle = PI if forward else 0.0
		lift += 0.11
	else:
		frame.origin += frame.basis*Vector3(offset,0,lane)
		lift += smoothstep(6.32,6.91,absf(offset))*0.104
	frame.origin.y = lift
	global_transform = frame.rotated_local(Vector3.UP,angle).scaled_local(Vector3.ONE*stature)
	if detail: pose(cycle)

func contact(game,cling):
	var relative = game.hero.to_local(global_position)
	push = 1.0 if relative.x>0 else -1.0
	if cling:
		stage = HOLD
		clock = 0
		launch_pose = game.hero.global_transform.affine_inverse()*global_transform
		pose(0)
	else:
		release_from_car(game)

func release_from_car(game):
	stage = FALL
	clock = 0
	launch_pose = global_transform
	impulse = game.hero.global_basis*Vector3(push*4.6,3.8,-game.speed*0.41)
	pose(0.0)

func react(game,dt):
	clock += dt
	if stage==HOLD:
		var lean = 0.975+0.037*sin(clock*14)
		var offset = Vector3(push*(0.223+0.044*sin(clock*7)),1.035,-1.987)
		if granny: offset.x = offset.x*0.63-0.18
		var twist = -0.085 if granny else push*0.13
		var bonnet = Transform3D(Basis.from_euler(Vector3(lean,twist,-push*0.09)),offset)
		bonnet = bonnet.scaled_local(Vector3.ONE*stature)
		global_transform = game.hero.global_transform*launch_pose.interpolate_with(bonnet,smoothstep(0,0.17,clock))
		pose(clock*12)
		if clock+0.00001>=HOLD_TIME: release_from_car(game)
	elif stage==FALL:
		var u = minf(1,clock/FALL_TIME)
		var end = Basis(Vector3.UP,push*1.15)*Basis(Vector3.RIGHT,PI/2)
		var spin = launch_pose.basis.orthonormalized().slerp(end,smoothstep(0,1,u))
		var p = launch_pose.origin+impulse*FALL_TIME*u
		p.y = lerpf(launch_pose.origin.y,0.155,u)+impulse.y*FALL_TIME*u*(1-u)
		global_transform = Transform3D(spin.scaled_local(Vector3.ONE*stature),p)
		pose(PI*u)
		if u>=1: stage = DOWN
