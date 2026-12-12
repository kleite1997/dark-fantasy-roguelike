shader_type spatial;
// Additive sweeping arc for weapon trails. UV.x runs along the arc (0 = start, 1 = end), UV.y from the inner
// radius (0) to the outer edge (1). `head` is how far the swing has travelled, `fade` dims the whole trail.
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.85, 0.6, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float head = 1.0;
uniform float fade = 0.0;
uniform float intensity = 1.1;
uniform float tail = 0.55;

void fragment() {
	float behind = head - UV.x;
	float along = step(0.0, behind) * clamp(1.0 - behind / tail, 0.0, 1.0);
	float across = smoothstep(0.0, 0.85, UV.y) * (1.0 - smoothstep(0.92, 1.0, UV.y));
	float rim = smoothstep(0.7, 0.95, UV.y) * (1.0 - smoothstep(0.95, 1.0, UV.y));
	float a = along * across * (1.0 - fade);
	vec3 c = mix(color.rgb, edge_color.rgb, rim);
	ALBEDO = c * intensity * a;
	ALPHA = a;
}
