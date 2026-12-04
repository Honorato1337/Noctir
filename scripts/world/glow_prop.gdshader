shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec4 glow_color : source_color = vec4(0.49, 0.95, 1.0, 0.65);
uniform float phase = 0.0;
uniform float flicker_amp = 0.12;

void fragment() {
	vec2 centered = (UV - vec2(0.5)) * 2.0;
	float dist = clamp(length(centered), 0.0, 1.0);
	float pulse = 1.0 + sin(TIME * 3.1 + phase) * flicker_amp + cos(TIME * 5.3 + phase * 1.7) * (flicker_amp * 0.35);
	float core = pow(max(0.0, 1.0 - dist), 3.4) * 0.55;
	float halo = pow(max(0.0, 1.0 - dist), 1.9) * 0.26;
	float intensity = (core + halo) * pulse * glow_color.a;
	COLOR = vec4(glow_color.rgb * intensity, intensity);
}
