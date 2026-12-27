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
uniform float wide = 0.3;           // how far it is felt, in picture heights
uniform float cut = 0.1;            // half the length of the mark where it lands
uniform float ink = 0.0;            // how dark what is behind them gets
uniform float lines = 0.0;
uniform float contrast = 0.0;
uniform float bend = 0.0;
uniform float gone = 0.0;           // 0 whole, 1 eaten away, in whole pixels
uniform float age = 0.0;
uniform float seed = 0.0;
uniform vec4 who[7];                // feet, and how wide
uniform float tall[7];
uniform int many = 0;
uniform vec3 iron_a;
uniform vec3 iron_b;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233)) + seed) * 43758.5453); }

float bayer(vec2 f) {
	ivec2 p = ivec2(f) % 4;
	int a = p.x ^ p.y;
	return (float(((a & 1) << 3) | ((p.y & 1) << 2) | (a & 2) | ((p.y & 2) >> 1)) + 0.5) / 16.0;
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
	float near = 1.0 - smoothstep(wide * 0.35, wide, far);

	// the picture gives way a little where it lands
	float push = bend * exp(-far * far / (wide * wide * 0.10));
	vec2 uv = SCREEN_UV - dir * push * vec2(1.0 / aspect, 1.0);
	float me = theirs(uv, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	vec3 was = texture(screen, uv).rgb;
	vec3 c = was;
	float light = dot(c, vec3(0.3, 0.55, 0.15));

	// they stand out: more between their own lights and darks, never white
	vec3 strong = c * 1.12 + 0.012;
	strong += (light - 0.12) * 0.9 * c;
	c = mix(c, me > 0.5 ? strong : c, contrast * mix(near, 1.0, step(1.0, wide)));

	if (me < 0.5) {
		float hot = smoothstep(0.35, 0.9, max(c.r, max(c.g, c.b)) - min(c.g, c.b) * 0.4);   // fires and the mark of the blade burn through
		float k = ink * near * (1.0 - 0.75 * hot);
		vec3 drawn = mix(night, blood * 0.30, smoothstep(0.02, 0.30, light) * 0.55) + c * 0.16;
		c = mix(c, drawn, k);
		// strokes that go where the iron goes, behind them: they open from a point back along its way, few and long
		float core = min(wide, 0.75);
		vec2 from = round_ ? off : vec2(on + core * 0.9, side);
		float r = length(from);
		float fan = atan(from.y, from.x) * (round_ ? 9.0 : 30.0);
		float lane = floor(fan);
		float h = hash(vec2(lane, 1.0));
		float start = core * ((round_ ? 0.20 : 0.55) + 0.55 * hash(vec2(lane, 5.0)) + age * 0.45);
		float len = core * (0.45 + 0.75 * hash(vec2(lane, 9.0)));
		float u = (r - start) / len;
		float thick = abs(fract(fan) - 0.5) * 2.0;
		float open = round_ ? 1.0 : smoothstep(0.75, 0.25, abs(atan(from.y, from.x)));
		// thick where it starts, a hair where it ends
		if (h > 0.55 && u > 0.0 && u < 1.0 && thick < smoothstep(0.0, 0.35, u) * (1.0 - u) * (round_ ? 0.30 : 0.7) * (0.4 + fract(h * 7.0)) * open)
			c = mix(c, h > 0.88 ? bone * 0.75 : (h > 0.72 ? blood : night), lines * (1.0 - smoothstep(core * 0.5, core * 1.3, far)));
	} else if (ink > 0.0) {   // a pale line round them, on the side the blow comes from
		float edge = 1.0 - min(min(theirs(uv + vec2(cell.x, 0.0), INV_PROJECTION_MATRIX, INV_VIEW_MATRIX), theirs(uv - vec2(cell.x, 0.0), INV_PROJECTION_MATRIX, INV_VIEW_MATRIX)),
			theirs(uv + vec2(0.0, -cell.y), INV_PROJECTION_MATRIX, INV_VIEW_MATRIX));
		c = mix(c, mix(blood, bone, 0.75), edge * ink * near * 0.85);
	}

	// the mark itself: long, thin, pointed at both ends
	float reach = abs(on) / max(cut, 0.001);
	float half_ = min(cut * 0.085, 0.017) * (1.0 - reach) * (0.7 + 0.6 * hash(vec2(floor(on * 90.0), 3.0)));
	if (!round_ && reach < 1.0 && abs(side) < half_) c = mix(c, abs(side) < half_ * 0.45 ? bone : blood * 1.3, lines);

	ALBEDO = c;
	ALPHA = bayer(FRAGCOORD.xy) < gone ? 0.0 : 1.0;
}
