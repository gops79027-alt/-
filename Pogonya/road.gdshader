shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
void fragment() {
	vec2 p=UV;
	float grit=texture(grain,p*1.45).r;
	float stone=texture(grain,p*.32).r;
	float dust=texture(grain,p*vec2(.048,.015)).r;
	float streak=texture(grain,p*vec2(.28,.019)).r;
	float axle=abs(mod(p.x+2.,4.)-2.);
	float track=1.-smoothstep(.03,.46,abs(axle-.79+.23*(dust-.5)));
	float edge=smoothstep(5.35,6.53,abs(p.x)+.62*(streak-.5)+.39*(grit-.5));
	float crack=abs(fract(p.y*.067+stone*.016+dust*.054)-.5);
	float seal=1.-smoothstep(.0008,.0027+fwidth(p.y)*.002,crack);
	float seam=1.-smoothstep(.01,.057,abs(axle-1.6+stone*.09));
	vec3 base=vec3(.236,.247,.257)*(.56+.42*grit+.29*stone+.21*streak+.1*dust-.121*track);
	base*=1.-.28*seal-.16*seam;
	base=mix(base,vec3(.34,.315,.269)*(.65+.58*stone),edge);
	base*=1.-.48*smoothstep(6.23,6.52,abs(p.x));
	ALBEDO=base;
	ROUGHNESS=.88-.22*track;
	SPECULAR=.14;
}
