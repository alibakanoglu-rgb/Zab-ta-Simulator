shader_type spatial;
// v370 kurşun örtü (kubbe, külah, revak kubbecikleri; world3d/cami_malzeme.gd). Dünya koordinatında 0.9 x 1.6 m
// kurşun levhalar: açık renkli bindirme dikişleri, levha başına ton, beyazımsı oksit (patina) lekeleri ve akıntı izi;
// yarı metal, yağmurda parlamaz. Uzakta düz renge söner. gece > 0: projektörle hafif altın parıltı.
uniform vec3 albedo : source_color = vec3(0.52, 0.58, 0.63);
uniform float gece = 0.0;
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

// v377: kurşun levha kabartması (metre): dikey dikişler 2 cm kabarık bindirme (ayakta dikiş), yatay bindirme
// 6 mm basamak; levha ortası hafif çukur (ısıl genleşme dalgası), dövme izi pürüzü.
float yuk(vec2 uv) {
	float row = floor(uv.y / 1.6);
	float u = uv.x + fract(row * 0.5) * 0.9;
	float fx = fract(u / 0.9);
	float fy = fract(uv.y / 1.6);
	float sx = min(fx, 1.0 - fx) * 0.9;
	float dikey = 1.0 - smoothstep(0.0, 0.035, sx);
	float yatay = fy * 0.006;                                   // alttaki levhanın üstüne biner
	float dalga = sin(fx * 3.14159) * sin(fy * 3.14159) * -0.004;
	return dikey * 0.02 + yatay + dalga + vn(uv * 14.0) * 0.0012;
}

void fragment() {
	vec3 n = normalize(wn);
	vec2 uv;
	if (abs(n.y) > 0.85) {
		uv = wp.xz;
	} else {
		vec2 t = normalize(vec2(-n.z, n.x) + vec2(0.0001, 0.0));
		uv = vec2(dot(wp.xz, t), wp.y);
	}
	float row = floor(uv.y / 1.6);
	float u = uv.x + fract(row * 0.5) * 0.9;
	float ci = floor(u / 0.9);
	float sx = min(fract(u / 0.9), 1.0 - fract(u / 0.9)) * 0.9;
	float sy = min(fract(uv.y / 1.6), 1.0 - fract(uv.y / 1.6)) * 1.6;
	float dikis = 1.0 - smoothstep(0.015, 0.04, min(sx, sy * 1.5));
	float lh = h21(vec2(ci, row));
	vec3 c = albedo * (0.94 + 0.09 * lh);
	float pat = smoothstep(0.45, 0.85, vn(uv * 0.55 + vec2(lh)));
	c = mix(c, vec3(0.74, 0.77, 0.76), pat * 0.35);
	float akinti = vn(vec2(uv.x * 2.2, uv.y * 0.15));
	c *= 0.92 + 0.1 * akinti;
	c = mix(c, c * 1.12, dikis);
	float fade = smoothstep(90.0, 220.0, length(VERTEX));
	c = mix(c, albedo, fade * 0.8);
	ALBEDO = c;
	METALLIC = 0.35;
	float kb = 1.0 - smoothstep(30.0, 70.0, length(VERTEX));
	if (kb > 0.001) {
		float e = 0.008;
		float h0 = yuk(uv);
		float gu = (yuk(uv + vec2(e, 0.0)) - h0) / e;
		float gv = (yuk(uv + vec2(0.0, e)) - h0) / e;
		vec3 T;
		vec3 B;
		if (abs(n.y) > 0.85) {
			T = vec3(1.0, 0.0, 0.0);
			B = vec3(0.0, 0.0, 1.0);
		} else {
			vec2 t2 = normalize(vec2(-n.z, n.x) + vec2(0.0001, 0.0));
			T = vec3(t2.x, 0.0, t2.y);
			B = vec3(0.0, 1.0, 0.0);
		}
		vec3 nw = normalize(n - (gu * T + gv * B) * kb * 0.8);
		NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	}
	ROUGHNESS = 0.5 + 0.25 * pat;
	EMISSION = c * vec3(1.0, 0.86, 0.6) * gece * 0.2;
}
