shader_type spatial;
render_mode cull_disabled;
uniform sampler2D reflected : source_color, filter_linear;
void fragment() {
	vec3 local_ray = transpose(mat3(VIEW_MATRIX*MODEL_MATRIX)) * reflect(-VIEW,NORMAL);
	// The capture lens sees 80 degrees vertically, looking 18 degrees up.
	float depth = max(0.01,dot(local_ray,vec3(0.,0.309017,-0.951057)));
	vec2 xy = vec2(local_ray.x*0.5,-dot(local_ray,vec3(0.,0.951057,0.309017))) / (1.6782*depth);
	vec2 uv = clamp(xy+0.5,vec2(0.),vec2(1.));
	float mask = 1.0-smoothstep(0.38,0.5,max(abs(xy.x),abs(xy.y)));
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	vec3 env = texture(reflected,uv).rgb;
	ALBEDO = vec3(0.018,0.39,0.57)*(1.-0.42*mask*rim);
	EMISSION = env*vec3(0.88,0.97,1.)*mask*(0.062+0.54*rim);
	ROUGHNESS = 0.29;
	METALLIC = 0.22;
	SPECULAR = 0.45;
}
