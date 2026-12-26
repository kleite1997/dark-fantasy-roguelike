shader_type spatial;
// Dead grass: dark at the root, straw at the tip, moved by a slow wind.
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;
varying float tip;

void vertex() {
	vec3 root = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	tip = UV.y;
	float gust = sin(TIME * 1.7 + root.x * 0.35 + root.z * 0.22) * 0.6 + sin(TIME * 3.9 + root.x * 1.3) * 0.25;
	VERTEX.x += gust * 0.09 * tip * tip;
	VERTEX.z += gust * 0.05 * tip * tip;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	ALBEDO = mix(vec3(0.022, 0.02, 0.022), COLOR.rgb, floor(tip * 3.99) / 3.0);
	BACKLIGHT = COLOR.rgb * tip * 0.7;
	ROUGHNESS = 1.0;
}
