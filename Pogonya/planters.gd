extends RefCounted

# The curb is at 6.5 m. The outer stripe is at 9.0 m.
const CENTER = 7.98
const WIDTH = 2.12
const DEPTH = 0.96
const CONTACT = CENTER-WIDTH/2-0.90
const FRONT = 2.2+DEPTH/2
var rows = {0:[],1:[]}
var last_hit = -1.0

func setup(game):
	var template = Node3D.new()
	for s in [-1,1]: make(game,s*CENTER)
	game.bake(template)
	for road in [0,-1,1]:
		var positions = rows[abs(road)]
		if positions.is_empty():
			var crossings = game.crowd.CROSSINGS if road==0 else game.crowd.exits
			var start = 10.0 if road==0 else 738.0
			for i in crossings.size():
				var stop = crossings[i]-20.0
				if stop>start:
					var spans = maxi(1,ceili((stop-start)/50.0))
					for j in range(1,spans+1): positions.append(lerpf(start,stop,float(j)/spans))
				start = crossings[i]+20.0
				if start< (686 if road==0 else game.GOAL-12): positions.append(start)
			for entry in game.route.entries:
				positions = positions.filter(func(d): return d<entry-14 or d>entry+game.Route.EXIT_DISTANCE+9)
			rows[abs(road)] = positions
		for d in positions:
			var segment = template.duplicate()
			game.route.mounts[game.route.leg(d)].add_child(segment)
			segment.transform = game.route.local_frame(d,road)
	template.free()

func make(game,x):
	game.block(x,0.19,0,WIDTH-0.22,0.19,DEPTH-0.23,"585b5c")
	game.block(x,0.51,0,WIDTH-0.07,0.57,DEPTH-0.06,"adaba2")
	game.block(x,0.815,0,WIDTH,0.125,DEPTH,"d6d3c7")
	game.block(x,0.885,0,WIDTH-0.22,0.022,DEPTH-0.17,"543e33")
	for s in [-1,1]:
		game.block(x+s*0.794,0.545,0.458,0.253,0.324,0.03,"df471f")
		game.block(x+s*0.794,0.545,0.48,0.257,0.112,0.018,"fff6d8")
	for i in 7:
		var px = x-0.78+i*0.26
		var h = 0.19+0.066*sin(i*2.7)
		game.block(px,0.89+h*0.5,sin(i)*0.07,0.29,h,0.53,"496d32" if i%2 else "669437")
		for s in [-1,1]:
			game.block(px+0.07*s,0.91+h,s*0.171,0.113,0.096,0.101,["ffb534","fff6d7","ec5339"][i%3])

func constrain(game,previous_distance):
	if game.junction.active: return
	var x = absf(game.hero.position.x)
	if x<=CONTACT or x>=game.VERGE+game.HALF_WIDTH: return
	for d in rows[abs(game.way)]:
		if absf(game.distance-d)>FRONT: continue
		var direction = signf(game.hero.position.x)
		var frontal = previous_distance<=d-FRONT+0.002 and x>CONTACT+0.07
		if d!=last_hit:
			last_hit = d
			var force = clampf(game.speed/39.0,0,1)
			var loss = roundi(7+force*(14 if frontal else 6))
			game.take_damage(mini(loss,game.hp),direction)
			game.impact = 0.38+force*0.27
			game.gap -= 3.5+4*force
			game.speed *= 0.43 if frontal else 0.77
			game.shove = -direction*(9.6 if frontal else 4.7)
			game.side = -direction*2
			game.crash.volume_db = -4
			game.crash.pitch_scale = 0.74
			game.crash.play()
		# Hold the bumper at the face until the rebound clears the inner corner.
		if frontal:
			game.distance = d-FRONT
		else:
			game.hero.position.x = direction*CONTACT
			if game.side*direction>0: game.side = 0
		return
