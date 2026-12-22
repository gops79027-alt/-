extends RefCounted

const GOAL = 5000
const END = GOAL+336
const RADIUS = 20.0
const EXTENT = 24.0
const ARC = RADIUS*PI/2
const EXIT_DISTANCE = ARC+EXTENT-RADIUS
const APPROACH = 134.0
const STREET_LENGTHS = [27,24,24] # Number of 48 m blocks between turns.
const ENTRY = 700.0

# Each fork owns a local coordinate system and both possible outgoing streets.
# Index 0 is the road into town. Leg k starts at the entry of turn k.
var entries = PackedFloat64Array([ENTRY])
var mounts: Array[Node3D] = []
var choices: Array[int] = []
var samples = []

func _init():
	for blocks in STREET_LENGTHS:
		entries.append(entries[-1]+EXIT_DISTANCE+blocks*48+EXTENT-RADIUS)
	for k in entries.size()+1:
		var table = {}
		for way in ([0] if k==0 else [-1,1]):
			var line = PackedVector3Array()
			var point = Vector3.ZERO if k==0 else Vector3(way*EXTENT,0,0)
			var start = street_start(k)
			for i in ceili(street_end(k)-start)+2:
				line.append(point)
				var angle = heading(start+i+0.5,way)
				point += Vector3(sin(angle),0,-cos(angle))
			table[way] = line
		samples.append(table)

func street_start(k):
	return 0.0 if k==0 else entries[k-1]+EXIT_DISTANCE

func street_end(k):
	return END if k==entries.size() else entries[k]-(EXTENT-RADIUS)

func leg(d):
	return entries.bsearch(d,false)

func next_entry():
	return entries[choices.size()] if choices.size()<entries.size() else INF

func setup(game):
	for k in entries.size()+1:
		var root = Node3D.new()
		game.add_child(root)
		mounts.append(root)
		if k>0: crossing(game,root,k)
	reset()

func reset():
	choices.clear()
	for k in mounts.size(): mounts[k].visible = k<=1
	mounts[1].transform = local_frame(ENTRY,0,0).translated_local(Vector3.FORWARD*RADIUS)

func choose(way):
	choices.append(way)
	var k = choices.size()
	if k<entries.size():
		var approach = local_frame(entries[k],way,k)
		mounts[k+1].transform = mounts[k].transform*approach.translated_local(Vector3.FORWARD*RADIUS)
		mounts[k+1].show()

func heading(d: float,way: int) -> float:
	if way==0:
		if d<35 or d>=555: return 0
		return 0.41*sin(TAU*(d-35)/520)
	var k = leg(d)
	if k==0: return heading(d,0)
	var u = d-street_start(k)
	if u<0: return way*minf(PI/2,(d-entries[k-1])/RADIUS)
	var remain = street_end(k)-d
	var strength = smoothstep(25,145,u)*smoothstep(45,180,remain)
	if k==entries.size(): strength *= smoothstep(50,240,GOAL-d)
	var bend = 0.39*sin(TAU*u/580)+0.15*sin(TAU*u/1060)
	if way>0: bend = -0.33*sin(TAU*u/450)+0.18*sin(TAU*u/875)
	return way*PI/2+strength*bend

func local_frame(d: float,way: int,k: int=-1) -> Transform3D:
	if k<0: k = leg(d)
	if k>0 and way==0: return Transform3D(Basis.IDENTITY,Vector3(0,0,entries[k-1]+RADIUS-d))
	var u = d-street_start(k)
	if k>0 and u<0:
		var arc_d = d-entries[k-1]
		var a = minf(arc_d/RADIUS,PI/2)
		var x = RADIUS*(1-cos(a))+maxf(0,arc_d-ARC)
		return Transform3D(Basis(Vector3.UP,-way*a),Vector3(way*x,0,RADIUS*(1-sin(a))))
	var line = samples[k][way]
	var i = clampi(floori(u),0,line.size()-2)
	var point = line[i].lerp(line[i+1],u-i)
	# Outgoing streets end straight, even at the exact next entry boundary.
	var angle = heading(minf(d,street_end(k)),way)
	return Transform3D(Basis(Vector3.UP,-angle),point)

func frame(d: float,way: int) -> Transform3D:
	var k = leg(d)
	return mounts[k].transform*local_frame(d,way,k)

func carrier(d: float,way: int) -> Transform3D:
	var k = leg(d)
	if k==0: way = 0
	elif k<=choices.size(): way = choices[k-1]
	if k>0 and way==0:
		return mounts[k].transform.translated_local(Vector3(0,0,entries[k-1]+RADIUS))
	return frame(d,way).translated_local(Vector3(0,0,d))

func ribbon(parent: Node3D,mat: Material,way: int,begin: float,end: float):
	var surface = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps = ceili((end-begin)/2.0)
	for i in steps+1:
		var d = lerpf(begin,end,i/float(steps))
		var pose = local_frame(d,way)
		for x in [-6.5,6.5]:
			surface.set_normal(Vector3.UP)
			surface.set_uv(Vector2(x,d))
			surface.add_vertex(pose*Vector3(x,0,0))
		if i<steps:
			for n in [0,2,1,1,2,3]: surface.add_index(i*2+n)
	var road = MeshInstance3D.new()
	road.mesh = surface.commit()
	road.material_override = mat
	road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(road)

func crossing(game,parent,number):
	var hub = Node3D.new()
	parent.add_child(hub)
	# Broad apron for the two quarter-circle turns, with a closed fourth arm.
	game.block(0,-0.052,0,48.02,0.10,13,"41434f")
	game.block(0,-0.053,15.24,13,0.1,17.55,"41434f")
	game.block(0,-0.053,-85,13,0.10,157.1,"41434f")
	for s in [-1,1]:
		var fillet = SurfaceTool.new()
		fillet.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 18:
			var a = PI*(i+0.5)/36
			for angle in [a-PI/72,a+PI/72,-1.0]:
				var p = Vector3(s*6.5,-0.002,6.5)
				if angle>=0:
					p = Vector3(s*(20-13.5*cos(angle)),-0.002,20-13.5*sin(angle))
				fillet.set_normal(Vector3.UP)
				fillet.add_vertex(p)
			var curb = Transform3D(Basis(Vector3.UP,s*a),Vector3(s*(20-13.8*cos(a)),0.086,20-13.8*sin(a)))
			game.parts.append([curb.scaled_local(Vector3(0.55,0.2,1.235)),Color("a7a69d")])
			if i%2==0:
				game.block(s*(20-20*cos(a)),0.009,20-20*sin(a),0.34,0.018,0.34,"ffdb89")
		var corner = MeshInstance3D.new()
		corner.mesh = fillet.commit()
		var surface = StandardMaterial3D.new()
		surface.cull_mode = BaseMaterial3D.CULL_DISABLED
		surface.albedo_color = Color("41434f")
		corner.material_override = surface
		hub.add_child(corner)
		for i in range(2,20,4):
			game.block(s*(i+6),0.012,-2,2.5,0.018,0.13,WHITE)
		game.block(s*15.3,0.008,-6.27,17.4,0.016,0.12,WHITE)
		game.block(s*12,0.17,-7,11,0.34,0.8,"a7a69d")
		game.block(s*6.92,0.17,22,0.77,0.34,4,"a7a69d")
		game.block(s*8.6,3,-8.6,0.17,6,0.17,"414756")
		game.block(s*8.6,5.75,-8.6,0.69,1.79,0.4,"161c27")
		for k in 3:
			game.block(s*8.6,6.31-k*0.55,-8.36,0.36,0.36,0.09,"ff3930" if k==0 else "313746")
		for n in 3:
			game.block(s*(15+n*15),6,-35,12,12,14,"96786c")
			game.block(s*(15+n*15),12,-35,12.4,0.5,14.4,"545d66")
			for f in 4:
				for k in 4:
					game.block(s*(10.5+n*15+k*3),1.6+f*3,-27.9,1.5,1.42,0.13,"404653" if (k+f)%3 else "94b4ce")
		for k in 7:
			game.block(s*(0.5+k*0.88),0.014,15.4,0.46,0.02,2.5,"f0e2c6")
	# Permanent barricade stands across the entire straight exit.
	game.block(0,0.7,-8.85,14.7,1.4,1.24,"ab2b22")
	game.block(0,1.4,-8.84,14.8,0.14,1.32,WHITE)
	for k in range(-9,10):
		game.block(k*0.77,0.72,-8.21,0.37,1.32,0.06,"fff4df",0.48)
	for k in range(-3,4):
		game.block(2.18*k,1.64,-8.78,0.33,0.37,0.29,"ff8716")
	for s in [-1,1]: game.block(s*4.51,2.4,-8.93,0.16,4.8,0.15,"34353d")
	game.block(0,3.54,-8.82,11.4,2.45,0.25,"f5efdf")
	game.block(0,3.54,-8.65,11.16,2.21,0.13,"a81d20")
	game.sign3d(hub,"ПРОЕЗД ЗАКРЫТ",0,3.55,-8.55,0.91,"ffffff")
	game.block(0,5.46,-8.78,10.6,1.14,0.25,"215183")
	game.sign3d(hub,"ПТУ № 43",0,5.46,-8.62,0.84,WHITE)
	for side in [-1,1]:
		game.block(4.05*side,5.46,-8.63,1.34,0.14,0.055,WHITE)
		for dy in [-1,1]:
			game.block(4.46*side,5.46+dy*0.16,-8.625,0.56,0.14,0.055,WHITE,dy*side*0.65)
		var district = ["ЗАВОДСКАЯ","ЛЕСНАЯ","СОВЕТСКАЯ","МИРА","ПОЛЕВАЯ","ЦЕНТРАЛЬНАЯ","ШКОЛЬНАЯ","ЮЖНАЯ"][(number+(3 if side>0 else 0))%8]
		game.block(side*11,3.7,-8.4,4.7,0.93,0.12,"164878")
		game.sign3d(hub,district,side*11,3.7,-8.31,0.54,WHITE)
	for s in [-1,1]:
		game.block(s*4.58,3.56,-8.51,1.31,0.17,0.06,WHITE)
		for t in [-1,1]:
			game.block(s*5.0,3.55+t*0.23,-8.5,0.7,0.18,0.07,WHITE,s*t*0.78)
	game.bake(hub)

const WHITE = "e9edff"
