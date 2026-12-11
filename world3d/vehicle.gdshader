shader_type spatial;
render_mode cull_disabled;
// Araçlar: köşe rengi alfa = 0 gövde (INSTANCE_CUSTOM rengi), 0.5 sabit, 1 sabit + ışık, 0.9 çakar (yanıp söner).
// Camlar gökyüzünü hafifçe yansıtsın diye düşük pürüzlülük; gece farlar ve tabelalar parlar.

uniform float night = 0.0;
uniform vec3 body_fallback = vec3(0.95);   // tek başına MeshInstance (oyuncu aracı) için
uniform float hasar = 0.0;                 // v400: yalnız oyuncu aracının malzeme kopyasında > 0 (çizik, ezik, toz)
varying vec3 lp;
varying vec3 col;
varying float kind;
varying float lit;

void vertex() {
	kind = COLOR.a;
	lp = VERTEX;
	// v91: INSTANCE_CUSTOM.a 0.5-0.85 = park etmiş araç, farlar sönük (world/gece_trafik.gd)
	lit = (INSTANCE_CUSTOM.a > 0.5 && INSTANCE_CUSTOM.a < 0.85) ? 0.0 : 1.0;
	if (COLOR.a < 0.25) {
		col = INSTANCE_CUSTOM.a > 0.5 ? INSTANCE_CUSTOM.rgb : body_fallback;
	} else {
		col = COLOR.rgb;
	}
}

void fragment() {
	ALBEDO = col;
	if (hasar > 0.0 && kind < 0.25) {
		// v400 A1-c: hasar — kaporta çizikleri (ince açık çizgiler), ezik gölgeleri ve tampon köşelerinde boya atığı.
		vec2 q = lp.xz * vec2(9.0, 3.0) + lp.y * 2.0;
		float cz = smoothstep(0.92, 0.985, sin(q.x * 3.1 + sin(q.y * 1.7) * 2.0) * sin(q.y * 0.9 + lp.y * 5.0));
		float ezik = smoothstep(0.55, 0.9, sin(lp.x * 2.3 + 1.1) * sin(lp.z * 1.7 + lp.y * 3.0));
		float kose = smoothstep(1.6, 2.2, abs(lp.z)) * smoothstep(0.5, 0.85, abs(lp.x));
		float h = clamp(hasar, 0.0, 1.0);
		ALBEDO = mix(ALBEDO, vec3(0.78, 0.78, 0.76), cz * h * 0.8);
		ALBEDO *= 1.0 - ezik * h * 0.35;
		ALBEDO = mix(ALBEDO, vec3(0.3, 0.3, 0.32), kose * h * 0.7);
	}
	bool glass = col.b > col.r && col.r < 0.2 && kind > 0.25 && kind < 0.75;
	ROUGHNESS = glass ? 0.12 : (kind < 0.25 ? 0.35 : 0.8);
	METALLIC = kind < 0.25 ? 0.25 : 0.0;
	if (kind > 0.75) {
		float e = 0.35 + night * 2.2;
		if (kind < 0.95) {
			// v84 U6: a = 0.9 çakar — kırmızı ve mavi ters fazda yanıp söner (world3d/arac_cesit.gd)
			float ph = col.b > col.r ? 0.5 : 0.0;
			float on = step(0.5, fract(TIME * 2.4 + ph));
			e = 0.12 + on * (2.2 + night * 3.0);
		}
		EMISSION = col * mix(0.04, e, lit);
	}
}
