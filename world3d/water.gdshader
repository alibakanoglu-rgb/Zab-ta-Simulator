shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
// v38 H7: Boğaz/Haliç suyu. Dalga normali birkaç yönlü sinüs dalgasının analitik türevinden;
// güneş yansıması Godot ışığından (düşük pürüzlülük). Kıyıya yakınlık land_tex'ten (tiles.png, R=0 su):
// kıyıda daha açık, bulanık renk ve çırpınan köpük. Gece: kıyı ışıklarının titrek yansıması.

uniform float night = 0.0;
uniform float wet = 0.0;
uniform sampler2D land_tex : filter_nearest, repeat_disable;
uniform vec3 deep = vec3(0.07, 0.22, 0.31);
uniform vec3 shallow = vec3(0.16, 0.36, 0.40);
const float TILE = 6.0;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float rnd(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float isw(vec2 tp) {
	vec2 sz = vec2(textureSize(land_tex, 0));
	if (tp.x < 0.0 || tp.y < 0.0 || tp.x >= sz.x || tp.y >= sz.y) {
		return 1.0;                        // harita dışı açık deniz
	}
	return texture(land_tex, (floor(tp) + 0.5) / sz).r < 0.002 ? 1.0 : 0.0;
}

void fragment() {
	vec2 p = wpos.xz;
	// yönlü dalgalar: (yön, dalga sayısı k, genlik, hız)
	vec2 g = vec2(0.0);
	float h = 0.0;
	vec2 dirs[5] = vec2[](vec2(0.8, 0.6), vec2(-0.5, 0.86), vec2(0.97, -0.24), vec2(-0.3, -0.95), vec2(0.2, 0.98));
	float ks[5] = float[](0.21, 0.37, 0.63, 1.1, 1.9);
	float amps[5] = float[](0.10, 0.06, 0.035, 0.02, 0.01);
	for (int i = 0; i < 5; i++) {
		float ph = dot(dirs[i], p) * ks[i] + TIME * sqrt(9.8 * ks[i]);
		g += dirs[i] * ks[i] * amps[i] * cos(ph);
		h += amps[i] * sin(ph);
	}
	float ch = 1.0 + wet * 0.8;                     // yağmurda daha dalgalı
	vec3 n = normalize(vec3(-g.x * ch, 1.0, -g.y * ch));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	// kıyıya yakınlık: yarım ve bir karo ötedeki 8 komşudan kara oranı
	vec2 tp = p / TILE;
	float land = 0.0;
	for (int j = 0; j < 8; j++) {
		float a = float(j) * 0.785398;
		vec2 o = vec2(cos(a), sin(a));
		land += 1.0 - isw(tp + o * 0.55);
		land += 1.0 - isw(tp + o * 1.1);
	}
	land /= 16.0;
	vec3 col = mix(deep, shallow, clamp(land * 2.2, 0.0, 1.0));
	col *= 0.92 + 0.12 * h * 4.0;
	// köpük: kıyıya çok yakın yerde kırık kırık beyaz şerit
	float foam = smoothstep(0.32, 0.6, land) * smoothstep(0.35, 0.8, rnd(floor(p * 1.6 + vec2(TIME * 0.6, 0.0))) * 0.5 + 0.5 * sin(TIME * 1.7 + p.x * 0.9 + p.y * 0.7));
	col = mix(col, vec3(0.82, 0.86, 0.86), foam * 0.55);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	vec3 sky = mix(vec3(0.62, 0.72, 0.80), vec3(0.06, 0.08, 0.14), night) * (1.0 - wet * 0.35);
	col = mix(col, sky, fres * 0.55);
	ALBEDO = col * (1.0 - night * 0.65);
	ROUGHNESS = 0.05 + wet * 0.2 + foam * 0.5;
	METALLIC = 0.0;
	SPECULAR = 0.65;
	// gece: kıyı ışıklarının dalga üstünde titreyen sarı yansıması
	if (night > 0.01) {
		float streak = smoothstep(0.08, 0.45, land) * step(0.82, rnd(floor(vec2(p.x * 0.7, p.y * 3.0 + sin(TIME + p.x) * 0.6))));
		EMISSION = vec3(1.0, 0.78, 0.45) * streak * night * (0.35 + 0.3 * sin(TIME * 3.0 + p.x));
	}
}
