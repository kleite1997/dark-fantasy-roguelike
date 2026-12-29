shader_type canvas_item;
// The skin the arts are written on: nearly black, stained, with the lines of a map that somebody scraped off it, and its edge burnt.
uniform float wide = 1.7778;
uniform float k = 1.0;         // how far it is open

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float cloud(vec2 p) { return noise(p) * 0.55 + noise(p * 2.1 + 7.0) * 0.28 + noise(p * 4.3 + 3.0) * 0.17; }

void fragment() {
	vec2 p = UV * vec2(wide, 1.0);
	float stain = cloud(p * 2.6);
	vec3 skin = mix(vec3(0.040, 0.030, 0.029), vec3(0.135, 0.102, 0.083), stain);
	skin *= 0.86 + 0.20 * noise(p * vec2(180.0, 46.0));                                       // the grain
	float high = cloud(p * 1.5 + 20.0) * 14.0;                                                // the map under it
	float line = 1.0 - smoothstep(0.0, 1.6, abs(fract(high) - 0.5) / fwidth(high));
	skin = mix(skin, vec3(0.25, 0.18, 0.125), line * 0.50 * smoothstep(0.35, 0.62, cloud(p * 3.3 + 40.0)));
	skin = mix(skin, vec3(0.15, 0.020, 0.024), 0.55 * smoothstep(0.66, 0.80, cloud(p * 1.9 + 90.0)));   // old, and not ink
	vec2 off = min(UV, 1.0 - UV) * vec2(wide, 1.0);
	float edge = min(off.x, off.y) + 0.035 * (cloud(p * 9.0) - 0.5);
	skin *= smoothstep(-0.01, 0.10, edge);
	COLOR = vec4(skin, 0.965 * k);
}
