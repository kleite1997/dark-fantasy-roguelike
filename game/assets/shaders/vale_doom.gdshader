shader_type spatial;
// Where a blow will land: the ground cracks and burns from the middle out. The rim is unbroken, so it can always be read.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 middle;
uniform float reach = 4.0;
uniform float grown = 0.0;  // 0 to 1: at 1 it lands
varying vec3 at;

vec2 hash2(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }

void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 p = floor((at.xz - middle.xz) * 24.0) / 24.0;
	float far = length(p) / reach;
	vec2 g = p * 1.5;
	float near1 = 9.0;
	float near2 = 9.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = floor(g) + vec2(float(x), float(y));
		float d = distance(g, c + hash2(c));
		if (d < near1) { near2 = near1; near1 = d; } else if (d < near2) near2 = d;
	}
	float crack = near2 - near1;
	float edge = 1.0 - 0.13 / reach * 1.6;
	bool rim = far > edge;
	bool front = far < grown && far > grown - 0.09;
	bool open = far < grown && crack < mix(0.07, 0.16, grown);
	if (!(rim || open || front && hash2(p).x > 0.35)) discard;
	vec3 hot = vec3(1.7, 0.42, 0.09);
	vec3 ember = vec3(0.80, 0.05, 0.025);
	ALBEDO = grown > 0.78 ? hot : (rim ? ember : mix(ember, hot, step(crack, 0.05)));
}
