shader_type canvas_item;

uniform vec4 icon_color : source_color = vec4(0.92, 0.95, 0.98, 1.0);

void fragment() {
	COLOR = vec4(icon_color.rgb, COLOR.a * icon_color.a);
}
