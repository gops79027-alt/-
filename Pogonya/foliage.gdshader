shader_type spatial;
render_mode cull_back;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 world;
varying float height;
void vertex(){
	vec3 p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float r = fract(sin(dot(floor(p*8.),vec3(3.2,2.1,5.3)))*723.6);
	VERTEX *= .87+.38*r;
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	height = clamp(VERTEX.y+.5,0.,1.);
}
void fragment(){
	vec2 coord=vec2(world.x*.67+world.z,world.y+world.x*.21);
	float leaves=texture(grain,coord*.52).r;
	float clumps=texture(grain,coord*.11).r;
	float light=clumps*.58+.42*leaves;
	float thin=1.-abs(dot(NORMAL,VIEW));
	if(light<.31+thin*.14)discard;
	float shade=clamp(1.35*(light-.3)+height*.44,0.,1.);
	vec3 base=COLOR.rgb*mix(vec3(.29,.44,.55),vec3(1.31,1.16,.83),shade);
	ALBEDO=base;
	EMISSION=vec3(.078,.084,.013)*shade*shade;
	ROUGHNESS=1.;
	SPECULAR=.04;
}
