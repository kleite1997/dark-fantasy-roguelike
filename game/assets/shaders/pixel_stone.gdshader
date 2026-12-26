shader_type spatial;
render_mode ambient_light_disabled, specular_disabled;
// Stone as pixel art: flat colours from the character's own palette, one-pixel joints and lit edges, light in hard
// steps with an ordered dither between them. Needs the low-resolution 3D of the Combat Lab (one fragment = one art pixel).
uniform vec3 ink : source_color = vec3(0.086, 0.043, 0.071);
uniform vec3 low : source_color = vec3(0.145, 0.106, 0.145);
uniform vec3 mid : source_color = vec3(0.204, 0.153, 0.196);
uniform vec3 high : source_color = vec3(0.271, 0.208, 0.251);
uniform vec3 edge : source_color = vec3(0.43, 0.33, 0.37);
uniform float turn = 0.0;          // pattern angle on the floor
uniform vec2 slab = vec2(1.0, 1.0);
uniform float brightness = 1.0;
varying vec3 at;
varying vec3 facing;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

float bayer(vec2 f) {
	ivec2 i = ivec2(f) & ivec2(1);
	return (float((i.x ^ i.y) * 2 + i.y) + 0.5) / 4.0 - 0.5;
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec2 uv;
	vec2 size = slab;
	bool top = facing.y > 0.5;
	if (top) {
		uv = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * at.xz;
	} else {
		uv = vec2(abs(facing.x) > 0.5 ? at.z : at.x, -at.y);
		size = vec2(0.5, 0.25);
		uv.x += 0.25 * mod(floor(uv.y / size.y), 2.0);
	}
	vec2 id = floor(uv / size);
	vec2 in_slab = fract(uv / size) * size;
	vec2 px = fwidth(uv);
	float tone = hash(id + (top ? 0.0 : 40.0));
	vec3 c = tone < 0.3 ? low : (tone < 0.85 ? mid : high);
	// a few worn patches and cracks, always whole clusters of pixels
	vec2 patch_id = floor(uv / 0.14);
	if (hash(patch_id + 7.0) > 0.93) c = tone < 0.5 ? mid : low;
	float crack = abs(in_slab.x - size.x * (0.35 + 0.3 * tone) - 0.12 * sign(sin(in_slab.y * 14.0 + tone * 9.0)) * fract(in_slab.y * 2.2));
	if (top && hash(id + 3.0) > 0.8 && crack < px.x * 0.6 && in_slab.y > size.y * 0.35) c = ink;
	if (any(lessThan(in_slab, px * 2.0))) c = top ? high : mid;
	if (!top && fract(uv.y / size.y) * size.y < px.y * 2.0) c = high;
	if (any(lessThan(in_slab, px))) c = ink;
	ALBEDO = c * brightness;
	EMISSION = c * brightness * (top ? 0.62 : 0.3);
}

void light() {
	float lit = max(dot(NORMAL, LIGHT), 0.0) * ATTENUATION;
	if (!LIGHT_IS_DIRECTIONAL) lit *= 1.6;
	float steps = 4.0;
	float banded = floor(lit * steps + 0.5 + bayer(FRAGCOORD.xy) * 0.7) / steps;
	DIFFUSE_LIGHT += banded * LIGHT_COLOR;
}
