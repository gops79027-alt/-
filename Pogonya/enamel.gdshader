shader_type spatial;
varying vec3 ray;
varying vec3 local;
void vertex(){
	vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	vec3 eye=normalize(CAMERA_POSITION_WORLD-(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
	ray=reflect(-eye,n);
	local=VERTEX;
}
void fragment(){
	vec3 c=COLOR.rgb;
	vec3 r=normalize(ray);
	float paint=step(.24,c.b-c.r)*step(.26,c.g);
	float chrome=step(.53,c.r)*step(.55,c.b)*(1.-paint);
	float horizon=smoothstep(.04,.12,r.y);
	float line=exp(-abs(r.y-.11)*28.);
	vec3 env=mix(vec3(.02,.028,.046),vec3(.38,.57,.73),horizon)+line*.34;
	float edge=smoothstep(.465,.501,max(max(min(abs(local.x),abs(local.y)),min(abs(local.x),abs(local.z))),min(abs(local.y),abs(local.z))));
	ALBEDO=mix(c,vec3(.018,.39,.57),paint)*(1.-.29*chrome);
	EMISSION=env*(chrome*.74+paint*.26)+edge*(paint*.095+chrome*.23);
	ROUGHNESS=mix(.66,.27,chrome+paint);
	METALLIC=.3*paint+.58*chrome;
	SPECULAR=.26+.18*(paint+chrome);
}
