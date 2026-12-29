shader_type spatial;
// Dead grass: dark at the root, straw at the tip, moved by a slow wind.
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;
global uniform float held;   // seconds it has stood still (SecondView)
varying float tip;

void vertex() {
	vec3 root = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	tip = UV.y;
	float gust = sin((TIME - held) * 1.7 + root.x * 0.35 + root.z * 0.22) * 0.6 + sin((TIME - held) * 3.9 + root.x * 1.3) * 0.25;
	VERTEX.x += gust * 0.09 * tip * tip;
	VERTEX.z += gust * 0.05 * tip * tip;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	float calm = smoothstep(7.0, 30.0, -VERTEX.z);   // pale tips are for near him: far off they would be a field of white specks
	ALBEDO = mix(vec3(0.022, 0.02, 0.022), COLOR.rgb * mix(0.8, 0.30, calm), floor(tip * 3.99) / 3.0);
	BACKLIGHT = COLOR.rgb * tip * mix(0.5, 0.12, calm);
	ROUGHNESS = 1.0;
}
