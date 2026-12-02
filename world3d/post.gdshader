shader_type canvas_item;
// v171: son görüntü işleme — hafif vinyet, film greni, kenarda renk sapması (lens hissi), yumuşak S eğrisi.
// HUD üstte (CanvasLayer 5), bu katman 3D görüntünün hemen üstünde (grafik_ek3d.gd).
uniform sampler2D ekran : hint_screen_texture, repeat_disable, filter_linear;
uniform float vinyet = 0.3;
uniform float gren = 0.02;
uniform float sapma = 0.0012;
uniform float s_egri = 0.12;
uniform float zaman = 0.0;
// v181: saate göre renk derecelendirme (world3d/renk_derece3d.gd yazar; ton_guc 0 = kapalı)
uniform vec3 ton_golge = vec3(0.6, 0.7, 0.8);
uniform vec3 ton_isik = vec3(1.0, 0.95, 0.85);
uniform float ton_guc = 0.0;
uniform float ton_doygunluk = 0.0;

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
	// v181: split toning — karanlık tonlar ton_golge'ye, parlak tonlar ton_isik'a; parlaklık korunur
	vec3 lw = vec3(0.299, 0.587, 0.114);
	float L = dot(col, lw);
	vec3 ton = mix(ton_golge, ton_isik, smoothstep(0.08, 0.75, L));
	ton /= max(dot(ton, lw), 0.001);
	col = mix(col, col * ton, ton_guc);
	col = mix(vec3(dot(col, lw)), col, 1.0 + ton_doygunluk);
	// vinyet
	col *= 1.0 - vinyet * smoothstep(0.08, 0.5, r2 * 1.6);
	// film greni (ekran konumu + zaman)
	float n = fract(sin(dot(uv * vec2(1920.0, 1080.0) + vec2(zaman * 37.0, zaman * 17.0), vec2(12.9898, 78.233))) * 43758.5453);
	col += (n - 0.5) * gren;
	COLOR = vec4(col, 1.0);
}
