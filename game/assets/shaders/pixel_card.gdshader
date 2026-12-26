shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// A drawn pixel character standing in a dark place. Her own drawing stays; its colours are dusted down, and the light
// around her catches the edges that face it: the sky light on one side, the nearest fire on the other.
// Effects are stored a little under full alpha and the lantern is teal: both make their own light and pass untouched.
uniform sampler2D card : source_color, filter_nearest, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0);
uniform bool mirrored = false;
uniform vec2 sky_side = vec2(0.5, 0.8);     // where the sky light comes from on screen, y up
uniform vec3 sky_color : source_color = vec3(0.8, 0.92, 1.0);
uniform float sky_edge = 1.3;               // strongest when that light is behind her
uniform vec2 fire_side = vec2(-1.0, 0.0);
uniform vec3 fire_color : source_color = vec3(1.0, 0.55, 0.25);
uniform float fire_edge = 0.0;
uniform float lift = 0.0;
uniform bool face_view = false;             // card parallel to the picture (free camera) instead of upright
uniform float dusk = 1.0;                   // how far the colours go down

void vertex() {
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(right, 0.0), vec4(0.0, 1.0, 0.0, 0.0),
			vec4(cross(right, vec3(0.0, 1.0, 0.0)), 0.0), MODEL_MATRIX[3]);
	if (face_view) {
		MODELVIEW_MATRIX = mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0));
	}
	// What is drawn below her feet must not sink into the floor: only the depth moves towards the camera, along the
	// line of sight, so nothing grows or shifts in a perspective view.
	vec3 eye = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	bool wide = PROJECTION_MATRIX[3][3] == 0.0;
	vec3 nearer = wide ? eye * max(1.0 - lift / length(eye), 0.1) : eye + vec3(0.0, 0.0, lift);
	vec4 clip = PROJECTION_MATRIX * vec4(eye, 1.0);
	vec4 front = PROJECTION_MATRIX * vec4(nearer, 1.0);
	POSITION = vec4(clip.xy, front.z / front.w * clip.w, clip.w);
}

float body(vec2 at) {
	return step(0.97, texture(card, at).a);
}

void fragment() {
	vec2 uv = mirrored ? vec2(1.0 - UV.x, UV.y) : UV;
	vec4 c = texture(card, uv);
	if (c.a < 0.5) discard;
	vec3 color = c.rgb;
	bool own_light = c.a < 0.97 || (c.g > c.r * 1.15 && c.g > 0.2);
	if (!own_light) {
		float grey = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		color = mix(c.rgb, pow(mix(vec3(grey), c.rgb, 0.78), vec3(1.12)) * vec3(0.84, 0.88, 0.98), dusk);
		// which way the nearest edge lies: empty texels around this one pull towards themselves
		vec2 texel = 1.0 / vec2(textureSize(card, 0));
		vec2 open = vec2(0.0);
		for (int i = 0; i < 8; i++) {
			float a = float(i) * PI / 4.0;
			vec2 way = vec2(cos(a), sin(a));
			for (int r = 1; r <= 3; r++) {
				open += way * (1.0 - body(uv + round(way * float(r)) * texel)) / float(r + 1);
			}
		}
		open.y = -open.y;
		if (mirrored) open.x = -open.x;
		float sky = clamp(dot(open, sky_side) * 0.8, 0.0, 1.0) * sky_edge;
		float fire = clamp(dot(open, fire_side) * 0.8, 0.0, 1.0) * fire_edge;
		vec3 base = color * 1.5 + 0.035;
		color += floor(sky * 3.0 + 0.5) / 3.0 * base * sky_color + floor(fire * 3.0 + 0.5) / 3.0 * base * fire_color;
	}
	ALBEDO = color * tint.rgb;
}
