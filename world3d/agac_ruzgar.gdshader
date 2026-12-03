shader_type spatial;
render_mode cull_disabled;
// v238 D-ÇEŞİT / D-GRAFİK: cadde ağaçlarının tacı (sokak_kimlik3d) rüzgârda salınır, mevsime göre renk değiştirir ve
// kışın seyrelir (dallar görünür). COLOR.a < 0.75 = palmiye yaprağı: hep yeşil, seyrelmez. agac_ruzgar3d.gd sürer.

uniform float ruzgar = 0.4;              // 0 durgun .. 1.2 fırtına
uniform vec2 yon = vec2(0.8, 0.6);       // rüzgâr yönü (x, z), birim
uniform vec3 ton = vec3(0.8, 0.55, 0.2); // mevsim tonu (sonbahar altını, kış kahvesi, bahar körpe yeşili)
uniform float ton_k = 0.0;               // 0 yaz yeşili .. 1 tamamen mevsim tonu
uniform float seyrek = 0.0;              // 0 gür .. 0.8 çıplak (hücre başına yaprak düşmesi)

varying vec3 wp;

float h3(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float ph = wp.x * 0.29 + wp.z * 0.23;
	float s = sin(TIME * 1.25 + ph) * 0.6 + sin(TIME * 2.7 + ph * 1.7) * 0.25;
	float palm = COLOR.a < 0.75 ? 1.6 : 1.0;
	vec2 d = yon * (s * 0.11 + 0.06) * ruzgar * palm;
	float flut = sin(TIME * 6.3 + wp.x * 3.1 + wp.y * 2.3 + wp.z * 2.7) * 0.022 * (0.4 + ruzgar);
	VERTEX.xz += d + vec2(flut, -flut * 0.7);
	VERTEX.y += flut * 0.5;
}

void fragment() {
	vec3 c = COLOR.rgb;
	if (COLOR.a >= 0.75) {
		float l = dot(c, vec3(0.3, 0.59, 0.11));
		c = mix(c, ton * (l * 2.4), ton_k);
		if (seyrek > 0.001) {
			float n = h3(floor(wp * 2.3));
			if (n < seyrek) {
				if (n > seyrek - 0.1 && n > 0.02) {
					c = vec3(0.21, 0.16, 0.12);   // yaprağı dökülmüş dal
				} else {
					discard;
				}
			}
		}
	}
	ALBEDO = c;
	ROUGHNESS = 0.85;
}
