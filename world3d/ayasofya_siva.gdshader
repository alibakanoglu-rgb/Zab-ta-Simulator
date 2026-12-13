shader_type spatial;
// v429 Ayasofya dış sıvası (L1-f gerçekçilik). cami_malzeme.gd desen 2 (yalnız Ayasofya) bu shader'ı kullanır.
// Gözlem: dış duvarlar 1847-49 Fossati onarımından kalma somon/okra badanalı kireç sıvası; yer yer soluk
// kırmızı-okra yatay bantlar (Bizans almaşık örgüyü taklit eden boya), duvar duvar ton farkı (farklı dönem
// badanası), saçak/pencere altlarından inen yağmur izleri, dipte nem ve kir, sıvanın döküldüğü yerlerde
// Bizans tuğlası (ince tuğla + kalın kireç harcı, ~10 cm sıra). Sabit renkler doğrusal uzayda (sRGB değil). Dünya koordinatında; 90-220 m arası düz renge söner.
uniform vec3 albedo : source_color = vec3(0.82, 0.6, 0.5);
uniform float gece = 0.0;
uniform float taban = 0.0;      // zemin kotu (m, dünya y): dip nemi ve kir buradan ölçülür
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return vn(p) * 0.55 + vn(p * 2.03 + 7.1) * 0.3 + vn(p * 4.1 + 3.3) * 0.15;
}

// Sıva dökülmesi maskesi (0 sıva, 1 açık tuğla). Dipte ve kenarlarda daha sık, üst kotlarda seyrek.
float dokuk(vec2 uv, float yk) {
	float n = fbm(uv * 0.32 + vec2(11.0, 4.0));
	float esik = 0.76 - 0.12 * (1.0 - smoothstep(0.0, 5.0, yk));
	return smoothstep(esik, esik + 0.025, n);
}

// Kabartma yüksekliği (m): elle çekilmiş sıvanın dalgası, dökük yerde 2 cm çukur + tuğla derzi.
float yuk(vec2 uv, float yk) {
	float d = dokuk(uv, yk);
	float dalga = vn(uv * 1.7) * 0.004 + vn(uv * 13.0) * 0.0012;
	float sira = fract(uv.y / 0.1);
	float tug = smoothstep(0.08, 0.14, sira) * (1.0 - smoothstep(0.5, 0.56, sira));
	return (1.0 - d) * (0.02 + dalga) + d * tug * 0.006;
}

void fragment() {
	vec3 n = normalize(wn);
	vec2 uv;
	bool yatay = abs(n.y) > 0.7;
	if (yatay) {
		uv = wp.xz;
	} else {
		vec2 t = normalize(vec2(-n.z, n.x) + vec2(0.0001, 0.0));
		uv = vec2(dot(wp.xz, t), wp.y);
	}
	float yk = wp.y - taban;
	// 1) duvar duvar badana tonu: pembe-somon ↔ sarı okra
	float ton = fbm(uv * 0.03 + vec2(5.0, 1.0));
	vec3 c = mix(albedo * vec3(1.0, 0.93, 0.98), albedo * vec3(1.04, 1.1, 0.86), smoothstep(0.35, 0.7, ton));
	c *= 0.94 + 0.12 * vn(uv * 0.08 + vec2(3.0, 8.0));
	// 2) Fossati bantları: ~1.05 m aralık, yarısı kiremit kırmızısı; soluk, yer yer neredeyse silinmiş
	float bf = fract(wp.y / 1.05);
	float bant = smoothstep(0.48, 0.52, bf) * (1.0 - smoothstep(0.96, 1.0, bf));
	float bantk = (1.0 - step(0.5, yatay ? 1.0 : 0.0)) * smoothstep(0.45, 0.8, fbm(uv * 0.05 + vec2(2.0, 9.0))) * 0.5;
	c = mix(c, c * vec3(0.9, 0.74, 0.7), bant * bantk);
	// 3) badana lekesi ve fırça izi
	c *= 0.93 + 0.1 * fbm(uv * 0.6);
	c *= 0.97 + 0.04 * vn(vec2(uv.x * 4.0, uv.y * 0.8));
	// 4) yağmur izleri: yukarıdan inen dikey koyu şeritler (yalnız düşey yüzde)
	if (!yatay) {
		float iz = smoothstep(0.5, 0.8, vn(vec2(uv.x * 1.6, wp.y * 0.035)));
		iz *= 0.6 + 0.4 * vn(vec2(uv.x * 6.0, wp.y * 0.2));
		c = mix(c, c * vec3(0.66, 0.64, 0.62), iz * 0.55);
	}
	// 5) dip nemi + sıçrama kiri (ilk ~2.5 m)
	float dip = 1.0 - smoothstep(0.2, 2.6 + 0.6 * vn(vec2(uv.x * 0.5, 1.0)), yk);
	c = mix(c, c * vec3(0.55, 0.53, 0.5), dip * 0.7);
	// 6) dökük sıva: Bizans tuğlası (4-5 cm tuğla, kalın açık harç), kenarda koyu halka
	float d = dokuk(uv, yk);
	float sira = fract(uv.y / 0.1);
	float bl = floor(uv.x / 0.36 + floor(uv.y / 0.1) * 0.5);
	vec3 tugla = vec3(0.36, 0.12, 0.07) * (0.85 + 0.25 * h21(vec2(bl, floor(uv.y / 0.1))));
	vec3 harc = vec3(0.51, 0.45, 0.34);
	float tugm = smoothstep(0.08, 0.12, sira) * (1.0 - smoothstep(0.52, 0.56, sira));
	vec3 acik = mix(harc, tugla, tugm) * (0.9 + 0.1 * vn(uv * 3.0));
	float kenar = smoothstep(0.66, 0.72, fbm(uv * 0.32 + vec2(11.0, 4.0))) * (1.0 - d);
	c *= 1.0 - kenar * 0.18;
	c = mix(c, acik, d);
	// uzakta düz renge
	float fade = smoothstep(90.0, 220.0, length(VERTEX));
	c = mix(c, albedo * (0.95 + 0.05 * ton), fade);
	ALBEDO = c;
	ROUGHNESS = mix(0.93, 0.85, d);
	float kb = 1.0 - smoothstep(25.0, 60.0, length(VERTEX));
	if (kb > 0.001) {
		float e = 0.008;
		float h0 = yuk(uv, yk);
		float gu = (yuk(uv + vec2(e, 0.0), yk) - h0) / e;
		float gv = (yuk(uv + vec2(0.0, e), yk) - h0) / e;
		vec3 T;
		vec3 B;
		if (yatay) {
			T = vec3(1.0, 0.0, 0.0);
			B = vec3(0.0, 0.0, 1.0);
		} else {
			vec2 t2 = normalize(vec2(-n.z, n.x) + vec2(0.0001, 0.0));
			T = vec3(t2.x, 0.0, t2.y);
			B = vec3(0.0, 1.0, 0.0);
		}
		vec3 nw = normalize(n - (gu * T + gv * B) * kb);
		NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
		AO = mix(1.0, 0.6 + 0.4 * smoothstep(0.0, 0.02, h0), kb * d);
		AO_LIGHT_AFFECT = 0.5;
	}
	// gece projektörü (cami_tas ile aynı ton)
	float havuz = 0.75 + 0.25 * vn(vec2(uv.x * 0.08, 0.5));
	EMISSION = c * vec3(1.0, 0.82, 0.56) * gece * 0.3 * havuz;
}
