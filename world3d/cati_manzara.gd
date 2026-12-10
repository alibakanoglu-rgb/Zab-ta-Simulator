extends RefCounted
# v378 (E7a-1b): Çatı kafe / çatı restoran. Adında "Çatı" geçen kafe ve restoranlarda (Galata Çatı Kafe, Turistik
# Çatı Restoran; v378'de Karaköy, Tahtakale, Balat, Samatya çatı kafeleri) sağ duvar camlı kış bahçesi olur: 1.0 m korkuluk, üstte boydan cam (çerçeve ve dikmeler 1.6 m'de),
# ötesinde 40 m yarıçaplı yarım silindir panorama (ışıksız gölgelendirici, kodla çizilir; fotoğraf yok):
#  - Galata'dan: Haliç ve Tarihi Yarımada silueti (tepelerde kubbe + minareli camiler), suda vapur izi.
#  - Diğerleri (Sultanahmet): Marmara/Boğaz ağzı, karşıda Anadolu yakası tepeleri, denizde küçük bir kule adası.
#  - Saate göre gök (gündüz mavi, gün batımı turuncu, gece lacivert), gece kıyıda pencere ışıkları ve cami projektörü.
# Bağlantı: mekan_ici_ek.kur → mk._cati = true; mekan_ici3d._oda sağ duvarı camlı kurar, sonra burası panoramayı ekler.
# mekan_ici3d._process gece katsayısını mk._pano_mat'a yazar.
# KAPATMA: ENABLED = false → çatı mekânları normal kapalı salon olur.

const ENABLED: bool = true
const R: float = 40.0
const Y0: float = -18.0
const Y1: float = 45.0
const HALIC: Array = ["Galata", "Karaköy", "Tahtakale", "Balat"]   # Haliç + Yarımada silueti; diğerleri Marmara


static func cati_mi(n: String) -> bool:
	return ENABLED and n.contains("Çatı")


static func kur(mk) -> ShaderMaterial:
	var x1: float = float(mk._x1)
	var cz: float = float(mk._d) * 0.5
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = 40
	var a0: float = -1.45
	var a1: float = 1.45
	for i in n:
		var fa: float = float(i) / float(n)
		var fb: float = float(i + 1) / float(n)
		var aa: float = lerpf(a0, a1, fa)
		var ab: float = lerpf(a0, a1, fb)
		var pa: Vector3 = Vector3(x1 + cos(aa) * R, 0.0, cz + sin(aa) * R)
		var pb: Vector3 = Vector3(x1 + cos(ab) * R, 0.0, cz + sin(ab) * R)
		var v00: Vector3 = Vector3(pa.x, Y0, pa.z)
		var v10: Vector3 = Vector3(pb.x, Y0, pb.z)
		var v01: Vector3 = Vector3(pa.x, Y1, pa.z)
		var v11: Vector3 = Vector3(pb.x, Y1, pb.z)
		# içten görülür (iç yüz ön yüz): saat yönü sırası içeriden bakana göre
		for e in [[v00, fa, 0.0], [v11, fb, 1.0], [v10, fb, 0.0], [v00, fa, 0.0], [v01, fa, 1.0], [v11, fb, 1.0]]:
			st.set_uv(Vector2(float(e[1]), float(e[2])))
			st.add_vertex(e[0])
	var sh: Shader = Shader.new()
	sh.code = SHADER
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	var ad: String = String(mk._v.get("n", ""))
	var hc: float = 0.0
	for k in HALIC:
		if ad.contains(String(k)):
			hc = 1.0
	m.set_shader_parameter("halic", hc)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mk._root.add_child(mi)
	return m


const SHADER: String = """shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform float gece = 0.0;
uniform float halic = 0.0;
varying float vy;

void vertex() {
	vy = VERTEX.y;
}

float h1(float x) { return fract(sin(x * 127.1) * 43758.5453); }
float n1(float x) { float i = floor(x); float f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(h1(i), h1(i + 1.0), f); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	float x = UV.x * 200.0;                       // yay boyu (m)
	float y = vy;                                 // oda zemininden yükseklik (m); göz ~1.6
	float ufuk = 0.2;                             // çatıdan bakınca ufuk göz hizasının biraz altında
	// gök
	vec3 gun = mix(vec3(0.72, 0.82, 0.92), vec3(0.36, 0.56, 0.84), clamp((y - ufuk) / 35.0, 0.0, 1.0));
	vec3 aksam = mix(vec3(0.98, 0.62, 0.35), vec3(0.35, 0.3, 0.5), clamp((y - ufuk) / 25.0, 0.0, 1.0));
	vec3 gc = mix(vec3(0.1, 0.13, 0.25), vec3(0.03, 0.04, 0.1), clamp((y - ufuk) / 30.0, 0.0, 1.0));
	float ak = 1.0 - abs(gece - 0.5) * 2.0;       // alacakaranlık
	vec3 c = mix(mix(gun, gc, gece), aksam, ak * 0.7);
	// karşı kıyı tepeleri
	float tepe = ufuk + 0.9 + 2.2 * n1(x * 0.05) + 1.2 * n1(x * 0.17 + 7.0) + halic * 1.2 * n1(x * 0.03 + 3.0);
	if (y < tepe && y > ufuk) {
		float ev = h2(floor(vec2(x * 1.6, y * 3.0)));
		vec3 kara = mix(vec3(0.62, 0.56, 0.5), vec3(0.45, 0.42, 0.4), ev);
		kara = mix(kara, vec3(0.3, 0.38, 0.3), step(0.8, n1(x * 0.4)) * 0.6);      // ağaçlık
		c = mix(kara * 0.95, vec3(0.05, 0.05, 0.07), gece * 0.9);
		float pen = step(0.82, h2(floor(vec2(x * 4.0, y * 6.0)))) * gece;          // gece pencereleri
		c += vec3(1.0, 0.8, 0.45) * pen * 0.9;
		c = mix(c, mix(gun, gc, gece), 0.35);                                        // pus
	}
	// camiler: tepelerde kubbe + minareler (Haliç tarafında daha çok)
	float sayi = mix(3.0, 7.0, halic);
	for (int i = 0; i < 7; i++) {
		if (float(i) >= sayi) break;
		float cx = 25.0 + float(i) * (150.0 / sayi) + h1(float(i) + 3.0) * 12.0;
		float bt = ufuk + 0.9 + 2.2 * n1(cx * 0.05) + 1.2 * n1(cx * 0.17 + 7.0) + halic * 1.2 * n1(cx * 0.03 + 3.0);
		float s = 0.8 + 0.6 * h1(float(i) + 9.0);
		float dx = x - cx;
		bool govde = abs(dx) < 2.2 * s && y > bt - 0.3 && y < bt + 1.3 * s;
		bool kubbe = length(vec2(dx / (1.5 * s), (y - bt - 1.3 * s) / (1.1 * s))) < 1.0 && y > bt + 1.3 * s;
		float mx = abs(abs(dx) - 2.6 * s);
		bool minare = mx < 0.13 * s && y > bt - 0.3 && y < bt + 4.6 * s;
		bool kulah = mx < 0.13 * s * (1.0 - (y - bt - 4.6 * s) / (0.9 * s)) && y >= bt + 4.6 * s && y < bt + 5.5 * s;
		if (govde || kubbe || minare || kulah) {
			vec3 tas = kubbe || kulah ? vec3(0.55, 0.6, 0.65) : vec3(0.82, 0.78, 0.7);
			c = mix(tas, vec3(0.95, 0.78, 0.5) * 0.85, gece * 0.8);                 // gece projektör
			c = mix(c, mix(gun, gc, gece), 0.25);
		}
	}
	// kule adası (Haliç değilse): denizde küçük kule
	if (halic < 0.5) {
		float kx = x - 120.0;
		if ((abs(kx) < 0.5 && y > ufuk - 0.2 && y < ufuk + 2.4) || (abs(kx) < 1.6 && y > ufuk - 0.2 && y < ufuk + 0.9)
			|| (abs(kx) < 0.5 * (1.0 - (y - ufuk - 2.4) / 0.8) && y >= ufuk + 2.4 && y < ufuk + 3.2)) {
			c = mix(vec3(0.9, 0.88, 0.82), vec3(0.95, 0.85, 0.6), gece);
		}
	}
	// deniz
	if (y <= ufuk) {
		float dalga = n1(x * 2.0 + y * 9.0 + TIME * 0.3) * 0.5 + n1(x * 5.0 - TIME * 0.5) * 0.5;
		vec3 su = mix(vec3(0.2, 0.36, 0.46), vec3(0.32, 0.48, 0.58), clamp((y - ufuk + 18.0) / 18.0, 0.0, 1.0));
		su = mix(su, vec3(0.03, 0.05, 0.09), gece * 0.9);
		su += vec3(0.08) * dalga * (1.0 - gece);
		float yan = step(0.88, n1(x * 3.0 + floor(y * 2.0) * 1.7)) * gece * clamp(1.0 + (y - ufuk) / 6.0, 0.0, 1.0);   // ışık yansıması
		su += vec3(1.0, 0.75, 0.4) * yan * 0.5;
		float vapur = x - mod(TIME * 0.8, 220.0) + 10.0;                             // ağır ağır geçen vapur
		if (abs(vapur) < 3.0 && y > ufuk - 0.9 && y < ufuk - 0.1) su = mix(vec3(0.92, 0.92, 0.9), vec3(1.0, 0.9, 0.6), gece);
		if (abs(vapur - 0.5) < 0.25 && y >= ufuk - 0.1 && y < ufuk + 0.6) su = vec3(0.85, 0.2, 0.15);
		c = su;
	}
	ALBEDO = c;
}
"""
