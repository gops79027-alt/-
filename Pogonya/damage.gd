extends Node3D

# Buckled bonnet plus cracks fixed to the sloping windscreen.
var panel = MeshInstance3D.new()
var cracks = Node3D.new()
var dents: Array[Vector3] = []
var metal = StandardMaterial3D.new()
var glass = StandardMaterial3D.new()
var rng = RandomNumberGenerator.new()

func _init():
	add_child(panel)
	add_child(cracks)
	metal.albedo_color = Color("109dcc")
	metal.roughness = 0.47
	metal.cull_mode = BaseMaterial3D.CULL_DISABLED
	panel.material_override = metal
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.85,0.94,1.0,0.66)
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	reset()

func reset():
	rng.seed = 2106
	dents.clear()
	for node in cracks.get_children():
		cracks.remove_child(node)
		node.queue_free()
	rebuild()

func hit(side: float, amount: int, hp: int):
	var x = side*rng.randf_range(0.19,0.57)
	dents.append(Vector3(x,rng.randf_range(0.43,0.86),amount/100.0))
	rebuild()
	if hp<=85 and cracks.get_child_count()<6:
		crack(side,1.0-hp/100.0)

func height_at(x: float, t: float) -> float:
	var deformation = 0.0
	for d in dents:
		var dx = (x-d.x)*3.3
		var dz = (t-d.y)*4.3
		var crease = absf(dz+dx*0.54)
		deformation += d.z*exp(-dx*dx-dz*dz*0.46)*(0.58-0.91*exp(-crease*6.0))
	var weight = smoothstep(0.02,0.32,t)*smoothstep(0.0,0.11,0.74-absf(x))
	return 0.897-0.04*t+clampf(deformation,-0.021,0.141)*weight

func rebuild():
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const W = 36
	const H = 28
	for j in H+1:
		var t = j/float(H)
		for i in W+1:
			var x = lerpf(-0.74,0.74,i/float(W))
			st.add_vertex(Vector3(x,height_at(x,t),-0.885-1.18*t))
			if i<W and j<H:
				var k = j*(W+1)+i
				for idx in [k,k+W+1,k+1,k+1,k+W+1,k+W+2]:
					st.add_index(idx)
	st.generate_normals()
	panel.mesh = st.commit()

func on_glass(p: Vector2) -> Vector3:
	return Vector3(p.x,p.y,-0.907+(p.y-0.89)*0.661)

func crack(side: float, severity: float):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Favour the perimeter of the glass so the driver can still see the road.
	var origin = Vector2(side*rng.randf_range(0.51,0.676),rng.randf_range(0.946,1.08))
	for i in 8:
		var p = origin
		var angle = TAU*i/8+rng.randf_range(-0.24,0.24)
		var count = rng.randi_range(3,8)
		for j in count:
			var v = Vector2.from_angle(angle+rng.randf_range(-0.48,0.48))
			var q = p+v*rng.randf_range(0.008,0.03)*(0.75+severity)
			if absf(q.x)>0.716 or q.y<0.92 or q.y>1.376: break
			var w = v.orthogonal()*(0.0016-0.001*j/count)
			for vertex in [p-w,p+w,q+w,p-w,q+w,q-w]:
				st.add_vertex(on_glass(vertex))
			p = q
	var chip = MeshInstance3D.new()
	chip.mesh = st.commit()
	chip.material_override = glass
	chip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cracks.add_child(chip)
