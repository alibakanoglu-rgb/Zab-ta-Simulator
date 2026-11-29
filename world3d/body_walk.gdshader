shader_type spatial;
render_mode cull_disabled;
// İskeletsiz yürüme: Hunyuan3D modelinin bacak ve kol köşelerini kalça/omuz etrafında döndürür.
// Model uzayı: yukarı = -Z (boy 0..1.15), ön = +Y, sol/sağ = X. Sınırlar modelin genişlik profilinden ölçüldü.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap;
uniform sampler2D mr_tex : hint_default_white, filter_linear_mipmap;
uniform float swing = 0.0;          // anlık açı (radyan), GDScript'ten
uniform float hip = 0.5;
uniform float shoulder = 0.8;

vec3 rot_fwd(vec3 v, float pivot, float a) {
	float h = -v.z - pivot;
	float y = v.y;
	float c = cos(a);
	float s = sin(a);
	float y2 = y * c - h * s;
	float h2 = y * s + h * c;
	return vec3(v.x, y2, -(h2 + pivot));
}

void vertex() {
	float h = -VERTEX.z;
	float ax = abs(VERTEX.x);
	// bacaklar: kalçanın altı, x işaretine göre sol/sağ (birbirine ters)
	float leg_w = smoothstep(hip, hip - 0.08, h) * smoothstep(0.0, 0.02, ax);
	// kollar: gövde genişliğinin dışı, omuzun altı
	float arm_w = smoothstep(0.135, 0.17, ax) * smoothstep(shoulder + 0.02, shoulder - 0.08, h) * step(hip - 0.12, h);
	float side = sign(VERTEX.x);
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	if (leg_w > 0.0) {
		float a = swing * side * leg_w;
		v = rot_fwd(v, hip, a);
		n = rot_fwd(n, 0.0, a);
	}
	if (arm_w > 0.0) {
		float a2 = -swing * side * arm_w * 0.7;     // kol, aynı taraftaki bacağın tersine
		v = rot_fwd(v, shoulder, a2);
		n = rot_fwd(n, 0.0, a2);
	}
	VERTEX = v;
	NORMAL = n;
}

void fragment() {
	ALBEDO = texture(albedo_tex, UV).rgb;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	vec4 mr = texture(mr_tex, UV);
	ROUGHNESS = clamp(mr.g, 0.45, 1.0);
	METALLIC = 0.0;
}
