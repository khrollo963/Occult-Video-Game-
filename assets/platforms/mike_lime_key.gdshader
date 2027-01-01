shader_type canvas_item;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.g > 0.85 && tex.r < 0.78 && tex.b < 0.18) {
		discard;
	}
	COLOR = tex * COLOR;
}
