shader_type spatial;
// The player's own body: the same rot, soot and coarse grain as the dead (horde_foe.gdshader), but lit a little more, never
// thinned out, and moved by joints instead of by the shader. UV2.x = how high the part hangs, so the dirt climbs from the feet.
render_mode specular_disabled, cull_disabled;
uniform float grime = 0.8;
uniform float heat = 1.7;
uniform float flash = 0.0;
uniform float own = 0.34;    // how much of his colour he keeps where no light reaches
uniform float edge = 2.5;    // lower: more of his outline catches the sky
uniform float lit_edge = 0.22;  // how much of a light behind him catches his outline
uniform float curse = 0.0;    // the marks of the Curse: thin, dark, and running (the Last Sin)
varying vec3 paint;
varying float hot;
varying vec3 part;
varying float high;

float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	part = VERTEX;
	high = VERTEX.y + UV2.x;
	paint = pow(COLOR.rgb, vec3(OUTPUT_IS_SRGB || COLOR.a < 0.5 ? 1.6 : 2.7));
	hot = COLOR.a < 0.5 ? 1.0 : 0.0;
}

void fragment() {
	vec3 skin = paint;
	if (hot < 0.5) {
		vec3 px = floor(part * 26.0) / 26.0;
		float run = noise(px * vec3(9.0, 1.6, 9.0));
		float spot = noise(px * 7.0) * 0.6 + hash(px) * 0.4;
		skin *= mix(1.0, mix(0.70, 1.2, step(0.45, run * 0.55 + spot * 0.45)), grime);
		skin *= mix(1.0, 0.5 + 0.5 * smoothstep(0.0, 0.9, high), grime);
	}
	float soft = OUTPUT_IS_SRGB ? 1.0 : 0.35;  // what adds light of its own counts for more where the picture is kept linear
	ALBEDO = mix(skin, vec3(1.0, 0.95, 0.88), flash);
	EMISSION = paint * hot * heat + vec3(0.9, 0.8, 0.7) * flash * 0.6 + skin * own * soft;
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), edge) * (1.0 - hot);
	EMISSION += vec3(0.17, 0.22, 0.32) * smoothstep(0.12, 0.9, rim) * 0.45 * soft;
	if (curse > 0.0 && hot < 0.5) {
		vec3 cell = floor(part * 34.0) / 34.0;
		float vein = abs(noise(cell * vec3(8.0, 5.0, 8.0)) - 0.5) + 0.35 * abs(noise(cell * 17.0 + 7.0) - 0.5);
		float beat = 0.55 + 0.45 * sin(high * 9.0 - TIME * 4.2);
		float mark = step(vein, 0.075 * curse) * beat;
		ALBEDO = mix(ALBEDO, vec3(0.05, 0.0, 0.004), step(vein, 0.075 * curse) * 0.8);
		EMISSION = mix(EMISSION, vec3(0.40, 0.016, 0.018), mark * 0.8);
	}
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
