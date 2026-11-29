shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Şehir binaları ve zemin: renk köşe renginden gelir. COLOR.a < 0.75 olan yüzler bina duvarıdır:
// duvarlarda dünya konumuna göre pencere ızgarası çizilir, gece bazı pencereler yanar.

uniform float night = 0.0;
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
	ALBEDO = c;
	ROUGHNESS = 0.92;
	EMISSION = vec3(1.0, 0.82, 0.48) * em * 0.9;
}
