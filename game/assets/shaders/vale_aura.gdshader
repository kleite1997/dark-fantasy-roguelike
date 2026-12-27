shader_type spatial;
// What comes off him: black fire with a red edge. Drawn on the far side of a shell round the body, so it always stands behind
// him and never hides him. In steps, like everything else at this size.
render_mode unshaded, cull_front, shadows_disabled, depth_draw_never;
uniform float now = 0.0;
uniform float k = 0.5;                 // 0 nothing, 1 all of it
uniform float left = 1.0;              // burns away to nothing as this goes to 0
uniform vec3 lean = vec3(0.0);         // where the top is blown, in metres
uniform vec3 rim_tone : source_color = vec3(0.86, 0.06, 0.12);
uniform vec3 deep_tone : source_color = vec3(0.16, 0.015, 0.05);
uniform vec3 dark_tone : source_color = vec3(0.012, 0.006, 0.014);
varying vec3 at;
varying float up;

float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	up = UV.y;
	at = VERTEX;
	VERTEX.xz *= mix(0.80, 1.40, k);
	VERTEX.xz += normalize(VERTEX.xz + vec2(0.0001)) * (0.22 * noise(vec3(VERTEX.xz * 3.0, up * 3.0 - now * 1.6)));
	VERTEX += lean * up * up;
}

void fragment() {
	vec3 p = floor(at * 46.0) / 46.0;
	vec2 bent = p.xz + 0.10 * vec2(noise(vec3(p.xz * 2.0, p.y * 1.7 - now * 1.3)), noise(vec3(p.zx * 2.0 + 9.0, p.y * 1.7 - now * 1.3)));
	float n = noise(vec3(bent.x * 8.5, p.y * 1.5 - now * 2.3, bent.y * 8.5)) * 0.60 + noise(vec3(bent.x * 19.0, p.y * 3.4 - now * 4.2, bent.y * 19.0 + 7.0)) * 0.40;
	n = (n - 0.5) * mix(1.7, 2.6, k) + 0.5;                                             // tongues, with room between them
	float side = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));       // thin at the outline, thick behind him
	float body = n - 0.10 + 0.17 + 0.16 * k - 0.95 * (1.0 - left) - 0.55 * pow(up, 1.3) - 0.95 * side * side - 0.55 * (1.0 - smoothstep(0.0, 0.30, up));
	ivec2 q = ivec2(int(FRAGCOORD.x) & 3, int(FRAGCOORD.y) & 3);
	int m = q.x ^ q.y;
	float veil = (float(((m & 1) << 3) | ((q.y & 1) << 2) | (m & 2) | ((q.y & 2) >> 1)) + 0.5) / 16.0;   // ordered dots: smoke
	if (body < 0.16 + 0.13 * veil) { discard; }
	float high = smoothstep(0.10, 0.55, up + 0.25 * n - 0.12);
	ALBEDO = body < 0.225 ? mix(deep_tone, rim_tone, high) : body < 0.33 ? deep_tone : dark_tone;
	ALPHA = 1.0;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
