shader_type canvas_item;
render_mode unshaded;

uniform sampler2D sky : source_color, filter_nearest, repeat_disable;
uniform vec2 view_size = vec2(1152.0, 720.0);

void fragment() {
	vec2 pos = UV * view_size;
	float scale = min(view_size.x / 1152.0, view_size.y / 720.0);
	// Mirror a star-only patch. Both sides of every join sample the same texel.
	vec2 tile = abs(fract(pos / (vec2(480.0, 400.0) * scale)) * 2.0 - 1.0);
	vec3 stars = texture(sky, vec2(0.012, 0.018) + tile * vec2(0.26, 0.34)).rgb;

	vec2 art_size = vec2(1152.0, 768.0) * scale;
	bool portrait = view_size.x < view_size.y;
	vec2 origin = vec2(view_size.x * 0.76 - art_size.x * 0.78,
		(view_size.y - art_size.y) * 0.5);
	if (portrait) {
		origin = vec2(view_size.x - art_size.x, view_size.y * 0.22 - art_size.y * 0.52);
	}
	vec2 art_uv = (pos - origin) / art_size;
	vec2 edge = min(art_uv, 1.0 - art_uv);
	float blend = smoothstep(0.0, 0.028, min(edge.x, edge.y));
	vec3 scene = mix(stars, texture(sky, clamp(art_uv, 0.0, 1.0)).rgb, blend);
	float shade = portrait ? 0.14 : 0.27 * (1.0 - smoothstep(0.16, 0.54, UV.x));
	COLOR = vec4(scene * (1.0 - shade), 1.0);
}
