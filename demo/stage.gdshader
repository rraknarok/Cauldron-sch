shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec2 p = (UV - vec2(0.5, 0.49)) * vec2(1.25, 1.0);
	float light = exp(-dot(p, p) * 10.0);
	vec3 backdrop = mix(vec3(0.035, 0.050, 0.052), vec3(0.105, 0.178, 0.164), light);
	vec2 grid = abs(fract(UV * vec2(32.0, 23.0) + 0.5) - 0.5);
	float lines = 1.0 - min(smoothstep(0.0, 0.048, grid.x), smoothstep(0.0, 0.048, grid.y));
	backdrop += vec3(0.012, 0.018, 0.016) * lines * light;
	COLOR = vec4(backdrop, 1.0);
}
