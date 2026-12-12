shader_type spatial;
uniform float pulse = 0.5;
float hash(vec2 p) {
	return fract(sin(dot(p,vec2(27.17,91.63)))*3427.573);
}
void fragment() {
	vec2 cells = UV * vec2(23.0,13.0);
	vec2 id = floor(cells);
	float seed = hash(id);
	vec2 offset = vec2(seed,hash(id.yx+39.0))*0.68+0.16;
	vec2 point = fract(cells)-offset;
	float star = (1.0-smoothstep(0.005,0.13,length(point)))*step(0.61,seed);
	vec2 grid = abs(fract(UV*vec2(12.0,8.0)+0.5)-0.5);
	float arc = 1.0-smoothstep(0.0,0.026,min(grid.x,grid.y));
	float dust = 0.5+0.5*sin(UV.x*31.42+sin(UV.y*13.0)*1.1+UV.y*9.0);
	vec3 blue = mix(vec3(0.007,0.018,0.046),vec3(0.026,0.116,0.22),dust);
	ALBEDO = mix(blue,vec3(0.64,0.39,0.12),arc*0.68);
	ROUGHNESS = 0.28;
	METALLIC = 0.32;
	EMISSION = vec3(0.016,0.068,0.15)*(0.4+pulse)*dust + star*vec3(1.3,0.91,0.45)*(0.8+0.6*pulse);
}
