shader_type canvas_item;

void fragment() {
	float line = sin(UV.y * 300.0) * 0.5 + 0.5;
	COLOR = vec4(0.0, 0.0, 0.0, line * 0.15);
}
