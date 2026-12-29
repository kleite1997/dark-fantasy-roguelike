shader_type spatial;
// What the iron leaves hanging while the second is held (SecondView). A thin line that always turns its width to the eye (UV.y -1 to 1
// across, UV2.x half its width, NORMAL the way it runs), and behind it the torn sheet the iron went through (UV2.x = 0, UV.y 0 to 1).
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_opaque;

uniform float lit = 0.0;        // it is let go: for a moment it burns
uniform float gone = 0.0;       // eaten from where it began to where it ended
uniform float dim = 1.0;
uniform float beats = 0.0;      // it tightens, just before
uniform float grows = 1.0;
varying vec3 world;
varying float line;
varying float wide_;

float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float bayer(vec2 f) {
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
}

void vertex() {
	line = step(0.0001, UV2.x);
	vec3 to_eye = CAMERA_POSITION_WORLD - VERTEX;
	float far = length(to_eye);
	to_eye /= max(far, 0.001);
	vec3 side = cross(NORMAL, to_eye);
	side /= max(length(side), 0.05);
	float wide = max(UV2.x, 0.0008 * far * step(0.004, UV2.x)) * grows * (1.0 + 1.6 * lit);
	wide_ = wide;
	world = VERTEX + line * (side * UV.y * wide + to_eye * min(UV2.y, far * 0.3));
	VERTEX = world;
}

void fragment() {
	if (smoothstep(1.0, 2.6, -VERTEX.z) < bayer(FRAGCOORD.xy)) discard;   // passing the camera
	float torn = 0.7 * noise(world * 7.0) + 0.3 * noise(world * 26.0);
	if (UV.x * 0.55 + torn * 0.45 < gone * 1.02) discard;
	vec3 tone;
	if (line > 0.5) {
		float edge = abs(UV.y);
		if (edge > 0.55 + 0.6 * torn) discard;
		float hot = smoothstep(0.42, 0.05, edge);
		tone = mix(vec3(0.17, 0.002, 0.008), vec3(0.62, 0.006, 0.018), smoothstep(0.95, 0.35, edge));
		tone = mix(tone, vec3(1.0, 0.30, 0.22), hot * (0.22 + 0.45 * beats + 0.78 * lit) * step(0.016, wide_));
		tone *= 1.0 + 0.6 * lit;
	} else {
		float whole = smoothstep(0.0, 0.9, UV.y) * smoothstep(0.0, 0.15, UV.x) * (0.62 + 0.3 * lit);
		if (torn > whole * 0.95 || bayer(FRAGCOORD.xy) > 0.30 + whole * 0.5) discard;
		tone = mix(vec3(0.010, 0.001, 0.004), vec3(0.24, 0.004, 0.012), smoothstep(0.5, 1.0, UV.y) * (0.35 + 0.4 * lit) + smoothstep(0.08, 0.0, whole * 0.95 - torn) * 0.5);
	}
	ALBEDO = tone * mix(1.0, dim, 1.0 - 0.6 * lit);
}
