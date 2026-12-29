shader_type sky;
// A low sun that gives no warmth, half eaten, behind torn cloud. Flat bands with a dither between them.
uniform vec3 high : source_color = vec3(0.055, 0.065, 0.10);
uniform vec3 mid : source_color = vec3(0.17, 0.175, 0.215);
uniform vec3 low : source_color = vec3(0.30, 0.225, 0.20);
uniform vec3 sun : source_color = vec3(1.0, 0.86, 0.66);
uniform vec3 sun_at = vec3(0.0, 0.3, -1.0);

uniform float bite = 1.0;   // the sun is half eaten, the moon is whole
uniform float wide = 0.0;   // 1: the moon, far too large
uniform float stars = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void sky() {
	vec3 d = EYEDIR;
	float h = max(d.y, 0.0);
	float to = dot(normalize(d), normalize(sun_at));
	float side = 0.5 + 0.5 * dot(normalize(d.xz + 0.0001), normalize(sun_at.xz));
	vec3 rim = mix(mid * 0.95, low, pow(side, 2.5));
	vec3 c = mix(rim, mid, smoothstep(0.0, 0.26, h));
	c = mix(c, high, smoothstep(0.16, 0.75, h));
	vec2 p = d.xz / (h + 0.16);
	float cloud = noise(p * vec2(0.9, 2.1)) * 0.55 + noise(p * vec2(2.3, 5.0) + 4.0) * 0.3 + noise(p * vec2(6.0, 12.0)) * 0.15;
	float torn = floor(smoothstep(0.42, 0.72, cloud) * 4.0 + hash(floor(p * 60.0)) * 0.6) / 4.0;
	c = mix(c, mix(high * 0.85, low * 0.5, pow(side, 5.0) * (1.0 - h)), torn * 0.9);
	vec2 grid = floor(d.xz / (d.y + 0.35) * 150.0);
	c += vec3(0.55, 0.62, 0.75) * stars * step(0.9965, hash(grid)) * hash(grid + 3.0) * (1.0 - torn) * smoothstep(0.05, 0.3, h);
	float rim_at = mix(0.99825, 0.9950, wide);
	float disc = smoothstep(rim_at, rim_at + 0.00015, to);
	vec3 eaten = normalize(sun_at) + vec3(0.022, 0.018, 0.0);
	disc *= 1.0 - bite * smoothstep(0.9984, 0.99855, dot(normalize(d), normalize(eaten)));
	c += sun * (pow(max(to, 0.0), 900.0) * 0.45 + pow(max(to, 0.0), 60.0) * 0.20 + pow(max(to, 0.0), 9.0) * 0.07) * (1.0 - torn * 0.55);
	c += sun * disc * 2.2 * (1.0 - torn * 0.7);
	if (wide > 0.5) {  // seas and scars on the moon
		vec3 across = normalize(cross(normalize(sun_at), vec3(0.0, 1.0, 0.0)));
		vec2 face = floor(vec2(dot(normalize(d), across), dot(normalize(d), cross(across, normalize(sun_at)))) * 420.0) / 42.0;
		float sea = noise(face * 0.9 + 4.0) * 0.65 + noise(face * 2.3) * 0.35;
		c -= sun * disc * 1.35 * step(0.52, sea) * (1.0 - torn * 0.7);
	}
	COLOR = c;
}
