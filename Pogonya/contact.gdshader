shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment(){
	vec2 d=abs(UV-.5)*2.;
	float q=length(max(d-vec2(.48,.57),vec2(0.)));
	ALBEDO=vec3(.014,.019,.027);
	ALPHA=.88*(1.-smoothstep(.01,.42,q));
}
