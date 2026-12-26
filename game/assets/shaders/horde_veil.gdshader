shader_type spatial;
// The pale veil in the bell gate: slow bands of mist, dithered to whole pixels.
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_opaque;
uniform vec3 light : source_color = vec3(0.80, 0.86, 0.80);
uniform vec3 deep : source_color = vec3(0.30, 0.42, 0.42);
uniform float open = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

float bayer(vec2 f) {  // 4x4 ordered dither, 0 to 1
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
}

void fragment() {
	if (smoothstep(7.0, 14.0, -VERTEX.z) < bayer(FRAGCOORD.xy)) discard;  // never a curtain between the camera and Seris
	vec2 p = floor(UV * vec2(36.0, 72.0));
	float wave = sin(p.y * 0.23 + TIME * 1.3 + sin(p.x * 0.4 + TIME * 0.7) * 1.6) * 0.5 + 0.5;
	float v = wave * 0.7 + hash(p + floor(TIME * 6.0)) * 0.3;
	if (v < 0.18 + open) discard;
	ALBEDO = mix(deep, light, floor(v * 4.0) / 4.0);
}
