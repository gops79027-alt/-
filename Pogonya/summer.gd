extends RefCounted

var leaves = SphereMesh.new()
var greenery = ShaderMaterial.new()
var seedling = RandomNumberGenerator.new()
var crowns = []

func _init():
	seedling.seed = 612
	leaves.radial_segments = 8
	leaves.rings = 4
	greenery.shader = preload("res://foliage.gdshader")

func cluster(center,scale,tint):
	crowns.append([Transform3D(Basis(Vector3.UP,seedling.randf_range(0,PI)).scaled_local(scale),center),tint])

func tree(game,x,z,h):
	var rng = seedling
	var birch = rng.randf()<0.46
	var bark = "c1bba7" if birch else "69533e"
	game.block(x,h/2,z,0.265,h,0.275,bark)
	if birch:
		for j in 6:
			game.block(x,0.38+j*0.58,z,0.286,rng.randf_range(0.04,0.135),0.29,"484339")
	var tint = Color(["50702f","375f3d","577638","305e43","6e8236"][rng.randi_range(0,4)])
	for j in 8:
		var a = j*TAU/7.0
		var r = rng.randf_range(1.0,1.66) if j<7 else 0
		var w = rng.randf_range(2.35,4.35)
		var dy = rng.randf_range(-0.49,0.8) if j<7 else 1.61
		var pos = Vector3(x+r*cos(a),h+dy,z+r*sin(a))
		var color = tint.lightened(0.075*maxf(0,dy)) if dy>0 else tint.darkened(0.16)
		cluster(pos,Vector3(w,w*rng.randf_range(1.04,1.69),w),color)
	for j in 5:
		var a = j*1.257+1.12
		var point = Vector3(x+2.36*cos(a),h-.54+.76*sin(a*2),z+2.36*sin(a))
		cluster(point,Vector3(2.15,2.33,2.2),tint.darkened(.16))
	for s in [-1,1]:
		game.block(x+s*0.633,h-1,z,0.16,2.1,0.15,bark,s*0.68)

func garden(game,x,z):
	for j in 6:
		var v = Vector3(x+seedling.randf_range(-0.3,0.3),0.39,z+j*1.12)
		cluster(v,Vector3(1.7,seedling.randf_range(1.16,1.84),1.83),Color("485e29").lightened(j%3*0.031))
		for k in 3:
			var p = v+Vector3(-signf(x)*0.66,0.38,seedling.randf_range(-0.47,0.47))
			game.block(p.x,p.y,p.z,0.106,0.082,0.13,["ffcb33","fff0e4","f26647"][k])

func finish(section):
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = leaves
	mm.instance_count = crowns.size()
	for i in crowns.size():
		mm.set_instance_transform(i,crowns[i][0])
		mm.set_instance_color(i,crowns[i][1])
	var instance = MultiMeshInstance3D.new()
	instance.multimesh = mm
	instance.material_override = greenery
	instance.visibility_range_end = 180.0
	section.add_child(instance)
	crowns.clear()

func reflection(car):
	var view = SubViewport.new()
	view.size = Vector2i(320,160)
	view.world_3d = car.get_world_3d()
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	view.positional_shadow_atlas_size = 0
	car.add_child(view)
	var lens = Camera3D.new()
	view.add_child(lens)
	lens.fov = 80
	lens.far = 105
	lens.cull_mask = 1
	var mount = RemoteTransform3D.new()
	car.add_child(mount)
	mount.position = Vector3(0,1.0,-1.57)
	mount.rotation.x = deg_to_rad(18)
	mount.remote_path = mount.get_path_to(lens)
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://lacquer.gdshader")
	mat.set_shader_parameter("reflected",view.get_texture())
	car.damage.panel.layers = 4
	car.damage.panel.material_override = mat
