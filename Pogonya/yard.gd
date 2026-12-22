extends Node3D
var gates=[]
var door=Node3D.new()

func build(g):
	var six=g.hero
	g.block(0,-.074,-16,50,.18,60,"616264")
	g.block(0,5.25,-44,45,10.5,12,"9a9994")
	for j in 3:
		g.block(0,3.54+j*3.4,-37.94,45.4,.17,.42,"737779")
		for i in range(-8,9):
			if j==0 and abs(i)<2: continue
			g.block(2.57*i,2.1+j*3.4,-37.953,1.93,1.55,.14,"52616b")
			g.block(2.57*i,1.29+j*3.4,-37.853,2.08,.09,.38,"999b90")
	for s in [-1,1]:
		g.block(s*23,2.5,-21,6,5,32,"848481")
		g.block(s*20,5,-21,.57,.26,32,"514f4d")
		for j in 9: g.block(s*20,2.85,-8-3.3*j,.14,1.55,2.25,"7b858b")
		g.block(s*16,.075,-21,6,.12,29,"48603d")
		g.block(s*13,.107,-21,.21,.21,29,"a4a39c")
		for j in 5: g.summer.tree(g,s*(15+j%2),-9-j*6,4.7+sin(j))
		for j in 7:
			g.block(s*(6.8+2.6*j),1,-5,2.59,2,.24,"888983")
			g.block(s*(5.5+2.6*j),1.08,-5,.34,2.16,.41,"686966")
	g.summer.tree(g,11,-23,5.7)
	g.summer.finish(self)
	g.bake(self).material_override=g.street
	for s in [-1,1]:
		six.link(Vector3(11,0,-23),Vector3(11+s*.1,4,-23),.53,"574535")
		six.link(Vector3(11,2,-23),Vector3(11+s,5,-23+s),.26,"554331")
		for i in 4:
			six.link(Vector3(11,0,-23),Vector3(11+s*.19*i,.075,-23+s*.21),.22,"513f31")
		for j in 2:
			var x=s*(2.08+j*.44)
			var y=2.98+j*.38
			six.link(Vector3(x,.3,-37.58),Vector3(x,y,-37.58),.31,"42829b")
			six.link(Vector3(x,y,-37.58),Vector3(s*20,y,-37.58),.31,"42829b")
			six.oval(x,y,-37.58,.33,.33,.33,"42829b")
			for h in [.66,1.96,2.39]:
				six.link(Vector3(x,h,-37.58),Vector3(x,h+.047,-37.58),.337,"2b4a57")
		g.block(s*5.45,2,-5,.55,4,.65,"454c4b")
		g.block(s*5.45,3.72,-5,.58,.13,.68,"eaaf43")
		g.block(s*1.12,1.62,-37.84,.13,2.5,.18,"505351")
		g.block(s*1.4,1.82,-36,.09,2.83,.09,"505351")
		for j in 6:
			g.block(s*(6.5+j*1.1),.024,-33,.095,.01,3,"cfc8a8")
	g.block(0,4.36,-5,11.52,.98,.44,"333e44")
	for side in [-1,1]:
		six.lettering(self,"П Т У   №  4 3",0,4.4,-5+.24*side,.71,"e8e4ce",side<0)
	g.block(0,1.63,-37.87,2.24,2.5,.115,"141b1c")
	g.block(0,3.31,-36.79,4.24,.21,2.62,"8e8d85")
	g.block(0,3.83,-35.64,4.2,.92,.35,"31525e")
	g.sign3d(self,"ПТУ № 43",0,3.87,-35.45,.64,"ece7d9")
	g.block(3.43,1.84,-37.85,1.27,.87,.14,"213752")
	g.sign3d(self,"ПТУ № 43\nМАСТЕРСКИЕ",3.43,1.83,-37.76,.14,"f6e1ab")
	for i in 3:
		g.block(0,.085+i*.15,-36.69-.19*i,3.64,.15,2.63-.38*i,"7b7974")
	g.bake(self)
	six.flush(self)
	add_child(door)
	door.position=Vector3(1.05,0,-37.77)
	for j in 2:
		var parent=self if j else door
		g.block(-.525,1.65,-37.77*j,1.042,2.38,.096,"434946")
		g.block(-.525,2.03,-37.77*j+.057,.824,1.27,.05,"223139")
		g.block(-.12-.78*(1-j),1.41,-37.77*j+.087,.04,.32,.053,"b2aea6")
		g.bake(parent)
		var leaf=Node3D.new()
		add_child(leaf)
		gates.append(leaf)
		for y in [.2,1.16,2.31]: g.block(0,y,0,5.29,.109,.133,"2b393e")
		for k in range(-13,14): g.block(k*.196,1.29,0,.048,2.37,.052,"394443")
		g.block(0,.634,0,5.23,.86,.06,"425350")
		for i in 9:
			g.block((i-4)*.59,.66,0,.261,.58,.085,"d39a45",.42)
		g.bake(leaf)
	pose(0,0)

func pose(closed,opened):
	for i in 2: gates[i].position=Vector3((i*2-1)*(2.65+5.33*(1-closed)),0,-5.43)
	door.rotation.y=1.39*opened
