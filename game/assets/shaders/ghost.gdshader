shader_type spatial;
// Dodge afterimage: a frozen copy of the character card, tinted and fading.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D tex : source_color, filter_linear;
uniform vec4 tint : source_color = vec4(0.45, 0.95, 1.0, 1.0);
uniform float fade = 0.0;
void fragment() {
	vec2 uv = UV;
	vec4 c = texture(tex, uv);
	float a = step(0.5, c.a) * (1.0 - fade) * 0.55;
	ALBEDO = tint.rgb * (0.35 + 0.65 * dot(c.rgb, vec3(0.33))) * a * 1.4;
	ALPHA = a;
}
