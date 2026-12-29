shader_type canvas_item;
// The light goes out of everything that is not him.
uniform float k = 0.0;
uniform vec2 middle = vec2(0.5);
uniform float rows = 360.0;

float bayer(vec2 f) {
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
}

void fragment() {
	float wide = rows * SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 cell = floor(SCREEN_UV * vec2(wide, rows));
	vec2 off = ((cell + 0.5) / vec2(wide, rows) - middle) * vec2(wide / rows, 1.0);
	float dark = smoothstep(0.10, 0.62, length(off)) * k;
	dark = floor(dark * 6.0 + bayer(cell)) / 6.0;   // in steps, like the rest of the picture
	COLOR = vec4(0.015, 0.005, 0.02, clamp(dark, 0.0, 0.92));
}
