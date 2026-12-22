shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
void fragment(){
	vec2 uv=SCREEN_UV;
	vec3 c=textureLod(screen,uv,0.).rgb;
	float l=dot(c,vec3(.262,.648,.09));
	c=mix(vec3(l),c,.91);
	c=(c-.41)*1.074+.401;
	c+=vec3(.011,.026,.034)*(1.-smoothstep(.07,.55,l));
	c*=mix(vec3(.89,.99,1.04),vec3(1.056,1.,.916),smoothstep(.22,.91,l));
	c-=max(c-.86,vec3(0.))*.28;
	vec2 d=uv-.5;
	float corner=dot(d,d);
	c*=1.-.37*corner-.37*corner*corner;
	float grain=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.005837))));
	COLOR=vec4(c+(grain-.5)*.014,1.);
}
