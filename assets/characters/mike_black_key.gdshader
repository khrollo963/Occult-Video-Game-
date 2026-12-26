shader_type canvas_item;

void fragment() {
	vec4 tex = texture(TEXTURE, UV) * COLOR;
	if (tex.r < 0.045 && tex.g < 0.045 && tex.b < 0.045) {
		discard;
	}
	COLOR = tex;
}
