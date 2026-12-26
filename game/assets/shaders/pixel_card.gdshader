shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// A drawn pixel character standing in a dark place. Her drawing stays; its colours are dusted, and it takes the same
// light as the stones around her: the scene's ambient light, its sun or moon, and the nearest fire. Which way a pixel
// faces is guessed from the empty pixels around it. Light falls in steps, one per drawn pixel, never as a smooth ramp.
// Effects are stored a little under full alpha and the lantern is teal: both make their own light and pass untouched.
uniform sampler2D card : source_color, filter_nearest, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0);
uniform bool mirrored = false;
uniform vec3 ambient = vec3(0.4, 0.44, 0.5);        // linear, with its energy
uniform vec3 sun = vec3(1.0);                       // linear, with its energy
uniform vec3 sun_way = vec3(0.4, 0.7, 0.4);         // towards it, in the camera's axes: z above 0 lights what we see
uniform vec3 fire = vec3(0.0);                      // linear, with its strength where she stands
uniform vec3 fire_way = vec3(-1.0, 0.0, 0.0);
uniform vec3 ground : source_color = vec3(0.33, 0.32, 0.28);  // dust on boots and hem
uniform float feet = 0.86;                          // where her soles are, down the card
uniform float tall = 60.0;                          // her height in drawn pixels
uniform float least = 0.82;                         // she can always be read, however dark the place
uniform float most = 0.85;                          // and never outshines it
uniform float lift = 0.0;
uniform bool face_view = false;             // card parallel to the picture (free camera) instead of upright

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

// Which way the outside lies, from the empty pixels up to `reach` away.
vec2 outside(vec2 uv, vec2 texel, int reach) {
	vec2 open = vec2(0.0);
	for (int i = 0; i < 8; i++) {
		float a = float(i) * PI / 4.0;
		vec2 way = vec2(cos(a), sin(a));
		for (int r = 1; r <= reach; r += 2) {
			open += way * (1.0 - body(uv + round(way * float(r)) * texel)) / float(r + 1);
		}
	}
	return open;
}

void fragment() {
	vec2 uv = mirrored ? vec2(1.0 - UV.x, UV.y) : UV;
	vec4 c = texture(card, uv);
	if (c.a < 0.5) discard;
	vec3 color = c.rgb;
	bool own_light = c.a < 0.97 || (c.g > c.r * 1.03 && c.g > 0.2);
	if (!own_light) {
		vec2 size = vec2(textureSize(card, 0));
		vec2 texel = 1.0 / size;
		vec2 edge = outside(uv, texel, 1);
		vec2 round_out = outside(uv, texel, 7);
		vec2 turn = mirrored ? vec2(-1.0, -1.0) : vec2(1.0, -1.0);  // drawing to picture, y up
		vec3 faces = normalize(vec3(round_out * turn * 0.9, 0.75));
		float on_sun = clamp(dot(faces, sun_way) * 0.8 + 0.2, 0.0, 1.0);
		float on_fire = clamp(dot(faces, fire_way) * 0.7 + 0.3, 0.0, 1.0);
		on_sun = floor(on_sun * 4.0 + 0.5) / 4.0;
		on_fire = floor(on_fire * 4.0 + 0.5) / 4.0;
		// Light from behind catches the outline on its side.
		float rim = clamp(dot(edge * turn, normalize(sun_way.xy + vec2(0.0, 0.001))) * 1.6, 0.0, 1.0);
		rim = floor(rim * 2.0 + 0.5) * 0.5 * smoothstep(0.35, -0.35, sun_way.z);
		// The ink line around her has no match in the world: where light reaches it, it takes the colour it encloses.
		if (length(edge) > 0.3 && dot(c.rgb, vec3(0.33)) < 0.06) {
			vec4 inner = texture(card, uv - round(normalize(edge) * 1.4) * texel);
			float lit = max(on_sun, on_fire * min(1.0, dot(fire, vec3(0.5))));
			color = mix(color, inner.rgb * step(0.97, inner.a), max(0.35 + 0.4 * lit, rim * 0.9));
		}
		float grey = dot(color, vec3(0.3, 0.59, 0.11));
		color = mix(vec3(grey), color, 0.5);
		color /= 1.0 + 0.8 * grey;
		float up = (feet - uv.y) * size.y / tall;
		color = mix(color, ground * 0.55, 0.4 * floor(smoothstep(0.38, 0.0, up) * 4.0 + 0.5) / 4.0);
		// Shade: the sky, and some of the sun thrown back by stone and earth. Never below `least`.
		vec3 shade = ambient + sun * 0.22;
		shade *= max(1.0, least / max(dot(shade, vec3(0.3, 0.59, 0.11)), 0.01));
		vec3 light = shade * mix(0.62, 1.0, smoothstep(0.0, 0.5, up)) + sun * on_sun * 0.8 + fire * on_fire;
		light += sun * rim * 1.1;
		// Strong light bends over instead of burning her colours: stone beside her never gets brighter than its own paint.
		float power = dot(light, vec3(0.3, 0.59, 0.11));
		light = mix(light, vec3(power), 0.35) * most / max(most, power);
		color = color * light + mix(vec3(dot(sun, vec3(0.33))), sun, 0.5) * rim * 0.05;
	}
	ALBEDO = color * tint.rgb;
}
