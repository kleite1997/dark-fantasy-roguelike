// Inverted-hull ink outline for toon characters (ADR 0010). Use as next_pass of the toon material.
shader_type spatial;
render_mode unshaded, cull_front;

uniform vec4 line_color : source_color = vec4(0.12, 0.06, 0.08, 1.0);
uniform float line_width : hint_range(0.0, 0.05) = 0.008; // metres in view space

void vertex() {
	VERTEX += NORMAL * line_width;
}

void fragment() {
	ALBEDO = line_color.rgb;
}
