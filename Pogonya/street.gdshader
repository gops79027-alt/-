shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 size;
varying vec3 dir;
varying float variation;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	size=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	dir=reflect(normalize(pos-CAMERA_POSITION_WORLD),n);
	variation=fract(dot(MODEL_MATRIX[3].xz,vec2(.193,.461)));
}
void fragment(){
	vec3 c=COLOR.rgb;
	vec3 glow=vec3(0.);
	float spec=.14;
	float rough=.9;
	vec2 p=vec2(pos.x+pos.z,pos.y);
	if(size.y>1.49 && size.y<1.6 && max(size.z,size.x)>1.49){
		// Glazed units with recessed reveals, transoms, curtains and sky reflections.
		vec2 e=min(UV,1.-UV);
		float edge=min(e.x,e.y);
		float rail=min(min(edge-.02,abs(UV.x-.51)),abs(UV.y-.274));
		float frame=1.-smoothstep(.013,.025,rail);
		float curtain=(1.-smoothstep(.025,.25*variation+.06,e.x))*(.8+.2*sin(UV.x*78.));
		float reflection=smoothstep(.01,.19,dir.y+.08*sin(p.x*1.6));
		c=mix(c*vec3(.31,.38,.43),vec3(.54,.51,.44),curtain*variation);
		c=mix(c,vec3(.78,.764,.72),frame);
		c*=smoothstep(-.045,.065,edge)*(.66+.34*smoothstep(-.01,.128,UV.y));
		glow=(1.-frame)*mix(vec3(.066,.084,.106),vec3(.29,.38,.445),reflection);
		rough=.42;
	}else if(size.y>3.1 && max(size.x,size.z)>8.){
		float spot=texture(grain,p*.16).r;
		float grime=texture(grain,p*vec2(.035,.007)).r;
		vec2 gap=abs(fract(UV*vec2(11.,size.y/3.)+.5)-.5);
		float seam=min(gap.x,gap.y);
		c*=.77+.22*spot+.12*grime;
		c*=.81+.19*smoothstep(.001,.012,seam);
		c*=.64+.36*smoothstep(0.,2.8,pos.y);
		c*=1.-.24*(1.-smoothstep(.0,.052,UV.y));
		if(pos.y<.76)c*=vec3(.6,.65,.7);
	}else if(size.y<.21 && pos.y<.18){
		float dirt=texture(grain,pos.xz*.19).r;
		c*=.74+.37*dirt;
		if(size.x>1.8 && size.x<2.5){
			vec2 joint=abs(fract(UV*4.+.5)-.5);
			c*=.83+.17*smoothstep(.005,.04,min(joint.x,joint.y));
		}
	}
	ALBEDO=c;
	EMISSION=glow;
	SPECULAR=spec;
	ROUGHNESS=rough;
}
