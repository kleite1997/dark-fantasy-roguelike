shader_type spatial;
// Vale_hero.gdshader for bodies made in Forge: the same lighting and glow, with old iron on it. Speckle, rust that gathers low
// and in patches, and more light on what faces the sky.
render_mode specular_disabled, cull_disabled;
uniform float grime = 0.8;
uniform float rust = 0.36;
uniform vec3 rust_tone : source_color = vec3(0.42, 0.25, 0.19);
uniform float heat = 1.7;
uniform float flash = 0.0;
uniform float own = 0.34;
uniform float edge = 2.5;
uniform float grain = 62.0;              // specks to the metre
uniform float cold = 1.0;               // how much of the cold light runs round his outline
uniform float lit_edge = 0.22;  // how much of a light behind him catches his outline
varying vec3 paint;
varying float hot;
varying vec3 part;
varying float high;
varying float iron;   // how much of a gleam it gives back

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
	paint = pow(COLOR.rgb, vec3(OUTPUT_IS_SRGB || COLOR.a < 0.5 ? 1.6 : 2.5));
	hot = COLOR.a < 0.5 ? 1.0 : 0.0;
}

void fragment() {
	vec3 skin = paint;
	iron = 0.0;
	if (hot < 0.5) {
		vec3 px = floor(part * grain) / grain;
		float speck = hash(px * 3.1);
		float run = noise(px * vec3(15.0, 3.0, 15.0));
		float patch_ = noise(px * 8.0 + 4.0) * 0.7 + noise(px * 22.0) * 0.3;
		skin *= mix(1.0, mix(0.62, 1.32, speck * 0.55 + run * 0.45), grime);
		float metal = 1.0 - clamp((max(paint.r, max(paint.g, paint.b)) - min(paint.r, min(paint.g, paint.b))) * 25.0, 0.0, 1.0);
		float worn_low = 1.0 - smoothstep(0.0, 1.6, high);
		float rusty = rust * metal * smoothstep(0.56 - 0.12 * worn_low, 0.74, patch_);
		iron = metal * (1.0 - rusty) * (0.45 + 0.55 * speck) * (1.0 - smoothstep(0.16, 0.42, dot(paint, vec3(0.333))));   // pale grey is fur or bone, not iron
		skin = mix(skin, rust_tone * (0.35 + 1.6 * dot(skin, vec3(0.4))) * (0.6 + speck), rust * metal * smoothstep(0.56 - 0.12 * worn_low, 0.74, patch_));
		skin *= mix(1.0, 0.55 + 0.45 * smoothstep(0.0, 0.9, high), grime);
	}
	float soft = OUTPUT_IS_SRGB ? 1.0 : 0.35;
	ALBEDO = mix(skin, vec3(1.0, 0.95, 0.88), flash);
	EMISSION = paint * hot * heat + vec3(0.9, 0.8, 0.7) * flash * 0.6 + skin * own * soft;
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), edge) * (1.0 - hot);
	EMISSION += cold * vec3(0.17, 0.22, 0.32) * smoothstep(0.12, 0.9, rim) * 0.45 * soft;
	ROUGHNESS = 1.0;
}

// Every light he stands in front of draws its own edge on him, in its own colour, and none where it does not reach.
void light() {
	float on = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += on * ATTENUATION * LIGHT_COLOR / PI;
	float graze = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.0);
	float behind = smoothstep(0.45, -0.6, dot(LIGHT, VIEW));
	float gleam = pow(clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0), 14.0) * iron;   // plates catch a light, cloth and skin do not
	SPECULAR_LIGHT += gleam * ATTENUATION * LIGHT_COLOR / PI * paint * 1.5;   // in its own colour: dark leather and black iron stay dark
	SPECULAR_LIGHT += graze * behind * (0.25 + 0.75 * on) * ATTENUATION * LIGHT_COLOR / PI * lit_edge;
}
