shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
void fragment(){
	float edge = pow(abs(dot(NORMAL,VIEW)),.78);
	float dust = .85 + .15*sin(153.*UV.x+TIME*1.1+UV.y*2.);
	ALBEDO = vec3(1.,.68,.199)*dust;
	ALPHA = edge * (.114+.16*pow(1.-UV.y,3.)) * smoothstep(0.,.045,UV.y);
}
