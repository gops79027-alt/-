extends RefCounted

const Route = preload("res://route.gd")
const WHEELBASE = 2.42
const STEER_ANGLE = 0.155
const GRIP = 16.8
const EXIT_X = Route.EXTENT
var entry = Route.ENTRY
var hub = Transform3D.IDENTITY
const PATROL_TURN_SPEED = 13.5
var active = false
var pos = Vector2.ZERO # right, forward in metres from the intersection centre
var yaw = 0.0
var wheel = 0.0
var blocked = false

var load_factor = 0.0
var yaw_rate = 0.0

func enter(route,x,progress,lateral_speed=0.0,speed=0.0):
	entry = route.next_entry()
	hub = route.mounts[route.choices.size()+1].transform
	active = true
	pos = Vector2(x, progress-entry-Route.RADIUS)
	yaw = clampf(atan2(lateral_speed,maxf(speed,1.0)),-0.20,0.20)
	yaw_rate = 0
	load_factor = 0
	wheel = clampf(lateral_speed/8.0,-1,1)
	blocked = false

# Steering changes curvature. With the wheel centred the car keeps its heading.
func drive(dt,speed,steer):
	var travel = speed*dt
	wheel = move_toward(wheel,steer,dt*(6 if steer*wheel>=0 and steer!=0 else 13))
	# Bicycle steering with a lateral grip limit. Excess speed widens the arc.
	var requested = speed*tan(STEER_ANGLE*wheel)/WHEELBASE
	var max_rate = GRIP/maxf(0.1,speed)
	var target = clampf(requested,-max_rate,max_rate)
	yaw_rate = lerpf(yaw_rate,target,1-exp(-dt*12.5)) if speed>0.1 else 0.0
	load_factor = clampf(yaw_rate*speed/GRIP,-1,1)
	var next = clampf(yaw+dt*yaw_rate,-1.84,1.84)
	var mid = (yaw+next)*0.5
	pos += Vector2(sin(mid),cos(mid))*travel
	yaw = next
	# Oriented front corners against the face and ends of the barricade.
	var nose = pos+Vector2(sin(yaw),cos(yaw))*2.2
	var corner = Vector2(cos(yaw),-sin(yaw))*0.9
	for p in [nose,nose-corner,nose+corner]:
		if absf(p.x)<=7.38 and p.y>=8.22: blocked = true
	return absf(pos.x)>=EXIT_X

func pose(progress):
	var body = Transform3D(Basis(Vector3.UP,-yaw),Vector3(pos.x,0,-pos.y))
	return hub*body.translated_local(Vector3(0,0,progress))

# Map actual position onto the route counter, without constraining the car
# to the target curve. The patrol and distant traffic still use road metres.
func progress():
	var x = absf(pos.x)
	if x>=Route.RADIUS: return entry+Route.ARC+x-Route.RADIUS
	var forward = clampf(1+pos.y/Route.RADIUS,0,1)
	var across = x/Route.RADIUS
	return entry+forward*Route.RADIUS+across*(Route.ARC-forward*Route.RADIUS)

func lateral():
	if pos.y>=0: return pos.y
	var inner = Vector2(maxf(0,Route.RADIUS-absf(pos.x)),maxf(0,Route.RADIUS+pos.y))
	return maxf(0,Route.RADIUS-inner.length())
