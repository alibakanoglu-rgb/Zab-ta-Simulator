shader_type canvas_item;
// v171: son görüntü işleme — hafif vinyet, film greni, kenarda renk sapması (lens hissi), yumuşak S eğrisi.
// HUD üstte (CanvasLayer 5), bu katman 3D görüntünün hemen üstünde (grafik_ek3d.gd).
uniform sampler2D ekran : hint_screen_texture, repeat_disable, filter_linear;
uniform float vinyet = 0.3;
uniform float gren = 0.02;
uniform float sapma = 0.0012;
uniform float s_egri = 0.12;
uniform float zaman = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 c = uv - vec2(0.5);
	float r2 = dot(c, c);
	vec2 of = c * sapma * (0.4 + r2 * 6.0);
	vec3 col;
	col.r = texture(ekran, uv + of).r;
	col.g = texture(ekran, uv).g;
	col.b = texture(ekran, uv - of).b;
	// yumuşak S eğrisi: gölge biraz derin, parlak kısım biraz açık
	vec3 s = col * col * (3.0 - 2.0 * col);
	col = mix(col, s, s_egri);
	// vinyet
	col *= 1.0 - vinyet * smoothstep(0.08, 0.5, r2 * 1.6);
	// film greni (ekran konumu + zaman)
	float n = fract(sin(dot(uv * vec2(1920.0, 1080.0) + vec2(zaman * 37.0, zaman * 17.0), vec2(12.9898, 78.233))) * 43758.5453);
	col += (n - 0.5) * gren;
	COLOR = vec4(col, 1.0);
}
