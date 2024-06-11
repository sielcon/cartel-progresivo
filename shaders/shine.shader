shader_type canvas_item;

uniform float shine_power: hint_range(-1.0, 10.0, 0.01) = 0.1;
uniform float line_width: hint_range(0.0, 2.0, 0.01) = 0.1;
uniform float angle: hint_range(0.0, 6.28318530718, 0.01) = 0.785398163397;
uniform float progress: hint_range(0.0, 2.0, 0.01) = 1.0;

// --- Functions --- //
vec2 rotate_precalculated(vec2 _pos, float _sine, float _cosine) {
	return vec2(_pos.x * _cosine + _pos.y * -_sine, _pos.x * _sine + _pos.y * _cosine);
}

void fragment() {
	float sine = sin(angle);
	float cosine = cos(angle);
	float len = 1.5 - max(abs(sine), abs(cosine)) + line_width;
	float line = smoothstep(-line_width, line_width, 
			rotate_precalculated((SCREEN_UV - vec2(0.5)), sine, cosine).y - progress + len);
	vec3 tex = texture(SCREEN_TEXTURE, SCREEN_UV).rgb;
	COLOR.rgb = tex + tex * shine_power * vec3(line * (1.0 - line));
}
