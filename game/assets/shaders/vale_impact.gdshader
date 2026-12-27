shader_type canvas_item;
// One held blow drawn in two flat tones: what the light touches, and everything else. Lines run in to where it landed.
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform vec3 paper : source_color = vec3(0.95, 0.91, 0.84);
uniform vec3 ink : source_color = vec3(0.06, 0.03, 0.06);
uniform vec2 middle = vec2(0.5);
uniform float cut = 0.10;
uniform bool turned = false;
uniform float rows = 360.0;

float hash(float n) { return fract(sin(n * 91.345) * 47453.5453); }

void fragment() {
	float wide = rows * SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 cells = vec2(wide, rows);
	vec2 uv = (floor(SCREEN_UV * cells) + 0.5) / cells;
	vec3 c = texture(screen, uv).rgb;
	float on = step(cut, max(c.r, max(c.g, c.b)));
	vec2 off = (uv - middle) * vec2(wide / rows, 1.0);
	float ray = floor((atan(off.y, off.x) / TAU + 0.5) * 110.0);
	float from = 0.34 + 0.35 * hash(ray + (turned ? 40.0 : 0.0));
	if (hash(ray * 3.1) > 0.62 && length(off) > from) on = 1.0 - on;
	COLOR = vec4(mix(ink, paper, turned ? 1.0 - on : on), 1.0);
}
