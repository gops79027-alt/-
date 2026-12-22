extends Node3D
# Local +X is the tree side of the school yard.
var puffs=[]
var pieces=[]
var marks=[]
const TREE=Vector3(11,0,-23)

func build(g):
	var car=g.hero
	var rng=RandomNumberGenerator.new()
	rng.seed=2106
	for i in 14:
		var cloud=MeshInstance3D.new()
		cloud.mesh=QuadMesh.new()
		cloud.material_override=ShaderMaterial.new()
		cloud.material_override.shader=preload("res://vapour.gdshader")
		cloud.material_override.set_shader_parameter("grain",g.street.get_shader_parameter("grain"))
		cloud.material_override.set_shader_parameter("seed",i*.56)
		cloud.material_override.set_shader_parameter("tint",Vector3(.8,.783,.72))
		cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cloud)
		puffs.append(cloud)
	for i in 36:
		var piece=Node3D.new()
		add_child(piece)
		var c=["e8bf81","58bcd9","e3daca","ffb935","7d9637"][i%5]
		car.box(0,0,0,.033,.044,rng.randf_range(.046,.18),c)
		car.flush(piece)
		pieces.append([piece,Vector3(rng.randf_range(-6.,5.),rng.randf_range(1.,9.),rng.randf_range(-10.,5.))])
	for i in 2:
		var mark=Node3D.new()
		add_child(mark)
		car.box(0,0,0,.18,.004,1.,"323337")
		car.flush(mark)
		marks.append(mark)
	clear_scene()

func begin():
	for n in get_children(): n.hide()
	show()

func clear_scene():
	hide()

func animate(t,b):
	var d=6.35*(1.36*minf(1,t/.68)-.36*pow(minf(1,t/.68),2))
	for j in 2:
		var mark=marks[j]
		mark.show()
		mark.position=TREE+b*Vector3((2*j-1)*.71,.022,9.43-.5*d)
		mark.basis=b.scaled_local(Vector3(1,1,maxf(.001,d)))
	for i in puffs.size():
		var age=t-.041*i
		if age<0: continue
		var puff=puffs[i]
		puff.show()
		puff.position=TREE+b*Vector3((i%2*2-1)*(.78+age*.72),.24+.95*age,9.6-i*.403)
		puff.look_at(get_viewport().get_camera_3d().global_position)
		puff.scale=Vector3.ONE*(.64+age*2.14)
		puff.material_override.set_shader_parameter("age",age)
	var u=t-.68
	if u<0: return
	for part in pieces:
		part[0].show()
		part[0].position=TREE+Vector3.UP*(.79-4.9*u*u)+part[1]*u
		part[0].rotation=part[1]*(u*3.)
