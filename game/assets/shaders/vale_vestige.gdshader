shader_type spatial;
// What a stroke of the Last Sin leaves where it was made (Vestiges): the arms and the iron, nearly black, eaten away in whole
// pixels, with a dying edge of red. No face, and nothing that shines.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_opaque;

uniform float there : hint_range(0.0, 1.0) = 0.0;   // how whole it is
uniform float wakes : hint_range(0.0, 1.0) = 0.0;   // it is being made again
uniform float arc = 0.0;                            // the way the iron went, and not a body: UV.x along it, UV.y across
uniform float upto = 1.0;                           // how far along it the iron has got
uniform vec3 him = vec3(0.0, -100.0, 0.0);          // it gives way where he stands: he is never hidden
instance uniform float keeps = 1.0;                 // the iron stays longest, the trunk hardly at all
uniform float dim = 1.0;                            // the night's picture is opened wider than the day's
varying vec3 part;
varying vec3 world;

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
	part = VERTEX;
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// the air it is in is not quite still: slices of it slip sideways, more as it goes
	float slice = floor(world.y * 9.0);
	float slips = (hash(vec3(slice, floor(TIME * 9.0), 3.0)) - 0.5) * mix(0.09, 0.02, there) * (1.0 - arc);
	world.xz += vec2(slips, -slips);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	if (smoothstep(1.5, 3.5, -VERTEX.z) < bayer(FRAGCOORD.xy)) discard;   // passing the camera
	float near = 1.0 - smoothstep(0.5, 1.5, length((world - him).xz));
	float whole = there * keeps * mix(1.0, 0.22, near * (1.0 - wakes));
	vec3 px = floor(mix(part * 22.0, world * 22.0, arc)) / 22.0;
	float torn = 0.75 * noise(px * 2.6) + 0.25 * noise(px * 9.0);      // it goes in patches
	float gap = bayer(FRAGCOORD.xy);
	if (arc > 0.5) {
		float edge = abs(UV.y);
		if (UV.x > upto) discard;
		whole *= mix(0.50, 1.1, wakes) * (1.0 - edge * edge * 0.8) * smoothstep(0.0, 0.25, UV.x) * mix(1.0, smoothstep(upto - 0.7, upto, UV.x), wakes);
		if (0.6 * noise(px * 5.0) + 0.4 * hash(px) > whole * 1.15) discard;
	} else if (whole < 0.03 || torn > 0.22 + whole * 0.62 || gap > 0.35 + whole * 0.75) discard;      // seen through, but still the shape of an arm
	float going = arc > 0.5 ? 0.0 : smoothstep(0.07, 0.0, 0.22 + whole * 0.62 - torn);     // where it is being eaten
	vec3 up = (INV_VIEW_MATRIX * vec4(normalize(NORMAL), 0.0)).xyz;
	vec3 dark = vec3(0.006, 0.003, 0.005);
	vec3 red = mix(vec3(0.040, 0.004, 0.006), vec3(0.20, 0.008, 0.011), wakes);
	vec3 tone = mix(dark, red, arc > 0.5 ? 0.25 + 0.75 * wakes : smoothstep(0.35, 0.95, up.y) * 0.55 + going * 0.6);
	tone += vec3(0.42, 0.09, 0.02) * step(0.985, hash(px + floor(TIME * 3.0) * 0.01)) * going;
	ALBEDO = tone * dim;
}
