shader_type spatial;
// Dust: soft lumps that open, thin out and go, lit by the place they are in. COLOR.a = age 0 to 1, INSTANCE_CUSTOM.x = which one.
render_mode cull_disabled, shadows_disabled, specular_disabled, depth_draw_opaque;
varying float which;
varying float age;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233)) + which) * 43758.5453); }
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

void vertex() {
	which = floor(INSTANCE_CUSTOM.x * 97.0);
	age = COLOR.a;
	mat4 facing = mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * facing * mat4(vec4(size, 0, 0, 0), vec4(0, size, 0, 0), vec4(0, 0, size, 0), vec4(0, 0, 0, 1));
	NORMAL = vec3(0.0, 0.7, 0.7);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float body = 1.0 - length(p) - 0.55 * noise(p * 2.6 + which) + 0.15;
	float left = clamp(body * 1.8, 0.0, 1.0) * (1.0 - age) * (1.0 - age) * 0.85 * smoothstep(1.2, 3.0, -VERTEX.z);
	if (left <= bayer(FRAGCOORD.xy)) discard;
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.0;
}
