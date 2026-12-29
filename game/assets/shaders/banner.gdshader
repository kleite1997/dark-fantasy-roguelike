shader_type spatial;
// Tattered oxblood banner with the closed-eye-and-flame sigil, waving in the wind (vertex displacement).
render_mode cull_disabled;
global uniform float held;   // seconds it has stood still (SecondView)

uniform vec4 cloth : source_color = vec4(0.32, 0.07, 0.1, 1.0);
uniform vec4 trim : source_color = vec4(0.72, 0.56, 0.25, 1.0);

void vertex() {
	float hang = 1.0 - UV.y;  // 0 at the top bar
	VERTEX.z += sin((TIME - held) * 1.6 + VERTEX.y * 2.2 + VERTEX.x * 1.3) * 0.08 * (1.0 - hang) ;
	VERTEX.x += sin((TIME - held) * 1.1 + VERTEX.y * 1.7) * 0.03 * (1.0 - hang);
}

void fragment() {
	vec2 uv = UV;
	// tattered hem
	float hem = 0.86 + 0.08 * sin(uv.x * 31.0) + 0.05 * sin(uv.x * 73.0 + 1.3);
	if (uv.y > hem) { discard; }
	vec3 c = cloth.rgb * (0.75 + 0.25 * uv.y);
	float border = step(uv.x, 0.06) + step(0.94, uv.x) + step(uv.y, 0.05);
	c = mix(c, trim.rgb, clamp(border, 0.0, 1.0));
	// sigil: flame above an almond eye
	vec2 q = (uv - vec2(0.5, 0.38)) * vec2(1.0, 2.2);
	float lens = step(length(q - vec2(0.0, 0.32)), 0.45) * step(length(q - vec2(0.0, -0.32)), 0.45);
	float lens_in = step(length(q - vec2(0.0, 0.32)), 0.40) * step(length(q - vec2(0.0, -0.32)), 0.40);
	float flame_d = length((uv - vec2(0.5, 0.25)) * vec2(3.2, 1.4));
	float flame = step(flame_d, 0.12 + 0.05 * (uv.y - 0.25) * 10.0);
	c = mix(c, trim.rgb, clamp(lens - lens_in + flame, 0.0, 1.0));
	ALBEDO = c;
	ROUGHNESS = 0.9;
	BACKLIGHT = vec3(0.25, 0.05, 0.05);
}
