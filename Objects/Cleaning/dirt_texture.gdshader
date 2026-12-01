shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform sampler2D dirt_albedo : source_color, filter_linear_mipmap;
uniform sampler2D clean_mask : filter_linear;

varying vec2 overlay_uv;

void vertex() {
	overlay_uv = VERTEX.xz + 0.5;
}

void fragment() {
	vec4 dirt = texture(dirt_albedo, overlay_uv);
	float mask = texture(clean_mask, overlay_uv).r;

	ALBEDO = dirt.rgb;
	ALPHA = dirt.a * mask;
}
