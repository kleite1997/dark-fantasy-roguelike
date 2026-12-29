shader_type spatial;
// Effects as pixel art: flat bright tones, edges eaten away in whole pixels instead of fading.
// UV.y runs from the leading edge (0) to the tail (1). `age` goes 0 to 1.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_opaque;
uniform vec3 core : source_color = vec3(0.94, 1.0, 0.95);
uniform vec3 body : source_color = vec3(0.36, 0.83, 0.68);
uniform vec3 tail : source_color = vec3(0.10, 0.38, 0.36);
uniform float age = 0.0;
uniform float keep = 1.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

float bayer(vec2 f) {  // 4x4 ordered dither, 0 to 1
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
}

void fragment() {
	if (smoothstep(3.0, 7.0, -VERTEX.z) < bayer(FRAGCOORD.xy)) discard;  // a ring passing the camera must not white out the screen
	float grain = hash(floor(UV * vec2(90.0, 7.0)));
	float along = UV.y + grain * 0.35 + age * age * 1.15;
	if (along > keep) discard;
	ALBEDO = along < 0.28 ? core : (along < 0.68 ? body : tail);
}
