shader_type spatial;
// The dead, drawn many at a time. Limbs swing by angles written in the mesh: UV = (swing, pivot height),
// UV2.x = how far the part lifts before a blow. Per foe: INSTANCE_CUSTOM = (walk, flash, sunk in the ground, windup).
render_mode specular_disabled, cull_back;
uniform vec3 shade : source_color = vec3(1.0);  // takes the light of a darker place
uniform float her_depth = 100.0;  // the dead between the camera and Seris thin out, so she is never lost
uniform vec2 her_spot = vec2(0.5, 0.55);
varying vec3 paint;
varying float hot;

float bayer(vec2 f) {  // 4x4 ordered dither, 0 to 1
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
}

void vertex() {
	float a = sin(INSTANCE_CUSTOM.x) * UV.x - INSTANCE_CUSTOM.w * UV2.x;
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
}

void fragment() {
	vec2 off = (SCREEN_UV - her_spot) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	float near = smoothstep(2.0, 6.0, -VERTEX.z);
	float clear = -VERTEX.z < her_depth ? smoothstep(0.16, 0.36, length(off)) : 1.0;
	if (min(near, max(clear, 0.08)) < bayer(FRAGCOORD.xy)) discard;
	ALBEDO = mix(paint, vec3(1.0, 0.95, 0.88), COLOR.a);
	EMISSION = paint * hot * 2.4 + vec3(0.9, 0.8, 0.7) * COLOR.a * 0.7 + paint * 0.16;
	ROUGHNESS = 1.0;
}
