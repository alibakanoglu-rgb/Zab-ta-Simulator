shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
// v258 G-GRAFİK (g): Boğaz/Haliç suyu, ikinci kuşak (su_kalite3d.gd ENABLED; kapalıysa eski water.gdshader).
// water.gdshader'ın üstüne:
//  * 5 uzun dalga + 4 kısa "kırışık" dalga (kameraya uzaklıkla söner, uzakta titreme yapmaz)
//  * gökyüzü yansıması gerçek gök renklerinden (ust_renk/ufuk_renk, altın saatte turuncu), Schlick fresnel
//  * güneş yolunda pırıl pırıl yansıma (gunes_yon), gece ayın gümüş yolu (ay_yon)
//  * kıyıya doğru yürüyen köpük şeritleri + kıyıda kırık köpük, karo kenarı kırılsın diye örnekler titretilir
//  * kapalı sularda (Haliç gibi, geniş çevrede çok kara) yeşilimsi bulanık renk; dalga sırtında turkuaz ışık geçişi
//  * yağmurda damla halkaları ve beyaz köpüklü dalga sırtları
//  * gece kıyı ışıklarının titrek yansıması (eskisi gibi)

uniform float night = 0.0;
uniform float wet = 0.0;
uniform sampler2D land_tex : filter_nearest, repeat_disable;
uniform sampler2D kapali_tex : filter_linear, repeat_disable;   // v465: kara oranı, 48 m'ye bulanık (water3d.gd)
uniform float kapali_hazir = 0.0;
uniform vec3 deep = vec3(0.06, 0.20, 0.29);
uniform vec3 shallow = vec3(0.13, 0.36, 0.38);
uniform vec3 kapali_renk = vec3(0.12, 0.24, 0.20);
uniform vec3 ust_renk = vec3(0.3, 0.52, 0.82);
uniform vec3 ufuk_renk = vec3(0.72, 0.8, 0.88);
uniform vec3 gunes_yon = vec3(0.3, 0.6, 0.7);
uniform vec3 gunes_renk = vec3(1.0, 0.92, 0.82);
uniform vec3 ay_yon = vec3(0.0, 0.5, 0.8);
uniform float gun = 1.0;
uniform float kalite = 1.0;
// v311 vapur izi: x, z (m), ileri yön; iz_hiz 0..1 (iskelede 0), iz_boy gövde boyu (m)
uniform vec4 iz[8];
uniform float iz_hiz[8];
uniform float iz_boy[8];
uniform int iz_n = 0;
const float TILE = 6.0;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float rnd(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// v469: yumuşak değer gürültüsü (uzun dalgaların alanını büker)
float vn2(vec2 q) {
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rnd(i), rnd(i + vec2(1.0, 0.0)), f.x), mix(rnd(i + vec2(0.0, 1.0)), rnd(i + vec2(1.0, 1.0)), f.x), f.y);
}

float isw(vec2 tp) {
	vec2 sz = vec2(textureSize(land_tex, 0));
	if (tp.x < 0.0 || tp.y < 0.0 || tp.x >= sz.x || tp.y >= sz.y) {
		return 1.0;                        // harita dışı açık deniz
	}
	return texture(land_tex, (floor(tp) + 0.5) / sz).r < 0.002 ? 1.0 : 0.0;
}

// v463: karo kenarında yumuşak su oranı (4 komşu karonun çift doğrusal karışımı). Kapalı su hesabında
//  en yakın karo örneği 30 m'lik açık/koyu kareler (dama deseni) bırakıyordu.
float isw_b(vec2 tp) {
	vec2 b = floor(tp - 0.5);
	vec2 f = tp - 0.5 - b;
	float a = isw(b + vec2(0.5, 0.5));
	float c = isw(b + vec2(1.5, 0.5));
	float d = isw(b + vec2(0.5, 1.5));
	float e = isw(b + vec2(1.5, 1.5));
	return mix(mix(a, c, f.x), mix(d, e, f.x), f.y);
}

void fragment() {
	vec2 p = wpos.xz;
	float dist = length(wpos - CAMERA_POSITION_WORLD);
	float yakin = 1.0 - smoothstep(60.0, 220.0, dist);      // kısa dalgalar ve damlalar için
	// uzun dalgalar: (yön, dalga sayısı k, genlik, hız)
	vec2 g = vec2(0.0);
	float h = 0.0;
	vec2 dirs[5] = vec2[](vec2(0.8, 0.6), vec2(-0.5, 0.86), vec2(0.97, -0.24), vec2(-0.3, -0.95), vec2(0.2, 0.98));
	float ks[5] = float[](0.21, 0.37, 0.63, 1.1, 1.9);
	float amps[5] = float[](0.10, 0.06, 0.035, 0.02, 0.01);
	// v469: beş düzgün dalga havadan bakınca 20-30 m'lik dama deseni (girişim kafesi) yapıyordu; alan 70 m ölçekli
	//  gürültüyle bükülür, dalga cepheleri düzensizleşir
	vec2 pw = p + (vec2(vn2(p * 0.014), vn2(p * 0.014 + vec2(17.3, 5.1))) - 0.5) * 26.0
		+ (vec2(vn2(p * 0.05 + vec2(3.7, 9.2)), vn2(p * 0.05 + vec2(11.1, 2.9))) - 0.5) * 5.0;
	for (int i = 0; i < 5; i++) {
		float ph = dot(dirs[i], pw) * ks[i] + TIME * sqrt(9.8 * ks[i]);
		g += dirs[i] * ks[i] * amps[i] * cos(ph);
		h += amps[i] * sin(ph);
	}
	// kısa kırışıklar (rüzgâr): yalnız yakında
	if (kalite > 0.5 && yakin > 0.01) {
		vec2 dk[4] = vec2[](vec2(0.6, -0.8), vec2(-0.92, 0.39), vec2(0.28, 0.96), vec2(-0.7, -0.71));
		float kk[4] = float[](3.1, 4.7, 7.3, 11.0);
		float ka[4] = float[](0.006, 0.004, 0.0025, 0.0015);
		for (int i = 0; i < 4; i++) {
			float ph = dot(dk[i], p) * kk[i] + TIME * sqrt(9.8 * kk[i]) + float(i) * 1.7;
			g += dk[i] * kk[i] * ka[i] * cos(ph) * yakin * (1.0 + wet);
		}
	}
	// yağmur: damla halkaları (iki katman, 1.6 m hücre)
	float halka_parlak = 0.0;
	if (wet > 0.25 && kalite > 0.5 && yakin > 0.01) {
		for (int L = 0; L < 2; L++) {
			vec2 q = p / 1.6 + vec2(float(L) * 0.5);
			vec2 c = floor(q);
			float r0 = rnd(c + float(L) * 7.0);
			float f = fract(TIME * 0.8 + r0);
			vec2 mrk = c + vec2(0.2 + 0.6 * rnd(c + 3.1), 0.2 + 0.6 * rnd(c + 5.7));
			vec2 dv = q - mrk;
			float d = length(dv);
			float dalga = sin((d - f * 0.55) * 38.0) * smoothstep(0.12, 0.0, abs(d - f * 0.55)) * (1.0 - f);
			g += (d > 0.001 ? dv / d : vec2(0.0)) * dalga * 0.35 * wet * yakin;
			halka_parlak += max(dalga, 0.0) * (1.0 - f) * 0.5;
		}
	}
	// v311 vapur izi: kıçtan arkaya pervane köpüğü + baştan açılan Kelvin kolları (~19,5°)
	float iz_kopuk = 0.0;
	float iz_acik = 0.0;
	for (int i = 0; i < 8; i++) {
		if (i >= iz_n) {
			break;
		}
		float hz = iz_hiz[i];
		if (hz < 0.02) {
			continue;
		}
		vec2 fw = normalize(iz[i].zw);
		vec2 d = p - iz[i].xy;
		float geri = -dot(d, fw);
		float yan = dot(d, vec2(-fw.y, fw.x));
		float yarim = iz_boy[i] * 0.5;
		if (geri < -yarim - 4.0 || geri > 160.0 || abs(yan) > 70.0) {
			continue;
		}
		float kic = geri - yarim + 2.0;
		float uzun = 70.0 * hz + 8.0;
		float gen = 1.6 + max(kic, 0.0) * 0.07;
		float serit_k = exp(-(yan * yan) / (gen * gen)) * smoothstep(-2.0, 1.5, kic) * (1.0 - smoothstep(uzun * 0.3, uzun, kic));
		float kaynar = 0.55 + 0.45 * rnd(floor(p * 1.7 + vec2(TIME * 0.9, TIME * 0.6)));
		iz_kopuk = max(iz_kopuk, serit_k * kaynar * hz * 1.2);
		iz_acik = max(iz_acik, serit_k * hz);
		// Kelvin kolları: baştan geriye açılan iki ince sırt
		float bas = geri + yarim;
		if (bas > 0.0) {
			float kol = abs(abs(yan) - 0.354 * bas);
			float sirt = smoothstep(1.4, 0.0, kol) * (1.0 - smoothstep(15.0, 110.0 * hz + 15.0, bas)) * hz;
			float dalgacik = 0.5 + 0.5 * sin(bas * 1.3 - TIME * 3.2);
			iz_kopuk = max(iz_kopuk, sirt * dalgacik * 0.55);
			g += vec2(-fw.y, fw.x) * sign(yan) * sirt * dalgacik * 0.12;
			// baş dalgası: pruvanın iki yanında kabaran beyaz
			if (bas < 7.0) {
				iz_kopuk = max(iz_kopuk, smoothstep(5.0, 3.2, abs(yan)) * smoothstep(7.0, 0.0, bas) * hz * 0.8);
			}
		}
	}
	float ch = 1.0 + wet * 0.8;                     // yağmurda daha dalgalı
	vec3 n = normalize(vec3(-g.x * ch, 1.0, -g.y * ch));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	// kıyıya yakınlık: titretilmiş örnekler (karo köşeleri dalga dalga kırılsın)
	vec2 tp = p / TILE;
	vec2 tit = vec2(sin(p.y * 0.9 + TIME * 0.3), cos(p.x * 0.8 - TIME * 0.25)) * 0.18;
	float land = 0.0;
	for (int j = 0; j < 8; j++) {
		float a = float(j) * 0.785398;
		vec2 o = vec2(cos(a), sin(a));
		land += 1.0 - isw(tp + tit + o * 0.55);
		land += 1.0 - isw(tp + tit + o * 1.1);
	}
	land /= 16.0;
	// kapalı su: 5 karo yarıçapında kara oranı (Haliç, dar koylar)
	float kapali = 0.0;
	if (kapali_hazir > 0.5) {
		// v465: önceden bulanıklaştırılmış kara oranı: yumuşak geçiş, karo ızgarası lekesi yok (eski 6 örnekli halka
		//  havadan bakınca 30 m'lik açık/koyu kareler bırakıyordu)
		vec2 ksz = vec2(textureSize(land_tex, 0));
		kapali = smoothstep(0.22, 0.75, texture(kapali_tex, tp / ksz).r);
	} else if (kalite > 0.5) {
		for (int j = 0; j < 6; j++) {
			float a = float(j) * 1.0472 + 0.3;
			kapali += 1.0 - isw_b(tp + vec2(cos(a), sin(a)) * 5.0);   // v463 yumuşak
		}
		kapali = smoothstep(0.2, 0.8, kapali / 6.0);
	}
	vec3 su = mix(deep, kapali_renk, kapali * 0.7);
	vec3 col = mix(su, mix(shallow, kapali_renk * 1.25, kapali * 0.6), clamp(land * 2.2, 0.0, 1.0));
	col *= 0.95 + 0.25 * h;                         // v469: dalga yüksekliğinin renge etkisi yarıya (dama deseni)
	// dalga sırtında ışık geçişi (turkuaz)
	col += vec3(0.03, 0.10, 0.09) * clamp(h * 8.0, 0.0, 1.0) * gun;
	// köpük 1: kıyıya çok yakın yerde kırık kırık beyaz şerit
	float foam = smoothstep(0.32, 0.6, land) * smoothstep(0.35, 0.8, rnd(floor(p * 1.6 + vec2(TIME * 0.6, 0.0))) * 0.5 + 0.5 * sin(TIME * 1.7 + p.x * 0.9 + p.y * 0.7));
	// köpük 2: kıyıya doğru yürüyen ince şeritler (dalga çekilip gelir)
	float serit = sin(land * 22.0 - TIME * 1.4 + rnd(floor(p * 0.5)) * 1.5);
	float yuruyen = smoothstep(0.86, 0.98, serit) * smoothstep(0.08, 0.22, land) * (1.0 - smoothstep(0.45, 0.6, land));
	yuruyen *= 0.5 + 0.5 * rnd(floor(p * 2.3 + vec2(0.0, TIME * 0.4)));
	foam = max(foam, yuruyen * 0.8);
	// yağmurlu, rüzgârlı havada açıkta beyaz köpüklü dalga sırtları
	if (wet > 0.4) {
		float sirt = smoothstep(0.12, 0.2, h) * step(0.6, rnd(floor(p * 0.9 + vec2(TIME * 0.3, 0.0))));
		foam = max(foam, sirt * (wet - 0.4) * 1.2);
	}
	col += vec3(0.04, 0.11, 0.1) * iz_acik * gun;                 // v311 köpüklü suyun turkuaz açılması
	foam = max(foam, iz_kopuk);
	col = mix(col, vec3(0.84, 0.88, 0.88), clamp(foam, 0.0, 1.0) * 0.6);
	// gökyüzü yansıması (yansıyan bakış yönüne göre ufuk..tepe), Schlick fresnel
	vec3 vd = normalize(wpos - CAMERA_POSITION_WORLD);
	vec3 r = reflect(vd, n);
	float cosv = clamp(dot(-vd, n), 0.0, 1.0);
	float fres = 0.02 + 0.98 * pow(1.0 - cosv, 5.0);
	vec3 gok = mix(ufuk_renk, ust_renk, smoothstep(0.0, 0.6, r.y)) * (1.0 - wet * 0.35);
	col = mix(col, gok, clamp(fres * 1.6, 0.0, 0.85) * (1.0 - foam * 0.7));
	ALBEDO = col * (1.0 - night * 0.65);
	ROUGHNESS = 0.05 + wet * 0.2 + foam * 0.5;
	METALLIC = 0.0;
	SPECULAR = 0.65;
	vec3 em = vec3(halka_parlak * 0.05 * (1.0 - night * 0.5));
	// güneş yolu: dalga yüzlerinde pırıltı (gündüz, kısa mesafede daha sık)
	if (gun > 0.02) {
		vec3 gy = normalize(gunes_yon);
		float rs = max(dot(r, gy), 0.0);
		float yol = pow(rs, 80.0) * 0.35;
		float piril = pow(rs, 700.0) * step(0.55, rnd(floor(p * 3.0 + vec2(TIME * 2.0, TIME * 1.3)))) * 6.0;
		em += gunes_renk * (yol + piril * (0.3 + 0.7 * yakin)) * gun * (1.0 - wet * 0.8) * (1.0 - foam);
	}
	// gece: ayın suda gümüş yolu
	if (night > 0.3 && ay_yon.y > 0.02) {
		float ra = max(dot(r, normalize(ay_yon)), 0.0);
		float ayyol = pow(ra, 120.0) * 0.5 + pow(ra, 900.0) * step(0.5, rnd(floor(p * 2.5 + vec2(TIME * 1.5, 0.0)))) * 2.5;
		em += vec3(0.75, 0.8, 0.9) * ayyol * (night - 0.3) * (1.0 - wet);
	}
	// gece: kıyı ışıklarının dalga üstünde titreyen sarı yansıması
	if (night > 0.01) {
		float streak = smoothstep(0.08, 0.45, land) * step(0.82, rnd(floor(vec2(p.x * 0.7, p.y * 3.0 + sin(TIME + p.x) * 0.6))));
		em += vec3(1.0, 0.78, 0.45) * streak * night * (0.35 + 0.3 * sin(TIME * 3.0 + p.x));
	}
	EMISSION = em;
}
