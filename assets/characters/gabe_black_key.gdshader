shader_type canvas_item;

void fragment() {
	vec4 sampled = texture(TEXTURE, UV) * COLOR;
	if (sampled.a < 0.03 || (sampled.r < 0.035 && sampled.g < 0.035 && sampled.b < 0.035)) {
		discard;
	}
	COLOR = sampled;
}
