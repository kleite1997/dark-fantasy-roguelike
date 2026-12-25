shader_type spatial;
// Impact frame: for a few ticks the whole screen is two flat tones with lines running at the hit. The character's
// card is drawn again on top (see impact_frame.gd). Lines sit on the art's pixel grid.
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 paper : source_color = vec3(0.957, 1.0, 0.965);
uniform vec3 ink : source_color = vec3(0.2, 0.04, 0.09);
uniform vec2 center = vec2(0.5, 0.5);  // screen UV of the hit
uniform float cell = 5.0;              // screen pixels per art pixel
uniform float seed = 0.0;
uniform float veil = 0.0;              // above 0: no impact frame, only the room going dark by this much

float value(float x, float s) {
	float i = floor(x);
	float f = smoothstep(0.0, 1.0, fract(x));
	return mix(fract(sin((i + s) * 127.1) * 43758.5453), fract(sin((i + 1.0 + s) * 127.1) * 43758.5453), f);
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec2 at = (floor(FRAGCOORD.xy / cell) + 0.5) - floor(center * VIEWPORT_SIZE / cell);
	float a = atan(at.y, at.x) * 26.0 + 200.0;
	float line = step(0.62, value(a, seed)) * step(62.0 + 50.0 * value(a, seed + 31.0), length(at * vec2(0.75, 1.0)));
	ALBEDO = veil > 0.0 ? vec3(0.01, 0.012, 0.02) : mix(paper, ink, line);
	ALPHA = veil > 0.0 ? veil : 1.0;
}
