extends RefCounted
# v415 L1-a: Cami içinde yarım kubbeler. data/camiler.json "yarim": "iki" → kıble ekseninde (ön + arka) 2,
# "dort" → dört yanda 4 yarım kubbe (Yeni Camii, Sultanahmet, Şehzade usulü). "kose"/"yok" → değişiklik yok.
#  * Her yarım kubbe büyük kemerin (cami_malzeme_ic._kemer) arkasına oturur: açık yüzü ana kubbeye bakar, ağız
#    profili kemer eğrisiyle birebir (yatay yarı eksen r, düşey yarı eksen kemer yüksekliği), derinliği duvara
#    sığdığı kadar (en çok r). Tepe noktası kemer tepesiyle aynı hizada, düz tavan üstte görünmez kalır.
#  * İç yüz kalem işi: krem zemin, tepeden eteğe ışınsal dilimler, eteğinde sivri kemerli pencere dizisi
#    (gündüz aydınlık, gece sönük), altında kırmızı-lacivert kuşak. Ayasofya'da zemin altın mozaik tonunda.
#  * Ağız kenarı boyunca taş silme; yarım kubbe ayağı kalmasın diye 45° hizasında iki ince taşıyıcı paye
#    (altı çini, yürünmez). Müezzin mahfilinin üstüne düşen paye konmaz.
# Bağlantı: cami_ici3d.kur içinde CMI.kur'dan sonra tek satır. KAPATMA: ENABLED = false.

const ENABLED: bool = true
const CM = preload("res://world3d/cami_malzeme.gd")
const TAS: Color = Color(0.86, 0.82, 0.74)
const CINI: Color = Color(0.72, 0.8, 0.88)


static func kur(t, st: SurfaceTool, yarim: String, w: float, d: float, hw: float, r: float, ps: float, aya: bool) -> void:
	if r <= 0.0 or (yarim != "iki" and yarim != "dort"):
		return
	var dc: float = d * 0.5
	var rise: float = clampf(hw - 4.5, 1.2, r)
	var ys: float = hw - rise
	var gun: float = 1.0 - CM.gece_of(Game.hour())
	var yuz: SurfaceTool = SurfaceTool.new()
	yuz.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sil: SurfaceTool = SurfaceTool.new()
	sil.begin(Mesh.PRIMITIVE_TRIANGLES)
	# kenar: [merkez (kemerin dış yüzü, kubbe yüksekliği hariç), dışa yön, yana yön, derinlik sınırı]
	var kenar: Array = [
		[Vector3(0, 0, dc + r + ps), Vector3(0, 0, 1), Vector3(1, 0, 0), d - (dc + r + ps) - 0.3],
		[Vector3(0, 0, dc - r - ps), Vector3(0, 0, -1), Vector3(1, 0, 0), (dc - r - ps) - 0.3],
	]
	if yarim == "dort":
		kenar.append([Vector3(r + ps, 0, dc), Vector3(1, 0, 0), Vector3(0, 0, 1), w * 0.5 - (r + ps) - 0.3])
		kenar.append([Vector3(-r - ps, 0, dc), Vector3(-1, 0, 0), Vector3(0, 0, 1), w * 0.5 - (r + ps) - 0.3])
	var mz: float = d * 0.3
	for k in kenar:
		var rh: float = minf(r, float(k[3]))
		if rh < r * 0.45:
			continue
		var c: Vector3 = (k[0] as Vector3) + Vector3(0, ys, 0)
		var o: Vector3 = k[1]
		var s: Vector3 = k[2]
		_kabuk(yuz, c, o, s, r, rh, rise)
		_silme(sil, c, o, s, r, rh)
		for sg in [-1.0, 1.0]:
			var pp: Vector3 = c + s * (float(sg) * r * 0.7071) + o * (rh * 0.7071)
			if pp.x > w * 0.5 - 5.6 and pp.z > mz - 0.8 and pp.z < mz + 4.4:
				continue                                         # müezzin mahfili
			var h: float = 0.45
			t._b(st, pp.x - h, 0.0, pp.z - h, pp.x + h, ys, pp.z + h, TAS)
			t._b(st, pp.x - h - 0.04, 0.0, pp.z - h - 0.04, pp.x + h + 0.04, 2.6, pp.z + h + 0.04, CINI)
			t._b(st, pp.x - h - 0.12, ys - 0.35, pp.z - h - 0.12, pp.x + h + 0.12, ys, pp.z + h + 0.12, TAS.darkened(0.08))
			t._blk(pp.x - h, pp.z - h, pp.x + h, pp.z + h)
	var sh: Shader = Shader.new()
	sh.code = KALEM
	var m: ShaderMaterial = ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("gun", gun)
	m.set_shader_parameter("altin", 1.0 if aya else 0.0)
	_ekle(t, yuz, m)
	var sm: StandardMaterial3D = StandardMaterial3D.new()
	sm.albedo_color = TAS.darkened(0.06)
	sm.roughness = 0.85
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ekle(t, sil, sm)


static func _ekle(t, s: SurfaceTool, m: Material) -> void:
	var mesh: ArrayMesh = s.commit()
	if mesh == null or mesh.get_surface_count() == 0:
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t._root.add_child(mi)


# Çeyrek elipsoit: φ 0..π yandan yana, θ 0..π/2 etekten tepeye. Yarı eksenler: yana r, dışa rh, yukarı rise.
static func _nokta(c: Vector3, o: Vector3, s: Vector3, r: float, rh: float, rise: float, ph: float, th: float) -> Vector3:
	return c + s * (-cos(ph) * r * cos(th)) + o * (sin(ph) * rh * cos(th)) + Vector3(0, rise * sin(th), 0)


static func _kabuk(yuz: SurfaceTool, c: Vector3, o: Vector3, s: Vector3, r: float, rh: float, rise: float) -> void:
	var nb: int = 24
	var nl: int = 10
	for i in nl:
		for j in nb:
			var t0: float = PI * 0.5 * float(i) / float(nl)
			var t1: float = PI * 0.5 * float(i + 1) / float(nl)
			var p0: float = PI * float(j) / float(nb)
			var p1: float = PI * float(j + 1) / float(nb)
			var q: Array = [[p0, t0], [p1, t0], [p1, t1], [p0, t1]]
			for k in [0, 1, 2, 0, 2, 3]:
				var ph: float = float(q[k][0])
				var th: float = float(q[k][1])
				var v: Vector3 = _nokta(c, o, s, r, rh, rise, ph, th)
				var l: Vector3 = v - c
				var g: Vector3 = s * (l.dot(s) / (r * r)) + o * (l.dot(o) / (rh * rh)) + Vector3(0, l.y / (rise * rise), 0)
				yuz.set_normal(-g.normalized())
				yuz.set_uv(Vector2(ph / PI, th / (PI * 0.5)))
				yuz.add_vertex(v)


# Ağız kenarı silmesi: yarım elips boyunca 0.4 m yüksek, 0.3 m dışa taşan taş şerit (alt + dış yüz).
static func _silme(sil: SurfaceTool, c: Vector3, o: Vector3, s: Vector3, r: float, rh: float) -> void:
	var n: int = 24
	for j in n:
		var p0: float = PI * float(j) / float(n)
		var p1: float = PI * float(j + 1) / float(n)
		var a0: Vector3 = _nokta(c, o, s, r, rh, 0.0, p0, 0.0)
		var a1: Vector3 = _nokta(c, o, s, r, rh, 0.0, p1, 0.0)
		var b0: Vector3 = _nokta(c, o, s, r - 0.3, maxf(0.1, rh - 0.3), 0.0, p0, 0.0)
		var b1: Vector3 = _nokta(c, o, s, r - 0.3, maxf(0.1, rh - 0.3), 0.0, p1, 0.0)
		var dn: Vector3 = Vector3(0, -0.4, 0)
		var quads: Array = [[b0 + dn, b1 + dn, a1 + dn, a0 + dn], [b0 + dn, b1 + dn, b1, b0]]
		for qd in quads:
			for k in [0, 1, 2, 0, 2, 3]:
				sil.set_normal(Vector3(0, -1, 0))
				sil.add_vertex(qd[k])


const KALEM: String = """shader_type spatial;
render_mode cull_disabled;
uniform float gun = 1.0;
uniform float altin = 0.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	float u = UV.x;
	float v = UV.y;
	vec3 krem = mix(vec3(0.93, 0.89, 0.8), vec3(0.78, 0.6, 0.28), altin);
	vec3 kir = vec3(0.62, 0.14, 0.11);
	vec3 lac = vec3(0.12, 0.22, 0.45);
	vec3 yal = vec3(0.82, 0.64, 0.28);
	vec3 c = krem;
	if (altin > 0.5) c *= 0.9 + 0.2 * h2(floor(UV * vec2(260.0, 90.0)));   // mozaik taneleri
	float dil = fract(u * 12.0);
	if (v > 0.24 && abs(dil - 0.5) > 0.47) c = mix(kir, yal, altin);       // ışınsal dilim çizgileri
	vec2 q = vec2((dil - 0.5) * 2.0, (v - 0.5) / 0.16);
	float dam = length(vec2(q.x * 1.5, q.y));
	if (altin < 0.5 && dam < 1.0) c = mix(lac, kir, step(0.6, dam));      // rumi damlası
	if (v > 0.93) c = yal;                                                 // tepe kuşağı
	float em = 0.0;
	if (v < 0.22) {
		c = mix(krem, krem * 0.9, 0.5);
		float f = fract(u * 9.0);
		float pw = abs(f - 0.5);
		float tepe = 0.17 - pw * 0.25;                                     // sivri kemer üstü
		if (v > 0.05 && pw < 0.18 && v < tepe) {
			c = vec3(0.86, 0.9, 0.92);
			em = 1.0;
		}
		if (v < 0.035) c = (v < 0.017) ? lac : kir;
	}
	ALBEDO = c;
	ROUGHNESS = mix(0.85, 0.35, altin);
	METALLIC = 0.3 * altin;
	EMISSION = c * (0.12 + em * mix(0.08, 1.4, gun));
}
"""
