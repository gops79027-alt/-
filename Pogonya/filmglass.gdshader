shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float density = 0.1;
varying vec3 ray;
varying float side;
void vertex(){
	vec3 n = normalize(MODEL_NORMAL_MATRIX*NORMAL);
	vec3 eye = normalize(CAMERA_POSITION_WORLD - (MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
	ray = reflect(-eye,n);
	side = dot(n,eye);
}
void fragment(){
	float edge = min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	float seal = 1.-smoothstep(.007,.014,edge);
	float band = smoothstep(.83,1.,UV.y);
	if (side<0.) {
		// Subtle heat film from the driver's seat, with a darker sun strip at the roof.
		ALBEDO = vec3(.022,.095,.126)+vec3(.11,.12,.12)*smoothstep(.6,1.,UV.y);
		ALPHA = mix(density+.16*band,.94,seal);
	} else {
		vec3 r = normalize(ray);
		vec2 p = vec2(atan(r.x,r.z)*2.6,r.y*3.);
		float m = texture(grain,p*.043).r;
		float h = 0.36+0.43*fract(sin(floor(p.x*1.1))*75.1);
		float light = step(.38,fract(p.x*7.))*step(.39,fract(p.y*8.));
		vec3 towers = vec3(.034,.074,.096)+light*vec3(.056,.076,.109);
		vec3 sky = mix(vec3(.39,.55,.64),vec3(.168,.26,.329),smoothstep(.11,.97,r.y));
		sky += smoothstep(.54,.78,m)*.22;
		vec3 env = mix(towers,sky,smoothstep(h-.025,h+.025,p.y+0.13*m));
		env *= smoothstep(-.28,.2,r.y);
		env+=vec3(.068,.072,.077)*smoothstep(.56,.73,m);
		vec3 tone = vec3(.01,.024,.044)+env*(.53+.47*pow(1.-clamp(side,0.,1.),2.));
		ALBEDO = mix(tone*(1.-.4*band),vec3(.018,.021,.029),seal);
		ALPHA = mix(.87+.07*band,1.,seal);
	}
}
