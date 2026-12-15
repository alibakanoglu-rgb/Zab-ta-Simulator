shader_type spatial;
// v370 cami taş malzemesi (world3d/cami_malzeme.gd). Dünya koordinatında kesme taş sıraları: 52 cm sıra,
// şaşırtmalı 1.15 m blok, blok başına ton, koyu derz, yağmur izi ve kir. desen 1: Bizans almaşık tuğla
// (tuğla sıraları + taş hatıl, kalın açık harç); desen 2: sıva (blok yok, lekeli). 90-220 m arasında düz renge söner.
// v435 desen 3: Osmanlı köşk duvarı kireç badanası (blok yok; kat kat badana tonu, yatay fırça izi, dipte sıçrama ve
// yeşilimsi nem, yağmur izi, yer yer kavlamış badananın altından kirli sıva).
// v474 desen 4: alaturka kiremit çatı. uv eğim yönüne hizalı (x: oluk boyunca yan yana, y: aşağı); 20 cm'lik oluk-kapak
// sırası, 33 cm'de bir bindirme gölgesi, kiremit başına ton, oluk diplerinde kir, alt sıralarda yer yer yosun.
// v377: yakında derz/yüz kabartması (normal + AO). gece > 0: projektör aydınlatması (sıcak beyaz, aşağıdan yukarı hafif azalan).
uniform vec3 albedo : source_color = vec3(0.84, 0.8, 0.72);
uniform float desen = 0.0;
uniform float gece = 0.0;
uniform float taban = 0.0;     // v435 desen 3 (kireç badana): zemin kotu, dip nemi buradan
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

// v377: kabartma yüksekliği (metre): derz 1.5 cm (tuğlada 1 cm) içeride, taş yüzü kenarda hafif yuvarlanır
// (yastık), yüzeyde 2-3 mm keski/aşınma pürüzü. Sıvada yalnız pürüz.
float yuk(vec2 uv, float tug, float siva) {
	if (desen > 3.5) {
		float ok = 0.5 + 0.5 * cos(uv.x / 0.2 * 3.14159);
		float bind = fract(uv.y / 0.33);
		return ok * 0.025 + (1.0 - bind) * 0.006 + vn(uv * 14.0) * 0.0015;
	}
	float ch = mix(0.52, 0.3, tug);
	float bl = mix(1.15, 0.62, tug);
	float row = floor(uv.y / ch);
	float off = fract(row * 0.5) * bl + h21(vec2(row, 3.1)) * 0.3;
	float u = uv.x + off;
	vec2 f = vec2(fract(u / bl) * bl, fract(uv.y / ch) * ch);
	float dz = mix(0.02, 0.045, tug);
	float jm = min(min(f.x, bl - f.x), min(f.y, ch - f.y));
	float yuz = smoothstep(dz * 0.5, dz * 2.2, jm);
	float puruz = vn(uv * 9.0) * 0.6 + vn(uv * 23.0) * 0.4;
	float bh = h21(vec2(floor(u / bl), row));
	return (1.0 - siva) * (yuz * mix(0.015, 0.01, tug) + bh * 0.002) + puruz * mix(0.0025, 0.0015, siva);
}

void fragment() {
	vec3 n = normalize(wn);
	vec2 uv;
	if (abs(n.y) > 0.7) {
		uv = wp.xz;
	} else {
		vec2 t = normalize(vec2(-n.z, n.x) + vec2(0.0001, 0.0));
		uv = vec2(dot(wp.xz, t), wp.y);
	}
	vec2 egim = n.xz;
	bool kir = desen > 3.5;
	if (kir) {
		egim = length(egim) < 0.05 ? vec2(0.0, 1.0) : normalize(egim);
		uv = vec2(dot(wp.xz, vec2(-egim.y, egim.x)), dot(wp.xz, egim));
	}
	float tug = step(0.5, desen) * (1.0 - step(1.5, desen));
	float siva = step(1.5, desen);
	float ch = mix(0.52, 0.3, tug);
	float bl = mix(1.15, 0.62, tug);
	float row = floor(uv.y / ch);
	float off = fract(row * 0.5) * bl + h21(vec2(row, 3.1)) * 0.3;
	float u = uv.x + off;
	float ci = floor(u / bl);
	vec2 f = vec2(fract(u / bl) * bl, fract(uv.y / ch) * ch);
	float dz = mix(0.02, 0.045, tug);
	float jm = min(min(f.x, bl - f.x), min(f.y, ch - f.y));
	float joint = (1.0 - smoothstep(dz * 0.5, dz, jm)) * (1.0 - siva);
	float bh = h21(vec2(ci, row));
	vec3 c = albedo * (0.93 + 0.12 * bh * (1.0 - siva));
	float hatil = tug * step(mod(row, 8.0), 1.5);
	c = mix(c, vec3(0.8, 0.76, 0.68), hatil * 0.85);
	float st = vn(vec2(uv.x * 0.7, wp.y * 0.06));
	float dirt = vn(uv * 0.35);
	c *= 0.9 + 0.12 * st;
	c *= 0.94 + 0.08 * dirt;
	c *= 1.0 - siva * 0.1 * vn(uv * 1.3);
	vec3 harc = mix(albedo * 0.62, vec3(0.8, 0.76, 0.68), tug);
	c = mix(c, harc, joint);
	if (kir) {
		float ki = floor(uv.x / 0.2);
		float kr = floor(uv.y / 0.33);
		float ok = 0.5 + 0.5 * cos(uv.x / 0.2 * 3.14159);       // 1: kapak sırtı, 0: oluk dibi
		float th = h21(vec2(ki, kr));
		vec3 k = albedo * (0.86 + 0.24 * th) * vec3(1.0, 0.97 + 0.06 * h21(vec2(kr, ki)), 0.95);
		k *= 0.78 + 0.22 * ok;                                    // oluk dibi koyu
		k = mix(k, k * vec3(0.55, 0.5, 0.45), (1.0 - smoothstep(0.0, 0.05, fract(uv.y / 0.33))) * 0.7);   // bindirme gölgesi
		float kirr = (1.0 - ok) * vn(vec2(uv.x * 0.5, uv.y * 0.15));
		k = mix(k, vec3(0.28, 0.25, 0.22), kirr * 0.35);
		float yosun = smoothstep(0.66, 0.8, vn(uv * 0.9 + vec2(3.0, 7.0))) * (1.0 - ok * 0.6);
		k = mix(k, vec3(0.3, 0.34, 0.2), yosun * 0.45);
		c = k;
	} else if (desen > 2.5) {
		float yk = wp.y - taban;
		vec3 b = albedo * (0.95 + 0.07 * vn(uv * 0.12 + vec2(4.0, 1.0)));
		b *= 0.985 + 0.03 * vn(vec2(uv.x * 0.9, uv.y * 7.0));
		float dip = 1.0 - smoothstep(0.1, 1.6 + 0.5 * vn(vec2(uv.x * 0.6, 2.0)), yk);
		b = mix(b, b * vec3(0.76, 0.79, 0.72), dip * 0.6);
		float iz = smoothstep(0.6, 0.9, vn(vec2(uv.x * 1.4, wp.y * 0.05))) * (0.5 + 0.5 * vn(vec2(uv.x * 5.0, wp.y * 0.3)));
		b = mix(b, b * vec3(0.8, 0.8, 0.78), iz * 0.4);
		float kav = smoothstep(0.78, 0.82, vn(uv * 0.5 + vec2(9.0, 3.0)) * 0.7 + vn(uv * 2.1) * 0.3);
		b = mix(b, albedo * vec3(0.8, 0.76, 0.68), kav * 0.75);
		c = b;
	}
	float fade = smoothstep(90.0, 220.0, length(VERTEX));
	c = mix(c, albedo * (0.96 + 0.06 * dirt), fade);
	ALBEDO = c;
	ROUGHNESS = 0.88 - 0.08 * bh;
	// v377 kabartma: yükseklik alanının sonlu farkıyla dünya normali eğilir; 60 m ötede söner
	float kb = 1.0 - smoothstep(25.0, 60.0, length(VERTEX));
	if (kb > 0.001) {
		float e = 0.006;
		float h0 = yuk(uv, tug, siva);
		float gu = (yuk(uv + vec2(e, 0.0), tug, siva) - h0) / e;
		float gv = (yuk(uv + vec2(0.0, e), tug, siva) - h0) / e;
		vec3 T;
		vec3 B;
		if (kir) {
			T = vec3(-egim.y, 0.0, egim.x);
			B = vec3(egim.x, 0.0, egim.y);
		} else if (abs(n.y) > 0.7) {
			T = vec3(1.0, 0.0, 0.0);
			B = vec3(0.0, 0.0, 1.0);
		} else {
			vec2 t2 = normalize(vec2(-n.z, n.x) + vec2(0.0001, 0.0));
			T = vec3(t2.x, 0.0, t2.y);
			B = vec3(0.0, 1.0, 0.0);
		}
		vec3 nw = normalize(n - (gu * T + gv * B) * kb);
		NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
		AO = mix(1.0, 0.55 + 0.45 * smoothstep(0.0, 0.012, h0), kb * (1.0 - siva));   // derz içi gölgeli
		AO_LIGHT_AFFECT = 0.6;
	}
	float havuz = 0.75 + 0.25 * vn(vec2(uv.x * 0.08, 0.5));
	EMISSION = c * vec3(1.0, 0.82, 0.56) * gece * 0.3 * havuz;
}
