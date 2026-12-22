extends Node3D
# Shared articulated figures for the roadside and the school yard.
const COAT = ["252630","1d2c43","202028","202126","a33e27","26616c","c2a265","39457a"]
const PANTS = ["181921","17253a","8497b4","495268","303443","222329","455677","232731"]
const SILVER = "e3ecf2"
var g
var car
var actors = []

func joint(parent,point=Vector3.ZERO):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = point
	return n

func actor(role):
	var root = joint(self)
	var body
	var head
	if role==0:
		body = car.driver.duplicate()
		root.add_child(body)
		body.show()
		head = body.get_child(0)
		for child in head.get_children():
			if child is Node3D and not child is GeometryInstance3D: child.hide()
	else:
		body = joint(root)
		head = joint(body,Vector3(0,.67,-.039))
		if role==3: foreman(head)
		else: car.make_head(head,Node3D.new(),false)
		car.oval(0,.276,0,.477,.58,.301,COAT[role])
		car.oval(0,.43,0,.48,.21,.286,COAT[role])
		car.link(Vector3(0,.48,0),Vector3(0,.63,-.037),.128,car.SKIN)
		if role>=3:
			streetwear(role,body,head)
		elif role==2:
			car.oval(0,.50,.066,.388,.133,.295,"2d2c34")
			car.link(Vector3(0,.104,-.127),Vector3(0,.289,-.152),.007,"9c9690")
			car.link(Vector3(0,.289,-.152),Vector3(0,.49,-.103),.007,"9c9690")
			car.lettering(body,"BE YOURSELF",-.093,.403,-.15,.016,"edeae4",true)
		else:
			car.box(0,.32,0,.422,.362,.31,"132034")
			for s in [-1,1]:
				car.box(.165*s,.48,0,.078,.073,.29,"c7d663")
				car.box(.165*s,.494,0,.08,.028,.294,"faf5d8")
				car.box(.09*s,.264,-.166,.149,.136,.045,"24344a")
				car.box(.101*s,.095,0,.178,.084,.307,"111922")
			car.box(0,.407,.162,.369,.107,.026,"101520")
			car.lettering(body,"ПОЛИЦИЯ",0,.406,.179,.062,"ffffff")
			car.lettering(body,"ДПС",.096,.401,-.162,.052,"f8efe2",true)
			car.box(0,.104,-.16,.077,.055,.014,"a8b1b8")
		car.flush(body)
		if role==1:
			car.oval(0,.098,0,.232,.124,.255,"14213a")
			car.oval(0,.065,-.111,.213,.019,.137,"121620")
			car.oval(0,.081,0,.236,.024,.267,"b3333c")
			car.oval(0,.104,-.122,.037,.044,.014,"f1c161")
			car.flush(head)
	car.oval(0,.012,0,.387,.235,.271,PANTS[role])
	car.flush(body)
	body.position = Vector3(0,.942,0)
	head.rotation = Vector3.ZERO
	var arms = []
	var legs = []
	for s in [-1,1]:
		var upper = joint(root)
		var forearm = joint(root)
		var hand = joint(root)
		segment(upper,.168 if role==3 else .144,COAT[role])
		segment(forearm,.115,COAT[role])
		if role==0:
			car.link(Vector3(0,-.045,0),Vector3(s*.006,.086,-.013),.067,car.SKIN)
			car.link(Vector3(0,.044,-.009),Vector3(s*.009,.091,-.019),.088,"191b22")
		var skin = car.SKIN if role!=1 else "323642"
		car.oval(0,-.045,0,.081,.099,.056,skin)
		car.oval(s*.036,-.052,-.007,.03,.063,.029,skin,Vector3(.5,0,.16*s))
		for k in 4:
			car.oval((k-1.5)*.018,-.103+.004*abs(k-1),-.012,.019,.074,.022,skin,Vector3(.29,0,0))
		car.flush(hand)
		arms.append([upper,forearm,hand])
		var thigh = joint(root)
		var calf = joint(root)
		var shoe = joint(root)
		segment(thigh,.174,PANTS[role])
		segment(calf,.141,PANTS[role])
		car.oval(0,-.013,-.05,.139,.129,.256,"252834")
		car.oval(0,-.059,-.052,.146,.05,.27,"b9bdbe")
		car.flush(shoe)
		legs.append([thigh,calf,shoe])
	return [root,body,head,arms,legs]

func segment(parent,w,color):
	car.link(Vector3.ZERO,Vector3.DOWN,w,color)
	car.oval(0,0,0,w,.23,w,color)
	car.oval(0,-1,0,w,.22,w,color)
	car.flush(parent)

func span(node,a,b):
	var v = b-a
	node.transform = Transform3D(Basis(Quaternion(Vector3.DOWN,v.normalized())).scaled_local(Vector3(1,v.length(),1)),a)

func stand(role,t,run=0.,stride=0.):
	var a = actors[role]
	var bob = run*(.045*cos(2*stride)-.025)
	a[1].position.y = .942+bob+.004*sin(t*4)
	for j in 2:
		var s = j*2-1
		var leg = a[4][j]
		var walk = sin(stride)*s*run
		var lift = maxf(0,-cos(stride)*s)*run
		var hip = Vector3(s*.104,a[1].position.y+.01,0)
		var ankle = Vector3(s*(.161-.04*run),.085+.315*lift,walk*.382+s*.065*(1-run))
		var delta = ankle-hip
		var depth = sqrt(maxf(.001,.454*.454-delta.length_squared()*.25))
		var knee = hip+delta*.5+Vector3.FORWARD.slide(delta.normalized()).normalized()*depth
		span(leg[0],hip,knee)
		span(leg[1],knee,ankle)
		leg[2].position = ankle
		leg[2].rotation.x = -.99*lift
		if role==2:
			var shoulder = Vector3(.21*s,a[1].position.y+.445,-.097*run)
			var elbow = shoulder+Vector3(.066*s,-.271+.081*absf(walk),-.218*walk+.06*run)
			var wrist = elbow+Vector3(-.052*s,-.236+run*(.295+.156*walk),-.092-.158*run)
			arm(a[3][j],shoulder,elbow,wrist)
			a[3][j][2].rotation.x = .33+run*(1.39+.47*walk)

func arm(nodes,shoulder,elbow,wrist):
	span(nodes[0],shoulder,elbow)
	span(nodes[1],elbow,wrist)
	nodes[2].position = wrist


func streetwear(role,body,head):
	if role==3:
		# Open black jacket, stand collar, ribbing, brass zipper and jeans.
		car.oval(0,.27,0,.526,.58,.348,"151518")
		car.box(0,.285,-.13,.235,.395,.101,"19191c")
		for s in [-1,1]:
			car.oval(s*.208,.31,-.031,.179,.54,.32,"27282d",Vector3(.06,0,s*.056))
			car.link(Vector3(s*.121,.028,-.181),Vector3(s*.163,.49,-.159),.009,"9c8b73")
			car.link(Vector3(s*.214,.127,-.188),Vector3(s*.188,.239,-.19),.008,"101217")
			car.oval(s*.123,.522,.023,.118,.101,.237,"16181d",Vector3(0,0,s*.25))
			car.box(s*.085,.011,-.14,.017,.077,.034,"576075")
			car.link(Vector3(s*.153,.056,-.125),Vector3(s*.115,-.073,-.147),.005,"9d8d72")
		car.oval(0,.029,0,.471,.106,.334,"312824")
		car.box(0,.026,-.175,.086,.051,.022,"ae9370")
		car.box(0,.026,-.188,.058,.032,.011,"402e25")
		car.box(0,.025,-.199,.045,.009,.009,"cdb482")
		car.link(Vector3(.047,.031,-.165),Vector3(.086,-.111,-.184),.022,"28211d","b")
	else:
		car.oval(0,.481,.064,.412,.162,.277,COAT[role])
		car.box(0,.362,-.143,.238,.091,.022,"ded8bb" if role%2 else "1a2028")
		car.lettering(body,["43","АВТО","ПТУ","МЕХ"][role-4],0,.365,-.157,.054,"171a24" if role%2 else "f5ecd9",true)
		for s in [-1,1]:
			car.link(Vector3(s*.073,.511,-.093),Vector3(s*.06,.424,-.146),.007,"dfddcc")
	car.flush(body)
	if role in [4,5,6,7]:
		var color = ["47271f","252934","a97742","482d21"][role-4]
		car.oval(0,.082,.01,.211,.142,.222,color)
		if role%2:
			car.oval(0,.063,-.096,.224,.015,.142,color)
			car.box(0,.097,-.101,.073,.035,.01,"e8e1ca")
		else:
			for i in 6:
				car.oval((i-2.5)*.026,.082,-.074,.051,.055,.064,color)
		car.flush(head)

var brows=[]
var jaw

func foreman(h):
	# A wider jaw, weathered cheeks and grey temples under a stitched cap.
	var rows=[[-.125,.037,.053,-.037],[-.103,.078,.084,-.014],[-.055,.099,.098,-.004],[.009,.105,.112,0],[.062,.102,.111,.008],[.101,.085,.081,.013],[.122,.015,.018,.02]]
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows.size()-1:
		for j in 36:
			for k in [0,1,2,2,1,3]:
				var row=rows[i+k/2]
				var a=(j+k%2)*TAU/36.
				st.set_color(Color("918175" if (cos(a)<.16 and i>=2) else ("c5866c" if i<2 else "d99779")))
				st.add_vertex(Vector3(sin(a)*row[1],row[0],row[3]-cos(a)*row[2]))
	st.generate_normals()
	var skin=MeshInstance3D.new()
	skin.mesh=st.commit()
	skin.material_override=car.sunlit
	h.add_child(skin)
	for s in [-1,1]:
		car.oval(s*.103,-.012,0,.036,.068,.035,"ca836c")
		car.oval(s*.11,-.012,-.012,.013,.046,.017,"af6757")
		var a=Vector3(0,-s*.34,0)
		car.oval(s*.04,.008,-.104,.053,.019,.012,"b2705a",a)
		car.oval(s*.04,.006,-.107,.035,.009,.008,"eee4d8",a)
		car.oval(s*.039,.006,-.11,.013,.012,.008,"4a5351",a)
		car.oval(s*.039,.006,-.114,.007,.008,.003,"19171a",a)

		car.link(Vector3(s*.024,-.004,-.11),Vector3(s*.062,-.007,-.092),.003,"ad6958")
		car.link(Vector3(s*.016,-.036,-.113),Vector3(s*.045,-.07,-.091),.003,"aa6350")
		car.oval(s*.011,-.032,-.112,.022,.015,.014,"ca7966")

	car.oval(0,-.018,-.115,.027,.059,.03,"da9075",Vector3(.26,0,0))
	car.oval(0,-.03,-.125,.029,.019,.025,"da8a71")

	car.oval(0,.093,.003,.236,.163,.261,"1c2028")
	car.oval(0,.058,-.104,.249,.022,.191,"141a21",Vector3(-.087,0,0))
	car.oval(0,.052,-.103,.247,.015,.193,"292e38",Vector3(-.087,0,0))
	for j in [-1,0,1]:
		car.link(Vector3(j*.06,.067,-.104),Vector3(j*.023,.165,-.027),.003,"303038")
	car.lettering(h,"NY",0,.099,-.129,.043,"424854",true)
	car.flush(h)
	h.scale=Vector3(1.09,1.06,1.08)

	for side in [-1,1]:
		var brow=joint(h,Vector3(side*.04,.025,-.104))
		car.link(Vector3(-side*.027,0,-.012),Vector3(side*.028,0,.015),.012,"513729")
		car.flush(brow)
		brows.append(brow)
	jaw=joint(h,Vector3(0,-.062,-.105))
	car.oval(0,0,0,.078,.061,.017,"8f4945")
	car.oval(0,0,-.003,.068,.052,.017,"361c22")
	car.oval(0,-.016,-.009,.041,.013,.008,"b05851")
	car.oval(0,.015,-.009,.052,.012,.007,"e0d4be")
	car.flush(jaw)

func expression(t,puzzled,angry,yell):
	for j in 2:
		var b=brows[j]
		b.position.y=.024+puzzled*(.017 if j else .004)-.006*angry
		b.rotation.z=(2*j-1)*(.09+angry*.39-puzzled*(.34 if j else .04))
	jaw.scale.y=.1+.29*puzzled+yell*(.79+.15*sin(t*34))
	jaw.scale.x=1.-.4*puzzled
	jaw.position.y=-.062-.009*yell
