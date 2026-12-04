shader_type canvas_item;
render_mode unshaded;

float square(float x) {
	return x * x;
}

uniform vec4 deep_color : source_color;
uniform vec4 body_color : source_color;
uniform vec4 crest_color : source_color;
uniform float turbulence;
uniform float distortion;
uniform float luminosity;
uniform vec2 drift;
uniform float rotation;
uniform float phase;

uniform bool has_detail = false;
uniform bool has_warp = false;
uniform sampler2D detail_map : repeat_enable, filter_linear;
uniform sampler2D warp_map : repeat_enable, filter_linear;

float hash(vec2 p) {
	p = mod(p, 32.0);
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	vec2 w = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1, 0)), w.x),
		mix(hash(cell + vec2(0, 1)), hash(cell + vec2(1)), w.x), w.y);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	float coverage = 1.0 - smoothstep(0.976, 1.0, radius);
	if (coverage <= 0.0) {
		discard;
	}
	float angle = rotation + 4.5 * radius;
	mat2 spin = mat2(vec2(cos(angle), sin(angle)), vec2(-sin(angle), cos(angle)));
	vec2 q = spin * p;
	vec2 orbit = 0.62 * vec2(cos(phase), sin(phase));
	vec2 warp = vec2(noise(q * 4.0 + orbit + drift),
		noise(q * 4.0 - orbit + drift + vec2(9.3, 4.1))) - 0.5;
	if (has_warp) {
		warp += texture(warp_map, q * 0.5 + drift).rg - 0.5;
	}
	q += warp * distortion * 0.85;
	vec2 sample_at = q * 4.0 + drift;
	float broad = noise(sample_at);
	float fine = noise(sample_at * 2.0 + orbit) * 0.67
		+ noise(sample_at * 4.0 - orbit) * 0.33;
	float bands = sin(q.x * 23.0 + broad * 6.0 + fine * turbulence * 5.0);
	float veins = pow(1.0 - abs(bands), 7.0) * smoothstep(0.24, 0.76, fine);
	float color_field = smoothstep(0.22, 0.8, broad + (fine - 0.5) * turbulence);
	if (has_detail) {
		color_field = clamp(color_field + (texture(detail_map, q * 0.5 + drift).r - 0.5) * 0.3, 0.0, 1.0);
	}
	vec3 liquid = mix(deep_color.rgb, body_color.rgb, color_field);
	liquid += crest_color.rgb * veins * (0.34 + luminosity * 0.62);
	float edge = smoothstep(0.78, 0.99, radius);
	liquid *= 0.8 + 0.22 * (1.0 - p.y) - edge * 0.52;
	liquid += crest_color.rgb * exp(-square((radius - 0.949) * 55.0))
		* smoothstep(-0.2, 0.75, -p.y) * 0.52;
	COLOR = vec4(liquid, coverage);
}
