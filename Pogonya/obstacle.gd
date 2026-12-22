extends RefCounted

# X is lateral velocity, Y is forward velocity in metres per second.
var model: Node3D
var spawn: Vector3
var cruise: float
var car: bool
var velocity: Vector2
var spin: float
var lift: float
var air_speed: float
var tip: float
var tip_rate: float
var struck: bool
var touching: bool

func _init(node: Node3D, speed: float):
	model = node
	spawn = node.position
	cruise = speed
	car = cruise > 0
	reset()

func reset():
	model.position = spawn
	model.rotation = Vector3.ZERO
	velocity = Vector2(0,cruise)
	spin = 0
	lift = 0
	air_speed = 0
	tip = 0
	tip_rate = 0
	struck = false
	touching = false
	model.visible = spawn.z > -230

func step(dt: float, distance: float):
	model.position += Vector3(velocity.x,0,-velocity.y)*dt
	var ahead = -model.position.z-distance
	model.visible = ahead > -110 and ahead < 230
	if not struck: return
	# Sliding tyres brake harder sideways. Plastic barricades tumble and bounce.
	var friction = 1.0 if car or lift<=0 else 0.12
	velocity.x = move_toward(velocity.x,0,dt*friction*(8 if car else 11))
	velocity.y = move_toward(velocity.y,0,dt*friction*(6 if car else 15))
	model.rotation.y += spin*dt
	spin = move_toward(spin,0,dt*friction*(2.5 if car else 6))
	var limit = 5.85 if car else 5.48
	if absf(model.position.x) > limit:
		model.position.x = signf(model.position.x)*limit
		if model.position.x*velocity.x > 0:
			velocity.x *= -0.24
			spin *= -0.46
	if car:
		model.rotation.z = clampf(-velocity.x*0.009,-0.09,0.09)
		model.position.y = absf(sin(model.rotation.z))*1.02
	else:
		air_speed -= 12.5*dt
		lift += air_speed*dt
		if lift<=0:
			lift = 0
			air_speed = -air_speed*0.32 if air_speed < -1.0 else 0.0
		tip = minf(PI/2,tip+tip_rate*dt)
		model.rotation.x = -tip
		# The feet extend half a metre either side of the tipping axis.
		model.position.y = lift + 0.5*sin(tip)

func half_size() -> Vector2:
	var w = 1.04 if car else 1.675
	var d = 2.22 if car else 0.48+0.38*sin(tip)
	var c = absf(cos(model.rotation.y))
	var s = absf(sin(model.rotation.y))
	return Vector2(w*c+d*s,d*c+w*s)

# Return the severity and direction of a new contact only. A resting overlap
# is separated without repeatedly charging HP on every physics tick.
func contact(player: Vector3, motion: Vector2) -> Vector2:
	var offset = Vector2(model.position.x-player.x,player.z-model.position.z)
	if absf(offset.y)>6:
		touching = false
		return Vector2.ZERO
	var overlap = half_size()+Vector2(0.90,2.14)-offset.abs()
	if overlap.x<=0 or overlap.y<=0:
		if minf(overlap.x,overlap.y)<-0.8: touching = false
		return Vector2.ZERO
	var direction = signf(offset.x)
	if absf(offset.x)<0.04:
		direction = -1.0 if player.x>0 else 1.0
	var relative = motion-velocity
	# A shallow corner strike can cross the front plane within one tick.
	var front = overlap.y<=overlap.x or (relative.x*direction<=0.05 and relative.y*signf(offset.y)>0.05 and not touching)
	if front:
		model.position.z -= signf(offset.y)*overlap.y
	else:
		model.position.x += direction*overlap.x
	if touching: return Vector2.ZERO
	var closing = relative.y*signf(offset.y) if front else relative.x*direction
	if closing<=0.05: return Vector2.ZERO
	touching = true
	struck = true
	var strength = clampf((closing+0.18*relative.length())/42.0,0.08,1.0)
	if front:
		strength *= lerpf(0.48,1.0,clampf(overlap.x/1.45,0,1))
		velocity.y += relative.y*(0.78 if car else 0.91)
	else:
		velocity.y += relative.y*0.27
	velocity.x = direction*(3.5+strength*(5.2 if car else 9.0))
	spin = -direction*(0.6+strength)*(1.02 if car else 2.7)
	if not car:
		air_speed = 1.4+strength*2.7
		tip_rate = 2.5+strength*3.1
	return Vector2(direction,strength)
