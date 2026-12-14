// Anime cel shading for 3D characters (ADR 0010): banded diffuse, hard specular, rim light.
// Pair with toon_outline.gdshader as the material's next_pass for the ink line.
shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 shade_color : source_color = vec4(0.62, 0.52, 0.62, 1.0); // multiplied into the shadow band
uniform float shade_threshold : hint_range(-1.0, 1.0) = 0.05;
uniform float shade_softness : hint_range(0.0, 0.5) = 0.04;
uniform float spec_size : hint_range(0.0, 1.0) = 0.06;
uniform float spec_strength : hint_range(0.0, 1.0) = 0.35;
uniform vec4 rim_color : source_color = vec4(1.0, 0.92, 0.85, 1.0);
uniform float rim_width : hint_range(0.0, 1.0) = 0.25;
uniform float rim_strength : hint_range(0.0, 1.0) = 0.4;

void fragment() {
	ALBEDO = texture(albedo_tex, UV).rgb * tint.rgb;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float lit = smoothstep(shade_threshold - shade_softness, shade_threshold + shade_softness, ndl);
	// Distance falloff and shadows stay smooth; only the N.L terminator is banded.
	float atten = clamp(ATTENUATION, 0.0, 1.0);
	lit *= smoothstep(0.35, 0.55, atten);
	vec3 band = mix(shade_color.rgb, vec3(1.0), lit);
	DIFFUSE_LIGHT += ALBEDO * band * LIGHT_COLOR * max(atten, 0.35) / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float spec = step(1.0 - spec_size, dot(NORMAL, h)) * lit;
	SPECULAR_LIGHT += spec * spec_strength * LIGHT_COLOR * atten / PI;
	float rim = smoothstep(1.0 - rim_width, 1.0, 1.0 - dot(NORMAL, VIEW)) * lit;
	SPECULAR_LIGHT += rim * rim_strength * rim_color.rgb * LIGHT_COLOR * atten / PI;
}
