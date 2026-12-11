extends RefCounted
# v412 L1-a "Ayasofya'ya özel iç": cami_ici3d Ayasofya'da iki şey değiştirir.
#  * Kubbe: kalem işi yerine Bizans altın mozaiği: küçük sırlı tesseralar (her biri hafif farklı açıyla parlar),
#    kubbe eteğinden tepeye 40 kaburga, eteğin üstünde 40 pencere aralığı koyu kuşak, tepede Osmanlı dönemi
#    yazı madalyonu (yeşil zemin, altın halkalar).
#  * Sekiz dev hat levhası (madalyon; gerçekte Ø 7,5 m, 1850'lerde Kazasker Mustafa İzzet Efendi): dört fil ayağının
#    harime bakan yüzlerinde galeri kotunda; koyu yeşil zemin, altın çerçeve, altın hat (yazı burada temsilî kıvrımlar).
# Bağlar: cami_ici3d.kur (madalyonlar) ve cami_ici3d._kubbe (shader seçimi). KAPATMA: ENABLED = false.

const ENABLED: bool = true
const KUBBE: String = """shader_type spatial;
render_mode cull_disabled;
// v412 Ayasofya kubbesi: altın mozaik (UV.x açı 0..1, UV.y etek 0 → tepe 1)
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	float u = UV.x;
	float v = UV.y;
	vec3 altin = vec3(0.78, 0.6, 0.27);
	vec2 tes = floor(vec2(u * 900.0 * max(0.15, 1.0 - v), v * 160.0));   // tesseralar tepeye doğru daralan halkada
	float t = h2(tes);
	vec3 c = altin * (0.82 + 0.3 * t);
	float kab = abs(fract(u * 40.0) - 0.5);
	if (kab < 0.035 && v > 0.08 && v < 0.86) c = mix(c, vec3(0.55, 0.42, 0.2), 0.6);   // 40 kaburga
	if (v < 0.07) c = vec3(0.3, 0.27, 0.22) * (0.9 + 0.2 * t);                         // pencere kuşağı (koyu)
	if (v > 0.86) {
		float rr = 1.0 - v;
		c = vec3(0.1, 0.3, 0.22);
		if (abs(rr - 0.12) < 0.008 || abs(rr - 0.05) < 0.006) c = altin;
		float a = u * 6.2832;
		float yaz = abs(sin(a * 9.0 + rr * 60.0)) * step(0.065, rr) * step(rr, 0.11);
		if (yaz > 0.86) c = altin * 1.1;
	}
	ALBEDO = c;
	ROUGHNESS = 0.35 + 0.3 * t;
	METALLIC = v < 0.86 && v > 0.07 ? 0.55 : 0.1;
	SPECULAR = 0.6;
	EMISSION = c * 0.22 * (0.7 + 0.6 * step(0.93, t));    // altın parıltısı (kasnak ışığı + mozaik sırı)
}
"""
const LEVHA: String = """shader_type spatial;
render_mode cull_disabled;
// v412 Ayasofya hat levhası: daire (yarıçap 0.5 UV), altın çerçeve, koyu yeşil zemin, altın kıvrımlar
uniform float tohum = 0.0;
void fragment() {
	vec2 p = UV - 0.5;
	float r = length(p);
	if (r > 0.5) discard;
	vec3 altin = vec3(0.85, 0.66, 0.3);
	vec3 c = vec3(0.07, 0.23, 0.17);
	float met = 0.1;
	if (r > 0.455) { c = altin * (0.85 + 0.15 * sin(atan(p.y, p.x) * 40.0)); met = 0.7; }
	else if (r > 0.44) { c = vec3(0.05, 0.12, 0.09); }
	else if (r < 0.41) {
		vec2 q = p / 0.41;
		float s = 0.0;
		for (int i = 0; i < 5; i++) {
			float fi = float(i) + tohum;
			float y = 0.45 * sin(q.x * (2.0 + fi * 0.7) + fi * 1.7) * (0.5 + 0.1 * fi) - 0.25 + 0.12 * float(i);
			s = max(s, 1.0 - smoothstep(0.025, 0.045, abs(q.y - y)));
		}
		for (int j = 0; j < 4; j++) {
			float x = -0.45 + 0.3 * float(j) + 0.05 * sin(tohum + float(j));
			s = max(s, (1.0 - smoothstep(0.02, 0.035, abs(q.x - x))) * step(-0.55, q.y) * step(q.y, 0.35 + 0.1 * float(j % 2)));
		}
		s *= 1.0 - smoothstep(0.85, 0.95, length(q));
		c = mix(c, altin, s);
		met = mix(met, 0.7, s);
	}
	ALBEDO = c;
	METALLIC = met;
	ROUGHNESS = 0.4;
	EMISSION = c * 0.12;
}
"""


static func aktif(ad: String) -> bool:
	return ENABLED and ad.begins_with("Ayasofya")


# r: kubbe yarıçapı, hw: duvar yüksekliği, dc: kubbe merkezi z, ps: fil ayağı eni.
static func madalyonlar(t, r: float, hw: float, dc: float, ps: float) -> void:
	if r <= 0.0:
		return
	var sh: Shader = Shader.new()
	sh.code = LEVHA
	var cap: float = minf(7.5, ps * 1.5)
	var y: float = hw * 0.55
	var i: int = 0
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var cx: float = float(sx) * (r + ps * 0.5)
			var cz: float = dc + float(sz) * (r + ps * 0.5)
			for yuz in [Vector3(-float(sx), 0.0, 0.0), Vector3(0.0, 0.0, -float(sz))]:
				var n: Vector3 = yuz
				var q: QuadMesh = QuadMesh.new()
				q.size = Vector2(cap, cap)
				var m: ShaderMaterial = ShaderMaterial.new()
				m.shader = sh
				m.set_shader_parameter("tohum", float(i) * 1.37)
				var mi: MeshInstance3D = MeshInstance3D.new()
				mi.mesh = q
				mi.material_override = m
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.position = Vector3(cx, y, cz) + n * (ps * 0.5 + 0.3)
				mi.rotation.y = atan2(n.x, n.z)
				t._root.add_child(mi)
				i += 1
