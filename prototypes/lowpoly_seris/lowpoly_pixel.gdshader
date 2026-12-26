shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled;
// Low-poly characters: part of the pixel texture is self-lit, so the palette survives the night lighting,
// and the rest takes moon and fire light. No received shadows: they broke the small faces into noise.

uniform sampler2D albedo_tex : source_color, filter_nearest;
uniform sampler2D glow_tex : source_color, filter_nearest;
uniform float self_lit : hint_range(0.0, 1.0) = 0.66;
uniform float lit : hint_range(0.0, 1.0) = 0.34;
uniform float glow : hint_range(0.0, 4.0) = 0.35;

void fragment() {
	vec3 c = texture(albedo_tex, UV).rgb;
	ALBEDO = c * lit;
	EMISSION = c * self_lit + texture(glow_tex, UV).rgb * glow;
	ROUGHNESS = 1.0;
}
