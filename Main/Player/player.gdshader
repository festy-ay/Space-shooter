shader_type canvas_item;

uniform vec3 color: source_color = vec3(1);
uniform float progress: hint_range(0.0, 1.0, 0.1) = 0;

void fragment() {
	float current_a = COLOR.a;
	vec4 target_colour = mix(COLOR, vec4(color, current_a),progress);
	COLOR = target_colour;
}
