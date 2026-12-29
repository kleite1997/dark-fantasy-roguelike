shader_type spatial;
// What the Devourer takes out of someone (Morsels): splinters nearly black, with a dying red in the grain. They do not shine.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform float dim = 1.0;
varying flat float there;
varying flat float hot;
varying vec3 part;

float bayer(vec2 f) {
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
}

void vertex() {
	there = INSTANCE_CUSTOM.x;
	hot = INSTANCE_CUSTOM.y;
	part = VERTEX;
}

void fragment() {
	if (there < bayer(FRAGCOORD.xy)) discard;
	float grain = step(0.0, sin(part.y * 14.0 + part.x * 9.0));
	ALBEDO = mix(vec3(0.012, 0.004, 0.006), mix(vec3(0.16, 0.010, 0.012), vec3(0.62, 0.10, 0.03), hot), grain * (0.35 + 0.65 * hot)) * dim;
}
