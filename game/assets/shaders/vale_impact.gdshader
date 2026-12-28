shader_type spatial;
// A blow landing, drawn over the finished picture. Depth tells whose each pixel is: the ones who fight keep their own
// colours and are lit from where the iron lands, and only what is behind them darkens. Nothing is drawn on it: what flies or
// glows is in the world (ImpactStage). Only the change, which was approved with them, keeps its strokes (`lines`). Each uniform from `ink` on has a curve of its own (HitImpact).
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D depth : hint_depth_texture, filter_nearest;
uniform vec3 night : source_color = vec3(0.028, 0.012, 0.024);
uniform vec3 blood : source_color = vec3(0.62, 0.05, 0.07);
uniform vec3 warm : source_color = vec3(0.78, 0.50, 0.36);
uniform vec2 at = vec2(0.5);        // where it lands, in the picture
uniform vec2 way = vec2(1.0, 0.0);  // the way the iron went, in the picture; 0 for a blow that goes out every way
uniform float wide = 0.3;           // how far the ink is felt, in picture heights
uniform float reach = 0.2;          // how far its light is felt
uniform float ink = 0.0;            // how dark what is behind them gets
uniform float contrast = 0.0;
uniform float bend = 0.0;
uniform float edge = 0.0;           // the light of the blow on whoever is near, on the side it falls from
uniform vec3 bone : source_color = vec3(0.90, 0.84, 0.74);
uniform float lines = 0.0;          // strokes out of him all round
uniform float thin = 0.0;           // 0 as they were made, 1 worn away
uniform float age = 0.0;            // how far they have flown
uniform vec4 who[14];                // feet, and how wide
uniform float tall[14];
uniform int many = 0;
uniform vec3 iron_a;
uniform vec3 iron_b;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233)) + 1.0) * 43758.5453); }

void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }

float theirs(vec2 uv, mat4 unproject, mat4 to_world) {
	vec4 v = unproject * vec4(uv * 2.0 - 1.0, texture(depth, uv).r, 1.0);
	vec3 p = (to_world * vec4(v.xyz / v.w, 1.0)).xyz;
	for (int i = 0; i < many; i++) {
		vec3 d = p - who[i].xyz;
		if (d.y > 0.09 && d.y < tall[i] && dot(d.xz, d.xz) < who[i].w * who[i].w) return 1.0;
	}
	vec3 along = iron_b - iron_a;
	float k = clamp(dot(p - iron_a, along) / max(dot(along, along), 0.0001), 0.0, 1.0);
	return distance(p, iron_a + along * k) < 0.22 ? 1.0 : 0.0;
}

void fragment() {
	vec2 cell = 1.0 / VIEWPORT_SIZE;
	float aspect = VIEWPORT_SIZE.x / VIEWPORT_SIZE.y;
	vec2 off = (SCREEN_UV - at) * vec2(aspect, 1.0);
	float far = length(off);
	bool round_ = dot(way, way) < 0.01;
	vec2 dir = round_ ? off / max(far, 0.001) : way;
	float near = exp(-far * far / max(wide * wide * 0.45, 0.0001));

	// the picture gives way a little where it lands
	vec2 uv = SCREEN_UV - dir * bend * exp(-far * far / (reach * reach * 0.25)) * vec2(1.0 / aspect, 1.0);
	float me = theirs(uv, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	vec3 c = texture(screen, uv).rgb;
	float light = dot(c, vec3(0.3, 0.55, 0.15));

	if (me > 0.5) {
		// they stand out: more between their own lights and darks, never white
		c = mix(c, c * (1.0 + 0.9 * (light - 0.10)) * 1.10, contrast * max(near, 0.4));
		if (edge > 0.0) {   // lit from where the iron struck, and only there: not an outline
			vec2 out_ = vec2(theirs(uv - vec2(cell.x, 0.0), INV_PROJECTION_MATRIX, INV_VIEW_MATRIX) - theirs(uv + vec2(cell.x, 0.0), INV_PROJECTION_MATRIX, INV_VIEW_MATRIX),
				theirs(uv - vec2(0.0, cell.y), INV_PROJECTION_MATRIX, INV_VIEW_MATRIX) - theirs(uv + vec2(0.0, cell.y), INV_PROJECTION_MATRIX, INV_VIEW_MATRIX));
			if (dot(out_, out_) > 0.5) {
				float faces = max(0.0, dot(normalize(out_), -off / max(far, 0.001)));
				c += warm * 0.55 * edge * faces * exp(-far * far / (reach * reach * 0.9));
			}
		}
	} else {
		float hot = smoothstep(0.35, 0.9, max(c.r, max(c.g, c.b)) - min(c.g, c.b) * 0.4);   // fires and the mark of the blade burn through
		float old = step(0.001, lines);
		vec3 drawn = mix(night, blood * mix(0.10, 0.22, old), smoothstep(0.04, 0.35, light) * 0.5) + c * mix(0.22, 0.07, old);   // darker, and still the same place
		c = mix(c, drawn, ink * near * (1.0 - 0.75 * hot));
		if (lines > 0.0) {
			float a = atan(off.y, off.x) + 0.06 * (hash(vec2(floor(far / reach * 9.0), 3.0)) - 0.5);
			float lane = floor(a * 8.0);
			float h = hash(vec2(lane, 1.0));
			float start = reach * (0.25 + 0.50 * hash(vec2(lane, 5.0)) + age * 0.40);
			float u = (far - start) / (reach * (0.25 + 0.60 * hash(vec2(lane, 9.0))));
			float fat = smoothstep(0.0, 0.22, u) * (1.0 - u) * (0.40 + 0.60 * fract(h * 7.0)) * 0.80 * (1.0 - thin);
			if (h > 0.45 && u > 0.0 && u < 1.0 && abs(fract(a * 8.0) - 0.5) * 2.0 < fat)
				c = mix(c, h > 0.92 ? bone * 0.75 : (h > 0.68 ? blood : night), lines * (1.0 - smoothstep(reach, reach * 1.9, far)));
		}
	}
	ALBEDO = c;
}
