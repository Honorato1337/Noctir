shader_type canvas_item;

uniform vec4 tint_color : source_color = vec4(0.05, 0.08, 0.16, 1.0);
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.42;
uniform float dust_intensity : hint_range(0.0, 0.5) = 0.14;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist = length(centered * vec2(1.12, 1.0));
	float vignette = smoothstep(0.28, 0.78, dist) * vignette_strength;

	// Poeira/esporos luminosos sutis à deriva (sem custo alto no gl_compatibility)
	vec2 grid_uv = UV * vec2(26.0, 16.0) + vec2(TIME * 0.22, -TIME * 0.16);
	vec2 cell = floor(grid_uv);
	vec2 local = fract(grid_uv);
	float rnd = hash21(cell);
	float speck = 0.0;
	if (rnd > 0.86) {
		vec2 pt = vec2(fract(rnd * 13.7), fract(rnd * 29.3));
		float d = length(local - pt);
		float twinkle = 0.55 + 0.45 * sin(TIME * 2.5 + rnd * 18.0);
		speck = smoothstep(0.11, 0.0, d) * twinkle * dust_intensity;
	}

	vec3 glow_col = mix(tint_color.rgb, vec3(0.49, 0.95, 1.0), 0.55);
	vec3 col = mix(tint_color.rgb, glow_col, clamp(speck * 2.5, 0.0, 1.0));
	float alpha = clamp(vignette + speck * 0.65, 0.0, 0.75);
	COLOR = vec4(col, alpha);
}
