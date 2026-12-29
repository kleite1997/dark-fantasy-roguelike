shader_type spatial;
// Low drifting mist over the battlefield: two scrolling value-noise layers, additive-free alpha blend.
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;
global uniform float held;   // seconds it has stood still (SecondView)

uniform vec4 color : source_color = vec4(0.55, 0.58, 0.75, 1.0);
uniform float density = 0.22;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * noise(p); p *= 2.03; a *= 0.5; }
	return v;
}

void fragment() {
	vec2 p = UV * 8.0;
	float n = fbm(p + vec2((TIME - held) * 0.05, (TIME - held) * 0.02)) * fbm(p * 0.6 - vec2((TIME - held) * 0.03, 0.0) + 3.1);
	float edge = smoothstep(0.0, 0.18, UV.x) * smoothstep(0.0, 0.18, UV.y) * smoothstep(0.0, 0.18, 1.0 - UV.x) * smoothstep(0.0, 0.18, 1.0 - UV.y);
	ALBEDO = color.rgb;
	ALPHA = clamp(n * 2.2 - 0.25, 0.0, 1.0) * density * edge;
}
