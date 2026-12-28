shader_type spatial;
// A blow landing, drawn over the finished picture. Depth tells whose each pixel is: the ones who fight keep their own
// colours and get a pale edge, and only what is behind them sinks into ink. Everything starts where the iron lands and runs
// the way it was going. Each uniform from `ink` to `gone` has a curve of its own (HitImpact).
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D depth : hint_depth_texture, filter_nearest;
uniform vec3 night : source_color = vec3(0.028, 0.012, 0.024);
uniform vec3 blood : source_color = vec3(0.62, 0.05, 0.07);
uniform vec3 bone : source_color = vec3(0.90, 0.84, 0.74);
uniform vec2 at = vec2(0.5);        // where it lands, in the picture
uniform vec2 way = vec2(1.0, 0.0);  // the way the iron went, in the picture; 0 for a blow that goes out every way
uniform float wide = 0.3;           // how far the ink is felt, in picture heights
uniform float reach = 0.2;          // how far the strokes go
uniform float cut = 0.1;            // half the length of the mark where it lands
uniform float ink = 0.0;            // how dark what is behind them gets
uniform float lines = 0.0;
uniform float contrast = 0.0;
uniform float bend = 0.0;
uniform float edge = 0.0;           // the light of the blow on whoever is near, on the side it falls from
uniform float thin = 0.0;           // 0 strokes as they were made, 1 worn away to nothing
uniform float age = 0.0;            // how far they have flown
uniform float wild = 0.0;           // 0 the man: one clean cut, few straight strokes. 1 the wolf: gouges, crooked, to one side
uniform float skew = 0.0;           // which side the wild ones lean to, -1 or 1
uniform float cross_ = 0.0;         // a second cut across the first: this one found the weak place
uniform float seed = 0.0;
uniform vec4 who[14];                // feet, and how wide
uniform float tall[14];
uniform int many = 0;
uniform vec3 iron_a;
uniform vec3 iron_b;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233)) + seed) * 43758.5453); }

// A mark: long, thin, pointed at both ends. 1 in its core, 0.5 in the blood round it.
float mark(vec2 p, float half_long, float fat) {
	float r = abs(p.x) / max(half_long, 0.001);
	float w = fat * (1.0 - r) * (1.0 - thin);
	return r < 1.0 && abs(p.y) < w ? (abs(p.y) < w * 0.45 ? 1.0 : 0.5) : 0.0;
}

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
	float on = dot(off, dir);
	float side = off.x * dir.y - off.y * dir.x;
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
				c += mix(bone * 0.5, blood, 0.45) * edge * faces * exp(-far * far / (reach * reach * 0.9));
			}
		}
	} else {
		float hot = smoothstep(0.35, 0.9, max(c.r, max(c.g, c.b)) - min(c.g, c.b) * 0.4);   // fires and the mark of the blade burn through
		vec3 drawn = mix(night, blood * 0.22, smoothstep(0.04, 0.35, light) * 0.6) + c * 0.07;
		c = mix(c, drawn, ink * near * (1.0 - 0.75 * hot));
		// strokes that go where the iron goes, behind them: they open from a point back along its way
		float turn = round_ ? 0.0 : skew * wild * 0.22;
		vec2 p = round_ ? off : vec2(on * cos(turn) - side * sin(turn) + reach * 0.8, on * sin(turn) + side * cos(turn));
		float r = length(p);
		float a = atan(p.y, p.x) + wild * 0.06 * (hash(vec2(floor(r / reach * 9.0), 3.0)) - 0.5);
		float half_ = mix(0.46, 0.80, wild);
		float fan = a * (round_ ? mix(11.0, 8.0, wild) : mix(21.0, 14.0, wild));
		float lane = floor(fan);
		float h = hash(vec2(lane, 1.0));
		float start = reach * ((round_ ? 0.25 : 0.92) + mix(0.25, 0.50, wild) * hash(vec2(lane, 5.0)) + age * 0.40);
		float u = (r - start) / (reach * ((round_ ? 0.25 : 0.45) + mix(0.35, 0.60, wild) * hash(vec2(lane, 9.0))));
		float open = round_ ? 0.80 : smoothstep(half_, half_ * 0.3, abs(a));
		float fat = smoothstep(0.0, 0.22, u) * (1.0 - u) * mix(1.05, 0.40 + 0.60 * fract(h * 7.0), wild) * open * (1.0 - thin);
		if (h > mix(0.55, 0.45, wild) && u > 0.0 && u < 1.0 && abs(fract(fan) - 0.5) * 2.0 < fat) {
			vec3 clean = mod(lane, 2.0) < 0.5 ? bone * 0.62 : night;
			vec3 raw = h > 0.92 ? bone * 0.75 : (h > 0.68 ? blood : night);
			c = mix(c, mix(clean, raw, step(0.5, wild)), lines * (1.0 - smoothstep(reach * 1.0, reach * 1.9, far)));
		}
	}

	if (!round_) {
		float got = 0.0;
		if (wild < 0.5) got = mark(vec2(on, side), cut, 0.0095);
		else for (int i = 0; i < 3; i++) {   // three points, dragged through: not level, not of a length
			float k = float(i) - 1.0;
			got = max(got, mark(vec2(on - 0.10 * cut * k * skew, side - k * 0.034 - skew * on * on * 0.9 / max(cut, 0.01) * 0.25), cut * (i == 1 ? 1.0 : 0.55 + 0.25 * hash(vec2(k, 8.0))), i == 1 ? 0.013 : 0.007));
		}
		if (cross_ > 0.5) got = max(got, mark(vec2(on * 0.42 - side * 0.91, on * 0.91 + side * 0.42), cut * 0.62, 0.006));
		c = mix(c, got > 0.7 ? bone : blood * 1.3, step(0.3, got) * lines);
	}
	ALBEDO = c;
}
