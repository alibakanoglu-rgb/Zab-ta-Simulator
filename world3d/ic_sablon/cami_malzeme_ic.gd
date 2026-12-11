extends RefCounted
# v403 L1-a (Ali 10.12: "Yeni Camii içi malzeme ve aydınlatma kötü"): cami içine gerçek malzeme ve büyük kemerler.
#  * Lambri (0-2.6 m) İznik çinisi: 25 cm kare sırlı karolar, kobalt mavi + firuze çiçek göbeği, köşelerde dörde
#    bölünmüş rumi (karolar yan yana gelince yeni motif oluşur), üstte lacivert yazı kuşağı. Sırlı olduğu için
#    düşük pürüzlülük: avize ve kandil ışığı çinide parlar. Fil ayaklarının alt kısmı da çini.
#  * Üst duvarlar kesme taş: 42 cm sıralar, şaşırtmalı derz, blok başına hafif renk farkı ve kir; tavana 1 m kala
#    kırmızı-lacivert kalem işi kuşak. Ön cephedeki dükkân vitrini/tül perde (genel oda kabuğundan gelen) kapanır.
#  * Kubbeyi taşıyan dört büyük kemer (fil ayağından fil ayağına): kırmızı-beyaz almaşık kemer taşları (iç yüzde ve
#    iki cephede kemer halkası), kemer üstü dolgu duvarı tavana kadar taş. Kemer üzengisi en az 4.5 m'de.
# Bağlantı: cami_ici3d.kur sonunda tek satır. KAPATMA: ENABLED = false → v402 düz renkli cami içi.

const ENABLED: bool = true
const LAMBRI: float = 2.6
const KIRMIZI: Color = Color(0.68, 0.24, 0.18)
const BEYAZ: Color = Color(0.93, 0.9, 0.83)


static func kur(t, w: float, d: float, hw: float, r: float, ps: float, aya: bool = false) -> void:
	var x0: float = -w * 0.5
	var x1: float = w * 0.5
	var dc: float = d * 0.5
	var ci: SurfaceTool = SurfaceTool.new()
	ci.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ta: SurfaceTool = SurfaceTool.new()
	ta.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vc: SurfaceTool = SurfaceTool.new()
	vc.begin(Mesh.PRIMITIVE_TRIANGLES)
	# --- duvarlar: çini (0.035 içeride, lambri kutusunun önünde) ve taş (0.012 içeride, pencere camlarının arkasında)
	_duvar_x(ci, x0 + 0.035, 0.0, d, 0.0, LAMBRI, 1.0)
	_duvar_x(ci, x1 - 0.035, 0.0, d, 0.0, LAMBRI, -1.0)
	_duvar_z(ci, d - 0.035, x0, x1, 0.0, LAMBRI, -1.0)
	_duvar_z(ci, 0.035, x0, -0.9, 0.0, LAMBRI, 1.0)
	_duvar_z(ci, 0.035, 0.9, x1, 0.0, LAMBRI, 1.0)
	_duvar_x(ta, x0 + 0.012, 0.0, d, LAMBRI + 0.15, hw, 1.0)
	_duvar_x(ta, x1 - 0.012, 0.0, d, LAMBRI + 0.15, hw, -1.0)
	_duvar_z(ta, d - 0.012, x0, x1, LAMBRI + 0.15, hw, -1.0)
	_duvar_z(ta, 0.035, x0, x1, LAMBRI, hw, 1.0)
	# --- fil ayakları ve büyük kemerler
	if r > 0.0:
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var cx: float = float(sx) * (r + ps * 0.5)
				var cz: float = dc + float(sz) * (r + ps * 0.5)
				_ayak(ci, cx, cz, ps * 0.5 + 0.06, 0.0, LAMBRI)
				_ayak(ta, cx, cz, ps * 0.5 + 0.01, LAMBRI, hw)
		var rise: float = clampf(hw - 4.5, 1.2, r)
		var ys: float = hw - rise
		for sg in [-1.0, 1.0]:
			_kemer(ta, vc, r, rise, ys, hw, dc + float(sg) * r, dc + float(sg) * (r + ps), false, dc)
			_kemer(ta, vc, r, rise, ys, hw, float(sg) * r, float(sg) * (r + ps), true, dc)
	if aya and MERMER_ON:
		_ekle(t, ci, _mat(MERMER, hw))                     # v414 Ayasofya: çini yerine kitap açılımlı renkli mermer
		_ekle(t, ta, _mat(MERMER, hw))
	else:
		_ekle(t, ci, _mat(CINI, hw))
		_ekle(t, ta, _mat(TAS, hw))
	var vm: StandardMaterial3D = StandardMaterial3D.new()
	vm.vertex_color_use_as_albedo = true
	vm.roughness = 0.75
	vm.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ekle(t, vc, vm)


static func _mat(kod: String, hw: float) -> ShaderMaterial:
	var sh: Shader = Shader.new()
	sh.code = kod
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("tavan", hw)
	return m


static func _ekle(t, s: SurfaceTool, m: Material) -> void:
	var mesh: ArrayMesh = s.commit()
	if mesh == null or mesh.get_surface_count() == 0:
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._root.add_child(mi)


# Dörtgen: a-b-c-d köşeleri, uv (yatay metre, yükseklik metre).
static func _q(s: SurfaceTool, p: Array, uv: Array, n: Vector3) -> void:
	for k in [0, 1, 2, 0, 2, 3]:
		s.set_normal(n)
		s.set_uv(uv[k])
		s.add_vertex(p[k])


static func _qc(s: SurfaceTool, p: Array, n: Vector3, c: Color) -> void:
	for k in [0, 1, 2, 0, 2, 3]:
		s.set_normal(n)
		s.set_color(c)
		s.add_vertex(p[k])


# x = sabit duvar (yan duvarlar); yon: odaya bakan normalin x işareti.
static func _duvar_x(s: SurfaceTool, x: float, za: float, zb: float, y0: float, y1: float, yon: float) -> void:
	if y1 <= y0:
		return
	_q(s, [Vector3(x, y0, za), Vector3(x, y0, zb), Vector3(x, y1, zb), Vector3(x, y1, za)],
		[Vector2(za, y0), Vector2(zb, y0), Vector2(zb, y1), Vector2(za, y1)], Vector3(yon, 0, 0))


static func _duvar_z(s: SurfaceTool, z: float, xa: float, xb: float, y0: float, y1: float, yon: float) -> void:
	if y1 <= y0 or xb <= xa:
		return
	_q(s, [Vector3(xa, y0, z), Vector3(xb, y0, z), Vector3(xb, y1, z), Vector3(xa, y1, z)],
		[Vector2(xa, y0), Vector2(xb, y0), Vector2(xb, y1), Vector2(xa, y1)], Vector3(0, 0, yon))


# Fil ayağının dört yüzü (h = yarı genişlik).
static func _ayak(s: SurfaceTool, cx: float, cz: float, h: float, y0: float, y1: float) -> void:
	_duvar_x(s, cx - h, cz - h, cz + h, y0, y1, -1.0)
	_duvar_x(s, cx + h, cz - h, cz + h, y0, y1, 1.0)
	_duvar_z(s, cz - h, cx - h, cx + h, y0, y1, -1.0)
	_duvar_z(s, cz + h, cx - h, cx + h, y0, y1, 1.0)


# Kemer: açıklık -r..r (yan_z: false → x boyunca, a/b = kemerin iki cephesinin z'si; true → z boyunca, a/b = x).
static func _kemer(ta: SurfaceTool, vc: SurfaceTool, r: float, rise: float, ys: float, hw: float, a: float, b: float, yan_z: bool, dc: float) -> void:
	var n: int = 15
	var pts: Array = []
	var nrm: Array = []
	for i in n + 1:
		var th: float = PI * float(i) / float(n)
		pts.append(Vector2(-r * cos(th), ys + rise * sin(th)))
		nrm.append(Vector2(-cos(th) * rise, sin(th) * r).normalized())
	var halka: float = clampf(r * 0.07, 0.45, 0.9)
	for i in n:
		var p0: Vector2 = pts[i]
		var p1: Vector2 = pts[i + 1]
		var c: Color = KIRMIZI if i % 2 == 0 else BEYAZ
		var alt: Vector3 = Vector3(0, -1, 0)
		# iç yüz (kemer altı)
		_qc(vc, [_p(p0, a, yan_z, dc), _p(p1, a, yan_z, dc), _p(p1, b, yan_z, dc), _p(p0, b, yan_z, dc)], alt, c)
		var q0: Vector2 = p0 + (nrm[i] as Vector2) * halka
		var q1: Vector2 = p1 + (nrm[i + 1] as Vector2) * halka
		q0.y = minf(q0.y, hw - 0.02)                 # kemer halkası tavanı delmesin (kubbe açıklığından görünür)
		q1.y = minf(q1.y, hw - 0.02)
		for f in [a, b]:
			var yon: float = signf(float(f) - (a + b) * 0.5)   # a: kubbeye bakan cephe, b: dış cephe
			var ff: float = float(f) + yon * 0.01
			var fn: Vector3 = _n(yan_z, yon)
			# kemer halkası (almaşık taş) ve üstünde tavana kadar dolgu duvarı
			_qc(vc, [_p(p0, ff, yan_z, dc), _p(p1, ff, yan_z, dc), _p(q1, ff, yan_z, dc), _p(q0, ff, yan_z, dc)], fn, c)
			var u0: Vector2 = Vector2(p0.x, hw)
			var u1: Vector2 = Vector2(p1.x, hw)
			_q(ta, [_p(q0, float(f), yan_z, dc), _p(q1, float(f), yan_z, dc), _p(u1, float(f), yan_z, dc), _p(u0, float(f), yan_z, dc)],
				[Vector2(q0.x, q0.y), Vector2(q1.x, q1.y), Vector2(u1.x, hw), Vector2(u0.x, hw)], fn)


static func _p(v: Vector2, f: float, yan_z: bool, dc: float) -> Vector3:
	if yan_z:
		return Vector3(f, v.y, dc + v.x)
	return Vector3(v.x, v.y, f)


static func _n(yan_z: bool, s: float) -> Vector3:
	return Vector3(s, 0, 0) if yan_z else Vector3(0, 0, s)


# v414 gerçekçilik (Ayasofya içi): duvarlar galeri kotuna kadar (tavanın %42'si) Bizans usulü "kitap açılımlı" mermer
# levhalar: aynı bloktan kesilmiş iki levha ayna gibi yan yana (damar simetrik), sıra sıra Prokonnesos beyazı, pembe
# (rosso) ve yeşil (verde antico) levhalar, aralarında koyu yeşil çerçeve şeritleri; üstte yaşlı, altın lekeli sıva.
const MERMER_ON: bool = true
const MERMER: String = """shader_type spatial;
render_mode cull_disabled;
uniform float tavan = 10.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	float kat = tavan * 0.42;
	vec2 u = UV;
	if (u.y > kat) {
		float n = vn(u * 0.7) * 0.6 + vn(u * 3.1) * 0.4;
		vec3 c = mix(vec3(0.78, 0.7, 0.55), vec3(0.62, 0.52, 0.36), n);
		c = mix(c, vec3(0.8, 0.63, 0.3), step(0.82, vn(u * 1.3 + 7.0)) * 0.5);   // altın mozaik kalıntısı
		ALBEDO = c;
		ROUGHNESS = 0.85;
	} else {
		float pw = 1.6;
		float ph = 2.4;
		float sira = floor(u.y / ph);
		float ix = floor(u.x / pw);
		float fx = fract(u.x / pw);
		float fy = fract(u.y / ph);
		float kx = mod(ix, 2.0) < 1.0 ? fx : 1.0 - fx;               // kitap açılımı: komşu levha ayna
		float blok = floor(ix * 0.5) + sira * 17.0;
		float tur = h2(vec2(sira, 3.3));
		vec3 zemin = tur < 0.5 ? vec3(0.86, 0.86, 0.84) : (tur < 0.78 ? vec3(0.78, 0.6, 0.55) : vec3(0.32, 0.42, 0.36));
		vec2 dp = vec2(kx * 1.3 + h2(vec2(blok, 1.0)) * 9.0, fy * 3.4);
		float damar = abs(vn(dp * vec2(2.2, 0.9)) * 2.0 - 1.0 + 0.4 * sin(dp.y * 2.2 + dp.x * 1.4));
		float d1 = 1.0 - smoothstep(0.02, 0.09, damar);
		vec3 dr = tur < 0.5 ? vec3(0.45, 0.47, 0.5) : (tur < 0.78 ? vec3(0.95, 0.88, 0.85) : vec3(0.78, 0.84, 0.78));
		vec3 c = mix(zemin * (0.93 + 0.1 * vn(dp * 6.0)), dr, d1 * 0.7);
		float kenar = min(min(fx, 1.0 - fx) * pw, min(fy, 1.0 - fy) * ph);
		c = mix(vec3(0.1, 0.2, 0.15), c, smoothstep(0.05, 0.07, kenar));     // verde çerçeve şeridi
		if (kenar < 0.008) c *= 0.5;
		ALBEDO = c;
		ROUGHNESS = 0.22 + 0.1 * vn(dp * 4.0);
		SPECULAR = 0.6;
	}
}
"""
const CINI: String = """shader_type spatial;
render_mode cull_disabled;
uniform float tavan = 10.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 u = UV * 4.0;                       // 25 cm karo
	vec2 p = fract(u) - 0.5;
	vec3 beyaz = vec3(0.92, 0.93, 0.9);
	vec3 kob = vec3(0.09, 0.2, 0.52);
	vec3 fir = vec3(0.1, 0.52, 0.56);
	vec3 kir = vec3(0.7, 0.16, 0.12);
	vec3 c = beyaz;
	float r = length(p);
	float a = atan(p.y, p.x);
	float yap = 0.2 + 0.07 * cos(a * 8.0);   // 8 yapraklı göbek
	if (r < yap) c = kob;
	if (r < 0.11) c = fir;
	if (r < 0.045) c = kir;
	vec2 k = 0.5 - abs(p);                   // köşede çeyrek rumi: dört karo birleşince tam motif
	float kr = length(k);
	if (kr < 0.2 && kr > 0.12) c = kob;
	if (kr < 0.07) c = fir;
	float sap = abs(abs(p.x) - abs(p.y));    // göbekten köşeye ince sap
	if (sap < 0.018 && r > yap && kr > 0.2) c = kob;
	float derz = step(0.485, max(abs(p.x), abs(p.y)));
	c = mix(c, vec3(0.78, 0.78, 0.74), derz);
	// üst kuşak: lacivert zemin, beyaz yazı izleri
	float y = UV.y;
	if (y > 2.28) {
		c = kob;
		if (y > 2.34 && y < 2.54 && h2(floor(vec2(UV.x * 22.0, y * 30.0))) > 0.5) c = beyaz;
		if (y < 2.31 || y > 2.57) c = fir;
	}
	c *= 0.94 + 0.08 * h2(floor(u));        // karo başına sır farkı
	ALBEDO = c;
	ROUGHNESS = 0.22 + derz * 0.6;
	SPECULAR = 0.6;
}
"""

const TAS: String = """shader_type spatial;
render_mode cull_disabled;
uniform float tavan = 10.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	float sira = floor(UV.y / 0.42);
	float x = UV.x / 0.78 + mod(sira, 2.0) * 0.5;
	vec2 blok = vec2(floor(x), sira);
	vec2 f = vec2(fract(x), fract(UV.y / 0.42));
	vec3 c = vec3(0.87, 0.83, 0.75) * (0.93 + 0.1 * h2(blok));
	float derz = step(0.965, f.x) + step(0.95, f.y);
	c = mix(c, vec3(0.7, 0.66, 0.58), clamp(derz, 0.0, 1.0));
	c *= 0.96 + 0.06 * h2(floor(UV * 9.0));  // yüzey kiri
	// kalem işi kuşak: tavana 1 m kala
	float k = tavan - 1.0 - UV.y;
	if (k > -0.35 && k < 0.35) {
		c = vec3(0.9, 0.86, 0.76);
		float m = fract(UV.x * 1.4);
		float dam = length(vec2((m - 0.5) * 2.0, k / 0.22));
		if (dam < 1.0) c = mix(vec3(0.12, 0.22, 0.45), vec3(0.62, 0.15, 0.12), step(0.55, dam));
		if (abs(abs(k) - 0.33) < 0.02) c = vec3(0.8, 0.62, 0.28);
	}
	ALBEDO = c;
	ROUGHNESS = 0.82;
}
"""
