shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float phase;
uniform float seed;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	vec2 flow = p * 0.13 + vec2(seed, phase * 0.38);
	float noise = texture(grain, flow).r * 0.66
		+ texture(grain, flow * 2.6 - phase * 0.12).r * 0.24
		+ texture(grain, flow * 5.4).r * 0.10;
	float cloud = 0.76 - length(p) + 1.03 * (noise - 0.47);
	float heat = cloud * 0.77 + 0.75 - phase * 2.55;
	vec3 ash = mix(vec3(0.055,0.048,0.052), vec3(0.43,0.41,0.4), noise * (1.0-0.64*p.y));
	vec3 fire = mix(vec3(0.85,0.14,0.01),vec3(1.,0.62,0.045),smoothstep(0.04,0.46,heat));
	fire = mix(fire,vec3(1.,0.98,0.72),smoothstep(0.45,0.91,heat));
	ALBEDO = mix(ash,fire,smoothstep(-0.15,0.1,heat));
	ALPHA = smoothstep(-0.02,0.24,cloud) * (1.0-smoothstep(0.54,1.,phase));
}
