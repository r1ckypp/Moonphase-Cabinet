shader_type spatial;
render_mode unshaded, depth_draw_never;
varying vec3 p;
void vertex() {
	p = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
}
void fragment() {
	if (p.y < .94) discard;
	float edge = pow(1. - max(dot(NORMAL,VIEW),0.), 3.);
	vec3 r = reflect(-VIEW, NORMAL);
	vec2 q = r.xy - vec2(-.68,.52);
	q.x += .28*q.y;
	vec2 panes = abs(fract(q*vec2(6.,4.))-.5);
	float light = (1.-smoothstep(.435,.5,max(panes.x,panes.y))) *
		(1.-smoothstep(.14,.175,abs(q.x))) * (1.-smoothstep(.17,.25,abs(q.y)));
	float arc = smoothstep(.972,.999,dot(r,normalize(vec3(.92,.36,-.14))));
	ALBEDO = mix(vec3(.43,.76,1.),vec3(1.,.84,.59),arc);
	ALPHA = .012 + .28*edge + .095*light + .11*arc;
}
