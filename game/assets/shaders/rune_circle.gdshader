shader_type spatial;
// Procedural ritual circle on the ground (Last Rite). Additive; `grow` 0..1 draws it in, `fade` hides it.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.5, 1.0, 0.92, 1.0);
uniform float grow = 1.0;
uniform float fade = 0.0;
uniform float spin = 0.0;

float band(float r, float c, float w) {
	return smoothstep(c - w, c, r) * (1.0 - smoothstep(c, c + w, r));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float ang = atan(p.y, p.x) + spin;
	float rings = band(r, 0.95, 0.025) + band(r, 0.82, 0.015) + 0.6 * band(r, 0.45, 0.02);
	float ticks = band(r, 0.885, 0.04) * step(0.82, fract(ang * 24.0 / 6.2831853));
	float glyphs = band(r, 0.64, 0.09) * step(0.55, fract(ang * 9.0 / 6.2831853)) * step(fract(ang * 27.0 / 6.2831853), 0.6);
	float star = 0.0;
	// seven-pointed {7/3} star: the seven bells of the drowned chapel
	for (int i = 0; i < 7; i++) {
		float a0 = float(i) * 6.2831853 / 7.0 + spin;
		vec2 d = vec2(cos(a0), sin(a0));
		vec2 e = vec2(cos(a0 + 2.6927937), sin(a0 + 2.6927937));
		vec2 pa = p - d * 0.82;
		vec2 ba = (e - d) * 0.82;
		float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
		star = max(star, 1.0 - smoothstep(0.0, 0.018, length(pa - ba * h)));
	}
	float reveal = step(ang / 6.2831853 + 0.5, grow * 1.001);
	float a = clamp(rings + ticks + glyphs * 0.8 + star * 0.7, 0.0, 1.0) * step(r, 1.0) * (1.0 - fade);
	a *= mix(reveal, 1.0, step(0.999, grow));
	ALBEDO = color.rgb * 1.8 * a;
	ALPHA = a;
}
