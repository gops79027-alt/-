shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 tint = vec3(0.95,0.974,1.);
uniform float age;
uniform float seed;
void fragment(){
	vec2 q = UV*2.-1.;
	vec2 sample_at = q*0.127 + vec2(seed+age*0.03,age*0.29);
	float cloud = texture(grain,sample_at).r*0.64 + texture(grain,sample_at*2.7-age*0.18).r*0.36;
	float body = 0.80 - length(q) + 0.84*(cloud-0.46);
	ALBEDO = tint*(0.84+0.3*cloud);
	ALPHA = smoothstep(0.0,0.72,body)*cloud*(1.0-smoothstep(0.25,1.0,age))*0.86;
}
