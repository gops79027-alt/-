shader_type spatial;
render_mode unshaded;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
void fragment(){
	vec3 c=COLOR.rgb;
	vec3 n=normalize(NORMAL);
	float facing=max(0.,dot(n,VIEW));
	float rim=pow(1.-facing,3.);
	float highlight=pow(max(0.,dot(n,normalize(vec3(.45,.82,.39)))),5.);
	vec2 coord=(FRAGCOORD.xy*.016);
	float texture_grain=texture(grain,coord).r-.5;
	float dark=1.-smoothstep(.33,.69,c.r);
	ALBEDO=c*(.74+.16*facing+.34*texture_grain*dark)+vec3(.74,.87,1.)*(.032*rim+.075*highlight);
}
