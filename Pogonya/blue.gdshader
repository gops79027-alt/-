shader_type spatial;
uniform float amount;
void fragment() {
	vec3 base = COLOR.rgb;
	// Only the warm skin tones change. Keep the hair, jeans and hoodie intact.
	float skin = smoothstep(0.48,0.83,base.r) * smoothstep(0.065,0.25,base.r-base.b);
	vec3 cold = vec3(0.21,0.48,0.92)*base.r;
	ALBEDO = mix(base,cold,amount*skin);
	ROUGHNESS = 0.64;
}
