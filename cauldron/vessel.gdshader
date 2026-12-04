shader_type canvas_item;
render_mode unshaded;

float square(float x) {
	return x * x;
}

float ellipse(vec2 p, vec2 center, vec2 radii) {
	return length((p - center) / radii) - 1.0;
}

float fill(float distance, float softness) {
	return 1.0 - smoothstep(-softness, softness, distance);
}

vec4 layer(vec4 base, vec3 tint, float opacity) {
	float alpha = opacity + base.a * (1.0 - opacity);
	vec3 rgb = (tint * opacity + base.rgb * base.a * (1.0 - opacity)) / max(alpha, 0.0001);
	return vec4(rgb, alpha);
}

void fragment() {
	vec2 p = UV * vec2(720.0, 460.0) - vec2(360.0, 0.0);
	vec4 result = vec4(0.0);
	float shadow = exp(-pow(length((p - vec2(0, 399)) / vec2(207, 26)), 2.0) * 2.5);
	result = layer(result, vec3(0.006, 0.012, 0.013), shadow * 0.84);

	vec2 foot = vec2(abs(p.x) - 131.0 + (p.y - 345.0) * 0.33, p.y);
	float legs = ellipse(foot, vec2(0, 372), vec2(23, 36));
	vec3 leg_color = mix(vec3(0.06, 0.08, 0.08), vec3(0.29, 0.32, 0.28),
		clamp(0.5 - foot.x * 0.025, 0.0, 1.0));
	result = layer(result, leg_color, fill(legs, 0.035));

	vec2 handle = vec2(abs(p.x) - 226.0, p.y - 200.0);
	float ring = length(handle / vec2(47, 24));
	float metal = fill(ring - 1.0, 0.025) * smoothstep(0.65, 0.71, ring);
	vec3 handle_color = mix(vec3(0.11, 0.14, 0.13), vec3(0.55, 0.53, 0.39),
		smoothstep(1.0, 25.0, -handle.y));
	result = layer(result, handle_color, metal);

	float bowl = ellipse(p, vec2(0, 173), vec2(244, 207));
	float belly = fill(bowl, 0.005) * smoothstep(144.0, 150.0, p.y);
	float polar_highlight = exp(-square((p.x + 121.0) / 80.0));
	float grain = fract(sin(dot(floor(p * 1.55), vec2(91.7, 163.2))) * 43758.54);
	vec3 iron = mix(vec3(0.045, 0.064, 0.068), vec3(0.26, 0.33, 0.29),
		polar_highlight * (1.0 - smoothstep(160.0, 389.0, p.y)) * 0.88);
	iron += (grain - 0.5) * 0.035;
	float band_y = p.y - (292.0 - p.x * p.x * 0.00165);
	iron += vec3(0.24, 0.22, 0.14) * exp(-square(band_y / 1.9)) * 0.65;
	iron -= vec3(0.035) * exp(-square((band_y - 5.0) / 2.4));
	result = layer(result, iron, belly);

	float lip_base = ellipse(p, vec2(0, 153), vec2(257, 90));
	vec3 lip_side = mix(vec3(0.085, 0.12, 0.11), vec3(0.34, 0.40, 0.32), polar_highlight);
	result = layer(result, lip_side, fill(lip_base, 0.008));
	float rim = ellipse(p, vec2(0, 142), vec2(257, 89));
	float rim_light = 0.38 + polar_highlight * 0.4 + max(0.0, (145.0 - p.y) / 180.0);
	vec3 rim_color = mix(vec3(0.13, 0.18, 0.16), vec3(0.57, 0.60, 0.46), rim_light);
	rim_color += vec3(0.17, 0.19, 0.15) * exp(-square((rim + 0.025) * 90.0));
	result = layer(result, rim_color, fill(rim, 0.008));
	float cavity = ellipse(p, vec2(0, 144), vec2(242, 77));
	result = layer(result, vec3(0.02, 0.04, 0.038), fill(cavity, 0.009));
	COLOR = result;
}
