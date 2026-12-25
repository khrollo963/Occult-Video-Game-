shader_type canvas_item;

uniform vec4 sky_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform bool night_mode = false;

void fragment() {
	vec4 source = texture(TEXTURE, UV);
	if (source.a < 0.5) {
		discard;
	}
	COLOR = vec4(source.rgb * sky_tint.rgb, 1.0);
}
