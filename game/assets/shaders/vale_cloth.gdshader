shader_type spatial;
// Old cloth: woven in coarse pixels, darker towards the hem, torn at the end and here and there. UV.x across, UV.y down.
render_mode specular_disabled, cull_disabled;
uniform vec3 tone : source_color = vec3(0.3, 0.2, 0.3);
uniform float torn = 0.35;   // how far up from the hem the tears reach, as part of its length
uniform float holes = 0.30;
uniform float seed = 0.0;
uniform vec2 span = vec2(1.0, 1.0);  // metres, so its threads are as big on every sheet
uniform float own = 0.30;
uniform float weft = 70.0;   // threads to the metre: fewer makes a hem in broad steps
uniform float cold = 1.0;
uniform float cut[24];       // where each strip of it ends, 0 to 1 down; only read when `cuts` says how many there are
uniform int cuts = 0;
uniform float gone = 0.0;    // 0 to 1: burning away, for the change of body

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 m = floor(UV * span * weft) / weft;   // in metres, in threads
	float strip = noise(vec2(m.x * 9.0 + seed, 3.1)) * 0.65 + noise(vec2(m.x * 31.0 + seed, 7.7)) * 0.35;
	float end = 1.0 - torn * strip * 1.25;
	if (cuts > 1) {
		float at = clamp(m.x / span.x, 0.0, 1.0) * float(cuts - 1);
		int i = min(int(at), cuts - 2);
		end = mix(cut[i], cut[i + 1], at - float(i)) - torn * (strip - 0.35) * 0.5;
	}
	float down = m.y / span.y;
	if (down > end) discard;
	float rip = noise(vec2(m.x * 17.0 + seed * 3.0, m.y * 3.2 + seed));
	if (rip > 1.0 - holes * smoothstep(0.35, 1.0, down)) discard;
	if (noise(m * 9.0 + seed) < gone * 1.1 - 0.1 * (1.0 - down)) discard;
	float weave = mix(0.78, 1.14, hash(m * 71.0 + seed));
	float streak = mix(0.68, 1.12, noise(vec2(m.x * 26.0 + seed, m.y * 1.7)));
	vec3 skin = tone * weave * streak * mix(1.05, 0.55, smoothstep(0.1, 1.0, down));
	skin *= mix(1.25, 1.0, step(0.022 / span.y, end - down));   // the frayed edge is paler
	float soft = OUTPUT_IS_SRGB ? 1.0 : 0.35;
	ALBEDO = skin;
	EMISSION = skin * own * soft;
	float edge = noise(m * 9.0 + seed) - gone * 1.1 + 0.1 * (1.0 - down);
	EMISSION += vec3(1.0, 0.35, 0.25) * step(edge, 0.05) * step(0.01, gone) * 1.5;
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0);
	EMISSION += cold * vec3(0.17, 0.22, 0.32) * step(0.35, rim) * rim * soft * 0.4;
	ROUGHNESS = 1.0;
}
