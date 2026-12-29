shader_type spatial;
// The dead, drawn many at a time. Limbs swing by angles written in the mesh: UV = (swing, pivot height),
// UV2.x = how far the part lifts before a blow, UV2.y = how high above the ground it is, if it is drawn by itself. Per foe: INSTANCE_CUSTOM = (walk, flash, sunk in the ground, windup).
render_mode specular_disabled, cull_back;
uniform vec3 shade : source_color = vec3(1.0);  // takes the light of a darker place
uniform float grime = 0.0;  // rot, soot and old blood over the flat colours
uniform float heat = 2.4;
uniform vec3 thin = vec3(2.0, 6.0, 0.0);  // from, to (metres), and what is left of them there
uniform vec2 her_ring = vec2(0.16, 0.36);  // of the screen height: inside it they are nearly gone, outside it whole
uniform float her_depth = 100.0;  // the dead between the camera and Seris thin out, so she is never lost
uniform vec2 her_spot = vec2(0.5, 0.55);
uniform float night = 0.0;  // 1 in the dark: their edges carry more of the cold light, and whoever is about to strike has a warm one
uniform float lit_edge = 0.16;  // how much of a light behind them catches their outline
varying vec3 paint;
varying float hot;
varying float means;  // 0 to 1: how near its blow is. Its eyes flare with it
varying vec3 part;

float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float bayer(vec2 f) {  // 4x4 ordered dither, 0 to 1
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
}

void vertex() {
	part = VERTEX + vec3(0.0, UV2.y, 0.0);
	float low = step(5.0, INSTANCE_CUSTOM.w);  // a blow the arm has no part in: it stays down, but the warning is the same
	float wind = INSTANCE_CUSTOM.w - 10.0 * low;
	float a = sin(INSTANCE_CUSTOM.x) * UV.x - wind * mix(1.0, 0.15, low) * UV2.x;
	mat2 turn = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	vec2 p = turn * vec2(VERTEX.y - UV.y, VERTEX.z);
	VERTEX.y = p.x + UV.y;
	VERTEX.z = p.y;
	vec2 m = turn * NORMAL.yz;
	NORMAL.yz = m;
	VERTEX.y += abs(cos(INSTANCE_CUSTOM.x)) * 0.06 - INSTANCE_CUSTOM.z * 2.2;
	paint = pow(COLOR.rgb, vec3(OUTPUT_IS_SRGB ? 1.9 : 1.5));
	paint *= COLOR.a < 0.5 ? vec3(1.0) : shade;
	hot = COLOR.a < 0.5 ? 1.0 : 0.0;
	COLOR.a = INSTANCE_CUSTOM.y;
	means = wind;
}

void fragment() {
	vec2 off = (SCREEN_UV - her_spot) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	float near = max(smoothstep(thin.x, thin.y, -VERTEX.z), -VERTEX.z > 3.0 ? thin.z : 0.0);
	float clear = -VERTEX.z < her_depth ? smoothstep(her_ring.x, her_ring.y, length(off)) : 1.0;
	if (min(near, max(clear, 0.08)) < bayer(FRAGCOORD.xy)) discard;
	vec3 skin = paint;
	if (grime > 0.0 && hot < 0.5) {
		vec3 px = floor(part * 26.0) / 26.0;
		float run = noise(px * vec3(9.0, 1.6, 9.0));  // streaks that run down
		float spot = noise(px * 7.0) * 0.6 + hash(px) * 0.4;
		skin *= mix(1.0, mix(0.42, 1.25, step(0.45, run * 0.55 + spot * 0.45)), grime);
		skin = mix(skin, vec3(0.085, 0.012, 0.012), step(0.80, noise(px * vec3(4.0, 1.3, 4.0) + 5.0)) * 0.75 * grime);
		skin *= mix(1.0, 0.35 + 0.65 * smoothstep(0.0, 1.3, part.y), grime);  // black at the feet, as if it climbed out
	}
	ALBEDO = mix(skin, vec3(1.0, 0.95, 0.88), COLOR.a * (1.0 - 0.45 * grime));
	EMISSION = paint * hot * heat * (1.0 + 1.4 * clamp(means, 0.0, 1.0)) + vec3(0.9, 0.8, 0.7) * COLOR.a * 0.7 * (1.0 - 0.6 * grime) + skin * 0.16;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5) * grime * (1.0 - hot);  // a cold edge: black shapes still read against black
	EMISSION += vec3(0.05, 0.065, 0.10) * smoothstep(0.1, 1.0, rim);
	float edge = smoothstep(0.35, 0.95, 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0)) * (1.0 - hot) * night;
	EMISSION += mix(vec3(0.045, 0.06, 0.10), vec3(0.62, 0.17, 0.04), smoothstep(0.1, 0.6, means)) * edge;
	ROUGHNESS = 1.0;
}

// Every light he stands in front of draws its own edge on him, in its own colour, and none where it does not reach.
void light() {
	float on = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += on * ATTENUATION * LIGHT_COLOR / PI;
	float graze = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.0);
	float behind = smoothstep(0.45, -0.6, dot(LIGHT, VIEW));
	SPECULAR_LIGHT += graze * behind * (0.25 + 0.75 * on) * ATTENUATION * LIGHT_COLOR / PI * lit_edge;
}
