shader_type spatial;
render_mode cull_disabled;

uniform sampler2D fabric : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 mapping = vec4(1.,1.,0.,0.);
uniform float era = 0.;
uniform vec3 terminator;
uniform bool floorboards = false;
varying vec2 local;
varying vec2 ground;

void vertex() {
	local = VERTEX.xz;
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz;
}

void fragment() {
	float d = dot(terminator, vec3(ground, 1.));
	if (d * era < 0.) discard;
	vec4 pigment = texture(fabric, UV * mapping.xy + mapping.zw) * tint;
	if (pigment.a < .35) discard;
	if (floorboards) {
		float r = length(local);
		float row = local.y * 4.1;
		float end = local.x * .49 + floor(row)*.43;
		float gap = min(abs(fract(row)-.5),abs(fract(end)-.5)*8.);
		float grain = sin(local.y*81.+sin(local.x*5.)+sin(local.y*21.));
		pigment.rgb *= (.86+.07*grain+.11*sin(floor(row)*4.2)) * (.4+.6*smoothstep(0.,.038,gap));
		if (r>2.84) {
			float theta = atan(local.x,local.y);
			float ornament = abs(r-2.94)-.045*cos(60.*theta);
			float gold = min(abs(ornament),abs(abs(r-2.94)-.084));
			pigment.rgb = mix(vec3(.032,.056,.066),vec3(.76,.42,.16),1.-smoothstep(.004,.018,gold));
		}
	}
	float past = smoothstep(-.055, .055, d);
	vec3 paint = pigment.rgb * mix(vec3(.37,.64,1.05), vec3(1.28,.88,.53), past);
	ALBEDO = paint;
	ROUGHNESS = .78;
	float edge = 1.7 * exp(-abs(d)*66.) + .23 * exp(-abs(d)*9.);
	EMISSION = vec3(1.,.72,.32)*edge + paint*mix(vec3(.04,.09,.19),vec3(.26,.13,.055),past);
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
