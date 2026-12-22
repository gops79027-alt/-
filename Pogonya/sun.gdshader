shader_type sky;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
void sky(){
	vec3 dir=normalize(EYEDIR);
	float h=max(0.,dir.y);
	vec3 skyblue=mix(vec3(.93,.88,.766),vec3(.215,.566,.767),pow(smoothstep(0.,.45,h),.31));
	skyblue=mix(skyblue,vec3(.082,.29,.494),smoothstep(.17,1.,h));
	vec2 uv=dir.xz/(.055+h)*.032;
	float d=texture(clouds,uv).r*.68+texture(clouds,uv*2.7).r*.22+texture(clouds,uv*6.4).r*.10;
	float cloud=smoothstep(.46,.656,d)*smoothstep(.012,.21,h);
	vec3 result=mix(skyblue,mix(vec3(.78,.817,.84),vec3(1.,.992,.94),smoothstep(.56,.71,d)),cloud);
	if (LIGHT0_ENABLED) {
		float a=max(dot(dir,LIGHT0_DIRECTION),0.);
		result+=vec3(1.,.797,.5)*(.365*pow(a,9.)+.52*pow(a,110.)+smoothstep(.99945,.99975,a));
	}
	COLOR=result;
}
