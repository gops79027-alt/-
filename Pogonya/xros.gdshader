shader_type spatial;
render_mode cull_disabled;
uniform vec3 top_tint : source_color;
uniform vec3 bottom_tint : source_color;
uniform int finish_type;
varying vec3 local;
void vertex(){
	local = VERTEX;
}
void fragment(){
	float h = clamp((local.y+0.058)/0.101,0.,1.);
	float x = local.x / 0.013;
	vec3 tint = mix(bottom_tint,top_tint,smoothstep(0.,1.,h));
	if(finish_type==3){
		float wave = h * 9.0 + x * 2.4 + sin(x*4.5+h*8.0);
		tint = 0.73+0.27*cos(vec3(wave,wave+2.1,wave+4.2));
	}
	if(finish_type==8){
		float ripple = sin(20.*h+1.9*sin(2.4*x+11.*h));
		float veins = 0.5+0.5*cos(16.*ripple+2.*x);
		tint = mix(tint,vec3(1.,0.88,0.83),0.16*veins+0.14*ripple);
	}
	float edge=pow(1.0-abs(dot(normalize(NORMAL),normalize(VIEW))),2.);
	ALBEDO=tint;
	METALLIC=0.32;
	ROUGHNESS=0.24;
	EMISSION=tint*(0.14+0.2*edge);
}
