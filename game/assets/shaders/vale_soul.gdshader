shader_type spatial;
// The thread of light over what she dropped: mostly air, a few pixels climbing.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
global uniform float held;   // seconds it has stood still (SecondView)
uniform vec3 tone : source_color = vec3(0.42, 0.95, 0.78);
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
varying float high;
void vertex() { high = VERTEX.y; }
void fragment() {
	float climb = floor(high * 9.0 - (TIME - held) * 11.0);
	float there = hash(vec2(climb, floor(FRAGCOORD.x)));
	if (there > mix(0.42, 0.05, clamp(high / 20.0, 0.0, 1.0))) discard;
	ALBEDO = tone * mix(1.0, 0.5, clamp(high / 14.0, 0.0, 1.0));
}
