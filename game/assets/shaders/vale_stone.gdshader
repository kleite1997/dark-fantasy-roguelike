shader_type spatial;
// Built and raw stone: one drawing laid on from three sides, then what the years did to it: soot, rain streaks, moss
// where water lies. Vertex colour tints. Close to the camera it thins out in a dither, so it never hides Seris.
render_mode specular_schlick_ggx;
uniform sampler2D stone : source_color, filter_nearest_mipmap, repeat_enable;
uniform float metres = 4.0;
uniform float moss = 1.0;
uniform float bright = 1.0;

// Him: xyz his middle, w how much of what stands before him opens up (ValeView).
global uniform vec4 him_at;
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
	float there = smoothstep(2.5, 7.0, -VERTEX.z);
	if (him_at.w > 0.0 && at.y > him_at.y - 0.9 && !IN_SHADOW_PASS) {   // stone between the camera and him opens round him
		vec3 h = (VIEW_MATRIX * vec4(him_at.xyz, 1.0)).xyz;
		vec2 off = (VERTEX.xy / -VERTEX.z - h.xy / -h.z) * -h.z;
		float open = smoothstep(1.9, 1.15, length(off * vec2(1.0, 0.78))) * smoothstep(0.35, 0.9, VERTEX.z - h.z);
		there = min(there, 1.0 - open * him_at.w * 0.94);
	}
	if (there < bayer(FRAGCOORD.xy)) discard;
	float calm = smoothstep(9.0, 40.0, -VERTEX.z);   // far off, the drawing settles into its middle tone: less to look at
	vec3 a = abs(way);
	vec2 uv = a.y > a.x && a.y > a.z ? at.xz : (a.x > a.z ? vec2(at.z, -at.y) : vec2(at.x, -at.y));
	vec3 c = mix(texture(stone, uv / metres).rgb, textureLod(stone, uv / metres, 5.0).rgb, calm * 0.8);
	vec2 px = floor(uv * 24.0) / 24.0;
	c *= mix(0.62, 1.32, noise(px * 0.21));
	if (a.y < 0.6) {
		float streak = noise(vec2(px.x * 2.6, px.y * 0.22)) * 0.7 + noise(px * 1.3) * 0.3;
		c *= mix(1.0, 0.55, step(0.62, streak) * (1.0 - 0.6 * calm));
		c = mix(c, c * vec3(1.18, 1.02, 0.84), step(0.7, noise(vec2(px.x * 1.1 + 30.0, px.y * 0.3))));
	}
	float green = noise(px * 0.9 + 60.0) * 0.65 + noise(px * 4.0) * 0.35 + clamp(way.y, 0.0, 1.0) * 0.14;
	c = mix(c, vec3(0.085, 0.105, 0.06) * (0.7 + 1.0 * noise(px * 6.0)), step(0.70, green) * moss * (1.0 - 0.5 * calm));
	c *= mix(0.70, 1.0, smoothstep(0.9, 4.2, distance(at, him_at.xyz)));   // the place steps back a little where he stands
	ALBEDO = c * bright * 1.08 * COLOR.rgb;   // darker than the bodies in the same light: that is what parts them
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}
