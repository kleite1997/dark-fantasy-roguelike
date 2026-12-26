shader_type spatial;
// Built and raw stone: one drawing laid on from three sides, then what the years did to it: soot, rain streaks, moss
// where water lies. Vertex colour tints. Close to the camera it thins out in a dither, so it never hides Seris.
render_mode specular_schlick_ggx;
uniform sampler2D stone : source_color, filter_nearest_mipmap, repeat_enable;
uniform float metres = 4.0;
uniform float moss = 1.0;
uniform float bright = 1.0;
varying vec3 at;
varying vec3 way;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float bayer(vec2 f) {
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	way = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (smoothstep(2.5, 7.0, -VERTEX.z) < bayer(FRAGCOORD.xy)) discard;
	vec3 a = abs(way);
	vec2 uv = a.y > a.x && a.y > a.z ? at.xz : (a.x > a.z ? vec2(at.z, -at.y) : vec2(at.x, -at.y));
	vec3 c = texture(stone, uv / metres).rgb;
	vec2 px = floor(uv * 24.0) / 24.0;
	c *= mix(0.62, 1.32, noise(px * 0.21));
	if (a.y < 0.6) {
		float streak = noise(vec2(px.x * 2.6, px.y * 0.22)) * 0.7 + noise(px * 1.3) * 0.3;
		c *= mix(1.0, 0.55, step(0.62, streak));
		c = mix(c, c * vec3(1.18, 1.02, 0.84), step(0.7, noise(vec2(px.x * 1.1 + 30.0, px.y * 0.3))));
	}
	float green = noise(px * 0.9 + 60.0) * 0.65 + noise(px * 4.0) * 0.35 + clamp(way.y, 0.0, 1.0) * 0.14;
	c = mix(c, vec3(0.085, 0.105, 0.06) * (0.7 + 1.0 * noise(px * 6.0)), step(0.70, green) * moss);
	ALBEDO = c * bright * 1.3 * COLOR.rgb;
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}
