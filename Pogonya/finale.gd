extends "res://people.gd"

const CENTER = Vector3(0,.018,-23)
const RADIUS = 7.
const BELL = 22.5
const MAX_HP = 220
const GOLD = "ffbb39"
const ITEMS = ["БУТЫЛКА","КЛЮЧ","ДОШИРАК","ПАЧКА СИГАРЕТ"]
const DAMAGE = [13,19,9,6]
const FLIGHT = [.34,.42,.45,.28]
const RELOAD = [.65,.84,.54,.42]
var yards={}
var yard
var active=false
var paused=false
var time=0.
var start_x=0.
var music
var props=[]
var held=[]
var flying=[]
var hand
var panel
var pause_screen
var ending
var reticle
var life
var count
var feedback
var stamp
var retry
var track
var current_item
var next_item
var rage_label
var queued=0
var reload_time=.1
var pose_time=0.
var looking=Vector2.ZERO
var kick=Vector3.ZERO
var shout
var last_voice=-1
var wreck
const SHOUTS=[preload("res://roar0.wav"),preload("res://roar1.wav"),preload("res://roar2.wav"),preload("res://roar3.wav")]
var ready_line
var boss
var hp=MAX_HP
var angle=0.
var selected=0
var cooldown=0.
var shots=[]
var fill
var hits=0
var rage=0.
var yell=0.
var spark=0.
var trigger=false
var flinch=0.
var guard=0.
var exit_time=0.
var tangent=0.
var sounds=[]

func build(game):
	g=game
	car=g.hero
	for role in [0,2,4,5,6,7,3]: actors.append(actor(role))
	boss=actors[-1][0]
	fill=OmniLight3D.new()
	fill.light_color=Color("ffdec1")
	fill.omni_range=3.35
	fill.light_energy=.78
	add_child(fill)
	for i in 6:
		var things=[]
		for j in 2:
			var wrist=actors[i][3][j][2]
			var prop=joint(wrist,Vector3(0,-.076,-.049))
			if j==0:
				if i%2: bottle(prop,true)
				else: bag(prop,false)
			elif i%2==0:
				car.box(0,0,0,.019,.016,.045,"f4bd60")
				car.flush(prop)
			things.append(prop)
		props.append(things)
	hand=joint(self)
	car.oval(.039,-.012,0,.098,.141,.078,car.SKIN,Vector3(.32,0,-.18))
	car.link(Vector3(.057,-.033,.016),Vector3(.123,-.144,.125),.089,car.SKIN)
	car.link(Vector3(.079,-.085,.06),Vector3(.245,-.287,.33),.13,"20212c")
	for i in 4:
		car.oval(-.008,.021-i*.021,-.021,.086,.026,.046,car.SKIN)
		car.oval(-.036,.021-i*.021,0,.028,.022,.053,car.SKIN)
	car.oval(.014,.019,.038,.09,.033,.036,"e9ae88",Vector3(0,0,.23))
	car.flush(hand)
	for i in 4:
		var item=joint(hand)
		match i:
			0: bottle(item,false)
			1:
				car.box(0,.018,0,.039,.294,.023,"aebccb")
				car.box(0,.005,.012,.02,.192,.004,"626e7a")
				for s in [-1,1]:
					car.link(Vector3(0,.13*s,0),Vector3(.046,.167*s,0),.033,SILVER,"b")
					car.link(Vector3(0,.13*s,0),Vector3(-.046,.167*s,0),.033,SILVER,"b")
					for d in [-1,1]: car.box(d*.046,.187*s,0,.027,.059,.025,SILVER)
				car.flush(item)
			2: bag(item,true)
			3:
				# Flip-top cardboard pack with visible filters.
				car.box(0,.038,0,.104,.158,.049,"f4ebd6")
				car.box(0,.095,0,.105,.043,.051,"ae241f")
				car.box(0,.127,-.033,.105,.047,.045,"bd3025",Vector3(-.72,0,0))
				for j in 2:
					for k in 6:
						var x=(k-2.5)*.015
						var z=-.009+j*.018
						var y=.131+.007*sin(j+k*3)
						car.link(Vector3(x,.116,z),Vector3(x,y,z),.014,"c27c37")
						car.link(Vector3(x,y,z),Vector3(x,y+.002,z),.012,"fff4d7")
				car.lettering(item,"43",0,.095,.027,.037,"f6ebcf")
				car.lettering(item,"СИГАРЕТЫ",0,.057,.027,.016,"231f20")
				car.flush(item)
		held.append(item)
		var object=item.duplicate()
		add_child(object)
		object.hide()
		flying.append(object)
	music=preload("res://stereo.gd").new()
	music.setup(g)
	shout=AudioStreamPlayer.new()
	add_child(shout)
	shout.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
	shout.volume_db=-3.5
	wreck=preload("res://wreck.gd").new()
	add_child(wreck)
	wreck.build(g)
	for k in 5: sounds.append(effect(k))
	overlay()

func bottle(node,soda):
	var color="f49b26" if soda else "613118"
	car.link(Vector3(0,-.09,0),Vector3(0,.078,0),.076,color)
	car.oval(0,.077,0,.076,.084,.076,color)
	car.link(Vector3(0,.097,0),Vector3(0,.19,0),.031,color)
	car.link(Vector3(0,.18,0),Vector3(0,.192,0),.037,"eaedc5" if soda else "734123")
	car.link(Vector3(0,.192,0),Vector3(0,.193,0),.021,"251e19")
	car.link(Vector3(0,-.048,0),Vector3(0,.032,0),.079,"3b923e" if soda else "c69d59")
	car.link(Vector3(.02,.068,.03),Vector3(.009,.145,.013),.004,"ffce89")
	for s in [-1,1]: car.lettering(node,"ГАЗЯВА" if soda else "ПИВО",0,-.003,s*.041,.016,"fff4d8" if soda else "331c10",s<0)
	car.flush(node)

func bag(node,noodles):
	var c="a32019" if noodles else "c14e18"
	car.box(0,0,0,.147,.162,.061,c,Vector3(0,0,.05))
	for s in [-1,1]:
		car.box(.001,.079*s,0,.155,.026,.064,"ffb824",Vector3(0,0,.05))
		car.box(.0,.004,.033*s,.144,.059,.004,"b52615" if noodles else "553124")
		car.lettering(node,"ДОШИРАК" if noodles else "ХРУМКИ",0,.004,.037*s,.026,"fff6ce",s<0)
		for j in 4: car.box((j-1.6)*.031,-.047,.033*s,.021,.018,.009,"ffbd5b",Vector3(0,0,j*.57))
	car.box(0,.093,0,.137,.004,.051,"392419")
	car.flush(node)

func effect(kind):
	var wave=AudioStreamWAV.new()
	var bytes=PackedByteArray()
	var rng=RandomNumberGenerator.new()
	rng.seed=49
	var v=0.
	for i in [7500,5400,11500,17500,40000][kind]:
		var t=i/22050.
		var noise=rng.randf_range(-1,1)
		v=lerpf(v,noise,.11)
		var a=0.
		match kind:
			0: a=(v*.9+sin(1700*t)*.25+sin(3277*t)*.24)*exp(-t*12)
			1: a=v*2*sin(12.8*t)
			2: a=(sin((900-620*t)*t)*.62+v)*exp(-t*13)+noise*.31*exp(-t*26)
			3: a=sin((3430+1780*t)*t+sin(65*t))*.26+noise*.24
			4: a=(sin(4620*t)+.47*sin(9280*t)+.29*sin(15650*t))*.38*exp(-2.8*t)
		bytes.append(roundi(clampf(a,-1,1)*126)&255)
	wave.format=AudioStreamWAV.FORMAT_8_BITS
	wave.mix_rate=22050
	wave.data=bytes
	var p=AudioStreamPlayer.new()
	p.stream=wave
	p.volume_db=-6
	add_child(p)
	return p

func seated(inside,swap):
	car.driver.visible=inside
	car.lower_body.visible=inside
	car.passenger.visible=inside
	car.passenger_arm.visible=not swap
	car.other_arm.visible=not swap
	car.driver.position.x=.351 if swap else -.355
	car.passenger.position.x=-.355 if swap else .351
	car.lower_body.position.x=car.driver.position.x
	car.glass.get_child(4).visible=not swap
	for parts in car.arms:
		for j in range(1,6): parts[j].visible=inside

func begin(game):
	if not g: build(game)
	active=true
	g.state="campus"
	g.dragging=false
	g.scene_event.stop(g)
	g.fault.reset()
	g.radio.stop()
	g.crowd.pause_audio(true)
	g.crowd.hide()
	for entry in g.traffic: entry.model.hide()
	g.hud.hide()
	g.intro.show()
	yard=yards[g.way]
	g.road_frame.global_transform=yard.global_transform
	g.patrol_frame.global_transform=yard.global_transform
	start_x=car.position.x
	time=0.
	hits=0
	hp=MAX_HP
	guard=0.
	flinch=0.
	yell=0.
	rage=0.
	kick=Vector3.ZERO
	spark=0.
	car.rotation=Vector3.ZERO
	for a in actors:
		a[0].hide()
		a[1].rotation=Vector3.ZERO
		a[2].rotation=Vector3.ZERO
		for side in a[3]: side[2].rotation=Vector3.ZERO
	seated(true,false)
	hand.hide()
	show()
	step(0)

func reset():
	if not active: return
	if paused: pause_game()
	music.stop()
	music.cabinet.hide()
	shout.stop()
	wreck.clear_scene()
	for p in sounds: p.stop()
	yard.pose(0,0)
	active=false
	trigger=false
	shots.clear()
	for obj in flying: obj.hide()
	for layer in [panel,ending,track]: layer.hide()
	seated(true,false)
	car.glass.show()
	g.crowd.show()
	g.patrol.rotation.y=0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	hide()

func shot(eye,target,fov):
	g.camera.position=eye
	g.camera.look_at(to_global(target),global_basis.y)
	g.camera.fov=fov

func step(dt):
	if paused: return
	var old=time
	time+=dt
	yell=move_toward(yell,0,dt*(.85 if last_voice==3 else 1.57))
	match g.state:
		"campus": arrival(old,time)
		"battle": fight(dt)
		"skid": skid(old,time)
		"credits": credits(old,time)
	music.mix_scene(dt,g.state=="campus" and time>=4.84 and time<19.35,shout.playing)
	g.mirrors.follow()

func arrival(old,t):
	var close=smoothstep(1.34,3.8,t)
	yard.pose(close,smoothstep(13.15,13.94,t))
	car.position=Vector3(start_x*(1-smoothstep(0,.86,t)),.018,-18.42*(1-pow(1-minf(t/3.,1),2)))
	g.patrol.position=Vector3(.68,.018,18-20.38*(1-pow(1-minf(t/4.08,1),2)))
	g.patrol.rotation.y=-.12*close
	g.siren.volume_db=-17-54*smoothstep(3.38,4.7,t)
	g.engine.volume_db=-13-49*smoothstep(1,3,t)
	car.animate(t,maxf(0,12-4*t),0,0,false)
	if old<3.8 and t>=3.8:
		g.siren.stop()
		g.engine.stop()
		sounds[0].play()
		music.start_song()
	track.visible=t>=3.8 and t<13.2
	fill.visible=t>=4.84 and t<19.35
	fill.position=Vector3(.1,2.1,-13.75)
	if t<4.12:
		for i in 2:
			var a=actors[2+i]
			var s=i*2-1
			a[0].show()
			a[0].position=Vector3(s*(.55+5.33*(1-close)),.02,-5.95)
			a[0].rotation.y=PI-s*.7
			stand(2+i,t,sin(close*PI),close*14)
			for j in 2:
				var d=j*2-1
				arm(a[3][j],Vector3(d*.2,1.38,0),Vector3(d*.24,1.13,-.17),Vector3(d*.16,1.16,-.45))
				props[2+i][j].hide()
		if t<1.6: shot(Vector3(3.54,1.28,-15.08-t*2),car.position+Vector3(0,1.23,0),48)
		elif t<3.72: shot(Vector3(-1.9+.43*t,1.43,-12.1),Vector3(0,1.71,-4.5),43)
		else: deck_shot(t)
	elif t<4.84:
		deck_shot(t)
	elif t<19.35:
		seated(false,false)
		for i in 6: celebrate(i,t)
		if t<6.45:
			var u=smoothstep(4.84,6.6,t)
			shot(Vector3(.04+.09*u,1.139+.21*u,-15.51+.65*u),Vector3(0,1.1,-16.53),31+16*u)
		elif t<9.5:
			shot(Vector3(-.72+.35*(t-6.45),1.46,-13.1),Vector3(0,1.32,-15.52),30)
		elif t<13.2:
			var u=(t-9.5)/3.7
			shot(Vector3(-4.4+8.8*u,1.12+1.6*u,-11.08+sin(PI*u)*.94),Vector3(0,1.14,-16.29),45)
		else:
			var walk=clampf((t-13.55)/5.8,0,1)
			boss.show()
			boss.position=Vector3(.47-.47*walk,.018+.453*(1-smoothstep(1.45,2.7,walk*6.4)),-38.1+walk*6.4)
			boss.rotation.y=PI
			fill.position=boss.position+Vector3(-.84,2.2,1.38)
			var surprise=smoothstep(14.55,15.46,t)*(1-smoothstep(16.32,17.07,t))
			rage=smoothstep(16.4,17.6,t)
			if old<17.45 and t>=17.45: yell_at(3)
			foreman_pose(t,walk*15.,.51,surprise)
			if t<15.32: shot(Vector3(-1.1+(t-13.2)*.7,1.47,-31.12),Vector3(0,1.97,-37.4),42)
			elif t<17.12:
				shot(boss.position+Vector3(.42-.27*(t-15.32),1.58,1.27),boss.position+Vector3(0,1.47,0),36)
			else:
				var u=smoothstep(17.12,19.35,t)
				shot(boss.position+Vector3(-.32+.9*u,1.29-.17*u,1.78+u*.88),boss.position+Vector3(0,1.33,0),35+5*u)
	elif t<21.12:
		for a in actors: a[0].hide()
		seated(true,true)
		car.glass.hide()
		car.head.rotation.y=-.83*(1-smoothstep(19.92,20.87,t))
		car.driver_head.rotation.y=.72*(1-smoothstep(19.98,20.66,t))
		shot(car.position+Vector3(-.07+.088*(t-19.35),1.15,-.826),car.position+Vector3(0,1.114,0),55)
	else:
		seated(true,true)
		car.glass.show()
		g.engine.volume_db=-14
		g.engine.pitch_scale=1.5
		if not g.engine.playing: g.engine.play()
		actors[0][0].hide()
		actors[1][0].hide()
		angle=-PI*.5+(t-BELL)*1.12
		move_car(1.12)
		boss.show()
		boss.position=CENTER
		boss.look_at(to_global(car.position),global_basis.y)
		foreman_pose(t,0,.0)
		for i in range(2,6): student(i,t,true)
		shot(Vector3(-6,4.35-(t-21.12),-11.35),car.position.lerp(CENTER,.44)+Vector3.UP*.8,44)
		if t>=BELL: battle()

func deck_shot(t):
	var u=smoothstep(3.72,4.84,t)
	shot(car.position+Vector3(.164-.064*u,.86+.032*u,-.195-.07*u),car.position+Vector3(.13,.839,-.43),34)

func celebrate(i,t):
	var a=actors[i]
	if i>=2:
		student(i,t,false)
		return
	var p=[Vector2(-.54,-15.44),Vector2(.54,-15.44)][i]
	a[0].show()
	a[0].position=Vector3(p.x,.02,p.y)
	a[0].rotation.y=PI+signf(p.x)*(.22+.89*smoothstep(14,15,t))+.084*sin(5*t+i)
	var beat=sin(t*12.56+i)
	stand(i,t,.38,6.28*t+i)
	a[1].rotation.z=.055*beat
	# First toast and crunch land on the two halves of the opening lyric.
	var beat_time=7.39 if i%2 else 8.19
	var eat=smoothstep(.14,.90,cos((t-beat_time)*2.32+i/2*.9))
	a[2].rotation.x=eat*(.24 if i%2 else -.09)
	for j in 2:
		var s=j*2-1
		var snack=(i%2==1 and j==0) or (i%2==0 and j==1)
		var up=eat if snack else 0.
		var w=Vector3(s*.183,1.19,-.4).lerp(Vector3(s*.036,1.52,-.223 if i%2 else -.127),up)
		var e=Vector3(s*.32,1.09+.21*up,-.166)
		if i%2 and j:
			e=Vector3(.404,1.54+.1*beat,-.08)
			w=e+Vector3(.068,.232,-.13)
		arm(a[3][j],Vector3(s*.201,1.39,0),e,w)
		a[3][j][2].rotation.x=1.36
		props[i][j].show()
		props[i][j].rotation.x=-1.36+(.12 if not snack else up*(1.46 if i%2 else .72))

func student(i,t,sideline):
	var a=actors[i]
	var root=a[0]
	root.show()
	var phase=TAU*(t*1.94+i*.18)
	var beat=sin(phase)
	var sway=cos(phase*.5)
	var move=sin(phase*.25)
	var reacting=.0 if sideline else smoothstep(13.71+i*.12,14.4+i*.12,t)
	var p=[Vector2(-1.53,-15.55),Vector2(1.46,-15.43),Vector2(-2.22,-16.68),Vector2(2.29,-16.46)][i-2]
	if sideline:
		root.position=Vector3(-11+(i%2)*.82,.025,-21-(i-2)*1.36)
		root.rotation.y=-PI/2+.24*move
	else:
		root.position=Vector3(p.x+.092*move,.023,p.y+.13*sway)
		root.rotation.y=PI+signf(p.x)*(.56+.31*move+1.98*reacting)
	var dance=1.-reacting
	var bounce=maxf(0,beat)
	if i==5: root.position.y+=dance*.16*bounce
	stand(i,t,dance*(.19+.23*(i%2)),phase*.5)
	a[1].rotation=Vector3(-.17*reacting,.08*move,.095*sway*dance)
	a[2].rotation=Vector3(.115*beat*dance,.27*move,-.16*sway)
	for j in 2:
		var s=j*2-1
		var e=Vector3(.31*s,1.14,-.12)
		var w=Vector3(.23*s,1.32,-.34)
		props[i][j].visible=(j==0 and i in [3,4])
		match i:
			2: # Clapping
				e=Vector3(s*(.29+.082*beat),1.2,-.18)
				w=Vector3(s*(.073+.115*(1+beat)),1.39+.08*sway,-.414)
			3: # A toast, free hand on the hip
				if j==0:
					e=Vector3(-.42,1.52+.08*beat,-.055)
					w=e+Vector3(-.03,.22,-.13)
				else:
					e=Vector3(.407,1.14,.017)
					w=Vector3(.24,1.01,-.109)
			4: # Eating and pumping one fist
				if j:
					e=Vector3(.413,1.45+.13*sway,-.05)
					w=e+Vector3(.051,.22,-.1)
			5: # Jumping, arms alternating
				e=Vector3(.434*s,1.51+.135*beat*s,-.073)
				w=e+Vector3(.103*s,.19,-.125)
		e=e.lerp(Vector3(.266*s,1.127,-.11),reacting)
		w=w.lerp(Vector3(.212*s,1.086,-.387),reacting)
		arm(a[3][j],Vector3(s*.199,1.39,0),e,w)
		a[3][j][2].rotation.x=1.41 if i!=2 else 1.98
		props[i][j].rotation.x=-1.41+.13*sway

func yell_at(index):
	if index==last_voice and index!=3: index=(index+1)%3
	last_voice=index
	shout.stream=SHOUTS[index]
	shout.pitch_scale=randf_range(.92,1.09)
	shout.play()
	yell=1.

func foreman_pose(t,stride,walk,puzzled=0.):
	var a=actors[6]
	stand(6,t,walk,stride)
	var furious=maxf(rage,yell)
	var shrug=puzzled*.9
	var sway=sin(13*t)
	var punch=sin(21*t)*flinch
	a[1].rotation=Vector3(.34*flinch-.13*furious,.16*punch,.09*flinch*(1 if hits%2 else -1))
	a[2].rotation=Vector3(.15*yell-.05*rage,.28*puzzled*sin(t*4)+.17*flinch,.27*shrug-.14*punch)
	expression(t,puzzled,furious,yell)
	for j in 2:
		var s=j*2-1
		var e=Vector3(s*.329,1.113,-.026-s*.16*walk*cos(stride))
		var w=Vector3(s*.252,.896,-.193-s*.16*walk*cos(stride))
		e=e.lerp(Vector3(s*.392,1.18,-.081),shrug)
		w=w.lerp(Vector3(s*.597,1.33,-.264),shrug)
		var fist=furious if j==hits%2 else yell*.81
		e=e.lerp(Vector3(s*.388,1.401+.094*sway,-.219),fist)
		w=w.lerp(Vector3(s*.242,1.602+.11*sway,-.343),fist)
		e=e.lerp(Vector3(s*.292,1.27,-.239),guard)
		w=w.lerp(Vector3(s*.049,1.46,-.302),guard)
		arm(a[3][j],Vector3(s*.218,1.392,-.05*furious+.11*flinch),e,w)
		a[3][j][2].rotation=Vector3(.31+maxf(guard,maxf(fist,shrug))*2.37,0,-s*.92*shrug)

func overlay():
	panel=Control.new()
	pause_screen=Control.new()
	ending=Control.new()
	reticle=Control.new()
	track=Control.new()
	for layer in [panel,track,ending,pause_screen]:
		g.ui.add_child(layer)
		layer.hide()
	g.typeface(g.label(track,42,630,790,86,24,"♫    ВАЗ-2106     /     DJ БУТЫЛЫЧ    —    ГАЗЯВА",GOLD),g.condensed)
	g.slant(panel,363,21,554,75,12,"0b1019ed")
	g.typeface(g.label(panel,382,22,400,44,26,"МИХАЛЫЧ"),g.headline)
	count=g.typeface(g.label(panel,742,21,147,44,22,"",GOLD),g.condensed)
	count.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	g.box(panel,382,70,511,10,"484752")
	life=g.box(panel,382,70,511,10,"ff6643")
	feedback=g.typeface(g.label(panel,365,100,550,48,25,"",GOLD),g.headline)
	feedback.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	rage_label=g.typeface(g.label(panel,575,29,150,36,17,"ЯРОСТЬ","ff8a56"),g.condensed)
	g.slant(panel,369,602,542,57,10,"0b1019ed")
	g.slant(panel,369,602,273,57,10,"a5441c")
	current_item=g.typeface(g.label(panel,397,602,250,55,24),g.headline)
	next_item=g.typeface(g.label(panel,665,602,250,55,18,"","ede6da"),g.condensed)
	ready_line=g.box(panel,369,661,543,3,GOLD)
	var hint=g.label(panel,0,668,1280,48,17,"Мышь   Прицел      •      ЛКМ   Бросок      •      Esc   Пауза","f7f4eb")
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	reticle.position=Vector2(640,360)
	panel.add_child(reticle)
	for s in [-1,1]:
		g.box(reticle,s*12-5,-2,10,4,"141b22")
		g.box(reticle,-2,s*12-5,4,10,"141b22")
		g.box(reticle,s*12-4,-1,8,2,"fff2d6")
		g.box(reticle,-1,s*12-4,2,8,"fff2d6")
	g.box(reticle,-2,-2,4,4,GOLD)
	g.box(pause_screen,0,0,1280,720,"0b0d1abe")
	center_label(pause_screen,284,54,"ПАУЗА",GOLD)
	center_label(pause_screen,368,21,"ESC   /   ПРОДОЛЖИТЬ", "ffffff")
	g.box(ending,0,0,1280,720,"090b10")
	stamp=Control.new()
	ending.add_child(stamp)
	center_label(stamp,158,21,"П Т У   №  4 3      /      П Р А К Т И К А    П О    В О Ж Д Е Н И Ю","bbbcc1")
	center_label(stamp,246,61,"ПАРКОВКА", "f7f1df")
	var mark=Control.new()
	stamp.add_child(mark)
	mark.position=Vector2(640,387)
	mark.rotation=-.084
	for s in [-1,1]:
		g.box(mark,-143,40*s-2,286,4,"f65e43")
		g.box(mark,141*s-2,-42,4,84,"f65e43")
	g.typeface(g.label(mark,-95,-44,237,85,46,"НЕЗАЧЁТ","f65e43"),g.headline)
	retry=Control.new()
	ending.add_child(retry)
	center_label(retry,475,25,"К пересдаче допущено только дерево.",GOLD)
	center_label(retry,601,20,"R    НОВЫЙ ЗАЕЗД               P    ПОВТОРИТЬ ФИНАЛ","f4f3ec")

func center_label(layer,y,size,words,color):
	g.typeface(g.label(layer,0,y,1280,80,size,words,color),g.condensed).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER

func battle():
	g.state="battle"
	fill.show()
	g.intro.hide()
	track.hide()
	yard.pose(1,1)
	for a in actors: a[0].hide()
	boss.show()
	seated(true,true)
	car.driver.hide()
	car.glass.show()
	g.siren.stop()
	g.engine.volume_db=-17
	g.engine.pitch_scale=1.33
	if not g.engine.playing: g.engine.play()
	music.start_song()
	panel.show()
	time=0.
	angle=-PI*.5
	looking=Vector2.ZERO
	trigger=false
	cooldown=0.
	pose_time=2.
	feedback.text=""
	queued=randi_range(0,3)
	draw_item()
	Input.mouse_mode=mouse_look()
	fight(0)

func draw_item():
	selected=queued
	queued=(selected+randi_range(1,3))%4
	current_item.text=ITEMS[selected]
	next_item.text="ДАЛЬШЕ    "+ITEMS[queued]
	for i in 4: held[i].visible=i==selected

func move_car(rate):
	car.basis=Basis(Vector3.UP,-angle)
	car.position=CENTER-car.basis.x*RADIUS
	car.animate(time,rate*RADIUS,4.7+sin(time*2.7),0,false)
	car.head.rotation.y=-.21-.22*sin(1.7*time)
	g.engine.pitch_scale=1.05+rate*.32+.04*sin(time*6)

func orbit(dt):
	var rate=1.07+.165*sin(time*1.61)+.18*rage
	angle+=rate*dt
	move_car(rate)
	var dir=Vector2(
		int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),
		int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
	look(dir*dt*1.1)

func sight():
	var eye=car.transform*Vector3(.34,1.219+.008*cos(time*13),-.133)
	var view=Basis(Vector3.UP,-looking.x)*Vector3(1,-tan(looking.y+.038),0)
	shot(eye,eye+car.basis*view,48.5-.85*spark)
	g.camera.rotate_object_local(Vector3.BACK,.009*cos(time*3.1)+.016*spark*sin(42*time))

func fight(dt):
	pose_time+=dt
	spark=move_toward(spark,0,dt*4.5)
	rage=.24+.76*(1.-float(hp)/MAX_HP)
	orbit(dt)
	var wave=fmod(time,6.6)
	var charge=smoothstep(1.1,2.14,wave)*(1.-smoothstep(2.26,3.54,wave))
	guard=smoothstep(4.54,4.81,wave)*(1-smoothstep(5.31,5.62,wave))
	flinch=move_toward(flinch,0,dt*2.69)
	kick=kick.move_toward(Vector3.ZERO,dt*1.42)
	var footwork=Vector3(sin(time*1.13)*1.39,0,1.32*sin(time*.78))
	boss.position=CENTER+footwork.lerp(-car.basis.x*(1.93+.63*rage),charge)+kick
	boss.look_at(to_global(car.position),global_basis.y)
	fill.position=boss.position-boss.basis.z*1.35+Vector3.UP*2.12
	foreman_pose(time,time*(7.2+rage),.41+.36*charge)
	for i in range(2,6): student(i,time,true)
	cooldown=maxf(0,cooldown-dt)
	feedback.modulate.a=maxf(0,feedback.modulate.a-dt*1.8)
	if trigger and cooldown<=0: toss()
	ready_line.size.x=543*(1-clampf(cooldown/reload_time,0,1))
	# Follow through with an empty hand before drawing the next object.
	var release=smoothstep(0,.104,pose_time)
	var lower=smoothstep(.094,.202,pose_time)
	var raise_up=1.-smoothstep(0,.19,cooldown)
	var palm=Vector3(.267+.008*cos(5*time),-.141+.007*sin(time*6),-.55)
	var pos=palm.lerp(Vector3(.121,-.059,-.71),release).lerp(Vector3(.213,-.49,-.41),lower).lerp(palm,raise_up)
	# Keep the hand inside the cabin and the thrown object at world scale.
	var grip_basis=Basis.from_euler(Vector3(-.2-.84*(release-lower),-.4,.29))
	hand.transform=g.camera.transform*Transform3D(grip_basis.scaled(Vector3.ONE*.475),pos*.51)
	hand.show()
	held[selected].visible=pose_time>.194
	for obj in shots.duplicate():
		obj.age+=dt
		var u=minf(1,obj.age/FLIGHT[obj.id])
		obj.node.position=obj.origin.lerp(obj.target,u)+Vector3.UP*(u*(1-u)*1.5)
		obj.node.rotate_object_local(Vector3(1,.15,.4).normalized(),dt*16)
		if u<1: continue
		shots.erase(obj)
		obj.node.hide()
		var p=obj.target-boss.position
		var hit=Vector2(p.x,p.z).length() < (.87 if obj.id==2 else .65) and p.y>=-.06 and p.y<1.96
		if hit and guard<.7:
			var dealt=mini(hp-5,DAMAGE[obj.id])
			hp-=dealt
			hits+=1
			flinch=1.
			spark=1.
			kick+=.33*boss.basis.z
			sounds[2].play()
			yell_at(3 if hits%5==0 else randi_range(0,2))
			feedback.text="ПОПАДАНИЕ   −%d" % dealt
		elif hit:
			feedback.text="БЛОК"
			sounds[0].play()
		else: feedback.text="МИМО"
		feedback.modulate.a=1.3
		if hp<=10:
			start_skid()
			break
	life.size.x=511.*hp/MAX_HP
	count.text="%d  /  %d" % [hp,MAX_HP]
	rage_label.visible=hp<=MAX_HP/2
	reticle.scale=Vector2.ONE*(1.+.5*spark)

func toss():
	var cam=g.camera
	var ray=-cam.basis.z
	var depth=(boss.position-cam.position).dot(ray)
	var obj=flying[selected]
	obj.transform=cam.transform*Transform3D(Basis.IDENTITY,Vector3(.115,-.054,-.41))
	obj.show()
	shots.append({"node":obj,"origin":obj.position,"target":cam.position+ray*depth,"age":0.,"id":selected})
	reload_time=RELOAD[selected]
	cooldown=reload_time
	pose_time=0.
	draw_item()
	held[selected].hide()
	sounds[1].play()

func start_skid():
	trigger=false
	g.state="skid"
	car.driver.show()
	car.glass.get_child(4).show()
	hand.hide()
	panel.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	for obj in flying: obj.hide()
	shots.clear()
	time=0.
	tangent=acos(-RADIUS/11.)
	exit_time=fposmod(tangent-angle,TAU)/2.
	if exit_time<.68: exit_time+=PI
	g.engine.volume_db=-9
	wreck.begin()

func skid(old,t):
	var u=t-exit_time
	if u<0:
		angle=tangent+2.*u
		move_car(2.)
		flinch=move_toward(flinch,0,.04)
		foreman_pose(t,0,.0)
		boss.look_at(to_global(car.position),global_basis.y)
		if u<-.84:
			var view=car.position+car.basis*Vector3(-3.29,1.06,5.62)
			shot(view,car.position+Vector3.UP*.81,53)
		else:
			var eye=car.transform*Vector3(.23,1.22,.013)
			shot(eye,eye+car.basis*Vector3(-.32-.55*smoothstep(-.84,-.19,u),-.12,-1),71)
			g.camera.rotate_object_local(Vector3.BACK,.06*sin(12*u))
			car.head.rotation.y=-.97*smoothstep(-.84,-.41,u)
			car.animate(t,14,-6.,.4,false)
		return
	if old<exit_time: sounds[3].play()
	var b=Basis(Vector3.UP,-tangent)
	var elapsed=u-.68
	var d=minf(u/.68,1.)
	var offset=6.35*(1.36*d-.36*d*d)-.21*smoothstep(.03,.24,elapsed)
	car.position=CENTER-b.x*RADIUS-b.z*offset
	car.basis=Basis(Vector3.UP,-tangent-.31*sin(PI*d)+.084*smoothstep(0,.23,elapsed))
	car.rotate_object_local(Vector3.RIGHT,-.071*sin(PI*smoothstep(0,.24,elapsed)))
	car.animate(t,14*(1-d*d),-7,1. if elapsed>=0 else .19,false)
	if elapsed<-.365:
		var eye=car.transform*Vector3(.25,1.25,-.06)
		shot(eye,Vector3(11,1.24,-23),73-21*u)
	else:
		var shake=exp(-maxf(0,elapsed)*9.) if elapsed>=0 else 0.
		var eye=Vector3(14.1-u*1.9,1.22+.42*u,-29.3+1.63*u)
		eye+=Vector3(sin(t*81),cos(t*63),0)*.171*shake
		shot(eye,car.position.lerp(Vector3(11,0,-23),.46)+Vector3.UP*.88,47-10*u+7*shake)
		g.camera.rotate_object_local(Vector3.BACK,.04*sin(u*8)+.06*shake)
	if old<exit_time+.68 and elapsed>=0:
		g.crash.play()
		g.engine.stop()
		music.stop()
		car.damage.hit(-1,94,0)
		car.damage.hit(1,88,0)
	wreck.animate(u,b)
	if elapsed>=.29:
		g.state="credits"
		time=0.
		ending.show()
		stamp.hide()
		retry.hide()

func credits(old,t):
	if old<1.43 and t>=1.43: sounds[4].play()
	stamp.visible=t>=1.43
	retry.visible=t>=3.28

func pause_game():
	paused=not paused
	trigger=false
	pause_screen.visible=paused
	for p in [g.siren,g.engine,music,shout,g.crash]+sounds: p.stream_paused=paused
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused or g.state!="battle" else mouse_look()

func control(e):
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode==KEY_ESCAPE and g.state!="credits":
		pause_game()
		return
	var mouse=e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT
	var key=e is InputEventKey and not e.echo
	if paused:
		if mouse and e.pressed: pause_game()
		return
	if g.state=="credits":
		if key and e.pressed and e.physical_keycode==KEY_P: g.try_finale()
		elif mouse and e.pressed and retry.visible and e.position.y>564:
			if e.position.x>640: g.try_finale()
			else: g.start()
		return
	if g.state=="campus":
		if (mouse or (key and e.physical_keycode==KEY_SPACE)) and e.pressed: battle()
		return
	if g.state!="battle": return
	if e is InputEventMouseMotion:
		look(e.relative*.0021*g.sensitivity)
	if mouse or (key and e.physical_keycode==KEY_SPACE):
		trigger=e.pressed
		if trigger and mouse and OS.has_feature("web") and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		if trigger and cooldown<=0: toss()

func mouse_look():
	return Input.MOUSE_MODE_HIDDEN if OS.has_feature("web") else Input.MOUSE_MODE_CAPTURED

func look(delta):
	looking=(looking+delta).clamp(Vector2(-.66,-.32),Vector2(.66,.38))
	sight()
