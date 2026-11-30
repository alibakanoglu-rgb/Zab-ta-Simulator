shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Şehir binaları ve zemin: renk köşe renginden gelir. COLOR.a < 0.75 olan yüzler bina duvarıdır:
// duvarlarda dünya konumuna göre pencere ızgarası çizilir, gece bazı pencereler yanar.

uniform float night = 0.0;
uniform float wet = 0.0;                 // yağmur: 0 kuru, 1 sırılsıklam (rain_look3d.gd)
uniform float kepenk = 0.0;              // v32: 1 ise gece dükkânların çoğu kepenk indirir (facade_life3d.gd)
varying vec3 wpos;
varying vec3 wnrm;

float rnd(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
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

void fragment() {
	vec3 c = COLOR.rgb;
	float a = COLOR.a;
	float em = 0.0;
	vec3 emc = vec3(1.0, 0.82, 0.48);
	float rough = 0.92;
	float along = abs(wnrm.x) > 0.5 ? wpos.z : wpos.x;
	bool vert = abs(wnrm.y) < 0.5;
	// köşe alfası = yüzey türü (buildings3d.gd): 0 apartman, 1 eski ev, 2 taş apartman, 3 tuğla,
	// 4 cam plaza, 5 sağır kalkan duvarı, 6 demir korkuluk, 7 kiremit, 8 sokak lambası, 9 düz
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
	bool wall = kind <= 5 && vert;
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
		// kiremit sıraları
		c *= fract(wpos.y / 0.28) < 0.18 ? 0.78 : 1.0;
		c *= fract(along / 0.32) < 0.1 ? 0.9 : 1.0;
	}
	// LOD: 280 m ötesinde pencere/vitrin deseni yok (uzakta titreşim yapar, boşuna hesaplanır);
	// gece uzak duvarlar ortalama pencere ışığıyla hafif parlar.
	float cam_d = length(wpos - CAMERA_POSITION_WORLD);
	bool near_detail = cam_d < 280.0;
	if (wall && !near_detail) {
		c = mix(c, vec3(0.30, 0.40, 0.50), kind == 4 ? 0.5 : 0.18);
		em = night * (kind == 4 ? 0.45 : 0.3);
		wall = false;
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
	float cell = floor(along / 6.0);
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
			} else if (wpos.y > 0.5 && shop > 0.08 && shop < 0.92) {
				// gece: bakkal/büfe/lokanta açık kalır, diğerleri sırayla kepenk indirir
				float id2 = rnd(vec2(floor(along / 3.0), 8.3));
				bool shut = id > 0.85 || (kepenk > 0.5 && id2 > 0.3 && night > 0.3 + 0.4 * id2);
				if (shut) {
					c = vec3(0.45, 0.46, 0.48) * (fract(wpos.y / 0.09) < 0.25 ? 0.78 : 1.0);   // oluklu kepenk
				} else {
					c = vec3(0.16, 0.21, 0.25);                                   // vitrin camı
					em = night * 0.8 + 0.08;
				}
			} else if (kind == 2 && fract(wpos.y / 0.45) < 0.08) {
				c *= 0.82;                                                        // taş derz (rustik zemin)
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
				if (fy < 0.08) {
					c = vec3(0.62, 0.61, 0.58);
				}
			} else if (kind == 1) {
				if (rnd(vec2(cell, 9.0)) > 0.35 && fract(wpos.y / 0.22) < 0.12) {
					c *= 0.88;                                                    // ahşap tahta kaplama
				}
			} else if (kind == 5) {
				c *= 0.93 + 0.07 * rnd(vec2(floor(along * 1.5), 1.0));          // kalkan duvarı lekeleri
			} else if (fy < 0.05) {
				c *= 0.82;                                                        // kat silmesi
			}
			float m = win(fx, fy, wb, 0.05);
			if ((kind == 5 && wid < 0.86) || (kind == 3 && wid > 0.8)) {
				m = 0.0;                                                          // sağır / örülmüş
			}
			if (kind == 1 && m < 0.5 && rnd(vec2(cell, 2.2)) > 0.45 && fy > wb.z && fy < wb.w
					&& ((fx > wb.x - 0.14 && fx < wb.x - 0.03) || (fx > wb.y + 0.03 && fx < wb.y + 0.14))) {
				c = rnd(vec2(cell, 4.4)) > 0.5 ? vec3(0.22, 0.38, 0.26) : vec3(0.40, 0.27, 0.17);   // açık panjur
			}
			if (kind == 2 && m < 0.5 && fy > wb.w + 0.02 && fy < wb.w + 0.1 && fx > wb.x - 0.07 && fx < wb.y + 0.07) {
				c = mix(c, vec3(0.95, 0.93, 0.88), 0.5);                          // pencere alınlığı
			}
			if (m > 0.5 && m < 1.5) {
				c = mix(c, vec3(0.93, 0.92, 0.88), kind == 3 ? 0.2 : 0.65);      // pervaz
			} else if (m > 1.5) {
				c = vec3(0.22, 0.30, 0.38) + vec3(0.10) * (fy - wb.z);
				if (fy > wb.w - 0.07) {
					c *= 0.55;                                                    // girinti gölgesi
				}
				if (wid > 0.55) {
					em = night;
					if (wid > 0.93) {
						emc = vec3(0.55, 0.7, 1.0);                               // televizyon ışığı
					}
				}
			}
		}
	}
	if (kind == 8) {
		em = night * 2.5;                       // sokak lambası
	}
	if (wet > 0.001) {
		if (!wall && wnrm.y > 0.5 && wpos.y < 0.5) {
			// zemin: koyulaşır, yer yer gökyüzünü yansıtan birikinti
			float n = sin(wpos.x * 0.83 + sin(wpos.z * 0.31) * 2.0) * sin(wpos.z * 0.71 + sin(wpos.x * 0.27) * 2.0);
			float pud = smoothstep(0.45, 0.75, n) * wet;
			c *= 1.0 - 0.38 * wet;
			c = mix(c, vec3(0.46, 0.5, 0.56) * (1.0 - night * 0.75), pud * 0.5);
			em += pud * night * 0.35;               // gece lamba ışığı birikintide parlar
			rough = mix(rough, 0.25, wet);
		} else {
			c *= 1.0 - 0.12 * wet;                 // ıslak duvar ve çatı biraz koyu
		}
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	EMISSION = emc * em * 0.9;
}
