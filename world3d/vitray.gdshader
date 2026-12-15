shader_type spatial;
// v477 kilise vitrayı (world3d/cami_malzeme.gd, kilise3d VITRAY rengi). Dünya koordinatında kurşun çubuklu cam
// ızgarası: 22 x 30 cm cam parçaları, parça başına yakut/kobalt/kehribar/zümrüt/açık renk, koyu kurşun derz.
// Gündüz dıştan koyu ve yansıtıcı (vitray dışarıdan böyle görünür); gece > 0 içerideki ışıkla renkli yanar.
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

void fragment() {
	vec3 n = normalize(wn);
	vec2 t = normalize(vec2(-n.z, n.x) + vec2(0.0001, 0.0));
	vec2 uv = vec2(dot(wp.xz, t), wp.y);
	vec2 cs = vec2(0.22, 0.3);
	vec2 id = floor(uv / cs);
	vec2 f = fract(uv / cs) * cs;
	float jm = min(min(f.x, cs.x - f.x), min(f.y, cs.y - f.y));
	float kursun = 1.0 - smoothstep(0.012, 0.022, jm);
	float h = h21(id);
	vec3 cam = vec3(0.75, 0.72, 0.55);                   // açık kehribar (zemin)
	if (h < 0.22) {
		cam = vec3(0.62, 0.06, 0.08);                     // yakut
	} else if (h < 0.44) {
		cam = vec3(0.08, 0.16, 0.6);                      // kobalt
	} else if (h < 0.58) {
		cam = vec3(0.8, 0.55, 0.08);                      // kehribar
	} else if (h < 0.7) {
		cam = vec3(0.08, 0.42, 0.2);                      // zümrüt
	}
	cam *= 0.85 + 0.3 * h21(id + vec2(5.0, 1.0));
	float fade = smoothstep(60.0, 160.0, length(VERTEX));
	vec3 ort = vec3(0.4, 0.3, 0.32);
	cam = mix(cam, ort, fade);
	kursun *= 1.0 - fade;
	ALBEDO = mix(cam * 0.35, vec3(0.06, 0.06, 0.07), kursun);
	METALLIC = 0.25;
	ROUGHNESS = mix(0.08, 0.6, kursun);
	EMISSION = cam * (1.0 - kursun) * (0.06 + gece * 1.4);
}
