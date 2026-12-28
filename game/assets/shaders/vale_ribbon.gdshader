shader_type spatial;
// Bands in the world (ImpactRibbons). They do not fade: they are eaten away in whole pixels, in patches that belong to the
// band and not to the screen. UV = (age 0 to 1, metres along it), UV2.x = -1 to 1 across, COLOR.a = how whole
// it is when it is new.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_opaque;

uniform float dim : hint_range(0.0, 1.0) = 1.0;   // nothing lights a band, so the night has to be told to it: its picture is opened wider than the day's

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float bayer(vec2 f) {
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
}

void fragment() {
	if (smoothstep(1.5, 3.5, -VERTEX.z) < bayer(FRAGCOORD.xy)) discard;   // passing the camera
	float torn = 0.65 * noise(vec2(UV.y * 5.0, UV2.x * 1.6)) + 0.35 * noise(vec2(UV.y * 23.0, UV2.x * 5.0));
	float edge = abs(UV2.x);
	if (torn < UV.x * 1.15 + edge * edge * 0.35 - 0.12 + (1.0 - COLOR.a) * 0.42) discard;
	ALBEDO = COLOR.rgb * mix(1.0, 0.55, smoothstep(0.35, 0.9, edge)) * dim;
}
