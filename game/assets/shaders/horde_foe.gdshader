shader_type spatial;
// The dead, drawn many at a time. Limbs swing by angles written in the mesh: UV = (swing, pivot height),
// UV2.x = how far the part lifts before a blow. Per foe: INSTANCE_CUSTOM = (walk, flash, sunk in the ground, windup).
render_mode specular_disabled, cull_back;
varying vec3 paint;
varying float hot;

void vertex() {
	float a = sin(INSTANCE_CUSTOM.x) * UV.x - INSTANCE_CUSTOM.w * UV2.x;
	mat2 turn = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	vec2 p = turn * vec2(VERTEX.y - UV.y, VERTEX.z);
	VERTEX.y = p.x + UV.y;
	VERTEX.z = p.y;
	vec2 m = turn * NORMAL.yz;
	NORMAL.yz = m;
	VERTEX.y += abs(cos(INSTANCE_CUSTOM.x)) * 0.06 - INSTANCE_CUSTOM.z * 2.2;
	paint = pow(COLOR.rgb, vec3(1.9));
	hot = COLOR.a < 0.5 ? 1.0 : 0.0;
	COLOR.a = INSTANCE_CUSTOM.y;
}

void fragment() {
	ALBEDO = mix(paint, vec3(1.0, 0.95, 0.88), COLOR.a);
	EMISSION = paint * hot * 2.4 + vec3(0.9, 0.8, 0.7) * COLOR.a * 0.7 + paint * 0.16;
	ROUGHNESS = 1.0;
}
