shader_type spatial;
render_mode unshaded;
uniform float angle;
void fragment() {
	vec2 p = UV*2.-1.;
	float r = length(p);
	if (r > 1.) discard;
	vec3 n = vec3(p, sqrt(max(0.,1.-r*r)));
	float light = smoothstep(-.05,.05,dot(n, vec3(sin(angle),0.,-cos(angle))));
	float mare = sin(p.x*12.+sin(p.y*17.))*sin(p.y*12.+sin(9.*p.x));
	ALBEDO = mix(vec3(.035,.066,.12),vec3(1.6,1.22,.64),light)*(.9+.1*mare)
		+ vec3(.46,.31,.13)*smoothstep(.92,.995,r);
}
