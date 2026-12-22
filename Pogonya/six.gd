extends Node3D
# Dimensions in metres, nose at -Z.
const BLUE = "109dcc"
const EDGE = "60cdf3"
const BLACK = "13151c"
const TRIM = "292834"
const SILVER = "bbc4c9"
var veneer = ShaderMaterial.new()
var damage = preload("res://damage.gd").new()
const SKIN = "e3a281"
var group = {}
var shapes = {}
var wheel = Node3D.new()
var driver = Node3D.new()
var lower_body = Node3D.new()
var driver_head = Node3D.new()
var driver_lids = Node3D.new()
var arms = []
var fabric = StandardMaterial3D.new()
var passenger = Node3D.new()
var other_arm = Node3D.new()
var passenger_arm = Node3D.new()
var head = Node3D.new()
var needles = []
var glass = Node3D.new()
var mouth = Node3D.new()
var blink = Node3D.new()
var sunlit = StandardMaterial3D.new()
var inside = ShaderMaterial.new()
var bodywork = ShaderMaterial.new()

func _init():
	sunlit.vertex_color_use_as_albedo = true
	sunlit.roughness = 0.64
	inside.shader = preload("res://vinyl.gdshader")
	bodywork.shader = preload("res://enamel.gdshader")
	var disk = CylinderMesh.new()
	disk.height = 1
	disk.radial_segments = 36
	disk.rings = 1
	var ball = SphereMesh.new()
	ball.radial_segments = 24
	ball.rings = 14
	shapes = {"b":BoxMesh.new(),"c":disk,"o":ball}
	body()
	cockpit()
	friend()
	make_driver()

func part(kind,p,size,color,rotation=Vector3.ZERO):
	if not group.has(kind): group[kind] = []
	var basis = rotation if rotation is Basis else Basis.from_euler(rotation)
	group[kind].append([Transform3D(basis.scaled_local(size),p),Color(color)])

func box(x,y,z,w,h,d,c,rot=Vector3.ZERO):
	part("b",Vector3(x,y,z),Vector3(w,h,d),c,rot)

func oval(x,y,z,w,h,d,c,rot=Vector3.ZERO):
	part("o",Vector3(x,y,z),Vector3(w,h,d),c,rot)

func link(a,b,r,c,kind="c"):
	var delta = b-a
	part(kind,(a+b)*0.5,Vector3(r,delta.length(),r),c,Basis(Quaternion(Vector3.UP,delta.normalized())))

func disc(x,y,z,r,d,col):
	part("c",Vector3(x,y,z),Vector3(2*r,d,2*r),col,Vector3(PI/2,0,0))

func flush(parent,flat=false):
	for k in group:
		var m = MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_colors = true
		m.mesh = shapes[k]
		m.instance_count = group[k].size()
		for i in m.instance_count:
			m.set_instance_transform(i,group[k][i][0])
			m.set_instance_color(i,group[k][i][1])
		var node = MultiMeshInstance3D.new()
		node.multimesh = m
		node.material_override = inside if flat else sunlit
		if flat: node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)
	group.clear()

func lettering(node,words,x,y,z,height,color,reverse=false):
	var l = Label3D.new()
	l.font_size = 48
	l.pixel_size = height/48.0
	l.text = words
	l.outline_size = 0
	l.modulate = Color(color)
	l.position = Vector3(x,y,z)
	if reverse: l.rotation.y = PI
	node.add_child(l)

func pane(a,b,c,d,normal,density):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in [0,1,2,2,3,0]:
		st.set_normal(normal.normalized())
		st.set_uv([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN][i])
		st.add_vertex([a,b,c,d][i])
	var sheet = MeshInstance3D.new()
	var coat = ShaderMaterial.new()
	coat.shader = preload("res://filmglass.gdshader")
	coat.set_shader_parameter("density",density)
	sheet.mesh = st.commit()
	sheet.material_override = coat
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sheet.layers = 4
	glass.add_child(sheet)

func windows():
	add_child(glass)
	pane(Vector3(-.797,.886,-.923),Vector3(.797,.886,-.923),Vector3(.719,1.44,-.557),Vector3(-.719,1.44,-.557),Vector3(0,.66,-1),.072)
	pane(Vector3(-.797,.878,1.38),Vector3(.797,.878,1.38),Vector3(.72,1.44,.97),Vector3(-.72,1.44,.97),Vector3(0,.73,1),.155)
	for s in [-1,1]:
		var a = Vector3(s*.797,.886,-.923)
		var b = Vector3(s*.797,.886,.26)
		var c = Vector3(s*.731,1.44,.26)
		var d = Vector3(s*.719,1.44,-.557)
		var n = Vector3(s,.138,0)
		pane(a,b,c,d,n,.115)
		pane(b,Vector3(s*.797,.882,1.38),Vector3(s*.72,1.44,.97),c,n,.145)

func body():
	var contact = MeshInstance3D.new()
	contact.mesh = PlaneMesh.new()
	contact.mesh.size = Vector2(2.94,5.58)
	contact.position.y = .022
	contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	contact.material_override = ShaderMaterial.new()
	contact.material_override.shader = preload("res://contact.gdshader")
	add_child(contact)
	box(0,0.31,0,1.59,0.19,3.98,BLACK)
	box(0,0.57,-1.47,1.68,0.53,1.19,BLUE)
	box(0,0.56,1.66,1.68,0.54,0.84,BLUE)
	add_child(damage)
	box(0,0.855,1.67,1.62,0.05,0.81,BLUE)
	box(0,1.457,0.235,1.485,0.054,1.63,BLUE)
	box(0,1.486,0.235,1.38,0.027,1.53,BLUE)
	box(0,1.423,0.235,1.46,0.027,1.61,"171a20")
	for s in [-1,1]:
		box(s*0.792,0.865,-1.475,0.096,0.058,1.18,BLUE,Vector3(-0.035,0,0))
		box(s*0.74,0.853,-1.475,0.007,0.012,1.18,BLACK,Vector3(-0.035,0,0))
		box(s*0.805,0.57,0.15,0.074,0.61,2.1,BLUE)
		box(s*0.84,0.73,0,0.018,0.019,4.09,SILVER)
		box(s*0.843,0.35,0,0.012,0.025,4.05,"146b92")
		box(s*0.766,1.46,0.22,0.016,0.022,1.68,SILVER)
		box(s*0.797,0.885,0.18,0.096,0.034,2.26,SILVER)
		box(s*0.764,1.16,0.26,0.065,0.57,0.065,BLACK,Vector3(0,0,s*0.117))
		for z in [-0.84,0.21,1.13]:
			box(s*0.844,0.58,z,0.005,0.55,0.009,"09557e")
		for z in [0.09,1.01]:
			box(s*0.849,0.79,z,0.019,0.055,0.15,BLACK)
			box(s*0.867,0.8,z,0.021,0.029,0.14,SILVER)
		link(Vector3(s*0.796,0.886,-0.923),Vector3(s*0.719,1.44,-0.557),0.065,BLUE)
		link(Vector3(s*0.766,0.885,-0.919),Vector3(s*0.69,1.44,-0.553),0.044,BLACK)
		link(Vector3(s*0.797,0.884,1.38),Vector3(s*0.72,1.44,0.97),0.158,BLUE,"b")
		for z in [-1.315,1.117]:
			link(Vector3(s*0.733,0.31,z),Vector3(s*0.865,0.31,z),0.618,"17171b")
			link(Vector3(s*0.855,0.31,z),Vector3(s*0.874,0.31,z),0.392,"a5a8ab")
			link(Vector3(s*0.874,0.31,z),Vector3(s*0.882,0.31,z),0.155,"727273")
			for i in 12:
				var a = TAU*i/12
				oval(s*0.875,0.31+sin(a)*0.146,z+cos(a)*0.146,0.01,0.041,0.041,"363338")
			for i in 18:
				var a = PI*i/18
				link(Vector3(s*0.849,0.31+sin(a)*0.335,z+cos(a)*0.335),Vector3(s*0.849,0.31+sin(a+PI/18)*0.335,z+cos(a+PI/18)*0.335),0.018,SILVER)
		box(s*0.62,0.681,-2.083,0.417,0.247,0.049,BLACK)
		box(s*0.62,0.681,-2.113,0.394,0.212,0.015,SILVER)
		for x in [0.526,0.714]:
			disc(s*x,0.686,-2.128,0.093,0.022,"2b3038")
			disc(s*x,0.686,-2.142,0.086,0.012,"d8e0de")
			oval(s*x,0.686,-2.153,0.147,0.151,0.042,"fff3cc")
			for k in [-2,-1,0,1,2]:
				box(s*x+k*0.021,0.686,-2.174,0.003,0.107,0.002,"d6d4cb")
		box(s*0.724,0.492,-2.09,0.19,0.072,0.04,"f87e26")
		box(s*0.665,0.491,-2.113,0.062,0.063,0.012,"ffecb6")
		box(s*0.63,0.694,2.087,0.36,0.148,0.034,"ae1e19")
		box(s*0.75,0.694,2.106,0.094,0.137,0.012,"f58a26")
		box(s*0.2,0.496,-2.075,0.338,0.049,0.021,BLACK)
		box(0,0.385,s*2.135,1.75,0.092,0.13,SILVER)
		box(0,0.353,s*2.203,1.73,0.023,0.009,"606068")
		for t in [-1,1]:
			box(t*0.484,0.38,s*2.17,0.077,0.175,0.11,BLACK)
			box(t*0.844,0.385,s*2.139,0.089,0.108,0.139,BLACK)
		for i in 18:
			box(s*0.312+i*0.015-0.123,0.896,-1.05,0.009,0.003,0.046,BLACK)
		var pin = Vector3(s*0.306,0.914,-0.964)
		link(pin,pin+Vector3(-0.35,0.04,0.013),0.009,BLACK)
		link(pin+Vector3(-0.14,0.027,0),pin+Vector3(-0.532,0.04,0.013),0.015,BLACK,"b")
	box(0,0.68,-2.091,0.827,0.249,0.048,BLACK)
	for k in 10: box(0,0.569+k*0.024,-2.12,0.815,0.006,0.01,"64666b")
	for k in range(-9,10): box(k*0.043,0.68,-2.117,0.005,0.227,0.006,"373b41")
	box(0,0.681,-2.13,0.057,0.093,0.01,SILVER)
	box(0,0.681,-2.139,0.047,0.084,0.01,BLACK)
	lettering(self,"Л",0,0.684,-2.147,0.046,"ffffff",true)
	for s in [-1,1]:
		link(Vector3(s*.787,.889,-.93),Vector3(s*.713,1.444,-.563),.018,SILVER)
		link(Vector3(s*.797,.886,-.544),Vector3(s*.725,1.434,-.526),.018,BLACK)
		link(Vector3(s*.797,.892,.259),Vector3(s*.731,1.428,.259),.032,SILVER)
		link(Vector3(s*.797,.892,1.276),Vector3(s*.725,1.42,.9),.025,BLACK)
		box(s*.849,.664,-1.899,.019,.046,.09,"ef9d4c")
		box(s*.862,.666,-1.899,.006,.02,.08,"ffca83")
		for t in [-1,1]:
			box(t*.486,.397,2.214*s,.061,.137,.03,BLACK)
		for z in [-1.315,1.117]:
			link(Vector3(s*.882,.31,z),Vector3(s*.894,.31,z),.132,SILVER)
			for k in 4:
				var a = k*PI*.5+.7854
				var hub = Vector3(s*.886,.31+.055*sin(a),z+.055*cos(a))
				link(hub,hub+Vector3(s*.013,0,0),.019,"3a3b3f")
		for x in [.526,.714]:
			for k in 24:
				var a = k*PI/12
				var v = Vector3(s*x+.093*cos(a),.686+.093*sin(a),-2.147)
				var u = Vector3(s*x+.093*cos(a+PI/12),.686+.093*sin(a+PI/12),-2.147)
				link(v,u,.008,SILVER,"b")
		box(s*.39,.381,-2.208,.013,.046,.015,"484c52")
	for z in [-2.232,2.224]:
		box(0,.352,z,.488,.123,.018,BLACK)
		box(0,.352,z+signf(z)*.013,.475,.107,.013,"dedfdb")
		lettering(self,"А 206 ВК  43",0,.353,z+signf(z)*.022,.066,"11161a",z<0)
	var first = get_child_count()
	flush(self)
	for i in range(first,get_child_count()): get_child(i).material_override = bodywork
	windows()
	# Ribbed headlamps with a warm halo in front of the outer pair.
	var lamp = GradientTexture2D.new()
	lamp.width = 128
	lamp.height = 128
	lamp.fill = GradientTexture2D.FILL_RADIAL
	lamp.fill_from = Vector2(.5,.5)
	lamp.fill_to = Vector2(1,.5)
	lamp.gradient = Gradient.new()
	lamp.gradient.offsets = PackedFloat32Array([0,.13,.21,.24,.46,1.])
	lamp.gradient.colors = PackedColorArray([Color("fffdeccf"),Color("ffefb97a"),Color("ffdc9465"),Color("ffb7594a"),Color("ffac4f1c"),Color("ff983200")])
	for s in [-1,1]:
		var halo = Sprite3D.new()
		halo.texture = lamp
		halo.position = Vector3(s*.714,.686,-2.178)
		halo.rotation.y = PI
		halo.pixel_size = .006
		halo.layers = 4
		halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(halo)

func cockpit():
	box(0,0.72,-0.713,1.59,0.379,0.407,"201f25")
	box(0,0.908,-0.714,1.58,0.041,0.419,"35343b")
	box(0,0.925,-0.706,1.565,0.012,0.358,"34373c")
	var wood = MeshInstance3D.new()
	wood.mesh = BoxMesh.new()
	wood.scale = Vector3(1.56,0.193,0.035)
	wood.position = Vector3(0,0.79,-0.498)
	veneer.shader = preload("res://veneer.gdshader")
	wood.material_override = veneer
	add_child(wood)
	# Headlining, padded sun visors and stitched dashboard edge.
	box(0,1.406,.24,1.452,.008,1.601,"1b1d21")
	for s in [-1,1]:
		box(.38*s,1.396,-.426,.512,.017,.19,"101116",Vector3(.053,0,0))
		box(.38*s,1.392,-.424,.494,.015,.176,"24252a",Vector3(.053,0,0))
		box(.38*s,1.381,-.349,.098,.005,.012,"3f4040")
		box(.68*s,1.385,-.493,.056,.031,.067,"14161a")
		box(.73*s,1.151,-.739,.031,.658,.032,"23252b",Vector3(.585,0,.108*s))
	for j in 122:
		box(-.768+.0127*j,.9265,-.534,.0075,.001,.0016,"887761")
	# Defroster louvers and the padded lip above the instruments.
	for side in [-1,1]:
		box(side*0.365,0.933,-0.823,0.49,0.006,0.074,"28282e")
		for n in 4:
			box(side*0.365,0.936,-0.842+n*0.014,0.464,0.004,0.008,"101118")
		for k in range(-4,5):
			box(side*0.365+k*0.052,0.939,-0.821,0.003,0.002,0.052,"47444a")
	box(0,0.921,-0.501,1.572,0.006,0.01,"696468")
	box(0,0.898,-0.501,1.562,0.01,0.01,"1c1c24")
	box(0,0.885,-0.474,1.56,0.009,0.013,"b9aaa3")
	box(0,0.686,-0.47,1.56,0.012,0.012,"b9aaa3")
	box(-0.335,0.832,-0.47,0.66,0.206,0.04,BLACK)
	box(-0.335,0.946,-0.481,0.664,0.024,0.112,"323137")
	box(-0.335,0.958,-0.5,0.65,0.004,0.07,"54525a")
	for s in [-1,1]:
		box(s*.759,.644,-.809,.096,.568,.252,"212229")
		box(s*.755,.868,-.787,.092,.057,.27,"32353b")
		box(s*0.76,0.616,0.19,0.048,0.51,2.16,"24222a")
		box(s*0.745,0.868,0.19,0.074,0.054,2.16,"353239")
		box(s*0.736,0.747,0.18,0.015,0.012,2.16,SILVER)
		box(s*0.717,0.612,0.08,0.088,0.074,0.44,BLACK)
		box(s*0.715,0.761,-0.164,0.014,0.055,0.137,BLACK)
		box(s*0.7,0.763,-0.164,0.012,0.016,0.084,SILVER)
		box(s*0.35,0.492,0.005,0.49,0.168,0.56,"24242b")
		box(s*0.35,0.79,0.278,0.51,0.58,0.147,"302e34",Vector3(0.14,0,0))
		box(s*0.35,1.153,0.329,0.338,0.182,0.124,"282830")
		for i in range(-4,5): box(s*0.35+i*0.047,0.796,0.197,0.006,0.47,0.016,"1b1b20",Vector3(0.14,0,0))
		box(s*0.35,1.411,-0.527,0.513,0.033,0.028,"333239")
		var vx = 0.129+s*0.06
		disc(vx,0.741,-0.461,0.046,0.037,"aaa6a0")
		disc(vx,0.741,-0.44,0.043,0.012,BLACK)
		for i in range(-3,4):
			box(vx,0.741+i*0.011,-0.43,0.061 if abs(i)==3 else 0.08,0.003,0.01,"57575e")
	lettering(self,"Ж И Г У Л И",0.489,0.783,-0.472,0.027,"f3ddc1")
	box(0,0.321,0,1.58,0.05,2.63,BLACK)
	box(0,0.421,-0.094,0.178,0.18,0.685,TRIM)
	link(Vector3(0,0.49,-0.26),Vector3(0,0.694,-0.17),0.014,SILVER)
	oval(0,0.69,-0.17,0.056,0.067,0.056,"343238")
	box(0,0.68,0.985,1.43,0.36,0.373,TRIM)
	flush(self,true)
	meter(-0.453,0.836,0.078,180,9)
	meter(-0.277,0.836,0.078,8,8)
	for i in 3: meter(-0.15+i*0.052,0.846 if i==1 else 0.798,0.031,0,5)
	add_child(wheel)
	wheel.position = Vector3(-0.365,0.838,-0.35)
	for i in 80:
		var a = TAU*i/80
		var b = a+TAU/80
		var p = Vector3(cos(a),sin(a),0)*0.184
		var q = Vector3(cos(b),sin(b),0)*0.184
		link(p,q,0.021,"101116")
		link(p+Vector3(0,0.006,0.008),q+Vector3(0,0.006,0.008),0.004,"48484e")
	box(0,0,0,0.361,0.034,0.024,"17171b")
	box(0,0,0.013,0.288,0.018,0.004,"96908b")
	disc(0,0,0.018,0.054,0.034,"17171b")
	disc(0,0,0.038,0.029,0.012,SILVER)
	disc(0,0,0.045,0.025,0.003,"301e26")
	lettering(wheel,"ВАЗ",0,0,0.048,0.016,"f4e3bc")
	flush(wheel,true)

func meter(x,y,r,limit,ticks):
	disc(x,y,-0.447,r,0.015,"c1c2bc")
	disc(x,y,-0.436,r*0.952,0.009,"34343b")
	disc(x,y,-0.429,r*0.892,0.01,"111519")
	for j in ticks*4+1:
		var a = lerpf(2.42,-2.42,j/float(ticks*4))
		var v = Vector3(sin(-a),cos(a),0)
		var p = Vector3(x,y,-0.422)
		link(p+v*r*0.84,p+v*r*(0.712 if j%4==0 else 0.79),0.0016,"ff5b34" if j>=ticks*3.5 else "f5efd9","b")
		if j%4==0 and limit:
			lettering(self,str(roundi(j*limit/(ticks*4.0))),x+v.x*r*0.575,y+v.y*r*0.575,-0.419,0.011,"fff6d5")
	if limit: lettering(self,"км/ч" if limit==180 else "×1000",x,y-r*0.367,-0.418,0.009,"ffc983")
	flush(self,true)
	var hand = Node3D.new()
	add_child(hand)
	hand.position = Vector3(x,y,-0.415)
	needles.append(hand)
	box(0,r*0.31,0,0.0025,r*0.913,0.001,"ff5b26")
	disc(0,0,0.002,r*0.108,0.004,"979795")
	hand.rotation.z = 0.42-limit*0.01
	flush(hand,true)

func friend():
	add_child(passenger)
	passenger.position = Vector3(0.351,0.538,0.071)
	passenger.add_child(head)
	passenger.add_child(passenger_arm)
	passenger.add_child(other_arm)
	head.position = Vector3(0,0.67,-0.061)
	# Relaxed seated pose. Both elbows rest next to the waist.
	for s in [-1,1]:
		var hip = Vector3(0.104*s,0.065,0)
		var knee = Vector3(0.132*s,0.081,-0.396)
		var foot = Vector3(0.128*s,-0.14,-0.552)
		link(hip,knee,0.187,"8899b2")
		link(knee,foot,0.142,"758ba3")
		oval(knee.x,knee.y,knee.z,0.184,0.184,0.173,"8298b0")
		flush(passenger)
		var shoulder = Vector3(0.195*s,0.454,-0.015)
		var elbow = Vector3(0.253*s,0.198,0.002)
		var wrist = Vector3(0.106*s,0.185,-0.236)
		link(shoulder,elbow,0.136,"202028")
		oval(shoulder.x,shoulder.y,shoulder.z,0.14,0.15,0.19,"202028")
		oval(elbow.x,elbow.y,elbow.z,0.144,0.139,0.144,"1c1c24")
		link(elbow,wrist,0.126,"1c1c24")
		oval(wrist.x,0.183,-0.259,0.087,0.054,0.125,SKIN)
		for j in 4:
			oval(wrist.x+(j-1.5)*0.018,0.178,-0.329,0.018,0.031,0.084-abs(j-1)*0.009,SKIN)
		flush(passenger_arm if s<0 else other_arm)
	oval(0,0.28,0,0.462,0.541,0.302,"191920")
	oval(0,0.432,0,0.472,0.205,0.263,"1b1b22")
	oval(0,0.502,0.063,0.392,0.119,0.3,"28282f")
	link(Vector3(0,0.489,0),Vector3(0,0.65,-0.03),0.122,SKIN)
	link(Vector3(0,0.105,-0.114),Vector3(0,0.295,-0.152),0.006,"858283")
	link(Vector3(0,0.295,-0.152),Vector3(0,0.496,-0.098),0.006,"858283")
	box(0,0.455,-0.131,0.009,0.031,0.009,SILVER)
	link(Vector3(0.19,0.53,-0.105),Vector3(-0.15,0.081,-0.23),0.035,"343238","b")
	lettering(passenger,"BE YOURSELF",-0.086,0.408,-0.148,0.014,"eae7db",true)
	flush(passenger)
	make_head(head,blink,false)
	head.add_child(mouth)
	mouth.position = Vector3(0,-0.068,-0.103)
	oval(0,0,0,0.055,0.023,0.006,"4b2224")
	oval(0,0.006,-0.002,0.039,0.005,0.003,"f5dcca")
	flush(mouth)
	mouth.hide()
	var fill = OmniLight3D.new()
	fill.position = Vector3(-0.134,1.255,-0.351)
	fill.omni_range = 1.24
	fill.light_energy = 0.44
	fill.light_color = Color("ffe4cf")
	add_child(fill)

func make_head(skull,lids,is_driver):
	# Tapered jaw, cropped hair, ears and brow.
	var rows = [
		[-0.124,0.028,0.043,-0.049],[-0.11,0.055,0.07,-0.03],
		[-0.075,0.078,0.083,-0.016],[-0.024,0.09,0.099,-0.003],
		[0.021,0.092,0.106,0.003],[0.067,0.088,0.104,0.006],
		[0.085,0.084,0.098,0.006],[0.107,0.067,0.083,0.007],
		[0.125,0.043,0.051,0.008],[0.135,0.001,0.001,0.01]]
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows.size()-1:
		for j in 32:
			for n in [0,1,2,2,1,3]:
				var row = rows[i+n/2]
				var a = TAU*(j+n%2)/32
				var col = SKIN
				if i>=6 or (i>=4 and cos(a)<0.28) or (i==5 and cos(a)<0.7):
					col = "ad8565" if i<7 else "b18e6d"
				if is_driver and col!=SKIN: col = "503930" if i>=6 else "78513f"
				st.set_color(Color(col))
				st.add_vertex(Vector3(sin(a)*row[1],row[0],row[3]-cos(a)*row[2]))
	st.generate_normals()
	var face = MeshInstance3D.new()
	face.mesh = st.commit()
	face.material_override = sunlit
	skull.add_child(face)
	for s in [-1,1]:
		oval(s*0.093,-0.013,0,0.036,0.069,0.039,SKIN)
		oval(s*0.103,-0.011,-0.014,0.015,0.039,0.016,"ba765e")
		flush(skull)
		var turn = Vector3(0,-s*0.376,0)
		oval(s*0.035,0.003,-0.094,0.036,0.012,0.011,"f6e2d3",turn)
		oval(s*0.035,0.003,-0.099,0.012,0.012,0.006,"453128" if is_driver else "48606d",turn)
		oval(s*0.035,0.003,-0.102,0.006,0.007,0.004,"181921",turn)
		oval(s*0.035-0.002,0.005,-0.104,0.0025,0.0025,0.002,"ffffff")
		flush(skull)
		oval(s*0.035,0.003,-0.1,0.04,0.016,0.012,SKIN,turn)
		flush(lids)
	skull.add_child(lids)
	lids.visible = false
	for s in [-1,1]:
		link(Vector3(s*0.016,0.021,-0.103),Vector3(s*0.046,0.026,-0.091),0.005,"896049")
		link(Vector3(s*0.046,0.026,-0.091),Vector3(s*0.063,0.022,-0.077),0.004,"966c50")
		link(Vector3(0,-0.067,-0.102),Vector3(s*0.034,-0.058 if is_driver else -0.065,-0.097),0.003,"834f48")
		oval(0.009*s,-0.038,-0.105,0.012,0.009,0.013,"d28d70")
	oval(0,-0.016,-0.103,0.016,0.048,0.017,SKIN,Vector3(0.29,0,0))
	oval(0,-0.034,-0.11,0.022,0.016,0.017,SKIN)
	oval(0,-0.071,-0.101,0.039,0.007,0.006,"d08977")
	flush(skull)

	if is_driver:
		skull.scale = Vector3(1.075,0.986,1.02)
		oval(0,-0.066,-0.104,0.044,0.007,0.003,"fff2de")
		flush(skull)

func speak(level):
	mouth.visible = level>0.08
	mouth.scale.y = maxf(level,0.1)
	mouth.position.y = -0.067-0.007*level

func animate(t,v,steer,hit,looking):
	wheel.rotation = Vector3(-0.3,0,-steer*0.133)
	needles[0].rotation.z = 2.42-4.84*v/50
	needles[1].rotation.z = 2.42-4.84*(0.11+v*0.013+fmod(v,10)*0.018)
	passenger.rotation.z = steer*0.004
	head.rotation.y = (1.32 if looking else 0.3)+0.085*sin(t*2.7)
	head.rotation.z = -0.07+0.036*cos(t*1.56)
	head.rotation.x = hit*0.29-0.034*sin(t*3)
	blink.visible = fmod(t,3.8)>3.66

	pose_driver(t,hit)

func make_driver():
	add_child(driver)
	driver.position = Vector3(-0.355,0.538,0.089)
	driver.add_child(driver_head)
	driver_head.position = Vector3(0,0.679,-0.043)
	make_head(driver_head,driver_lids,true)
	# Repeating fabric weave on the anorak, cuffs and sleeves.
	var weave = Image.create(32,32,false,Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var c = 0.79+0.035*((x+2*y)%5)
			weave.set_pixel(x,y,Color(c,c,c))
	weave.generate_mipmaps()
	fabric.vertex_color_use_as_albedo = true
	fabric.albedo_texture = ImageTexture.create_from_image(weave)
	fabric.uv1_scale = Vector3(8,6,1)
	fabric.roughness = 0.96
	oval(0,0.28,0,0.477,0.56,0.306,"24252d")
	oval(0,0.444,0,0.491,0.213,0.269,"24252c")
	oval(0,0.51,0.03,0.41,0.163,0.318,"202027")
	for s in [-1,1]:
		oval(0.19*s,0.451,-0.017,0.148,0.16,0.189,"26272f")
	box(0,0.308,-0.149,0.29,0.159,0.033,"171820")
	box(0,0.368,-0.169,0.301,0.073,0.015,"282930")
	flush(driver)
	for child in driver.get_children():
		if child is MultiMeshInstance3D: child.material_override = fabric
	link(Vector3(0,0.485,0),Vector3(0,0.667,-0.039),0.131,SKIN)
	link(Vector3(0,0.398,-0.141),Vector3(0,0.532,-0.089),0.008,"77767b")
	for s in [-1,1]:
		link(Vector3(s*0.102,0.54,-0.089),Vector3(s*0.089,0.433,-0.146),0.005,"55545a")
	box(0,0.37,-0.178,0.177,0.043,0.004,"b6a384")
	lettering(driver,"NAPAPIJRI",0,0.37,-0.182,0.031,"181619",true)
	box(0,0.284,-0.169,0.081,0.054,0.003,"ac2034")
	for n in 2:
		var color = "ecebe7" if n==0 else "1b2c52"
		box(0,0.284,-0.171-n*0.001,0.081,0.014-0.007*n,0.001,color)
		box(0.012,0.284,-0.171-n*0.001,0.014-0.007*n,0.054,0.001,color)
	flush(driver)
	add_child(lower_body)
	lower_body.position = driver.position
	for s in [-1,1]:
		link(Vector3(0.104*s,0.068,0),Vector3(0.133*s,0.094,-0.38),0.187,"1c1b22")
		oval(0.133*s,0.094,-0.38,0.181,0.182,0.17,"212228")
		link(Vector3(0.133*s,0.094,-0.38),Vector3(0.129*s,-0.139,-0.556),0.139,"171820")
		oval(0.13*s,-0.158,-0.587,0.148,0.11,0.244,"111219")
		for n in 3:
			link(Vector3(s*(0.133+0.021*n),0.171,-0.21),Vector3(s*(0.136+0.021*n),0.176,-0.372),0.008,"e6e5db")
	flush(lower_body)
	for s in [-1,1]:
		var grip = Node3D.new()
		wheel.add_child(grip)
		grip.position = Vector3(s*0.165,0.081,0)
		grip.rotation.z = s*0.457
		oval(s*0.013,0,0.018,0.062,0.089,0.064,SKIN)
		for j in 4:
			var y = 0.029-j*0.019
			oval(s*0.008,y,-0.008,0.062,0.021,0.037,SKIN)
			oval(-s*0.014,y,-0.009,0.017,0.018,0.028,"d99777")
		link(Vector3(s*0.012,-0.021,0.034),Vector3(-s*0.025,0.024,0.018),0.025,SKIN)
		oval(-s*0.026,0.024,0.016,0.023,0.029,0.026,SKIN)
		flush(grip)
		var hands = sunlit.duplicate()
		hands.albedo_color = Color("ccb7b0")
		hands.roughness = 0.96
		for part_node in grip.get_children(): part_node.material_override = hands
		var upper = sleeve("23242c")
		var lower = sleeve("292a32")
		var cuff = sleeve("12131a")
		var joint = MeshInstance3D.new()
		joint.mesh = shapes.o
		joint.scale = Vector3.ONE*0.136
		joint.material_override = upper.material_override
		add_child(joint)
		arms.append([s,grip,upper,lower,cuff,joint])

func sleeve(col):
	var part_node = MeshInstance3D.new()
	part_node.mesh = shapes.c
	part_node.material_override = fabric.duplicate()
	part_node.material_override.albedo_color = Color(col)
	add_child(part_node)
	return part_node

func span(node,a,b,width):
	var delta = b-a
	node.transform = Transform3D(Basis(Quaternion(Vector3.UP,delta.normalized())).scaled_local(Vector3(width,delta.length(),width)),(a+b)/2)

func pose_driver(t,hit):
	driver_lids.visible = fmod(t+1.6,4.1)>3.96
	driver_head.rotation.x = hit*0.23+0.027*sin(t*3.1)
	for arm in arms:
		var s = arm[0]
		var shoulder = Vector3(-.355,.538,.089)+Vector3(s*0.19,0.451,-0.021)
		var wrist = wheel.transform*arm[1].transform*Vector3(s*0.024,-0.031,0.047)
		var delta = wrist-shoulder
		var axis = delta.normalized()
		var outward = Vector3(s*0.42,-1,0.09)
		var bend = (outward-axis*axis.dot(outward)).normalized()
		var elbow = shoulder+delta*0.5+bend*sqrt(maxf(0.001,0.314*0.314-delta.length_squared()*0.25))
		span(arm[2],shoulder,elbow,0.139)
		span(arm[3],elbow,elbow.lerp(wrist,0.92),0.117)
		span(arm[4],elbow.lerp(wrist,0.86),wrist,0.094)
		arm[5].position = elbow
