shader_type sky;
// v184 D-GRAFİK (b): bulutlu gökyüzü — gradyan (world3d ProceduralSky renklerinden), güneş halesi + disk,
// hareketli fbm bulutlar (yağmurda kapalı ve gri), gece yıldızlar (kırpışır), evreli ay, ufukta şehir ışığı parlaması.
// Değerleri world3d/gokyuzu3d.gd yazar. Yansıma/ortam küp haritası geçişinde yıldız hesaplanmaz (AT_CUBEMAP_PASS).

uniform vec3 ust_renk : source_color = vec3(0.3, 0.52, 0.82);
uniform vec3 ufuk_renk : source_color = vec3(0.72, 0.8, 0.88);
uniform vec3 yer_renk : source_color = vec3(0.2, 0.17, 0.13);
uniform float gece = 0.0;
uniform float yagmur = 0.0;
uniform float kapsama = 0.4;
uniform float zaman = 0.0;
uniform float kirp = 0.0;
uniform vec3 ay_yon = vec3(0.0, 0.5, 0.8);
uniform float ay_evre = 0.5;
uniform float bulut_on = 1.0;

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float gurultu(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), u.x), mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * gurultu(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 d = EYEDIR;
	float y = d.y;
	float gunduz = 1.0 - gece;
	vec3 col = mix(ufuk_renk, ust_renk, pow(clamp(y, 0.0, 1.0), 0.45));
	if (y < 0.0) {
		col = mix(ufuk_renk, yer_renk, clamp(-y * 3.0, 0.0, 1.0));
	}
	vec3 gunes_yon = vec3(0.0, 1.0, 0.0);
	vec3 gunes_renk = vec3(0.0);
	if (LIGHT0_ENABLED) {
		gunes_yon = LIGHT0_DIRECTION;
		gunes_renk = LIGHT0_COLOR * LIGHT0_ENERGY;
		float sd = max(dot(d, gunes_yon), 0.0);
		float acik = gunduz * (1.0 - yagmur * 0.85);
		col += gunes_renk * (pow(sd, 6.0) * 0.18 + pow(sd, 48.0) * 0.45) * acik;
		col += vec3(1.0, 0.95, 0.85) * smoothstep(0.99955, 0.9998, sd) * 5.0 * acik;
	}
	// yıldızlar
	if (!AT_CUBEMAP_PASS && gece > 0.05 && y > 0.0) {
		vec3 sp = d * 260.0;
		vec3 hucre = floor(sp);
		float h = fract(sin(dot(hucre, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
		float yildiz = step(0.982, h) * (1.0 - smoothstep(0.0, 0.22, length(fract(sp) - 0.5)));
		float parla = 0.55 + 0.45 * sin(kirp * (1.5 + h * 3.0) + h * 60.0);
		col += vec3(0.9, 0.92, 1.0) * yildiz * parla * gece * gece * smoothstep(0.02, 0.3, y) * (1.0 - yagmur) * (0.6 + h * 0.8);
	}
	// ay (evreli disk + hale)
	vec3 ay = normalize(ay_yon);
	float md = dot(d, ay);
	if (gece > 0.02 && md > 0.99) {
		vec3 sag = normalize(cross(ay, vec3(0.0, 1.0, 0.0)) + vec3(0.0001));
		vec3 ust = cross(sag, ay);
		vec2 l = vec2(dot(d, sag), dot(d, ust)) / 0.026;
		float disk = (1.0 - smoothstep(0.94, 1.0, length(l)));
		float ofs = 2.2 * (1.0 - 2.0 * abs(ay_evre - 0.5)) * (ay_evre < 0.5 ? 1.0 : -1.0);
		float golge = smoothstep(0.94, 1.0, length(l - vec2(ofs, 0.0)));
		float leke = 0.88 + 0.12 * gurultu(l * 3.0 + 7.0);
		col += vec3(0.96, 0.94, 0.86) * disk * (golge * 1.5 * leke + 0.05) * gece * (1.0 - yagmur * 0.9);
	}
	col += vec3(0.55, 0.6, 0.75) * pow(max(md, 0.0), 300.0) * 0.18 * gece * (1.0 - yagmur);
	// bulutlar (düzlem izdüşümü, rüzgârla kayar)
	if (bulut_on > 0.5 && y > 0.0) {
		vec2 uv = d.xz / (y + 0.12) * 0.55 + vec2(zaman * 0.012, zaman * 0.004);
		float n = fbm(uv);
		float n2 = fbm(uv * 2.7 + vec2(3.1, 1.3));
		float c = smoothstep(1.0 - kapsama - 0.12, 1.0 - kapsama + 0.28, n * 0.8 + n2 * 0.25);
		c *= smoothstep(0.0, 0.14, y);
		vec3 bc_gun = mix(vec3(1.0, 1.0, 1.0), ufuk_renk * 1.15, 0.3);
		vec3 bc_gece = ufuk_renk * 0.55 + vec3(0.07, 0.045, 0.025);
		vec3 bc = mix(bc_gun, bc_gece, gece);
		float sd2 = max(dot(d, gunes_yon), 0.0);
		bc += gunes_renk * pow(sd2, 5.0) * 0.6 * gunduz * (1.0 - c * 0.5);
		bc *= 1.0 - smoothstep(0.5, 0.95, n) * (0.3 + yagmur * 0.35);
		bc = mix(bc, vec3(dot(bc, vec3(0.333))), yagmur * 0.6);
		bc *= 1.0 - 0.42 * yagmur;
		col = mix(col, bc, c * (0.8 + 0.2 * yagmur));
	}
	// ufukta şehir ışığı (gece turuncu parlama)
	col += vec3(0.32, 0.18, 0.07) * gece * exp(-abs(y) * 10.0) * 0.4;
	COLOR = col;
}
