shader_type spatial;
// The ground of the Vale: earth, old cobbles that break up at their edges, raw rock where it is steep, puddles in the low
// and trodden places. `plan` is painted from the map: R road, G paved yard, B damp.
render_mode specular_schlick_ggx;
uniform sampler2D earth : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D cobble : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D rock : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D plan : filter_linear, repeat_disable;
uniform float half_size = 112.0;
global uniform vec4 him_at;
varying vec3 at;
varying vec3 up;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = NORMAL;
}

void fragment() {
	vec3 lay = texture(plan, (at.xz + half_size) / (2.0 * half_size)).rgb;
	vec2 px = floor(at.xz * 24.0) / 24.0;  // decisions are made per pixel of the drawing, so every edge is a pixel edge
	float big = noise(px * 0.09);
	float mid = noise(px * 0.42 + 7.0);
	float fine = noise(px * 2.3);
	vec3 c = texture(earth, at.xz / 4.0).rgb;
	c = mix(c, texture(earth, at.zx / 9.1 + 0.37).rgb, step(0.5, mid * 0.6 + fine * 0.4));
	c *= mix(vec3(0.66, 0.72, 0.86), vec3(1.34, 1.2, 1.0), smoothstep(0.25, 0.8, big));
	float trodden = lay.r * 1.15 + mid * 0.35 - 0.25;  // the road is first worn earth
	c = mix(c, c * vec3(0.82, 0.78, 0.8), clamp(trodden, 0.0, 1.0));
	float laid = max(lay.g * 1.25, lay.r * 0.95) - mid * 0.72 - fine * 0.2 + big * 0.14;
	float stones = step(0.12, laid);
	vec3 paved = texture(cobble, at.xz / 4.0).rgb * mix(0.82, 1.18, noise(px * 0.23 + 40.0));
	paved = mix(paved, paved * vec3(0.72, 0.86, 0.66), step(0.62, noise(px * 0.8 + 90.0)));  // moss in the joints
	c = mix(c, paved, stones);
	float calm = smoothstep(9.0, 40.0, -VERTEX.z);   // as in vale_stone
	c = mix(c, mix(textureLod(earth, at.xz / 4.0, 5.0).rgb, textureLod(cobble, at.xz / 4.0, 5.0).rgb, clamp(laid * 2.0, 0.0, 1.0)), calm * 0.7);
	c *= 1.0 - 0.5 * step(0.05, laid) * (1.0 - stones);  // a dark lip where the stones end
	float steep = step(up.y + fine * 0.06, 0.80);
	vec2 face = vec2((at.x + at.z) * 0.7, at.y);
	vec3 crag = mix(texture(rock, face / 2.7).rgb, texture(rock, face.yx / 11.0 + 0.3).rgb, 0.55);
	crag *= mix(0.55, 1.25, noise(vec2(face.x * 0.11, face.y * 0.5))) * mix(0.75, 1.15, step(0.5, noise(vec2(face.x * 0.05 + 9.0, face.y * 1.3))));
	c = mix(c, crag, steep);
	float wet = lay.b * 0.9 + noise(px * 0.31 + 20.0) * 0.8 - 0.55 + lay.r * 0.12 - steep;
	vec2 q = at.xz * 1.7;  // clods and ruts, so low light has something to catch on
	vec2 dent = vec2(noise(q + vec2(0.3, 0.0)) - noise(q - vec2(0.3, 0.0)), noise(q + vec2(0.0, 0.3)) - noise(q - vec2(0.0, 0.3)));
	vec2 r = vec2(face.x, face.y * 2.4) * 0.8;
	float ledge = noise(r + vec2(0.0, 0.35)) - noise(r - vec2(0.0, 0.35));
	vec3 bent = normalize(up + vec3(dent.x, 0.0, dent.y) * mix(0.55, 0.9, steep) * (1.0 - stones * 0.7) + vec3(0.0, ledge * 1.3 * steep, 0.0));
	float pool = step(0.42, wet) * (1.0 - steep);
	c *= mix(1.0, 0.62, smoothstep(0.1, 0.42, wet));
	c = mix(c, vec3(0.018, 0.022, 0.03), pool * 0.8);
	c *= mix(0.70, 1.0, smoothstep(0.9, 4.2, distance(at.xz, him_at.xz)));
	ALBEDO = c * 1.04;
	ROUGHNESS = pool > 0.5 ? 0.06 : mix(1.0, 0.6, smoothstep(0.15, 0.42, wet));
	NORMAL = normalize((VIEW_MATRIX * vec4(pool > 0.5 ? up : bent, 0.0)).xyz);
	SPECULAR = pool > 0.5 ? 0.75 : 0.08;
}
