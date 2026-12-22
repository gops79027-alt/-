extends Node3D
# Top and bottom anodized finishes, in reference-sheet order.
const COLORS = [
	["ffe594","956cc9"],["f6f7fa","bbbfc7"],["fab2fa","11b3a5"],
	["98ddff","facbe6"],["ecd0ff","b06df5"],["379276","106a50"],
	["ffe6c5","e97938"],["558de4","223160"],["ff656c","fc3e56"],["404046","15151c"]]
const TIP = Vector3(0,0.075,0)
var shell = ShaderMaterial.new()
var led = StandardMaterial3D.new()
var led_node = MeshInstance3D.new()
var color_id = 0

func paint(id):
	color_id = id
	shell.set_shader_parameter("finish_type",id)
	shell.set_shader_parameter("top_tint",Color(COLORS[id][0]))
	shell.set_shader_parameter("bottom_tint",Color(COLORS[id][1]))

func finish(col,metal=0.0,rough=0.31):
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(col)
	material.metallic = metal
	material.roughness = rough
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material

func section(rows,mat):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N = 24
	for j in rows.size():
		var r = rows[j]
		for i in N:
			var a = TAU*i/N
			var x = cos(a)
			var z = sin(a)
			var p = Vector3(signf(x)*pow(absf(x),0.48)*r[1],r[0],signf(z)*pow(absf(z),0.48)*r[2])
			st.add_vertex(p*0.001)
			if j:
				var u = j*N+i
				var v = j*N+(i+1)%N
				for n in [u-N,v,u,u-N,v-N,v]: st.add_index(n)
	st.generate_normals()
	var item = MeshInstance3D.new()
	item.mesh = st.commit()
	item.material_override = mat
	add_child(item)

func make(car):
	shell.shader = preload("res://xros.gdshader")
	section([[-58,0.01,0.01],[-58,11.6,7.36],[-56.4,12.7,8.36],[42,12.7,8.36],[43,12.3,8.08]],shell)
	var black = finish("17171a",0.17)
	var steel = finish("c1cbd4",0.62)
	section([[42.8,12.38,8.15],[43.9,12.38,8.15]],steel)
	section([[43.9,11.9,7.61],[56.1,11.9,7.61]],finish("afc1c8",0.22))
	section([[55.3,12.3,7.93],[57.5,12.4,8.0],[61,12.3,7.6],[64,11.2,6.52],[72.8,10.2,4.7],[75,8.58,4.04],[75,0.01,0.01]],black)
	car.box(0,0.0497,-0.00755,0.005,0.0117,0.001,"e7edee")
	for s in [-1,1]:
		car.box(s*0.007,0.0497,-0.0071,0.0013,0.0117,0.001,"677780")
		car.box(s*0.009,0.0497,-0.0068,0.00145,0.0117,0.001,"f8fafb")
	for j in 2:
		var col = "e3dfce" if j==0 else "11131a"
		var w = 0.0147-j*0.00135
		var z = -0.00846-j*0.00055
		car.box(0,0.002,z,w,0.021,0.00085,col)
		for y in [-0.0085,0.0125]: car.disc(0,y,z,w/2,0.0009,col)
	car.disc(0,-0.006,-0.0099,0.0054,0.00096,"d6d3ce")
	car.disc(0,-0.006,-0.0105,0.00473,0.001,"2c2d30")
	for j in 15:
		var a = -2.04+j*4.08/14
		car.oval(sin(a)*0.0045,0.0116+cos(a)*0.0045,-0.00985,0.0016,0.0016,0.0008,Color.from_hsv(j/20.0,0.64,1))
	for x in [-1,0,1]: car.oval(x*0.003,0.0048,-0.00985,0.0009,0.0018,0.0008,"f1e8cc")
	car.flush(self)
	var text = Label3D.new()
	text.text = "VAPORESSO"
	text.font_size = 48
	text.pixel_size = 0.000067
	text.outline_size = 0
	text.rotation = Vector3(0,PI,PI/2)
	text.position = Vector3(0,-0.042,-0.00853)
	text.modulate = Color("efefef")
	add_child(text)
	led.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	led.albedo_color = Color("73faff")
	led_node.mesh = car.shapes.o
	led_node.material_override = led
	led_node.position = Vector3(0,0.005,-0.0101)
	led_node.scale = Vector3(0.008,0.0019,0.00087)
	add_child(led_node)
	led_node.hide()
	paint(0)
