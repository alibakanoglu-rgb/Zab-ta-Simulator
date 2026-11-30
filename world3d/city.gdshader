shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Şehir binaları ve zemin: renk köşe renginden gelir. COLOR.a < 0.75 olan yüzler bina duvarıdır:
// duvarlarda dünya konumuna göre pencere ızgarası çizilir, gece bazı pencereler yanar.

uniform float night = 0.0;
uniform float wet = 0.0;                 // yağmur: 0 kuru, 1 sırılsıklam (rain_look3d.gd)
varying vec3 wpos;
varying vec3 wnrm;

float rnd(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 c = COLOR.rgb;
	float em = 0.0;
	float along = abs(wnrm.x) > 0.5 ? wpos.z : wpos.x;
	bool wall = COLOR.a < 0.75 && abs(wnrm.y) < 0.5;
	// LOD: 280 m ötesinde pencere/vitrin deseni yok (uzakta titreşim yapar, boşuna hesaplanır);
	// gece uzak duvarlar ortalama pencere ışığıyla hafif parlar.
	float cam_d = length(wpos - CAMERA_POSITION_WORLD);
	bool near_detail = cam_d < 280.0;
	if (wall && !near_detail) {
		c = mix(c, vec3(0.30, 0.40, 0.50), 0.18);
		em = night * 0.3;
		wall = false;
	}
	// zemin kat: dükkân vitrini (cam + kepenk/tente şeridi), tipik İstanbul sokak cephesi
	if (wall && wpos.y < 3.4) {
		float shop = fract(along / 7.2);
		float id = rnd(vec2(floor(along / 7.2), 3.1));
		if (wpos.y > 2.7) {
			vec3 awn = id > 0.66 ? vec3(0.75, 0.18, 0.15) : (id > 0.33 ? vec3(0.15, 0.42, 0.28) : vec3(0.85, 0.62, 0.15));
			c = mix(awn, awn * 0.75, step(0.5, fract(along / 0.8)));          // çizgili tente
		} else if (wpos.y > 0.5 && shop > 0.08 && shop < 0.92) {
			c = id > 0.85 ? vec3(0.42, 0.43, 0.45) : vec3(0.16, 0.21, 0.25);  // kepenk ya da vitrin camı
			em = id > 0.85 ? 0.0 : night * 0.8 + 0.08;
		}
	}
	// kat silmesi (korniş)
	if (wall && wpos.y > 3.4 && fract(wpos.y / 3.0) < 0.06) {
		c *= 0.8;
	}
	if (wall && wpos.y > 3.4) {
		float fy = fract(wpos.y / 3.0);
		float fx = fract(along / 2.4);
		if (fy > 0.35 && fy < 0.82 && fx > 0.28 && fx < 0.78) {
			c = mix(c, vec3(0.30, 0.40, 0.50), 0.72);
			if (rnd(vec2(floor(wpos.y / 3.0), floor(along / 2.4))) > 0.55) {
				em = night;
			}
		}
	}
	if (COLOR.a > 0.85 && COLOR.a < 0.95) {
		em = night * 2.5;                       // sokak lambası
	}
	float rough = 0.92;
	if (wet > 0.001) {
		if (!wall && wnrm.y > 0.5 && wpos.y < 0.5) {
			// zemin: koyulaşır, yer yer gökyüzünü yansıtan birikinti
			float n = sin(wpos.x * 0.83 + sin(wpos.z * 0.31) * 2.0) * sin(wpos.z * 0.71 + sin(wpos.x * 0.27) * 2.0);
			float pud = smoothstep(0.45, 0.75, n) * wet;
			c *= 1.0 - 0.38 * wet;
			c = mix(c, vec3(0.46, 0.5, 0.56) * (1.0 - night * 0.75), pud * 0.5);
			em += pud * night * 0.35;               // gece lamba ışığı birikintide parlar
			rough = mix(0.92, 0.25, wet);
		} else {
			c *= 1.0 - 0.12 * wet;                 // ıslak duvar ve çatı biraz koyu
		}
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	EMISSION = vec3(1.0, 0.82, 0.48) * em * 0.9;
}
