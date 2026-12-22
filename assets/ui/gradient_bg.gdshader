shader_type canvas_item;

uniform vec4 top_color : source_color = vec4(0.25, 0.12, 0.45, 1.0);
uniform vec4 bottom_color : source_color = vec4(0.12, 0.06, 0.22, 1.0);
uniform bool rainbow_mode = false;

void fragment() {
	if (rainbow_mode) {
		float band = UV.y * 5.0;
		vec3 colors[6];
		colors[0] = vec3(0.95, 0.20, 0.25);
		colors[1] = vec3(1.0, 0.55, 0.16);
		colors[2] = vec3(0.98, 0.85, 0.20);
		colors[3] = vec3(0.25, 0.78, 0.34);
		colors[4] = vec3(0.18, 0.58, 0.95);
		colors[5] = vec3(0.50, 0.30, 0.88);
		int index = int(floor(band));
		COLOR = vec4(mix(colors[index], colors[min(index + 1, 5)], fract(band)), 1.0);
	} else {
		COLOR = mix(bottom_color, top_color, UV.y);
	}
}
