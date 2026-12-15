shader_type spatial;
render_mode cull_disabled;   // v188: specular açık ama SPECULAR varsayılan 0 (eski görünüm); ıslak zemin ve cam parlar (islak3d.gd)
// Şehir binaları ve zemin: renk köşe renginden gelir. COLOR.a < 0.75 olan yüzler bina duvarıdır:
// duvarlarda dünya konumuna göre pencere ızgarası çizilir, gece bazı pencereler yanar.

uniform float night = 0.0;
uniform float wet = 0.0;                 // yağmur: 0 kuru, 1 sırılsıklam (rain_look3d.gd)
uniform vec4 kuru_alan = vec4(0.0);      // v407: x0,z0,x1,z1 (m) üstü örtülü alan: zemin ıslanmaz (Kapalıçarşı tonozu, kapalicarsi_dis3d.gd)
uniform float doku = 0.0;                // v33 H3: 1 ise sıva/taş/asfalt/grafiti dokuları (doku3d.gd)
uniform sampler2D siva_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tas_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asfalt_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grafiti_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;   // v462 anizotropik (ultra3d.gd)
uniform sampler2D arazi_tex : filter_linear, repeat_disable;   // v56 H6b tepe yükseklikleri (terrain3d.gd)
uniform float arazi_on = 0.0;
uniform vec2 arazi_boyut = vec2(1.0, 1.0);
uniform float saat = -1.0;               // v192: 0-24 ise pencere ışıkları saate göre yanar/söner (pencere3d.gd); -1 eski sabit desen
uniform float islak_parlak = 0.0;        // v188 D-GRAFİK(a): 1 ise ıslak zemin/birikinti/cam yansır, birikintide damla halkası (islak3d.gd)
uniform float rustik = 1.0;              // v355: kesme taş zemin katı rustik bosaj (kesme_tas3d.gd RUSTIK)
uniform float kesme_tas = 0.0;           // v345 D-GRAFİK(c): >0 ise kesme taş binalarda (köşe alfası 0.265-0.30) blok + derz (kesme_tas3d.gd)
uniform float kabartma = 0.0;            // v218 D-GRAFİK(c): >0 ise cephe kabartması (pervaz, silme, derz, kepenk oluğu) normalle (kabartma3d.gd)
uniform float salinim = 0.0;             // v195: >0 ise çamaşırlar rüzgârda sallanır (UV2.y < -0.5 işaretli köşeler; salinim3d.gd)
uniform float kepenk = 0.0;              // v32: 1 ise gece dükkânların çoğu kepenk indirir (facade_life3d.gd)
uniform float agac_ruzgar = 0.0;         // v238/v242: park + refüj ağaç taçları (UV2.y < -2.5 işaretli) rüzgârda salınır (agac_ruzgar3d.gd)
uniform vec2 agac_yon = vec2(0.8, 0.6);
uniform vec3 agac_ton = vec3(0.4, 0.7, 0.25);
uniform float agac_ton_k = 0.0;
uniform float agac_seyrek = 0.0;
uniform vec2 kesinti_c = vec2(0.0, 0.0);   // v245: elektrik kesintisi merkezi (elektrik_kesinti3d.gd)
uniform float kesinti_r = 0.0;
uniform float derin_pencere = 1.0;        // v480: 1 ise pencere girintisi + oda içi + doğrama + yansıyan cam (derin_pencere3d.gd)            // v245: >0 ise bu yarıçapta pencere/vitrin/lamba söner, birkaç pencerede mum kalır
varying float agac_m;
varying vec3 wpos;
varying vec3 wnrm;
varying float arazi_y;

// v383: birikinti deseni (gerçekçi): iki katlı değer gürültüsü; seyrek (~%8), farklı boyda, düzensiz kenarlı.
// Eski sin x sin deseni her 7.5 m'de bir aynı ovali tekrarlıyordu (kullanıcı ekran görüntüsü 10.12).
float pud_h(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float pud_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(pud_h(i), pud_h(i + vec2(1.0, 0.0)), f.x), mix(pud_h(i + vec2(0.0, 1.0)), pud_h(i + vec2(1.0, 1.0)), f.x), f.y);
}
float birikinti(vec2 xz) {
	float n = pud_vn(xz * 0.11) * 0.6 + pud_vn(xz * 0.37 + vec2(17.3, 5.1)) * 0.28 + pud_vn(xz * 1.3 + vec2(3.7, 9.2)) * 0.12;
	return smoothstep(0.66, 0.74, n);
}

float rnd(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// v99 yıpranma (yipranma3d.gd): yumuşak değer gürültüsü
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rnd(i), rnd(i + vec2(1.0, 0.0)), f.x), mix(rnd(i + vec2(0.0, 1.0)), rnd(i + vec2(1.0, 1.0)), f.x), f.y);
}

// v465: 3B değer gürültüsü (ağaç taçları: yaprak kümeleri, kışın organik seyrelme)
float vn3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n = dot(i, vec3(1.0, 57.0, 113.0));
	vec4 a = fract(sin(vec4(n, n + 1.0, n + 57.0, n + 58.0)) * 43758.5453);
	vec4 b = fract(sin(vec4(n + 113.0, n + 114.0, n + 170.0, n + 171.0)) * 43758.5453);
	vec4 m = mix(a, b, f.z);
	vec2 my = mix(m.xz, m.yw, f.x);
	return mix(my.x, my.y, f.y);
}

// v99 Tarlabaşı: dökülmüş sıvanın altından tuğla, kırık kenar gölgesi, su izi, dipte kir.
vec3 worn_wall(vec3 c, float along, float y) {
	vec2 q = vec2(along, y);
	float nz = vn(q * 0.55) * 0.65 + vn(q * 1.9 + vec2(7.3, 1.1)) * 0.35;
	if (nz > 0.64) {
		float row = floor(y / 0.2);
		float off = mod(row, 2.0) * 0.15;
		c = vec3(0.56, 0.29, 0.21) * (0.82 + 0.3 * rnd(vec2(floor((along + off) / 0.3), row)));
		if (fract(y / 0.2) < 0.13 || fract((along + off) / 0.3) < 0.07) {
			c = vec3(0.52, 0.49, 0.45);
		}
	} else if (nz > 0.6) {
		c *= 0.74;                                   // kopmuş sıva kenarı
	} else {
		c *= 0.9 + 0.12 * vn(q * 4.0);               // lekeli sıva
	}
	float col = rnd(vec2(floor(along / 0.55), 2.3));
	if (col > 0.68) {
		c *= 1.0 - 0.2 * smoothstep(0.0, 1.0, fract(-y / 3.2)) * (col - 0.68) * 3.0;   // yukarıdan inen su izi
	}
	return c * mix(0.8, 1.0, smoothstep(0.0, 2.2, y));
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	// v56: köşe, karo merkezlerinden çift doğrusal süzülen tepe yüksekliği kadar kalkar.
	// wpos düz zemine göre kalır: pencere katları ve dükkân bandı yokuşta da sokak seviyesinden sayılır.
	arazi_y = 0.0;
	if (arazi_on > 0.5) {
		// v60 H6c: bina köşeleri (UV2.y = 1) parsel başına sabit tabanla kalkar (kaide3d.gd): kat sıraları yatay
		// v195: salınan çamaşır (UV2.y < -0.5) da tabanı taşır; UV2.x < -9000 ise tabansız (tepe dokusu)
		bool tabanli = UV2.y > 0.5 || (UV2.y < -0.5 && UV2.x > -9000.0);
		arazi_y = tabanli ? UV2.x : textureLod(arazi_tex, wpos.xz / arazi_boyut, 0.0).r;
		VERTEX.y += arazi_y;
	}
	// v242: ağaç tacı (UV2.y < -2.5): rüzgâr yönünde salınım + yaprak titremesi (agac_ruzgar.gdshader ile aynı)
	agac_m = UV2.y < -2.5 ? 1.0 : 0.0;
	if (agac_m > 0.5 && agac_ruzgar > 0.0) {
		float aph = wpos.x * 0.29 + wpos.z * 0.23;
		float asw = sin(TIME * 1.25 + aph) * 0.6 + sin(TIME * 2.7 + aph * 1.7) * 0.25;
		vec2 ad = agac_yon * (asw * 0.11 + 0.06) * agac_ruzgar;
		float afl = sin(TIME * 6.3 + wpos.x * 3.1 + wpos.y * 2.3 + wpos.z * 2.7) * 0.022 * (0.4 + agac_ruzgar);
		VERTEX.xz += ad + vec2(afl, -afl * 0.7);
	}
	// v195: çamaşır salınımı — ağırlık = −UV2.y − 1: 0 (ipte, sabit) .. 1 (alt uç); yüzey normali yönünde dalgalanır
	if (salinim > 0.0 && UV2.y < -0.5 && UV2.y > -2.5) {
		float sw = clamp(-UV2.y - 1.0, 0.0, 1.0);
		float ph = TIME * (1.7 + salinim * 1.3) + wpos.x * 0.83 + wpos.z * 1.21;
		float dalga = sin(ph) * 0.7 + sin(ph * 2.3 + 1.7) * 0.3;
		VERTEX += NORMAL * dalga * 0.11 * salinim * sw;
		VERTEX.y += (abs(dalga) * 0.04 * salinim) * sw;
	}
}

// pencere maskesi: 0 dışarı, 1 pervaz, 2 cam. b = (x0, x1, y0, y1) birim hücre içinde
float win(float fx, float fy, vec4 b, float fr) {
	if (fx < b.x - fr || fx > b.y + fr || fy < b.z - fr || fy > b.w + fr) {
		return 0.0;
	}
	if (fx < b.x || fx > b.y || fy < b.z || fy > b.w) {
		return 1.0;
	}
	return 2.0;
}

// v480 derin pencere: görüş ışını cephe girintisine (r m) iner; açıklığın dışına çıkarsa pervaz yüzüne çarpar
// (tur 1 yan, 2 lento, 3 denizlik), içindeyse cam düzleminde doğramaya (tur 4) ya da camdan geçip odaya (tur 0).
// Oda: iç mekân haritalama — ışın arka duvar, yan duvar, tavan ya da döşemeden hangisine önce çarpıyorsa o.
// d: görüş yönü (dünya), N duvar normali (dışa), T cephe boyu ekseni; (u, y) cephe noktası; pk pencere açıklığı
// (x0, x1, y0, y1) m; oda (u0, u1, v0, v1) m; r girinti; t oda tohumu. tur -1: ışın çok yatık (eski düz cam).
vec3 derin_cam(vec3 d, vec3 N, vec3 T, float u, float y, vec4 pk, vec4 oda, float r, float t, vec3 dograma, out int tur, out vec2 gp) {
	tur = -1;
	gp = vec2(u, y);
	float dn = -dot(d, N);
	if (dn < 0.04) {
		return vec3(0.0);
	}
	float du = dot(d, T);
	float dv = d.y;
	float ug = u + du / dn * r;
	float vg = y + dv / dn * r;
	gp = vec2(ug, vg);
	if (ug < pk.x || ug > pk.y) {
		tur = 1;
		return vec3(0.0);
	}
	if (vg > pk.w) {
		tur = 2;
		return vec3(0.0);
	}
	if (vg < pk.z) {
		tur = 3;
		return vec3(0.0);
	}
	float fw = 0.055;
	float mx = (pk.x + pk.y) * 0.5;
	bool kasa = ug < pk.x + fw || ug > pk.y - fw || vg < pk.z + fw || vg > pk.w - fw;
	bool kayit = (pk.y - pk.x > 0.95 && abs(ug - mx) < 0.032) || (t > 0.6 && abs(vg - mix(pk.z, pk.w, 0.74)) < 0.028);
	if (kasa || kayit) {
		tur = 4;
		return dograma * (kasa && vg > pk.w - fw ? 0.8 : 1.0);
	}
	tur = 0;
	float D = 3.4 + 1.2 * t;
	float sb = D / dn;
	float su = abs(du) < 1.0e-4 ? 1.0e4 : (du > 0.0 ? (oda.y - ug) / du : (oda.x - ug) / du);
	float sv = abs(dv) < 1.0e-4 ? 1.0e4 : (dv > 0.0 ? (oda.w - vg) / dv : (oda.z - vg) / dv);
	float sh = min(sb, min(su, sv));
	vec2 hp = vec2(ug + du * sh, vg + dv * sh);
	float derinlik = dn * sh;
	vec3 ic = mix(vec3(0.80, 0.76, 0.68), vec3(0.68, 0.74, 0.76), step(0.55, t));
	if (t > 0.86) {
		ic = vec3(0.78, 0.68, 0.58);
	}
	vec3 col;
	if (sh == sb) {
		col = ic * 0.86;
		float hx = (hp.x - oda.x) / max(oda.y - oda.x, 0.1);
		float hy = hp.y - oda.z;
		if (t < 0.45 && hy < 0.85 && hx > 0.15 && hx < 0.85) {
			col = mix(vec3(0.30, 0.24, 0.20), vec3(0.42, 0.40, 0.44), step(0.22, t));   // kanepe / dolap
		} else if (t > 0.5 && hy > 1.2 && hy < 1.9 && abs(hx - 0.5) < 0.18) {
			col = vec3(0.30, 0.34, 0.40);                                                 // tablo
		}
	} else if (sh == su) {
		col = ic * 0.72;
		if (t > 0.7 && hp.y - oda.z < 2.0) {
			col = vec3(0.36, 0.27, 0.19);                                                 // gardırop
		}
	} else if (dv > 0.0) {
		col = vec3(0.86, 0.85, 0.82);                                                     // tavan
	} else {
		col = t > 0.5 ? vec3(0.40, 0.29, 0.19) : vec3(0.56, 0.54, 0.50);                  // parke / karo
	}
	return col * mix(1.0, 0.5, clamp(derinlik / D, 0.0, 1.0));
}

// v482 vitrin içi (iç mekân haritalama): camın ardında 6 m'lik dükkân. Işın arka duvar, yan duvar, tavan ya da döşemeye
// çarpar; dükkân türüne göre raflı market (renkli paketler), giyim (askılı kıyafet), kafe (ahşap lambri, masa).
// d görüş yönü, N duvar normali, T cephe ekseni, (u, y) cam noktası, oda (u0, u1, taban, tavan), t dükkân tohumu.
// isik = 1: tavan lambası paneli (gündüz de yanar). Dönüş rgb < 0: ışın çok yatık.
vec3 vitrin_ic(vec3 d, vec3 N, vec3 T, float u, float y, vec4 oda, float t, out float isik) {
	isik = 0.0;
	float dn = -dot(d, N);
	if (dn < 0.04) {
		return vec3(-1.0);
	}
	float du = dot(d, T);
	float dv = d.y;
	float D = 4.5 + 2.5 * t;
	float sb = D / dn;
	float su = abs(du) < 1.0e-4 ? 1.0e4 : (du > 0.0 ? (oda.y - u) / du : (oda.x - u) / du);
	float sv = abs(dv) < 1.0e-4 ? 1.0e4 : (dv > 0.0 ? (oda.w - y) / dv : (oda.z - y) / dv);
	float sh = min(sb, min(su, sv));
	vec2 hp = vec2(u + du * sh, y + dv * sh);
	float dz = dn * sh;
	float hy = hp.y - oda.z;
	vec3 col;
	if (sh == sv && dv > 0.0) {
		col = vec3(0.86, 0.86, 0.84);                                                   // asma tavan
		if (fract(dz / 1.6) < 0.32 && abs(fract(hp.x / 1.5) - 0.5) < 0.22) {
			col = vec3(1.0, 0.98, 0.94);
			isik = 1.0;                                                                 // lamba paneli
		}
	} else if (sh == sv) {
		float kr = step(0.5, fract((floor(hp.x / 0.6) + floor(dz / 0.6)) * 0.5));
		col = t > 0.5 && t < 0.72 ? mix(vec3(0.42, 0.30, 0.2), vec3(0.36, 0.25, 0.17), kr) : mix(vec3(0.66, 0.64, 0.6), vec3(0.56, 0.55, 0.52), kr);
	} else {
		float al = sh == sb ? hp.x : dz;
		col = vec3(0.86, 0.85, 0.81);
		if (t < 0.5) {
			if (t < 0.25 && hy > 0.2 && hy < 2.2) {
				// market rafları: 45 cm raf, rengârenk paketler
				float rf = fract(hy / 0.45);
				if (rf < 0.09) {
					col = vec3(0.6, 0.6, 0.62);
				} else {
					float pr = rnd(vec2(floor(al / 0.2), floor(hy / 0.45) + t * 53.0));
					col = pr < 0.33 ? vec3(0.78, 0.22, 0.18) : (pr < 0.6 ? vec3(0.18, 0.42, 0.72) : (pr < 0.8 ? vec3(0.92, 0.78, 0.2) : vec3(0.9, 0.9, 0.86)));
					col *= rf > 0.85 ? 0.6 : (0.8 + 0.2 * step(0.25, fract(al / 0.2)));
				}
			} else if (t >= 0.25 && hy > 0.7 && hy < 1.75) {
				// giyim: askıda kıyafetler
				float pr2 = rnd(vec2(floor(al / 0.09), t * 17.0));
				col = mix(vec3(0.2, 0.22, 0.3), vec3(0.75, 0.62, 0.5), pr2) * (hy > 1.7 ? 0.5 : 1.0);
			}
		} else if (t < 0.72) {
			col = hy < 1.1 ? vec3(0.40, 0.28, 0.18) : vec3(0.82, 0.72, 0.58);         // kafe: ahşap lambri, sıcak duvar
		} else if (hy > 0.3 && hy < 2.0 && fract(hy / 0.5) < 0.08) {
			col = vec3(0.7, 0.72, 0.74);                                                // beyaz raf (eczane, elektronik)
		}
		if (sh == sb && hy < 1.0 && abs(hp.x - (oda.x + oda.y) * 0.5) < 1.2) {
			col = t > 0.5 && t < 0.72 ? vec3(0.30, 0.20, 0.13) : vec3(0.32, 0.33, 0.36);   // tezgâh
		}
	}
	return col * mix(1.0, 0.72, clamp(dz / D, 0.0, 1.0));
}

void fragment() {
	float agac_isik = 0.0;                                     // v465: tacın ışık geçirgenliği (BACKLIGHT)
	vec3 c = COLOR.rgb;
	float a = COLOR.a;
	float em = 0.0;
	vec3 emc = vec3(1.0, 0.82, 0.48);
	float rough = 0.92;
	float along = abs(wnrm.x) > 0.5 ? wpos.z : wpos.x;
	bool vert = abs(wnrm.y) < 0.5;
	// köşe alfası = yüzey türü (buildings3d.gd): 0 apartman, 1 eski ev, 2 taş apartman, 3 tuğla,
	// 4 cam plaza, 5 sağır kalkan duvarı, 6 demir korkuluk, 7 kiremit, 8 sokak lambası, 9 düz, 10 arnavut kaldırımı, 11 istinat kaidesi (v60)
	int kind = 9;
	if (a < 0.10) { kind = 4; }
	else if (a < 0.20) { kind = 1; }
	else if (a < 0.30) { kind = 2; }
	else if (a < 0.42) { kind = 3; }
	else if (a < 0.55) { kind = 0; }
	else if (a < 0.65) { kind = 5; }
	else if (a < 0.75) { kind = 6; }
	else if (a < 0.85) { kind = 7; }
	else if (a < 0.95) { kind = 8; }
	else if (a < 0.975) { kind = 10; }
	else if (a < 0.985) { kind = 11; }
	else if (a < 0.989) { kind = 12; }     // v296 kaldırım: beton karo (kaldirim_zemin3d.gd)
	else if (a < 0.992) { kind = 13; }     // v296 kilit parke
	else if (a < 0.995) { kind = 14; }     // v296 büyük taş plaka
	bool wall = kind <= 5 && vert;
	bool worn = wall && ((kind == 2 && a < 0.235) || (kind == 0 && a < 0.47));   // v99 yıpranmış cephe
	bool wood = wall && kind == 1 && a < 0.135;                                       // v102 Üsküdar ahşap kaplama (ahsap_ev3d.gd)
	bool kesme = wall && kind == 2 && a > 0.265 && kesme_tas > 0.0;                // v345 kesme taş cephe (kesme_tas3d.gd)
	bool moda = wall && kind == 0 && a > 0.515;                                      // v100 Moda apartmanı (moda3d.gd)
	if (kind == 6) {
		// korkuluk: COLOR.r demir tonu, COLOR.b = üst kenar (mod 4 m) / 4; aralar delinir
		float dt = mod(COLOR.b * 4.0 - wpos.y, 4.0);
		bool solid = dt < 0.06 || dt > 3.9 || fract(along / 0.13) < 0.28;
		if (!solid) {
			discard;
		}
		c = vec3(COLOR.r);
		rough = 0.6;
	}
	if (kind == 7) {
		// kiremit sıraları; v479: düşey derz eğimin yatay doğrultusunda, kiremit başına ton farkı, uzakta desen söner
		float al7 = abs(wnrm.x) > abs(wnrm.z) ? wpos.z : wpos.x;
		float k7 = 1.0 - smoothstep(70.0, 190.0, length(wpos - CAMERA_POSITION_WORLD));
		float r7 = floor(wpos.y / 0.16);
		float t7 = rnd(vec2(floor((al7 + mod(r7, 2.0) * 0.16) / 0.32), r7));
		c *= mix(1.0, (fract(wpos.y / 0.16) < 0.2 ? 0.74 : 1.0) * (fract((al7 + mod(r7, 2.0) * 0.16) / 0.32) < 0.08 ? 0.86 : 1.0) * (0.88 + 0.2 * t7), k7);
	}
	// LOD: 280 m ötesinde pencere/vitrin deseni yok (uzakta titreşim yapar, boşuna hesaplanır);
	// gece uzak duvarlar ortalama pencere ışığıyla hafif parlar.
	float cam_d = length(wpos + vec3(0.0, arazi_y, 0.0) - CAMERA_POSITION_WORLD);
	bool near_detail = cam_d < 280.0;
	if (wall && !near_detail) {
		c = mix(c, vec3(0.30, 0.40, 0.50), kind == 4 ? 0.5 : 0.18);
		em = night * (kind == 4 ? 0.45 : 0.3);
		wall = false;
	}
	if (wall && worn) {
		c = worn_wall(c, along, wpos.y);
	}
	// tür başına kat düzeni: G zemin kat, F kat yüksekliği, M pencere modülü, wb pencere kutusu
	float G = 3.4;
	float F = 3.0;
	float M = 1.5;
	vec4 wb = vec4(0.2, 0.8, 0.3, 0.82);
	if (kind == 1) { G = 3.0; F = 2.8; wb = vec4(0.25, 0.75, 0.25, 0.8); }
	else if (kind == 2) { G = 4.5; F = 3.8; M = 2.0; wb = vec4(0.3, 0.7, 0.18, 0.8); }
	else if (kind == 3) { G = 2.9; F = 2.8; M = 2.0; wb = vec4(0.3, 0.7, 0.3, 0.75); }
	else if (kind == 4) { G = 4.5; F = 3.6; }
	else if (kind == 5) { G = -1.0; M = 3.0; wb = vec4(0.42, 0.58, 0.4, 0.62); }
	if (moda) { M = 3.0; wb = vec4(0.12, 0.88, 0.3, 0.76); }                       // yatay geniş pencere
	// v480: bina tohumu (buildings3d köşelere UV olarak yazar): pencere aralığı ve cephe tonu binaya göre değişir
	bool bina_t = UV.y > 0.5 && derin_pencere > 0.5 && wall;
	float bs = UV.x;
	if (bina_t && !moda) {
		if (kind == 0) {
			if (bs < 0.34) { M = 2.0; wb = vec4(0.21, 0.79, 0.3, 0.82); }
			else if (bs < 0.67) { M = 3.0; wb = vec4(0.27, 0.73, 0.28, 0.83); }
		} else if (kind == 2 && bs > 0.5) {
			M = 3.0;
			wb = vec4(0.33, 0.67, 0.16, 0.82);                                          // taş apartman: yüksek, dar pencere
		}
		if ((kind == 0 || kind == 2) && !worn) {
			float tn = fract(bs * 7.13);
			vec3 ton = tn < 0.17 ? vec3(1.0, 0.95, 0.86) : (tn < 0.33 ? vec3(1.0, 0.89, 0.74) : (tn < 0.5 ? vec3(0.93, 0.94, 0.96)
				: (tn < 0.67 ? vec3(1.0, 0.91, 0.88) : (tn < 0.83 ? vec3(1.0, 0.97, 0.83) : vec3(0.94, 0.98, 0.92)))));
			c *= ton;
		}
	}
	vec3 dograma = fract(bs * 3.71) < 0.6 ? vec3(0.9, 0.9, 0.88) : (fract(bs * 3.71) < 0.85 ? vec3(0.33, 0.22, 0.14) : vec3(0.22, 0.23, 0.25));
	if (kind == 1) {
		dograma = fract(bs * 3.71) < 0.5 ? vec3(0.88, 0.87, 0.82) : vec3(0.36, 0.24, 0.15);
	}
	int cam_tur = -2;
	vec2 cam_gp = vec2(0.0);
	float cell = floor(along / 6.0);
	vec2 kb = vec2(0.0);                        // v218: kabartma eğimi (x: cephe boyunca +along, y: yukarı)
	if (wall && wpos.y < G) {
		// zemin kat: dükkân (vitrin + çizgili tente / kepenk) ya da konut girişi
		float shop = fract(along / 3.0);
		float id = rnd(vec2(floor(along / 3.0), 3.1));
		bool is_shop = kind == 0 || kind == 2 || (kind == 1 && rnd(vec2(cell, 5.7)) > 0.5) || (kind == 3 && rnd(vec2(cell, 6.3)) > 0.35);
		if (kind == 4) {
			// plaza lobisi: boydan cam
			if (wpos.y > 0.2 && fract(along / 1.5) > 0.04) {
				c = vec3(0.18, 0.24, 0.28);
				em = night * 0.7 + 0.05;
				emc = vec3(0.9, 0.95, 1.0);
				rough = 0.15;
			}
		} else if (is_shop) {
			if (wpos.y > G - 0.7) {
				vec3 awn = id > 0.66 ? vec3(0.75, 0.18, 0.15) : (id > 0.33 ? vec3(0.15, 0.42, 0.28) : vec3(0.85, 0.62, 0.15));
				c = mix(awn, awn * 0.75, step(0.5, fract(along / 0.8)));          // çizgili tente
			} else if (wpos.y > 0.5 && shop > (kesme ? 0.17 : 0.08) && shop < (kesme ? 0.83 : 0.92)) {   // v355: kesme taşta vitrin arası ayak geniş
				// gece: bakkal/büfe/lokanta açık kalır, diğerleri sırayla kepenk indirir
				float id2 = rnd(vec2(floor(along / 3.0), 8.3));
				bool shut = id > 0.85 || (kepenk > 0.5 && id2 > 0.3 && night > 0.3 + 0.4 * id2);
				if (shut) {
					c = vec3(0.45, 0.46, 0.48) * (fract(wpos.y / 0.09) < 0.25 ? 0.78 : 1.0);   // oluklu kepenk
						kb.y = sin(wpos.y * 69.8) * 0.4;                              // v218: kepenk oluğu
						if (worn) {
							c = mix(vec3(0.37, 0.48, 0.35), vec3(0.47, 0.44, 0.4), step(0.58, vn(vec2(along, wpos.y) * 3.0))) * (fract(wpos.y / 0.09) < 0.25 ? 0.8 : 1.0);   // soyulmuş yeşil boya
						}
				} else {
					c = vec3(0.16, 0.21, 0.25);                                   // vitrin camı
					em = night * 0.8 + 0.08;
					if (bina_t && cam_d < 120.0) {
						// v482 vitrin içi: alüminyum doğrama + camın ardında dükkân (vitrin_ic)
						float gx0 = floor(along / 3.0) * 3.0 + (kesme ? 0.17 : 0.08) * 3.0;
						float gx1 = floor(along / 3.0) * 3.0 + (kesme ? 0.83 : 0.92) * 3.0;
						if (along - gx0 < 0.05 || gx1 - along < 0.05 || wpos.y < 0.55 || wpos.y > G - 0.75 || abs(along - (gx0 + gx1) * 0.5) < 0.025) {
							c = vec3(0.24, 0.25, 0.27);                           // alüminyum doğrama
							em = 0.0;
							cam_tur = 4;
						} else {
							vec3 nw2 = normalize(wnrm);
							vec3 tal2 = abs(wnrm.x) > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
							vec3 gd2 = normalize(wpos + vec3(0.0, arazi_y, 0.0) - CAMERA_POSITION_WORLD);
							float c6 = floor(along / 6.0) * 6.0;
							float dt = rnd(vec2(cell + bs * 13.0, 2.9));
							float lamba = 0.0;
							vec3 vc = vitrin_ic(gd2, nw2, tal2, along, wpos.y, vec4(c6, c6 + 6.0, 0.0, G - 0.35), dt, lamba);
							if (vc.r >= 0.0) {
								c = vc * 0.78;
								cam_tur = 0;
								if (lamba > 0.5) {
									em = max(em, 0.55);
									emc = vec3(1.0, 0.97, 0.9);
								}
							}
						}
					}
				}
			} else if (kesme && rustik * kesme_tas * (1.0 - smoothstep(60.0, 140.0, cam_d)) > 0.01) {
				// v355: kesme taş binanın zemin katı rustik bosajlı: 45 cm sıra, 1.1 m şaşırtmalı iri blok, derin V derz,
				// blok kenarları pahlı (kabartma), blok tonu oynar; 50 cm'lik kaide daha koyu (kesme_tas3d.gd RUSTIK)
				float kf3 = kesme_tas * rustik * (1.0 - smoothstep(60.0, 140.0, cam_d));
				float rh2 = 0.45;
				float rrow = floor(wpos.y / rh2);
				float fby2 = fract(wpos.y / rh2);
				float bu2 = (along + mod(rrow, 2.0) * 0.55) / 1.1;
				float fbx2 = fract(bu2);
				float bid2 = rnd(vec2(floor(bu2), rrow + 0.71));
				c *= mix(1.0, (0.84 + 0.16 * bid2) * (wpos.y < 0.5 ? 0.82 : 0.95), kf3);
				if (fby2 < 0.1 || fbx2 < 0.045) {
					c = mix(c, c * 0.58, kf3);                                    // derin derz
				}
				if (kf3 > 0.01) {
					kb.y = fby2 < 0.1 ? 0.0 : (fby2 < 0.2 ? -0.55 : (fby2 > 0.88 ? 0.55 : 0.0));
					kb.x = fbx2 < 0.045 ? 0.0 : (fbx2 < 0.1 ? -0.5 : (fbx2 > 0.95 ? 0.5 : 0.0));
				}
			} else if (kind == 2 && fract(wpos.y / 0.45) < 0.08) {
				c *= 0.82;                                                        // taş derz (rustik zemin)
				kb.y = fract(wpos.y / 0.45) < 0.04 ? 0.45 : -0.45;              // v218: rustik taş derzi
			}
		} else {
			// konut zemin katı: kapı + küçük pencereler
			float fx0 = fract(along / M);
			if (fract(along / 6.0) > 0.42 && fract(along / 6.0) < 0.58 && wpos.y < 2.2) {
				c = vec3(0.30, 0.20, 0.13);
			} else {
				float m0 = win(fx0, wpos.y / G, vec4(0.3, 0.7, 0.35, 0.8), 0.04);
				if (m0 > 1.5) {
					c = vec3(0.2, 0.27, 0.33);
					em = rnd(vec2(floor(along / M), 0.7)) > 0.6 ? night : 0.0;
				} else if (m0 > 0.5) {
					c = vec3(0.92, 0.91, 0.87);
				}
			}
		}
	}
	if (wall && wpos.y >= G) {
		float fl = floor((wpos.y - G) / F);
		float fy = fract((wpos.y - G) / F);
		float fx = fract(along / M);
		float wid = rnd(vec2(fl, floor(along / M)) + vec2(float(kind) * 7.0, 0.0));
		if (kind == 4) {
			// cam giydirme cephe: kayıtlar, kat döşemesi bandı, gece ofis ışıkları
			c = mix(COLOR.rgb * 0.7, vec3(0.55, 0.66, 0.78), 0.25 + 0.25 * fy);
			if (fy < 0.2) {
				c = COLOR.rgb * 0.35;
			} else if (wid > 0.45) {
				em = night * 0.9;
				emc = vec3(0.85, 0.92, 1.0);
			}
			if (fract(along / 1.5) < 0.035) {
				c = vec3(0.55, 0.57, 0.6);
				em = 0.0;
			}
			rough = 0.12;
		} else {
			if (kind == 3) {
				// tuğla örgü + her katta beton hatıl
				float row = floor(wpos.y / 0.2);
				float off = mod(row, 2.0) * 0.15;
				if (fract(wpos.y / 0.2) < 0.12 || fract((along + off) / 0.3) < 0.07) {
					c = mix(c, vec3(0.68, 0.66, 0.62), 0.7);
				}
				// v218: tuğla kenarları derze doğru eğilir (alt kenar aşağı, üst kenar yukarı bakar)
				float fb = fract(wpos.y / 0.2);
				float fa = fract((along + off) / 0.3);
				kb.y = fb >= 0.12 && fb < 0.2 ? -0.35 : (fb > 0.92 ? 0.35 : 0.0);
				kb.x = fa >= 0.07 && fa < 0.12 ? -0.3 : (fa > 0.95 ? 0.3 : 0.0);
				if (fy < 0.08) {
					c = vec3(0.62, 0.61, 0.58);
				}
			} else if (kind == 1) {
				if (wood) {
					c *= 0.9 + 0.14 * rnd(vec2(floor(wpos.y / 0.22), floor(along / 2.7)));   // tahta ton farkı
					if (fract(wpos.y / 0.22) < 0.16) {
						c *= 0.72;                                                // bindirme gölgesi
						kb.y = -0.45;                                             // v218: tahta alt kenarı
					}
				} else if (rnd(vec2(cell, 9.0)) > 0.35 && fract(wpos.y / 0.22) < 0.12) {
					c *= 0.88;                                                    // ahşap tahta kaplama
				}
			} else if (kind == 5) {
				c *= 0.93 + 0.07 * rnd(vec2(floor(along * 1.5), 1.0));          // kalkan duvarı lekeleri
			}
			if (kesme) {
				// v345: kesme taş — 42 cm sıra, sıra başına blok boyu ve kaydırma, blok tonu, ince koyu derz
				float kf2 = kesme_tas * (1.0 - smoothstep(60.0, 140.0, cam_d));
				float rh = 0.42;
				float krow = floor(wpos.y / rh);
				float bl = 0.8 + 0.45 * rnd(vec2(krow, 4.7));
				float bu = (along + rnd(vec2(krow, 1.9)) * bl) / bl;
				float fby = fract(wpos.y / rh);
				float fbx = fract(bu);
				float bid = rnd(vec2(floor(bu), krow + 0.37));
				c *= mix(1.0, 0.9 + 0.16 * bid, kf2);
				float dzy = 0.03 / rh;
				float dzx = 0.03 / bl;
				if (fby < dzy || fbx < dzx) {
					c = mix(c, c * 0.68, kf2);
				}
				if (kf2 > 0.01) {
					kb.y = fby < dzy ? 0.0 : (fby < dzy * 2.5 ? -0.3 : (fby > 1.0 - dzy * 1.5 ? 0.3 : 0.0));
					kb.x = fbx < dzx ? 0.0 : (fbx < dzx * 2.5 ? -0.25 : (fbx > 1.0 - dzx * 1.5 ? 0.25 : 0.0));
				}
			}
			if (kind == 3 || kind == 1 || kind == 5) {
			} else if (fy < 0.05) {
				c *= 0.82;                                                        // kat silmesi
				kb.y = fy > 0.025 ? 0.5 : -0.5;                                   // v218: silme üstü ışık, altı gölge
			}
			float m = win(fx, fy, wb, 0.05);
			if ((kind == 5 && wid < 0.86) || (kind == 3 && wid > 0.8)) {
				m = 0.0;                                                          // sağır / örülmüş
			}
			if (kind == 1 && m < 0.5 && rnd(vec2(cell, 2.2)) > (wood ? 0.1 : 0.45) && fy > wb.z && fy < wb.w
					&& ((fx > wb.x - 0.14 && fx < wb.x - 0.03) || (fx > wb.y + 0.03 && fx < wb.y + 0.14))) {
				c = rnd(vec2(cell, 4.4)) > 0.5 ? vec3(0.22, 0.38, 0.26) : vec3(0.40, 0.27, 0.17);   // açık panjur
			}
			if (kind == 2 && m < 0.5 && fy > wb.w + 0.02 && fy < wb.w + 0.1 && fx > wb.x - 0.07 && fx < wb.y + 0.07) {
				c = mix(c, vec3(0.95, 0.93, 0.88), 0.5);                          // pencere alınlığı
				kb.y = fy > wb.w + 0.06 ? 0.5 : -0.4;                             // v218: alınlık çıkıntısı
			}
			if (worn && m < 0.5 && rnd(vec2(cell, 7.7 + fl)) > 0.5 && fy > wb.z && fy < wb.w
					&& ((fx > wb.x - 0.13 && fx < wb.x - 0.02) || (fx > wb.y + 0.02 && fx < wb.y + 0.13))) {
				c = mix(vec3(0.37, 0.48, 0.35), vec3(0.5, 0.47, 0.42), step(0.55, vn(vec2(along, wpos.y) * 5.0)));   // soyulmuş yeşil panjur
			}
			if (worn && m > 1.5 && wid < 0.1) {
				c = vec3(0.46, 0.37, 0.27) * (fract(wpos.y / 0.16) < 0.12 ? 0.7 : 1.0);   // tahtayla kapatılmış pencere
				m = 3.0;
			}
			if (moda) {
				if (fy > wb.w && fy < wb.w + 0.075 && fx > wb.x - 0.015 && fx < wb.y + 0.015) {
					c = vec3(0.92, 0.92, 0.9) * (fy < wb.w + 0.012 ? 0.8 : 1.0);          // dış sarmal panjur kutusu
				}
				if (m > 1.5) {
					float sx = (fx - wb.x) / (wb.y - wb.x);
					float cl = fract(sx * 3.0);
					float dn = rnd(vec2(fl, floor(along / M)) + vec2(3.3, 1.7));
					float drop = dn < 0.5 ? dn * 1.7 : 0.0;                              // panjur ne kadar inik
					if (fy > wb.w - drop * (wb.w - wb.z)) {
						c = vec3(0.84, 0.82, 0.76) * (fract(wpos.y / 0.055) < 0.3 ? 0.86 : 1.0);
						m = 3.0;
					} else if (cl < 0.02 || cl > 0.98) {
						m = 1.0;                                                          // üç bölmeli beyaz doğrama
					}
				}
			}
			// v218: pervaz kabarık silme (iç yarı cama, dış yarı duvara bakar); cam girintisinin yan yüzleri ortaya bakar
			if (m > 0.5 && m < 1.5) {
				float dxl = wb.x - fx;
				float dxr = fx - wb.y;
				float dyb = wb.z - fy;
				float dyt = fy - wb.w;
				float e = max(max(dxl, dxr), max(dyb, dyt));
				float sgn = e / 0.05 < 0.5 ? -0.45 : 0.45;
				if (e == dxl) { kb = vec2(-sgn, 0.0); }
				else if (e == dxr) { kb = vec2(sgn, 0.0); }
				else if (e == dyb) { kb = vec2(0.0, -sgn); }
				else { kb = vec2(0.0, sgn); }
			} else if (m > 1.5 && m < 2.5) {
				float exl = (fx - wb.x) * M;
				float exr = (wb.y - fx) * M;
				float eyb = (fy - wb.z) * F;
				float eyt = (wb.w - fy) * F;
				if (eyt < 0.06) { kb = vec2(0.0, -0.6); }
				else if (exl < 0.05) { kb = vec2(0.55, 0.0); }
				else if (exr < 0.05) { kb = vec2(-0.55, 0.0); }
				else if (eyb < 0.04) { kb = vec2(0.0, 0.5); }
			}
			if (m > 0.5 && m < 1.5) {
				c = mix(c, vec3(0.93, 0.92, 0.88), kind == 3 ? 0.2 : (worn ? 0.35 : (moda ? 0.9 : 0.65)));      // pervaz
			} else if (m > 1.5 && m < 2.5) {
				vec3 duvar_c = c;
				c = vec3(0.22, 0.30, 0.38) + vec3(0.10) * (fy - wb.z);
				if (fy > wb.w - 0.07) {
					c *= 0.55;                                                    // girinti gölgesi
				}
				if (bina_t && cam_d < 150.0) {
					// v480 derin pencere: girinti + doğrama + oda içi (derin_cam)
					vec3 nw = normalize(wnrm);
					vec3 tal = abs(wnrm.x) > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
					float u0c = floor(along / M) * M;
					float v0f = G + fl * F;
					vec4 pk = vec4(u0c + wb.x * M, u0c + wb.y * M, v0f + wb.z * F, v0f + wb.w * F);
					vec4 oda = vec4(u0c, u0c + M, v0f, v0f + F - 0.28);
					float to = rnd(vec2(fl * 1.7 + bs * 31.0, floor(along / M) + bs * 17.0));
					vec3 gd = normalize(wpos + vec3(0.0, arazi_y, 0.0) - CAMERA_POSITION_WORLD);
					vec3 dc = derin_cam(gd, nw, tal, along, wpos.y, pk, oda, kind == 2 ? 0.26 : (kind == 1 ? 0.12 : 0.17), to, dograma, cam_tur, cam_gp);
					if (cam_tur == 1) {
						c = duvar_c * 0.8;                                        // yan pervaz yüzü
						kb = vec2(cam_gp.x < pk.x ? 0.9 : -0.9, 0.0);
					} else if (cam_tur == 2) {
						c = duvar_c * 0.62;                                       // lento altı
						kb = vec2(0.0, -0.9);
					} else if (cam_tur == 3) {
						c = mix(duvar_c, vec3(0.9, 0.89, 0.86), 0.5);             // denizlik
						kb = vec2(0.0, 0.9);
					} else if (cam_tur >= 0) {
						kb = vec2(0.0);
						c = dc;
						if (cam_tur == 0) {
							// perde: tül, yan perdeler ya da yarı inik stor; gündüz içerisi dışarıdan karanlık görünür
							float pr = rnd(vec2(to * 13.0, fl + 0.37));
							float sx2 = (cam_gp.x - pk.x) / max(pk.y - pk.x, 0.1);
							float sy2 = (cam_gp.y - pk.z) / max(pk.w - pk.z, 0.1);
							if (pr < 0.32) {
								c = mix(c, vec3(0.86, 0.85, 0.8), 0.58 + 0.08 * sin(cam_gp.x * 40.0));
							} else if (pr < 0.5 && (sx2 < 0.2 || sx2 > 0.8)) {
								c = mix(vec3(0.55, 0.32, 0.26), vec3(0.42, 0.46, 0.36), step(0.4, fract(bs * 5.3))) * (0.85 + 0.15 * sin(cam_gp.x * 60.0));
							} else if (pr < 0.6 && sy2 > 1.0 - fract(pr * 37.0) * 0.8) {
								c = vec3(0.82, 0.78, 0.68) * (fract(cam_gp.y / 0.06) < 0.25 ? 0.88 : 1.0);
							}
							c *= 0.42;
						}
					}
				}
				if (saat < 0.0) {
					if (wid > 0.55) {
						em = night * 0.5;                                         // v394: loş
						if (wid > 0.93) {
							emc = vec3(0.55, 0.7, 1.0);                           // televizyon ışığı
						}
					}
				} else if (wid > 0.22) {
					// v192: pencere ışıkları saate göre (pencere3d.gd): her hanenin akşam gelişi, yatış ve sabah kalkış saati ayrı
					vec2 hid = vec2(fl, floor(along / M)) + vec2(float(kind) * 7.0, 0.0);
					float gel = 16.8 + rnd(hid + vec2(1.1, 0.3)) * 2.4;            // akşam ışığı yakılır 16.8-19.2
					float yat = 22.0 + rnd(hid + vec2(2.7, 5.1)) * 4.2;            // yatış 22.0-02.2 (24+ = gece yarısı sonrası)
					float kalk = 5.4 + rnd(hid + vec2(4.4, 0.9)) * 2.4;            // sabah 05.4-07.8, 1 saat mutfak ışığı
					float hh = saat < 12.0 ? saat + 24.0 : saat;                   // akşam-gece tek eksende
					bool yanik = (hh >= gel && hh < yat) || (saat >= kalk && saat < kalk + 1.1);
					if (yanik) {
						// v394: pencereler eskiden tam parlaklıkta beyaz dikdörtgen gibi yanıyordu; gerçekte perde/tül ardından
						// loş ve her hanede farklı: %30-65 arası, iç ışık sıcak.
						em = night * (0.3 + 0.35 * rnd(hid + vec2(6.1, 2.2)));
						float tur = rnd(hid + vec2(9.3, 3.3));
						if (tur > 0.82 && hh >= 19.0 && hh < yat) {
							// televizyon: mavi titreşim (sahne değişimi)
							float fl2 = rnd(vec2(floor(TIME * 1.7 + tur * 13.0), tur));
							emc = vec3(0.5, 0.66, 1.0) * (0.7 + 0.45 * fl2);
						} else if (tur > 0.55) {
							emc = vec3(0.92, 0.9, 0.84);                          // beyaz LED avize
						} else if (tur < 0.08 && hh > yat - 1.0) {
							em = night * 0.35;                                    // gece lambası / koridor ışığı
						}
					}
				}
			}
		}
	}
	// v480: derin pencerede pervaz ve doğrama ışımaz; gece camın ardındaki oda yüzeyleri farklı parlar, cam gökyüzünü yansıtır
	if (cam_tur >= 1) {
		em = 0.0;
	} else if (cam_tur == 0) {
		em *= 0.45 + 1.1 * dot(c, vec3(0.3, 0.59, 0.11)) / 0.42;
		rough = 0.06;
	}
	// H4 arnavut kaldırımı: yarım kaydırmalı sıralarda yuvarlak hatlı taşlar, koyu derz
	if (kind == 10 && near_detail) {
		vec2 q = wpos.xz / 0.24;
		q.x += mod(floor(q.y), 2.0) * 0.5;
		vec2 cf = fract(q) - 0.5;
		c *= 0.8 + 0.35 * rnd(floor(q));
		if (max(abs(cf.x), abs(cf.y)) > 0.43) {
			c *= 0.55;
		} else {
			c *= 1.0 - 0.25 * smoothstep(0.2, 0.47, length(cf));
		}
	}
	// v296 D-ÇEŞİT kaldırım döşemesi: yalnız üst yüz; yan yüz düz kalır
	if (kind >= 12 && kind <= 14 && !vert && near_detail) {
		if (kind == 12) {
			vec2 q = wpos.xz / 0.4;
			vec2 cf = fract(q);
			c *= 0.93 + 0.11 * rnd(floor(q));
			if (min(cf.x, cf.y) < 0.035) {
				c *= 0.72;
			}
		} else if (kind == 13) {
			vec2 q = wpos.xz / vec2(0.2, 0.1);
			q.x += mod(floor(q.y), 2.0) * 0.5;
			vec2 cf = fract(q);
			float r = rnd(floor(q));
			c *= r < 0.16 ? 0.74 : (0.9 + 0.16 * r);           // arada koyu taşlar (iki tonlu parke)
			if (cf.x < 0.06 || cf.y < 0.1) {
				c *= 0.68;
			}
		} else {
			vec2 q = wpos.xz / vec2(0.9, 0.6);
			q.x += mod(floor(q.y), 2.0) * 0.33;
			vec2 cf = fract(q);
			c *= 0.88 + 0.17 * rnd(floor(q));
			if (cf.x < 0.016 || cf.y < 0.024) {
				c *= 0.74;
			}
		}
	}
	// v60 H6c istinat kaidesi: sıraları kayan düzensiz kesme taş, koyu derz, dipte nem lekesi
	if (kind == 11 && COLOR.r - COLOR.b > 0.2) {
		// v61 falez kayası (traverten): yatay katmanlar, düşey çatlak gölgeleri, denize yakın koyu ıslak bant
		float strat = floor(wpos.y / 1.3 + 0.3 * sin(along * 0.21));
		c *= 0.78 + 0.32 * rnd(vec2(strat, floor(along / 2.3)));
		float crack = fract(along / 3.7 + 0.15 * sin(wpos.y * 0.4));
		if (near_detail && crack < 0.04) {
			c *= 0.62;
		}
		if (near_detail && fract(wpos.y / 1.3 + 0.3 * sin(along * 0.21)) < 0.06) {
			c *= 0.8;
		}
		c *= mix(0.55, 1.0, smoothstep(-0.5, 1.6, wpos.y));
		c = mix(c, vec3(0.32, 0.4, 0.3), 0.25 * (1.0 - smoothstep(0.0, 0.6, abs(fract(along / 9.0) - 0.5))) * step(4.0, wpos.y));   // yer yer yosun/çalı
		rough = 0.98;
	} else if (kind == 11 && vert) {
		float row = floor(wpos.y / 0.34);
		float bl = 0.55 + 0.5 * rnd(vec2(row, 4.1));
		float q = along / bl + rnd(vec2(row, 9.3));
		float fq = fract(q);
		float fr = fract(wpos.y / 0.34);
		c *= 0.82 + 0.3 * rnd(vec2(floor(q), row));
		if (near_detail && (fq < 0.05 || fr < 0.09)) {
			c *= 0.6;
		}
		c *= 0.75 + 0.25 * smoothstep(-1.8, -0.2, wpos.y);
		rough = 0.97;
	}
	// H3 malzeme katmanı (yakın mesafe)
	if (doku > 0.5 && near_detail) {
		if (wall) {
			vec2 wuv = vec2(along, wpos.y) / 3.0;
			if (kind == 2) {
				c *= 0.55 + 0.5 * texture(tas_tex, wuv).r;                     // kesme taş blokları
			} else if (kind != 4) {
				float sv = texture(siva_tex, wuv).r;
				c *= kind == 3 ? 0.9 + 0.16 * sv : 0.82 + 0.32 * sv;          // sıva lekeleri
			}
			// pencere altından süzülen kir izi
			if (wpos.y >= G && kind != 4 && kind != 5) {
				float fy2 = fract((wpos.y - G) / F);
				float fx2 = fract(along / M);
				if (fx2 > wb.x && fx2 < wb.y && fy2 < wb.z && fy2 > wb.z - 0.28) {
					float k2 = (fy2 - (wb.z - 0.28)) / 0.28;
					float streak = texture(siva_tex, vec2(along * 2.5, 0.37)).r;
					c *= 1.0 - 0.3 * k2 * streak;
				}
			}
			// zemin hizasında sıçrayan kir
			if (wpos.y < 0.7) {
				c *= 0.8 + 0.2 * (wpos.y / 0.7);
			}
			// zemin katta grafiti ve yırtık afiş (vitrin camında değil: cam her zaman biraz parlar)
			if (wpos.y > 0.3 && wpos.y < 2.6 && kind != 4 && em < 0.05) {
				if (rnd(vec2(cell, 12.7)) > 0.5) {
					vec4 gt = texture(grafiti_tex, vec2(along / 5.0 + rnd(vec2(cell, 1.3)), (2.6 - wpos.y) / 2.4));
					c = mix(c, gt.rgb * 0.9, gt.a * 0.85);
				}
				float pc = floor(along / 0.8);
				float pf = fract(along / 0.8);
				if (rnd(vec2(pc, 2.9)) > 0.8 && pf > 0.06 && pf < 0.94 && wpos.y > 1.0 && wpos.y < 1.95) {
					float torn = texture(siva_tex, vec2(along, wpos.y) * 1.7).r;
					if (torn > 0.4) {
						float pr = rnd(vec2(pc, 7.7));
						vec3 pcol = pr > 0.66 ? vec3(0.85, 0.3, 0.25) : (pr > 0.33 ? vec3(0.95, 0.85, 0.3) : vec3(0.3, 0.45, 0.8));
						c = mix(vec3(0.9, 0.88, 0.8), pcol, step(1.5, wpos.y) * 0.6 + 0.15);   // soluk afiş
					}
				}
			}
		} else if (kind == 9 && wnrm.y > 0.5 && wpos.y < 0.5 && wpos.y > -0.3) {
			vec3 at = texture(asfalt_tex, wpos.xz / 8.0).rgb;
			c *= 0.88 + 0.24 * at.r;                                          // tane
			if (dot(COLOR.rgb, vec3(0.333)) < 0.3) {
				c = mix(c, c * 0.72, at.b * 0.6);                               // asfalt yaması
				c *= 1.0 - 0.45 * at.g;                                         // çatlak
			}
		}
	}
	if (kind == 8) {
		em = night * 2.5;                       // sokak lambası
	}
	float spec = 0.0;                           // v188: varsayılan 0 = eski specular_disabled görünümü
	if (cam_tur == 0 || cam_tur == 4) {
		spec = cam_tur == 0 ? 0.5 : 0.25;       // v480: cam gök ve karşı cepheyi yansıtır (Ultra'da SSR)
	}
	if (islak_parlak > 0.5 && kind == 4 && vert) {
		spec = 0.32;                            // cam plaza: güneş ve gök yansır
		rough = min(rough, 0.28);
	}
	if (wet > 0.001) {
		if (!wall && wnrm.y > 0.5 && wpos.y < 0.5) {
			float wt = wet;
			if (kuru_alan.z > kuru_alan.x && wpos.x > kuru_alan.x && wpos.x < kuru_alan.z && wpos.z > kuru_alan.y && wpos.z < kuru_alan.w) {
				wt *= 0.08;                        // v407: tonoz altı kuru (kapıdan sızan nem kadar)
			}
			// zemin: koyulaşır, yer yer gökyüzünü yansıtan birikinti
			float pud = birikinti(wpos.xz) * wt;   // v383: seyrek, düzensiz birikinti
			c *= 1.0 - 0.38 * wt;
			c = mix(c, vec3(0.46, 0.5, 0.56) * (1.0 - night * 0.75), pud * (islak_parlak > 0.5 ? 0.3 : 0.5));
			// v383: eski "gece birikinti parlar" ışıması kaldırıldı (ışık kaynağı olmadan sarı oval lekeler yapıyordu);
			// gece birikintide yalnız gerçek ışıkların yansıması görünür (islak_yansima3d + SSR).
			rough = mix(rough, 0.25, wt);
			if (islak_parlak > 0.5) {
				// v188: ıslak asfalt hafif, birikinti ayna gibi yansır (SSR Yüksek'te lambaları da yansıtır)
				spec = mix(0.18, 0.5 - 0.3 * night, pud) * wt;   // v383: gece gök yansıması kısık (bej oval parlama)
				rough = mix(rough, 0.04, pud);
				// birikintide yağmur damlası halkaları (yakında; dünya hücresi başına rastgele evre)
				if (pud > 0.05 && cam_d < 45.0) {
					vec2 rp = wpos.xz * 1.7;
					vec2 ci = floor(rp);
					vec2 cf = fract(rp) - 0.5;
					float ph = fract(TIME * 1.25 + rnd(ci));
					vec2 off = (vec2(rnd(ci + vec2(3.1, 0.7)), rnd(ci + vec2(7.7, 1.9))) - 0.5) * 0.5;
					vec2 d = cf - off;
					float r = length(d);
					float rr = ph * 0.45;
					float band = smoothstep(0.06, 0.0, abs(r - rr)) * (1.0 - ph);
					float ring = sin((r - rr) * 55.0) * band;
					vec2 g = (d / max(r, 0.0001)) * ring * 0.45 * pud * (1.0 - cam_d / 45.0);
					NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(g.x, 0.0, g.y, 0.0)).xyz);
					c += vec3(0.05) * band * pud;
				}
			}
		} else {
			c *= 1.0 - 0.12 * wet;                 // ıslak duvar ve çatı biraz koyu
			if (islak_parlak > 0.5) {
				spec = max(spec, 0.12 * wet);       // ıslak sıva/kiremit hafif parlar
				rough = mix(rough, 0.55, wet * 0.6);
			}
		}
	}
	// v218: kabartma — eğimi dünya ekseninde kur, görüş uzayında normale ekle (arka yüzde de doğru); 40-90 m arası söner
	if (kabartma > 0.0 && wall && (kb.x != 0.0 || kb.y != 0.0)) {
		float kf = kabartma * (1.0 - smoothstep(40.0, 90.0, cam_d));
		vec3 tal = abs(wnrm.x) > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
		vec3 egim = (tal * kb.x + vec3(0.0, kb.y, 0.0)) * kf;
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(egim, 0.0)).xyz);
	}
	// v242: ağaç tacı mevsimi (agac_ruzgar3d.gd): ton + kışın seyrelme (yaprağı dökülmüş dal)
	// v465: seyrelme eskiden 43 cm'lik küplerle (floor(wpos * 2.3)) deliniyordu: taçlar "piksel piksel" görünüyordu.
	//  Artık iki katlı yumuşak 3B gürültü: organik yaprak kümeleri, kümelerin arası boşluk; yakında yaprak kabartması.
	if (agac_m > 0.5) {
		float al = dot(c, vec3(0.3, 0.59, 0.11));
		c = mix(c, agac_ton * (al * 2.4), agac_ton_k);
		float yk = vn3(wpos * 1.7) * 0.6 + vn3(wpos * 4.3 + vec3(7.1, 3.7, 1.3)) * 0.4;
		c *= 0.72 + 0.5 * yk;                                   // açık/koyu yaprak kümeleri
		c *= mix(0.62, 1.0, smoothstep(-0.2, 0.6, wnrm.y));      // tacın altı ve içi daha gölgeli
		if (cam_d < 70.0) {
			vec3 g = vec3(vn3(wpos * 3.1), vn3(wpos * 3.1 + vec3(11.3, 0.0, 5.0)), vn3(wpos * 3.1 + vec3(0.0, 23.7, 9.0))) - 0.5;
			g *= 1.1 * (1.0 - smoothstep(40.0, 70.0, cam_d));
			NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(g, 0.0)).xyz);
		}
		agac_isik = 1.0;
		if (agac_seyrek > 0.001) {
			float an = clamp((yk - 0.5) * 2.4 + 0.5, 0.0, 1.0);
			if (an < agac_seyrek) {
				if (an > agac_seyrek - 0.08 && an > 0.02) {
					c = vec3(0.21, 0.16, 0.12);                     // küme kenarında dal
				} else {
					discard;
				}
			}
		}
	}
	ALBEDO = c;
	BACKLIGHT = c * 0.32 * agac_isik;                          // v465: güneş yapraktan süzülür
	ROUGHNESS = rough;
	SPECULAR = spec;
	if (kesinti_r > 0.0 && em > 0.0) {
		float ic = 1.0 - smoothstep(kesinti_r - 12.0, kesinti_r, distance(wpos.xz, kesinti_c));
		float mum = 0.0;
		if (kind != 8 && rnd(floor(wpos.xz * 0.4) + vec2(floor(wpos.y / 3.0) * 7.1, 3.3)) > 0.92) {
			mum = 0.16 * (0.8 + 0.2 * sin(TIME * 9.0 + wpos.x * 3.0) * sin(TIME * 5.3 + wpos.z));
		}
		emc = mix(emc, vec3(1.0, 0.6, 0.28), ic * step(0.001, mum));
		em = mix(em, min(em, mum), ic);
	}
	EMISSION = emc * em * 0.9;
}
