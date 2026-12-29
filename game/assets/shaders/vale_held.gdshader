shader_type spatial;
// The second that is held (SecondView), over the finished picture: where it holds, the colours drain out of everything but what is
// red. Depth tells where each pixel is. Its edge bends what is behind it; when it lets go, that edge runs out over the ground once.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D depth : hint_depth_texture, filter_nearest;
uniform vec3 centre = vec3(0.0);
uniform vec3 him = vec3(0.0);
uniform float radius = 0.0;       // how far it holds
uniform float k = 0.0;            // how drained it is
uniform float wave = 0.0;         // metres the edge has run since it let go
uniform float runs = 0.0;         // how much of that edge there still is
uniform float draws = 0.0;        // the silence before: the dark comes in towards him

void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }

vec3 there(vec2 uv, mat4 unproject, mat4 to_world) {
	vec4 v = unproject * vec4(uv * 2.0 - 1.0, max(texture(depth, uv).r, 0.00002), 1.0);
	return (to_world * vec4(v.xyz / v.w, 1.0)).xyz;
}

void fragment() {
	vec3 p = there(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	float d = distance(p, centre);
	// both edges bend the picture outwards from the middle of it
	float rim = exp(-pow((d - radius) / 0.28, 2.0)) * smoothstep(0.0, 0.3, k) * (1.0 - runs);
	float shock = exp(-pow((d - wave) / 0.8, 2.0)) * runs;
	vec4 mid = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(centre + vec3(0.0, 1.0, 0.0), 1.0));
	vec2 off = SCREEN_UV - (mid.xy / max(mid.w, 0.1) * 0.5 + 0.5);
	vec2 dir = off / max(length(off), 0.02);
	vec2 uv = clamp(SCREEN_UV - dir * (0.006 * rim + 0.022 * shock), vec2(0.001), vec2(0.999));
	vec3 c = texture(screen, uv).rgb;

	float inside = 1.0 - smoothstep(radius - 0.5, radius + 0.2, d);
	float held = k * mix(0.72, 1.0, inside);
	float light = dot(c, vec3(0.30, 0.55, 0.15));
	float most = max(c.r, max(c.g, c.b));
	float red = smoothstep(0.55, 0.86, (c.r - max(c.g, c.b)) / max(most, 0.002)) * smoothstep(0.012, 0.05, c.r);
	float near = 1.0 - smoothstep(0.6, 1.4, length(p.xz - him.xz));
	near *= step(p.y, him.y + 3.2);
	vec3 grey = vec3(light) * vec3(0.96, 0.98, 1.03);
	grey = mix(grey, grey * grey * 2.6 + grey * 0.35, 0.45);          // harder between light and dark
	grey *= mix(0.62, 0.95, inside);
	vec3 out_ = mix(grey, c * vec3(1.22, 0.75, 0.80), red);
	c = mix(c, out_, held * (1.0 - 0.92 * near * (1.0 - red)));
	c *= 1.0 + 0.45 * near * held * (1.0 - smoothstep(0.35, 0.8, light)) * step(him.y + 0.12, p.y);      // he alone still has light on him
	c *= 1.0 - draws * 0.62 * smoothstep(0.8, 5.5, length(p - him)) * (1.0 - 0.8 * red);
	c = mix(c, vec3(0.10, 0.004, 0.010), 0.42 * rim * (1.0 - smoothstep(0.2, 0.7, p.y - centre.y)) * step(0.35, fract(sin(dot(floor(p * 9.0), vec3(12.9898, 78.233, 37.719))) * 43758.5453)));
	c += vec3(0.30, 0.012, 0.020) * shock * 0.55;
	ALBEDO = c;
}
