extends Node3D
# All three feeds share the live world. Only the reflective faces occupy layer 2.
const GLASS_LAYER = 2
var feeds = []

func _ready():
	var car = get_parent()
	car.box(-0.024,1.405,-0.397,0.065,0.024,0.068,"16171b")
	car.link(Vector3(-0.024,1.402,-0.397),Vector3(-0.02,1.338,-0.434),0.022,"17171b")
	car.oval(-0.02,1.338,-0.434,0.04,0.04,0.04,"303139")
	car.flush(self,true)
	make(0,Vector3(-0.02,1.328,-0.403),Vector3(0.081,-0.305,0),Vector2(0.288,0.084))
	for s in [-1,1]:
		var origin = Vector3(s*0.971,1.04,-0.596)
		car.box(s*0.813,0.909,-0.62,0.084,0.042,0.141,"17191d")
		car.link(Vector3(s*0.819,0.91,-0.636),Vector3(s*0.93,0.97,-0.635),0.038,"1a1b22")
		car.link(Vector3(s*0.93,0.966,-0.635),Vector3(s*0.955,1.028,-0.627),0.029,"979999")
		car.flush(self)
		make(s,origin,Vector3(-0.137,0.337 if s<0 else -0.625,0),Vector2(0.221,0.134))

func perimeter(size,r,z):
	var points = []
	for corner in 4:
		var a = corner*PI/2
		var c = Vector2.from_angle(a+PI/4).sign()*(size/2-Vector2.ONE*r)
		for j in 9:
			var p = c+Vector2.from_angle(a+PI*j/16)*r
			points.append(Vector3(p.x,p.y,z))
	return points

func shell(pivot,size,rad):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev
	# Rolled lip, bright edge and a matte black tapered housing.
	for ring in [[0,0,"161820"],[0.004,0.003,"34353b"],[0.006,0.003,"959b9e"],[0.011,-0.002,"292b32"],[0.011,-0.019,"16181d"],[-0.001,-0.036,"20212a"],[-0.016,-0.043,"16171c"]]:
		var outline = perimeter(size+Vector2.ONE*2*ring[0],maxf(rad+ring[0],0.004),ring[1])
		if prev:
			for i in outline.size():
				var j = (i+1)%outline.size()
				for pt in [prev[i],prev[j],outline[i],prev[j],outline[j],outline[i]]:
					st.set_color(Color(ring[2]))
					st.add_vertex(pt)
		prev = outline
	for i in prev.size():
		for pt in [Vector3(0,0,-0.043),prev[i],prev[(i+1)%prev.size()]]:
			st.set_color(Color("202128"))
			st.add_vertex(pt)
	var body = MeshInstance3D.new()
	body.mesh = st.commit()
	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	body.material_override = mat
	pivot.add_child(body)

func make(side,origin,angles,size):
	var middle = side==0
	var pivot = Node3D.new()
	add_child(pivot)
	pivot.position = origin
	pivot.rotation = angles
	var r = 0.015 if middle else 0.021
	shell(pivot,size,r)
	var view = SubViewport.new()
	view.size = Vector2i(516,150) if middle else Vector2i(252,152)
	view.world_3d = get_world_3d()
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	view.positional_shadow_atlas_size = 0
	add_child(view)
	var lens = Camera3D.new()
	view.add_child(lens)
	lens.cull_mask = 1
	lens.far = 105 if middle else 70
	lens.near = 1.94 if middle else 0.075
	lens.fov = 16.8 if middle else 30.0
	feeds.append([view,lens,origin,side])
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points = perimeter(size,r,0.0004)
	for i in points.size():
		for pt in [Vector3.ZERO,points[(i+1)%points.size()],points[i]]:
			# A rear-facing camera looks toward +Z. Reverse its horizontal axis.
			st.set_uv(Vector2(0.5-pt.x/size.x,0.5-pt.y/size.y))
			st.add_vertex(pt)
	var face = MeshInstance3D.new()
	face.mesh = st.commit()
	face.layers = GLASS_LAYER
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glass = StandardMaterial3D.new()
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.disable_fog = true
	glass.albedo_texture = view.get_texture()
	glass.albedo_color = Color("f0f8ff")
	face.material_override = glass
	pivot.add_child(face)

func follow():
	for feed in feeds:
		var lens = feed[1]
		var side = feed[3]
		lens.global_position = to_global(feed[2])
		lens.global_basis = global_basis * Basis.from_euler(Vector3(-0.036 if side==0 else -0.09,PI+side*0.242,0))
