shader_type spatial;
render_mode unshaded;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = UV*vec2(0.69,1.3);
	p.y += 0.045*sin(p.x*19.0) + 0.032*sin(p.x*32.0+p.y*4.0);
	float band = texture(grain,p*vec2(0.32,0.43)).r;
	float fibre = texture(grain,p*vec2(0.66,1.9)).r;
	float shadow = 1.0 - 0.33*exp(-UV.y*12.0) - 0.18*pow(UV.y,6.0);
	ALBEDO = mix(vec3(0.232,0.101,0.063),vec3(0.654,0.368,0.198),0.64*band+0.36*fibre)*shadow;
}
