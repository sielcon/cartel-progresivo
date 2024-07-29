shader_type canvas_item;

uniform float radius = 0.3;
uniform float balls = 10;
uniform float spread = 0.1;
uniform float speed = 3.0;
uniform float border_margin = 0.2;
uniform float balls_radius = 0.05;

void fragment() {
	
	COLOR.a = 0.0; // Transparent by default
	for (float i = 0.0; i < balls; i++)
	{
		float border = 0.5 - border_margin;
		float t = speed * (TIME - spread * i);
		vec2 pos = radius * vec2(sin(t), cos(t));
		pos = clamp(pos, -border, border) + 0.5;
		float d = distance(UV, pos);
		
		COLOR.a += smoothstep(d - fwidth(d), d + fwidth(d), balls_radius - balls_radius * i / balls);
	}
}