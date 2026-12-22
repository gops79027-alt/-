shader_type canvas_item;
render_mode unshaded;
uniform bool menu=false;
void fragment(){
	vec2 uv=UV;
	float edge=smoothstep(.72,1.08,uv.y);
	float shade;
	if(menu){
		float x=uv.x+.065*uv.y;
		shade=.98-.145*smoothstep(.06,.365,x)-.835*smoothstep(.348,.61,x);
		shade=max(shade,.68*edge);
	} else {
		float c=smoothstep(.13,.41,abs(uv.x-.5));
		shade=c*(.73*smoothstep(.578,.89,uv.y)+.62*(1.-smoothstep(.095,.232,uv.y)));
		shade*=1.-.73*smoothstep(.788,.824,uv.y)*(1.-smoothstep(.87,.914,uv.y))*smoothstep(.699,.75,uv.x)*(1.-smoothstep(.86,.913,uv.x));
	}
	COLOR=vec4(.019,.038,.057,shade);
}
